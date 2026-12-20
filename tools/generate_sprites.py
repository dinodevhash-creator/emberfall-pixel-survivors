#!/usr/bin/env python3
"""Deterministic crisp 16-bit dark-fantasy pixel art generator for Emberfall: Pixel Survivors."""

import os
import math
from PIL import Image, ImageDraw

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "images")
os.makedirs(OUT_DIR, exist_ok=True)

# Cohesive dark-fantasy pixel palette (inspired by Endesga-32)
PAL = {
    ".": (0, 0, 0, 0),
    "k": (16, 13, 24, 255),      # deep ink outline
    "d": (36, 28, 49, 255),      # dark slate
    "s": (62, 53, 82, 255),      # mid slate
    "l": (110, 102, 134, 255),   # light slate
    "w": (244, 244, 248, 255),   # pure highlight white
    "i": (218, 212, 200, 255),   # ivory bone
    "b": (158, 146, 134, 255),   # bone shadow
    # Fire / Red
    "R": (140, 24, 38, 255),     # dark crimson
    "r": (218, 48, 56, 255),     # bright crimson
    "o": (246, 126, 36, 255),    # ember orange
    "y": (255, 212, 68, 255),    # bright gold / fire core
    "Y": (196, 138, 32, 255),    # dark gold
    # Frost / Cyan / Blue
    "B": (32, 68, 142, 255),     # deep blue
    "c": (56, 168, 232, 255),    # frost cyan
    "C": (158, 236, 255, 255),   # ice white-cyan
    # Storm / Purple
    "P": (74, 34, 118, 255),     # deep purple
    "p": (146, 66, 208, 255),    # arcane violet
    "m": (224, 96, 224, 255),    # bright magenta
    # Nature / Slime / Green
    "G": (28, 96, 56, 255),      # dark green
    "g": (68, 196, 84, 255),     # slime emerald
    "e": (168, 244, 110, 255),   # toxic highlight
    # Skin / Wood
    "f": (236, 184, 142, 255),   # skin
    "u": (132, 74, 46, 255),     # wood brown
    "U": (84, 44, 28, 255),      # dark wood
}


def draw_grid(grid, scale=1):
    h = len(grid)
    w = len(grid[0])
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y, row in enumerate(grid):
        for x, ch in enumerate(row):
            if ch != ".":
                px[x, y] = PAL[ch]
    if scale > 1:
        img = img.resize((w * scale, h * scale), Image.NEAREST)
    return img


def make_strip(frames, scale=1):
    w, h = frames[0].size
    strip = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for idx, f in enumerate(frames):
        strip.paste(f, (idx * w, 0))
    if scale > 1:
        strip = strip.resize((strip.width * scale, strip.height * scale), Image.NEAREST)
    return strip


def shift_frame(grid, dy=0, swap_legs=False, glow_alt=False):
    h = len(grid)
    w = len(grid[0])
    out = ["." * w for _ in range(h)]
    for y in range(h):
        ny = y + dy
        if 0 <= ny < h:
            row = grid[y]
            if glow_alt:
                row = row.replace("y", "TEMP").replace("o", "y").replace("TEMP", "o")
            out[ny] = row
    if swap_legs and h >= 2:
        out[-1] = out[-1][::-1]
    return out


# ---------------- HEROES (16x16 x 4 frames) ----------------

KAEL_BASE = [
    "......kkkk......",
    "....kkRRRRkk....",
    "...kRRrrrrRRk...",
    "..kRRrkkkrRRk...",
    "..kRrkykykrRk.y.",
    "..kRrkfffkrRkoyo",
    "...kkRrrrRkk.kUk",
    "...kYRRRRRYk..Uk",
    "..kRRYyyyYRRk.Uk",
    "..kRRrYYYrrrkkUk",
    "..kRrrRRRrrRk.Uk",
    "...kRRRRRRRk..Uk",
    "...kkRRkRRkk..Uk",
    "....kUkkUk....k.",
    "....kUkkUk......",
    "....kk..kk......",
]

LYRA_BASE = [
    ".....kkkkkk.....",
    "....kCCCCCCk....",
    "...kCCcCCcCCk...",
    "..kCCckkkcCCk...",
    "..kCckfCfkcCk..C",
    "..kCckfffkcCk.Cc",
    "...kkBcccBkk.Cc.",
    "...kBBBBBBBk.k..",
    "..kBccCCCccBkk..",
    "..kBcBcccBcBk...",
    "..kBBBcccBBBk...",
    "...kBBcBcBBk....",
    "...kkBBkBBkk....",
    "....kdkkdk......",
    "....kdkkdk......",
    "....kk..kk......",
]

VEX_BASE = [
    "......kkkk......",
    ".....kPPPPk.....",
    "....kPPppPPk....",
    "..kkPPppppPPkk..",
    ".kPPPPkkkkPPPPk.",
    "..kkkpkCkpkkk.C.",
    "....kpkckpk..cCc",
    "...kYPPPPPYk..Pk",
    "..kPPYcccYPPk.Pk",
    "..kPPpPPPpPPkkPk",
    "..kPppPPPppPk.Pk",
    "...kPPPPPPPk..Pk",
    "...kkPPkPPkk..Pk",
    "....kdkkdk....k.",
    "....kdkkdk......",
    "....kk..kk......",
]


def generate_heroes():
    for name, base in [("hero_kael", KAEL_BASE), ("hero_lyra", LYRA_BASE), ("hero_vex", VEX_BASE)]:
        f0 = draw_grid(base)
        f1 = draw_grid(shift_frame(base, dy=-1, swap_legs=False, glow_alt=True))
        f2 = draw_grid(shift_frame(base, dy=0, swap_legs=True, glow_alt=False))
        f3 = draw_grid(shift_frame(base, dy=-1, swap_legs=True, glow_alt=True))
        make_strip([f0, f1, f2, f3], scale=2).save(os.path.join(OUT_DIR, f"{name}.png"))


# ---------------- ENEMIES ----------------

SLIME_0 = [
    "................",
    "................",
    "................",
    "................",
    ".....kkkkkk.....",
    "...kkgggeggkk...",
    "..kgggeeeegggk..",
    ".kgggeggggggggk.",
    ".kgkwwgkgwwgggk.",
    ".kgkwkgkgwkggGk.",
    ".kgggggggggggGk.",
    ".kGgggggggggGGk.",
    ".kGGgggggggGGGk.",
    "..kGGGGGGGGGGk..",
    "...kkkkkkkkkk...",
    "................",
]

SLIME_1 = [
    "................",
    "................",
    "................",
    "................",
    "................",
    "....kkkkkkkk....",
    "..kkgggeegggkk..",
    ".kgggeeeegggggk.",
    ".kgkwwgkgwwggGk.",
    ".kgkwkgkgwkggGk.",
    "kggggggggggggGGk",
    "kGggggggggggGGGk",
    "kGGGGGGGGGGGGGGk",
    ".kkkkkkkkkkkkkk.",
    "................",
    "................",
]

BAT_0 = [
    "................",
    "................",
    ".kk..........kk.",
    "kPPk..kkkk..kPPk",
    "kPppkkPPPPkkppPk",
    ".kPppPPppPPppPk.",
    "..kPprkPPkrpPk..",
    "...kkPPPPPPkk...",
    ".....kPwwPk.....",
    "......kkkk......",
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
]

BAT_1 = [
    "................",
    "................",
    "................",
    "......kkkk......",
    ".....kPPPPk.....",
    "...kkPPppPPkk...",
    "..kPPrkPPkrPPk..",
    ".kPPppPPPPppPPk.",
    "kPPpPkPwwPkPpPPk",
    "kPPk..kkkk..kPPk",
    ".kk..........kk.",
    "................",
    "................",
    "................",
    "................",
    "................",
]

SKELETON_BASE = [
    ".....kkkkkk.....",
    "....kiiiiiiK....".replace("K", "k"),
    "...kiiiiiiiiK...".replace("K", "k"),
    "...kiikiiikik...",
    "...kikrikrkik...",
    "...kiiiiiiiik...",
    "....kiikikiik...",
    "....kkkkkkkk..l.",
    "...kbbibbibk.lw.",
    "..kbibibibibklk.",
    "..kbkibibikbkk..",
    "...k.kbibk.k....",
    ".....kibik......",
    "....kib.bik.....",
    "....kib.bik.....",
    "....kk...kk.....",
]

GOBLIN_BASE = [
    "................",
    "...kk......kk...",
    "..kggkkkkkkggk..",
    ".kgggGggggGgggk.",
    "..kkggyyyyggkk..",
    "...kgkRggkRgk...",
    "...kggggggggk...",
    "...kkGggggGkk.l.",
    "..kUUuGggGuUUkl.",
    "..kUuUggggUuUkk.",
    "...kUUGggGUUk...",
    "....kGggggGk....",
    "....kGgkggGk....",
    "...kUgk..kgUk...",
    "...kkk....kkk...",
    "................",
]

MAGE_BASE = [
    ".....kkkkkk.....",
    "....kddddddk....",
    "...kddssssddk...",
    "..kddskkkksddk..",
    "..kdskokkoksDk..".replace("D", "d"),
    "..kdskkkkksddk..",
    "...kkdssssdkk.o.",
    "...kRddddddRkoyo",
    "..kddRrrrrRddkko",
    "..kdddRRRRdddk..",
    "..kddssssssddk..",
    "..kddddddddddk..",
    "..kddRddddRddk..",
    "..kddddddddddk..",
    "...kkkkkkkkkk...",
    "................",
]


def make_golem_frame(step):
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    dy = -1 if step % 2 == 1 else 0
    # Body boulder
    d.rectangle([4, 4 + dy, 19, 18 + dy], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([6, 2 + dy, 17, 16 + dy], fill=PAL["s"], outline=PAL["k"])
    # Arms
    arm_l = 1 if step in (1, 2) else 0
    arm_r = 1 if step in (0, 3) else 0
    d.rectangle([1, 7 + dy + arm_l, 5, 17 + dy + arm_l], fill=PAL["s"], outline=PAL["k"])
    d.rectangle([18, 7 + dy + arm_r, 22, 17 + dy + arm_r], fill=PAL["s"], outline=PAL["k"])
    # Legs
    d.rectangle([5, 18, 10, 22 - arm_l], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([13, 18, 18, 22 - arm_r], fill=PAL["d"], outline=PAL["k"])
    # Glowing magma cracks & eyes
    core = PAL["y"] if step % 2 == 0 else PAL["o"]
    d.rectangle([8, 6 + dy, 10, 7 + dy], fill=core)
    d.rectangle([13, 6 + dy, 15, 7 + dy], fill=core)
    d.line([(11, 10 + dy), (12, 13 + dy), (10, 15 + dy)], fill=PAL["o"])
    d.point((12, 11 + dy), fill=core)
    d.rectangle([7, 3 + dy, 16, 4 + dy], fill=PAL["l"])
    return img


def make_miniboss_frame(step):
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    dy = -1 if step % 2 == 1 else 0
    # Cape
    d.polygon([(7, 10 + dy), (24, 10 + dy), (27, 27 + dy), (4, 27 + dy)], fill=PAL["R"], outline=PAL["k"])
    # Armored torso
    d.rectangle([9, 11 + dy, 22, 24 + dy], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([11, 13 + dy, 20, 21 + dy], fill=PAL["s"])
    d.rectangle([14, 13 + dy, 17, 21 + dy], fill=PAL["Y"])
    # Golden horned helm & skull face
    d.rectangle([10, 4 + dy, 21, 12 + dy], fill=PAL["i"], outline=PAL["k"])
    d.polygon([(8, 6 + dy), (10, 2 + dy), (12, 6 + dy)], fill=PAL["y"], outline=PAL["k"])
    d.polygon([(20, 6 + dy), (22, 2 + dy), (24, 6 + dy)], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([12, 7 + dy, 14, 9 + dy], fill=PAL["r"])
    d.rectangle([17, 7 + dy, 19, 9 + dy], fill=PAL["r"])
    # Giant cleaver
    sw = 2 if step in (1, 2) else 0
    d.rectangle([23, 5 + dy + sw, 29, 20 + dy + sw], fill=PAL["l"], outline=PAL["k"])
    d.rectangle([28, 6 + dy + sw, 29, 19 + dy + sw], fill=PAL["w"])
    d.rectangle([24, 20 + dy + sw, 26, 25 + dy + sw], fill=PAL["Y"], outline=PAL["k"])
    # Boots
    d.rectangle([10, 24, 14, 29 - (step % 2)], fill=PAL["k"])
    d.rectangle([17, 24, 21, 29 - ((step + 1) % 2)], fill=PAL["k"])
    return img


def make_boss_frame(step):
    """Crimson Dreadlord 48x48 pixel art final boss."""
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    dy = -1 if step % 2 == 1 else 0
    flame = PAL["y"] if step % 2 == 0 else PAL["o"]

    # Flaming aura cape
    d.polygon([(10, 14 + dy), (37, 14 + dy), (43, 41 + dy), (4, 41 + dy)], fill=PAL["R"], outline=PAL["k"])
    d.polygon([(13, 18 + dy), (34, 18 + dy), (39, 39 + dy), (8, 39 + dy)], fill=PAL["r"])

    # Heavy spiked pauldrons
    d.rectangle([6, 13 + dy, 16, 22 + dy], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([31, 13 + dy, 41, 22 + dy], fill=PAL["d"], outline=PAL["k"])
    d.polygon([(6, 13 + dy), (3, 8 + dy), (11, 13 + dy)], fill=PAL["Y"], outline=PAL["k"])
    d.polygon([(41, 13 + dy), (44, 8 + dy), (36, 13 + dy)], fill=PAL["Y"], outline=PAL["k"])

    # Armored body
    d.rectangle([14, 15 + dy, 33, 35 + dy], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([17, 18 + dy, 30, 31 + dy], fill=PAL["s"])
    # Glowing rune chest core
    d.polygon([(23, 20 + dy), (27, 24 + dy), (23, 28 + dy), (19, 24 + dy)], fill=flame, outline=PAL["k"])

    # Demon horned crown + helmet
    d.rectangle([16, 6 + dy, 31, 17 + dy], fill=PAL["d"], outline=PAL["k"])
    d.polygon([(16, 9 + dy), (9, 1 + dy), (13, 12 + dy)], fill=PAL["o"], outline=PAL["k"])
    d.polygon([(31, 9 + dy), (38, 1 + dy), (34, 12 + dy)], fill=PAL["o"], outline=PAL["k"])
    d.rectangle([19, 10 + dy, 22, 12 + dy], fill=flame)
    d.rectangle([25, 10 + dy, 28, 12 + dy], fill=flame)

    # Flaming Greatsword (right hand)
    sw = -2 if step in (1, 2) else 1
    d.rectangle([38, 4 + dy + sw, 44, 29 + dy + sw], fill=PAL["r"], outline=PAL["k"])
    d.rectangle([40, 6 + dy + sw, 42, 27 + dy + sw], fill=flame)
    d.rectangle([35, 29 + dy + sw, 46, 32 + dy + sw], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([39, 32 + dy + sw, 42, 38 + dy + sw], fill=PAL["U"], outline=PAL["k"])

    # Boots
    l_off = step % 2
    r_off = (step + 1) % 2
    d.rectangle([15, 35, 22, 44 - l_off], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([25, 35, 32, 44 - r_off], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([16, 40 - l_off, 21, 43 - l_off], fill=PAL["Y"])
    d.rectangle([26, 40 - r_off, 31, 43 - r_off], fill=PAL["Y"])
    return img


def make_glacial_boss_frame(step):
    """Glacial Sovereign 48x48 pixel art Act IV Boss."""
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    dy = -1 if step % 2 == 1 else 0
    glow = PAL["w"] if step % 2 == 0 else PAL["C"]

    # Frost cape
    d.polygon([(9, 14 + dy), (38, 14 + dy), (44, 42 + dy), (3, 42 + dy)], fill=PAL["B"], outline=PAL["k"])
    d.polygon([(13, 18 + dy), (34, 18 + dy), (39, 39 + dy), (8, 39 + dy)], fill=PAL["c"])
    # Crystal pauldrons
    d.polygon([(5, 20 + dy), (10, 9 + dy), (17, 20 + dy)], fill=PAL["C"], outline=PAL["k"])
    d.polygon([(30, 20 + dy), (37, 9 + dy), (42, 20 + dy)], fill=PAL["C"], outline=PAL["k"])
    # Armor torso
    d.rectangle([14, 15 + dy, 33, 35 + dy], fill=PAL["B"], outline=PAL["k"])
    d.rectangle([17, 18 + dy, 30, 31 + dy], fill=PAL["c"])
    d.polygon([(23, 19 + dy), (28, 24 + dy), (23, 29 + dy), (18, 24 + dy)], fill=glow, outline=PAL["k"])
    # Ice Crown + Head
    d.rectangle([16, 7 + dy, 31, 17 + dy], fill=PAL["B"], outline=PAL["k"])
    d.polygon([(16, 8 + dy), (19, 1 + dy), (22, 8 + dy)], fill=PAL["C"], outline=PAL["k"])
    d.polygon([(22, 8 + dy), (24, 0 + dy), (26, 8 + dy)], fill=PAL["w"], outline=PAL["k"])
    d.polygon([(26, 8 + dy), (29, 1 + dy), (31, 8 + dy)], fill=PAL["C"], outline=PAL["k"])
    d.rectangle([19, 11 + dy, 22, 13 + dy], fill=glow)
    d.rectangle([25, 11 + dy, 28, 13 + dy], fill=glow)
    # Glacial Halberd
    sw = -2 if step in (1, 2) else 1
    d.rectangle([39, 3 + dy + sw, 43, 38 + dy + sw], fill=PAL["B"], outline=PAL["k"])
    d.polygon([(35, 6 + dy + sw), (45, 2 + dy + sw), (46, 17 + dy + sw), (36, 14 + dy + sw)], fill=PAL["C"], outline=PAL["k"])
    d.line([(41, 4 + dy + sw), (41, 16 + dy + sw)], fill=PAL["w"])
    # Greaves
    d.rectangle([15, 35, 22, 44 - (step % 2)], fill=PAL["B"], outline=PAL["k"])
    d.rectangle([25, 35, 32, 44 - ((step + 1) % 2)], fill=PAL["B"], outline=PAL["k"])
    return img


def make_ascended_boss_frame(step):
    """Malakor Ascended 48x48 pixel art Act V True Final Boss."""
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    dy = -2 if step % 2 == 1 else 0
    core = PAL["y"] if step % 2 == 0 else PAL["m"]

    # Six-winged cosmic void wings
    flap = 2 if step in (1, 2) else 0
    d.polygon([(12, 16 + dy), (1, 6 + dy + flap), (4, 28 + dy), (14, 24 + dy)], fill=PAL["P"], outline=PAL["k"])
    d.polygon([(35, 16 + dy), (46, 6 + dy + flap), (43, 28 + dy), (33, 24 + dy)], fill=PAL["P"], outline=PAL["k"])
    d.polygon([(11, 18 + dy), (3, 12 + dy + flap), (7, 25 + dy)], fill=PAL["m"])
    d.polygon([(36, 18 + dy), (44, 12 + dy + flap), (40, 25 + dy)], fill=PAL["m"])

    # Radiant Obsidian Armor
    d.polygon([(12, 14 + dy), (35, 14 + dy), (40, 42 + dy), (7, 42 + dy)], fill=PAL["R"], outline=PAL["k"])
    d.rectangle([15, 14 + dy, 32, 34 + dy], fill=PAL["d"], outline=PAL["k"])
    d.rectangle([18, 17 + dy, 29, 30 + dy], fill=PAL["P"])
    d.polygon([(23, 18 + dy), (28, 24 + dy), (23, 30 + dy), (18, 24 + dy)], fill=core, outline=PAL["y"])

    # Ascended Solar-Void Crown & Demon Mask
    d.ellipse([15, 3 + dy, 32, 18 + dy], fill=PAL["d"], outline=PAL["y"])
    d.polygon([(15, 9 + dy), (7, 0 + dy), (13, 13 + dy)], fill=PAL["y"], outline=PAL["k"])
    d.polygon([(32, 9 + dy), (40, 0 + dy), (34, 13 + dy)], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([19, 9 + dy, 22, 12 + dy], fill=PAL["y"])
    d.rectangle([25, 9 + dy, 28, 12 + dy], fill=PAL["y"])
    d.point((23, 6 + dy), fill=PAL["m"])

    # Astral Greatsword
    sw = -2 if step in (1, 2) else 1
    d.rectangle([38, 2 + dy + sw, 44, 30 + dy + sw], fill=PAL["p"], outline=PAL["k"])
    d.rectangle([40, 4 + dy + sw, 42, 28 + dy + sw], fill=core)
    d.rectangle([35, 30 + dy + sw, 46, 33 + dy + sw], fill=PAL["y"], outline=PAL["k"])
    # Floating Shadow Boots
    d.rectangle([16, 35 + dy, 22, 43 + dy], fill=PAL["d"], outline=PAL["y"])
    d.rectangle([25, 35 + dy, 31, 43 + dy], fill=PAL["d"], outline=PAL["y"])
    return img


def generate_enemies():
    # Slime
    s0, s1 = draw_grid(SLIME_0), draw_grid(SLIME_1)
    make_strip([s0, s1, s0, s1], scale=2).save(os.path.join(OUT_DIR, "enemy_slime.png"))
    # Bat
    b0, b1 = draw_grid(BAT_0), draw_grid(BAT_1)
    make_strip([b0, b1, b0, b1], scale=2).save(os.path.join(OUT_DIR, "enemy_bat.png"))
    # Skeleton
    sk0 = draw_grid(SKELETON_BASE)
    sk1 = draw_grid(shift_frame(SKELETON_BASE, dy=-1))
    sk2 = draw_grid(shift_frame(SKELETON_BASE, dy=0, swap_legs=True))
    sk3 = draw_grid(shift_frame(SKELETON_BASE, dy=-1, swap_legs=True))
    make_strip([sk0, sk1, sk2, sk3], scale=2).save(os.path.join(OUT_DIR, "enemy_skeleton.png"))
    # Goblin
    g0 = draw_grid(GOBLIN_BASE)
    g1 = draw_grid(shift_frame(GOBLIN_BASE, dy=-1))
    g2 = draw_grid(shift_frame(GOBLIN_BASE, dy=0, swap_legs=True))
    g3 = draw_grid(shift_frame(GOBLIN_BASE, dy=-1, swap_legs=True))
    make_strip([g0, g1, g2, g3], scale=2).save(os.path.join(OUT_DIR, "enemy_goblin.png"))
    # Mage
    m0 = draw_grid(MAGE_BASE)
    m1 = draw_grid(shift_frame(MAGE_BASE, dy=-1, glow_alt=True))
    make_strip([m0, m1, m0, m1], scale=2).save(os.path.join(OUT_DIR, "enemy_mage.png"))
    # Golem
    make_strip([make_golem_frame(i) for i in range(4)], scale=2).save(os.path.join(OUT_DIR, "enemy_golem.png"))
    # Mini-Boss
    make_strip([make_miniboss_frame(i) for i in range(4)], scale=2).save(os.path.join(OUT_DIR, "enemy_miniboss.png"))
    # Act I-III Boss: Crimson Dreadlord
    make_strip([make_boss_frame(i) for i in range(4)], scale=2).save(os.path.join(OUT_DIR, "enemy_boss.png"))
    # Act IV Boss: Glacial Sovereign
    make_strip([make_glacial_boss_frame(i) for i in range(4)], scale=2).save(os.path.join(OUT_DIR, "enemy_glacial_boss.png"))
    # Act V True Final Boss: Malakor Ascended
    make_strip([make_ascended_boss_frame(i) for i in range(4)], scale=2).save(os.path.join(OUT_DIR, "enemy_ascended_boss.png"))


# ---------------- PICKUPS & PROJECTILES ----------------

def generate_pickups_and_projectiles():
    gems = {
        "xp_gem_small": [
            "....kkkk....",
            "...kCCCCk...",
            "..kCCwwCCk..",
            "..kCccccCk..",
            "..kCccccCk..",
            "..kBccccBk..",
            "...kBBBBk...",
            "....kBBk....",
            ".....kk.....",
            "............",
            "............",
            "............",
        ],
        "xp_gem_medium": [
            "....kkkk....",
            "...keeeek...",
            "..keewgeek..",
            ".keggggggek.",
            ".keggggggGk.",
            ".kGggggggGk.",
            "..kGggggGk..",
            "...kGGGGk...",
            "....kkkk....",
            "............",
            "............",
            "............",
        ],
        "xp_gem_large": [
            "....kkkk....",
            "...kmmmmk...",
            "..kmwmmwmk..",
            ".kmmppppmmk.",
            ".kmppyyppmk.",
            ".kPppyyppPk.",
            "..kPppppPk..",
            "...kPPPPk...",
            "....kkkk....",
            "............",
            "............",
            "............",
        ],
        "gold_coin": [
            "...kkkkkk...",
            "..kYyyyyYk..",
            ".kYywyyyyYk.",
            ".kYyyYyyyYk.",
            ".kYyyYyyyYk.",
            ".kYyyYyyyYk.",
            ".kYyyyyyYYk.",
            "..kYYYYYYk..",
            "...kkkkkk...",
            "............",
            "............",
            "............",
        ],
        "heart_pickup": [
            "............",
            "..kkk..kkk..",
            ".krrrkkrRRk.",
            "krwrrkrrrrRk",
            "krwrrrrrrrRk",
            "krrrrrrrrRRk",
            ".krrrrrrRRk.",
            "..krrrrRRk..",
            "...krrRRk...",
            "....kRRk....",
            ".....kk.....",
            "............",
        ],
        "magnet_pickup": [
            "............",
            "..kkk..kkk..",
            ".kllk..kllk.",
            ".krrk..kcck.",
            ".krrk..kcck.",
            ".krrk..kcck.",
            ".krrkkkkcck.",
            ".krrrrcccck.",
            "..krrsscck..",
            "...kkkkkk...",
            "............",
            "............",
        ],
        "proj_ember": [
            "....kkkk....",
            "..kkroorkk..",
            ".krooyyook..",
            "krooywwyook.",
            "kroywwwwyok.",
            "krooywwyook.",
            ".krooyyook..",
            "..kkroorkk..",
            "....kkkk....",
            "............",
            "............",
            "............",
        ],
        "proj_orbital": [
            "....kkkk....",
            "..kkyyyykk..",
            ".kyywwwwyyk.",
            "kyywCwwCwyyk",
            "kyywwwwwwyyk",
            "koyywwwwyyok",
            ".kooyyyyook.",
            "..kkooookk..",
            "....kkkk....",
            "............",
            "............",
            "............",
        ],
        "proj_enemy_orb": [
            "...kkkkkk...",
            "..kRmmmmRk..",
            ".kRmmwwmmRk.",
            ".kRmwRRwmRk.",
            ".kRmmwwmmRk.",
            "..kRmmmmRk..",
            "...kkkkkk...",
            "............",
            "............",
            "............",
            "............",
            "............",
        ],
    }
    for name, grid in gems.items():
        draw_grid(grid, scale=2).save(os.path.join(OUT_DIR, f"{name}.png"))

    # Kunai projectile (16x8)
    kunai = [
        "........kkkk....",
        "......kklllkk...",
        "kkkkkkllwwwllk..",
        "kppkllwwwwwwwlk.",
        "kppkllwwwwwwwlk.",
        "kkkkkkllsslllk..",
        "......kkssskk...",
        "........kkkk....",
    ]
    draw_grid(kunai, scale=2).save(os.path.join(OUT_DIR, "proj_kunai.png"))

    # Treasure Chest (24x24)
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([2, 6, 21, 20], fill=PAL["u"], outline=PAL["k"])
    d.rectangle([3, 7, 20, 12], fill=PAL["U"])
    d.rectangle([2, 6, 21, 8], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([2, 12, 21, 14], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([2, 18, 21, 20], fill=PAL["Y"], outline=PAL["k"])
    d.rectangle([10, 10, 13, 16], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([11, 12, 12, 14], fill=PAL["r"])
    img.resize((48, 48), Image.NEAREST).save(os.path.join(OUT_DIR, "chest.png"))


# ---------------- SKILL & RELIC ICONS (16x16 upscaled to 32x32) ----------------

def make_icon_bg(border_col, bg_col):
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 15, 15], fill=PAL["k"])
    d.rectangle([1, 1, 14, 14], fill=bg_col, outline=border_col)
    return img, d


def generate_icons():
    # 1. Ember Bolt
    img, d = make_icon_bg(PAL["o"], PAL["d"])
    d.ellipse([4, 4, 11, 11], fill=PAL["r"], outline=PAL["k"])
    d.ellipse([5, 5, 10, 10], fill=PAL["o"])
    d.rectangle([7, 6, 8, 8], fill=PAL["y"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_ember_bolt.png"))

    # 2. Orbital Runes
    img, d = make_icon_bg(PAL["y"], PAL["d"])
    d.ellipse([3, 3, 12, 12], outline=PAL["o"])
    d.rectangle([6, 2, 9, 5], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([6, 10, 9, 13], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([2, 6, 5, 9], fill=PAL["o"], outline=PAL["k"])
    d.rectangle([10, 6, 13, 9], fill=PAL["o"], outline=PAL["k"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_orbital_runes.png"))

    # 3. Arc Lightning
    img, d = make_icon_bg(PAL["c"], PAL["d"])
    d.polygon([(9, 2), (4, 8), (8, 8), (6, 13), (12, 7), (8, 7)], fill=PAL["C"], outline=PAL["B"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_arc_lightning.png"))

    # 4. Frost Nova
    img, d = make_icon_bg(PAL["C"], PAL["B"])
    d.line([(8, 2), (8, 13)], fill=PAL["C"], width=2)
    d.line([(2, 8), (13, 8)], fill=PAL["C"], width=2)
    d.line([(4, 4), (11, 11)], fill=PAL["w"])
    d.line([(11, 4), (4, 11)], fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_frost_nova.png"))

    # 5. Shadow Kunai
    img, d = make_icon_bg(PAL["p"], PAL["d"])
    d.polygon([(12, 3), (6, 8), (8, 10), (13, 4)], fill=PAL["w"], outline=PAL["k"])
    d.line([(4, 11), (7, 8)], fill=PAL["p"], width=2)
    d.rectangle([3, 11, 5, 13], outline=PAL["m"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_shadow_kunai.png"))

    # 6. Holy Ground
    img, d = make_icon_bg(PAL["y"], PAL["R"])
    d.ellipse([2, 8, 13, 13], fill=PAL["o"], outline=PAL["y"])
    d.polygon([(8, 2), (5, 9), (11, 9)], fill=PAL["y"])
    d.polygon([(8, 4), (7, 9), (9, 9)], fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_holy_ground.png"))

    # Passives
    # 7. Swift Boots
    img, d = make_icon_bg(PAL["g"], PAL["d"])
    d.rectangle([5, 4, 9, 10], fill=PAL["c"], outline=PAL["k"])
    d.rectangle([5, 9, 12, 12], fill=PAL["c"], outline=PAL["k"])
    d.line([(3, 6), (5, 4)], fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_swift_boots.png"))

    # 8. Vital Heart
    img, d = make_icon_bg(PAL["r"], PAL["d"])
    d.polygon([(4, 5), (7, 5), (8, 7), (9, 5), (12, 5), (12, 8), (8, 12), (4, 8)], fill=PAL["r"], outline=PAL["k"])
    d.point((6, 6), fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_vital_heart.png"))

    # 9. Magnet Charm
    img, d = make_icon_bg(PAL["m"], PAL["d"])
    d.rectangle([4, 4, 6, 11], fill=PAL["r"])
    d.rectangle([9, 4, 11, 11], fill=PAL["c"])
    d.rectangle([4, 10, 11, 12], fill=PAL["l"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_magnet_charm.png"))

    # 10. Chrono Tome
    img, d = make_icon_bg(PAL["p"], PAL["d"])
    d.rectangle([4, 3, 12, 12], fill=PAL["P"], outline=PAL["y"])
    d.line([(6, 3), (6, 12)], fill=PAL["y"])
    d.rectangle([8, 6, 10, 8], fill=PAL["C"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_chrono_tome.png"))

    # 11. Might Gauntlet
    img, d = make_icon_bg(PAL["o"], PAL["d"])
    d.rectangle([4, 4, 11, 9], fill=PAL["Y"], outline=PAL["k"])
    d.rectangle([5, 9, 10, 12], fill=PAL["r"], outline=PAL["k"])
    d.line([(5, 6), (10, 6)], fill=PAL["y"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_might_gauntlet.png"))

    # 12. Crit Lens
    img, d = make_icon_bg(PAL["y"], PAL["d"])
    d.ellipse([3, 3, 12, 12], outline=PAL["y"])
    d.line([(8, 2), (8, 13)], fill=PAL["r"])
    d.line([(2, 8), (13, 8)], fill=PAL["r"])
    d.rectangle([7, 7, 8, 8], fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_crit_lens.png"))

    # --- Premium RPG Equipment & VIP Icons (v1.4.0) ---
    # 13. Sunfire Greatsword (Weapon)
    img, d = make_icon_bg(PAL["y"], PAL["R"])
    d.polygon([(12, 2), (13, 3), (7, 9), (6, 8)], fill=PAL["y"], outline=PAL["o"])
    d.line([(12, 3), (7, 8)], fill=PAL["w"])
    d.line([(4, 7), (8, 11)], fill=PAL["y"], width=2)
    d.line([(3, 12), (6, 9)], fill=PAL["U"], width=2)
    d.point((3, 12), fill=PAL["y"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_sword.png"))

    # 14. Dragonscale Plate (Armor)
    img, d = make_icon_bg(PAL["r"], PAL["d"])
    d.rectangle([4, 3, 11, 12], fill=PAL["r"], outline=PAL["k"])
    d.rectangle([2, 4, 4, 8], fill=PAL["Y"], outline=PAL["k"])
    d.rectangle([11, 4, 13, 8], fill=PAL["Y"], outline=PAL["k"])
    d.rectangle([6, 4, 9, 6], fill=PAL["y"])
    d.line([(5, 8), (10, 8)], fill=PAL["y"])
    d.line([(5, 10), (10, 10)], fill=PAL["o"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_armor.png"))

    # 15. Crown of the Archmage (Helmet)
    img, d = make_icon_bg(PAL["c"], PAL["d"])
    d.polygon([(3, 11), (3, 5), (6, 8), (8, 3), (10, 8), (12, 5), (12, 11)], fill=PAL["p"], outline=PAL["y"])
    d.rectangle([3, 10, 12, 12], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([7, 7, 8, 9], fill=PAL["C"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_helm.png"))

    # 16. Hermes Shadow Greaves (Boots)
    img, d = make_icon_bg(PAL["g"], PAL["d"])
    d.rectangle([5, 4, 9, 10], fill=PAL["p"], outline=PAL["k"])
    d.rectangle([5, 9, 12, 12], fill=PAL["P"], outline=PAL["k"])
    d.line([(2, 5), (5, 4)], fill=PAL["C"])
    d.line([(2, 7), (5, 6)], fill=PAL["w"])
    d.line([(5, 11), (12, 11)], fill=PAL["y"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_boots.png"))

    # 17. Ring of Eternal Greed (Ring)
    img, d = make_icon_bg(PAL["y"], PAL["d"])
    d.ellipse([4, 5, 11, 12], outline=PAL["y"], width=2)
    d.polygon([(8, 2), (6, 5), (8, 7), (10, 5)], fill=PAL["r"], outline=PAL["k"])
    d.point((7, 4), fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_ring.png"))

    # 18. Phoenix Soul Amulet (Amulet)
    img, d = make_icon_bg(PAL["o"], PAL["R"])
    d.arc([4, 2, 11, 8], 180, 360, fill=PAL["y"])
    d.polygon([(8, 5), (5, 9), (8, 13), (11, 9)], fill=PAL["o"], outline=PAL["y"])
    d.rectangle([7, 8, 8, 10], fill=PAL["w"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "gear_amulet.png"))

    # 19. Royal VIP Crown
    img, d = make_icon_bg(PAL["y"], PAL["P"])
    d.polygon([(2, 11), (3, 4), (6, 8), (8, 3), (10, 8), (12, 4), (13, 11)], fill=PAL["y"], outline=PAL["k"])
    d.rectangle([2, 10, 13, 12], fill=PAL["o"], outline=PAL["k"])
    d.point((8, 6), fill=PAL["r"])
    d.point((5, 9), fill=PAL["C"])
    d.point((10, 9), fill=PAL["C"])
    img.resize((32, 32), Image.NEAREST).save(os.path.join(OUT_DIR, "icon_vip_crown.png"))


# ---------------- ARENA TILES (32x32) ----------------

def generate_tiles():
    # Ashen Crypt
    for alt in (False, True):
        img = Image.new("RGBA", (32, 32), (24, 20, 34, 255))
        d = ImageDraw.Draw(img)
        # Subtle stone brick grid
        d.rectangle([0, 0, 15, 15], fill=(30, 25, 42, 255), outline=(19, 15, 28, 255))
        d.rectangle([16, 0, 31, 15], fill=(27, 23, 38, 255), outline=(19, 15, 28, 255))
        d.rectangle([0, 16, 15, 31], fill=(26, 22, 37, 255), outline=(19, 15, 28, 255))
        d.rectangle([16, 16, 31, 31], fill=(31, 26, 44, 255), outline=(19, 15, 28, 255))
        # Subtle pixel speckles
        for x, y in [(4, 5), (12, 11), (20, 4), (27, 22), (8, 26)]:
            d.point((x, y), fill=(42, 36, 58, 255))
        if alt:
            # Cracked stone + tiny glowing ember ash
            d.line([(18, 18), (22, 21), (25, 20)], fill=(15, 12, 22, 255))
            d.point((22, 22), fill=(180, 74, 34, 255))
            d.point((7, 9), fill=(52, 44, 70, 255))
        name = "tile_crypt_alt.png" if alt else "tile_crypt.png"
        img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT_DIR, name))

    # Cursed Forest
    for alt in (False, True):
        img = Image.new("RGBA", (32, 32), (18, 30, 26, 255))
        d = ImageDraw.Draw(img)
        for x, y in [(3, 4), (11, 8), (22, 6), (6, 18), (16, 24), (27, 17), (12, 29)]:
            d.rectangle([x, y, x + 1, y], fill=(26, 44, 36, 255))
        for x, y in [(8, 12), (24, 25), (19, 11)]:
            d.point((x, y), fill=(13, 22, 19, 255))
        if alt:
            # Tiny glowing twilight mushroom
            d.rectangle([14, 15, 15, 17], fill=(160, 150, 140, 255))
            d.rectangle([13, 13, 16, 14], fill=(78, 196, 172, 255))
            d.point((14, 13), fill=(176, 246, 232, 255))
        name = "tile_forest_alt.png" if alt else "tile_forest.png"
        img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT_DIR, name))

    # Obsidian Citadel
    for alt in (False, True):
        img = Image.new("RGBA", (32, 32), (26, 16, 22, 255))
        d = ImageDraw.Draw(img)
        d.rectangle([0, 0, 31, 31], outline=(18, 10, 16, 255))
        d.line([(0, 16), (31, 16)], fill=(18, 10, 16, 255))
        d.line([(16, 0), (16, 31)], fill=(18, 10, 16, 255))
        for x, y in [(5, 6), (22, 8), (9, 22), (25, 26)]:
            d.point((x, y), fill=(44, 24, 34, 255))
        if alt:
            # Faint lava fissure
            d.line([(6, 12), (10, 14), (13, 12)], fill=(192, 54, 34, 255))
            d.point((10, 14), fill=(246, 146, 42, 255))
        name = "tile_citadel_alt.png" if alt else "tile_citadel.png"
        img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT_DIR, name))

    # Frozen Sanctum (Act IV)
    for alt in (False, True):
        img = Image.new("RGBA", (32, 32), (16, 28, 46, 255))
        d = ImageDraw.Draw(img)
        d.rectangle([0, 0, 15, 15], fill=(20, 36, 58, 255), outline=(12, 22, 36, 255))
        d.rectangle([16, 0, 31, 15], fill=(18, 33, 54, 255), outline=(12, 22, 36, 255))
        d.rectangle([0, 16, 15, 31], fill=(18, 34, 55, 255), outline=(12, 22, 36, 255))
        d.rectangle([16, 16, 31, 31], fill=(22, 39, 62, 255), outline=(12, 22, 36, 255))
        for x, y in [(4, 6), (21, 5), (9, 23), (26, 25)]:
            d.point((x, y), fill=(48, 92, 138, 255))
        if alt:
            # Tiny sparkling frost crystal
            d.line([(12, 13), (12, 18)], fill=(120, 214, 248, 255))
            d.line([(10, 15), (14, 15)], fill=(120, 214, 248, 255))
            d.point((12, 15), fill=(235, 250, 255, 255))
        name = "tile_sanctum_alt.png" if alt else "tile_sanctum.png"
        img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT_DIR, name))

    # Abyssal Rift (Act V)
    for alt in (False, True):
        img = Image.new("RGBA", (32, 32), (18, 12, 30, 255))
        d = ImageDraw.Draw(img)
        d.rectangle([0, 0, 31, 31], outline=(11, 7, 20, 255))
        d.line([(0, 16), (31, 16)], fill=(11, 7, 20, 255))
        d.line([(16, 0), (16, 31)], fill=(11, 7, 20, 255))
        for x, y in [(6, 5), (24, 9), (8, 24), (22, 27)]:
            d.point((x, y), fill=(42, 24, 68, 255))
        if alt:
            # Cosmic violet reality rift
            d.line([(7, 10), (11, 14), (15, 11)], fill=(146, 66, 208, 255))
            d.point((11, 14), fill=(224, 96, 224, 255))
            d.point((24, 22), fill=(255, 212, 68, 255))
        name = "tile_rift_alt.png" if alt else "tile_rift.png"
        img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT_DIR, name))


# ---------------- BITMAP DAMAGE FONT ATLAS (16 glyphs x 16x20 = 256x20) ----------------

def generate_damage_font():
    # Crisp 5x7 arcade bitmap glyphs: '0'-'9', '+', '-', '!', 'g', 'H', 'P'
    glyphs = {
        "0": [
            " ### ",
            "#   #",
            "#  ##",
            "# # #",
            "##  #",
            "#   #",
            " ### ",
        ],
        "1": [
            "  #  ",
            " ##  ",
            "  #  ",
            "  #  ",
            "  #  ",
            "  #  ",
            "#####",
        ],
        "2": [
            " ### ",
            "#   #",
            "    #",
            "  ## ",
            " #   ",
            "#    ",
            "#####",
        ],
        "3": [
            " ### ",
            "#   #",
            "    #",
            "  ## ",
            "    #",
            "#   #",
            " ### ",
        ],
        "4": [
            "   # ",
            "  ## ",
            " # # ",
            "#  # ",
            "#####",
            "   # ",
            "   # ",
        ],
        "5": [
            "#####",
            "#    ",
            "#### ",
            "    #",
            "    #",
            "#   #",
            " ### ",
        ],
        "6": [
            " ### ",
            "#    ",
            "#### ",
            "#   #",
            "#   #",
            "#   #",
            " ### ",
        ],
        "7": [
            "#####",
            "    #",
            "   # ",
            "  #  ",
            "  #  ",
            "  #  ",
            "  #  ",
        ],
        "8": [
            " ### ",
            "#   #",
            "#   #",
            " ### ",
            "#   #",
            "#   #",
            " ### ",
        ],
        "9": [
            " ### ",
            "#   #",
            "#   #",
            " ####",
            "    #",
            "   # ",
            " ##  ",
        ],
        "+": [
            "     ",
            "  #  ",
            "  #  ",
            "#####",
            "  #  ",
            "  #  ",
            "     ",
        ],
        "-": [
            "     ",
            "     ",
            "     ",
            "#####",
            "     ",
            "     ",
            "     ",
        ],
        "!": [
            "  #  ",
            "  #  ",
            "  #  ",
            "  #  ",
            "  #  ",
            "     ",
            "  #  ",
        ],
        "g": [
            "     ",
            "     ",
            " ####",
            "#   #",
            " ####",
            "    #",
            " ### ",
        ],
        "H": [
            "#   #",
            "#   #",
            "#   #",
            "#####",
            "#   #",
            "#   #",
            "#   #",
        ],
        "P": [
            "#### ",
            "#   #",
            "#   #",
            "#### ",
            "#    ",
            "#    ",
            "#    ",
        ],
    }
    order = "0123456789+-!gHP"
    cell_w, cell_h = 8, 10  # 1x pixel space (upscaled 2x -> 16x20 per glyph)
    atlas = Image.new("RGBA", (cell_w * len(order), cell_h), (0, 0, 0, 0))
    px = atlas.load()

    outline_col = (10, 6, 16, 255)
    fill_col = (255, 255, 255, 255)

    for idx, ch in enumerate(order):
        rows = glyphs[ch]
        ox = idx * cell_w + 1
        oy = 1
        # Pass 1: 8-neighbor thick black pixel outline
        for r, row in enumerate(rows):
            for c, val in enumerate(row):
                if val == "#":
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            if dx == 0 and dy == 0:
                                continue
                            nx, ny = ox + c + dx, oy + r + dy
                            if idx * cell_w <= nx < (idx + 1) * cell_w and 0 <= ny < cell_h:
                                px[nx, ny] = outline_col
        # Pass 2: pure white core pixels (tinted dynamically via drawAtlas BlendMode.modulate)
        for r, row in enumerate(rows):
            for c, val in enumerate(row):
                if val == "#":
                    px[ox + c, oy + r] = fill_col

    atlas.resize((cell_w * len(order) * 2, cell_h * 2), Image.NEAREST).save(
        os.path.join(OUT_DIR, "damage_font.png")
    )


if __name__ == "__main__":
    generate_heroes()
    generate_enemies()
    generate_pickups_and_projectiles()
    generate_icons()
    generate_tiles()
    generate_damage_font()
    files = sorted(os.listdir(OUT_DIR))
    print(f"Generated {len(files)} pixel art assets in {OUT_DIR}")
