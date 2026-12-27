"""A large green leaf to write on (leaf_trace.gd, level 1.11).  py -3 tools/leaf_bed.py -> assets/premium/ui/play/T_LeafBed.webp"""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); sys.path.insert(0, os.path.join(ROOT, "tools/blender/nature")); import paint as nature
W, H = 1024, 866; y, x = np.mgrid[0:H, 0:W].astype(float); u, v = (x - W / 2) / (W / 2), (y - H / 2) / (H / 2)
n = nature.fbm(1024, 7, 5, 4)[:H, :W]; f = nature.fbm(1024, 120, 6, 2)[:H, :W]; S = lambda a, b, t: (lambda k: k * k * (3 - 2 * k))(np.clip((t - a) / (b - a), 0, 1))
half = .93 * np.clip(1 - np.abs(u / .985) ** 3.2, 0, 1) ** .55 * (1 + .012 * np.sin(u * 34)); mid = .06 * np.sin(u * 2.4 + .5); d = np.abs(v - mid) / np.maximum(half, 1e-3); inside = np.clip((1 - d) * np.maximum(half, .02) * H / 2 / 2.2, 0, 1) * (np.abs(u) < .985)
base = np.array([98, 178, 58.]) * (1 - S(.1, 1, d))[..., None] + np.array([52, 138, 44.]) * S(.1, 1, d)[..., None]; c = base * (.90 + .22 * n[..., None]) * (.96 + .08 * f[..., None])
side = np.abs(v - mid); t = (u + side * .62) * 9.5; vein = np.abs((t % 1) - .5); near = 1 - S(.018, .060, (.5 - vein) * (1 - .55 * d)); c = c * (1 - .0 * near[..., None]) + np.array([150, 214, 104.]) * (near * .42)[..., None]; c = np.where((near * .42)[..., None] > 0, c / (1 + (near * .42)[..., None]) , c)
c *= (1 + .10 * np.sin(t * 2 * np.pi))[..., None]; rib = 1 - S(.010, .024, side * (1 + .5 * np.abs(u))); c = c * (1 - rib[..., None]) + np.array([196, 226, 138.]) * rib[..., None]; shade = 1 - S(.024, .06, side) * 0; c *= (1 - .22 * (S(.010, .022, side) * (1 - S(.022, .06, side))))[..., None]
rim = S(.955, .995, d); c = c * (1 - rim[..., None] * .5) + np.array([176, 206, 96.]) * rim[..., None] * .5; light = 1.12 - .22 * (v + .3 * u); c *= light[..., None]
for px, py, r in ((-.62, -.36, 17), (.55, .42, 21), (.70, -.18, 13), (-.40, .52, 14), (.18, -.66, 12), (-.80, .10, 11)):
    q = np.hypot(x - (px + 1) * W / 2, y - (py + 1) * H / 2) / r; b = np.clip((1 - q) * r / 1.5, 0, 1); c = c * (1 - .25 * (np.clip(1.25 - np.hypot(x - (px + 1) * W / 2 - 4, y - (py + 1) * H / 2 - 5) / r, 0, 1) > 0)[..., None] * (1 - b)[..., None]); drop = c * .82 + 40 * S(.2, 1, q)[..., None] + 215 * np.clip(1 - np.hypot(x - (px + 1) * W / 2 + r * .35, y - (py + 1) * H / 2 + r * .38) / (r * .28), 0, 1)[..., None]; c = c * (1 - b[..., None]) + drop * b[..., None]
Image.fromarray(np.dstack([np.clip(c, 0, 255), inside * 255]).astype(np.uint8)).save(os.path.join(ROOT, "assets/premium/ui/play/T_LeafBed.webp"), quality=90, method=6); print("leaf painted")
