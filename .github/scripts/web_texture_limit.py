"""Shrink 3D textures for the browser build only (used by web-pages.yml).

The game's 3D textures are 2048-4096 px, which made the web download about
300 MB. This sets Godot's import option process/size_limit on every texture
outside the UI folders, so the CI machine re-imports them smaller before the
Web export. UI images keep their full size: many are sheets whose pieces are
cut out by pixel (Kit.piece), so a smaller sheet breaks every button. Nothing here is committed back: it
only changes the CI machine's copy, so the PC and Android builds are untouched.

Usage: python3 web_texture_limit.py <project_dir> <max_px>
"""
import os
import re
import sys

UI = ("assets/UI/", "assets/premium/ui/")


def main() -> None:
    root, limit = sys.argv[1], int(sys.argv[2])
    changed = 0
    for folder, _dirs, files in os.walk(os.path.join(root, "assets")):
        rel = os.path.relpath(folder, root).replace(os.sep, "/")
        if (rel + "/").startswith(UI):
            continue
        for name in files:
            if not name.endswith(".import"):
                continue
            path = os.path.join(folder, name)
            with open(path, encoding="utf-8") as f:
                text = f.read()
            if 'importer="texture"' not in text or "process/size_limit=" not in text:
                continue
            new_text = re.sub(r"process/size_limit=\d+", f"process/size_limit={limit}", text)
            if new_text != text:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(new_text)
                changed += 1
    print(f"web_texture_limit: {changed} textures limited to {limit}px")


if __name__ == "__main__":
    main()
