"""The plan of "আমার গ্রাম" (Godot axes: x right, z toward the child): the river, the roads, the fields, and
where one can walk. scripts/learning/village/village_map.gd holds what stands where and must stay in step
with RIVER, POND, ROADS and PADDY.

    python tools/blender/places/village_plan.py        paints T_VillageMap.png and T_Walk.png
    blender -b --python tools/blender/places/village_ground.py     builds the land and the water from it
"""
import math, os
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); OUT = os.path.join(ROOT, "assets", "premium", "myvillage")
BOX = (-52.0, -64.0, 104.0)                      # the map's west and north edge and its side (metres)
WALK = (-38.0, -50.0, 172, 152, 0.5)             # west, north, cells across, cells down, metres a cell
# x, z, half width
RIVER = [(-90, -50, 8), (-62, -40, 5.0), (-46, -35, 4.2), (-30, -30, 3.7), (-16, -25.6, 3.4), (-3, -23, 3.2), (8, -20.6, 3.0), (16.5, -15.5, 2.45), (22.5, -9, 3.0), (28, -2, 3.6), (33, 7, 4.2), (37, 17, 5.0), (42, 30, 6.5), (50, 50, 9), (60, 80, 12)]
POND = (-7.2, 1.6, 3.2, 1.8)                     # where it always was, in the child's own meadow
ROADS = [([(1.0, 40), (3.0, 28), (5.6, 19), (9.6, 11.6), (12.9, 5.4), (14.5, -1.5), (14.3, -7.4), (13.7, -10.6), (14.45, -12.9)], 1.15),
         ([(18.55, -18.1), (20.0, -20.6), (22.6, -23.4), (27.6, -24.0), (32.4, -21.0), (35.0, -15.6), (32.4, -11.0), (29.4, -8.8)], 1.1),
         ([(20.0, -20.6), (17.4, -25.6), (12.6, -29.6), (5.0, -32.4), (-3.4, -36.6), (-9.0, -38.2)], 1.0),
         ([(22.6, -23.4), (25.4, -30.0), (24.4, -37.0), (24.0, -42.6)], 1.0),
         ([(12.9, 5.4), (6.0, 7.8), (-3.0, 8.0), (-12.5, 7.4), (-17.6, 3.2), (-18.4, -4.0), (-14.6, -9.4), (-6.0, -8.6), (1.6, -8.0), (8.2, -7.9), (14.3, -7.4)], 0.8),
         ([(27.6, -24.0), (34.6, -25.4), (39.8, -23.4)], 0.9)]
YARDS = [(3.0, -8.4, 4.2, 1.9), (30.6, -17.6, 5.0, 4.2), (-8.6, -38.0, 3.6, 2.2), (24.2, -43.6, 7.5, 2.0), (-3.6, 11.0, 4.6, 2.2)]
# x, z, half width, half depth, kind (0 green, 1 golden, 2 young in water)
PADDY = [(x, z, 2.6, 1.9, k) for x, z, k in ((-34, -19, 0), (-28, -19.6, 1), (-34, -14.4, 2), (-28, -15, 0), (-22.4, -15.6, 1), (-34, -9.8, 0), (-28, -10.4, 2), (42, -38, 1), (36, -38, 0), (42, -33.4, 0), (36, -33.4, 2), (48, -36, 0), (48, -31, 1), (6, -47, 1), (0, -47.6, 0), (-22, -36, 0), (-28, -37, 1), (-22, -41, 2), (-28, -42, 0))]


def smooth(a, b, x): t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def catmull(p, n=14):
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = (np.array(p[k], float) for k in (max(i - 1, 0), i, i + 1, min(i + 2, len(p) - 1)))
        for j in range(n): u = j / n; out.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return np.array(out + [np.array(p[-1], float)])


LINE = catmull(RIVER)


def bank(x, z):
    """Metres to the water's edge: + on land, - in the water. Arrays or numbers."""
    x, z = np.asarray(x, float), np.asarray(z, float); best = np.full(np.broadcast(x, z).shape, 1e9)
    for a, b in zip(LINE[::2], LINE[2::2]):
        d = b - a; t = np.clip(((x - a[0]) * d[0] + (z - a[1]) * d[1]) / (d[0] ** 2 + d[1] ** 2), 0, 1); best = np.minimum(best, np.hypot(x - a[0] - t * d[0], z - a[1] - t * d[1]) - (a[2] + d[2] * t))
    wob = .20 * np.sin(x * 1.1 + 1.3 * np.sin(z * .7)) + .12 * np.sin(z * 2.1); calm = smooth(0, 5, np.hypot(x - 16.5, z + 15.5)); best = best + wob * calm   # (straight banks under the bridge)
    q = np.hypot((x - POND[0]) / POND[2], (z - POND[1]) / POND[3]); return np.minimum(best, (q - 1) * 2.2 + .10 * np.sin(x * 2.3 + z * 1.7))


def height(x, z, d=None):
    x, z = np.asarray(x, float), np.asarray(z, float); d = bank(x, z) if d is None else d
    far = np.maximum.reduce([smooth(-54, -84, z), smooth(50, 84, x), smooth(-42, -76, x)]) * smooth(4, 14, d); h = far * (3.4 + 2.0 * np.sin(x * .11 + 1) + 1.5 * np.sin(z * .13 + x * .05)); return np.where(d < 0, np.maximum(-.95, d * .85), h)


def fbm(n, cells, seed, octaves):
    r = np.random.default_rng(seed); out = np.zeros((n, n)); amp = 1; tot = 0
    for o in range(octaves):
        c = cells * 2 ** o; g = r.random((c + 1, c + 1)); t = np.linspace(0, c, n, endpoint=False); i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f); a = g[np.ix_(i, i)] * (1 - f) + g[np.ix_(i, i + 1)] * f; b = g[np.ix_(i + 1, i)] * (1 - f) + g[np.ix_(i + 1, i + 1)] * f; out += amp * (a * (1 - f[:, None]) + b * f[:, None]); tot += amp; amp *= .5
    return out / tot


def far_from(line, x, z):
    q = np.full(x.shape, 1e9)
    for a, b in zip(line, line[1:]): d = b - a; t = np.clip(((x - a[0]) * d[0] + (z - a[1]) * d[1]) / max(1e-9, d @ d), 0, 1); q = np.minimum(q, np.hypot(x - a[0] - t * d[0], z - a[1] - t * d[1]))
    return q


def paint(n=1024):
    """R trodden earth, G wet sand, B light left by shadows (all light here), A depth of the water."""
    from PIL import Image
    X, Z, L = BOX; g = (np.arange(n) + .5) / n * L; x, z = np.meshgrid(X + g, Z + g); f1, f2 = fbm(n, 48, 3, 4) - .5, fbm(n, 20, 5, 3) - .5; rag = f1 * .9 + f2 * .8; d = bank(x, z); e = np.zeros((n, n))
    for p, w in ROADS:
        q = far_from(catmull(p, 10), x, z); k = 1 - smooth(w * .62, w * 1.45, q + rag * .75)
        if w > .85: k = k * (1 - .40 * (1 - smooth(.05, .34, q + rag * .3)))      # grass keeps growing between the cart tracks
        e = np.maximum(e, k)
    for a, b, u, w in YARDS: e = np.maximum(e, 1 - smooth(.70, 1.12, np.hypot((x - a) / u, (z - b) / w) + rag * .35))
    light = np.ones((n, n))
    for a, b, u, w, kind in PADDY: q = np.maximum(np.abs(x - a) - u, np.abs(z - b) - w); e = np.maximum(e, (1 - smooth(.10, .40, np.abs(q - .14) + rag * .12)) * .55); e = np.where(q < 0, np.maximum(e, .9), e); light = np.where(q < 0, .72, light)
    wet = np.where(d > -1.2, 1 - smooth(.15, 1.05, d + rag * 1.1), 1.0); m = np.stack([e, wet, light, np.clip((-d - .26) / 2.3, 0, 1)], 2); Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, "T_VillageMap.png"))


def walk():
    """R: 255 where one can stand; G: 255 on a road."""
    from PIL import Image
    X, Z, w, h, c = WALK; x, z = np.meshgrid(X + (np.arange(w) + .5) * c, Z + (np.arange(h) + .5) * c); ok = bank(x, z) > .45; q = np.min([far_from(catmull(p, 8), x, z) - r for p, r in ROADS], 0)
    for a, b, u, v, kind in PADDY: ok &= ~((np.abs(x - a) < u + .1) & (np.abs(z - b) < v + .1))
    ok &= z < 25.4 - .02 * (x - 4) ** 2 * (np.abs(x - 4) > 18); Image.fromarray(np.stack([ok * 255, (q < .2) * 255, ok * 0], 2).astype(np.uint8), "RGB").save(os.path.join(OUT, "T_Walk.png")); print("walk", ok.mean().round(3))


if __name__ == "__main__": paint(); walk()
