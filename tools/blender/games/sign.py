"""The painted wooden sign of the board games (join_world.gd: draw_sign), by day and by night. Plain Python:
  python tools/blender/games/sign.py      -> assets/premium/games/T_Sign.png, T_SignNight.png"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "assets", "premium", "games"); S = 2; W, H = 1008, 342   # BOARD 940 x 270 with its frame


def plank(w, h, seed, base, dark):
    r = np.random.default_rng(seed); y = np.linspace(0, 1, h)[:, None]; x = np.linspace(0, 1, w)[None, :]; g = np.zeros((h, w))
    for k in range(9): g += np.sin((y * r.uniform(8, 60) + .25 * np.sin(x * r.uniform(2, 7) + r.uniform(0, 6)) * r.uniform(.4, 2)) * 6.28 + r.uniform(0, 6)) * r.uniform(.3, 1)
    g = (g - g.min()) / (g.max() - g.min()); c = np.array(dark)[None, None] + (np.array(base) - np.array(dark))[None, None] * (.35 + .65 * g[..., None]); return Image.fromarray(np.clip(c, 0, 255).astype(np.uint8))


def sign(name, face, face2, base, dark, gold, petal):
    w, h = W * S, H * S; im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); m = lambda box, r: (lambda k: (ImageDraw.Draw(k).rounded_rectangle([v * S for v in box], r * S, fill=255), k)[1])(Image.new("L", (w, h), 0))
    shadow = m((16, 22, W - 12, H - 4), 34).filter(ImageFilter.GaussianBlur(9 * S)); im.paste((30, 20, 10, 255), (0, 0), shadow.point(lambda v: int(v * .34)))
    for x in (150, W - 150): im.paste(plank(26 * S, 60 * S, int(x), base, dark), (int((x - 13) * S), 0), m((x - 13, 0, x + 13, 40), 8).crop((int((x - 13) * S), 0, int((x + 13) * S), 60 * S)))     # two hangers
    im.paste(plank(w, h, 5, base, dark), (0, 0), m((8, 14, W - 8, H - 16), 34)); d = ImageDraw.Draw(im); d.rounded_rectangle([v * S for v in (8, 14, W - 8, H - 16)], 34 * S, outline=tuple(int(v * .62) for v in dark) + (255,), width=4 * S); d.rounded_rectangle([v * S for v in (13, 19, W - 13, H - 21)], 30 * S, outline=tuple(min(255, int(v * 1.16)) for v in base) + (150,), width=2 * S)
    y, x = np.mgrid[0:h, 0:w]; t = np.clip(((x / w - .5) ** 2 * 1.6 + (y / h - .5) ** 2 * 2.2), 0, 1)[..., None]; r = np.random.default_rng(3).normal(size=(h // 6 + 1, w // 6 + 1)); n = np.asarray(Image.fromarray(((r - r.min()) / (r.max() - r.min()) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(float)[..., None] / 255 - .5
    paper = np.array(face)[None, None] * (1 - t) + np.array(face2)[None, None] * t + n * 7; im.paste(Image.fromarray(np.clip(paper, 0, 255).astype(np.uint8)), (0, 0), m((34, 40, W - 34, H - 42), 20)); d.rounded_rectangle([v * S for v in (34, 40, W - 34, H - 42)], 20 * S, outline=tuple(int(v * .7) for v in dark) + (255,), width=3 * S); d.rounded_rectangle([v * S for v in (42, 48, W - 42, H - 50)], 15 * S, outline=gold + (150,), width=2 * S)
    for cx, cy in ((27, 33), (W - 27, 33), (27, H - 35), (W - 27, H - 35)):                                    # a painted flower in every corner of the frame
        for k in range(6): a = math.pi * k / 3; d.ellipse([(cx + math.cos(a) * 7 - 5.5) * S, (cy + math.sin(a) * 7 - 5.5) * S, (cx + math.cos(a) * 7 + 5.5) * S, (cy + math.sin(a) * 7 + 5.5) * S], fill=petal + (255,))
        d.ellipse([(cx - 4.5) * S, (cy - 4.5) * S, (cx + 4.5) * S, (cy + 4.5) * S], fill=gold + (255,))
    for i in range(26):                                                                                    # dots along the frame
        x0 = 70 + (W - 140) * i / 25
        for yy in (27, H - 29): d.ellipse([(x0 - 2.6) * S, (yy - 2.6) * S, (x0 + 2.6) * S, (yy + 2.6) * S], fill=(gold if i % 2 else petal) + (255,))
    if name.endswith("Night"): q = random.Random(4); [d.ellipse([(a - b) * S, (c - b) * S, (a + b) * S, (c + b) * S], fill=(255, 246, 200, q.randint(90, 200))) for a, c, b in [(q.uniform(60, W - 60), q.uniform(60, H - 70), q.uniform(.8, 1.9)) for _ in range(46)]]
    im.resize((W, H), Image.LANCZOS).save(os.path.join(OUT, name + ".png")); print(name)


sign("T_Sign", (255, 252, 238), (250, 238, 208), (206, 146, 84), (138, 86, 44), (240, 180, 60), (214, 84, 62)); sign("T_SignNight", (34, 42, 86), (18, 24, 56), (120, 92, 84), (66, 48, 56), (246, 204, 104), (158, 124, 210))


def mat():
    """A shital pati: strips woven over and under, a red woven edge with diamonds."""
    w, h = 1352, 722; y, x = np.mgrid[0:h, 0:w]; c = 15; i, j = x // c, y // c; over = ((i // 2 + j) % 2 == 0); r = np.random.default_rng(8); a, b = r.uniform(.92, 1.06, 400), r.uniform(.92, 1.06, 400); fx, fy = (x % c) / c, (y % c) / c
    shade = np.where(over, (.80 + .30 * np.sin(np.pi * fy)) * b[j], (.76 + .30 * np.sin(np.pi * fx)) * a[i]); face = np.where(over[..., None], np.array([232, 190, 126]), np.array([214, 166, 102])) * shade[..., None]
    d = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)); along = np.where(np.minimum(x, w - 1 - x) < np.minimum(y, h - 1 - y), y, x); edge = d < 34; dia = (np.abs((along % 44) - 22) + np.abs(d - 17) * 1.2) < 13; dot = (np.abs((along % 44) - 22) + np.abs(d - 17) * 1.2) < 5; ec = np.where(dot[..., None], np.array([46, 110, 84]), np.where(dia[..., None], np.array([246, 212, 132]), np.array([176, 56, 58]))) * (.86 + .16 * np.sin(along * np.pi / 3.5))[..., None]
    out = np.where(edge[..., None], ec, face) * np.where((d >= 34) & (d < 40), .72, 1.0)[..., None]; im = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).convert("RGBA"); k = Image.new("L", (w * 2, h * 2), 0); ImageDraw.Draw(k).rounded_rectangle([0, 0, w * 2 - 1, h * 2 - 1], 40, fill=255); im.putalpha(k.resize((w, h), Image.LANCZOS)); full = Image.new("RGBA", (w, h), (0, 0, 0, 0)); full.alpha_composite(im); full.save(os.path.join(OUT, "T_Mat.png")); print("T_Mat")


mat()
