#!/usr/bin/env python3
"""Capture authentic 1080x1920 portrait Play Store screenshots from the built Flutter Web app."""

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

            # 1. Main Menu (v1.1.0 with Story Campaign & Chronicle buttons)
            page.screenshot(path=os.path.join(OUT_DIR, "01_main_menu.png"))
            print("Captured 01_main_menu.png")

            # 2. Tap PROLOG button (bottom-right of story row: ~x=365, y=735)
            page.mouse.click(365, 735)
            time.sleep(2.2)
            # Tap center once to reveal full text cleanly
            page.mouse.click(225, 500)
            time.sleep(0.5)
            page.screenshot(path=os.path.join(OUT_DIR, "06_story_prologue.png"))
            print("Captured 06_story_prologue.png")
            # Skip prologue (top-right: ~x=390, y=30)
            page.mouse.click(390, 30)
            time.sleep(0.9)

            # 3. Tap CHRONICLE & LORE (bottom-left of story row: ~x=150, y=735)
            page.mouse.click(150, 735)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "07_chronicle_codex.png"))
            print("Captured 07_chronicle_codex.png")
            # Back to menu (top-left: x=34, y=36)
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 4. Tap HEROES & ARENAS (~x=120, y=680)
            page.mouse.click(120, 680)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "02_heroes_arenas.png"))
            print("Captured 02_heroes_arenas.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 5. Tap ARMORY (~x=330, y=680)
            page.mouse.click(330, 680)
            time.sleep(1.0)
            page.screenshot(path=os.path.join(OUT_DIR, "03_armory.png"))
            print("Captured 03_armory.png")
            page.mouse.click(34, 36)
            time.sleep(0.9)

            # 6. Tap START SURVIVAL RUN (~x=225, y=620) -> first-time Act I Briefing opens
            page.mouse.click(225, 620)
            time.sleep(1.2)
            # Skip Act I Briefing into live combat
            page.mouse.click(390, 30)
            time.sleep(2.2)

            # Capture live combat with opening hero RPG dialogue bar visible!
            page.mouse.move(225, 580)
            page.mouse.down()
            for dx, dy, dur in [
                (270, 560, 1.0),
                (250, 535, 1.0),
            ]:
                page.mouse.move(dx, dy, steps=8)
                time.sleep(dur)
            page.screenshot(path=os.path.join(OUT_DIR, "04_combat_action.png"))
            page.mouse.up()
            print("Captured 04_combat_action.png")

            # 7. Pause overlay (top-right pause button ~x=422, y=46)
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
    print("Zero runtime page errors! All 7 Play Store screenshots captured cleanly.")


if __name__ == "__main__":
    main()
