"""Open the Streamlit app in a headless browser, wake it if it's asleep, and confirm it runs.

Exits with code 1 if the app doesn't come up, so the GitHub Actions run fails and emails you.
"""

import os
import re
import sys

from playwright.sync_api import Error as PlaywrightError
from playwright.sync_api import sync_playwright

APP_URL = os.environ.get("APP_URL", "https://retail-revenue-analysis.streamlit.app/")
APP_TITLE = "Retail Revenue Leakage Simulator"
WAKE_BUTTON = re.compile("get this app back up", re.IGNORECASE)


def app_is_running(page):
    """True if the app's title is visible in the page or any frame inside it."""
    for frame in page.frames:
        try:
            if frame.get_by_text(APP_TITLE).count() > 0:
                return True
        except PlaywrightError:  # a frame can detach while the page loads:
            continue
    return False


def main():
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch()
        page = browser.new_page()
        page.goto(APP_URL, wait_until="domcontentloaded", timeout=60_000)
        page.wait_for_timeout(10_000)

        wake_button = page.get_by_role("button", name=WAKE_BUTTON)
        if wake_button.count() > 0:
            print("App was asleep: clicking the wake-up button.")
            wake_button.first.click()

        # Give the app up to 3 minutes to start, checking every 10 seconds
        for _ in range(18):
            if app_is_running(page):
                print("App is running.")
                browser.close()
                return
            page.wait_for_timeout(10_000)

        browser.close()
        print("App did not come up within 3 minutes.")
        sys.exit(1)


if __name__ == "__main__":
    main()