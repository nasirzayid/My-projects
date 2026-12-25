import pygame
import os
import sys
import random
import math
import subprocess
from enum import Enum

# ==========================================
# CONSTANTS & CONFIGURATION
# ==========================================
SCREEN_WIDTH = 1280
SCREEN_HEIGHT = 720
FPS = 60

LEVEL_WIDTH = 8000
LEVEL_HEIGHT = 720

BLACK = (0, 0, 0)
WHITE = (255, 255, 255)
RED = (220, 20, 60)
BLUE = (30, 144, 255)
CYAN = (0, 255, 255)
GREEN = (50, 205, 50)
DARK_GRAY = (50, 50, 50)
PLATFORM_COLOR = (100, 100, 150)
YELLOW = (255, 215, 0)
LADDER_COLOR = (139, 69, 19)

vec = pygame.math.Vector2

class GameState(Enum):
    PLAYING = 1
    PAUSED = 2
    GAME_OVER = 3
    STAGE_CLEARED = 4

# ==========================================
# ASSET MANAGER & CAMERA
# ==========================================
class AssetManager:
    def __init__(self):
        self.base_path = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\Level 2\Assets"
        self.player_anims = {}
        self.hands = {}
        self.guns = {}
        self.effects = {}
        self.bullets = {}
        self.environment = {}
        self.sounds = {}

    def load_all_assets(self):
        self._load_player_animations()
        self._load_hands()
        self._load_guns_and_effects()
        self._load_environment()
        self._load_audio()

    def _get_image(self, path, asset_type="generic", required=True):
        try: 
            return pygame.image.load(path).convert_alpha()
        except Exception:
            if path.endswith(".png"):
                jpg_path = path.replace(".png", ".jpg")
                try: return pygame.image.load(jpg_path).convert_alpha()
                except Exception: pass

            if not required: return None
                
            if asset_type == "player":
                surf = pygame.Surface((64, 64), pygame.SRCALPHA)
                surf.fill((0, 150, 255))
            elif asset_type == "gun":
                surf = pygame.Surface((30, 12), pygame.SRCALPHA)
                surf.fill((150, 150, 150))
                pygame.draw.rect(surf, (0, 0, 0), surf.get_rect(), 1)
            elif asset_type == "bullet":
                surf = pygame.Surface((12, 12), pygame.SRCALPHA)
                pygame.draw.circle(surf, (255, 255, 0), (6, 6), 6)
            else:
                surf = pygame.Surface((32, 32), pygame.SRCALPHA)
                surf.fill((255, 0, 255)) 
            return surf

    def _extract_frames(self, sheet, num_frames):
        fw = sheet.get_width() // num_frames
        if fw < 1: return [sheet] * num_frames 
            
        frames = []
        for i in range(num_frames):
            try: frames.append(sheet.subsurface((i * fw, 0, fw, sheet.get_height())))
            except ValueError: frames.append(sheet)
        return frames

    def _load_player_animations(self):
        anim_data = {"idle": 4, "run": 6, "jump": 4, "double_jump": 6, "climb": 6, "punch": 6, "attack2": 8, "run_attack": 6, "hurt": 2, "death": 6}
        for anim, frames in anim_data.items():
            sheet = self._get_image(os.path.join(self.base_path, "player", f"{anim}.png"), "player")
            self.player_anims[anim] = self._extract_frames(sheet, frames)

    def _load_hands(self):
        for i in range(1, 11): 
            self.hands[i] = self._get_image(os.path.join(self.base_path, "hands", f"{i}.png"), "generic")

    def _load_guns_and_effects(self):
        for t in range(1, 11):
            for ori in [1, 2]: 
                self.guns[f"{t}_{ori}"] = self._get_image(os.path.join(self.base_path, "guns", f"{t}_{ori}.png"), "gun")
            self.bullets[f"{t}_1"] = self._get_image(os.path.join(self.base_path, "bullets", f"{t}.png"), "bullet")
            self.bullets[f"{t}_2"] = self._get_image(os.path.join(self.base_path, "bullets", f"{t}_2.png"), "bullet")

    def _load_environment(self):
        self.environment['texture'] = self._get_image(os.path.join(self.base_path, "texture.png"), required=False)
        self.environment['background'] = self._get_image(os.path.join(self.base_path, "background.png"), required=False)
        self.environment['tree'] = self._get_image(os.path.join(self.base_path, "tree.png"), required=False)
        self.environment['present'] = self._get_image(os.path.join(self.base_path, "present.png"), required=False)

    def _load_audio(self):
        for sfx in ["jump", "shoot", "melee", "hit", "skill", "deliver"]:
            try: self.sounds[sfx] = pygame.mixer.Sound(os.path.join(self.base_path, "audio", f"{sfx}.mp3"))
            except Exception: self.sounds[sfx] = None
        try:
            pygame.mixer.music.load(os.path.join(self.base_path, "audio", "bgm.mp3"))
            pygame.mixer.music.set_volume(0.5)
            pygame.mixer.music.play(-1)
        except Exception: pass 

    def play_sound(self, sound_name):
        if self.sounds.get(sound_name): 
            self.sounds[sound_name].play()

class Camera:
    def __init__(self, width, height):
        self.camera = pygame.Rect(0, 0, width, height)
        self.width = width
        self.height = height

    def apply(self, entity):
        return entity.rect.move(self.camera.topleft)
        
    def apply_rect(self, rect):
        return rect.move(self.camera.topleft)

    def update(self, target):
        x = -target.pos.x + int(SCREEN_WIDTH / 2)
        x = min(0, x) 
        x = max(-(self.width - SCREEN_WIDTH), x) 
        self.camera = pygame.Rect(x, 0, self.width, self.height)

# ==========================================
# VISUAL EFFECTS
# ==========================================
class Snowflake:
    def __init__(self):
        self.x = random.randint(0, SCREEN_WIDTH)
        self.y = random.randint(0, SCREEN_HEIGHT) 
        self.size = random.randint(1, 4)
        self.speed = random.uniform(1, 3)
        self.wind = random.uniform(0.5, 2.0)
        self.color = (255, 255, 255)

    def update(self):
        self.y += self.speed
        self.x += self.wind
        if self.y > SCREEN_HEIGHT:
            self.y = random.randint(-20, -5)
            self.x = random.randint(0, SCREEN_WIDTH)
        if self.x > SCREEN_WIDTH: self.x = 0

    def draw(self, surface):
        pygame.draw.circle(surface, self.color, (int(self.x), int(self.y)), self.size)

class BeamEffect(pygame.sprite.Sprite):
    def __init__(self, x, y, facing_right):
        super().__init__()
        self.timer = 30
        self.facing_right = facing_right
        self.image = pygame.Surface((SCREEN_WIDTH, 60), pygame.SRCALPHA)
        self.rect = self.image.get_rect()
        if facing_right: self.rect.midleft = (x, y)
        else: self.rect.midright = (x, y)

    def update(self):
        self.timer -= 1
        if self.timer <= 0: self.kill()
        else:
            alpha = int((self.timer / 30) * 255)
            self.image.fill((0, 255, 255, alpha))
            pygame.draw.rect(self.image, (255, 255, 255, alpha), (0, 15, SCREEN_WIDTH, 30))

class BlueWaveEffect(pygame.sprite.Sprite):
    def __init__(self, camera_x):
        super().__init__()
        self.timer = 120
        self.circle_count = 50
        self.radius = 40 
        self.frequency = 0.02
        self.y_center = SCREEN_HEIGHT // 2
        self.camera_x = camera_x
        
        self.x = [0 for _ in range(self.circle_count)]
        self.speed = [(8 - i * 0.08) * 4 for i in range(self.circle_count)]
        self.amplitude = [80 + i * 6 for i in range(self.circle_count)]
        self.colors = [self._blue_color(i, self.circle_count) for i in range(self.circle_count)]
        
        self.image = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
        self.rect = self.image.get_rect(topleft=(abs(camera_x), 0))

    def _blue_color(self, i, total):
        ratio = i / total
        r = 0
        g = int(100 + 155 * ratio)
        b = 255
        return (r, g, b, 200)

    def update(self):
        self.timer -= 1
        if self.timer <= 0: self.kill()
        else:
            self.image.fill((0, 0, 0, 0))
            for i in range(self.circle_count):
                self.x[i] += self.speed[i]
                if self.x[i] > SCREEN_WIDTH: self.x[i] = 0
                y_pos = int(self.y_center + self.amplitude[i] * math.cos(self.frequency * self.x[i]))
                pygame.draw.circle(self.image, self.colors[i], (int(self.x[i]), y_pos), self.radius)

# ==========================================
# GAME OBJECTS
# ==========================================
class Platform(pygame.sprite.Sprite):
    def __init__(self, assets, x, y, width, height):
        super().__init__()
        self.image = pygame.Surface((width, height), pygame.SRCALPHA)
        texture = assets.environment.get('texture')
        
        if texture:
            aspect_ratio = texture.get_width() / texture.get_height()
            tex_w = max(1, int(height * aspect_ratio))
            tex_scaled = pygame.transform.scale(texture, (tex_w, height))
            for i in range(0, width, tex_w): self.image.blit(tex_scaled, (i, 0))
            dark_overlay = pygame.Surface((width, height), pygame.SRCALPHA)
            dark_overlay.fill((0, 0, 0, 120)) 
            self.image.blit(dark_overlay, (0, 0))
        else:
            self.image.fill(PLATFORM_COLOR)
            pygame.draw.rect(self.image, WHITE, self.image.get_rect(), 2)
            
        self.rect = self.image.get_rect(topleft=(x, y))
        ratio = x / LEVEL_WIDTH
        self.elite_chance = max(0.1, 0.8 - (ratio * 0.7)) 
        self.max_enemies = min(5, max(2, int(ratio * 4) + 2)) 
        self.current_enemies = 0

class Ladder(pygame.sprite.Sprite):
    def __init__(self, x, y, height):
        super().__init__()
        self.image = pygame.Surface((40, height), pygame.SRCALPHA)
        self.image.fill((LADDER_COLOR[0], LADDER_COLOR[1], LADDER_COLOR[2], 150))
        for i in range(10, height, 20): pygame.draw.rect(self.image, WHITE, (5, i, 30, 4))
        self.rect = self.image.get_rect(midtop=(x, y))

class DeliveryPoint(pygame.sprite.Sprite):
    def __init__(self, assets, x, y):
        super().__init__()
        
        # Load and Scale Tree Image
        tree_tex = assets.environment.get('tree')
        if tree_tex:
            self.tree_img = pygame.transform.scale(tree_tex, (120, 160))
        else:
            self.tree_img = pygame.Surface((120, 160))
            self.tree_img.fill((0, 100, 0)) # Dark green placeholder
            
        # Load and Scale Present Image
        pres_tex = assets.environment.get('present')
        if pres_tex:
            self.pres_img = pygame.transform.scale(pres_tex, (30, 30))
        else:
            self.pres_img = pygame.Surface((30, 30))
            self.pres_img.fill((255, 0, 0)) # Red placeholder

        self.image = self.tree_img.copy()
        self.rect = self.image.get_rect(midbottom=(x, y))
        self.delivered = False

    def deliver(self):
        self.delivered = True
        # Stamp the present onto the bottom center of the tree image
        pres_rect = self.pres_img.get_rect(midbottom=(self.image.get_width()//2, self.image.get_height()))
        self.image.blit(self.pres_img, pres_rect)

class GoalZone(pygame.sprite.Sprite):
    def __init__(self, x, y):
        super().__init__()
        self.image = pygame.Surface((150, 100), pygame.SRCALPHA)
        self.image.fill((0, 255, 255, 100))
        pygame.draw.rect(self.image, WHITE, self.image.get_rect(), 4)
        self.rect = self.image.get_rect(midbottom=(x, y))

class DroppedGun(pygame.sprite.Sprite):
    def __init__(self, assets, x, y, gun_type):
        super().__init__()
        self.type = gun_type
        self.image = assets.guns.get(f"{gun_type}_1", pygame.Surface((20, 10)))
        self.rect = self.image.get_rect(midbottom=(x, y))

class Bullet(pygame.sprite.Sprite):
    def __init__(self, assets, x, y, direction, gun_type):
        super().__init__()
        is_diag = direction.x != 0 and direction.y > 0
        sprite_key = f"{gun_type}_2" if is_diag else f"{gun_type}_1"
        self.image = assets.bullets.get(sprite_key)
        
        if direction.x < 0: self.image = pygame.transform.flip(self.image, True, False)
        elif direction.x == 0 and direction.y < 0: self.image = pygame.transform.rotate(self.image, 90)
        elif direction.x == 0 and direction.y > 0: self.image = pygame.transform.rotate(self.image, -90)

        self.rect = self.image.get_rect(center=(x, y))
        self.pos = vec(x, y)
        self.start_pos = vec(x, y)
        self.vel = direction * 15
        self.damage = 100 if gun_type > 5 else 50

    def update(self):
        self.pos += self.vel
        self.rect.center = self.pos
        if self.pos.distance_to(self.start_pos) > 1500: self.kill()

class Enemy(pygame.sprite.Sprite):
    def __init__(self, assets, platform, is_elite, enemy_bullets):
        super().__init__()
        self.assets = assets
        self.is_elite = is_elite
        self.platform = platform
        self.enemy_bullets = enemy_bullets
        
        self.gun_type = random.randint(6, 10) if is_elite else random.randint(1, 5)
        self.attack_cooldown = 60 if is_elite else 100
        
        self.cost = 2 if is_elite else 1
        self.platform.current_enemies += self.cost
        self.color_tint = (50, 50, 50) if is_elite else (0, 0, 139) 
        
        self.state = "run"
        self.frame_index = 0
        self.animation_speed = 0.15
        self.facing_right = True
        
        self.image = self._get_tinted_frame()
        img_w, img_h = self.image.get_size()
        self.rect = pygame.Rect(0, 0, max(1, img_w * 0.5), img_h)
        self.rect.midbottom = (platform.rect.centerx, platform.rect.top)
        
        self.pos = vec(self.rect.midbottom)
        self.vel = vec(1.5 if not is_elite else 2.0, 0)
        
        self.max_health = 350 if is_elite else 125
        self.health = self.max_health
        self.attack_timer = 0
        self.dead_timer = 0

    def _get_tinted_frame(self):
        frames = self.assets.player_anims.get(self.state, self.assets.player_anims["idle"])
        idx = min(int(self.frame_index), len(frames) - 1)
        frame = frames[idx].copy()
        frame.fill(self.color_tint, special_flags=pygame.BLEND_RGB_MULT)
        if self.is_elite: frame = pygame.transform.scale(frame, (int(frame.get_width() * 1.2), int(frame.get_height() * 1.2)))
        if not self.facing_right: frame = pygame.transform.flip(frame, True, False)
        return frame

    def _animate(self):
        frames = self.assets.player_anims.get(self.state, self.assets.player_anims["idle"])
        self.frame_index += self.animation_speed
        if self.frame_index >= len(frames):
            if self.state == "death": self.frame_index = len(frames) - 1
            else: self.frame_index = 0
                
        self.image = self._get_tinted_frame()
        old_midbottom = self.rect.midbottom
        img_w, img_h = self.image.get_size()
        self.rect = pygame.Rect(0, 0, max(1, img_w * 0.5), img_h)
        self.rect.midbottom = old_midbottom

    def update(self, player):
        if self.state == "death":
            self.dead_timer -= 1
            self._animate()
            if self.dead_timer <= 0:
                self.platform.current_enemies -= self.cost
                self.kill()
            return

        self._logic(player)
        
        if self.state == "run":
            self.pos.x += self.vel.x
            if self.pos.x > self.platform.rect.right - self.rect.width/2:
                self.pos.x = self.platform.rect.right - self.rect.width/2
                self.vel.x *= -1
                self.facing_right = False
            elif self.pos.x < self.platform.rect.left + self.rect.width/2:
                self.pos.x = self.platform.rect.left + self.rect.width/2
                self.vel.x *= -1
                self.facing_right = True

        self.rect.midbottom = self.pos
        self._animate()

    def _shoot(self):
        dir_vec = vec(1, 0) if self.facing_right else vec(-1, 0)
        bx = self.rect.right if self.facing_right else self.rect.left
        self.enemy_bullets.add(Bullet(self.assets, bx, self.rect.centery, dir_vec, self.gun_type))
        self.assets.play_sound("shoot")
        self.attack_timer = self.attack_cooldown

    def _logic(self, player):
        same_platform = abs(player.pos.y - self.pos.y) < 20
        self.state = "run" 
        if self.attack_timer > 0: self.attack_timer -= 1

        if same_platform and player.health > 0:
            dist = abs(player.pos.x - self.pos.x)
            if dist < 500:
                if self.is_elite:
                    if self.platform.rect.left <= player.pos.x <= self.platform.rect.right:
                        self.state = "run_attack"
                        self.facing_right = player.pos.x > self.pos.x
                        if self.attack_timer <= 0: self._shoot()
                else:
                    x_dist = player.pos.x - self.pos.x
                    if (self.facing_right and 0 < x_dist < 400) or (not self.facing_right and -400 < x_dist < 0):
                        self.state = "run_attack"
                        if self.attack_timer <= 0: self._shoot()

    def take_damage(self, amount):
        if self.state == "death": return False
        self.health -= amount
        if self.health <= 0:
            self.state = "death"
            self.frame_index = 0
            self.dead_timer = 180
            return True
        return False

    def draw(self, surface, camera):
        img_rect = self.image.get_rect(center=self.rect.center)
        cam_rect = camera.apply_rect(img_rect)
        surface.blit(self.image, cam_rect)
        if self.state != "death":
            gun_img = self.assets.guns.get(f"{self.gun_type}_1")
            if gun_img:
                if not self.facing_right: gun_img = pygame.transform.flip(gun_img, True, False)
                gun_x = cam_rect.right if self.facing_right else cam_rect.left - gun_img.get_width()
                surface.blit(gun_img, (gun_x, cam_rect.centery - gun_img.get_height()//2))

            hp_ratio = max(0, self.health / self.max_health)
            pygame.draw.rect(surface, RED, (cam_rect.left, cam_rect.top - 10, cam_rect.width, 5))
            pygame.draw.rect(surface, GREEN, (cam_rect.left, cam_rect.top - 10, cam_rect.width * hp_ratio, 5))

class Player(pygame.sprite.Sprite):
    def __init__(self, assets, x, y, bullet_group):
        super().__init__()
        self.assets = assets
        self.bullet_group = bullet_group
        
        self.max_health = 1000
        self.health = self.max_health
        self.max_energy = 300
        self.energy = 0
        self.energy_timer = 0
        
        self.state = "idle"
        self.frame_index = 0
        self.animation_speed = 0.15
        self.image = self.assets.player_anims[self.state][self.frame_index]
        self.facing_right = True
        self.aim_dir = vec(1, 0)
        
        img_w, img_h = self.image.get_size()
        self.rect = pygame.Rect(0, 0, max(1, img_w * 0.5), img_h)
        self.rect.midbottom = (x, y)
        
        self.pos = vec(x, y)
        self.vel = vec(0, 0)
        self.acc = vec(0, 0)
        
        self.JUMP_POWER = -12
        self.GRAVITY = 0.6
        self.FRICTION = -0.12
        self.jump_count = 0
        self.max_jumps = 2
        self.on_ladder = False

        self.guns = [{"type": 1, "ammo": 5, "max": 10}]
        self.current_gun_idx = 0
        self.is_meleeing = False
        self.melee_timer = 0
        self.melee_hitbox = None
        self.melee_hit_enemies = set()
        self.invuln_timer = 0
        
        self.cheat_mode = False

    def update(self, keys, platforms, ladders):
        self._check_ladders(ladders)
        self._handle_input(keys)
        self._apply_physics(platforms)
        self._update_energy()
        self._animate()
        
        if self.pos.y > SCREEN_HEIGHT + 200:
            self.health = 0 
            
        if self.invuln_timer > 0: self.invuln_timer -= 1
        if self.is_meleeing:
            self.melee_timer -= 1
            if self.melee_timer <= 0:
                self.is_meleeing = False
                self.melee_hitbox = None
                self.melee_hit_enemies.clear()

    def _check_ladders(self, ladders):
        hits = pygame.sprite.spritecollide(self, ladders, False)
        if hits:
            self.on_ladder = True
        else:
            self.on_ladder = False
            if self.state == "climb": 
                self.state = "idle"

    def _handle_input(self, keys):
        if self.is_meleeing: 
            self.acc = vec(0, self.GRAVITY)
            return

        self.acc = vec(0, self.GRAVITY) 
        accel_speed = 0.9 if keys[pygame.K_l] else 0.5

        if keys[pygame.K_a]:
            self.acc.x = -accel_speed
            self.facing_right = False
        if keys[pygame.K_d]:
            self.acc.x = accel_speed
            self.facing_right = True

        if self.on_ladder:
            if keys[pygame.K_w]: 
                self.vel.y = -4
                self.state = "climb"
            elif keys[pygame.K_s]: 
                self.vel.y = 4
                self.state = "climb"
            elif self.state == "climb":
                self.vel.y = 0 
                
        if self.state == "climb":
            self.acc.y = 0 

        self.aim_dir = vec(0, 0)
        if keys[pygame.K_w]: self.aim_dir.y = -1
        if keys[pygame.K_s]: self.aim_dir.y = 1
        if keys[pygame.K_a]: self.aim_dir.x = -1
        if keys[pygame.K_d]: self.aim_dir.x = 1
        if self.aim_dir.length() == 0: self.aim_dir.x = 1 if self.facing_right else -1
        else:
            if self.aim_dir.length() > 1: self.aim_dir.normalize_ip()

    def jump(self):
        if (self.jump_count < self.max_jumps or self.state == "climb") and not self.is_meleeing:
            self.vel.y = self.JUMP_POWER
            self.jump_count = 1 if self.state == "climb" else self.jump_count + 1
            self.state = "jump"
            self.assets.play_sound("jump")

    def attack(self):
        if self.is_meleeing: return
        current_gun = self.guns[self.current_gun_idx]
        if current_gun["ammo"] > 0 or self.cheat_mode:
            if not self.cheat_mode:
                current_gun["ammo"] -= 1
            bullet_x = self.rect.right if self.facing_right else self.rect.left
            self.bullet_group.add(Bullet(self.assets, bullet_x, self.rect.centery, vec(self.aim_dir), current_gun["type"]))
            self.assets.play_sound("shoot")
        else:
            self.is_meleeing = True
            self.melee_timer = 20
            self.frame_index = 0
            hitbox_w, hitbox_h = 40, self.rect.height * 0.5
            hitbox_x = self.rect.right if self.facing_right else self.rect.left - hitbox_w
            self.melee_hitbox = pygame.Rect(hitbox_x, self.rect.centery - hitbox_h//2, hitbox_w, hitbox_h)
            self.assets.play_sound("melee")

    def switch_gun(self):
        if not self.is_meleeing and len(self.guns) > 1:
            self.current_gun_idx = (self.current_gun_idx + 1) % len(self.guns)

    def take_damage(self, amount):
        if self.invuln_timer <= 0:
            self.health -= amount
            self.invuln_timer = 30
            self.assets.play_sound("hit")

    def _apply_physics(self, platforms):
        self.acc.x += self.vel.x * self.FRICTION
        self.vel.x += self.acc.x
        self.pos.x += self.vel.x + 0.5 * self.acc.x
        
        if self.pos.x < self.rect.width / 2:
            self.pos.x = self.rect.width / 2
            self.vel.x = 0
        elif self.pos.x > LEVEL_WIDTH - self.rect.width / 2:
            self.pos.x = LEVEL_WIDTH - self.rect.width / 2
            self.vel.x = 0
            
        self.rect.midbottom = (self.pos.x, self.pos.y)

        self.vel.y += self.acc.y
        self.pos.y += self.vel.y + 0.5 * self.acc.y
        self.rect.midbottom = (self.pos.x, self.pos.y)
        
        if self.vel.y > 0 and self.state != "climb":
            hits = pygame.sprite.spritecollide(self, platforms, False)
            if hits:
                lowest_platform = min(hits, key=lambda p: p.rect.top)
                if self.pos.y - self.vel.y <= lowest_platform.rect.top + 15:
                    self.pos.y = lowest_platform.rect.top
                    self.vel.y = 0
                    self.jump_count = 0
                    self.rect.midbottom = (self.pos.x, self.pos.y)

    def _update_energy(self):
        if self.cheat_mode:
            self.energy = self.max_energy
            return
            
        self.energy_timer += 1
        if self.energy_timer >= FPS:
            self.add_energy(2)
            self.energy_timer = 0

    def add_energy(self, amount):
        self.energy = min(self.max_energy, self.energy + amount)

    def _animate(self):
        if self.is_meleeing: self.state = "punch"
        elif self.state == "climb": pass 
        else:
            if self.vel.y < 0: self.state = "double_jump" if self.jump_count == 2 else "jump"
            elif abs(self.vel.x) > 0.5: self.state = "run"
            else: self.state = "idle"

        frames = self.assets.player_anims.get(self.state, self.assets.player_anims["idle"])
        self.frame_index += self.animation_speed
        if self.frame_index >= len(frames):
            if self.is_meleeing: self.frame_index = len(frames) - 1
            else: self.frame_index = 0
            
        img = frames[int(self.frame_index)]
        if not self.facing_right: img = pygame.transform.flip(img, True, False)
        self.image = img

    def draw(self, surface, camera):
        if self.invuln_timer > 0 and (self.invuln_timer // 4) % 2 == 0: pass
        else:
            img_rect = self.image.get_rect(center=self.rect.center)
            cam_rect = camera.apply_rect(img_rect)
            surface.blit(self.image, cam_rect)
            
            if not self.is_meleeing:
                gun_type = self.guns[self.current_gun_idx]["type"]
                is_diag = self.aim_dir.y != 0 and self.aim_dir.x != 0
                gun_key = f"{gun_type}_2" if is_diag else f"{gun_type}_1"
                gun_img = self.assets.guns.get(gun_key)
                if gun_img:
                    if self.aim_dir.x < 0: gun_img = pygame.transform.flip(gun_img, True, False)
                    elif self.aim_dir.x == 0 and self.aim_dir.y < 0: gun_img = pygame.transform.rotate(gun_img, 90)
                    elif self.aim_dir.x == 0 and self.aim_dir.y > 0: gun_img = pygame.transform.rotate(gun_img, -90)
                    gun_x = cam_rect.right if self.facing_right else cam_rect.left - gun_img.get_width()
                    surface.blit(gun_img, (gun_x, cam_rect.centery - gun_img.get_height()//2))

# ==========================================
# MAIN GAME ENGINE
# ==========================================
class GameEngine:
    def __init__(self):
        pygame.init()
        pygame.mixer.init()
        self.screen = pygame.display.set_mode((SCREEN_WIDTH, SCREEN_HEIGHT))
        pygame.display.set_caption("2D Delivery Platformer: Scrolling Horizon")
        self.clock = pygame.time.Clock()
        self.running = True
        
        self.screen.fill(BLACK)
        font = pygame.font.SysFont(None, 74)
        load_text = font.render("LOADING ASSETS...", True, WHITE)
        self.screen.blit(load_text, load_text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2)))
        pygame.display.flip()
        
        self.assets = AssetManager()
        self.assets.load_all_assets()
        
        self.camera = Camera(LEVEL_WIDTH, LEVEL_HEIGHT)
        self.total_presents = 10
        self.snowflakes = [Snowflake() for _ in range(150)] 
        
        self.cheat_sequence = [pygame.K_w, pygame.K_w, pygame.K_s, pygame.K_s, pygame.K_a, pygame.K_a, pygame.K_d, pygame.K_d]
        self.input_buffer = []
        
        # Pause Menu Setup
        self.pause_options = ["Resume", "Restart", "Quit"]
        self.pause_selected = 0
        
        self.reset_game()

    def reset_game(self):
        self.platforms = pygame.sprite.Group()
        self.ladders = pygame.sprite.Group()
        
        self.player_bullets = pygame.sprite.Group()
        self.enemy_bullets = pygame.sprite.Group()
        
        self.enemies = pygame.sprite.Group()
        self.drops = pygame.sprite.Group()
        self.deliveries = pygame.sprite.Group()
        self.vfx = pygame.sprite.Group()
        self.goal_zone = pygame.sprite.GroupSingle()
        
        self.presents_delivered = 0
        self.spawn_timer = 0
        self.input_buffer.clear()
        
        self._build_level()
        self.player = Player(self.assets, 100, SCREEN_HEIGHT - 100, self.player_bullets)
        self.state = GameState.PLAYING

    def _build_level(self):
        L1, L2, L3, L4 = SCREEN_HEIGHT - 40, SCREEN_HEIGHT - 220, SCREEN_HEIGHT - 400, SCREEN_HEIGHT - 580
        self.spawnable_platforms = []
        
        ground_segments = [(0, 1500), (1700, 1800), (3800, 2000), (6200, 1800)]
        for x, w in ground_segments:
            self.platforms.add(Platform(self.assets, x, L1, w, 40))

        plat_data = [
            (300, L2, 1000), (1500, L2, 1200), (4000, L2, 1500), (5800, L2, 800),
            (600, L3, 1400), (2200, L3, 1600), (4500, L3, 1000), (6600, L3, 800),
            (1000, L4, 800), (2800, L4, 1200), (5000, L4, 1200)
        ]
        
        for x, y, w in plat_data:
            p = Platform(self.assets, x, y, w, 20)
            self.platforms.add(p)
            self.spawnable_platforms.append(p)
            
        for i, p in enumerate(self.spawnable_platforms):
            if i < 10: 
                self.deliveries.add(DeliveryPoint(self.assets, p.rect.centerx, p.rect.top))

        ladder_data = [
            (400, L2, L1-L2), (1800, L2, L1-L2), (4200, L2, L1-L2),
            (800, L3, L2-L3), (2500, L3, L2-L3), (4800, L3, L2-L3),
            (1200, L4, L3-L4), (3000, L4, L3-L4), (5500, L4, L3-L4)
        ]
        for x, y, h in ladder_data:
            self.ladders.add(Ladder(x, y, h))

        self.goal_zone.add(GoalZone(LEVEL_WIDTH - 200, L1))

    def handle_events(self):
        for event in pygame.event.get():
            if event.type == pygame.QUIT: self.running = False
            if event.type == pygame.KEYDOWN:
                
                # --- MENU NAVIGATIONS ---
                if self.state == GameState.PAUSED:
                    if event.key in (pygame.K_w, pygame.K_UP):
                        self.pause_selected = (self.pause_selected - 1) % len(self.pause_options)
                    elif event.key in (pygame.K_s, pygame.K_DOWN):
                        self.pause_selected = (self.pause_selected + 1) % len(self.pause_options)
                    elif event.key in (pygame.K_RETURN, pygame.K_SPACE, pygame.K_e):
                        self._handle_pause_selection()
                    elif event.key in (pygame.K_ESCAPE, pygame.K_p):
                        self.state = GameState.PLAYING
                    return # Block other inputs while paused
                
                if self.state == GameState.STAGE_CLEARED:
                    if event.key in (pygame.K_RETURN, pygame.K_e):
                        # LAUNCH STAGE 3
                        if self.state == GameState.STAGE_CLEARED:
                            if event.key in (pygame.K_RETURN, pygame.K_e):
                                pygame.quit()
                                subprocess.Popen([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py", "--continue-story-l3"])
                                sys.exit()
                
                if self.state == GameState.GAME_OVER:
                    if event.key == pygame.K_r: self.reset_game()

                # --- PLAYING INPUTS ---
                if self.state == GameState.PLAYING:
                    if event.key in [pygame.K_w, pygame.K_s, pygame.K_a, pygame.K_d]:
                        self.input_buffer.append(event.key)
                        if len(self.input_buffer) > 8: self.input_buffer.pop(0)
                        if self.input_buffer == self.cheat_sequence:
                            self.player.cheat_mode = not self.player.cheat_mode
                            self.assets.play_sound("skill")
                            self.input_buffer.clear()

                    if event.key in (pygame.K_ESCAPE, pygame.K_p):
                        self.pause_selected = 0
                        self.state = GameState.PAUSED
                    
                    if event.key in (pygame.K_k, pygame.K_SPACE): self.player.jump()
                    if event.key == pygame.K_j: self.player.attack()
                    if event.key == pygame.K_u: self.player.switch_gun()
                    if event.key == pygame.K_e: self._handle_interactions()
                    if event.key == pygame.K_i: self._trigger_skill_1()
                    if event.key == pygame.K_o: self._trigger_skill_2()

    def _handle_pause_selection(self):
        selection = self.pause_options[self.pause_selected]
        if selection == "Resume":
            self.state = GameState.PLAYING
        elif selection == "Restart":
            self.reset_game()
        elif selection == "Quit":
            pygame.quit()
            subprocess.Popen([sys.executable, r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\menu.py"])
            sys.exit()

    def _handle_interactions(self):
        gun_hits = [d for d in self.drops if self.player.rect.colliderect(d.rect)]
        if gun_hits:
            gun = gun_hits[0]
            new_gun_data = {"type": gun.type, "ammo": 10 if gun.type <= 5 else 5, "max": 10 if gun.type <= 5 else 5}
            
            if len(self.player.guns) < 3: 
                self.player.guns.append(new_gun_data)
                self.player.current_gun_idx = len(self.player.guns) - 1
            else:
                self.player.guns[self.player.current_gun_idx] = new_gun_data 
            gun.kill()
            return

        delivery_hits = [d for d in self.deliveries if self.player.rect.colliderect(d.rect) and not d.delivered]
        if delivery_hits:
            delivery_hits[0].deliver()
            self.assets.play_sound("deliver")
            self.presents_delivered += 1
            return
            
        if self.presents_delivered >= self.total_presents and pygame.sprite.spritecollide(self.player, self.goal_zone, False):
            self.state = GameState.STAGE_CLEARED

    def _trigger_skill_1(self):
        if self.player.energy >= 100:
            self.player.energy -= 100
            self.assets.play_sound("skill")
            start_x = self.player.rect.right if self.player.facing_right else self.player.rect.left
            self.vfx.add(BeamEffect(start_x, self.player.rect.centery, self.player.facing_right))
            
            for enemy in self.enemies:
                if enemy.state == "death": continue
                same_plat = abs(enemy.rect.bottom - self.player.rect.bottom) < 30
                in_front = (self.player.facing_right and enemy.rect.centerx > self.player.rect.centerx) or \
                           (not self.player.facing_right and enemy.rect.centerx < self.player.rect.centerx)
                
                if same_plat and in_front and abs(enemy.rect.centerx - self.player.rect.centerx) < SCREEN_WIDTH:
                    if enemy.take_damage(9999): self._spawn_drop(enemy)

    def _trigger_skill_2(self):
        if self.player.energy >= 300:
            self.player.energy -= 300
            self.assets.play_sound("skill")
            self.vfx.add(BlueWaveEffect(self.camera.camera.x))
            
            for enemy in self.enemies:
                if enemy.state == "death": continue
                cam_rect = self.camera.apply_rect(enemy.rect)
                if 0 <= cam_rect.centerx <= SCREEN_WIDTH and 0 <= cam_rect.centery <= SCREEN_HEIGHT:
                    if enemy.take_damage(9999): self._spawn_drop(enemy)

    def _handle_combat_collisions(self):
        hits = pygame.sprite.groupcollide(self.enemies, self.player_bullets, False, True)
        for enemy, b_list in hits.items():
            if enemy.state == "death": continue
            for b in b_list:
                self.player.add_energy(10)
                self.assets.play_sound("hit")
                if enemy.take_damage(b.damage): self._spawn_drop(enemy)
                
        player_hits = pygame.sprite.spritecollide(self.player, self.enemy_bullets, True)
        for b in player_hits:
            self.player.take_damage(b.damage)

        if self.player.is_meleeing and self.player.melee_hitbox:
            for enemy in self.enemies:
                if enemy.state == "death": continue
                if enemy not in self.player.melee_hit_enemies and self.player.melee_hitbox.colliderect(enemy.rect):
                    self.player.add_energy(10)
                    self.player.melee_hit_enemies.add(enemy)
                    self.assets.play_sound("hit")
                    if enemy.take_damage(25): self._spawn_drop(enemy)

    def _spawn_drop(self, enemy):
        self.drops.add(DroppedGun(self.assets, enemy.rect.centerx, enemy.rect.bottom, enemy.gun_type))

    def _handle_spawner(self):
        self.spawn_timer += 1
        if self.spawn_timer >= 60: 
            self.spawn_timer = 0
            plat = random.choice(self.spawnable_platforms)
            
            if abs(plat.rect.centerx - self.player.rect.centerx) > 600:
                is_elite = random.random() < plat.elite_chance
                cost = 2 if is_elite else 1
                if plat.current_enemies + cost <= plat.max_enemies:
                    self.enemies.add(Enemy(self.assets, plat, is_elite, self.enemy_bullets))

    def update(self):
        if self.state == GameState.PLAYING:
            keys = pygame.key.get_pressed()
            self.player.update(keys, self.platforms, self.ladders)
            self.camera.update(self.player)
            
            self.player_bullets.update()
            self.enemy_bullets.update()
            self.enemies.update(self.player)
            self.vfx.update()
            
            self._handle_combat_collisions()
            self._handle_spawner()
            
            for snow in self.snowflakes:
                snow.update()
            
            if self.player.health <= 0:
                self.state = GameState.GAME_OVER

    def _draw_group_with_camera(self, group):
        for sprite in group:
            cam_rect = self.camera.apply_rect(sprite.rect)
            if cam_rect.right > 0 and cam_rect.left < SCREEN_WIDTH and cam_rect.bottom > 0 and cam_rect.top < SCREEN_HEIGHT:
                self.screen.blit(sprite.image, cam_rect)

    def draw(self):
        bg = self.assets.environment.get('background')
        if bg: 
            aspect_ratio = bg.get_width() / bg.get_height()
            bg_w = max(1, int(SCREEN_HEIGHT * aspect_ratio))
            bg_scaled = pygame.transform.scale(bg, (bg_w, SCREEN_HEIGHT))
            
            parallax_speed = 0.3
            offset_x = (self.camera.camera.x * parallax_speed) % bg_w
            
            draw_pos_x = offset_x - bg_w
            while draw_pos_x < SCREEN_WIDTH:
                self.screen.blit(bg_scaled, (draw_pos_x, 0))
                draw_pos_x += bg_w
                
            dark_overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
            dark_overlay.fill((0, 0, 0, 150)) 
            self.screen.blit(dark_overlay, (0, 0))
        else:
            self.screen.fill(BLACK)
            
        if self.state in (GameState.PLAYING, GameState.PAUSED, GameState.STAGE_CLEARED, GameState.GAME_OVER):
            
            for snow in self.snowflakes:
                snow.draw(self.screen)
            
            self._draw_group_with_camera(self.platforms)
            self._draw_group_with_camera(self.ladders)
            self._draw_group_with_camera(self.goal_zone)
            self._draw_group_with_camera(self.deliveries)
            self._draw_group_with_camera(self.drops)
            self._draw_group_with_camera(self.player_bullets)
            self._draw_group_with_camera(self.enemy_bullets)
            
            for enemy in self.enemies:
                cam_rect = self.camera.apply_rect(enemy.rect)
                if cam_rect.right > 0 and cam_rect.left < SCREEN_WIDTH:
                    enemy.draw(self.screen, self.camera)
                
            self.player.draw(self.screen, self.camera)
            
            for vfx in self.vfx:
                cam_rect = self.camera.apply_rect(vfx.rect)
                self.screen.blit(vfx.image, cam_rect)
            
            self._draw_ui()
            
            if self.state == GameState.PAUSED: self._draw_pause_menu()
            elif self.state == GameState.STAGE_CLEARED: self._draw_stage_cleared_screen()
            elif self.state == GameState.GAME_OVER: self._draw_text_overlay("GAME OVER - Press 'R' to Restart", color=RED, subtext=True)
                
        pygame.display.flip()

    def _draw_ui(self):
        pygame.draw.rect(self.screen, DARK_GRAY, (20, 20, 250, 20))
        hp_ratio = max(0, self.player.health / self.player.max_health)
        pygame.draw.rect(self.screen, RED, (20, 20, 250 * hp_ratio, 20))
        pygame.draw.rect(self.screen, DARK_GRAY, (20, 50, 200, 15))
        pygame.draw.rect(self.screen, BLUE, (20, 50, 200 * (self.player.energy / self.player.max_energy), 15))
        
        font = pygame.font.SysFont(None, 36)
        curr_gun = self.player.guns[self.player.current_gun_idx]
        ammo_str = "INF" if self.player.cheat_mode else f"{curr_gun['ammo']}/{curr_gun['max']}"
        ammo_text = font.render(f"Gun {curr_gun['type']} | Ammo: {ammo_str}", True, WHITE)
        self.screen.blit(ammo_text, (20, 75))
        
        color = GREEN if self.presents_delivered >= self.total_presents else YELLOW
        pres_text = font.render(f"Presents: {self.presents_delivered}/{self.total_presents}", True, color)
        self.screen.blit(pres_text, (SCREEN_WIDTH - 200, 20))
        
        if self.presents_delivered >= self.total_presents:
            goal_text = font.render("Head to the far right Goal Zone!", True, CYAN)
            self.screen.blit(goal_text, (SCREEN_WIDTH - 380, 50))
            
        if self.player.cheat_mode:
            cheat_text = font.render("[CHEAT MODE ON]", True, CYAN)
            self.screen.blit(cheat_text, (20, 110))

    def _draw_pause_menu(self):
        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
        overlay.fill((0, 0, 0, 180))
        self.screen.blit(overlay, (0, 0))
        
        font = pygame.font.SysFont(None, 74)
        text = font.render("PAUSED", True, WHITE)
        self.screen.blit(text, text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2 - 100)))
        
        opt_font = pygame.font.SysFont(None, 50)
        for i, opt in enumerate(self.pause_options):
            color = CYAN if i == self.pause_selected else WHITE
            opt_text = opt_font.render(opt, True, color)
            opt_rect = opt_text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2 + i * 60))
            self.screen.blit(opt_text, opt_rect)
            
            # Draw cursor cursor
            if i == self.pause_selected:
                cursor = opt_font.render(">", True, CYAN)
                self.screen.blit(cursor, (opt_rect.left - 40, opt_rect.top))

    def _draw_stage_cleared_screen(self):
        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
        overlay.fill((0, 0, 0, 180))
        self.screen.blit(overlay, (0, 0))
        
        font = pygame.font.SysFont(None, 74)
        text = font.render("STAGE CLEARED!", True, GREEN)
        self.screen.blit(text, text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2 - 50)))
        
        sub_font = pygame.font.SysFont(None, 40)
        sub_text = sub_font.render("Press [ENTER] to proceed to Stage 3", True, WHITE)
        self.screen.blit(sub_text, sub_text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2 + 30)))

    def _draw_text_overlay(self, message, color=WHITE, subtext=False):
        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
        overlay.fill((0, 0, 0, 150))
        self.screen.blit(overlay, (0, 0))
        font = pygame.font.SysFont(None, 74 if not subtext else 60)
        text = font.render(message, True, color)
        self.screen.blit(text, text.get_rect(center=(SCREEN_WIDTH//2, SCREEN_HEIGHT//2)))

    def run(self):
        while self.running:
            self.handle_events()
            self.update()
            self.draw()
            self.clock.tick(FPS)
        pygame.quit()
        sys.exit()

if __name__ == "__main__":
    game = GameEngine()
    game.run()