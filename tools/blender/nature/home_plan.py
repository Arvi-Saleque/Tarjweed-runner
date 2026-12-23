"""The plan of the Home village: river, island, paths, yards, paddy, what
stands where. Plain Python, in Godot axes (x right, z toward the camera).
paint.py paints it into T_HomeMap.png, land.py builds the ground and the
water from it; home_village.gd puts the buildings on the same spots, so
FOOT and TREES must stay in step with it (they are the soft shadows)."""
import math
import numpy as np
try: from PIL import Image, ImageFilter
except ImportError: Image = None                 # inside Blender: only the plan is used

BOX = (-23.0, -29.0, 46.0)                      # the map's west and north edge, and its side in metres (HOME_MAP in home_village.gd)
# [x, z, half width] along each arm of the river
RIVER = [[(-12, 14, 3.4), (-7.4, 8.2, 3.0), (-2.6, 2.6, 2.4), (0.9, -2.6, 2.3), (2.9, -7.6, 2.4), (6.0, -13.0, 2.8), (10.5, -19.5, 3.6), (24, -26, 6.0), (60, -33, 9.0)],
         [(0.9, -3.2, 1.9), (-2.7, -8.2, 1.8), (-6.4, -13.6, 2.3), (-11.5, -20.0, 3.6), (-24, -25, 5.5), (-60, -30, 8.0)],
         [(-13, -21.5, 3.4), (0, -23.5, 3.0), (12, -21.5, 3.4)]]
PATHS = [([(8.6, 14), (7.4, 9.0), (6.5, 5.6), (7.2, 2.6), (6.6, -0.6), (8.4, -3.6), (10.0, -5.6)], 0.95), ([(-10.6, 5.6), (-8.4, 2.2), (-6.4, -0.4), (-5.1, -3.2), (-5.3, -5.6), (-5.1, -6.8)], 0.66), ([(-0.6, -9.9), (0.9, -11.4), (-0.4, -12.8), (0.4, -14.6), (0.4, -15.8)], 0.58), ([(-6.4, -4.8), (-9.6, -7.0), (-12.6, -9.6)], 0.50), ([(3.4, 7.6), (4.8, 6.2), (6.4, 5.2)], 0.42)]
FOOT = [(-8.2, -3.0, 2.9, 2.3, 0.42), (-13.4, -12.6, 2.6, 2.5, 0.45), (0.4, -17.4, 2.7, 1.6, 0.0), (13.4, -9.6, 2.4, 1.2, -0.3), (9.2, -8.3, 2.3, 2.3, 0.0), (6.9, -5.6, 1.0, 0.7, 0.3), (13.4, -5.0, 1.0, 0.7, -0.5), (-19.5, -4.0, 2.5, 2.4, 0.9), (-6.3, 3.2, 0.7, 1.4, 0.95)]
TREES = [(-14.2, 0.8, 2.4), (-4.7, -5.0, 1.0), (-11.8, -7.6, 2.0), (-18.0, -12.0, 1.2), (-18.6, -8.0, 1.6), (11.2, 9.0, 1.2), (17.6, -12.6, 1.8), (21.0, -7.6, 2.0), (3.6, -13.2, 0.8), (-2.9, -16.6, 1.0), (19.5, 1.5, 1.8), (-16.8, -3.0, 1.6)]
YARD = (10.2, -6.3, 5.4, 3.7)
# rice: x, z, half width, half depth, kind (0 green, 1 golden, 2 young in water)
PADDY = [(9.6, 0.5, 1.3, 1.0, 0), (12.4, 0.2, 1.3, 1.0, 1), (15.2, -0.1, 1.3, 1.0, 0), (9.9, 2.8, 1.3, 1.0, 1), (12.7, 2.5, 1.3, 1.0, 2), (15.5, 2.2, 1.3, 1.0, 1), (10.4, 5.1, 1.3, 1.0, 0), (13.2, 4.8, 1.3, 1.0, 1), (16.0, 4.5, 1.3, 1.0, 0)]


def seg(px, pz, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]; t = max(0, min(1, ((px - a[0]) * dx + (pz - a[1]) * dz) / (dx * dx + dz * dz))); return math.hypot(px - a[0] - t * dx, pz - a[1] - t * dz) - (a[2] + (b[2] - a[2]) * t)


def bank(x, z):
    """Metres to the water's edge: + on land, - in the river."""
    return min(seg(x, z, a, b) for arm in RIVER for a, b in zip(arm, arm[1:])) + 0.22 * math.sin(x * 1.1 + 1.3 * math.sin(z * 0.7)) + 0.12 * math.sin(z * 2.1)


def smooth(a, b, x):
    t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)


def on_island(x, z):
    left = -2.7 + (z + 8.2) * 0.685; right = 2.9 - (z + 7.6) * 0.60; return z < -5.0 and z > -23 and left < x < right


def height(x, z, d=None):
    d = bank(x, z) if d is None else d
    if d < 0: return max(-0.95, d * 0.85)
    h = 0.0
    if on_island(x, z): h += 1.15 * smooth(0.0, 1.5, d) + 0.35 * smooth(1.5, 3.0, d)
    if z < -34: h += smooth(-34, -62, z) * (3.6 + 2.2 * math.sin(x * 0.11 + 1) + 1.6 * math.sin(x * 0.23))
    return h


def box_d(x, z, f):
    c, s = math.cos(-f[4]), math.sin(-f[4]); dx, dz = x - f[0], z - f[1]; u, w = c * dx + s * dz, -s * dx + c * dz   # Godot yaw
    qx, qz = abs(u) - f[2], abs(w) - f[3]; return math.hypot(max(qx, 0), max(qz, 0)) + min(max(qx, qz), 0)


def catmull(p, f):
    i = min(int(f), len(p) - 2); u = f - i; a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
    return tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u ** 3) for k in (0, 1))


def paint(path, fbm, n=512):
    """R trodden earth, G wet sand, B light left by soft shadows, A depth of the water."""
    X, Z, L = BOX; f1, f2 = fbm(n, 24, 3, 4) - .5, fbm(n, 9, 5, 3) - .5; m = np.zeros((n, n, 4)); curves = [([catmull(p, i / 12) for i in range((len(p) - 1) * 12 + 1)], w) for p, w in PATHS]; curves = [(np.array(c), w) for c, w in curves]
    for j in range(n):
        z = Z + (j + .5) / n * L
        for i in range(n):
            x = X + (i + .5) / n * L; d = bank(x, z); rag = f1[j, i] * .9 + f2[j, i] * .8; e = 0.0
            for c, w in curves:
                q = math.sqrt(((c[:, 0] - x) ** 2 + (c[:, 1] - z) ** 2).min()); k = 1 - smooth(w * .62, w * 1.45, q + rag * .75)
                if w > .9: k *= 1 - .45 * (1 - smooth(.05, .34, q + rag * .3))            # grass keeps growing between the cart tracks
                e = max(e, k)
            a, b = (x - YARD[0]) / YARD[2], (z - YARD[1]) / YARD[3]; e = max(e, 1 - smooth(.72, 1.10, math.hypot(a, b) + rag * .35)); light = 1.0
            for ft in FOOT: q = box_d(x, z, ft); e = max(e, .62 * (1 - smooth(-.1, .9, q + rag * 1.3))); light = min(light, .50 + .50 * smooth(-.25, 1.15, q))
            for tx, tz, r in TREES: light = min(light, .58 + .42 * smooth(r * .25, r * 1.25, math.hypot(x - tx, z - tz) + rag * .5))
            for px, pz, w, dd, kind in PADDY:
                q = max(abs(x - px) - w, abs(z - pz) - dd); e = max(e, (1 - smooth(.10, .34, abs(q - .10) + rag * .12)) * .55)
                if q < 0: e = max(e, .9); light = min(light, .70)
            wet = (1 - smooth(.15, 1.05, d + rag * 1.1)) if d > -1.2 else 1.0; m[j, i] = (e, wet, light, min(1.0, max(0.0, (-d - .26) / 2.3)))
    im = Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8), "RGBA"); r, g, b, a = im.split(); Image.merge("RGBA", (r, g, b.filter(ImageFilter.GaussianBlur(2)), a)).save(path)
