"""Paints T_Maktab.png: the one picture of the maktab's room. Horizontal strips that repeat along U
(as in village/atlas.py): wood, plaster and books come from there, the Islamic patterns are drawn
here from their geometry (eight-point star and cross, pointed arches). Patterns only, no writing.

  python tools/blender/maktab/atlas.py
"""
import json, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); sys.path.insert(0, os.path.join(HERE, "..", "village"))
import atlas as village   # noqa: E402

S = 1024; Q = 4   # drawn Q times larger
STRIPS = [("wood", 64), ("white", 16), ("field", 256), ("cborder", 64), ("saf", 192), ("dado", 128), ("frieze", 64), ("glass", 96), ("carve", 48), ("plaster", 48), ("books", 48)]
c = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
EMERALD, DEEP, TEAL, CREAM, GOLD, CORAL, LEAF, SAND = c("14705A"), c("0D4F45"), c("2A9A94"), c("F3E6C4"), c("E2B55A"), c("C9604A"), c("5DB07E"), c("D9C08E")


def grid(w, h):
    """Pixels of one tile, from its middle (x right, y up)."""
    y, x = np.mgrid[0:h * Q, 0:w * Q].astype(np.float32); return (x + .5) / Q - w / 2, h / 2 - (y + .5) / Q


def fill(img, d, col, a=1.0):
    """d < 0 is inside; the edge is smooth over a pixel."""
    k = np.clip(.5 - d * Q * .5, 0, 1)[..., None] * a; img[:] = img * (1 - k) + col * k


def line(img, d, wide, col, a=1.0): fill(img, np.abs(d) - wide / 2, col, a)
def star(x, y, r, turn=0.0):
    """Two squares, one turned by 45 degrees: the khatam."""
    if turn: x, y = x * np.cos(turn) - y * np.sin(turn), x * np.sin(turn) + y * np.cos(turn)
    return np.minimum(np.maximum(abs(x), abs(y)), (abs(x) + abs(y)) / 2 ** .5) - r
def octagon(x, y, r): return np.maximum(np.maximum(abs(x), abs(y)), (abs(x) + abs(y)) / 2 ** .5) - r
def rosette(x, y, r, n=8, deep=.32, turn=0.0): a = np.arctan2(y, x) + turn; return np.hypot(x, y) - r * (1 - deep + deep * np.abs(np.cos(a * n / 2)))
def done(img): h, w = img.shape[0] // Q, img.shape[1] // Q; return img.reshape(h, Q, w, Q, 3).mean((1, 3))
def blank(w, h, col): return np.zeros((h * Q, w * Q, 3), np.float32) + col
def across(tile): return np.tile(tile, (1, S // tile.shape[1], 1))


def field(h):
    """The carpet: stars and crosses, two kinds of star in turn."""
    T = h // 2; img = blank(h, h, DEEP); X, Y = grid(h, h)
    for i in range(-1, 2):
        for j in range(-1, 2):
            x, y = X - (i + .5) * T + 0, Y - (j + .5) * T; r = T / (2 * 2 ** .5); odd = (i + j) % 2
            d = star(x, y, r - 1.5); fill(img, d, EMERALD if odd else TEAL * .82); line(img, d, 2.6, CREAM * .95); line(img, d + 6, 1.2, GOLD, .8)
            fill(img, rosette(x, y, r * .74), CREAM if odd else GOLD); fill(img, rosette(x, y, r * .60), CORAL if odd else EMERALD); fill(img, star(x, y, r * .26, np.pi / 8), CREAM); fill(img, np.hypot(x, y) - r * .11, GOLD if odd else CORAL)
    for i in range(-1, 2):
        for j in range(-1, 2):   # the crosses between them
            x, y = X - i * T, Y - j * T; fill(img, rosette(x, y, T * .115, 4, .55), LEAF * .9); fill(img, star(x, y, T * .034), CREAM)
    return across(wool(done(img)))


def wool(a):
    """A hint of threads."""
    h, w, _ = a.shape; n = np.random.default_rng(3).random((h, w)); n = (n + np.roll(n, 1, 0)) / 2; return np.clip(a * (.95 + .10 * n[..., None]), 0, 1)


def cborder(h):
    w = 128; img = blank(w, h, DEEP); X, Y = grid(w, h); fill(img, abs(Y) - h * .36, c("8E3B36"))
    for x0 in (-64, 0, 64):
        x = X - x0; d = star(x, Y, h * .22); fill(img, d, CREAM); fill(img, d + 3, EMERALD); fill(img, rosette(x, Y, h * .14), GOLD); fill(img, np.hypot(x, Y) - 2.4, CORAL); x = X - x0 - 32; fill(img, abs(x) * .9 + abs(Y) - h * .16, GOLD); fill(img, abs(x) * .9 + abs(Y) - h * .09, c("8E3B36"))
        for s in (-1, 1): fill(img, np.hypot(x, Y - s * h * .25) - 2.2, CREAM)
    for s in (-1, 1): line(img, Y - s * h * .37, 2.4, CREAM); line(img, Y - s * h * .455, 2.0, GOLD)
    return across(wool(done(img)))


def pointed(x, y, half, spring, top):
    """Distance-like value of a pointed arch standing on y = bottom (< 0 inside)."""
    rise = top - spring; k = np.clip((y - spring) / rise, 0, 1); wide = half * np.where(y < spring, 1, np.sqrt(np.clip(1 - k ** 1.7, 0, 1)) * (1 - .10 * k)); return np.abs(x) - wide


def saf(h):
    """A row of prayer places, each under its own arch."""
    w = 128; img = blank(w, h, c("7E2F33")); X, Y = grid(w, h); y = Y + h / 2   # 0 at the foot
    for i in range(-2, 3):   # a small net of stars over the arches
        for j in range(0, 8): x, yy = X - i * 32 - (16 if j % 2 else 0), y - h * .56 - j * 14; fill(img, star(x, yy, 3.4), GOLD * .92, .85)
    a = pointed(X, y, 50, h * .55, h * .93); a[y < 12] = 9; fill(img, a - 5, CREAM); fill(img, a, EMERALD); line(img, a + 6, 1.5, GOLD)
    b = pointed(X, y, 36, h * .52, h * .80); b[y < 22] = 9; fill(img, b, TEAL * .80); line(img, b, 1.8, CREAM)
    fill(img, rosette(X, y - h * .40, 21), CREAM); fill(img, rosette(X, y - h * .40, 17), CORAL); fill(img, star(X, y - h * .40, 8, np.pi / 8), CREAM); fill(img, np.hypot(X, y - h * .40) - 3, GOLD)
    fill(img, np.abs(X) * 1.6 + np.abs(y - h * .62) - 12, GOLD)
    for s in (-1, 1): fill(img, np.maximum(np.abs(X - s * 60) - 4, np.abs(y - h * .30) - h * .27), CREAM * .96); fill(img, star(X - s * 60, y - h * .59, 5.2), GOLD)
    for yy, t, col in ((5, 5, GOLD), (10, 2, CREAM), (h - 4, 4, GOLD)): line(img, y - yy, t, col)
    return across(wool(done(img)))


def dado(h):
    """Glazed tiles: star and cross, grout between."""
    T = h / 2; img = blank(h, h, c("E9DDBF")); X, Y = grid(h, h)
    for i in range(-1, 2):
        for j in range(-1, 2):
            x, y = X - i * T, Y - j * T; r = T / (2 * 2 ** .5); odd = (i + j) % 2; cross = c("F4EDDA")
            d = star(x, y, r - .9); g = np.clip(1.10 - .22 * (x - y) / T, .8, 1.25)[..., None]
            fill(img, d - 1.6, c("CDBF9C")); k = np.clip(.5 - d * Q * .5, 0, 1)[..., None]; img[:] = img * (1 - k) + np.clip((TEAL * .92 if odd else EMERALD) * g, 0, 1) * k
            line(img, star(x, y, r * .62), 1.5, CREAM, .85); fill(img, rosette(x, y, r * .36), GOLD); fill(img, np.hypot(x, y) - r * .13, CREAM)
            x, y = X - (i + .5) * T, Y - (j + .5) * T; fill(img, rosette(x, y, T * .12, 4, .5), CORAL * .95 if odd else TEAL)
    return across(done(img))


def frieze(h):
    w = 64; img = blank(w, h, EMERALD); X, Y = grid(w, h); y = Y + h / 2
    for x0 in (-64, 0, 64): a = pointed(X - x0, y, 25, h * .34, h * .80); a[y < 9] = 9; fill(img, a, CREAM); fill(img, a + 3.4, TEAL * .85); fill(img, rosette(X - x0, y - h * .36, 10), GOLD); fill(img, star(X - x0, y - h * .36, 3.6), DEEP); fill(img, star(X - x0 - 32, y - h * .72, 4.2), GOLD)
    for yy, t in ((4, 4), (h - 4, 4)): line(img, y - yy, t, GOLD)
    return across(done(img))


def glass(h):
    """Coloured panes in lead, brightest in their middle."""
    w = 128; img = blank(w, h, c("3A2A22")); X, Y = grid(w, h); cols = [c("F6C65B"), c("4FC08D"), c("56BFD0"), c("F08A6B"), c("F9E7A8")]; k = 32
    for i in range(-3, 4):
        for j in range(-3, 4):
            x, y = X - i * k - (k / 2 if j % 2 else 0), Y - j * k * .75; d = np.maximum(np.abs(x) - k / 2 + 1.3, np.abs(x) * .5 + np.abs(y) - k * .5 + 1.4); col = cols[[0, 1, 4, 3, 2, 4, 0, 1][(i % 4) + 4 * (j % 2)]]; g = np.clip(1.12 - .02 * np.hypot(x, y), .7, 1.15)[..., None]; m = np.clip(.5 - d * Q * .5, 0, 1)[..., None]; img[:] = img * (1 - m) + np.clip(col * g, 0, 1) * m
    return across(done(img))


def carve(h):
    """Stars cut into walnut, light from above."""
    w = 64; X, Y = grid(w, h); hgt = np.zeros_like(X)
    for x0 in (-64, -32, 0, 32, 64): x = X - x0; k = np.clip(-star(x, Y, h * (.24 if x0 % 64 == 0 else .12)) / 2.5, 0, 1); hgt = np.maximum(hgt, k); hgt = np.where(rosette(x, Y, h * .13) < 0, .3, hgt) if x0 % 64 == 0 else hgt
    hgt = np.maximum(hgt, np.clip((np.abs(Y) - h * .38) / 2, 0, 1)); gy = np.roll(hgt, -3, 0) - np.roll(hgt, 3, 0); base = c("9A6236"); img = np.clip(base * (.72 + .34 * hgt[..., None] - .55 * gy[..., None]), 0, 1); return across(done(img.astype(np.float32)))


def main():
    out = np.ones((S, S, 3), np.float32); y = 0; table = {}
    for name, h in STRIPS:
        a = (globals().get(name) or getattr(village, name))(h).astype(np.float32); pad = 2 if name in ("field", "dado", "white") else 3
        if name not in ("field", "dado"): a[:pad] = a[pad]; a[-pad:] = a[-pad - 1]
        out[y:y + h] = a; inset = 1 if name in ("field", "dado") else pad; table[name] = [1 - (y + h - inset) / S, 1 - (y + inset) / S]; y += h
    assert y == S, y
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(os.path.join(ROOT, "assets/premium/maktab/T_Maktab.png")); json.dump(table, open(os.path.join(HERE, "atlas.json"), "w"), indent=1); print(table)


if __name__ == "__main__": main()
