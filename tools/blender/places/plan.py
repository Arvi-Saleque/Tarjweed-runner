"""The painted maps of the learning games' places without water (R trodden earth, G sand, B light left by soft
shadows). What stands where is written in scripts/learning/activities/<name>_stage.gd: PLACES, PATHS
([[x, z], ...], half width) and YARDS (x, z, radius), in Godot axes. Plain Python:

  python tools/blender/places/plan.py [name ...]      -> assets/premium/<name>/T_Land.png
"""
import ast, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); BOX = (-21.0, -26.0, 42.0)   # PlaceStage.LAND_BOX
STAGES = "scripts/learning/activities/%s_stage.gd"


def table(text, name):
    m = re.search(r"const %s := (\[.*?\n\])" % name, text, re.S)
    if not m: return []
    t = "\n".join(l.split("#")[0] for l in m.group(1).split("\n")); return ast.literal_eval(re.sub(r"\bVector2\(", "(", t).replace("true", "True").replace("false", "False"))


OUT = {"shop": "fair/T_Shop.png"}   # else <name>/T_Land.png


def sets(text):
    """Every place of PresetStage: {name: (places, paths, yards)}."""
    out = {}
    for m in re.finditer(r"^const ([A-Z]+) := (\{\n.*?\n\})", text, re.S | re.M):
        if '"places"' not in m.group(2): continue
        d = ast.literal_eval(re.sub(r"\bVector[23]\(", "(", m.group(2)).replace("true", "True").replace("false", "False")); out[m.group(1).capitalize()] = (d["places"], d["paths"], d["yards"])
    return out


def paint(name, n=1024, given=None):
    dapple = []
    import numpy as np
    from PIL import Image, ImageFilter
    sys.path.insert(0, os.path.join(HERE, "..", "nature")); import paint as nature
    if given: places, paths, yards = given
    else: text = open(os.path.join(ROOT, STAGES % name), encoding="utf-8").read(); places, paths, yards = (table(text, t) for t in ("PLACES", "PATHS", "YARDS")); dapple = table(text, "DAPPLE")
    X, Z, L = BOX; rag = (nature.fbm(n, 24, 3, 4) - .5) * .9 + (nature.fbm(n, 9, 5, 3) - .5) * .8; x, z = np.meshgrid(X + (np.arange(n) + .5) / n * L, Z + (np.arange(n) + .5) / n * L); S = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
    earth = np.zeros_like(x); light = np.ones_like(x)
    for p, w in paths:
        q = np.full_like(x, 99.)
        for (a, b), (c, f) in zip(p, p[1:]): k = np.clip(((x - a) * (c - a) + (z - b) * (f - b)) / ((c - a) ** 2 + (f - b) ** 2), 0, 1); q = np.minimum(q, np.hypot(x - a - k * (c - a), z - b - k * (f - b)))
        earth = np.maximum(earth, 1 - S(w * .6, w * 1.45, q + rag * .75))
    for a, b, r in yards: earth = np.maximum(earth, 1 - S(r * .7, r * 1.12, np.hypot(x - a, (z - b) * 1.25) + rag * min(1.6, r * .5)))
    for one in places:   # the morning sun stands on the left behind the camera: shadows fall to the right and back
        px, pz, size, shade = one[2], one[3], one[4], one[6]
        if shade: w = shade * size; qx, qz = x - px - w * .38, z - pz + w * .22; light = np.minimum(light, .56 + .44 * S(w * .35, w * 1.15, np.hypot(qx * .86 + qz * .3, qz * 1.25) + rag * w * .22))
    for a, b, r in dapple:   # under a crown the sun comes through in spots: a net of soft leaves' shade
        leaf = nature.fbm(n, 70, 21, 2) * .62 + nature.fbm(n, 34, 8, 2) * .38; spots = S(.44, .56, leaf); near = 1 - S(r * .55, r, np.hypot(x - a, z - b)); light = np.minimum(light, 1 - near * (1 - spots) * .46)
    im = Image.fromarray((np.clip(np.stack([earth, earth * 0, light], 2), 0, 1) * 255).astype(np.uint8)); a = im.split(); Image.merge("RGB", (a[0], a[1], a[2].filter(ImageFilter.GaussianBlur(2.2 if dapple else 5)))).save(os.path.join(ROOT, "assets/premium", "games/T_%s.png" % name if given else OUT.get(name, name + "/T_Land.png"))); print("map", name, len(places), "things")


if __name__ == "__main__":
    for name in sys.argv[1:] or [f[:-9] for f in sorted(os.listdir(os.path.join(ROOT, "scripts/learning/activities"))) if f.endswith("_stage.gd") and f not in ("pond_stage.gd", "place_stage.gd", "preset_stage.gd")] + ["games"]:
        if name != "games": paint(name); continue
        for k, v in sets(open(os.path.join(ROOT, STAGES % "preset"), encoding="utf-8").read()).items(): paint(k, 1024, v)
