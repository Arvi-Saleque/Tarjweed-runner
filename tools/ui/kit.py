"""The UI kit of P3: gold rims, glossy buttons, cream panels, the ribbon and
the small signs, lit from the top left and packed into one picture.

    python tools/ui/kit.py

Writes assets/premium/ui/kit/T_UIKit.png and scripts/ui/kit/kit_rects.gd
(where each piece is, in pixels). Every shape is a flat mask; emboss() gives
it a rounded edge and light. The three place pictures (book, map, kite) are
rendered from the game's models by tools/ui/icons.py first.
"""
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as blur

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = ROOT + "/assets/premium/ui/kit/T_UIKit.png"
S = 1.5  # texture pixels for one pixel of the 1600x900 board
Q = 3    # drawn this much larger, then made small (smooth edges)
K = S * Q

GREEN, GOLD, CREAM, INK = "00965E", "FFBE32", "FFF6DF", "103D30"
PURPLE, BLUE, CORAL, RED = "933DC7", "168FD5", "F45345", "E2373E"


def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def mix(a, b, f):
    f = np.asarray(f)[..., None]
    return a * (1 - f) + b * f


# --- masks (sizes in board pixels) -------------------------------------------

def canvas(w, h):
    im = Image.new("L", (round(w * K), round(h * K)), 0)
    return im, ImageDraw.Draw(im)


def mask(im):
    return np.asarray(im, float) / 255.0


def rounded(w, h, box, r):
    im, d = canvas(w, h)
    d.rounded_rectangle([v * K for v in box], r * K, fill=255)
    return mask(im)


def stroke(d, pts, width):
    pts = [(x * K, y * K) for x, y in pts]
    d.line(pts, fill=255, width=round(width * K), joint="curve")
    for x, y in pts:
        r = width * K / 2
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)


def arc(cx, cy, r, a0, a1, n=40):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def grow(m, px):
    return (edt(m < 0.5) <= px * K).astype(float) if px > 0 else (edt(m > 0.5) > -px * K).astype(float)


# --- light -------------------------------------------------------------------

L = np.array([-0.38, -0.62, 0.69])


def normals(m, bevel):
    b = bevel * K
    t = np.clip(edt(m > 0.5) / b, 0, 1)
    h = blur(np.sqrt(1 - (1 - t) ** 2) * b, b * 0.12)
    gy, gx = np.gradient(h)
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    return n / np.linalg.norm(n, axis=2, keepdims=True)


def layer(m, color):
    a = blur(m, 0.7)
    return np.dstack([np.broadcast_to(color, m.shape + (3,)) * a[..., None], a])


def over(*layers):
    out = np.zeros_like(layers[0])
    for top in layers:
        out = top + out * (1 - top[..., 3:])
    return out


def fade(lay, f):
    return lay * (np.asarray(f)[..., None] if np.ndim(f) else f)


def gold(m, bevel):
    n = normals(m, bevel)
    d = np.clip((n @ L - 0.18) / 0.78, 0, 1)
    c = mix(rgb("A8650B"), rgb("F2A71E"), np.clip(d * 2, 0, 1))
    c = mix(c, rgb("FFE27A"), np.clip(d * 2 - 1, 0, 1))
    c = mix(c, np.ones(3), np.clip(n @ L, 0, 1) ** 38 * 0.75)
    return layer(m, c)


def gloss(m, color, bevel, shine=0.34, round_top=True):
    """A plump, wet-looking body: dark at the rim, light above, a shine."""
    h, w = m.shape
    c0 = rgb(color)
    n = normals(m, bevel)
    y = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    ys = np.where(m.max(1) > 0.5)[0]
    y = np.clip((y * h - ys[0]) / max(1, ys[-1] - ys[0]), 0, 1)
    c = mix(np.clip(c0 * 1.16 + 0.03, 0, 1), c0 * 0.90, y)
    d = n @ L
    c = mix(c, c0 * 0.55, np.clip(0.60 - d, 0, 1) * 0.85)
    c = mix(c, np.ones(3), np.clip(d - 0.80, 0, 1) * 1.1)
    out = layer(m, np.clip(c, 0, 1))
    inner = grow(m, -bevel * 0.55)
    low = np.zeros_like(m)
    if round_top:
        cy, half = ys[0] + (ys[-1] - ys[0]) * 0.02, (ys[-1] - ys[0]) * 0.44
        xs = np.where(m.max(0) > 0.5)[0]
        cx, rx = (xs[0] + xs[-1]) / 2, (xs[-1] - xs[0]) * 0.56
        yy, xx = np.mgrid[0:h, 0:w]
        e = ((xx - cx) / rx) ** 2 + ((yy - cy) / half) ** 2
        low = np.clip((1 - e) * 3.2, 0, 1) * np.clip(1.1 - (yy - cy) / half, 0.15, 1)
    return over(out, fade(layer(inner, np.ones(3)), low * shine))


def matte(m, color, bevel, deep=0.32):
    """Cream card or a small sign: a soft pillow edge, no wet shine."""
    n = normals(m, bevel)
    d = n @ L
    c = mix(np.broadcast_to(rgb(color), m.shape + (3,)), rgb(color) * (1 - deep) * np.array([1, 0.93, 0.80]), np.clip(0.69 - d, 0, 1) * 1.5)
    c = mix(c, np.ones(3), np.clip(d - 0.69, 0, 1) * 1.6)
    return layer(m, np.clip(c, 0, 1))


def down(m, dy):
    n = round(dy * K)
    return np.vstack([np.zeros((n, m.shape[1])), m[:-n]]) if n else m


def shadow(m, dy, soft, strength, tint="0B2A20"):
    s = blur(down(m, dy), soft * K) * strength
    return np.dstack([np.broadcast_to(rgb(tint), m.shape + (3,)) * s[..., None], s])


def small(lay):
    h, w = lay.shape[0] // Q * Q, lay.shape[1] // Q * Q
    a = lay[:h, :w].reshape(h // Q, Q, w // Q, Q, 4).mean((1, 3))
    rgb_ = np.where(a[..., 3:] > 1e-4, a[..., :3] / np.maximum(a[..., 3:], 1e-4), 1.0)
    return Image.fromarray((np.clip(np.dstack([rgb_, a[..., 3]]), 0, 1) * 255 + 0.5).astype("uint8"), "RGBA")


# --- the pieces --------------------------------------------------------------

P = {}
PATCH = {}   # nine-patch margins in texture pixels: left, top, right, bottom


def framed(m, rim, body, bevel, line=True):
    """Gold rim, a fine dark line inside it, then the body."""
    inner = grow(m, -rim)
    parts = [gold(m, rim * 0.62)]
    if line:
        parts.append(fade(layer(grow(m, -rim + 1.2), rgb("7A4A06")), 0.55))
    parts.append(body(inner))
    return over(*parts)


def lip(m, dy, color="8A5207", dark=0.42):
    """What stays under a button when its face goes down: side and shadow."""
    side = down(m, dy)   # (nothing of it above the face when that goes down)
    return over(shadow(m, dy + 5, 5, dark), layer(side, mix(rgb(color), rgb(color) * 0.62, np.linspace(0, 1, m.shape[0])[:, None] * np.ones(m.shape))))


def disc(w, r):
    return rounded(w, w, [w / 2 - r, w / 2 - r, w / 2 + r, w / 2 + r], r)


W = 176  # a disc of 148 with room for its shadow
D = disc(W, 74)
for name, color in [("green", GREEN), ("purple", PURPLE), ("blue", BLUE), ("coral", CORAL), ("red", RED)]:
    P["disc_" + name] = framed(D, 7.5, lambda m, c=color: gloss(m, c, 15), 8)
P["disc_cream"] = framed(D, 7.5, lambda m: matte(m, CREAM, 12), 8)
P["disc_lip"] = lip(D, 7)
ring = D - grow(D, -9.5)
P["ring"] = over(fade(shadow(ring, 2, 3, 0.5), grow(D, -9)), gold(ring, 5.5))

m = rounded(446, 226, [15, 8, 431, 196], 78)
play = grow(m, -15)
P["play"] = over(gold(m, 8), fade(layer(grow(m, -13), rgb("7A4A06")), 0.6), gloss(play, GREEN, 22, 0.30))
P["play_lip"] = lip(m, 11)


def nine(name, w, h, box, r, make, margin):
    P[name] = make(rounded(w, h, box, r))
    PATCH[name] = [round(v * S) for v in margin]


for name, color in [("pill_green", GREEN), ("pill_red", RED)]:
    nine(name, 150, 116, [8, 6, 142, 94], 40, lambda m, c=color: over(lip(m, 7, "%02X%02X%02X" % tuple((rgb(c) * 118).astype(int)), 0.34),
        gloss(m, c, 15, 0.26)), (60, 50, 60, 52))
nine("pill_cream", 130, 92, [6, 4, 124, 80], 36, lambda m: over(shadow(m, 4, 4, 0.34), framed(m, 4.2, lambda i: matte(i, CREAM, 7, 0.16), 4)), (50, 42, 50, 46))
nine("panel", 280, 280, [22, 14, 258, 250], 62, lambda m: over(shadow(m, 9, 9, 0.42), gold(m, 5.5), fade(layer(grow(m, -8), rgb("8A5207")), 0.6),
    matte(grow(m, -9.2), "FFF9EA", 3, 0.2), gold(grow(m, -13), 2.6), fade(layer(grow(m, -17), rgb("B98A3A")), 0.5), matte(grow(m, -18), CREAM, 16, 0.10)), (104, 98, 104, 114))
nine("card", 160, 160, [12, 8, 148, 144], 34, lambda m: over(shadow(m, 4, 4, 0.28), framed(m, 3.4, lambda i: matte(i, "FFF9EA", 9, 0.12), 4)), (60, 56, 60, 64))

im, d = canvas(60, 50)
d.polygon([(8 * K, 4 * K), (52 * K, 4 * K), (30 * K, 38 * K)], fill=255)
m = grow(grow(mask(im), -4), 4)
P["tail"] = over(shadow(m, 3, 3, 0.3), gold(m, 3), fade(layer(grow(m, -3.8), rgb(CREAM)), 1))

# The ribbon: a band with folded tails.
im, d = canvas(520, 138)
d.polygon([(x * K, y * K) for x, y in [(10, 34), (120, 34), (120, 116), (10, 116), (34, 75)]], fill=255)
d.polygon([(x * K, y * K) for x, y in [(510, 34), (400, 34), (400, 116), (510, 116), (486, 75)]], fill=255)
t = mask(im)
im, d = canvas(520, 138)
d.rounded_rectangle([66 * K, 8 * K, 454 * K, 98 * K], 12 * K, fill=255)
b = mask(im)
im, d = canvas(520, 138)
for a in ([(68, 96), (120, 96), (120, 116)], [(452, 96), (400, 96), (400, 116)]):
    d.polygon([(x * K, y * K) for x, y in a], fill=255)
fold = mask(im)
green = lambda i, f: matte(i, "%02X%02X%02X" % tuple((rgb("08724C") * 255 * f).astype(int)), 6, 0.35)
P["ribbon"] = over(shadow(np.maximum(t, b), 5, 4, 0.36), gold(t, 3), green(grow(t, -4), 0.78), layer(fold, rgb("033524")), shadow(b, 4, 4, 0.4), gold(b, 3), green(grow(b, -4), 1.0))
PATCH["ribbon"] = [round(130 * S), 0, round(130 * S), 0]

yy, xx = np.mgrid[0:round(90 * K), 0:round(90 * K)]
g = np.clip(1 - np.hypot(xx / K - 45, yy / K - 45) / 45, 0, 1) ** 1.7
P["glow"] = np.dstack([np.ones(g.shape + (3,)) * g[..., None], g])


# Small signs: 84 board pixels wide, dark green on cream or white on colour.
def sign(name, draw, color, soft=True, size=84):
    im, d = canvas(size, size)
    draw(d)
    m = mask(im)
    body = matte(m, color, 5, 0.30)
    P[name] = over(shadow(m, 2.5, 2, 0.30), body) if soft else body


def font_sign(ch, px):
    font = ImageFont.truetype(ROOT + "/fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf", round(px * K))
    def draw(d):
        x0, y0, x1, y1 = d.textbbox((0, 0), ch, font=font, stroke_width=round(2.4 * K))
        d.text((42 * K - (x0 + x1) / 2, 42 * K - (y0 + y1) / 2), ch, font=font, fill=255, stroke_width=round(2.4 * K))
    return draw


def gear(d):
    for i in range(8):
        a = math.radians(45 * i + 22.5)
        c, s = math.cos(a), math.sin(a)
        pts = [(16, -8), (33, -6), (33, 6), (16, 8)]
        d.polygon([((42 + x * c - y * s) * K, (42 + x * s + y * c) * K) for x, y in pts], fill=255)
    d.ellipse([(42 - 25) * K, (42 - 25) * K, (42 + 25) * K, (42 + 25) * K], fill=255)
    d.ellipse([(42 - 10) * K, (42 - 10) * K, (42 + 10) * K, (42 + 10) * K], fill=0)


def speaker(d, waves):
    d.rounded_rectangle([9 * K, 30 * K, 26 * K, 54 * K], 4 * K, fill=255)
    d.polygon([(20 * K, 31 * K), (40 * K, 15 * K), (43 * K, 17 * K), (43 * K, 67 * K), (40 * K, 69 * K), (20 * K, 53 * K)], fill=255)
    if waves:
        for r in (14, 24, 34):
            stroke(d, arc(40, 42, r, -38, 38), 5)
    else:
        stroke(d, [(54, 32), (74, 52)], 6.5)
        stroke(d, [(74, 32), (54, 52)], 6.5)


def hanger(d):
    stroke(d, arc(42, 24, 8, -190, 60) + [(42, 36), (42, 41)], 5.5)
    stroke(d, [(42, 41), (70, 60), (14, 60), (42, 41)], 6)


def cross(d):
    stroke(d, [(24, 24), (60, 60)], 15)
    stroke(d, [(60, 24), (24, 60)], 15)


def triangle(d):
    stroke(d, [(28, 20), (66, 42), (28, 64), (28, 20)], 12)
    d.polygon([(28 * K, 20 * K), (66 * K, 42 * K), (28 * K, 64 * K)], fill=255)


sign("s_help", font_sign("?", 86), INK)
sign("s_sound_on", lambda d: speaker(d, True), INK)
sign("s_sound_off", lambda d: speaker(d, False), INK)
sign("s_gear", gear, INK)
sign("s_hanger", hanger, INK)
sign("s_cross", cross, "FFFFFF")
sign("s_play", triangle, "FFFFFF")
sign("s_check", lambda d: stroke(d, [(20, 44), (36, 60), (65, 25)], 13), "FFFFFF")

im, d = canvas(84, 84)
stroke(d, [(42 + (30 if i % 2 == 0 else 14.5) * math.sin(math.pi * i / 5), 44 - (30 if i % 2 == 0 else 14.5) * math.cos(math.pi * i / 5)) for i in range(11)], 9)
m = grow(np.maximum(mask(im), 0), 6)
m = grow(m, -6)
from scipy.ndimage import binary_fill_holes
m = binary_fill_holes(m > 0.5).astype(float)
P["star"] = over(shadow(m, 3, 2.5, 0.35), layer(m, rgb("B8700C")), gold(grow(m, -2.2), 11))


def pack(pics):
    pad, width = 8, 2048
    spots, x, y, row = {}, pad, pad, 0
    for name in sorted(pics, key=lambda n: -pics[n].height):
        w, h = pics[name].size
        if x + w + pad > width:
            x, y, row = pad, y + row + pad, 0
        spots[name] = (x, y, w, h)
        x, row = x + w + pad, max(row, h)
    height = y + row + pad
    sheet = Image.new("RGBA", (width, height), (255, 255, 255, 0))
    for name, (x, y, w, h) in spots.items():
        sheet.paste(pics[name], (x, y))
    return sheet, spots


if __name__ == "__main__":
    pics = {n: small(p) for n, p in P.items()}
    for n in ("book", "map", "kite"):
        path = ROOT + "/tools/ui/icons/%s.png" % n
        if os.path.exists(path):
            pics["i_" + n] = Image.open(path).convert("RGBA").resize((round(124 * S),) * 2, Image.LANCZOS)
    sheet, spots = pack(pics)
    sheet.save(OUT, optimize=True)
    with open(ROOT + "/scripts/ui/kit/kit_rects.gd", "w", encoding="utf-8", newline="\n") as f:
        f.write("extends RefCounted\n## Written by tools/ui/kit.py: where each piece of T_UIKit.png is, in pixels.\n\nconst SCALE := %s\nconst RECTS := {\n" % S)
        for n in sorted(spots):
            f.write('\t"%s": Rect2(%d, %d, %d, %d),\n' % ((n,) + spots[n]))
        f.write("}\n## Edges that keep their size when a piece grows: left, top, right, bottom.\nconst PATCH := {\n")
        for n in sorted(PATCH):
            f.write('\t"%s": [%d, %d, %d, %d],\n' % ((n,) + tuple(PATCH[n])))
        f.write("}\n")
    print(sheet.size, os.path.getsize(OUT) // 1024, "KB", len(spots), "pieces")
