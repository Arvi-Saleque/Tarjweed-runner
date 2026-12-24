"""The plan of the fishing pond, in Godot axes (x right, z toward the camera). What stands where is written
in scripts/learning/activities/pond_stage.gd (PLACES) and read from there. Plain Python: draws T_PondMap.png
(R trodden earth, G wet sand, B light left by soft shadows, A depth of the water); land.py makes ground and water.

  python tools/blender/fishing/plan.py
"""
import ast, math, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); BOX = (-21.0, -24.0, 42.0); C = (0.0, -1.1)
PLACES = ast.literal_eval(re.sub(r"\bVector2\(", "(", re.search(r"const PLACES := (\[.*?\n\])", open(os.path.join(ROOT, "scripts/learning/activities/pond_stage.gd"), encoding="utf-8").read(), re.S).group(1).replace("true", "True").replace("false", "False")))
PATHS = [([(-9.0, -10.4), (-6.6, -9.4), (-4.6, -8.0), (-3.6, -7.0)], .62), ([(4.8, -12.2), (1.0, -10.2), (-2.4, -8.8), (-3.8, -8.0)], .50), ([(-3.6, -8.2), (-9.4, -6.8), (-10.8, -2.4), (-9.8, .9)], .42), ([(-8.8, 5.4), (-6.8, 5.0), (-5.0, 5.4), (-2.0, 6.4)], .50), ([(5.0, -11.6), (8.6, -8.0), (9.2, -5.6)], .46)]


def smooth(a, b, x): t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)


def edge(t):
    """How far the shore lies from the middle in direction t: an oval with bays and tongues."""
    r = 1 / math.sqrt((math.cos(t) / 9.3) ** 2 + (math.sin(t) / 5.5) ** 2); return r * (1 + .050 * math.sin(2 * t + 1.1) + .045 * math.sin(3 * t + .3) + .030 * math.sin(5 * t + 2.0) + .018 * math.sin(9 * t + .7))


def bank(x, z): dx, dz = x - C[0], z - C[1]; r = math.hypot(dx, dz); e = edge(math.atan2(dz, dx)); return (r - e) * min(1, .62 + .38 * abs(math.cos(math.atan2(dz, dx))) + .2)
def depth(d): return smooth(0, 1, (-d - .05) / 2.7)


def height(x, z):
    d = bank(x, z)
    if d < 0: return -.10 - 1.05 * smooth(-.3, 3.2, -d) - .06 * smooth(0, .5, -d)
    h = -.10 + .22 * smooth(0, 1.9, d) + .05 * math.sin(x * .8 + 1.2 * math.sin(z * .5)) * smooth(.6, 2, d)
    h += .55 * smooth(-7.5, -13, z) + .25 * smooth(9, 14, abs(x)); return h + (smooth(-26, -60, z) * (3.0 + 1.6 * math.sin(x * .13 + 1)) if z < -26 else 0)


def paint(n=1024):
    import numpy as np
    from PIL import Image, ImageFilter
    sys.path.insert(0, os.path.join(HERE, "..", "nature")); import paint as nature
    X, Z, L = BOX; f1, f2 = nature.fbm(n, 24, 3, 4) - .5, nature.fbm(n, 9, 5, 3) - .5; ax = X + (np.arange(n) + .5) / n * L; az = Z + (np.arange(n) + .5) / n * L; x, z = np.meshgrid(ax, az); rag = f1 * .9 + f2 * .8
    S = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
    dx, dz = x - C[0], z - C[1]; t = np.arctan2(dz, dx); r = 1 / np.sqrt((np.cos(t) / 9.3) ** 2 + (np.sin(t) / 5.5) ** 2); e = r * (1 + .050 * np.sin(2 * t + 1.1) + .045 * np.sin(3 * t + .3) + .030 * np.sin(5 * t + 2.0) + .018 * np.sin(9 * t + .7)); d = (np.hypot(dx, dz) - e) * np.minimum(1, .82 + .38 * np.abs(np.cos(t)))
    earth = np.zeros_like(x); light = np.ones_like(x)
    for p, w in PATHS:
        q = np.full_like(x, 99.)
        for (a, b), (c, f) in zip(p, p[1:]): k = np.clip(((x - a) * (c - a) + (z - b) * (f - b)) / ((c - a) ** 2 + (f - b) ** 2), 0, 1); q = np.minimum(q, np.hypot(x - a - k * (c - a), z - b - k * (f - b)))
        earth = np.maximum(earth, 1 - S(w * .6, w * 1.45, q + rag * .75))
    for _, name, px, pz, size, turn, shade in PLACES:   # the morning sun stands on the left behind the camera: shadows fall to the right and back
        if not shade: continue
        w = shade * size; qx, qz = x - px - w * .38, z - pz + w * .22; q = np.hypot(qx * .86 + qz * .3, qz * 1.25); light = np.minimum(light, .56 + .44 * S(w * .35, w * 1.15, q + rag * w * .22))
        if name.startswith("house"): earth = np.maximum(earth, .8 * (1 - S(w * .7, w * 1.25, np.hypot(x - px, z - pz - .6) + rag * 1.2)))
    wet = np.where(d > -1.2, 1 - S(.10, .95, d + rag * 1.2), 1.0); deep = S(0, 1, (-d - .05) / 2.7); im = Image.fromarray((np.clip(np.stack([earth, wet, light, deep], 2), 0, 1) * 255).astype(np.uint8), "RGBA"); a = im.split()
    Image.merge("RGBA", (a[0], a[1], a[2].filter(ImageFilter.GaussianBlur(5)), a[3])).save(os.path.join(ROOT, "assets/premium/fishing/T_PondMap.png"))


if __name__ == "__main__": paint(); print("map painted,", len(PLACES), "things")
