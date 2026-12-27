# Builds the hoopoe (hudhud, in Bengal মোহনচূড়া): Doel's sister in style and quality, with what makes a hoopoe one:
# a crest of six feathers that opens like a fan, a long bent beak, barred wings, a warm brown body.
# blender -b --python build_hudhud.py -- [render <tag>] [poses] [export] [sprites]
#
# One material ("Hudhud", T_Hudhud 512). Z up, faces -Y, ~0.30 m tall. Rig, wings, legs and clips are Doel's.
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import numpy as np
import bpy
import kidlib as K, kidparts as P, kidanim as A, build_doel as D
from kidlib import v
from kidparts import srgb, blend, soft, noise, grid, smoothstep_np
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
NAME = "hudhud"
WARM, PALE, DARK, WHITE = srgb(0.86, 0.55, 0.33), srgb(0.97, 0.84, 0.68), srgb(0.10, 0.09, 0.10), srgb(0.98, 0.95, 0.88)
R_CREST = (0.75, 0.0, 0.25, 0.25)
HEAD_C = (0.0, -0.044, 0.208)
FEATHERS = 6


def crest_base(i):
    """Where feather i (0 = in front) stands on the crown."""
    a = math.radians(-34 + 17 * i)
    return Vector((0, HEAD_C[1] + 0.056 * math.sin(a), HEAD_C[2] + 0.055 * math.cos(a)))


def crest_way(i):
    """Folded: every feather lies back along the head, the hind ones lower."""
    a = math.radians(24 - 5 * i)
    return Vector((0, math.cos(a), math.sin(a)))


def crest_long(i): return [0.074, 0.092, 0.102, 0.102, 0.088, 0.068][i]


D.BONES = [b for b in D.BONES if b[0] != "beak_low"] + [("beak_low", (0, -0.092, 0.196), (0, -0.160, 0.176), "head")] + \
    [(f"crest_{i}", tuple(crest_base(i)), tuple(crest_base(i) + crest_way(i) * crest_long(i)), "head") for i in range(FEATHERS)]


def bent(a, way, long, drop, r, flat, n=8, steps=6):
    """A beak: from a along way, bending down by drop, thinner and thinner."""
    out = []
    for k in range(steps):
        t = k / (steps - 1)
        c = a + way * (long * t) + Vector((0, 0, -drop * t * t))
        w = r * (1 - t) ** 0.75 + 0.0010
        out.append(K.ring(c, v(1, 0, 0), v(0, 0, 1), w, w * flat, n))
    return out


def build_mesh(arm, mat):
    parts = []
    body = K.Head((0.0, 0.008, 0.108), a=0.058, b=0.084, c=0.062, taper=0.0, bumps=(((0, -0.75, 0.45), 0.010, 0.45),))
    bp = K.Part("Body", mat, lambda p: {"body": 1.0} if p.z < 0.165 else {"body": 0.5, "neck": 0.5})
    K.head_mesh(bp, body, n_lon=24, n_lat=14, rect=D.R_BODY, lon0=math.pi); parts.append(bp)
    head = K.Head(HEAD_C, a=0.061, b=0.062, c=0.059, taper=0.0, bumps=(((0.6, -0.6, -0.3), 0.005, 0.4), ((-0.6, -0.6, -0.3), 0.005, 0.4)))
    hp = K.Part("Head", mat, K.const("head"))
    K.head_mesh(hp, head, n_lon=24, n_lat=14, rect=D.R_HEAD, lon0=math.pi); parts.append(hp)
    bk = K.Part("Beak", mat, K.const("head"))
    K.loft(bk, bent(Vector((0, -0.092, 0.204)), Vector((0, -1, -0.10)).normalized(), 0.112, 0.022, 0.0125, 0.8), D.R_BEAK); parts.append(bk)
    bl = K.Part("BeakLow", mat, K.const("beak_low"))
    K.loft(bl, bent(Vector((0, -0.090, 0.195)), Vector((0, -1, -0.075)).normalized(), 0.100, 0.0125, 0.0095, 0.6), D.R_BEAK); parts.append(bl)

    face = K.Part("Face", mat, K.const("head"))
    eyes = []
    for side in (1, -1):
        f = P.Feature(head, (0.66 * side, -0.72, 0.14), 0.040, 0.045, 0.0015)
        P.disc_patch(face, f, D.R_EYE, rings=3, segs=14); eyes.append(f)

    def eye_key(fn):
        pts = list(face.verts)
        for f in eyes:
            for i, s, t in f.idx: pts[i] = f.place(*fn(s, t))
        return pts
    face.shape_keys = {"Blink": eye_key(lambda s, t: (s, -0.25 + 0.15 * (1 - s * s) + 0.07 * t)),
                       "Happy": eye_key(lambda s, t: (s * 1.05, -0.25 + 0.50 * max(0.0, 1 - s * s) ** 0.8 + 0.10 * t)),
                       "Wide": eye_key(lambda s, t: (s * 1.12, t * 1.14))}
    parts.append(face)

    for i in range(FEATHERS):
        cf = K.Part(f"Crest_{i}", mat, K.const(f"crest_{i}"))
        a, way, long = crest_base(i) - crest_way(i) * 0.010, crest_way(i), crest_long(i) + 0.010
        up = Vector((1, 0, 0)).cross(way).normalized()
        rings = [K.ring(a + way * long * t, up, Vector((1, 0, 0)), w, th, 8) for t, w, th in ((0, .003, .003), (.2, .0065, .0045), (.55, .0105, .0045), (.8, .0110, .0038), (.94, .0065, .0028), (1, .0008, .0008))]
        K.loft(cf, rings, R_CREST, cap_start=True, cap_end=True); parts.append(cf)
    for side in ("l", "r"):
        w = K.Part("Wing_" + side, mat, K.chain_weights(arm, [f"wing_{side}", f"wingtip_{side}"], 0.02))
        rings = [[c + (p - c) * 1.24 for p in r] for r in D.wing_rings(arm, side) for c in (sum(r, Vector()) / len(r),)]   # broad, round wings
        K.loft(w, rings, D.R_WING, cap_start=True, cap_end=True); parts.append(w)
    tl = K.Part("Tail", mat, K.chain_weights(arm, ["tail", "tail_tip"], 0.02))
    K.loft(tl, D.tail_rings(arm), D.R_TAIL, cap_start=True, cap_end=True); parts.append(tl)
    for side, sx in (("l", 1), ("r", -1)):
        lg = K.Part("Leg_" + side, mat, K.chain_weights(arm, [f"leg_{side}", f"foot_{side}"], 0.01))
        a, b = K.joint(arm, f"leg_{side}"), K.joint(arm, f"foot_{side}")
        K.loft(lg, K.capsule_rings(a, b, 0.0060, 0.0050, n=6, rings=3), D.R_GREY, cap_start=True, cap_end=True)
        for d in ((0.010, -0.030), (0.0, -0.034), (-0.010, -0.030), (0.0, 0.018)):
            K.loft(lg, K.capsule_rings(b + Vector((0, 0, -0.012)), b + Vector((sx * d[0], d[1], -0.016)), 0.004, 0.0028, n=5, rings=2), D.R_GREY, cap_start=True, cap_end=True)
        parts.append(lg)
    return parts, head


def paint(size=512):
    img = np.zeros((size, size, 3), np.float32); img[:] = WARM
    def dirs(U, V):
        lon, lat = math.pi + 2 * math.pi * U, -math.pi / 2 + math.pi * V
        return np.sin(lon) * np.cos(lat), -np.cos(lon) * np.cos(lat), np.sin(lat)
    full = lambda U, c: np.zeros(U.shape + (3,), np.float32) + c
    ys, xs, U, V = grid(size, size, D.R_BODY); dx, dy, dz = dirs(U, V)
    col = blend(full(U, WARM), PALE, soft(dz + 0.42 - 0.10 * np.clip(-dy, 0, 1), 0.16))
    back = soft(0.42 - dz - 0.55 * np.clip(dy, 0, 1) + 0.6 * np.abs(dx), 0.05) * (dy > -0.15)   # the lower back is barred too
    col = blend(col, np.where((np.sin(V * 46) > 0)[..., None], DARK, WHITE), back)
    img[ys, xs] = col * (0.95 + 0.07 * (0.5 + 0.5 * np.sin(U * 2 * math.pi * 18 + V * 30)))[..., None]
    ys, xs, U, V = grid(size, size, D.R_HEAD); dx, dy, dz = dirs(U, V)
    col = blend(full(U, WARM), srgb(0.93, 0.66, 0.43), 0.6 * soft(-dy - 0.2, 0.3))
    for side in (1, -1): col = blend(col, srgb(0.95, 0.45, 0.40), 0.45 * np.exp(-((dx - 0.66 * side) ** 2 + (dy + 0.58) ** 2 + (dz + 0.28) ** 2) / 0.012))
    img[ys, xs] = col
    ys, xs, U, V = grid(size, size, D.R_WING)
    bars = np.sin((V - 0.10) * 2 * math.pi * 4.2)   # broad bars across the wing: black, white, black ...
    col = np.where((bars > 0.12)[..., None], WHITE, full(U, DARK))
    col = blend(col, WARM, soft(V - 0.14, 0.04))
    img[ys, xs] = col
    ys, xs, U, V = grid(size, size, D.R_TAIL)
    img[ys, xs] = blend(full(U, DARK), WHITE, soft(np.abs(V - 0.60) - 0.09, 0.03))
    ys, xs, U, V = grid(size, size, R_CREST)   # warm, a white hem, the black tip
    img[ys, xs] = blend(blend(full(U, srgb(0.93, 0.60, 0.33)), WHITE, soft(0.66 - V, 0.03)), DARK, soft(0.76 - V, 0.02))
    ys, xs, U, V = grid(size, size, D.R_EYE); s, t = 2 * U - 1, 2 * V - 1; r = np.sqrt(s * s + t * t)
    col = blend(full(U, WHITE), srgb(0.30, 0.16, 0.08), soft(r - 0.78, 0.03))
    col = blend(col, srgb(0.52, 0.32, 0.16), 0.6 * soft(np.abs(np.sqrt(s * s + (t + 0.15) ** 2) - 0.48) - 0.12, 0.05) * (t < 0.0))
    col = blend(col, srgb(0.05, 0.03, 0.03), soft(np.sqrt(s * s + (t + 0.02) ** 2) - 0.46, 0.04))
    col = blend(col, srgb(0.05, 0.03, 0.03), soft(0.94 - r, 0.03))
    col = blend(col, WHITE, soft(np.sqrt((s + 0.28) ** 2 + (t - 0.30) ** 2) - 0.22, 0.03))
    img[ys, xs] = blend(col, WHITE, 0.9 * soft(np.sqrt((s - 0.26) ** 2 + (t + 0.30) ** 2) - 0.09, 0.03))
    ys, xs, U, V = grid(size, size, D.R_GREY); img[ys, xs] = srgb(0.36, 0.32, 0.32) * (0.9 + 0.15 * noise(U.shape, 6, 91)[..., None])
    ys, xs, U, V = grid(size, size, D.R_BEAK); img[ys, xs] = blend(full(U, srgb(0.50, 0.38, 0.33)), srgb(0.16, 0.14, 0.15), smoothstep_np(0.15, 0.6, V))
    return P.image_from_array("T_Hudhud", img, D.TEX)


OPEN = {f"crest_{i}": (112 - 21 * i, 0, 0) for i in range(FEATHERS)}
def crest(k): return {n: (a[0] * k, 0, 0) for n, a in OPEN.items()}


def clips(arm):
    c = D.clips(arm); M = A.mirror; perch = {"leg_l": (0, 0, 4), "foot_l": (0, 0, 0)}
    def key(name, frames, loc=None): c[name] = A.keyed_action(arm, name, frames, loc_bone="root", loc=loc)
    def at(f, k, **more): return f, M({**perch, **crest(k), **more})
    key("CrestOpen", [at(0, 0), at(7, 1.08, head=(-8, 0, 0)), at(12, 1), at(40, 1, head=(0, 14, 0)), at(52, 1), at(60, 0)])
    key("CrestStay", [at(0, 1), at(20, 0.94, head=(0, 0, 14), tail=(-10, 0, 0)), at(40, 1, head=(0, 10, -10)), at(60, 1)])
    dig = dict(body=(34, 0, 0), neck=(16, 0, 0), tail=(-24, 0, 0))   # the beak goes into the ground for food
    key("Peck", [at(0, 0), at(8, 0, **dig, head=(26, 0, 0)), at(12, 0, **dig, head=(40, 0, 0)), at(16, 0, **dig, head=(24, 0, 0)), at(20, 0, **dig, head=(40, 0, 0)), at(26, 0.4, **dig, head=(20, 8, 0)), at(38, 0)])
    def step(f, k): return f, M(perch) | {**crest(0), "leg_l": (26 * k, 0, 4), "leg_r": (-26 * k, 0, -4), "body": (6, 0, 0), "head": (-8 + 10 * abs(k), 0, 0), "tail": (4 * k, 0, 0)}
    key("Walk", [step(0, 1), step(6, 0), step(12, -1), step(18, 0), step(24, 1)])
    def glide(f, k): return f, M({"body": (50, 0, 0), "head": (-36, 0, 0), "neck": (-12, 0, 0), "leg_l": (70, 0, 0), "foot_l": (40, 0, 0), "wing_l": D.wing_q(90, -14 + 5 * k), "wingtip_l": (0, -8, 0), "tail": (22, 0, 0)})
    key("Glide", [glide(0, 0), glide(15, 1), glide(30, 0)])
    return c


D.paint = lambda name, size=512: paint(size)
D.build_mesh = build_mesh
POSES = (("Idle", 0), ("CrestOpen", 12), ("Fly", 4), ("Glide", 0))

if __name__ == "__main__":
    K.clear_scene(); arm = D.make_rig(); mat = K.material("Hudhud", image=paint(), rough=0.5)
    parts, head = build_mesh(arm, mat); objs = [K.build_object(p, arm) for p in parts]; print("TRIS", K.tri_count(objs), "OBJECTS", len(objs))
    cl = clips(arm); sc = bpy.context.scene
    if "render" in ARGS or "poses" in ARGS: K.setup_render()
    if "poses" in ARGS:
        sc.render.resolution_x = sc.render.resolution_y = 420; folder = os.path.join(K.BLENDER_OUT, "renders", "poses"); os.makedirs(folder, exist_ok=True)
        for k, (name, f) in enumerate(POSES):
            K.set_action(arm, cl[name], f); K.look_at(sc.camera, (0, 0.0, 0.17), 1.35, 52, 9, 50)
            sc.render.filepath = os.path.join(folder, f"hudhud_{k:02}_{name}_{f}.png"); bpy.ops.render.render(write_still=True)
        K.set_action(arm, cl["Idle"], 0)
    if "export" in ARGS:
        face = K.MESH_PREFIX + "Face"; objs = K.join_by_material(objs, keep=(face,))
        print("GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + ".glb"), arm, objs, list(cl.values())))
        ft = K.tri_count([o for o in objs if o.name == face])
        low = K.make_lod(objs, (1500 - ft) / max(1, K.tri_count(objs) - ft), keep=(face,))
        print("LOW", K.tri_count(low), "GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + "_low.glb"), arm, low, list(cl.values())))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.BLENDER_OUT, NAME + ".blend"))
