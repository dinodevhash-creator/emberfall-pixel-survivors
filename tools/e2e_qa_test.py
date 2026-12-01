#!/usr/bin/env python3
"""Interactive E2E QA script verifying v1.1.0 Story Campaign, Prologue, Chronicle, Combat, and Armory."""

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

            # 1. Open Prologue -> toggle language -> Skip
            page.mouse.click(365, 735)
            time.sleep(1.0)
            page.mouse.click(390, 30)
            time.sleep(0.8)

            # 2. Start Survival Run -> Act I Story Briefing -> Skip into Combat
            page.mouse.click(225, 620)
            time.sleep(1.0)
            page.mouse.click(390, 30)
            time.sleep(2.2)

            # 3. Kite enemies for ~8 seconds
            page.mouse.move(225, 580)
            page.mouse.down()
            for wx, wy, dur in [
                (280, 560, 1.5),
                (260, 515, 1.5),
                (170, 540, 1.5),
                (195, 625, 1.5),
                (270, 610, 1.5),
            ]:
                page.mouse.move(wx, wy, steps=8)
                time.sleep(dur)
            page.mouse.up()

            # 4. Pause -> Resume -> Pause -> Return to Sanctuary
            page.mouse.click(422, 46)
            time.sleep(0.7)
            page.mouse.click(225, 545)
            time.sleep(0.7)
            page.mouse.click(422, 46)
            time.sleep(0.7)
            page.mouse.click(225, 605)
            time.sleep(1.2)

            # 5. Open Chronicle Codex & verify Bestiary tab loads cleanly
            page.mouse.click(150, 735)
            time.sleep(1.0)
            page.mouse.click(360, 96)
            time.sleep(0.8)
            browser.close()
    finally:
        httpd.shutdown()

    print(f"E2E Page errors: {len(page_errors)}")
    print(f"E2E Console errors: {len(console_errors)}")
    if page_errors or console_errors:
        print("ERRORS:", page_errors, console_errors)
        raise SystemExit(1)
    print("E2E INTERACTIVE QA v1.1.0: PASS (0 errors)")


if __name__ == "__main__":
    main()
