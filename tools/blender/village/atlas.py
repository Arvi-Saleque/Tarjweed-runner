"""Paints T_Village.png: the one texture every village model shares.

Horizontal strips; each repeats along U, so walls and roofs of any length
use one 1024 px picture (one material, one draw call per stage). Brick,
plaster, roof tiles, stone and wood come from the Quaternius Medieval Village
MegaKit (CC0); tin, thatch, bamboo, books, lattice and the star border are
painted here. Colours that a model tints are kept near white.

  python tools/blender/village/atlas.py
"""
import json, os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SRC = os.path.join(ROOT, "art_source/village/downloads/medieval_megakit/Medieval Village MegaKit[Standard]/Textures")
S = 1024
# name -> height in px, top to bottom
STRIPS = [("brick", 192), ("plaster", 96), ("tin", 112), ("thatch", 112), ("tiles", 104), ("wood", 80), ("darkwood", 48),
          ("stone", 56), ("bamboo", 48), ("books", 56), ("lattice", 64), ("border", 40), ("white", 16)]
rng = np.random.default_rng(5)


def src(name):
    return np.asarray(Image.open(os.path.join(SRC, name)).convert("RGB"), np.float32) / 255.0


def fit(a, h, copies=1):
    """Crop -> strip of height h, `copies` times across."""
    one = np.tile(a, (1, copies, 1)) if S % copies else a
    im = Image.fromarray((np.clip(one, 0, 1) * 255).astype(np.uint8)).resize((S if S % copies else S // copies, h), Image.LANCZOS)
    return np.asarray(im, np.float32) / 255.0 if S % copies else np.tile(np.asarray(im, np.float32) / 255.0, (1, copies, 1))


def soft_noise(h, w, cells_y, cells_x, seed):
    g = np.random.default_rng(seed).random((cells_y + 1, cells_x))
    g = np.concatenate([g, g[:, :1]], 1)   # wraps in U
    y = np.linspace(0, cells_y, h, endpoint=False); x = np.linspace(0, cells_x, w, endpoint=False)
    yi, xi = y.astype(int), x.astype(int); fy, fx = y - yi, x - xi
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a = g[yi][:, xi] * (1 - fx) + g[yi][:, xi + 1] * fx
    b = g[yi + 1][:, xi] * (1 - fx) + g[yi + 1][:, xi + 1] * fx
    return a * (1 - fy)[:, None] + b * fy[:, None]


def neutral(a, mean=0.86, keep=0.25):
    """Nearly white with the painting's light and dark left in."""
    g = a.mean(2, keepdims=True); g = g / g.mean() * mean
    c = a / a.mean((0, 1), keepdims=True) * mean
    return np.clip(g * (1 - keep) + c * keep, 0, 1)


def brick(h):
    a = src("T_RedBrick_BaseColor.png"); a = a[0:int(2048 * 0.408)]      # four courses
    out = fit(a, h, 2)
    return np.clip((out - 0.5) * 1.05 + 0.5, 0, 1) * np.array([1.02, 0.86, 0.80])


def plaster(h):
    a = src("T_Plaster_BaseColor.png"); a = neutral(a[600:1000], 0.93, 0.15)
    out = fit(a, h, 1)
    w = 64                                                             # hide the seam
    k = np.linspace(0, 1, w)[None, :, None]; out[:, :w] = out[:, :w] * k + out[:, -w:][:, ::-1] * (1 - k)
    return out


def tin(h):
    x = np.arange(S) / S; v = np.linspace(0, 1, h)[:, None]
    ridge = 0.5 + 0.5 * np.cos(x * 2 * np.pi * 32)
    g = 0.70 + 0.27 * ridge[None, :] ** 0.8
    g = np.repeat(g, h, 0)
    sheet = np.floor(x * 8)                                            # sheets of 4 ridges, each its own shade
    g *= (0.95 + 0.07 * np.random.default_rng(2).random(8)[sheet.astype(int)])[None, :]
    g *= np.where((x * 8) % 1 < 0.03, 0.80, 1.0)[None, :]
    lap = np.abs(v - 0.5) < 0.012
    g = np.where(lap, g * 0.72, g); g = np.where((v > 0.512) & (v < 0.55), g * 1.05, g)
    out = np.repeat(g[:, :, None], 3, 2)
    streak = soft_noise(h, S, 2, 90, 3) * soft_noise(h, S, 3, 11, 4)
    rust = np.clip((streak - 0.36) * 3.2, 0, 0.75) * (0.35 + 0.65 * v)
    out = out * (1 - rust[..., None]) + np.array([0.70, 0.42, 0.26]) * out * rust[..., None] * 1.15
    for sx in range(16):                                              # screws
        for vy in (0.12, 0.62):
            cx, cy = int((sx + 0.5) * 64), int(vy * h); out[cy:cy + 3, cx:cx + 3] *= 0.6
    return np.clip(out, 0, 1)


def thatch(h):
    n = soft_noise(h, S, 5, 512, 8) * 0.6 + soft_noise(h, S, 9, 256, 9) * 0.4
    v = np.linspace(0, 1, h)[:, None]
    rows = 3; f = (v * rows + 0.10 * (soft_noise(h, S, 1, 120, 10) - 0.5)) % 1.0
    g = 0.62 + 0.46 * n; g *= 0.70 + 0.34 * np.clip(1.15 - f, 0, 1) + 0.10 * (f < 0.1)
    base = np.array([1.0, 0.86, 0.56])
    warm = soft_noise(h, S, 2, 20, 11)[..., None]
    return np.clip(g[..., None] * (base * (0.94 + 0.12 * warm)), 0, 1)


def tiles(h):
    a = src("T_RoundTiles_BaseColor.png"); a = a[330:850]
    green = np.clip((a[..., 1] - a[..., 0]) * 6, 0, 1)[..., None]     # take the moss out
    a = a * (1 - green) + np.array([0.66, 0.27, 0.17]) * green
    return fit(a, h, 3) * np.array([1.0, 0.98, 0.95])


def wood(h):
    a = src("T_WoodTrim_BaseColor.png")[20:620]
    a = neutral(a, 0.80, 0.30); out = fit(a, h, 1)
    v = np.linspace(0, 4, h) % 1.0                                    # four planks
    out *= np.where(v < 0.07, 0.55, 1.0)[:, None, None]
    shade = np.array([1.0, 0.93, 1.04, 0.96])[np.minimum((np.linspace(0, 4, h)).astype(int), 3)][:, None, None]
    return np.clip(out * shade, 0, 1)


def darkwood(h):
    return np.clip(neutral(fit(src("T_WoodTrim_BaseColor.png")[660:1240], h, 1), 0.86, 0.15), 0, 1)


def stone(h):
    a = src("T_UnevenBrick_BaseColor.png")[0:660]
    return neutral(fit(a, h, 3), 0.84, 0.30)


def bamboo(h):
    v = np.linspace(-1, 1, h)[:, None]; x = np.arange(S) / S
    g = 0.62 + 0.40 * np.sqrt(np.clip(1 - (v + 0.15) ** 2 * 0.8, 0, 1))
    g = np.repeat(g, S, 1) * (0.93 + 0.12 * soft_noise(h, S, 3, 60, 12))
    f = (x * 6) % 1.0
    g *= (1 - 0.42 * np.exp(-((f - 0.5) / 0.014) ** 2) + 0.16 * np.exp(-((f - 0.535) / 0.02) ** 2))[None, :]
    return np.clip(g[..., None] * np.array([1.0, 0.98, 0.86]), 0, 1)


def books(h):
    out = np.zeros((h, S, 3), np.float32) + np.array([0.20, 0.13, 0.09]); x = 4; r = np.random.default_rng(21)
    cols = np.array([[.72, .20, .18], [.17, .42, .62], [.20, .52, .34], [.86, .66, .24], [.45, .28, .56], [.90, .86, .74], [.80, .42, .20], [.14, .28, .44]])
    while x < S - 24:
        w = int(r.integers(13, 26)); top = int(h * r.uniform(0.06, 0.26)); c = cols[r.integers(0, len(cols))]
        sh = 0.72 + 0.38 * np.sin(np.linspace(0.25, 2.9, w))
        out[top:h - 2, x:x + w] = c * sh[None, :, None]
        for b in (0.30, 0.72):
            y = int(top + (h - top) * b); out[y:y + 2, x + 1:x + w - 1] = np.clip(c * 1.5 + 0.15, 0, 1)
        x += w + 1
        if r.random() < 0.10: x += 12
    return out


def lattice(h):
    y, x = np.mgrid[0:h, 0:S].astype(np.float32); p = h / 2.0
    d1 = np.abs(((x + y) % p) - p / 2); d2 = np.abs(((x - y) % p) - p / 2)
    bar = np.clip((np.maximum(d1, d2) - p * 0.33) * 0.8, 0, 1)[..., None]
    frame = (np.minimum(y, h - 1 - y) < 5)[..., None]
    m = np.maximum(bar, frame)
    return np.array([0.10, 0.17, 0.22]) * (1 - m) + np.array([0.95, 0.93, 0.86]) * m


def border(h):
    """Eight-point stars in a band, for carpets and friezes."""
    y, x = np.mgrid[0:h, 0:S].astype(np.float32); cx = (x % h) - h / 2 + 0.5; cy = y - h / 2 + 0.5
    r = h * 0.30
    sq = np.maximum(np.abs(cx), np.abs(cy)); di = (np.abs(cx) + np.abs(cy)) / 1.4142
    star = (np.minimum(sq, di) < r).astype(np.float32)[..., None]; core = (np.maximum(sq, di) < r * 0.55).astype(np.float32)[..., None]
    edge = ((y < 4) | (y > h - 5)).astype(np.float32)[..., None]
    out = np.zeros((h, S, 3)) + np.array([0.52, 0.50, 0.50])
    out = out * (1 - star) + np.array([0.98, 0.90, 0.62]) * star
    out = out * (1 - core) + np.array([0.60, 0.42, 0.40]) * core
    return out * (1 - edge) + np.array([0.98, 0.86, 0.50]) * edge


def white(h):
    return np.ones((h, S, 3), np.float32)


def main():
    out = np.ones((S, S, 3), np.float32); y = 0; table = {}
    for name, h in STRIPS:
        a = globals()[name](h).astype(np.float32)
        pad = 3 if h > 20 else 2                                      # mip bleed: repeat the edge rows
        a[:pad] = a[pad]; a[-pad:] = a[-pad - 1]
        out[y:y + h] = a; table[name] = [1 - (y + h - pad) / S, 1 - (y + pad) / S]; y += h
    assert y == S, y
    dst = os.path.join(ROOT, "assets/premium/village"); os.makedirs(dst, exist_ok=True)
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(os.path.join(dst, "T_Village.png"))
    json.dump(table, open(os.path.join(HERE, "atlas.json"), "w"), indent=1)
    print(table)


if __name__ == "__main__":
    main()
