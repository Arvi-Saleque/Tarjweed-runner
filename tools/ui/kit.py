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
P["disc_gold"] = framed(D, 7.5, lambda m: gloss(m, "FFC21F", 15, 0.42), 8)


def stone(m):
    """Weathered grey stone with a few cracks, for what is still locked."""
    body = matte(m, "B9B7AE", 13, 0.42)
    h, w = m.shape
    rnd = np.random.default_rng(5)
    spots = blur(rnd.random((h, w)), 5 * K)
    spots = (spots - spots.min()) / (spots.max() - spots.min())
    body[..., :3] *= (0.90 + 0.18 * spots)[..., None]
    img = Image.new("L", (w, h))
    pen = ImageDraw.Draw(img)
    for way in ([(40, 50), (55, 62), (52, 78), (63, 88)], [(55, 62), (70, 58)], [(136, 96), (122, 104), (124, 120), (112, 128)], [(122, 104), (110, 98)], [(112, 34), (108, 46), (118, 54)]):
        pen.line([(x * K, y * K) for x, y in way], fill=255, width=round(1.7 * K))
    crack = blur(np.asarray(img) / 255.0, 0.35 * K) * m
    return over(body, fade(layer(down(crack, 1.2), np.ones(3)), 0.45), fade(layer(crack, rgb("6E6A62")), 0.60))


P["disc_stone"] = framed(D, 6.0, stone, 8)
P["disc_stone"][..., :3] = (P["disc_stone"][..., :3] @ np.array([0.30, 0.59, 0.11]))[..., None] * np.array([1.0, 0.985, 0.94])   # no gold on what is locked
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


for name, color in [("pill_green", GREEN), ("pill_red", RED), ("pill_blue", "1E84D2")]:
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
sign("s_sound_white", lambda d: speaker(d, True), "FFFFFF")
sign("s_sound_off", lambda d: speaker(d, False), INK)
sign("s_gear", gear, INK)
sign("s_hanger", hanger, INK)
sign("s_cross", cross, "FFFFFF")
sign("s_play", triangle, "FFFFFF")
sign("s_pause", lambda d: (stroke(d, [(28, 24), (28, 60)], 15), stroke(d, [(56, 24), (56, 60)], 15)), "FFFFFF")
sign("s_stop", lambda d: d.rounded_rectangle([20 * K, 20 * K, 64 * K, 64 * K], 9 * K, fill=255), "FFFFFF")


def again(d):
    """Two arrows in a ring: once more."""
    for turn in (0, 180):
        stroke(d, arc(42, 42, 25, turn + 25, turn + 160), 7.5)
        a = math.radians(turn + 14)
        c, n = (42 + 25 * math.cos(a), 42 + 25 * math.sin(a)), (math.cos(a), math.sin(a))
        t = (n[1], -n[0])
        d.polygon([((c[0] + x * n[0] + y * t[0]) * K, (c[1] + x * n[1] + y * t[1]) * K) for x, y in ((-13, -5), (13, -5), (0, 14))], fill=255)


sign("s_again", again, INK)
sign("s_again_white", again, "FFFFFF")
sign("s_check", lambda d: stroke(d, [(20, 44), (36, 60), (65, 25)], 13), "FFFFFF")

im, d = canvas(84, 84)
stroke(d, [(42 + (30 if i % 2 == 0 else 14.5) * math.sin(math.pi * i / 5), 44 - (30 if i % 2 == 0 else 14.5) * math.cos(math.pi * i / 5)) for i in range(11)], 9)
m = grow(np.maximum(mask(im), 0), 6)
m = grow(m, -6)
from scipy.ndimage import binary_fill_holes
m = binary_fill_holes(m > 0.5).astype(float)
P["star"] = over(shadow(m, 3, 2.5, 0.35), layer(m, rgb("B8700C")), gold(grow(m, -2.2), 11))


# --- pages: cards, switches, bars (steps 3-6) --------------------------------

ORANGE, MINT, GREY, SKIN = "F08A24", "CFF5D3", "A9ADA6", "DDA878"


def hexed(c, f):
    return "%02X%02X%02X" % tuple(int(v) for v in np.clip(rgb(c) * f, 0, 1) * 255)


nine("card_on", 160, 160, [12, 8, 148, 144], 34, lambda m: over(shadow(m, 4, 5, 0.34), gold(m, 5.5), fade(layer(grow(m, -6.4), rgb("7A4A06")), 0.5), matte(grow(m, -7.6), MINT, 9, 0.16)), (60, 56, 60, 64))
nine("row", 90, 84, [7, 4, 83, 76], 24, lambda m: over(shadow(m, 2.5, 2.5, 0.22), layer(m, rgb("E8D3A2")), matte(grow(m, -1.8), "FFFAEE", 6, 0.12)), (34, 32, 34, 36))
nine("well", 80, 72, [6, 4, 74, 68], 30, lambda m: over(layer(m, rgb("D9C08A")), layer(grow(m, -2), rgb("F3E4C0")), fade(shadow(m - grow(m, -7), 2, 3, 0.35), m)), (36, 34, 36, 34))
nine("groove", 64, 40, [4, 4, 60, 36], 16, lambda m: over(gold(m, 2.4), layer(grow(m, -3.4), rgb("C9C2B0")), fade(shadow(m - grow(m, -6), 2, 2.5, 0.4), grow(m, -3.4))), (22, 19, 22, 19))
nine("fill", 52, 30, [2, 1, 50, 29], 14, lambda m: gloss(m, "12B04A", 7, 0.40), (20, 14, 20, 14))
nine("key", 124, 118, [10, 5, 114, 95], 24, lambda m: over(lip(m, 6, hexed(GREEN, 0.46), 0.32), gloss(m, GREEN, 11, 0.24)), (42, 36, 42, 54))
nine("key_cream", 124, 118, [10, 5, 114, 95], 24, lambda m: over(lip(m, 6, "A98A4C", 0.30), layer(m, rgb("D8BC80")), matte(grow(m, -2), "FFF9EA", 9, 0.12)), (42, 36, 42, 54))
for name, color in (("switch_on", "12B04A"), ("switch_off", "B9B5A8")):
    m = rounded(124, 72, [6, 5, 118, 65], 30)
    P[name] = over(shadow(m, 2, 2, 0.3), layer(m, rgb(hexed(color, 0.62))), gloss(grow(m, -2.4), color, 8, 0.22))
m = rounded(72, 74, [8, 6, 64, 62], 28)
P["knob"] = over(shadow(m, 3, 3, 0.42), framed(m, 4, lambda i: matte(i, "FFFDF4", 10, 0.2), 4))
m = rounded(40, 40, [5, 4, 35, 34], 15)
P["dot_on"] = framed(m, 3.6, lambda i: gloss(i, "12B04A", 6, 0.3), 3)
P["dot_off"] = over(layer(m, rgb("CDB98C")), matte(grow(m, -2.2), "F4E7C8", 5, 0.2))
for name, rim, core, tail in (("medal", None, GREEN, "0A7C52"), ("medal_off", GREY, "8D918B", "8D918B")):
    im, d = canvas(150, 178)
    for side in (-1, 1):
        d.polygon([((75 + side * x) * K, y * K) for x, y in ((8, 100), (44, 92), (56, 168), (36, 156), (20, 170))], fill=255)
    tails = mask(im)
    im, d = canvas(150, 178)
    for i in range(18):
        x, y = 75 + 56 * math.cos(math.tau * i / 18), 70 + 56 * math.sin(math.tau * i / 18)
        d.ellipse([(x - 11) * K, (y - 11) * K, (x + 11) * K, (y + 11) * K], fill=255)
    d.ellipse([17 * K, 12 * K, 133 * K, 128 * K], fill=255)
    m = mask(im)
    body = gold(m, 6) if rim is None else matte(m, rim, 7, 0.45)
    im, d = canvas(150, 178)
    d.ellipse([27 * K, 22 * K, 123 * K, 118 * K], fill=255)
    core_m = mask(im)
    P[name] = over(shadow(np.maximum(m, tails), 4, 4, 0.32), matte(tails, tail, 5, 0.4), shadow(m, 3, 3, 0.35), body,
                   fade(layer(grow(core_m, 1.6), rgb("6B4206" if rim is None else "6A6E69")), 0.7), gloss(core_m, core, 12, 0.24))


# Pictures of several parts: [how to draw, "gold" | "gloss" | "matte", colour, edge]
def picture(name, parts, w=96, h=96, dark=0.32):
    lays, union = [], np.zeros((round(h * K), round(w * K)))
    for draw, look, color, edge in parts:
        im, d = canvas(w, h)
        draw(d)
        m = mask(im)
        union = np.maximum(union, m)
        lays.append(gold(m, edge) if look == "gold" else gloss(m, color, edge, 0.28) if look == "gloss" else layer(m, rgb(color)) if look == "flat" else matte(m, color, edge, 0.38))
    P[name] = over(shadow(union, 3, 2.6, dark), *lays)


def box(x0, y0, x1, y1, r=3):
    return lambda d: d.rounded_rectangle([x0 * K, y0 * K, x1 * K, y1 * K], r * K, fill=255)


def ball(x, y, r, ry=None):
    return lambda d: d.ellipse([(x - r) * K, (y - (ry or r)) * K, (x + r) * K, (y + (ry or r)) * K], fill=255)


def poly(*pts):
    return lambda d: d.polygon([(x * K, y * K) for x, y in pts], fill=255)


def line(pts, width):
    return lambda d: stroke(d, pts, width)


def both(*draws):
    return lambda d: [f(d) for f in draws]


def cut(draw, hole):
    def run(d):
        draw(d)
        x, y, r = hole
        d.ellipse([(x - r) * K, (y - r) * K, (x + r) * K, (y + r) * K], fill=0)
    return run


picture("i_sound", [(both(box(8, 34, 30, 62, 5), poly((24, 35), (48, 14), (52, 17), (52, 79), (48, 82), (24, 61))), "gloss", GREEN, 7),
                    (both(line(arc(48, 48, 18, -40, 40), 6), line(arc(48, 48, 30, -40, 40), 6)), "gold", "", 3)])
picture("i_mic", [(both(line(arc(48, 42, 26, 0, 180), 6), line([(48, 68), (48, 82)], 6), line([(34, 84), (62, 84)], 7)), "gold", "", 3),
                  (box(32, 8, 64, 62, 16), "gloss", GREEN, 9)])
picture("i_photo", [(box(8, 16, 88, 80, 10), "gold", "", 4), (box(14, 22, 82, 74, 6), "flat", "7CCBF2", 2), (ball(66, 36, 8), "matte", GOLD, 3),
                    (poly((14, 74), (14, 62), (36, 42), (58, 64), (66, 74)), "matte", "3FA34D", 5), (poly((40, 74), (62, 52), (82, 66), (82, 74)), "matte", "76C64C", 5)])
picture("i_chart", [(box(8, 62, 26, 84, 4), "gloss", BLUE, 4), (box(29, 52, 47, 84, 4), "gloss", GOLD, 4), (box(50, 42, 68, 84, 4), "gloss", ORANGE, 4), (box(71, 30, 89, 84, 4), "gloss", GREEN, 4),
                    (both(line([(8, 48), (32, 38), (48, 34), (72, 14)], 6), poly((62, 8), (86, 4), (80, 28))), "matte", "12A04A", 3)])
picture("i_clock", [(both(line([(28, 78), (20, 88)], 7), line([(68, 78), (76, 88)], 7)), "gold", "", 3), (both(ball(26, 20, 15), ball(70, 20, 15)), "gloss", GREEN, 7), (ball(48, 52, 36), "gold", "", 5),
                    (ball(48, 52, 28), "matte", "FFFDF4", 5), (both(line([(48, 52), (48, 33)], 5), line([(48, 52), (62, 58)], 5), ball(48, 52, 4)), "flat", INK, 2)])
picture("i_gauge", [(line(arc(48, 62, 32, 180, 232), 17), "gloss", "3FB34A", 6), (line(arc(48, 62, 32, 308, 360), 17), "gloss", RED, 6), (line(arc(48, 62, 32, 240, 300), 17), "gloss", GOLD, 6),
                    (both(line([(48, 64), (68, 38)], 7), ball(48, 64, 10)), "matte", INK, 4)])
picture("i_book2", [(box(16, 12, 82, 88, 8), "gloss", "0A7C52", 6), (box(24, 70, 82, 84, 4), "matte", "FFF4D6", 3), (box(16, 12, 82, 72, 8), "gloss", GREEN, 6),
                    (both(ball(40, 38, 13, 8), ball(60, 32, 13, 8), line([(50, 60), (50, 38)], 4)), "gold", "", 3), (poly((30, 72), (42, 72), (42, 94), (36, 88), (30, 94)), "matte", RED, 2)])
picture("i_key", [(cut(both(ball(30, 30, 23), line([(44, 44), (82, 82)], 12), line([(66, 66), (78, 54)], 11), line([(80, 80), (90, 70)], 11)), (28, 28, 10)), "gold", "", 6)])
picture("i_lock", [(line([(28, 48), (28, 34)] + arc(48, 34, 20, 180, 360) + [(68, 34), (68, 48)], 10), "gold", "", 4), (box(14, 42, 82, 90, 11), "gold", "", 8),
                   (both(ball(48, 61, 7.5), poly((44, 62), (52, 62), (55, 78), (41, 78))), "flat", "4A3208", 2)])
picture("i_family", [(box(8, 44, 42, 88, 14), "gloss", BLUE, 7), (box(54, 44, 88, 88, 14), "gloss", PURPLE, 7), (ball(25, 28, 14), "matte", SKIN, 6), (ball(71, 27, 18), "gloss", PURPLE, 6), (ball(71, 29, 11, 12), "matte", SKIN, 5),
                     (poly((10, 24), (14, 12), (36, 12), (40, 24)), "matte", "FFFDF4", 4), (box(33, 62, 63, 90, 12), "gloss", GOLD, 6), (ball(48, 53, 12), "matte", SKIN, 5)])
picture("i_sliders", [(both(line([(12, 24), (84, 24)], 7), line([(12, 49), (84, 49)], 7), line([(12, 74), (84, 74)], 7)), "matte", "C2A86C", 3), (ball(32, 24, 12), "gloss", GREEN, 6), (ball(64, 49, 12), "gloss", GOLD, 6), (ball(42, 74, 12), "gloss", CORAL, 6)])
picture("i_restore", [(both(line(arc(50, 50, 31, -40, 200), 12), poly((4, 46), (36, 46), (18, 20))), "gloss", GREEN, 5),
                      (poly(*[(50 + (18 if i % 2 == 0 else 8) * math.sin(math.pi * i / 5), 51 - (18 if i % 2 == 0 else 8) * math.cos(math.pi * i / 5)) for i in range(10)]), "gold", "", 5)])
picture("i_waves", [(both(line(arc(-6, 60, 34, -42, 42), 9), line(arc(-6, 60, 60, -42, 42), 9), line(arc(-6, 60, 86, -42, 42), 9)), "gold", "", 4)], 96, 120)
picture("i_speaker", [(box(14, 6, 106, 150, 16), "gold", "", 6), (box(20, 12, 100, 144, 11), "gloss", "0A7C52", 9), (ball(60, 40, 15), "gold", "", 4), (ball(60, 40, 10), "matte", "2C3330", 4),
                      (ball(60, 96, 35), "gold", "", 5), (ball(60, 96, 28), "matte", "2C3330", 11), (ball(60, 96, 11), "gloss", "59645F", 5)], 120, 160)
picture("i_garage", [(box(24, 58, 176, 146, 4), "matte", ORANGE, 6), (box(42, 74, 158, 146, 3), "flat", "4A3B30", 2), (box(46, 78, 154, 142, 2), "flat", "C9A27A", 2), (box(46, 132, 154, 146, 1), "flat", "8E7560", 1),
                     (box(50, 104, 80, 140, 3), "gloss", RED, 4), (both(line([(54, 114), (76, 114)], 2.5), line([(54, 126), (76, 126)], 2.5)), "flat", "FFE27A", 1),
                     (both(box(118, 104, 150, 115, 5), box(118, 116, 150, 127, 5), box(118, 128, 150, 140, 5)), "matte", "2F3335", 4), (both(line([(100, 78), (100, 88)], 2), poly((90, 96), (110, 96), (104, 87), (96, 87))), "gold", "", 2),
                     (poly((6, 68), (100, 8), (194, 68), (188, 80), (100, 26), (12, 80)), "matte", "F6702C", 5), (poly((36, 64), (100, 24), (164, 64)), "matte", ORANGE, 5),
                     (both(line([(82, 62), (112, 34)], 6), ball(114, 33, 7)), "matte", "C3CACC", 3), (line([(118, 62), (92, 38)], 6), "gold", "", 3), (line([(84, 42), (98, 30)], 10), "matte", "8F999C", 4)], 200, 152)
picture("s_heart", [(both(ball(30, 34, 18), ball(54, 34, 18), poly((14, 42), (70, 42), (42, 72))), "matte", "FFFFFF", 6)], 84, 84, 0.3)
picture("s_back", [(both(line([(8, 42), (28, 18), (74, 18), (74, 66), (28, 66), (8, 42)], 6), line([(38, 32), (58, 52)], 6), line([(58, 32), (38, 52)], 6)), "matte", INK, 3)], 84, 84, 0.2)
picture("s_arrow", [(both(line([(16, 42), (62, 42)], 10), line([(46, 24), (66, 42), (46, 60)], 10)), "matte", "FFFFFF", 4)], 84, 84, 0.3)
picture("s_ask", [(font_sign("?", 78), "matte", "FFFFFF", 4)], 84, 84, 0.3)
picture("s_lock", [(line([(28, 40), (28, 30)] + arc(42, 30, 14, 180, 360) + [(56, 30), (56, 40)], 8), "matte", "E9ECE8", 3), (box(17, 37, 67, 74, 8), "matte", "F4F6F2", 6), (both(ball(42, 52, 5.5), poly((39.5, 53), (44.5, 53), (46.5, 65), (37.5, 65))), "flat", "6A6E69", 1)], 84, 84, 0.25)


# --- the hero's page (scene 02) ----------------------------------------------

nine("tab_on", 170, 150, [10, 7, 160, 137], 40, lambda m: over(shadow(m, 5, 5, 0.36), gold(m, 5.5), fade(layer(grow(m, -6.6), rgb("7A4A06")), 0.55), gloss(grow(m, -7.8), GREEN, 14, 0.24)), (56, 49, 56, 56))
nine("tab_off", 170, 150, [10, 7, 160, 137], 40, lambda m: over(shadow(m, 5, 5, 0.26), matte(m, "C9C4B4", 5, 0.4), fade(layer(grow(m, -6.6), rgb("6E7A72")), 0.5), gloss(grow(m, -7.8), "9DB3A7", 14, 0.16)), (56, 49, 56, 56))
nine("tab_blue", 170, 150, [10, 7, 160, 137], 40, lambda m: over(shadow(m, 5, 5, 0.36), gold(m, 5.5), fade(layer(grow(m, -6.6), rgb("7A4A06")), 0.55), gloss(grow(m, -7.8), "1576C8", 14, 0.24)), (56, 49, 56, 56))
picture("i_flame", [(both(ball(48, 60, 27), poly((22, 52), (30, 34), (46, 6), (56, 26), (64, 34), (74, 54))), "gloss", "F6702C", 9), (both(ball(48, 67, 15), poly((34, 62), (47, 36), (62, 62))), "matte", "FFD25A", 6)])
# A colour to pick: a white disc that the game tints, and its rim and shine.
m = disc(96, 37)
P["dye"] = layer(m, np.ones(3))
n_ = normals(m, 11)
d_ = n_ @ L
yy, xx = np.mgrid[0:m.shape[0], 0:m.shape[1]] / K
P["dye_rim"] = over(fade(layer(m, np.zeros(3)), np.clip(0.60 - d_, 0, 1) * 0.55), fade(layer(m, np.ones(3)), np.clip((1 - ((xx - 48) / 27) ** 2 - ((yy - 27) / 15) ** 2) * 2.4, 0, 1) * 0.42),
                    gold(disc(96, 43) - disc(96, 36.5), 3.4))
P["dye_rim"] = over(fade(shadow(disc(96, 43), 3, 3, 0.4), 1 - disc(96, 42)), P["dye_rim"])
turn_ = arc(42, 48, 22, -200, -20)
for name, f in (("s_turn_right", 1), ("s_turn_left", -1)):
    picture(name, [(both(line([(42 + f * (x - 42), y) for x, y in turn_], 9), poly(*[(42 + f * (x - 42), y) for x, y in ((50, 44), (77, 44), (66, 64))])), "matte", INK, 3)], 84, 84, 0.25)
picture("s_leave", [(both(line([(68, 42), (22, 42)], 10), line([(40, 22), (19, 42), (40, 62)], 10)), "matte", INK, 4)], 84, 84, 0.25)
picture("i_pencil", [(poly((14, 82), (20, 58), (38, 76)), "matte", "F2CFA0", 4), (poly((14, 82), (16.5, 73), (23, 79.5)), "flat", INK, 1), (poly((20, 58), (60, 18), (78, 36), (38, 76)), "gloss", GOLD, 6),
                     (poly((60, 18), (66, 12), (84, 30), (78, 36)), "matte", "C3CACC", 3), (both(poly((66, 12), (72, 6), (90, 24), (84, 30)), ball(78, 18, 10)), "gloss", "F2708A", 5)])


def pack(pics):
    pad, width = 8, 2048
    spots, x, y, row = {}, pad, pad, 0
    for name in sorted(pics, key=lambda n: -pics[n].height):
        w, h = pics[name].size
        if x + w + pad > width:
            x, y, row = pad, y + row + pad, 0
        spots[name] = (x, y, w, h)
        x, row = x + w + pad, max(row, h)
    height = (y + row + pad + 3) // 4 * 4   # (whole blocks, for the phone's compressed form)
    sheet = Image.new("RGBA", (width, height), (255, 255, 255, 0))
    for name, (x, y, w, h) in spots.items():
        sheet.paste(pics[name], (x, y))
    return sheet, spots


if __name__ == "__main__":
    pics = {n: small(p) for n, p in P.items()}
    for n in ("book", "map", "kite", "chest", "home", "field"):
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
