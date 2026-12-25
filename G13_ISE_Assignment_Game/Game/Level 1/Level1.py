import pygame, random, math, os
from typing import Tuple
from enum import Enum
from dataclasses import dataclass
import  subprocess

pygame.init()
pygame.mixer.init()

import sys
# ── Constants ──────────────────────────────────────────────────────────────────
if getattr(sys, 'frozen', False):
    BASE_DIR = sys._MEIPASS
    PROG_DIR = os.path.dirname(sys.executable)
else:
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
    PROG_DIR = BASE_DIR

ASSETS_ROOT    = os.path.join(BASE_DIR, "Platforms")
HIGHSCORE_PATH = os.path.join(PROG_DIR, "highscore.txt")
SCREEN_W, SCREEN_H, FPS = 1280, 720, 60

WHITE = (255,255,255); SKY_BLUE = (135,206,250); SNOW_WHITE = (255,250,250)
RED = (220,20,60);   GOLD = (255,215,0);        BROWN = (139,69,19)
DARK_BROWN = (101,67,33); DARK_GREEN = (34,139,34)

CUSTOM_BG_PATH  = os.path.join(ASSETS_ROOT, "custom_bg.png")
PLAYER_GUN_PATH = os.path.join(ASSETS_ROOT, "player_gun.png")
SECOND_GUN_PATH = os.path.join(ASSETS_ROOT, "second_gun.png")

CYBORG_SHEETS = {k: os.path.join(ASSETS_ROOT, f"Cyborg_{k}.png")
                 for k in ["idle","run","jump","attack"]}
CYBORG_SHEETS["attack"] = os.path.join(ASSETS_ROOT, "Cyborg_attack1.png")

ENEMY_TYPES = {
    "ancient_mech": [os.path.join(ASSETS_ROOT,"1_Ancient_mech_"+k) for k in ["Calm.png","Angry.png","Furious.png"]],
    "frost_ooze":   [os.path.join(ASSETS_ROOT,"2_Frost_ooze_"+k) for k in ["Calm.png","Irritated.png","Angry.png"]],
    "magic_bear":   [os.path.join(ASSETS_ROOT,"3_Magic_bear_"+k) for k in ["Talking.png","Scared.png","Furious.png"]],
}

# ── Small helpers ──────────────────────────────────────────────────────────────
def load_high_score():
    try:
        with open(HIGHSCORE_PATH) as f: return max(0, int(f.read().strip()))
    except: return 0

def save_high_score(s):
    try:
        with open(HIGHSCORE_PATH,"w") as f: f.write(str(s))
    except: pass

def load_image(path, size=(40,40)):
    try:
        return pygame.transform.smoothscale(pygame.image.load(path).convert_alpha(), size)
    except:
        s = pygame.Surface(size, pygame.SRCALPHA)
        pygame.draw.circle(s, (255,200,0), (size[0]//2, size[1]//2), size[0]//2)
        return s

def load_sheet(path, scale=2):
    if not path or not os.path.exists(path): return []
    try: sheet = pygame.image.load(path).convert_alpha()
    except: return []
    fw = sheet.get_height()
    if fw <= 0: return []
    frames = []
    for i in range(max(1, sheet.get_width()//fw)):
        try:
            f = sheet.subsurface(pygame.Rect(i*fw, 0, fw, fw))
            frames.append(pygame.transform.scale(f,(fw*scale,fw*scale)) if scale!=1 else f)
        except ValueError: break
    return frames

def load_cyborg_anims():
    return {k: load_sheet(CYBORG_SHEETS[k], scale=2) or [] for k in ["idle","run","jump","attack"]}

def load_enemy_frames(etype):
    frames = [load_image(p,(70,70)) for p in ENEMY_TYPES.get(etype,[]) if os.path.exists(p)]
    return frames or None

def make_circle_img(size, layers):
    s = pygame.Surface(size, pygame.SRCALPHA)
    cx,cy,r = size[0]//2, size[1]//2, size[0]//2
    for color, scale in layers:
        pygame.draw.circle(s, color, (cx,cy), int(r*scale))
    return s

def load_weapons():
    fb_frames = [load_image(os.path.join(ASSETS_ROOT,f"Fire Ball_Frame_{i:02d}.png"),(25,25))
                 for i in range(1,9) if os.path.exists(os.path.join(ASSETS_ROOT,f"Fire Ball_Frame_{i:02d}.png"))]
    snowball = make_circle_img((12,12), [((220,240,255,220),1),((255,255,255,255),.75),((200,225,255,180),.5)])
    fireball = fb_frames[0] if fb_frames else make_circle_img((25,25), [((255,200,0,160),1),((255,240,0,255),.7),((255,140,0,255),.4)])
    gun1 = load_image(PLAYER_GUN_PATH,(40,20)) if os.path.exists(PLAYER_GUN_PATH) else snowball
    gun2 = load_image(SECOND_GUN_PATH,(40,20)) if os.path.exists(SECOND_GUN_PATH) else gun1
    return [
        {"name":"Snow Rifle","icon":gun1,"projectile_image":snowball,"projectile_frames":[],"speed":14,"damage":40,"cooldown":12,"lifetime":140,"has_gravity":False},
        {"name":"Fire Rifle","icon":gun2,"projectile_image":fireball,"projectile_frames":fb_frames,"speed":11,"damage":70,"cooldown":20,"lifetime":150,"has_gravity":False},
    ]

# ── Particles ──────────────────────────────────────────────────────────────────
class ParticleType(Enum):
    DEFAULT="default"; SNOW="snow"; SPARKLE="sparkle"; FIRE="fire"; ICE="ice"; SMOKE="smoke"; MAGIC="magic"

@dataclass
class PConfig:
    color: Tuple[int,int,int]; size: int; lifetime: int
    vx: float=0.0; vy: float=0.0; ptype: ParticleType=ParticleType.DEFAULT

class Particle:
    def __init__(self, x, y, c):
        self.x,self.y = x,y; self.color=c.color; self.size=self.orig=c.size
        self.vx,self.vy=c.vx,c.vy; self.gravity=0.0
        self.life=self.max=c.lifetime; self.ptype=c.ptype
        self.angle=random.uniform(0,2*math.pi); self.rot=random.uniform(-0.1,0.1)
        if c.ptype==ParticleType.SNOW:    self.gravity=0.05; self.vx+=random.uniform(-.5,.5)
        elif c.ptype==ParticleType.FIRE:  self.gravity=-0.05; self.vy-=random.uniform(1,3)
        elif c.ptype==ParticleType.ICE:   self.gravity=0.2; self.rot=random.uniform(-.2,.2)
        elif c.ptype==ParticleType.SPARKLE: self.vx*=.95; self.vy*=.95

    def update(self):
        self.x+=self.vx; self.y+=self.vy; self.vy+=self.gravity
        self.angle+=self.rot; self.life-=1
        p=1-(self.life/self.max)
        if self.ptype==ParticleType.SNOW:    self.x+=math.sin(self.y/30)*.5
        elif self.ptype==ParticleType.SPARKLE: self.size=self.orig*(1-p)
        elif self.ptype==ParticleType.FIRE:  self.size=self.orig*(1-p*.5+random.uniform(-.1,.1))
        elif self.ptype==ParticleType.SMOKE: self.size=self.orig*(1+p*.5); self.vx*=.98; self.vy*=.98

    def draw(self, screen, ox=0, oy=0):
        if self.life<=0 or self.size<.5: return
        alpha=int(255*self.life/self.max)
        s=max(1,int(self.size*(4 if self.ptype==ParticleType.SNOW else 3)))
        surf=pygame.Surface((s,s),pygame.SRCALPHA); c=(*self.color[:3],alpha); mid=s//2
        if self.ptype==ParticleType.SNOW:
            for i in range(6):
                a=(i*60+math.degrees(self.angle))*math.pi/180
                pygame.draw.line(surf,c,(mid,mid),(int(mid+math.cos(a)*self.size*2),int(mid+math.sin(a)*self.size*2)),2)
        elif self.ptype==ParticleType.SPARKLE:
            pts=[(int(mid+math.cos((i*45+math.degrees(self.angle))*math.pi/180)*(self.size if i%2==0 else self.size*.4)),
                  int(mid+math.sin((i*45+math.degrees(self.angle))*math.pi/180)*(self.size if i%2==0 else self.size*.4))) for i in range(8)]
            if len(pts)>2: pygame.draw.polygon(surf,c,pts)
        elif self.ptype==ParticleType.SMOKE:
            g=int(150*self.life/self.max); pygame.draw.circle(surf,(g,g,g,alpha),(mid,mid),int(self.size))
        else: pygame.draw.circle(surf,c,(mid,mid),int(self.size))
        screen.blit(surf,(int(self.x+ox-mid),int(self.y+oy-mid)))

    def alive(self): return self.life>0 and self.size>0

class Particles:
    def __init__(self): self.pool=[]
    def add(self,p): self.pool.extend(p if isinstance(p,list) else [p])

    def attack(self, x, y, t):
        t=t.lower()
        if "fire" in t:
            for _ in range(20):
                a=random.uniform(0,2*math.pi); spd=random.uniform(2,8)
                self.add(Particle(x,y,PConfig(random.choice([(255,100,0),(255,150,0)]),random.randint(3,8),random.randint(20,50),math.cos(a)*spd,math.sin(a)*spd,ParticleType.FIRE)))
        elif "ice" in t:
            for _ in range(15):
                a=random.uniform(0,2*math.pi); spd=random.uniform(2,8)
                self.add(Particle(x,y,PConfig((168,216,234),random.randint(3,8),random.randint(20,50),math.cos(a)*spd,math.sin(a)*spd,ParticleType.ICE)))
        elif "magic" in t:
            for _ in range(30):
                self.add(Particle(x+random.randint(-15,15),y+random.randint(-15,15),
                    PConfig(random.choice([(50,255,50),(200,255,200)]),random.randint(3,6),random.randint(30,60),random.uniform(-1,1),random.uniform(-3,-1),ParticleType.SPARKLE)))

    def puff(self, x, y):
        for _ in range(22):
            a=random.uniform(0,2*math.pi); spd=random.uniform(1.5,4)
            self.add(Particle(x+random.randint(-8,8),y,PConfig(random.choice([(255,255,255),(230,245,255)]),random.randint(4,9),random.randint(30,50),math.cos(a)*spd,math.sin(a)*spd-1,ParticleType.SNOW)))

    def sparkle(self, x, y):
        for _ in range(18):
            self.add(Particle(x+random.randint(-12,12),y+random.randint(-4,4),
                PConfig(random.choice([(255,255,255),(220,240,255),(200,230,255)]),random.randint(3,7),random.randint(25,45),random.uniform(-1.5,1.5),random.uniform(-4,-1.5),ParticleType.SPARKLE)))

    def update(self):
        for p in self.pool: p.update()
        self.pool=[p for p in self.pool if p.alive()]

    def draw(self, screen, ox=0, oy=0):
        for p in self.pool: p.draw(screen,ox,oy)

# ── Screen shake + floating text ───────────────────────────────────────────────
class ScreenShake:
    def __init__(self): self.amp=self.dur=0; self.ox=self.oy=0
    def shake(self,a=10,d=10): self.amp=a; self.dur=d
    def update(self):
        if self.dur>0:
            self.ox=random.randint(-self.amp,self.amp); self.oy=random.randint(-self.amp,self.amp)
            self.amp=int(self.amp*.9); self.dur-=1
        else: self.ox=self.oy=0

class FloatingText:
    def __init__(self,x,y,text,color=WHITE,size=36):
        self.x,self.y,self.color=x,y,color; self.life=self.max=60; self.vy=-2.0
        self.font=pygame.font.Font(None,size); self.text=str(text); self.w=self.font.size(self.text)[0]
    def update(self): self.y+=self.vy; self.vy*=.95; self.life-=1
    def draw(self,screen,ox=0,oy=0):
        if self.life<=0: return
        s=self.font.render(self.text,True,self.color); s.set_alpha(int(255*self.life/self.max))
        screen.blit(s,(int(self.x+ox-self.w//2),int(self.y+oy)))

class Effects:
    def __init__(self): self.ps=Particles(); self.ss=ScreenShake(); self.texts=[]
    def update(self):
        self.ps.update(); self.ss.update()
        for t in self.texts: t.update()
        self.texts=[t for t in self.texts if t.life>0]
    def draw(self, screen, ox=0, oy=0):
        self.ps.draw(screen,ox,oy)
        for t in self.texts: t.draw(screen,ox,oy)
    def text(self,x,y,msg,color=WHITE,size=36): self.texts.append(FloatingText(x,y,msg,color,size))
    def impact(self,x,y,dmg,atype="default"):
        self.text(x,y-30,f"-{dmg}",(255,50,50),48); self.ps.attack(x,y,atype); self.ss.shake(min(15,max(5,dmg//5)),10)
    def heal(self,x,y,amt): self.text(x,y-30,f"+{amt}",(50,255,50),48); self.ps.attack(x,y,"magic")
    def puff(self,x,y): self.ps.puff(x,y)
    def sparkle(self,x,y): self.ps.sparkle(x,y)

# ── Sound ──────────────────────────────────────────────────────────────────────
class Sounds:
    def __init__(self):
        self.sounds={}
        sd=ASSETS_ROOT
        files={
            "jump":os.path.join(sd,"jump.mp3"), "shoot":os.path.join(sd,"shoot.mp3"),
            "shoot_2":os.path.join(sd,"shoot_2.mp3"), "enemy_hit":os.path.join(sd,"enemy_hit.mp3"),
            "win":os.path.join(sd,"win.mp3"), "coin":os.path.join(sd,"coin.mp3"),
            "bgm":os.path.join(sd,"bgm.mp3"), "santa_laugh":os.path.join(sd,"santa_laugh.mp3"),
            "player_ouch":os.path.join(sd,"player_ouch.mp3"),
            "player_death":os.path.join(sd,"player_death.mp3"),
            "heal":os.path.join(sd,"heal_success.mp3"),
        }
        self.bgm=files["bgm"]
        for name,path in files.items():
            if name=="bgm": continue
            try:
                if os.path.exists(path):
                    self.sounds[name]=pygame.mixer.Sound(path)
                    self.sounds[name].set_volume(.8 if name=="heal" else .5)
            except: pass

    def play(self,name):
        if name in self.sounds:
            try: self.sounds[name].play()
            except: pass

    def play_music(self):
        if os.path.exists(self.bgm):
            try: pygame.mixer.music.load(self.bgm); pygame.mixer.music.set_volume(.4); pygame.mixer.music.play(-1)
            except: pass

    def stop_music(self): pygame.mixer.music.stop()

# ── Projectile ─────────────────────────────────────────────────────────────────
class Projectile(pygame.sprite.Sprite):
    def __init__(self,x,y,direction,weapon,level_w):
        super().__init__()
        self.frames=weapon.get("projectile_frames",[]); self.fi=self.ft=0; self.dir=direction; self.level_w=level_w
        self.image=(self.frames[0] if self.frames else weapon["projectile_image"]).copy()
        if direction<0: self.image=pygame.transform.flip(self.image,True,False)
        self.rect=self.image.get_rect(center=(x,y))
        self.vx=direction*weapon["speed"]; self.vy=weapon.get("gravity",0)
        self.life=weapon.get("lifetime",100); self.damage=weapon.get("damage",50)
        self.gravity=weapon.get("has_gravity",False)

    def update(self):
        if self.frames:
            self.ft+=1
            if self.ft>=4:
                self.ft=0; self.fi=(self.fi+1)%len(self.frames)
                f=self.frames[self.fi]
                self.image=pygame.transform.flip(f,True,False) if self.dir<0 else f
        self.rect.x+=self.vx
        if self.gravity: self.vy+=.3; self.rect.y+=self.vy
        self.life-=1
        if self.life<=0 or self.rect.x<0 or self.rect.x>self.level_w or self.rect.y>SCREEN_H: self.kill()

# ── Player ─────────────────────────────────────────────────────────────────────
class Player(pygame.sprite.Sprite):
    def __init__(self,x,y,level_w,snd=None):
        super().__init__()
        self.snd=snd; self.anims=load_cyborg_anims(); self.action="idle"
        self.fi=self.ft=self.atk=0; self.level_w=level_w
        fb=pygame.Surface((40,50)); fb.fill(RED)
        self.image=self.anims["idle"][0] if self.anims["idle"] else fb
        self.rect=self.image.get_rect(topleft=(x,y))
        self.px,self.py=float(x),float(y); self.vx=self.vy=0.0
        self.on_ground=False; self.facing_right=True
        self.accel=.5; self.max_spd=5; self.friction=.85; self.air_ctrl=.2
        self.coyote=self.jbuf=0; self.prev_jump=False; self.jumps=2; self.just_jumped=False
        self.score=0; self.hp=self.max_hp=100; self.lives=3; self.game_over=False
        self.inv_timer=0; self.inv_dur=60; self.shoot_cd=0; self.cur_wpn=0; self.weapons=[]
        self.gun_vis=True; self.gun_imgs=[]
        if os.path.exists(PLAYER_GUN_PATH):  self.gun_imgs.append(load_image(PLAYER_GUN_PATH,(64,24)))
        if os.path.exists(SECOND_GUN_PATH): self.gun_imgs.append(load_image(SECOND_GUN_PATH,(64,24)))
        self.gun=self.gun_imgs[0] if self.gun_imgs else None
        self.anchor={"idle":(.62,.60),"run":(.62,.62),"jump":(.60,.62),"attack":(.64,.62)}

    def _die(self):
        if self.snd: self.snd.play("player_death")
        self.lives-=1
        if self.lives>0: self.respawn()
        else: self.game_over=True

    def respawn(self):
        self.hp=self.max_hp; self.px=100.0; self.py=450.0
        self.rect.topleft=(100,450); self.vx=self.vy=0
        self.on_ground=True; self.jumps=2; self.jbuf=self.coyote=0
        self.prev_jump=True; self.inv_timer=90
        self.set_action("idle"); self.fi=self.ft=0
        if self.score>0: self.score=max(0,self.score-20)

    def take_damage(self,amt):
        if self.inv_timer>0 or self.game_over: return False
        self.hp-=amt; self.inv_timer=self.inv_dur
        if self.snd: self.snd.play("player_ouch" if self.hp>0 else "player_death")
        if self.hp<=0: self._die()
        return True

    def shoot(self):
        if self.shoot_cd or not self.weapons or not self.gun_vis: return None
        d=1 if self.facing_right else -1
        w=self.weapons[self.cur_wpn]; mx,my=self.muzzle()
        p=Projectile(mx,my,d,w,self.level_w)
        self.shoot_cd=w.get("cooldown",20)
        if self.anims["attack"]: self.atk=10
        if self.snd: self.snd.play("shoot_2" if self.cur_wpn==1 else "shoot")
        return p

    def muzzle(self):
        ax,ay=self.anchor.get(self.action,(.62,.60))
        hx=self.rect.x+int(self.rect.width*ax); hy=self.rect.y+int(self.rect.height*ay)
        if not self.gun: return hx,hy
        gw,gh=self.gun.get_size(); gxi,gyi=int(gw*.25),int(gh*.55)
        gx=(hx-gxi) if self.facing_right else (hx-(gw-gxi))
        return (gx+int(gw*.95),(hy-gyi)+int(gh*.45)) if self.facing_right else (gx+int(gw*.05),(hy-gyi)+int(gh*.45))

    def draw_gun(self,screen,cam):
        if not self.gun_vis or not self.gun: return
        ax,ay=self.anchor.get(self.action,(.62,.60))
        hx=self.rect.x+int(self.rect.width*ax); hy=self.rect.y+int(self.rect.height*ay)
        gw,gh=self.gun.get_size(); gxi,gyi=int(gw*.25),int(gh*.55)
        gx=(hx-gxi) if self.facing_right else (hx-(gw-gxi))
        g=self.gun if self.facing_right else pygame.transform.flip(self.gun,True,False)
        screen.blit(g,(gx-cam,hy-gyi))

    def switch_weapon(self,idx):
        if 0<=idx<len(self.weapons):
            self.cur_wpn=idx
            if self.gun_imgs and idx<len(self.gun_imgs): self.gun=self.gun_imgs[idx]

    def set_action(self,a):
        if self.action!=a: self.action=a; self.fi=self.ft=0

    def animate(self):
        frames=self.anims.get(self.action,[])
        if not frames: return
        self.ft+=1
        if self.ft>=6: self.ft=0; self.fi=(self.fi+1)%len(frames)
        f=frames[self.fi]
        if not self.facing_right: f=pygame.transform.flip(f,True,False)
        self.image=f

    def update(self,platforms):
        if self.game_over: return
        if self.inv_timer>0: self.inv_timer-=1
        self.vy=min(self.vy+.8,15)

        keys=pygame.key.get_pressed(); move=0
        if keys[pygame.K_LEFT]  or keys[pygame.K_a]: self.facing_right=False; move=-1
        if keys[pygame.K_RIGHT] or keys[pygame.K_d]: self.facing_right=True;  move=1

        acc=self.accel if self.on_ground else self.accel*self.air_ctrl
        if move:
            self.vx+=move*acc; self.vx=max(-self.max_spd,min(self.max_spd,self.vx))
        else:
            self.vx*=self.friction if self.on_ground else .98
            if abs(self.vx)<.1: self.vx=0

        if self.shoot_cd>0: self.shoot_cd-=1
        self.px+=self.vx; self.rect.x=round(self.px)
        oldy=self.py; self.py+=self.vy; self.rect.y=round(self.py)
        self.on_ground=False

        for p in platforms:
            if self.rect.colliderect(p.rect):
                if self.vy>0 and self.rect.bottom<=p.rect.top+20:
                    self.rect.bottom=p.rect.top; self.py=float(self.rect.y)
                    self.vy=0; self.on_ground=True; self.jumps=2
                elif self.vy<0 and oldy>=p.rect.bottom-15:
                    self.rect.top=p.rect.bottom; self.py=float(self.rect.y); self.vy=0
                    if hasattr(p,"trigger_open"): p.trigger_open=True
                if self.on_ground and hasattr(p,"trigger_open"): p.trigger_open=True

        jp=keys[pygame.K_SPACE] or keys[pygame.K_UP] or keys[pygame.K_w]
        if jp and not self.prev_jump: self.jbuf=8
        if self.on_ground: self.coyote=8; self.jumps=2
        else: self.coyote=max(0,self.coyote-1)
        if self.jbuf>0: self.jbuf-=1

        if self.jbuf>0 and self.coyote>0 and self.jumps>0:
            self.vy=-15; self.jbuf=self.coyote=0; self.jumps-=1; self.just_jumped=True
            if self.snd: self.snd.play("jump")
        elif jp and not self.prev_jump and not self.on_ground and self.jumps>0:
            self.vy=-15; self.jumps-=1; self.just_jumped=True
            if self.snd: self.snd.play("jump")

        if not jp and self.prev_jump and self.vy<0: self.vy*=.5
        self.prev_jump=jp
        self.px=max(0.0,min(self.px,float(self.level_w-self.rect.width))); self.rect.x=int(self.px)
        if self.py>SCREEN_H+100: self._die(); return

        if self.atk>0: self.atk-=1
        if   self.atk>0 and self.anims["attack"]: self.set_action("attack")
        elif not self.on_ground and self.anims["jump"]: self.set_action("jump")
        elif self.vx!=0 and self.anims["run"]:    self.set_action("run")
        else:                                      self.set_action("idle")
        self.animate()

# ── Game sprites ───────────────────────────────────────────────────────────────
class Platform(pygame.sprite.Sprite):
    def __init__(self,x,y,w,h,t="grass"):
        super().__init__()
        self.image=pygame.Surface((w,h))
        if t=="grass":
            self.image.fill(DARK_BROWN); pygame.draw.rect(self.image,BROWN,(0,0,w,h-10))
            for i in range(0,w,20): pygame.draw.circle(self.image,SNOW_WHITE,(i,5),8)
        elif t=="ice":
            self.image.fill((200,230,255)); pygame.draw.rect(self.image,(150,200,255),(5,5,w-10,h-10))
        elif t=="candy_cane":
            sw=14
            for py in range(0,h,sw):
                for px in range(0,w,sw):
                    pygame.draw.rect(self.image,(220,20,60) if ((px+py)//sw)%2==0 else (255,250,250),(px,py,sw,sw))
            for j in range(0,w,14): pygame.draw.circle(self.image,(255,250,250),(j,6),5)
        self.rect=self.image.get_rect(topleft=(x,y))

class Coin(pygame.sprite.Sprite):
    def __init__(self,x,y,spawned=False):
        super().__init__()
        self.image=pygame.Surface((25,25),pygame.SRCALPHA)
        pygame.draw.circle(self.image,GOLD,(12,12),12); pygame.draw.circle(self.image,(255,223,0),(12,12),8)
        self.rect=self.image.get_rect(center=(x,y)); self.offset=random.uniform(0,math.pi*2)
        self.oy=self.rect.y; self.vy=-8 if spawned else 0; self.grav=.4 if spawned else 0
    def update(self,platforms=None):
        if self.grav:
            self.vy+=self.grav; self.rect.y+=self.vy
            if platforms:
                for p in platforms:
                    if self.rect.colliderect(p.rect) and self.vy>0:
                        self.rect.bottom=p.rect.top; self.vy=self.grav=0; self.oy=self.rect.y
        else: self.offset+=.1; self.rect.y=self.oy+int(math.sin(self.offset)*5)

class Gift(pygame.sprite.Sprite):
    def __init__(self,x,y):
        super().__init__()
        self.image=pygame.Surface((30,30),pygame.SRCALPHA)
        pygame.draw.rect(self.image,(220,20,60),(4,10,22,18)); pygame.draw.rect(self.image,(255,215,0),(13,10,4,18))
        pygame.draw.rect(self.image,(255,215,0),(4,17,22,4));  pygame.draw.circle(self.image,(255,215,0),(15,10),5,2)
        self.rect=self.image.get_rect(center=(x,y)); self.vy=-8; self.grav=.4
    def update(self,platforms):
        self.vy+=self.grav; self.rect.y+=self.vy
        for p in platforms:
            if self.rect.colliderect(p.rect) and self.vy>0: self.rect.bottom=p.rect.top; self.vy=0

class GiftBox(pygame.sprite.Sprite):
    def __init__(self,x,y,content="gift"):
        super().__init__()
        self.content=content; w,h=48,40
        self.closed=pygame.Surface((w,h),pygame.SRCALPHA)
        pygame.draw.rect(self.closed,(180,20,30),(2,8,w-4,h-8)); pygame.draw.rect(self.closed,(255,215,0),(w//2-4,8,8,h-8))
        pygame.draw.rect(self.closed,(255,215,0),(2,h//2+2,w-4,8)); pygame.draw.rect(self.closed,(200,30,40),(0,0,w,10))
        self.opened_img=pygame.Surface((w,h),pygame.SRCALPHA)
        pygame.draw.rect(self.opened_img,(100,100,105),(2,12,w-4,h-12)); pygame.draw.rect(self.opened_img,(180,20,30),(0,0,w,6))
        self.image=self.closed; self.rect=self.image.get_rect(topleft=(x,y))
        self.opened=False; self.trigger_open=False

class HealthPickup(pygame.sprite.Sprite):
    def __init__(self,x,y,spawned=False):
        super().__init__()
        path=os.path.join(ASSETS_ROOT,"health_potion.png")
        if os.path.exists(path):
            try: self.image=pygame.transform.scale(pygame.image.load(path).convert_alpha(),(30,30))
            except: self.image=pygame.Surface((30,30)); self.image.fill(RED)
        else:
            self.image=pygame.Surface((30,30),pygame.SRCALPHA)
            pygame.draw.circle(self.image,RED,(10,10),8); pygame.draw.circle(self.image,RED,(20,10),8)
            pygame.draw.polygon(self.image,RED,[(2,12),(28,12),(15,28)])
        self.rect=self.image.get_rect(center=(x,y)); self.heal=30
        self.vy=-8 if spawned else 0; self.grav=.4 if spawned else 0
    def update(self,platforms=None):
        if self.grav:
            self.vy+=self.grav; self.rect.y+=self.vy
            if platforms:
                for p in platforms:
                    if self.rect.colliderect(p.rect) and self.vy>0: self.rect.bottom=p.rect.top; self.vy=self.grav=0

class Enemy(pygame.sprite.Sprite):
    def __init__(self,x,y,move_range=100,frames=None):
        super().__init__()
        self.frames=frames or []; self.fi=self.ft=0; self.facing_right=True
        self.start_x=x; self.move_range=move_range; self.vx=2
        if self.frames: self.image=self.frames[0]
        else:
            self.image=pygame.Surface((35,35),pygame.SRCALPHA)
            pygame.draw.circle(self.image,WHITE,(17,25),12); pygame.draw.circle(self.image,WHITE,(17,12),8)
            pygame.draw.circle(self.image,(50,50,50),(13,10),2); pygame.draw.circle(self.image,(50,50,50),(21,10),2)
            pygame.draw.polygon(self.image,(255,140,0),[(17,12),(17,14),(22,13)])
        self.rect=self.image.get_rect(topleft=(x,y))
    def update(self):
        self.rect.x+=self.vx
        if self.rect.x>self.start_x+self.move_range or self.rect.x<self.start_x-self.move_range:
            self.vx*=-1; self.facing_right=self.vx>0
        if self.frames:
            self.ft+=1
            if self.ft>=8: self.ft=0; self.fi=(self.fi+1)%len(self.frames)
            f=self.frames[self.fi]
            self.image=pygame.transform.flip(f,True,False) if not self.facing_right else f

class Snowflake(pygame.sprite.Sprite):
    def __init__(self):
        super().__init__()
        self.image=pygame.Surface((6,6),pygame.SRCALPHA)
        pygame.draw.circle(self.image,WHITE,(3,3),3)
        self.rect=self.image.get_rect(topleft=(random.randint(0,SCREEN_W),random.randint(-50,-10)))
        self.speed=random.uniform(1,3)
    def update(self):
        self.rect.y+=self.speed
        if self.rect.y>SCREEN_H: self.rect.y=random.randint(-50,-10); self.rect.x=random.randint(0,SCREEN_W)

# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    screen=pygame.display.set_mode((SCREEN_W,SCREEN_H))
    pygame.display.set_caption("Christmas Platformer - Level 1")
    clock=pygame.time.Clock()

    platforms=pygame.sprite.Group(); coins=pygame.sprite.Group()
    enemies=pygame.sprite.Group();   snowflakes=pygame.sprite.Group()
    projectiles=pygame.sprite.Group(); health_pickups=pygame.sprite.Group()
    gift_boxes=pygame.sprite.Group();  gifts=pygame.sprite.Group()

    snd=Sounds(); snd.stop_music()
    fx=Effects(); weapons=load_weapons()

    bg_path=CUSTOM_BG_PATH if os.path.exists(CUSTOM_BG_PATH) else os.path.join(ASSETS_ROOT,"BG.png")
    background=load_image(bg_path,(SCREEN_W,SCREEN_H))

    cam_x=0; draw_cam=0; level_w=6000; goal_x=4500; hi=load_high_score()
    player=Player(100,510,level_w,snd=snd); player.weapons=weapons

    plat_data=[
        (0,550,400,40,"grass"),(550,550,250,40,"candy_cane"),(950,530,200,40,"grass"),
        (1300,500,250,40,"candy_cane"),(1700,530,180,40,"grass"),(2000,550,300,40,"grass"),
        (720,455,160,40,"grass"),(1180,435,160,40,"grass"),(1520,418,180,40,"grass"),
        (2210,455,160,40,"grass"),(2680,442,160,40,"grass"),(3420,428,180,40,"grass"),
        (2450,550,250,40,"candy_cane"),(2850,530,200,40,"grass"),(3200,500,250,40,"grass"),
        (3600,530,180,40,"grass"),(3900,550,600,40,"grass"),(4350,550,350,40,"grass"),
        (4800,550,300,40,"grass"),(5200,530,250,40,"grass"),(5550,550,350,40,"grass"),(5950,550,400,40,"grass"),
    ]
    coin_pos=[
        (80,528),(200,528),(320,528),(650,528),(800,433),(1260,413),(1610,396),(2290,433),(2760,420),
        (3510,406),(1020,508),(1355,478),(1425,478),(1495,478),(1780,508),(2120,528),(2560,528),
        (2930,508),(3260,478),(3340,478),(3680,508),(4020,528),(4420,528),(4520,528),(4900,528),(5300,508),
    ]
    enemy_data=[(200,480,100,"ancient_mech"),(675,480,90,"frost_ooze"),(1050,460,80,"magic_bear"),
                (1425,430,100,"ancient_mech"),(2150,480,120,"frost_ooze"),(2575,480,100,"magic_bear"),
                (3325,430,100,"ancient_mech"),(4150,480,140,"frost_ooze")]
    hp_pos=[(850,300),(1900,350),(3300,350)]
    box_data=[(600,420,"health"),(1400,380,"health"),(2500,420,"coin"),(3700,400,"health")]

    def build_level():
        for g in [platforms,coins,enemies,health_pickups,gift_boxes,gifts,projectiles]:
            for s in list(g): s.kill()
        for x,y,w,h,t in plat_data: platforms.add(Platform(x,y,w,h,t))
        for x,y in coin_pos: coins.add(Coin(x,y))
        for x,y,r,t in enemy_data: enemies.add(Enemy(x,y,r,frames=load_enemy_frames(t)))
        for x,y in hp_pos: health_pickups.add(HealthPickup(x,y))
        for x,y,c in box_data:
            b=GiftBox(x,y,c); gift_boxes.add(b); platforms.add(b)
        player.rect.topleft=(100,450); player.px=100.0; player.py=450.0; player.vx=player.vy=0

    for _ in range(50): snowflakes.add(Snowflake())
    build_level(); snd.play_music()

    fsm=pygame.font.Font(None,20); fmd=pygame.font.Font(None,30); flg=pygame.font.Font(None,42)
    heart=pygame.Surface((18,18),pygame.SRCALPHA)
    pygame.draw.circle(heart,RED,(5,6),5); pygame.draw.circle(heart,RED,(13,6),5)
    pygame.draw.polygon(heart,RED,[(0,8),(9,18),(18,8)])

    running=True; paused=False; level_won=False; restart=False

    while running:
        clock.tick(FPS)
        game_over=player.game_over

        menu_rects=[]
        if paused or level_won or game_over:
            cx,cy=SCREEN_W//2,SCREEN_H//2
            opts=["Resume","Restart","Quit"] if paused else (["Continue","Restart","Quit"] if level_won else ["Restart","Quit"])
            for i,opt in enumerate(opts):
                ry=cy+i*60 if paused else cy+80+i*60
                menu_rects.append((opt,pygame.Rect(cx-100,ry,200,45)))

        for event in pygame.event.get():
            if event.type==pygame.QUIT: running=False
            elif event.type==pygame.KEYDOWN:
                if   event.key==pygame.K_g: player.gun_vis=not player.gun_vis
                elif event.key==pygame.K_1: player.switch_weapon(0)
                elif event.key==pygame.K_2: player.switch_weapon(1)
                elif event.key in(pygame.K_x,pygame.K_f):
                    p=player.shoot()
                    if p:
                        projectiles.add(p)
                        fx.ps.attack(p.rect.x if p.vx>0 else p.rect.right,p.rect.centery,"fire")
                        fx.ss.shake(2,5)
                elif event.key == pygame.K_ESCAPE: running=False
                elif event.key == pygame.K_q:
                    pygame.quit()
                    subprocess.run([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py"])
                    sys.exit()
                elif event.key==pygame.K_p: paused=not paused
                elif event.key==pygame.K_r: running=False; restart=True
            elif event.type==pygame.MOUSEBUTTONDOWN and event.button==1 and (paused or level_won or game_over):
                for i,(lbl,rect) in enumerate(menu_rects):
                    if rect.collidepoint(event.pos):
                        if paused:
                            if i==0: paused=False
                            elif i==1: running=False; restart=True
                            else:
                                pygame.quit()
                                subprocess.run([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py"])
                                sys.exit()
                        else:
                            if level_won:
                                if i==0:
                                    pygame.quit()
                                    subprocess.run([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py", "--continue-story"])
                                    sys.exit()
                                elif i==1: running=False; restart=True
                                else:
                                    pygame.quit()
                                    subprocess.run([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py"])
                                    sys.exit()
                            else:
                                if i==0: running=False; restart=True
                                else:
                                    pygame.quit()
                                    subprocess.run([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py"])
                                    sys.exit()
                        break

        # Update
        if not paused and not level_won and not game_over:
            player.update(platforms)
            if player.just_jumped: fx.sparkle(player.rect.centerx,player.rect.bottom); player.just_jumped=False
            if random.random()<.0002 and "santa_laugh" in snd.sounds: snd.play("santa_laugh")

            coins.update(platforms); enemies.update(); snowflakes.update()
            projectiles.update(); health_pickups.update(platforms); gifts.update(platforms); fx.update()

            target=max(0,min(player.rect.x-SCREEN_W//3,level_w-SCREEN_W))
            cam_x+=(target-cam_x)*.12; draw_cam=int(cam_x)

            if player.rect.x>=goal_x and not level_won:
                level_won=True; snd.stop_music(); snd.play("win")

            for c in pygame.sprite.spritecollide(player,coins,True):
                player.score+=10; snd.play("coin"); fx.text(c.rect.centerx,c.rect.centery-20,"+10",GOLD,24)

            for p in list(projectiles):
                for e in pygame.sprite.spritecollide(p,enemies,True):
                    player.score+=p.damage; snd.play("enemy_hit")
                    fx.impact(e.rect.centerx,e.rect.centery,int(p.damage),"fire")
                    fx.puff(e.rect.centerx,e.rect.centery); p.kill()

            for box in gift_boxes:
                if not box.opened and box.trigger_open:
                    box.opened=True; box.image=box.opened_img
                    if   box.content=="health": item=HealthPickup(box.rect.centerx,box.rect.top,spawned=True); health_pickups.add(item)
                    elif box.content=="coin":   item=Coin(box.rect.centerx,box.rect.top,spawned=True); coins.add(item)
                    else:                       item=Gift(box.rect.centerx,box.rect.top); gifts.add(item)
                    snd.play("coin"); fx.puff(box.rect.centerx,box.rect.top)

            for g in pygame.sprite.spritecollide(player,gifts,True):
                player.score+=100; snd.play("coin")
                fx.text(g.rect.centerx,g.rect.centery-20,"+100 Gift!",GOLD,28)
                fx.ps.attack(g.rect.centerx,g.rect.centery,"fire")

            for pk in pygame.sprite.spritecollide(player,health_pickups,True):
                player.hp=min(player.hp+pk.heal,player.max_hp)
                snd.play("heal"); fx.heal(player.rect.centerx,player.rect.centery,pk.heal)

            if not player.game_over and pygame.sprite.spritecollide(player,enemies,False):
                player.take_damage(20)

            if player.game_over and not game_over: snd.stop_music()

        # Draw
        if background:
            bg_x = -(draw_cam * 0.3) % SCREEN_W
            screen.blit(background, (bg_x, 0))
            screen.blit(background, (bg_x - SCREEN_W, 0))
        else:
            screen.fill(SKY_BLUE)
        snowflakes.draw(screen)

        for s in list(platforms)+list(coins)+list(enemies)+list(health_pickups)+list(gift_boxes)+list(gifts)+list(projectiles):
            screen.blit(s.image,(s.rect.x-draw_cam,s.rect.y))

        if player.inv_timer%10<5:
            screen.blit(player.image,(player.rect.x-draw_cam,player.rect.y))
            player.draw_gun(screen,draw_cam)

        gxs=goal_x-draw_cam
        if -100<gxs<SCREEN_W+100:
            pygame.draw.rect(screen,DARK_BROWN,(gxs,480,10,70))
            pygame.draw.polygon(screen,RED,[(gxs+10,480),(gxs+70,505),(gxs+10,530)])
            screen.blit(pygame.font.Font(None,24).render("GOAL",True,WHITE),(gxs+15,495))

        fx.draw(screen,-draw_cam,0)

        # HUD
        hx,hy,hw=14,14,228; hh=340+len(player.weapons)*44
        pygame.draw.rect(screen,(18,20,26),(hx,hy,hw,hh)); pygame.draw.rect(screen,(65,70,90),(hx,hy,hw,hh),2)
        y=hy+20
        screen.blit(fsm.render("HEALTH",True,(140,145,160)),(hx+20,y)); y+=26
        pct=max(0,player.hp/player.max_hp)
        hc=(220,20,60) if pct<.25 else (255,215,0) if pct<.5 else (45,195,65)
        bw=int(pct*184)
        if bw>0: pygame.draw.rect(screen,hc,(hx+22,y+2,bw,14))
        pygame.draw.rect(screen,(85,90,105),(hx+20,y,188,18),1); y+=24
        screen.blit(fmd.render(f"{max(0,player.hp)}/{player.max_hp}",True,SNOW_WHITE),(hx+20,y)); y+=34
        screen.blit(fsm.render("LIVES",True,(140,145,160)),(hx+20,y)); y+=22
        for i in range(max(0,player.lives)): screen.blit(heart,(hx+20+i*22,y))
        y+=28
        pygame.draw.line(screen,(60,65,80),(hx+20,y),(hx+hw-20,y),1); y+=18
        screen.blit(fsm.render("SCORE",True,(140,145,160)),(hx+20,y)); y+=22
        screen.blit(fmd.render(str(player.score),True,GOLD),(hx+20,y)); y+=32
        screen.blit(fsm.render("HIGH SCORE",True,(140,145,160)),(hx+20,y)); y+=22
        screen.blit(fmd.render(str(hi),True,(255,200,100)),(hx+20,y)); y+=38
        pygame.draw.line(screen,(60,65,80),(hx+20,y),(hx+hw-20,y),1); y+=18
        screen.blit(fsm.render("WEAPONS",True,(140,145,160)),(hx+20,y))
        screen.blit(fsm.render("(P:Pause)",True,(100,110,130)),(hx+hw-74,y)); y+=30
        wf=pygame.font.Font(None,24)
        for i,w in enumerate(player.weapons):
            wx,wy=hx+20,y+i*44
            if i==player.cur_wpn: pygame.draw.rect(screen,GOLD,(wx-2,wy-2,hw-36,42),2)
            screen.blit(w.get("icon",w["projectile_image"]),(wx+4,wy+7))
            screen.blit(wf.render(f"{i+1}. {w['name']}",True,WHITE),(wx+48,wy+10))

        # Overlays (pause / game over / win)
        for show,color,title,sub in [
            (paused,    GOLD, "GAME PAUSED", None),
            (game_over, RED,  "GAME OVER", f"Score: {player.score}"),
            (level_won, GOLD, "YOU WIN LEVEL ONE",  "Congratulations, Jack"),
        ]:
            if not show: continue
            dim=pygame.Surface((SCREEN_W,SCREEN_H),pygame.SRCALPHA); dim.fill((0,0,0,200)); screen.blit(dim,(0,0))
            t=pygame.font.Font(None,80 if paused else 100).render(title,True,color)
            screen.blit(t,t.get_rect(center=(SCREEN_W//2,SCREEN_H//2-80)))
            if sub:
                s=pygame.font.Font(None,50).render(sub,True,WHITE)
                screen.blit(s,s.get_rect(center=(SCREEN_W//2,SCREEN_H//2+20)))
            mx,my=pygame.mouse.get_pos()
            for lbl,rect in menu_rects:
                hover=rect.collidepoint(mx,my)
                pygame.draw.rect(screen,(60,70,90) if hover else (40,45,60),rect)
                pygame.draw.rect(screen,color if hover else (100,110,130),rect,2)
                ls=flg.render(lbl,True,WHITE); screen.blit(ls,ls.get_rect(center=rect.center))

        pygame.display.flip()

    if restart: return "restart"
    pygame.quit()

if __name__=="__main__":
    while True:
        if main()!="restart": break