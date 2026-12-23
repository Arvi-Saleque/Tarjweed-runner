"""blender -b --python tools/blender/animals/build_animals.py -- [names|all] [export] [blend] [sheet=<png>] [poses=<png>]
Turns the downloaded animals (art_source/animals/downloads) into the game's: softer, rounder heads,
big eyes, wings that open, a skeleton and clips. The clips are written as pictures of bone matrices,
so that the phone's graphics chip moves the animals (scripts/world/animals.gd)."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
from mathutils import Vector as V, Matrix as M
import rig as K, species
from rig import Piece, Rig, turn, sin, keys, smooth, TAU

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); SRC = os.path.join(ROOT, "art_source", "animals", "downloads", "poly_pizza"); WORK = os.path.join(ROOT, "art_source", "animals", "work"); OUT = os.path.join(ROOT, "assets", "premium", "animals")
FPS = 15; C = M(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))); Ci = C.inverted()


def wings(w):
    """The flying gull's wings, laid flat and one unit long, fitted to another bird's shoulders."""
    p, _, _, new = K.load(os.path.join(SRC, "gull_flying.glb"), False); drop_new(new); K.fit(p); K.weld(p); p.v = [(y, -x, z) for x, y, z in p.v]; K.drop(p, lambda c: c.x < .085 or c.z < .20)
    h = V((.095, 0, 0)); a = [V(p.v[i]) for f in p.f for i in f]; h.z = min(q.z for q in a if q.x < .16) if any(q.x < .16 for q in a) else .29; tip = max(a, key=lambda q: q.x); ang = math.atan2(tip.z - h.z, tip.x - h.x); ym = sum(q.y for q in a if q.x < .2) / max(1, sum(q.x < .2 for q in a)); L = (tip - h).length; out = Piece()
    for x in (1, -1):
        q = Piece(); q.v = []
        for v in p.v: d = M.Rotation(ang, 3, 'Y') @ (V(v) - V((h.x, ym, h.z))); q.v.append(((w["at"][0] - .02 + d.x / L * w["span"]) * x, w["at"][1] + d.y / L * w["span"] * .95, w["at"][2] + d.z / L * w["span"] * .8))
        q.f = [f if x > 0 else f[::-1] for f in p.f]; q.uv = [[(0, 0)] * 3 for _ in p.f]
        for f in q.f: u = sum((abs(q.v[i][0]) - w["at"][0]) / w["span"] for i in f) / 3; q.col.append([tuple(w["colour"][k] + (w["tip"][k] - w["colour"][k]) * K.smooth(.45, .75, u) for k in range(3))] * 3)
        out.add(q)
    return out


def finish(s, low, top):
    """The model of one species in model units: piece, weights, picture."""
    p, picture, _, new = K.load(os.path.join(SRC, s["src"] + ".glb"), s.get("painted", False)); drop_new(new); K.fit(p); K.weld(p); R = s["rig"]
    if s.get("crop"): K.drop(p, s["crop"])
    if s.get("paint"): K.recolour(p, s["paint"])
    if s.get("tint"): K.recolour(p, lambda c, q: [a * b for a, b in zip(q, s["tint"])])
    if s.get("round"): K.rounder(p)
    if s.get("shape"): p.v = [tuple(s["shape"](V(q))) for q in p.v]
    if s.get("late"): K.corners(p, s["late"])
    if len(p.f) > top: p = thin(p, [(0, 0, 1)] * len(p.v), [[0] * 3 for _ in p.f], top / len(p.f))[0]
    w = R.weights(p.v, s.get("hard", 5)); hi = R.names.index("head") if "head" in R.names else -1; big = s.get("head", 1); thick = s.get("legs", 1); at = R.at.get("head"); legs = [i for i, n in enumerate(R.names) if n[:3] == "leg" or n[:2] in ("fl", "fr", "bl", "br")]
    for i, q in enumerate(p.v):
        a, b, k = w[i]; q = V(q); h = k * (a == hi) + (1 - k) * (b == hi); h = K.smooth(.15, .95, h)
        if h: q += (q - at) * (big - 1) * h
        for l, f in ((a, k), (b, 1 - k)):
            if l in legs and thick != 1: H, T = R.b[l][2], R.b[l][3]; d = T - H; o = H + d * ((q - H).dot(d) / d.length_squared); q += (q - o) * (thick - 1) * f
        p.v[i] = tuple(q)
    flag = [[0] * 3 for _ in p.f]
    if s.get("eye"):
        (x, y, z), r = s["eye"]; e = at + (V((x, y, z)) - at) * big; e = e if s.get("flat") else K.on_skin(p, e, r * big); R.eye = V((0, e.y, e.z)); q = K.eyes(e, r * big, s.get("eye_out", .72), ring=s.get("eye_ring"), low=low, iris=s.get("iris"), flat=s.get("flat", 1.0)); w += [(R.names.index("eyes"),) * 2 + (1,)] * len(q.v); flag += [[1] * 3 for _ in q.f]; p.add(q)
    if s.get("extra"):   # nose, whiskers, ears: they go with the head
        for bone, q in s["extra"](at, big): w += [(R.names.index(bone),) * 2 + (1,)] * len(q.v); flag += [[1] * 3 for _ in q.f]; p.add(q)
    if s.get("wing"):
        q = wings(s["wing"]); W = s["wing"]
        for v in q.v: n = "l" if v[0] > 0 else "r"; k = K.smooth(.36, .60, (abs(v[0]) - W["at"][0]) / W["span"]); w.append((R.names.index("wing_" + n), R.names.index("tip_" + n), 1 - k))
        flag += [[1] * 3 for _ in q.f]; p.add(q)
    return p, w, flag, picture


def drop_new(new):
    for o in new: bpy.data.objects.remove(o)


# -- the ones that are not birds or four-legged -----------------------------

def by_part(p):
    """Number of the loose part of each vertex."""
    g = list(range(len(p.v)))
    def top(i):
        while g[i] != i: g[i] = g[g[i]]; i = g[i]
        return i
    for a, b, c in p.f: g[top(a)] = top(b); g[top(b)] = top(c)
    return [top(i) for i in range(len(p.v))]


def fish(low):
    p, _, _, new = K.load(os.path.join(SRC, "fish_silver.glb"), False); drop_new(new); K.fit(p); K.weld(p); K.recolour(p, lambda c, q: (.96, .62, .30) if c.y > .55 or c.z < .12 or c.z > .47 else ((.90, .95, 1.0) if q[2] > .55 else (.40, .62, .70)))
    R = Rig([("body", None, (0, -.8, .3), (0, -.25, .3), .2), ("mid", "body", (0, -.15, .3), (0, .25, .3), .2), ("tail", "mid", (0, .38, .3), (0, .85, .3), .2)]); w = R.weights(p.v); e = K.eyes(K.on_skin(p, (.095, -.76, .335), .040), .040, .92, ring=(1, 1, 1), low=low); w += [(0, 0, 1)] * len(e.v); p.add(e)
    f = lambda k: lambda t: R.pose({"body": turn((0, -.2, .3), 0, 0, 7 * k * sin(t)), "mid": turn((0, -.15, .3), 0, 0, 14 * k * sin(t - .16)), "tail": turn((0, .38, .3), 0, 0, 26 * k * sin(t - .34))}); return p, w, [[0] * 3 for _ in p.f], None, R, {"swim": (15, f(1)), "leap": (8, f(1.4))}


def butterfly(low):
    p, _, _, new = K.load(os.path.join(SRC, "butterfly_blue.glb"), False); drop_new(new); K.fit(p); K.weld(p); K.recolour(p, lambda c, q: (1.0, 1.0, 1.0) if q[2] > .45 else (.20, .13, .13))
    R = Rig([("body", None, (0, 0, .03), (0, .1, .03), 0), ("wing_l", "body", (.02, 0, .03), (.3, 0, .03), 0), ("wing_r", "body", (-.02, 0, .03), (-.3, 0, .03), 0)]); part = by_part(p); cx = {}
    for i, g in enumerate(part): cx.setdefault(g, []).append(p.v[i][0])
    w = [((0,) * 2 if abs(np.mean(cx[g])) < .03 else ((1,) * 2 if np.mean(cx[g]) > 0 else (2,) * 2)) + (1,) for g in part]
    f = lambda a, b, up: lambda t: R.pose({"body": M.Translation((0, 0, -up * sin(t - .04))), "wing_l": turn((.02, 0, .03), 0, -(a + b * sin(t))), "wing_r": turn((-.02, 0, .03), 0, a + b * sin(t))}); return p, w, [[0] * 3 for _ in p.f], None, R, {"fly": (8, f(22, 55, .05)), "rest": (30, f(48, 34, 0))}


def crab(low):
    p, _, _, new = K.load(os.path.join(SRC, "crab.glb"), False); drop_new(new); K.fit(p); K.weld(p); K.recolour(p, lambda c, q: (.93, .48, .22) if q[0] > .6 else ((.80, .30, .16) if q[0] > .3 else q)); part = by_part(p); box = {}
    for i, g in enumerate(part): box.setdefault(g, []).append(p.v[i])
    mid = {g: np.mean(v, 0) for g, v in box.items()}; body = max(box, key=lambda g: np.prod(np.ptp(np.array(box[g]), 0) + .01) * (abs(mid[g][0]) < .05)); bones = [("body", None, (0, 0, .1), (0, .1, .1), 0), ("eyes", "body", (0, -.2, .2), (0, 0, 0), 0)]; of = {body: 0}; legs = sorted((g for g in box if g != body and len(box[g]) > 12), key=lambda g: (mid[g][0] > 0, mid[g][1]))
    for j, g in enumerate(legs): a = np.array(box[g]); q = a[(np.argmax if mid[g][1] < -.08 and len(a) >= max(len(box[k]) for k in legs) - 1 else np.argmin)(np.abs(a[:, 0]))]; of[g] = len(bones); bones.append((f"limb{j}", "body", tuple(q), tuple(mid[g]), 0))
    R = Rig(bones); R.eye = V((0, -.27, .20)); w = [(of.get(g, 0),) * 2 + (1,) for g in part]; e = K.eyes((.10, -.25, .235), .042, .35, ring=(1, 1, 1), low=low); w += [(1, 1, 1)] * len(e.v); p.add(e)
    for x in (1, -1): s = K.ball((.10 * x, -.235, .185), (.018, .018, .05), (.88, .28, .16), 5, 3); w += [(0, 0, 1)] * len(s.v); p.add(s)

    def go(step, claw, bob):
        def f(t):
            L = {"body": M.Translation((0, 0, bob * abs(sin(t)))), "eyes": turn(R.eye, size=(1, 1, max(.06, 1 - keys(t, (0, 0), (.6, 0), (.63, 1), (.68, 0), (1, 0)))))}
            for j, g in enumerate(legs):
                x = 1 if mid[g][0] > 0 else -1; front = mid[g][1] < -.08 and len(box[g]) >= max(len(box[k]) for k in legs) - 1
                L[f"limb{j}"] = turn(R.at[f"limb{j}"], -claw * (.5 + .5 * sin(t + (.2 if x > 0 else .7))) if front else 0, 0 if front else step * sin(2 * t + .5 * (j % 2)) * x, 0 if front else step * .5 * sin(2 * t + .25 + .5 * (j % 2)))
            return R.pose(L)
        return f
    return p, w, [[0] * 3 for _ in p.f], None, R, {"idle": (45, go(2, 10, .006)), "walk": (12, go(20, 6, .012)), "wave": (24, go(3, 48, .02))}


def cow(low, calf=False):
    """Quaternius' cow keeps its own skeleton and clips; the calf is the same cow with a bigger head, no horns."""
    p, _, arm, new = K.load(os.path.join(SRC, "cow.glb"), False); ob = [o for o in new if o.type == 'MESH' and not o.name.startswith('Icosphere')]; names = [b.name for b in arm.data.bones]; vg = []
    for o in ob:
        gn = [g.name for g in o.vertex_groups]
        for v in o.data.vertices: q = sorted(((g.weight, gn[g.group]) for g in v.groups if gn[g.group] in names), reverse=True)[:2] or [(1, "Torso2")]; vg.append((q + q)[:2] if len(q) == 1 else q)
    lo0 = {tuple(round(c, 3) for c in v): i for i, v in enumerate(p.v)}; N = K.fit(p); new_i = K.weld(p); wt = [None] * len(p.v)
    for i, j in enumerate(new_i): wt[j] = vg[i]
    used = sorted({n for q in wt for _, n in q}, key=names.index); idx = {n: i for i, n in enumerate(used)}; w = [(idx[a[1]], idx[b[1]], a[0] / (a[0] + b[0])) if a[1] != b[1] else (idx[a[1]], idx[a[1]], 1) for a, b in wt]
    coat = (.82, .58, .36) if calf else (.68, .42, .24); white = (.97, .93, .86); K.recolour(p, lambda c, q: (.30, .24, .20) if c.z < .10 else ((.96, .74, .68) if c.y < -.80 and c.z < .74 else (white if q[2] > .30 and c.z < .55 or (q[2] > .3 and c.y < -.6 and abs(c.x) < .075) or (abs(c.x) > .125 and c.z > .875 and c.y < -.5 and q[2] > .2) else coat)))
    H = N @ (arm.matrix_world @ arm.data.bones["Head"].head_local); neck = N @ (arm.matrix_world @ arm.data.bones["Neck2"].head_local); hb = {idx[n] for n in ("Head", "Neck3") if n in idx}
    if calf:
        K.drop(p, lambda c: abs(c.x) > .125 and c.z > .875 and c.y < -.5)
    K.drop(p, lambda c: abs(c.x) > .128 and .76 < c.z < (.90 if calf else .872) and -.655 < c.y < -.45)   # its small stiff ears make room for soft ones
    old = list(p.v); K.rounder(p); w = K.spread(old, w, p.v)
    for i, q in enumerate(p.v):   # a barrel, not a box: round ribs, a deep chest with a fold of skin, the hump of a country cow
        q = V(q); y = q.y
        if q.z > .42 and -.42 < y < .84 and names[0] and used[w[i][0]][:4] != "Tail":
            back = K.smooth(.42, .84, y); m = K.smooth(-.42, -.22, y); hub = .705 - .004 * back; rx = (1 - .38 * back ** 2) * .205 + .035 * math.exp(-((y - .22) / .30) ** 2); rz = (1 - .10 * back ** 2) * .235 - .012 * math.exp(-((y - .15) / .18) ** 2) + .030 * math.exp(-((y - .25) / .30) ** 2); d = V((q.x / rx, 0, (q.z - hub) / rz)); n = d.length
            if n > .55: t = V((q.x / n, 0, (q.z - hub) / n)); q = q.lerp(V((t.x, y, hub + t.z)), .72 * m * K.smooth(.55, .85, n))
        if q.z > .84: q.z += (.030 if calf else .085) * math.exp(-((y + .27) / .10) ** 2) * math.exp(-(q.x / .10) ** 2)
        if y < -.18 and q.z < .66 and abs(q.x) < .10: q.z -= (.02 if calf else .055) * math.exp(-((y + .40) / .13) ** 2) * (1 - (q.x / .10) ** 2)
        if used[w[i][0]][:4] == "Tail": q.z -= .040 * K.smooth(.78, .88, q.z); q.y -= .012
        a, b, k = w[i]; h = K.smooth(.1, .9, k * (a in hb) + (1 - k) * (b in hb)); q += (q - neck) * ((1.34 if calf else 1.12) - 1) * h; p.v[i] = tuple(q)
    if len(p.f) > (1300 if calf else 1500) * (.45 if low else 1): p, w, _ = thin(p, w, [[0] * 3 for _ in p.f], (1300 if calf else 1500) * (.45 if low else 1) / len(p.f))
    s = 1.34 if calf else 1.12; r = (.030 if calf else .028) * s; e = neck + (V((.118, -.72, .855)) - neck) * s; e = K.on_skin(p, e, r); g = lambda x, y, z: neck + (V((x, y, z)) - neck) * s; hd = (idx["Head"],) * 2 + (1,)
    for q in (K.eyes(e, r, .80, ring=(.35, .20, .12), low=low), *[K.ball(g(.026 * x, -.856, .728), V((.013, .008, .011)) * s, (.45, .24, .22), 5, 3) for x in (1, -1)], *[K.ear(g(.105 * x, -.585, .885), V((.17 * x, .03, -.045)) * s, .052 * s, coat, (.93, .68, .60)) for x in (1, -1)], K.ball(g(0, -.856, .682), V((.040, .010, .005)) * s, (.62, .38, .34), 6, 3)):
        w += [hd] * len(q.v); p.add(q)
    sc = bpy.context.scene; clips = {}; rest = {n: (N @ arm.matrix_world @ arm.data.bones[n].matrix_local) for n in used}
    for name, act, step in (("idle", "Idle", 1.6), ("look", "Idle_2", 1.6), ("eat", "Eating", 1.6), ("walk", "Walk", 1.6)):
        ac = bpy.data.actions[act]; arm.animation_data_create(); arm.animation_data.action = ac
        if hasattr(arm.animation_data, "action_slot") and ac.slots: arm.animation_data.action_slot = ac.slots[0]
        n = int(round(ac.frame_range[1] / step)); fr = []
        for i in range(n): t = ac.frame_range[1] * i / n; sc.frame_set(int(t), subframe=t % 1); bpy.context.view_layer.update(); a = arm.evaluated_get(bpy.context.evaluated_depsgraph_get()); fr.append({b: N @ a.matrix_world @ a.pose.bones[b].matrix @ rest[b].inverted() for b in used})
        tails = [b for b in ("Tail%d" % k for k in range(1, 8)) if b in used]
        for i, f in enumerate(fr):   # the author's tail hangs still: a lazy swing, and a flick at the flies now and then
            E = M(); t = i / n; flick = smooth(.52, .58, t) * (1 - smooth(.74, .84, t)) if name != "walk" else 0
            for k, b in enumerate(tails): at = f[b] @ rest[b].translation; E = E @ M(); E = turn(E @ at, 0, 5 * sin(t * (1 if name == "walk" else 2) - .07 * k) + 13 * flick * sin(6 * t - .09 * k)) @ E; f[b] = E @ f[b]
        clips[name] = (n, (lambda fr, n: lambda t: fr[int(round(t * n)) % n])(fr, n))
    R = Rig([(n, None, rest[n].translation[:], (0, 0, 0), 0) for n in used]); drop_new(new); return p, w, [[0] * 3 for _ in p.f], None, R, clips


SPECIAL = {"fish": (.42 / .6, fish), "butterfly": (.34, butterfly), "crab": (.44, crab), "cow": (1.55, cow), "calf": (.88, lambda low: cow(low, True))}
HOOF = {"cow": "FF.L", "calf": "FF.L"}


# -- out --------------------------------------------------------------------

def thin(p, w, flag, share):
    """The Low model: fewer triangles, the weights and paint of the nearest old corner."""
    me = bpy.data.meshes.new('t'); me.from_pydata(p.v, [], p.f); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); a = me.color_attributes.new('c', 'FLOAT_COLOR', 'CORNER'); u = me.uv_layers.new(name='u')
    for i, (c, q, g) in enumerate(zip(p.col, p.uv, flag)):
        for j in range(3): a.data[i * 3 + j].color = (*c[j], g[j]); u.data[i * 3 + j].uv = q[j]
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = share; e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles(); q = Piece(); q.v = [tuple(v.co) for v in e.vertices]; nw = K.spread(p.v, w, q.v); ca, ua = e.color_attributes['c'].data, e.uv_layers['u'].data; fl = []
    for l in e.loop_triangles: q.f.append(tuple(l.vertices)); q.col.append([tuple(ca[i].color[:3]) for i in l.loops]); q.uv.append([tuple(ua[i].uv) for i in l.loops]); fl.append([round(ca[i].color[3]) for i in l.loops])
    bpy.data.objects.remove(o); return q, nw, fl


def build_mesh(name, p, w, flag, size):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(c * size for c in v) for v in p.v], [], p.f); me.validate(); c = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); u = me.uv_layers.new(name='UVMap'); b = me.uv_layers.new(name='Bones')
    if len(me.polygons) != len(p.f): print("  note:", name, len(p.f) - len(me.polygons), "double faces")
    look = {tuple(sorted(f)): i for i, f in enumerate(p.f)}
    for q in me.polygons:
        i = look[tuple(sorted(q.vertices))]
        for l in q.loop_indices: v = me.loops[l].vertex_index; j = p.f[i].index(v); c.data[l].color = (*[min(1.0, x) for x in p.col[i][j]], flag[i][j]); u.data[l].uv = p.uv[i][j]; b.data[l].uv = (w[v][0] + 64 * w[v][1], 1 - w[v][2])
    me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(62)); me.color_attributes.active_color = c; o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def posed(p, w, g, names): return [tuple(((g[names[a]] @ V(v)) * k + (g[names[b]] @ V(v)) * (1 - k))) for v, (a, b, k) in zip(p.v, w)]


def make(name, low):
    top = int({"cow": 1500, "calf": 1300, "duckling": 440, "chick": 440, "sparrow": 700, "butterfly": 260, "fish": 480, "crab": 1300, "monkey": 1050, "cat": 950, "goat": 1100, "kid": 1000}.get(name, 850) * (.45 if low else 1))
    if name in SPECIAL: size, f = SPECIAL[name]; p, w, fl, pic, R, clips = f(low); s = dict(size=size, short=.84 if name == "calf" else None)
    else: s = A[name]; R = s["rig"]; p, w, fl, pic = finish(s, low, top); clips = s["clips"]; size = s["size"]
    k = s.get("short")
    if k: S = M.Diagonal((1, k, 1, 1)); Si = S.inverted(); p.v = [(x, y * k, z) for x, y, z in p.v]; clips = {c: (n, (lambda f: lambda t: {b: S @ g @ Si for b, g in f(t).items()})(f)) for c, (n, f) in clips.items()}
    if pic and s.get("light"): a = np.array(pic.pixels[:]).reshape(-1, 4); a[:, :3] = np.minimum(1, a[:, :3] ** s["light"][0] * s["light"][1:]); pic = pic.copy(); pic.pixels = a.ravel()
    if name in ("butterfly", "fish", "crab") and len(p.f) > top: p, w, fl = thin(p, w, fl, top / len(p.f))
    return p, w, fl, pic, R, clips, s


def export(name, low):
    p, w, fl, pic, R, clips, s = make(name, low); z = s["size"]; o = build_mesh(name + ("_low" if low else ""), p, w, fl, z); print("BUILT %-14s %5d tris %2d bones" % (o.name, len(p.f), len(R.names)), {k: c[0] for k, c in clips.items()}, flush=True); os.makedirs(OUT, exist_ok=True); os.makedirs(WORK, exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, o.name + ".glb"), export_format='GLB', use_selection=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)
    if low: return
    if pic: a = np.array(pic.pixels[:], dtype=np.float32).reshape(pic.size[1], pic.size[0], 4); n = 256; k = [np.arange(n + 1) * d // n for d in a.shape[:2]]; a = np.array([[a[k[0][i]:k[0][i + 1], k[1][j]:k[1][j + 1]].mean((0, 1)) for j in range(n)] for i in range(n)]); a[..., 3] = 1; img = bpy.data.images.new("out_" + name, n, n); img.pixels = a.astype(np.float32).ravel(); img.filepath_raw = os.path.join(OUT, f"T_{name}.png"); img.file_format = 'PNG'; img.save()
    rows, meta = [], {}; Z = M.Scale(z, 4); Zi = Z.inverted(); tip = next((n for n in ("leg_l", "fl2", HOOF.get(name)) if n in R.names), None); foot = None if tip is None else (R.at if name in HOOF else R.tail)[tip]
    for k, (n, f) in clips.items():
        fr = [f(i / n) for i in range(n)]; meta[k] = [len(rows), n]; rows += [[c for b in R.names for r in (C @ Z @ g[b] @ Zi @ Ci)[:3] for c in r] for g in fr]
        if k == "walk" and foot:   # metres a second the ground goes by under a standing foot
            q = [(g[tip] @ foot).y for g in fr]; meta[k].append(round(float((s.get("hop") or (max(q) - min(q)) / (.5 if tip == "leg_l" else .62)) * z * FPS / n), 3))
    np.array(rows, dtype='<f2').tofile(os.path.join(WORK, name + ".bin")); json.dump({"bones": len(R.names), "rows": len(rows), "fps": FPS, "clips": meta}, open(os.path.join(WORK, name + ".json"), "w"))


def blend(name):
    """An ordinary, editable Blender file: skin, bones and one action per clip."""
    bpy.ops.wm.read_factory_settings(use_empty=True); p, w, fl, pic, R, clips, s = make(name, False); sc = bpy.context.scene; sc.render.fps = FPS; o = build_mesh(name, p, w, fl, 1); o.data.materials.append(paint_mat(pic)); ad = bpy.data.armatures.new(name + "_rig"); a = bpy.data.objects.new(name + "_rig", ad); sc.collection.objects.link(a); bpy.context.view_layer.objects.active = a; bpy.ops.object.mode_set(mode='EDIT')
    for n, q, h, *_ in R.b:
        b = ad.edit_bones.new(n); b.head = h; b.tail = h + V((0, .06, 0)); b.roll = 0
        if q: b.parent = ad.edit_bones[q]
    bpy.ops.object.mode_set(mode='OBJECT'); o.parent = a; o.modifiers.new("Rig", 'ARMATURE').object = a; vg = [o.vertex_groups.new(name=n) for n in R.names]
    for i, (x, y, k) in enumerate(w):
        vg[x].add([i], k, 'ADD')
        if y != x and k < 1: vg[y].add([i], 1 - k, 'ADD')
    a.animation_data_create(); up = {b[0]: b[1] for b in R.b}; L = {n: ad.bones[n].matrix_local.copy() for n in R.names}
    for c, (n, f) in clips.items():
        ac = bpy.data.actions.new(f"{name}_{c}"); ac.use_fake_user = True; a.animation_data.action = ac
        for i in range(n + 1):
            g = f((i % n) / n)
            for b in R.names:
                pb = a.pose.bones[b]; pb.matrix_basis = ((g[up[b]] if up[b] else M()) @ L[b]).inverted() @ g[b] @ L[b]
                for ch in ("location", "rotation_quaternion", "scale"): pb.keyframe_insert(ch, frame=i + 1)
    a.scale = (s["size"],) * 3
    if pic: pic.pack()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, name + ".blend"), compress=True); print("BLEND", name, len(bpy.data.actions), "actions")


def paint_mat(pic):
    m = bpy.data.materials.new('p'); m.use_nodes = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = .9; a = t.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Col'; g = t.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 2.2; t.links.new(a.outputs[0], g.inputs[0]); out = g.outputs[0]
    if pic: i = t.nodes.new('ShaderNodeTexImage'); i.image = pic; u = t.nodes.new('ShaderNodeUVMap'); u.uv_map = 'UVMap'; t.links.new(u.outputs[0], i.inputs[0]); x = t.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; q = t.nodes.new('ShaderNodeMath'); q.operation = 'SUBTRACT'; q.inputs[0].default_value = 1; t.links.new(a.outputs[1], q.inputs[1]); t.links.new(q.outputs[0], x.inputs[0]); t.links.new(out, x.inputs[6]); t.links.new(i.outputs[0], x.inputs[7]); out = x.outputs[2]
    t.links.new(out, b.inputs['Base Color']); return m


def picture(path, cells, cols, view=.12):
    """cells: [(label, name, clip, frame 0..1, yaw)]"""
    sc = bpy.context.scene; done = {}; rows = (len(cells) + cols - 1) // cols
    for i, (label, name, clip, f, yaw) in enumerate(cells):
        if name not in done: done[name] = make(name, "low" in args)
        p, w, fl, pic, R, clips, s = done[name]; n, fn = clips[clip]; g = fn(int(f * n) / n); q = Piece(); q.v = posed(p, w, g, R.names); q.f, q.col, q.uv = p.f, p.col, p.uv; o = build_mesh(label, q, w, fl, 1)
        if len(o.data.materials) == 0: o.data.materials.append(done.setdefault(name + "*", paint_mat(pic)))
        o.rotation_euler = (0, 0, math.radians(yaw)); wide = any(c in clip for c in ("fly", "glide", "flap")); k = (.80 if wide else 1.0) * (1.55 if name in ("butterfly", "crab") else 1); o.scale = (k,) * 3; o.location = (i % cols * 1.75, 0, -(i // cols) * 1.35 + (.25 if name in ("butterfly", "fish") else 0))
        t = bpy.data.objects.new('t', bpy.data.curves.new('t', 'FONT')); t.data.body = label; t.data.size = .10; t.location = (i % cols * 1.75 - .8, -.7, -(i // cols) * 1.35 - .10); t.rotation_euler = (math.pi / 2, 0, 0); tm = bpy.data.materials.get('ink') or bpy.data.materials.new('ink'); tm.use_nodes = True; tm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.05, .09, .06, 1); t.data.materials.append(tm); sc.collection.objects.link(t)
    wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (.66, .80, .84, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .85; l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 3; l.data.color = (1, .95, .86); l.rotation_euler = (.75, .1, -.7); sc.collection.objects.link(l)
    W, H = cols * 1.75, rows * 1.35 + .1; c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; c.data.ortho_scale = max(W, H); c.data.clip_end = 200; c.location = ((cols - 1) * .875, -40, 1.12 - H / 2 + 40 * math.tan(view)); c.rotation_euler = (math.pi / 2 - view, 0, 0); sc.render.resolution_x = 1900; sc.render.resolution_y = int(1900 * H / W); sc.view_settings.view_transform = 'Standard'; sc.render.filepath = path; bpy.ops.render.render(write_still=True)


args = sys.argv[sys.argv.index("--") + 1:]; bpy.ops.wm.read_factory_settings(use_empty=True); A = species.ALL(); names = [a for a in args if a in A or a in SPECIAL] or list(A) + list(SPECIAL)
if "export" in args:
    for n in names: export(n, False); export(n, True)
if "blend" in args:
    for n in names: blend(n); A = species.ALL()
for a in args:
    if a.startswith("sheet="): picture(a[6:], [(n, n, {"butterfly": "rest", "fish": "swim"}.get(n, "idle"), 0, 35) for n in names], 6)
    if a.startswith("close="): picture(a[6:], [(f"{n} {y}", n, {"butterfly": "rest", "fish": "swim"}.get(n, "idle"), 0, y) for n in names for y in (0, 25, 60)], 3 if len(names) < 4 else 6, .12)
    if a.startswith("air="): picture(a[4:], [(f"{n} {c} {f}", n, c, f, y) for n in names for c, f in (("fly", 0), ("fly", .3), ("fly", .75), ("glide", 0)) for y in (60, 150)], 8, .35)
    if a.startswith("poses="):
        cells = []
        for n in names:
            cl = (A[n]["clips"] if n in A else make(n, False)[5]); cells += [(f"{n} {c} {f:.2f}", n, c, f, 62 if c not in ("fly", "flap", "glide", "crow") else 30) for c in cl for f in ((.0, .3, .55, .8) if c != "idle" else (0, .3))]
        picture(a[6:], cells, 8)
