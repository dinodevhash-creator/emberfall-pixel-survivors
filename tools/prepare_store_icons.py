#!/usr/bin/env python3
"""Prepare Play Store 512x512 icon, 1024x500 feature graphic, and Android adaptive launcher icons."""

import os
import sys
from PIL import Image, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLAY_DIR = os.path.join(ROOT, "play_store_assets")
RES_DIR = os.path.join(ROOT, "android", "app", "src", "main", "res")
IMG_DIR = os.path.join(ROOT, "assets", "images")

os.makedirs(PLAY_DIR, exist_ok=True)
os.makedirs(os.path.join(PLAY_DIR, "screenshots"), exist_ok=True)
os.makedirs(IMG_DIR, exist_ok=True)


def main():
    icon_src = sys.argv[1]
    feature_src = sys.argv[2]

    # 1. Play Store 512x512 opaque PNG icon
    icon = Image.open(icon_src).convert("RGB")
    icon_512 = ImageOps.fit(icon, (512, 512), method=Image.LANCZOS)
    icon_512.save(os.path.join(PLAY_DIR, "icon_512x512.png"), format="PNG", optimize=True)
    # Also bundle a crisp 256x256 emblem for in-game Main Menu logo
    icon_512.resize((256, 256), Image.LANCZOS).save(os.path.join(IMG_DIR, "logo_emblem.png"), format="PNG", optimize=True)

    # 2. Play Store 1024x500 opaque PNG feature graphic
    feat = Image.open(feature_src).convert("RGB")
    feat_1024 = ImageOps.fit(feat, (1024, 500), method=Image.LANCZOS)
    feat_1024.save(os.path.join(PLAY_DIR, "feature_graphic_1024x500.png"), format="PNG", optimize=True)
    # Also save a compressed banner for in-game menu backdrop
    feat_1024.resize((768, 375), Image.LANCZOS).save(os.path.join(IMG_DIR, "menu_backdrop.png"), format="PNG", optimize=True)

    # 3. Android Launcher Icons (legacy + adaptive foreground)
    legacy_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    fg_sizes = {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }
    for folder, size in legacy_sizes.items():
        out_dir = os.path.join(RES_DIR, folder)
        os.makedirs(out_dir, exist_ok=True)
        icon_512.resize((size, size), Image.LANCZOS).save(os.path.join(out_dir, "ic_launcher.png"), format="PNG", optimize=True)

    for folder, size in fg_sizes.items():
        out_dir = os.path.join(RES_DIR, folder)
        os.makedirs(out_dir, exist_ok=True)
        # Adaptive icon safe zone is central 66% (72/108); scale art into 76% centered on transparent canvas
        canvas = Image.new("RGBA", (size, size), (19, 10, 32, 0))
        inner = int(size * 0.78)
        resized = icon_512.convert("RGBA").resize((inner, inner), Image.LANCZOS)
        offset = (size - inner) // 2
        canvas.paste(resized, (offset, offset))
        canvas.save(os.path.join(out_dir, "ic_launcher_foreground.png"), format="PNG", optimize=True)

    # Adaptive icon XML + background color
    anydpi_dir = os.path.join(RES_DIR, "mipmap-anydpi-v26")
    os.makedirs(anydpi_dir, exist_ok=True)
    with open(os.path.join(anydpi_dir, "ic_launcher.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@color/ic_launcher_background"/>\n'
            '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
            '</adaptive-icon>\n'
        )
    values_dir = os.path.join(RES_DIR, "values")
    os.makedirs(values_dir, exist_ok=True)
    with open(os.path.join(values_dir, "ic_launcher_background.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<resources>\n'
            '    <color name="ic_launcher_background">#130A20</color>\n'
            '</resources>\n'
        )
    print("Prepared Play Store icon (512x512), feature graphic (1024x500), and Android adaptive icons!")


if __name__ == "__main__":
    main()
