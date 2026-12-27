"""The illustrated village map of level 1.10 and the sheet of paper for the ink (ink_trace.gd).
  py -3 tools/village_map.py <map_things.png>   -> assets/premium/ui/play/T_VillageMap.webp, T_PaperBed.webp"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/premium/ui/play"); sys.path.insert(0, os.path.join(ROOT, "tools/blender/nature")); import paint as nature
W, H = 1280, 900
# The ways on the map; map_draw.gd walks along the same points.
WAYS = [[(640, 790), (640, 690), (640, 600)], [(640, 600), (560, 545), (450, 520), (320, 575)], [(640, 600), (720, 545), (830, 520), (955, 575)], [(640, 600), (655, 500), (640, 385)], [(640, 385), (560, 330), (450, 312), (325, 350)], [(640, 385), (720, 330), (830, 312), (955, 350)], [(640, 385), (625, 280), (640, 185)]]


def soft(points, n=24):
    p = [points[0]] + list(points) + [points[-1]]; out = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        for k in range(n):
            t = k / n; out.append(tuple(.5 * ((2 * b[i]) + (c[i] - a[i]) * t + (2 * a[i] - 5 * b[i] + 4 * c[i] - d[i]) * t * t + (3 * b[i] - a[i] - 3 * c[i] + d[i]) * t ** 3) for i in (0, 1)))
    return out + [points[-1]]


def noise(w, h, cells, seed, octaves=4): n = max(w, h); return np.asarray(Image.fromarray((nature.fbm(1024, cells, seed, octaves) * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC), float)[:h, :w] / 255
def mix(a, b, k): return a * (1 - k[..., None]) + np.array(b, float) * k[..., None]
def mask(draw, blur): m = Image.new("L", (W, H), 0); draw(ImageDraw.Draw(m)); return np.asarray(m.filter(ImageFilter.GaussianBlur(blur)), float) / 255


def paper(w, h, seed=3):
    a, b = noise(w, h, 6, seed), noise(w, h, 90, seed + 1, 2); c = np.zeros((h, w, 3)) + np.array([247, 229, 184.]); c = c * (0.93 + .12 * a[..., None]) * (0.975 + .05 * b[..., None])
    y, x = np.mgrid[0:h, 0:w]; r = noise(w, h, 22, seed + 2, 3) * 26; d = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)) - r * .8
    burn = np.clip(1 - d / 46, 0, 1) ** 2; c = mix(c, (170, 118, 58), burn * .8); alpha = np.clip((d + 1) / 3, 0, 1); return c, alpha


def stamp(name, c, alpha): Image.fromarray(np.dstack([np.clip(c, 0, 255), alpha * 255]).astype(np.uint8), "RGBA").save(os.path.join(OUT, name), quality=90, method=6)


c, alpha = paper(W, H); y, x = np.mgrid[0:H, 0:W]; n1, n2 = noise(W, H, 9, 11), noise(W, H, 40, 12, 3)
edge = np.minimum(np.minimum(x, W - x), np.minimum(y, H - y)) + (n1 - .5) * 70; land = np.clip((edge - 58) / 26, 0, 1)
green = np.stack([150 + 60 * n1, 196 + 34 * n1, 92 + 30 * n1], 2) * (0.94 + .12 * n2[..., None]); c = c * (1 - land[..., None] * .92) + green * land[..., None] * .92
river = 795 + 26 * np.sin(x / 170) + 8 * np.sin(x / 47); q = np.abs(y - river) + (n2 - .5) * 10
c = mix(c, (226, 200, 140), np.clip(1 - (q - 62) / 14, 0, 1) * land); water = np.clip(1 - (q - 52) / 7, 0, 1) * land; c = mix(c, (72, 178, 200), water); c = mix(c, (150, 222, 230), water * np.clip(np.sin(y / 6. + 5 * n1 + x / 60.) * 3 - 2, 0, 1) * .6)
for wide, colour, blur in ((62, (188, 146, 84), 3), (48, (233, 200, 138), 2)): c = mix(c, colour, mask(lambda d: [d.line(soft(w), fill=255, width=wide, joint="curve") or [d.ellipse((a - wide / 2, b - wide / 2, a + wide / 2, b + wide / 2), fill=255) for a, b in soft(w)[::6]] for w in WAYS], blur) * land)
c = c * (0.96 + .08 * n2[..., None])
if len(sys.argv) > 1:
    t = Image.open(sys.argv[1]).convert("RGBA").resize((W, H)); a = np.asarray(t, float); al = a[..., 3] / 255; sh = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7)), float) / 255; sh = np.roll(np.roll(sh, 7, 0), 9, 1); c = mix(c, (60, 84, 40), sh * .42)
    ink = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)), float) / 255; c = mix(c, (84, 62, 34), ink * .8); c = c * (1 - al[..., None]) + a[..., :3] * al[..., None]
c = c * np.array([1.0, .985, .94]); stamp("T_VillageMap.webp", c, alpha); p, al = paper(1024, 866, 21); stamp("T_PaperBed.webp", p, al); print("map and paper painted")
