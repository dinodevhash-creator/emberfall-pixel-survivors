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
            # Wait for Flutter web engine & assets to render
            time.sleep(4.5)

            # 1. Main Menu
            page.screenshot(path=os.path.join(OUT_DIR, "01_main_menu.png"))
            print("Captured 01_main_menu.png")

            # 2. Tap HEROES & ARENAS (bottom-left secondary button: ~x=120, y=718)
            page.mouse.click(120, 718)
            time.sleep(1.2)
            page.screenshot(path=os.path.join(OUT_DIR, "02_heroes_arenas.png"))
            print("Captured 02_heroes_arenas.png")

            # Tap back button (top-left: x=34, y=36)
            page.mouse.click(34, 36)
            time.sleep(1.0)

            # 3. Tap ARMORY (bottom-right secondary button: ~x=330, y=718)
            page.mouse.click(330, 718)
            time.sleep(1.2)
            page.screenshot(path=os.path.join(OUT_DIR, "03_armory.png"))
            print("Captured 03_armory.png")

            # Tap back button
            page.mouse.click(34, 36)
            time.sleep(1.0)

            # 4. Tap START SURVIVAL RUN (main CTA button: ~x=225, y=652)
            page.mouse.click(225, 652)
            time.sleep(2.5)

            # Simulate real 1-hand drag movement & kiting enemies for ~7 seconds so fireballs,
            # slimes, bats, damage numbers, and XP gems fill the arena!
            page.mouse.move(225, 580)
            page.mouse.down()
            for dx, dy, dur in [
                (270, 560, 1.5),
                (250, 535, 1.5),
                (180, 550, 1.5),
                (205, 620, 1.5),
                (260, 595, 1.2),
            ]:
                page.mouse.move(dx, dy, steps=10)
                time.sleep(dur)
            page.screenshot(path=os.path.join(OUT_DIR, "04_combat_action.png"))
            page.mouse.up()
            print("Captured 04_combat_action.png")

            # 5. Pause overlay (tap top-right pause button ~x=422, y=46)
            page.mouse.click(422, 46)
            time.sleep(0.9)
            page.screenshot(path=os.path.join(OUT_DIR, "05_pause_stats.png"))
            print("Captured 05_pause_stats.png")

            browser.close()
    finally:
        httpd.shutdown()

    if errors:
        print("Page errors:", errors)
    else:
        print("Zero runtime page errors! All 5 Play Store screenshots captured cleanly.")


if __name__ == "__main__":
    main()
