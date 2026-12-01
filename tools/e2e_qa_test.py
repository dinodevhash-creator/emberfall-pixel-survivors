#!/usr/bin/env python3
"""Layer 4: Interactive E2E QA script testing full user journey with zero runtime errors."""

import functools
import http.server
import os
import socketserver
import threading
import time
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_DIR = os.path.join(ROOT, "build", "web")


def start_server():
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=WEB_DIR)
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def main():
    httpd, port = start_server()
    url = f"http://127.0.0.1:{port}/index.html"
    page_errors = []
    console_errors = []

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                headless=True,
                args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-webgl"],
            )
            context = browser.new_context(
                viewport={"width": 450, "height": 800},
                device_scale_factor=2.0,
            )
            page = context.new_page()
            page.on("pageerror", lambda e: page_errors.append(str(e)))
            page.on(
                "console",
                lambda m: console_errors.append(m.text) if m.type == "error" else None,
            )

            page.goto(url, wait_until="networkidle", timeout=60000)
            time.sleep(4.0)

            # 1. Start Survival Run from Main Menu
            page.mouse.click(225, 652)
            time.sleep(2.5)

            # 2. Kite enemies using 1-hand drag for ~12s to rack up kills, XP, and level-up
            page.mouse.move(225, 580)
            page.mouse.down()
            waypoints = [
                (280, 560, 1.5),
                (260, 515, 1.5),
                (170, 540, 1.5),
                (195, 625, 1.5),
                (270, 610, 1.5),
                (225, 530, 1.5),
                (175, 595, 1.5),
                (265, 575, 1.5),
            ]
            for wx, wy, dur in waypoints:
                page.mouse.move(wx, wy, steps=8)
                time.sleep(dur)
            page.mouse.up()

            # 3. Tap center card area in case Level-Up opened
            page.mouse.click(225, 360)
            time.sleep(0.8)

            # 4. Pause -> Resume -> Pause -> Return to Sanctuary
            page.mouse.click(422, 46)
            time.sleep(0.7)
            # Resume Battle button (~x=225, y=545)
            page.mouse.click(225, 545)
            time.sleep(0.8)
            # Pause again
            page.mouse.click(422, 46)
            time.sleep(0.7)
            # Return to Sanctuary (~x=225, y=605)
            page.mouse.click(225, 605)
            time.sleep(1.2)

            # 5. Open Armory & verify no crash
            page.mouse.click(330, 718)
            time.sleep(1.0)
            browser.close()
    finally:
        httpd.shutdown()

    print(f"E2E Page errors: {len(page_errors)}")
    print(f"E2E Console errors: {len(console_errors)}")
    if page_errors:
        print("PAGE ERRORS:", page_errors)
        raise SystemExit(1)
    if console_errors:
        print("CONSOLE ERRORS:", console_errors)
        raise SystemExit(1)
    print("E2E INTERACTIVE QA: PASS (0 errors)")


if __name__ == "__main__":
    main()
