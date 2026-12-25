import pygame
import sys
import os
import subprocess
import random

SCREEN_WIDTH = 1280
SCREEN_HEIGHT = 720
FPS = 60

PLAYER_SCALE = 2
ENEMY_SCALE = 5.0
WATERBALL_SCALE = 0.1

MOVE_SPEED = 360
GRAVITY = 1600
JUMP_FORCE = -720
DOUBLE_JUMP_FORCE = -820

ENEMY_SPEED = 160

PLAYER_MAX_HP = 100
ENEMY_MAX_HP = 100

PLAYER_DAMAGE = 5
ENEMY_DAMAGE = 10

IDLE_SPEED = 0.18
RUN_SPEED = 0.10
ATTACK_SPEED = 0.03
DOUBLE_JUMP_SPEED = 0.06

ENEMY_WALK_SPEED = 0.12
ENEMY_ATTACK_SPEED = 0.1
ENEMY_HURT_SPEED = 0.01
ENEMY_DEATH_SPEED = 0.12

enemy_dead_timer = 0
ENEMY_REMOVE_DELAY = 0.2

MAX_SHOTS = 7
SHOOT_COOLDOWN_DURATION = 5

THUNDER_COOLDOWN_DURATION = 5
thunder_cooldown = False
thunder_cooldown_timer = 0

victory = False
victory_timer = 0
VICTORY_DELAY = 0.5

shake_timer = 0
shake_intensity = 0
offset_x = 0
offset_y = 0

BG_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\BG_01\Layers"
CHAR_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\3 Cyborg"
WATERBALL_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Water_Spell\PNG"

ENEMY_WALK_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Final_Boss\Walk.png"
ENEMY_ATTACK_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Final_Boss\Attack1.png"
ENEMY_HURT_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Final_Boss\Hurt.png"
ENEMY_DEATH_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Final_Boss\Death.png"

ROAR_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\first-roar.mp3"
COOLDOWN_SOUND_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\cooldown.mp3"

LIGHTNING_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Assets\Explosion_7\1"
THUNDER_SOUND_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\thunder.mp3"
DEATH_SOUND_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\death.mp3"
FIGHT_MUSIC_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\fight_music.mp3"
WIN_SOUND_PATH = r"C:\Users\ibaan\OneDrive\AI Course\Year 2\Sem 2\Imaging and Special Affects\Assignment\Game\Level 3\Sound effects\win.mp3"

# Initializations
pygame.init()
pygame.mixer.init()
pygame.mixer.music.load(FIGHT_MUSIC_PATH)
pygame.mixer.music.set_volume(0.5)
screen = pygame.display.set_mode((SCREEN_WIDTH, SCREEN_HEIGHT))
pygame.display.set_caption("Winter Platformer – Enemy Hurt Animation")
clock = pygame.time.Clock()
font = pygame.font.SysFont("arial", 36)
ui_title_font = pygame.font.SysFont("arial", 26, bold=True)
ui_label_font = pygame.font.SysFont("arial", 20, bold=True)
ui_small_font = pygame.font.SysFont("arial", 13)

# Loaders
def load_bg(name):
    img = pygame.image.load(os.path.join(BG_PATH, name)).convert_alpha()
    return pygame.transform.scale(img, (SCREEN_WIDTH, SCREEN_HEIGHT))

def load_sheet(path, frames, scale):
    sheet = pygame.image.load(path).convert_alpha()
    w, h = sheet.get_size()
    fw = w // frames
    return [
        pygame.transform.scale_by(sheet.subsurface((i * fw, 0, fw, h)),scale)
        for i in range(frames)
    ]

def load_vfx_frames(folder):
    files = sorted(f for f in os.listdir(folder) if f.endswith(".png"))
    return [
        pygame.transform.scale_by(
            pygame.image.load(os.path.join(folder, f)).convert_alpha(),
            WATERBALL_SCALE
        )
        for f in files
    ]

def load_lightning_frames(folder, scale):
    frames = []
    for i in range(1, 6):  # Explosion_1.png → Explosion_5.png
        img = pygame.image.load(os.path.join(folder, f"Explosion_{i}.png")).convert_alpha()
        img = pygame.transform.scale_by(img, scale)
        frames.append(img)
    return frames


# Assets loading
sky = load_bg("Sky.png")
bg = load_bg("BG.png")
middle = load_bg("Middle.png")
foreground = load_bg("Foreground.png")
ground_img = load_bg("Ground_01.png")
roar_sound = pygame.mixer.Sound(ROAR_PATH)
cooldown_sound = pygame.mixer.Sound(COOLDOWN_SOUND_PATH)
thunder_sound = pygame.mixer.Sound(THUNDER_SOUND_PATH)
death_sound = pygame.mixer.Sound(DEATH_SOUND_PATH)
death_sound.set_volume(0.7)
win_sound = pygame.mixer.Sound(WIN_SOUND_PATH)

animations = {
    "idle": load_sheet(os.path.join(CHAR_PATH, "Cyborg_idle.png"), 4, PLAYER_SCALE),
    "run": load_sheet(os.path.join(CHAR_PATH, "Cyborg_run.png"), 6, PLAYER_SCALE),
    "attack": load_sheet(os.path.join(CHAR_PATH, "Cyborg_attack3.png"), 8, PLAYER_SCALE),
    "jump": load_sheet(os.path.join(CHAR_PATH, "Cyborg_jump.png"), 4, PLAYER_SCALE),
    "double_jump": load_sheet(os.path.join(CHAR_PATH, "Cyborg_doublejump.png"), 6, PLAYER_SCALE),
    "death": load_sheet(os.path.join(CHAR_PATH, "Cyborg_death.png"), 6, PLAYER_SCALE),
}

enemy_walk_frames = load_sheet(ENEMY_WALK_PATH, 6, ENEMY_SCALE)
enemy_attack_frames = load_sheet(ENEMY_ATTACK_PATH, 6, ENEMY_SCALE)
enemy_hurt_frames = load_sheet(ENEMY_HURT_PATH, 4, ENEMY_SCALE)
enemy_death_frames = load_sheet(ENEMY_DEATH_PATH, 6, ENEMY_SCALE)

waterball_frames = load_vfx_frames(WATERBALL_PATH)

LIGHTNING_SCALE = 3.5
lightning_frames = load_lightning_frames(LIGHTNING_PATH, LIGHTNING_SCALE)

# fireball class
class WaterBall:
    def __init__(self, x, y, direction):
        self.frames = waterball_frames
        self.index = 0
        self.timer = 0
        self.rect = self.frames[0].get_rect(center=(x, y))
        self.speed = 1000 * direction
        self.direction = direction

    def update(self, dt):
        self.rect.x += self.speed * dt
        self.timer += dt
        if self.timer >= 0.04:
            self.timer = 0
            self.index = (self.index + 1) % len(self.frames)

    def draw(self, surf):
        frame = self.frames[self.index]
        if self.direction < 0:
            frame = pygame.transform.flip(frame, True, False)
        surf.blit(frame, self.rect.topleft)

# Lightning strike class
class LightningStrike:
    def __init__(self, x, y):
        self.frames = lightning_frames
        self.index = 0
        self.timer = 0
        self.finished = False
        self.rect = self.frames[0].get_rect(center=(x, y))

    def update(self, dt):
        self.timer += dt
        if self.timer >= 0.06:
            self.timer = 0
            self.index += 1

            if self.index >= len(self.frames):
                self.finished = True

    def draw(self, surf):
        if not self.finished:
            surf.blit(self.frames[self.index], self.rect.topleft)

# Player state controls
current_anim = "idle"
frames = animations[current_anim]
frame_index = 0
anim_timer = 0

player_rect = frames[0].get_rect(midbottom=(SCREEN_WIDTH // 2, 620))

velocity_y = 0
on_ground = True
has_double_jumped = False
facing_right = True
player_hp = PLAYER_MAX_HP

player_dead = False
death_finished = False
DEATH_SPEED = 0.12

respawn_timer = 0
RESPAWN_DELAY = 1.0

waterballs = []
lightning_strikes = []
ULTIMATE_DAMAGE = 40

# Enemy state controls
enemy_rect = enemy_walk_frames[0].get_rect(midbottom=(200, 620))
enemy_state = "walk"
enemy_frame = 0
enemy_timer = 0
enemy_facing_right = True
enemy_hp = ENEMY_MAX_HP
enemy_attack_cooldown = 0
enemy_dead_timer = 0

# Ground setting
GROUND_Y = 640
ground_rect = pygame.Rect(0, GROUND_Y, SCREEN_WIDTH, 80)
player_rect.bottom = ground_rect.top

# Function for player animation
def set_animation(name):
    global current_anim, frames, frame_index, anim_timer
    if current_anim != name:
        current_anim = name
        frames = animations[name]
        frame_index = 0
        anim_timer = 0

# Health bar function
def draw_health_bar(x, y, w, h, current, maximum, color, label):
    ratio = current / maximum
    panel_rect = pygame.Rect(x - 10, y - 30, w + 20, h + 35)
    pygame.draw.rect(screen, (20, 20, 20), panel_rect, border_radius=8)
    pygame.draw.rect(screen, (60, 60, 60), panel_rect, 2, border_radius=8)

    label_text = ui_label_font.render(label, True, (230, 230, 230))
    screen.blit(label_text, (x, y - 35))

    pygame.draw.rect(screen, (50, 50, 50), (x, y, w, h), border_radius=5)
    pygame.draw.rect(screen, color, (x, y, w * ratio, h), border_radius=5)

# Introduction section for game
intro_playing = True
roar_played = False

shots_fired = 0
shoot_cooldown = False
shoot_cooldown_timer = 0

cooldown_blink_timer = 0

game_state = "playing"

def draw_instruction_box():
    instructions = [
        "A - Move Left",
        "D - Move Right",
        "W - Jump",
        "L - Double Jump",
        "S - Shoot",
        "Q - Thunder Strike"
    ]

    box_width = 260
    box_height = 200
    x = SCREEN_WIDTH - box_width - 20
    y = 20

    pygame.draw.rect(screen, (20, 20, 20), (x, y, box_width, box_height), border_radius=10)
    pygame.draw.rect(screen, (80, 80, 80), (x, y, box_width, box_height), 2, border_radius=10)

    title = ui_title_font.render("CONTROLS", True, (255, 255, 255))
    screen.blit(title, (x + 50, y + 10))

    small_font = ui_small_font
    for i, text in enumerate(instructions):
        line = small_font.render(text, True, (220, 220, 220))
        screen.blit(line, (x + 20, y + 50 + i * 22))


# MAIN LOOP OF THE GAME
while True:
    dt = min(clock.tick(FPS) / 1000, 0.05)

    if intro_playing and not roar_played:
        roar_channel = roar_sound.play()
        roar_played = True

    if intro_playing and roar_played:
        if not roar_channel.get_busy():
            intro_playing = False
            pygame.mixer.music.play(-1)


    # Cooldown timer for fireball shooting
    if shoot_cooldown:
        shoot_cooldown_timer -= dt
        cooldown_blink_timer += dt

        if shoot_cooldown_timer <= 0:
            cooldown_sound.play()
            shoot_cooldown = False
            shots_fired = 0
            cooldown_blink_timer = 0

    # all events in the game
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            pygame.quit()
            sys.exit()

        if event.type == pygame.KEYDOWN:

            # death
            if game_state == "death_menu":
                if event.key == pygame.K_r:
                    pygame.quit()
                    current_file = os.path.abspath(__file__)
                    subprocess.Popen([sys.executable, current_file])
                    sys.exit()

                if event.key == pygame.K_m:
                    pygame.quit()
                    menu_path = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Assignment\menu.py"
                    subprocess.Popen([sys.executable, menu_path])
                    sys.exit()

            # playing
            elif not intro_playing and game_state == "playing":
                # shoot
                if (event.key == pygame.K_s and current_anim != "attack" and not shoot_cooldown):
                    set_animation("attack")
                    direction = 1 if facing_right else -1
                    waterballs.append(
                        WaterBall(
                            player_rect.centerx + 40 * direction,
                            player_rect.centery,
                            direction
                        )
                    )

                    shots_fired += 1
                    if shots_fired >= MAX_SHOTS:
                        shoot_cooldown = True
                        shoot_cooldown_timer = SHOOT_COOLDOWN_DURATION

                # jump
                if event.key == pygame.K_w and on_ground:
                    set_animation("jump")
                    velocity_y = JUMP_FORCE
                    on_ground = False
                    has_double_jumped = False

                # double jump
                if event.key == pygame.K_l and not on_ground and not has_double_jumped:
                    set_animation("double_jump")
                    velocity_y = DOUBLE_JUMP_FORCE
                    has_double_jumped = True

                # lightning
                if (event.key == pygame.K_q and enemy_state != "dead" and not thunder_cooldown):
                    thunder_sound.play()
                    lightning_strikes.append(LightningStrike(enemy_rect.centerx, enemy_rect.centery))
                    enemy_hp = max(0, enemy_hp - ULTIMATE_DAMAGE)
                    shake_timer = 0.3
                    shake_intensity = 15
                    enemy_state = "hurt"
                    enemy_frame = 0
                    enemy_timer = 0

                    thunder_cooldown = True
                    thunder_cooldown_timer = THUNDER_COOLDOWN_DURATION

            # pause game
            if event.key == pygame.K_SPACE and game_state == "playing":
                game_state = "paused"
                pygame.mixer.music.pause()

            elif event.key == pygame.K_SPACE and game_state == "paused":
                game_state = "playing"
                pygame.mixer.music.unpause()

            # pause menu
            if game_state == "paused":

                if event.key == pygame.K_1:
                    game_state = "playing"
                    pygame.mixer.music.unpause()

                elif event.key == pygame.K_2: 
                    pygame.quit()
                    current_file = os.path.abspath(__file__)
                    subprocess.Popen([sys.executable, current_file])
                    sys.exit()

                elif event.key == pygame.K_3:
                    pygame.quit()
                    menu_path = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Assignment\menu.py"
                    subprocess.Popen([sys.executable, menu_path])
                    sys.exit()


            if victory and victory_timer >= VICTORY_DELAY:
                if event.key == pygame.K_m:
                    pygame.quit()
                    menu_path = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Assignment\menu.py"
                    subprocess.Popen([sys.executable, menu_path])
                    sys.exit()


    if game_state == "playing":
        if shake_timer > 0:
            shake_timer -= dt
            offset_x = random.randint(-shake_intensity, shake_intensity)
            offset_y = random.randint(-shake_intensity, shake_intensity)
        else:
            offset_x = 0
            offset_y = 0

        if victory:
            victory_timer += dt

        if thunder_cooldown:
            thunder_cooldown_timer -= dt

            if thunder_cooldown_timer <= 0:
                thunder_cooldown = False


    # move player
        keys = pygame.key.get_pressed()
        moving = False

        if not intro_playing and not player_dead:
            if keys[pygame.K_a]:
                player_rect.x -= MOVE_SPEED * dt
                facing_right = False
                moving = True

            if keys[pygame.K_d]:
                player_rect.x += MOVE_SPEED * dt
                facing_right = True
                moving = True

            if on_ground and current_anim not in ("attack",):
                set_animation("run" if moving else "idle")

        if not player_dead:
            player_rect.x = max(0, min(player_rect.x, SCREEN_WIDTH - player_rect.width))
        velocity_y += GRAVITY * dt
        player_rect.y += velocity_y * dt

        if player_rect.bottom >= ground_rect.top and velocity_y >= 0:
            player_rect.bottom = ground_rect.top
            velocity_y = 0
            on_ground = True
            has_double_jumped = False
            if current_anim in ("jump", "double_jump"):
                set_animation("idle")

        # player animation
        if current_anim == "jump":
            frame_index = 1 if velocity_y < 0 else 2

        elif current_anim == "double_jump":
            anim_timer += dt
            if anim_timer >= DOUBLE_JUMP_SPEED:
                anim_timer = 0
                frame_index = min(frame_index + 1, len(frames) - 1)

        elif current_anim == "attack":
            anim_timer += dt
            if anim_timer >= ATTACK_SPEED:
                anim_timer = 0
                frame_index += 1
                if frame_index >= len(frames):
                    set_animation("idle")

        elif current_anim == "death":
            anim_timer += dt
            if anim_timer >= DEATH_SPEED:
                anim_timer = 0
                frame_index += 1

            if frame_index >= len(frames):
                frame_index = len(frames) - 1
                respawn_timer += dt
                if respawn_timer >= RESPAWN_DELAY:
                    death_finished = True

        elif current_anim in ("idle", "run"):
            anim_timer += dt
            speed = IDLE_SPEED if current_anim == "idle" else RUN_SPEED
            if anim_timer >= speed:
                anim_timer = 0
                frame_index = (frame_index + 1) % len(frames)

        # enemy logic
        if not intro_playing:

            if enemy_hp <= 0 and enemy_state != "dead":
                enemy_state = "dead"
                enemy_frame = 0
                enemy_timer = 0

            if enemy_state not in ("hurt", "dead"):
                if enemy_rect.colliderect(player_rect):
                    enemy_state = "attack"
                else:
                    enemy_state = "walk"
                    if enemy_rect.centerx < player_rect.centerx:
                        enemy_rect.x += ENEMY_SPEED * dt
                        enemy_facing_right = True
                    else:
                        enemy_rect.x -= ENEMY_SPEED * dt
                        enemy_facing_right = False

        # enemy Animation
        if not intro_playing:
            enemy_timer += dt

        if enemy_state == "walk" and enemy_timer >= ENEMY_WALK_SPEED:
            enemy_timer = 0
            enemy_frame = (enemy_frame + 1) % len(enemy_walk_frames)

        elif enemy_state == "attack" and enemy_timer >= ENEMY_ATTACK_SPEED:
            enemy_timer = 0
            enemy_frame += 1
            if enemy_frame >= len(enemy_attack_frames):
                enemy_frame = 0
                if enemy_attack_cooldown <= 0:
                    player_hp = max(0, player_hp - ENEMY_DAMAGE)

                    if player_hp <= 0 and not player_dead:
                        player_dead = True
                        death_sound.play() 
                        set_animation("death")
                        velocity_y = 0

                    enemy_attack_cooldown = 0.6

        elif enemy_state == "hurt" and enemy_timer >= ENEMY_HURT_SPEED:
            enemy_timer = 0
            enemy_frame += 1
            if enemy_frame >= len(enemy_hurt_frames):
                enemy_state = "walk"
                enemy_frame = 0

        elif enemy_state == "dead" and enemy_timer >= ENEMY_DEATH_SPEED:
            enemy_timer = 0
            enemy_frame += 1
            if enemy_frame >= len(enemy_death_frames):
                enemy_frame = len(enemy_death_frames) - 1 
            if enemy_frame == len(enemy_death_frames) - 1:
                enemy_dead_timer += dt
                
                if enemy_dead_timer >= ENEMY_REMOVE_DELAY:
                    enemy_rect.x = -1000

                    if not victory:
                        victory = True
                        victory_timer = 0
                        pygame.mixer.music.fadeout(2000)
                        win_sound.play()  

        if enemy_attack_cooldown > 0:
            enemy_attack_cooldown -= dt

        # waterball hit
        for wb in waterballs[:]:
            wb.update(dt)
            if wb.rect.colliderect(enemy_rect) and enemy_state != "dead":
                enemy_hp = max(0, enemy_hp - PLAYER_DAMAGE)
                enemy_state = "hurt"
                enemy_frame = 0
                enemy_timer = 0
                waterballs.remove(wb)

        # lightning hit
        for lightning in lightning_strikes[:]:
            lightning.update(dt)
            if lightning.finished:
                lightning_strikes.remove(lightning)


        # Player death after effects
        if death_finished:
            game_state = "death_menu"
            death_finished = False
            frame_index = len(frames) - 1

            enemy_hp = ENEMY_MAX_HP
            enemy_rect.midbottom = (200, 620)
            enemy_state = "walk"
            enemy_frame = 0
            waterballs.clear()



    # Draw the game
    screen.blit(sky, (offset_x, offset_y))
    screen.blit(bg, (offset_x, offset_y))
    screen.blit(middle, (offset_x, offset_y))
    screen.blit(foreground, (offset_x, offset_y))
    screen.blit(ground_img, (offset_x, offset_y))

    # Enemy
    if enemy_state == "walk":
        eframe = enemy_walk_frames[enemy_frame]
    elif enemy_state == "attack":
        eframe = enemy_attack_frames[enemy_frame]
    elif enemy_state == "hurt":
        eframe = enemy_hurt_frames[enemy_frame]
    else:
        eframe = enemy_death_frames[enemy_frame]

    if enemy_facing_right:
        eframe = pygame.transform.flip(eframe, True, False)

    screen.blit(eframe, (enemy_rect.x + offset_x, enemy_rect.y + offset_y))

    # Player
    frame_index = max(0, min(frame_index, len(frames) - 1))
    frame = frames[frame_index]

    if not facing_right:
        frame = pygame.transform.flip(frame, True, False)

    screen.blit(frame, (player_rect.x + offset_x, player_rect.y + offset_y))
    
    if game_state == "death_menu":

        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT))
        overlay.set_alpha(180)
        overlay.fill((0, 0, 0))
        screen.blit(overlay, (0, 0))

        title = font.render("You Have Died!", True, (255, 50, 50))
        option1 = font.render("Press R - Restart Level", True, (255, 255, 255))
        option2 = font.render("Press M - Go To Main Menu", True, (255, 255, 255))

        screen.blit(title, (SCREEN_WIDTH//2 - title.get_width()//2, 250))
        screen.blit(option1, (SCREEN_WIDTH//2 - option1.get_width()//2, 330))
        screen.blit(option2, (SCREEN_WIDTH//2 - option2.get_width()//2, 380))

    # Menu from victory
    if victory and victory_timer >= VICTORY_DELAY:
        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT))
        overlay.set_alpha(180)
        overlay.fill((0, 0, 0))
        screen.blit(overlay, (0, 0))

        big_font = pygame.font.SysFont("arial", 40)
        small_font = pygame.font.SysFont("arial", 26)

        title = big_font.render("CONGRATULATIONS PLAYER!", True, (255, 215, 0))
        message1 = small_font.render(
            "You have defeated the forest monster and saved the people of Santa's village.",
            True, (255, 255, 255)
        )
        message2 = small_font.render(
            "Now Christmas celebrations can continue peacefully.",
            True, (255, 255, 255)
        )

        menu_text = small_font.render(
            "Press M to return to menu",
            True, (200, 200, 200)
        )

        screen.blit(title, (SCREEN_WIDTH//2 - title.get_width()//2, 220))
        screen.blit(message1, (SCREEN_WIDTH//2 - message1.get_width()//2, 300))
        screen.blit(message2, (SCREEN_WIDTH//2 - message2.get_width()//2, 340))
        screen.blit(menu_text, (SCREEN_WIDTH//2 - menu_text.get_width()//2, 420))

    # Menu when game is paused
    if game_state == "paused":

        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT))
        overlay.set_alpha(200)
        overlay.fill((0, 0, 0))
        screen.blit(overlay, (0, 0))

        big_font = pygame.font.SysFont("arial", 50, bold=True)
        small_font = pygame.font.SysFont("arial", 30)

        title = big_font.render("GAME PAUSED", True, (255, 255, 255))
        resume = small_font.render("1 - Resume", True, (200, 200, 200))
        restart = small_font.render("2 - Restart", True, (200, 200, 200))
        main_menu = small_font.render("3 - Main Menu", True, (200, 200, 200))

        screen.blit(title, (SCREEN_WIDTH//2 - title.get_width()//2, 250))
        screen.blit(resume, (SCREEN_WIDTH//2 - resume.get_width()//2, 340))
        screen.blit(restart, (SCREEN_WIDTH//2 - restart.get_width()//2, 390))
        screen.blit(main_menu, (SCREEN_WIDTH//2 - main_menu.get_width()//2, 440))


    # UI setting
    draw_health_bar(30, 40, 280, 18, player_hp, PLAYER_MAX_HP, (80, 220, 80), "PLAYER")
    draw_health_bar(SCREEN_WIDTH - 320, SCREEN_HEIGHT - 60, 280, 18, enemy_hp, ENEMY_MAX_HP, (220, 60, 60), "FOREST BOSS")
    draw_instruction_box()

    # cooldown messages
    if shoot_cooldown:
        if int(cooldown_blink_timer * 2) % 2 == 0:
            cooldown_text = font.render("Player On Cooldown", True, (255, 80, 80))
            screen.blit(
                cooldown_text,
                (SCREEN_WIDTH // 2 - cooldown_text.get_width() // 2, 80)
            )

    if thunder_cooldown:
        cooldown_text = ui_label_font.render(
            f"Thunder Ready In: {int(thunder_cooldown_timer) + 1}",
            True,
            (100, 180, 255)
        )
        screen.blit(
            cooldown_text,
            (SCREEN_WIDTH // 2 - cooldown_text.get_width() // 2, 110)
        )

    for wb in waterballs:
        wb.draw(screen)

    for lightning in lightning_strikes:
        lightning.draw(screen)

    pygame.display.flip()