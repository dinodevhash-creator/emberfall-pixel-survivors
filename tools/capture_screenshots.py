#!/usr/bin/env python3
"""Capture authentic 1080x1920 portrait Play Store screenshots for v1.2.0."""

import functools
import http.server
import os
import socketserver
import threading
import time
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_DIR = os.path.join(ROOT, "build", "web")
OUT_DIR = os.path.join(ROOT, "play_store_assets", "screenshots")
os.makedirs(OUT_DIR, exist_ok=True)


def start_static_server():
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=WEB_DIR)
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    return httpd, port


def main():
    httpd, port = start_static_server()
    url = f"http://127.0.0.1:{port}/index.html"
    errors = []

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                headless=True,
                args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-webgl"],
            )
            # 450 x 800 at 2.4x DPR = exact 1080x1920 Full HD Portrait!
            context = browser.new_context(
                viewport={"width": 450, "height": 800},
                device_scale_factor=2.4,
            )
            page = context.new_page()
            page.on("pageerror", lambda e: errors.append(str(e)))

            page.goto(url, wait_until="networkidle", timeout=60000)
            time.sleep(4.5)

            # 1. Main Menu v1.2.0
            page.screenshot(path=os.path.join(OUT_DIR, "01_main_menu.png"))
            print("Captured 01_main_menu.png")

            # 2. Tap KRONIK (bottom-left of Row 3: ~x=85, y=735)
            page.mouse.click(85, 735)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "07_chronicle_codex.png"))
            print("Captured 07_chronicle_codex.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 3. Tap MISI 15 (bottom-center of Row 3: ~x=245, y=735)
            page.mouse.click(245, 735)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "08_quests_achievements.png"))
            print("Captured 08_quests_achievements.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 4. Tap PROLOG (bottom-right of Row 3: ~x=380, y=735)
            page.mouse.click(380, 735)
            time.sleep(2.0)
            page.mouse.click(225, 500)
            time.sleep(0.4)
            page.screenshot(path=os.path.join(OUT_DIR, "06_story_prologue.png"))
            print("Captured 06_story_prologue.png")
            page.mouse.click(390, 30)
            time.sleep(0.9)

            # 5. Tap HEROES & ACTS (~x=120, y=682)
            page.mouse.click(120, 682)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "02_heroes_arenas.png"))
            print("Captured 02_heroes_arenas.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 6. Tap ARMORY (~x=330, y=682)
            page.mouse.click(330, 682)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "03_armory.png"))
            print("Captured 03_armory.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 7. Tap START SURVIVAL RUN (~x=225, y=625) -> Act I Briefing -> Skip into Combat
            page.mouse.click(225, 625)
            time.sleep(1.1)
            page.mouse.click(390, 30)
            time.sleep(2.0)
            page.screenshot(path=os.path.join(OUT_DIR, "04_combat_action.png"))
            print("Captured 04_combat_action.png")

            # 8. Pause overlay
            page.mouse.click(422, 46)
            time.sleep(0.9)
            page.screenshot(path=os.path.join(OUT_DIR, "05_pause_stats.png"))
            print("Captured 05_pause_stats.png")

            browser.close()
    finally:
        httpd.shutdown()

    if errors:
        print("Page errors:", errors)
        raise SystemExit(1)
    print("Zero runtime page errors! All 8 Play Store screenshots captured cleanly.")


if __name__ == "__main__":
    main()
