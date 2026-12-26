"""Dress the exported web page for parents and teachers (used by web-pages.yml).

Godot's own page has an English title, a bare grey loading screen and nothing
for a phone held upright (the game is landscape). This changes the exported
index.html only, never the project. It stops the build if Godot's page no
longer looks as expected.

Usage: python3 web_page.py <folder of index.html>
"""
import os
import re
import shutil
import sys

URL = "https://arvi-saleque.github.io/Tarjweed-runner/"
NAME = "তাজবীদ রানার"
ABOUT = "৫ থেকে ৭ বছরের শিশুদের আরবি হরফ আর পড়া শেখার খেলা। বিজ্ঞাপন নেই।"
HEAD = f"""<title>{NAME}</title>
		<script>Object.defineProperty(document, "title", {{ get: () => "{NAME}", set: () => {{}} }}); // (the engine writes the project's name)</script>
		<meta name="description" content="{ABOUT}">
		<meta property="og:title" content="{NAME}">
		<meta property="og:description" content="{ABOUT}">
		<meta property="og:url" content="{URL}">
		<meta property="og:image" content="{URL}share.jpg">
		<style>
#wait, #turn {{ font: 600 20px/1.6 'Noto Sans Bengali', 'Hind Siliguri', 'Nirmala UI', sans-serif; color: #fff7e3; text-align: center; }}
#status {{ background: #0f4d3a; }}
#wait {{ position: absolute; bottom: 14%; z-index: 1; margin: 0 1rem; padding: .3rem 1rem; border-radius: 1rem; background: #0f4d3acc; }}
#turn {{ display: none; position: fixed; inset: 0; z-index: 9; background: #0f4d3a; align-items: center; justify-content: center; padding: 2rem; font-size: 26px; }}
@media (orientation: portrait) and (pointer: coarse) {{ #turn {{ display: flex; }} }}
		</style>"""


def once(pattern: str, new: str, text: str) -> str:
    text, n = re.subn(pattern, lambda _m: new, text)
    assert n == 1, f"{pattern!r} found {n} times in Godot's page"
    return text


def main() -> None:
    folder = sys.argv[1]
    path = os.path.join(folder, "index.html")
    with open(path, encoding="utf-8") as f:
        page = f.read()
    page = once(r'<html lang="en">', '<html lang="bn">', page)
    page = once(r"<title>.*?</title>", HEAD, page)
    page = once(r'<div id="status">', '<div id="status">\n\t\t\t<div id="wait">খেলাটা নামছে। প্রথমবার ১৪০ MB-র মতো লাগে, একটু অপেক্ষা করুন।</div>', page)
    page = once(r"<body>", '<body>\n\t\t<div id="turn">ফোনটা কাত করে ধরুন,<br>তাহলে খেলা দেখা যাবে।</div>', page)
    page = once(r'src="index\.png"', 'src="share.jpg"', page)
    with open(path, "w", encoding="utf-8") as f:
        f.write(page)
    shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "web", "share.jpg"), folder)
    print("web_page: title, loading text, turn-your-phone note and link picture added")


if __name__ == "__main__":
    main()
