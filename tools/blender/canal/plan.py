"""The canal of levels 1.5 and 1.6, in Godot axes (x right along the water, z toward the camera). What stands
where is written in scripts/learning/activities/canal_stage.gd (CANAL_PLACES, CANAL_PATHS) and read from there.
Plain Python: draws T_CanalMap.png (R trodden earth, G wet sand, B light left by soft shadows, A depth of the
water); land.py makes the ground and the water.

  python tools/blender/canal/plan.py
"""
import ast, math, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); BOX = (-21.0, -24.0, 42.0)
TEXT = open(os.path.join(ROOT, "scripts/learning/activities/canal_stage.gd"), encoding="utf-8").read()
table = lambda name: ast.literal_eval("\n".join(l.split("#")[0] for l in re.search(r"const %s := (\[.*?\n\])" % name, TEXT, re.S).group(1).split("\n")))
PLACES, PATHS = table("CANAL_PLACES"), table("CANAL_PATHS")


def smooth(a, b, x): t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def near(x, sin=math.sin): return 2.5 + .45 * sin(.33 * x + .5) + .20 * sin(.85 * x + 1.0)
def far(x, sin=math.sin): return -6.3 + .50 * sin(.27 * x + 2.1) + .22 * sin(.80 * x)
def bank(x, z): return max(z - near(x), far(x) - z)


def height(x, z):
    d = bank(x, z)
    if d < 0: return -.10 - 1.05 * smooth(-.3, 3.2, -d) - .06 * smooth(0, .5, -d)
    h = -.10 + .30 * smooth(0, 1.4, d) + .04 * math.sin(x * .8 + 1.2 * math.sin(z * .5)) * smooth(.6, 2, d)
    return h + .50 * smooth(-9, -14, z) + (smooth(-26, -60, z) * (3.0 + 1.6 * math.sin(x * .13 + 1)) if z < -26 else 0)


def paint(n=1024):
    import numpy as np
    from PIL import Image, ImageFilter
    sys.path.insert(0, os.path.join(HERE, "..", "nature")); import paint as nature
    X, Z, L = BOX; rag = (nature.fbm(n, 24, 3, 4) - .5) * .9 + (nature.fbm(n, 9, 5, 3) - .5) * .8; x, z = np.meshgrid(X + (np.arange(n) + .5) / n * L, Z + (np.arange(n) + .5) / n * L)
    S = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1)); d = np.maximum(z - near(x, np.sin), far(x, np.sin) - z)
    earth = np.zeros_like(x); light = np.ones_like(x)
    for p, w in PATHS:
        q = np.full_like(x, 99.)
        for (a, b), (c, f) in zip(p, p[1:]): k = np.clip(((x - a) * (c - a) + (z - b) * (f - b)) / ((c - a) ** 2 + (f - b) ** 2), 0, 1); q = np.minimum(q, np.hypot(x - a - k * (c - a), z - b - k * (f - b)))
        earth = np.maximum(earth, 1 - S(w * .6, w * 1.45, q + rag * .75))
    for _, name, px, pz, size, turn, shade in PLACES:   # the sun stands on the left behind the camera
        if not shade: continue
        w = shade * size; qx, qz = x - px - w * .38, z - pz + w * .22; q = np.hypot(qx * .86 + qz * .3, qz * 1.25); light = np.minimum(light, .56 + .44 * S(w * .35, w * 1.15, q + rag * w * .22))
        if name.startswith("house"): earth = np.maximum(earth, .8 * (1 - S(w * .7, w * 1.25, np.hypot(x - px, z - pz - .6) + rag * 1.2)))
    wet = np.where(d > -1.2, 1 - S(.06, .55, d + rag * .8), 1.0); deep = S(0, 1, (-d - .05) / 2.7)
    im = Image.fromarray((np.clip(np.stack([earth, wet, light, deep], 2), 0, 1) * 255).astype(np.uint8), "RGBA"); a = im.split()
    Image.merge("RGBA", (a[0], a[1], a[2].filter(ImageFilter.GaussianBlur(5)), a[3])).save(os.path.join(ROOT, "assets/premium/canal/T_CanalMap.png"))


if __name__ == "__main__": paint(); print("map painted,", len(PLACES), "things")
