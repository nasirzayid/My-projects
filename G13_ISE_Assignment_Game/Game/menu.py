import pygame
import sys
import subprocess
import os
import math
import random

pygame.init()
WIDTH, HEIGHT = 1000, 600
FPS = 60

# file paths for levels
LEVEL1_GAME = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\Level 1\Level1.py"
LEVEL2_GAME = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\Level 2\Level2.py"
LEVEL3_GAME = r"C:\Users\ibaan\OneDrive\Apps\Documents\Coding\Python\Uni\Game\Level 3\Level3.py"

# screen size
screen = pygame.display.set_mode((WIDTH, HEIGHT))
pygame.display.set_caption("Christmas Warrior")
clock = pygame.time.Clock()

# colors
NIGHT_TOP = (5,  10,  30)
NIGHT_BOT = (15, 35,  60)
SNOW_WHITE = (230, 245, 255)
GOLD = (255, 210, 50)
GOLD_DIM = (180, 140, 30)
RED_BRIGHT = (220, 50,  50)
RED_DIM = (140, 30,  30)
GREEN_BRIGHT= (50,  180, 80)
GREEN_DARK = (20,  80,  35)
WHITE = (255, 255, 255)
BLACK = (0,   0,   0)
PALE_BLUE = (180, 210, 240)

# narration before each level begins
INTRO_TITLE = "The Journey Begins"
INTRO_LINES = [
    "Jack has been called to Santa's village —",
    "it is being invaded by unknown monsters and is being destroyed.",
    "Jack's mission is to slay the monsters and save the village.",
    "Level 1: Reach the end by avoiding and destroying monsters",
    "while collecting coins, presents, and hearts.",
]

BETWEEN_1_2_TITLE = "Chapter 2 — Edge of the Village"
BETWEEN_1_2_LINES = [
    "Jack has reached the edge of the village.",
    "The elder warns him — enemies are pouring out from the woods.",
    "'You must head into the woods and stop them!'",
    "The elder also tells Jack that 10 presents are still undamaged",
    "under the Christmas trees scattered across the village.",
    "Collect all 10 presents and bring them to safety —",
    "while evading and killing the evil gnomes armed with guns.",
]

BETWEEN_2_3_TITLE = "Chapter 3 — The Dark Woods"
BETWEEN_2_3_LINES = [
    "Jack has finally reached the woods where all these",
    "monsters seem to be coming from…",
    "He runs into the final boss monster.",
    "Final Objective: Defeat the boss and save the village.",
]

# fonts
try:
    title_font = pygame.font.SysFont("georgia", 68, bold=True)
    sub_font = pygame.font.SysFont("georgia", 22, italic=True)
    menu_font = pygame.font.SysFont("georgia", 38, bold=True)
    small_font = pygame.font.SysFont("georgia", 24)
    narr_font = pygame.font.SysFont("georgia", 20, italic=True)
    narr_title_font = pygame.font.SysFont("georgia", 36, bold=True)
except:
    title_font = pygame.font.SysFont("arial", 68, bold=True)
    sub_font = pygame.font.SysFont("arial", 22)
    menu_font = pygame.font.SysFont("arial", 38, bold=True)
    small_font = pygame.font.SysFont("arial", 24)
    narr_font = pygame.font.SysFont("arial", 20)
    narr_title_font = pygame.font.SysFont("arial", 36, bold=True)

# snowflake effect in background of menu and narrative screens
class Snowflake:
    def __init__(self):
        self.reset(random.randint(0, HEIGHT))

    def reset(self, y=0):
        self.x = random.uniform(0, WIDTH)
        self.y = y
        self.speed = random.uniform(40, 120)
        self.drift = random.uniform(-15, 15)
        self.size  = random.randint(2, 5)
        self.alpha = random.randint(140, 230)

    def update(self, dt):
        self.y += self.speed * dt
        self.x += self.drift * dt
        if self.y > HEIGHT + 10:
            self.reset()

    def draw(self, surf):
        s = pygame.Surface((self.size*2, self.size*2), pygame.SRCALPHA)
        pygame.draw.circle(s, (*SNOW_WHITE, self.alpha), (self.size, self.size), self.size)
        surf.blit(s, (int(self.x - self.size), int(self.y - self.size)))

snowflakes = [Snowflake() for _ in range(120)]

# stars for the night sky with random positions and twinkle speeds
stars = [(random.randint(0, WIDTH), random.randint(0, HEIGHT//2),
          random.uniform(0.5, 2.0)) for _ in range(80)]

# draw helpers for menu and narrative screens
def draw_gradient_bg(surf):
    for y in range(HEIGHT):
        t = y / HEIGHT
        r = int(NIGHT_TOP[0] + (NIGHT_BOT[0] - NIGHT_TOP[0]) * t)
        g = int(NIGHT_TOP[1] + (NIGHT_BOT[1] - NIGHT_TOP[1]) * t)
        b = int(NIGHT_TOP[2] + (NIGHT_BOT[2] - NIGHT_TOP[2]) * t)
        pygame.draw.line(surf, (r, g, b), (0, y), (WIDTH, y))

def draw_stars(surf, t):
    for (sx, sy, sz) in stars:
        twinkle = int(180 + 60 * math.sin(t * 2.5 + sx * 0.05))
        alpha = max(80, min(255, twinkle))
        s = pygame.Surface((int(sz*2)+2, int(sz*2)+2), pygame.SRCALPHA)
        pygame.draw.circle(s, (255, 255, 220, alpha), (int(sz)+1, int(sz)+1), max(1, int(sz)))
        surf.blit(s, (sx, sy))

def draw_tree(surf, cx, base_y, height, layers=5):
    trunk_w, trunk_h = 14, 30
    pygame.draw.rect(surf, (100, 60, 20),
                     (cx - trunk_w//2, base_y - trunk_h, trunk_w, trunk_h))
    for i in range(layers):
        frac = (layers - i) / layers
        w = int(height * frac * 0.75)
        h = int(height / layers * 1.4)
        top_y = base_y - trunk_h - int(height * 0.25) - i * int(height * 0.18)
        pts = [(cx, top_y - h), (cx - w, top_y + h//2), (cx + w, top_y + h//2)]
        dark= (int(GREEN_DARK[0]  * frac + 5),  int(GREEN_DARK[1]  * frac + 15), int(GREEN_DARK[2]  * frac))
        bright= (int(GREEN_BRIGHT[0]*(1-frac*0.4)),int(GREEN_BRIGHT[1]*(1-frac*0.4)),int(GREEN_BRIGHT[2]*(1-frac*0.4)))
        pygame.draw.polygon(surf, dark,   pts)
        pygame.draw.polygon(surf, bright, pts, 2)
    top_tip = (cx, base_y - trunk_h - int(height * 0.25) - (layers-1) * int(height * 0.18) - int(height / layers * 1.4))
    for ang in range(5):
        a = math.radians(ang * 72 - 90)
        ex = cx + int(math.cos(a) * 10)
        ey = top_tip[1] + int(math.sin(a) * 10)
        pygame.draw.line(surf, GOLD, top_tip, (ex, ey), 2)

def draw_snow_ground(surf):
    pts = [(0, HEIGHT)]
    for x in range(0, WIDTH + 20, 20):
        wave = math.sin(x * 0.02) * 10 + math.cos(x * 0.035) * 7
        pts.append((x, HEIGHT - 60 + wave))
    pts.append((WIDTH, HEIGHT))
    pygame.draw.polygon(surf, (200, 220, 240), pts)
    pygame.draw.polygon(surf, SNOW_WHITE,      pts, 3)

def draw_text_shadow(surf, text, font, color, x, y, shadow_col=(0,0,0), shadow_off=3):
    sh = font.render(text, True, shadow_col)
    sr = sh.get_rect(center=(x + shadow_off, y + shadow_off))
    surf.blit(sh, sr)
    tx = font.render(text, True, color)
    tr = tx.get_rect(center=(x, y))
    surf.blit(tx, tr)

def draw_button(surf, text, cx, cy, selected, t):
    pulse = 0.5 + 0.5 * math.sin(t * 3)
    if selected:
        glow_r = int(180 + 60 * pulse)
        text_col = (255, 230, 80)
        border_col= (glow_r, int(glow_r * 0.7), 30)
        box_col = (60, 15, 15)
        box_alpha = 200
    else:
        text_col = (220, 220, 220)
        border_col= (80, 80, 80)
        box_col = (20, 20, 35)
        box_alpha = 140

    bw, bh = 340, 54
    box = pygame.Surface((bw, bh), pygame.SRCALPHA)
    box.fill((*box_col, box_alpha))
    surf.blit(box, (cx - bw//2, cy - bh//2))
    pygame.draw.rect(surf, border_col, (cx - bw//2, cy - bh//2, bw, bh), 2, border_radius=6)
    if selected:
        pygame.draw.circle(surf, RED_BRIGHT, (cx - bw//2 - 14, cy), 7)
        pygame.draw.circle(surf, GOLD, (cx + bw//2 + 14, cy), 7)
    draw_text_shadow(surf, text, menu_font, text_col, cx, cy)

# decorative lights code
def draw_string_lights(surf, t):
    num = 18
    y_base = 38
    margin = 60
    step = (WIDTH - margin * 2) / (num - 1)
    for i in range(num):
        x = int(margin + i * step)
        sag = math.sin(i * math.pi / (num - 1)) * 18
        y = int(y_base + sag)
        if i < num - 1:
            nx = int(margin + (i+1) * step)
            nsy = math.sin((i+1) * math.pi / (num-1)) * 18
            ny = int(y_base + nsy)
            pygame.draw.line(surf, (60, 60, 60), (x, y), (nx, ny), 1)
        bulb_colors = [RED_BRIGHT, GOLD, GREEN_BRIGHT, (100, 180, 255)]
        col = bulb_colors[i % len(bulb_colors)]
        flicker = 0.7 + 0.3 * math.sin(t * 4 + i * 1.2)
        fc = tuple(int(c * flicker) for c in col)
        pygame.draw.ellipse(surf, fc, (x - 5, y, 10, 14))
        pygame.draw.ellipse(surf, WHITE, (x - 2, y + 1,  4,  4))

# narrative display function used for showing story text between levels in Story Mode
def show_narrative(title, lines, duration=5):
    start_ticks = pygame.time.get_ticks()

    while True:
        dt = clock.tick(FPS) / 1000
        t = pygame.time.get_ticks() / 1000
        elapsed = (pygame.time.get_ticks() - start_ticks) / 1000
        remaining = max(0, duration - elapsed)

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key in (pygame.K_RETURN, pygame.K_SPACE):
                    return

        if elapsed >= duration:
            return

        # background
        for sf in snowflakes:
            sf.update(dt)
        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 80,  HEIGHT - 55, 200)
        draw_tree(screen, WIDTH - 80,  HEIGHT - 55, 200)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)

        pw, ph = 700, 360
        px, py = WIDTH//2 - pw//2, HEIGHT//2 - ph//2
        panel  = pygame.Surface((pw, ph), pygame.SRCALPHA)
        panel.fill((8, 12, 35, 220))
        screen.blit(panel, (px, py))

        # decorative gold border
        pygame.draw.rect(screen, GOLD_DIM, (px, py, pw, ph), 2, border_radius=10)
        pygame.draw.rect(screen, (80, 60, 10, 120), (px + 4, py + 4, pw - 8, ph - 8), 1, border_radius=8)

        # chapter / title
        draw_text_shadow(screen, title, narr_title_font, GOLD, WIDTH//2, py + 40)

        # divider line
        pygame.draw.line(screen, GOLD_DIM, (px + 40, py + 70), (px + pw - 40, py + 70), 1)

        # story text lines
        line_start_y = py + 100
        line_spacing = 34
        for idx, line in enumerate(lines):
            alpha_fade = min(255, int(elapsed * 180))
            txt_surf   = narr_font.render(line, True, (*PALE_BLUE, ))
            txt_rect   = txt_surf.get_rect(center=(WIDTH//2, line_start_y + idx * line_spacing))
            screen.blit(txt_surf, txt_rect)

        # countdown bar
        bar_w = pw - 80
        bar_x = px + 40
        bar_y = py + ph - 38
        bar_fill= int(bar_w * (remaining / duration))
        pygame.draw.rect(screen, (30, 30, 60), (bar_x, bar_y, bar_w, 12), border_radius=6)
        pygame.draw.rect(screen, GOLD,(bar_x, bar_y, bar_fill, 12), border_radius=6)
        pygame.draw.rect(screen, GOLD_DIM, (bar_x, bar_y, bar_w,   12), 1, border_radius=6)

        # skip hint
        draw_text_shadow(screen, f"ENTER / SPACE to skip  ({int(remaining)+1}s)",
                         small_font, (120, 120, 140), WIDTH//2, py + ph - 12)

        pygame.display.flip()

# code to show the final "story complete" screen after finishing all 3 levels in Story Mode
def show_story_complete():
    start_ticks = pygame.time.get_ticks()
    duration    = 6

    while True:
        dt      = clock.tick(FPS) / 1000
        t       = pygame.time.get_ticks() / 1000
        elapsed = (pygame.time.get_ticks() - start_ticks) / 1000

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key in (pygame.K_RETURN, pygame.K_SPACE):
                    return

        if elapsed >= duration:
            return

        for sf in snowflakes:
            sf.update(dt)
        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 80, HEIGHT - 55, 200)
        draw_tree(screen, WIDTH - 80, HEIGHT - 55, 200)
        draw_tree(screen, 200, HEIGHT - 55, 130)
        draw_tree(screen, WIDTH - 200, HEIGHT - 55, 130)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)

        pulse = 0.5 + 0.5 * math.sin(t * 2.2)
        glow_a = int(50 + 40 * pulse)
        glow_surf = pygame.Surface((560, 100), pygame.SRCALPHA)
        pygame.draw.ellipse(glow_surf, (255, 180, 30, glow_a), (0, 0, 560, 100))
        screen.blit(glow_surf, (WIDTH//2 - 280, HEIGHT//2 - 80))

        draw_text_shadow(screen, "🎄  CHRISTMAS SAVED!  🎄", title_font, GOLD,      WIDTH//2, HEIGHT//2 - 40)
        draw_text_shadow(screen, "Santa's village is safe. Well done, Warrior!",
                         sub_font, PALE_BLUE, WIDTH//2, HEIGHT//2 + 30)
        draw_text_shadow(screen, "Returning to main menu…", small_font, (120, 120, 140), WIDTH//2, HEIGHT//2 + 75)

        pygame.display.flip()

# story mode code
def story_mode():
    options  = ["Begin Story", "Back"]
    selected = 0

    while True:
        dt = clock.tick(FPS) / 1000
        t  = pygame.time.get_ticks() / 1000

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key == pygame.K_UP:
                    selected = (selected - 1) % len(options)
                elif event.key == pygame.K_DOWN:
                    selected = (selected + 1) % len(options)
                elif event.key == pygame.K_RETURN:
                    if options[selected] == "Back":
                        return
                    if options[selected] == "Begin Story":
                        # Opening narrative
                        show_narrative(INTRO_TITLE, INTRO_LINES, duration=5)

                        # Level 1
                        pygame.quit()
                        subprocess.run([sys.executable, LEVEL1_GAME],
                                       cwd=os.path.dirname(LEVEL1_GAME))
                        # Re-init display after level closes
                        pygame.init()
                        globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
                        pygame.display.set_caption("Christmas Warrior")

                        # Narrative between Level 1 → Level 2
                        show_narrative(BETWEEN_1_2_TITLE, BETWEEN_1_2_LINES, duration=5)

                        # Level 2
                        pygame.quit()
                        subprocess.run([sys.executable, LEVEL2_GAME],
                                       cwd=os.path.dirname(LEVEL2_GAME))
                        pygame.init()
                        globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
                        pygame.display.set_caption("Christmas Warrior")

                        # Narrative between Level 2 → Level 3
                        show_narrative(BETWEEN_2_3_TITLE, BETWEEN_2_3_LINES, duration=5)

                        # Level 3  (final)
                        pygame.quit()
                        subprocess.run([sys.executable, LEVEL3_GAME],
                                       cwd=os.path.dirname(LEVEL3_GAME))
                        pygame.init()
                        globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
                        pygame.display.set_caption("Christmas Warrior")

                        # Story complete screen
                        show_story_complete()
                        return

        for sf in snowflakes:
            sf.update(dt)

        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 120, HEIGHT - 55, 160)
        draw_tree(screen, WIDTH - 120, HEIGHT - 55, 140)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)

        pw, ph = 460, 300
        panel  = pygame.Surface((pw, ph), pygame.SRCALPHA)
        panel.fill((10, 15, 40, 210))
        screen.blit(panel, (WIDTH//2 - pw//2, HEIGHT//2 - ph//2))
        pygame.draw.rect(screen, GOLD_DIM, (WIDTH//2 - pw//2, HEIGHT//2 - ph//2, pw, ph), 2, border_radius=8)

        draw_text_shadow(screen, "STORY MODE", title_font, GOLD, WIDTH//2, HEIGHT//2 - 80)
        draw_text_shadow(screen, "Embark on the full Christmas saga", sub_font, PALE_BLUE, WIDTH//2, HEIGHT//2 - 25)

        for i, opt in enumerate(options):
            draw_button(screen, opt, WIDTH//2, HEIGHT//2 + 60 + i * 70, i == selected, t)

        draw_text_shadow(screen, "↑↓ Navigate   ENTER Select", small_font, (120, 120, 140), WIDTH//2, HEIGHT - 20)
        pygame.display.flip()

# confirmation menu before launching a level from the Choose Level menu
def level_confirm_menu(level_name, level_path, narr_title, narr_lines):
    options  = ["Start", "Back"]
    selected = 0
 
    while True:
        dt = clock.tick(FPS) / 1000
        t  = pygame.time.get_ticks() / 1000
 
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key == pygame.K_UP:
                    selected = (selected - 1) % len(options)
                elif event.key == pygame.K_DOWN:
                    selected = (selected + 1) % len(options)
                elif event.key == pygame.K_RETURN:
                    if options[selected] == "Start":
                        show_narrative(narr_title, narr_lines, duration=5)
                        pygame.quit()
                        subprocess.run([sys.executable, level_path],
                                       cwd=os.path.dirname(level_path))
                        pygame.init()
                        globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
                        pygame.display.set_caption("Christmas Warrior")
                        return
                    elif options[selected] == "Back":
                        return
 
        for sf in snowflakes:
            sf.update(dt)
 
        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 120, HEIGHT - 55, 160)
        draw_tree(screen, WIDTH - 120, HEIGHT - 55, 140)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)
 
        pw, ph = 460, 300
        panel  = pygame.Surface((pw, ph), pygame.SRCALPHA)
        panel.fill((10, 15, 40, 210))
        screen.blit(panel, (WIDTH//2 - pw//2, HEIGHT//2 - ph//2))
        pygame.draw.rect(screen, GOLD_DIM, (WIDTH//2 - pw//2, HEIGHT//2 - ph//2, pw, ph), 2, border_radius=8)
 
        draw_text_shadow(screen, level_name, title_font, GOLD, WIDTH//2, HEIGHT//2 - 80)
        draw_text_shadow(screen, "Are you ready, warrior?", sub_font, PALE_BLUE, WIDTH//2, HEIGHT//2 - 25)
 
        for i, opt in enumerate(options):
            draw_button(screen, opt, WIDTH//2, HEIGHT//2 + 60 + i * 70, i == selected, t)
 
        draw_text_shadow(screen, "↑↓ Navigate   ENTER Select", small_font, (120, 120, 140), WIDTH//2, HEIGHT - 20)
        pygame.display.flip()
 
# select a level to play from the Choose Level menu, with a narrative preview before starting the level
def level_select_menu():
    options = ["Level 1", "Level 2", "Level 3", "Back"]
    level_paths = [LEVEL1_GAME, LEVEL2_GAME, LEVEL3_GAME]
    selected = 0
 
    while True:
        dt = clock.tick(FPS) / 1000
        t  = pygame.time.get_ticks() / 1000
 
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key == pygame.K_UP:
                    selected = (selected - 1) % len(options)
                elif event.key == pygame.K_DOWN:
                    selected = (selected + 1) % len(options)
                elif event.key == pygame.K_RETURN:
                    if options[selected] == "Back":
                        return
                    else:
                        idx = ["Level 1","Level 2","Level 3"].index(options[selected])
                        narratives = [
                            (INTRO_TITLE, INTRO_LINES),
                            (BETWEEN_1_2_TITLE, BETWEEN_1_2_LINES),
                            (BETWEEN_2_3_TITLE, BETWEEN_2_3_LINES),
                        ]
                        level_confirm_menu(options[selected].upper(), level_paths[idx], *narratives[idx])
 
        for sf in snowflakes:
            sf.update(dt)
 
        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 100,HEIGHT - 55, 180)
        draw_tree(screen, WIDTH - 100, HEIGHT - 55, 160)
        draw_tree(screen, 220, HEIGHT - 55, 110)
        draw_tree(screen, WIDTH - 220, HEIGHT - 55, 120)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)
 
        draw_text_shadow(screen, "SELECT LEVEL", title_font, GOLD, WIDTH//2, 110)
        draw_text_shadow(screen, "Choose your battlefield", sub_font, PALE_BLUE, WIDTH//2, 160)
 
        for i, opt in enumerate(options):
            draw_button(screen, opt, WIDTH//2, 250 + i * 70, i == selected, t)
 
        draw_text_shadow(screen, "↑↓ Navigate   ENTER Select", small_font, (120, 120, 140), WIDTH//2, HEIGHT - 20)
        pygame.display.flip()

# main menu code
def main_menu():
    options  = ["Story Mode", "Choose Level", "Quit"]
    selected = 0

    while True:
        dt = clock.tick(FPS) / 1000
        t  = pygame.time.get_ticks() / 1000

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit(); sys.exit()
            if event.type == pygame.KEYDOWN:
                if event.key == pygame.K_UP:
                    selected = (selected - 1) % len(options)
                elif event.key == pygame.K_DOWN:
                    selected = (selected + 1) % len(options)
                elif event.key == pygame.K_RETURN:
                    if options[selected] == "Story Mode":
                        story_mode()
                    elif options[selected] == "Choose Level":
                        level_select_menu()
                    elif options[selected] == "Quit":
                        pygame.quit(); sys.exit()

        for sf in snowflakes:
            sf.update(dt)

        draw_gradient_bg(screen)
        draw_stars(screen, t)
        draw_snow_ground(screen)
        draw_tree(screen, 80, HEIGHT - 55, 200)
        draw_tree(screen, WIDTH - 80, HEIGHT - 55, 200)
        draw_tree(screen, 195, HEIGHT - 55, 130)
        draw_tree(screen, WIDTH - 195, HEIGHT - 55, 130)
        draw_tree(screen, 290, HEIGHT - 55, 90)
        draw_tree(screen, WIDTH - 290, HEIGHT - 55, 90)
        draw_string_lights(screen, t)
        for sf in snowflakes:
            sf.draw(screen)

        glow_a    = int(60 + 40 * math.sin(t * 1.8))
        glow_surf = pygame.Surface((500, 90), pygame.SRCALPHA)
        pygame.draw.ellipse(glow_surf, (255, 180, 30, glow_a), (0, 0, 500, 90))
        screen.blit(glow_surf, (WIDTH//2 - 250, 70))

        draw_text_shadow(screen, "CHRISTMAS WARRIOR", title_font, GOLD,      WIDTH//2, 112)
        draw_text_shadow(screen, "❄  Protect Santa's Village  ❄", sub_font, PALE_BLUE, WIDTH//2, 160)

        for i, opt in enumerate(options):
            draw_button(screen, opt, WIDTH//2, 265 + i * 78, i == selected, t)

        draw_text_shadow(screen, "↑↓ Navigate   ENTER Select", small_font, (120, 120, 140), WIDTH//2, HEIGHT - 20)
        pygame.display.flip()

# continues story from Level 1 win screen
def run_story_from_level2():
    # Narrative before Level 2
    show_narrative(BETWEEN_1_2_TITLE, BETWEEN_1_2_LINES, duration=5)

    # Level 2
    pygame.quit()
    subprocess.run([sys.executable, LEVEL2_GAME], cwd=os.path.dirname(LEVEL2_GAME))
    pygame.init()
    globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
    pygame.display.set_caption("Christmas Warrior")

    # Narrative before Level 3
    show_narrative(BETWEEN_2_3_TITLE, BETWEEN_2_3_LINES, duration=5)

    # Level 3
    pygame.quit()
    subprocess.run([sys.executable, LEVEL3_GAME], cwd=os.path.dirname(LEVEL3_GAME))
    pygame.init()
    globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
    pygame.display.set_caption("Christmas Warrior")

    # Story complete screen then back to main menu
    show_story_complete()
    main_menu()

# continues story from Level 3 win screen
def run_story_from_level3():
    # Narrative before Level 3
    show_narrative(BETWEEN_2_3_TITLE, BETWEEN_2_3_LINES, duration=5)

    # Level 3 (final)
    pygame.quit()
    subprocess.run([sys.executable, LEVEL3_GAME], cwd=os.path.dirname(LEVEL3_GAME))
    pygame.init()
    globals()["screen"] = pygame.display.set_mode((WIDTH, HEIGHT))
    pygame.display.set_caption("Christmas Warrior")

    # Story complete screen then back to main menu
    show_story_complete()
    main_menu()

# entry point
if "--continue-story" in sys.argv:
    run_story_from_level2()
elif "--continue-story-l3" in sys.argv:
    run_story_from_level3()
else:
    main_menu()