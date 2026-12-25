"""The six steps of a mission as small pictures for গেমের যাত্রা: cut from pictures of the game itself.

    python tools/ui/step_thumbs.py <folder with intro.jpg practice.jpg run.jpg special.jpg check.jpg celebrate.jpg, 16:9>

Writes assets/premium/ui/family/T_Steps.png (scripts/ui/family_pictures.gd says where each lies)."""
import os, sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
W, H = 480, 300
# What of each picture is shown: left, top, width (shares of the picture); the height follows.
CUT = {"intro": (.10, .13, .80), "practice": (.06, .14, .80), "run": (.16, .06, .68), "special": (.08, .10, .82), "check": (.12, .16, .76), "celebrate": (.10, .06, .80)}
sheet = Image.new("RGB", (W * 2, H * 3))
for i, (name, (x, y, w)) in enumerate(CUT.items()):
    im = Image.open(os.path.join(sys.argv[1], name + ".jpg")).convert("RGB"); a, b = im.size; w = w * a; h = w * H / W; y = min(y * b, b - h)
    sheet.paste(im.crop((int(x * a), int(y), int(x * a + w), int(y + h))).resize((W, H), Image.LANCZOS), (W * (i % 2), H * (i // 2)))
sheet.save(os.path.join(ROOT, "assets", "premium", "ui", "family", "T_Steps.png")); print(sheet.size)
