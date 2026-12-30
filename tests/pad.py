"""Serve web/ on 127.0.0.1:8765 and run with Python Playwright and Chromium."""
from shutil import which

from playwright.sync_api import sync_playwright


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(executable_path=which("chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, has_touch=True)
    page.goto("http://127.0.0.1:8765/")
    page.tap("#light")
    page.wait_for_selector("#pad.hint")
    pad = page.locator("#pad")
    box = pad.bounding_box()
    x = box["x"] + box["width"] / 2
    y = box["y"] + box["height"] / 2
    page.mouse.move(x + 50, y)
    page.mouse.down()
    assert pad.get_attribute("data-d") == "1,0"
    page.mouse.move(x, y)
    assert pad.get_attribute("data-d") == ""
    page.mouse.move(x, y - 50)
    assert pad.get_attribute("data-d") == "0,-1"
    page.mouse.up()
    assert pad.get_attribute("data-d") == ""
    browser.close()
