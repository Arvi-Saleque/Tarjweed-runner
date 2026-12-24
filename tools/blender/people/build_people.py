"""blender -b --python tools/blender/people/build_people.py -- [names|all] [paint] [export] [rigs] [blend] [sheet=<png>] [turn=<png>] [moves=<png>:clip,clip] [low]
The village's people: clothes and faces (wear.py) on Quaternius' skeleton, moves (moves.py), tools in
their hands. Like the animals, their clips become pictures of bone matrices; all grown-ups share one,
all children another (scripts/world/people.gd)."""
import json, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "animals"), os.path.join(HERE, "..", "characters")]
import bpy
import numpy as np
from mathutils import Vector as V, Matrix as M
import rig as R, kidlib as K, kidparts as P, kidanim as A, build_boy as B, build_girl as G, outfits as O
import maktab_moves, moves, wear
from rig import Piece, smooth, ball

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); SRC = os.path.join(ROOT, "art_source", "people", "downloads", "poly_pizza"); WORK = os.path.join(ROOT, "art_source", "people", "work"); OUT = os.path.join(ROOT, "assets", "premium", "people"); SHEET = os.path.join(OUT, "T_People.png")
C = M(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))); Ci = C.inverted(); IDX = {n: i for i, n in enumerate(moves.NAMES)}


# -- the one picture everybody wears -----------------------------------------

def shrunk(img, w, h):
    a = np.array(img.pixels[:], np.float32).reshape(img.size[1], img.size[0], 4)[..., :3]; return a.reshape(h, a.shape[0] // h, w, a.shape[1] // w, 3).mean((1, 3))


def paint():
    os.makedirs(OUT, exist_ok=True); os.makedirs(WORK, exist_ok=True); B.TEX = G.TEX = O.TEX = WORK; big = np.ones((1024, 1024, 3), np.float32) * .9; size = lambda k: tuple(int(x * 1024) for x in wear.SHEET[k])
    trim = B.paint_trim("T_P_trim"); px = np.array(trim.pixels[:], np.float32).reshape(1024, 1024, 4)

    def put(rect, fn): ys, xs, U, Q = P.grid(1024, 1024, rect); px[ys, xs, :3] = fn(U, Q)
    put((0, 0, 1, .40), lambda U, Q: np.ones(U.shape + (3,), np.float32) * .9); put(wear.CROCHET, O._crochet); put(wear.GAMCHHA, lambda U, Q: O.plaid(U, Q, P.srgb(.80, .16, .13), P.srgb(.56, .07, .09), P.srgb(.96, .91, .82), 7, 53)); put(wear.COTTON, lambda U, Q: O.white_cotton(U, Q, 51))
    put(wear.CHECK, lambda U, Q: O.plaid(U, Q, P.srgb(.92, .93, .92), P.srgb(.60, .66, .72), P.srgb(.34, .42, .52), 8, 52)); put(wear.BORDER, lambda U, Q: O.white_cotton(U, Q, 57))
    parts = {"trim": None, "body": P.paint_body(WORK, "T_P_body"), "plain": B.paint_clothes("T_P_plain"), "print": G.paint_cloth("T_P_print"), "veil": G.paint_hijab("T_P_veil")}
    for k, img in parts.items():
        x, y, w, h = size(k); a = px[..., :3].reshape(h, 1024 // h, w, 1024 // w, 3).mean((1, 3)) if img is None else shrunk(img, w, h); big[y:y + h, x:x + w] = a
    out = bpy.data.images.new("T_People", 1024, 1024); out.pixels = np.concatenate([big, np.ones((1024, 1024, 1), np.float32)], 2).ravel(); out.filepath_raw = SHEET; out.file_format = 'PNG'; out.save(); print("PAINTED", SHEET)


# -- from the child's T-pose to a grown-up -----------------------------------

class Tailor:
    """Stretches what was sewn on the child: every bone carries its cloth along, longer and a little fuller."""
    def __init__(self, small, big, girth):
        self.c = {n: K.joint(small, n) for n in moves.BONES}; self.a = {n: K.joint(big, n) for n in moves.BONES} if big else self.c; c, a = self.c, self.a; self.s = {n: V((1, 1, 1)) for n in moves.BONES}
        if big:
            gx, gy, gl = girth; r = lambda p, q, i: (a[q] - a[p])[i] / (c[q] - c[p])[i]
            for n, q in (("pelvis", "spine_01"), ("spine_01", "spine_02"), ("spine_02", "spine_03"), ("spine_03", "neck_01")): self.s[n] = V((gx, gy, r(n, q, 2)))
            self.s["neck_01"] = V((1.22, 1.22, r("neck_01", "Head", 2)))
            for s in "lr": self.s["clavicle_" + s] = V((r("clavicle_" + s, "upperarm_" + s, 0), gy, 1.34)); self.s["upperarm_" + s] = V((r("upperarm_" + s, "lowerarm_" + s, 0), gl, gl)); self.s["lowerarm_" + s] = V((r("lowerarm_" + s, "hand_" + s, 0), gl, gl)); self.s["hand_" + s] = V((1.42, 1.22, 1.22)); self.s["thigh_" + s] = V((gl * 1.02, gl * 1.02, r("thigh_" + s, "calf_" + s, 2))); self.s["calf_" + s] = V((gl * 1.02, gl * 1.02, r("calf_" + s, "foot_" + s, 2))); self.s["foot_" + s] = V((1.24, 1.32, 1.26)); self.s["ball_" + s] = V((1.24, 1.32, 1.26))
        # A child's hand at rest, its fingers a little curled.
        if small.animation_data: small.animation_data.action = None
        for b in small.pose.bones: b.matrix_basis = M()
        for b, q in A.mirror(A.hand_pose(46)).items(): small.pose.bones[b].rotation_quaternion = A.local_q(small, b, A.q_world(q))
        bpy.context.view_layer.update(); self.finger = {b.name: b.matrix @ b.bone.matrix_local.inverted() for b in small.pose.bones if b.name[:5] in ("index", "middl", "ring_", "pinky", "thumb")}

    def fit(self, p, ws):
        """(new place, [(bone, share)]) of a point with its shares on the child's bones."""
        q = V((0, 0, 0)); out = {}; tot = sum(ws.values()) or 1
        for b, k in ws.items(): q += k / tot * ((self.finger[b] @ p) if b in self.finger else p)
        for b, k in ws.items():
            n = b if b in self.c else ("hand_" + b[-1] if b in self.finger or "leaf" in b and "ball" not in b else "ball_" + b[-1] if "ball" in b else "pelvis"); out[n] = out.get(n, 0) + k / tot
        r = V((0, 0, 0))
        for n, k in out.items(): d = q - self.c[n]; s = self.s[n]; r += k * (self.a[n] + V((d.x * s.x, d.y * s.y, d.z * s.z)))
        return r, sorted(out.items(), key=lambda x: -x[1])


def sew(parts, tailor, sitting=None):
    """Two pieces: what may lose triangles, and the face, which may not. Shares, flags go with them."""
    out = []; robe = next((p for p in parts if p.name in ("Panjabi", "Dress")), None) if sitting else None
    if sitting:   # the ring at the waist, and the hem
        parts = [p for p in parts if not p.name.startswith(maktab_moves.LEGS)]; hem = min(a.z for a in robe.verts); z = min((a.z for a in robe.verts), key=lambda z: abs(z - maktab_moves.WAIST)); ring = [tailor.fit(a, robe.vweights[i] if robe.vweights else robe.weights(a))[0] for i, a in enumerate(robe.verts) if abs(a.z - z) < .004]; waist = (max(abs(q.x) for q in ring), max(abs(q.y) for q in ring), sum(q.z for q in ring) / len(ring))
    for p in parts:
        region, tint = p.material; x, y, w, h = wear.SHEET[region]; q = Piece(); ws = []; face = p.name == "Face"; bone = {}
        if face:   # 64 squares an eye (and two lashes), then brows, then the mouth
            n = len(p.faces); lash = 2 if n > 160 else 0; e = 2 * (64 + lash)
            for i, f in enumerate(p.faces): [bone.__setitem__(a, "eyes" if i < e else "Head" if i < e + 12 else "mouth") for a in f]
        for i, a in enumerate(p.verts):
            r, s = tailor.fit(a, p.vweights[i] if p.vweights else p.weights(a))
            if sitting and p.name in ("Panjabi", "Dress", "HemBand") and a.z < maktab_moves.WAIST: r = maktab_moves.lap(sitting, r, a.z, hem, waist); s = [("pelvis", 1)]
            q.v.append(tuple(r)); s = s[:2]
            if face: s = [(bone[i], 1)]
            ws.append((IDX[s[0][0]], IDX[s[-1][0]], s[0][1] / sum(k for _, k in s)))
        for i, (f, uv) in enumerate(zip(p.faces, p.uvs)):
            if p.name == "Hood" and min(p.verts[a].z for a in f) > 1.10: uv = [(.5, .5)] * len(uv)   # the crown: plain cloth, not the edge of its picture
            t = tint; uv = [(x + u * w, y + v * h) for u, v in uv]
            if face and e <= i < e + 12 and getattr(p, "brow", None): t = p.brow; uv = [(.55, .35)] * len(uv)
            for k in range(1, len(f) - 1): q.f.append((f[0], f[k], f[k + 1])); q.uv.append([uv[0], uv[k], uv[k + 1]]); q.col.append([t] * 3)
        outward(q)
        if p.name in SHEETS: both_sides(q, ws)
        out.append((face, q, ws))
    return out


SHEETS = ("Gamchha", "Apron", "Sash", "CapBand", "Epaulette", "Mathal", "MathalUnder", "Wrap", "Beard")   # single layers of cloth, seen from both sides


def outward(p):
    """Every part faces away from its own middle line (only the outsides are drawn)."""
    if not p.f: return
    a = np.array(p.v); f = np.array(p.f); m = a.mean(0); c = a[f].mean(1); n = np.cross(a[f[:, 1]] - a[f[:, 0]], a[f[:, 2]] - a[f[:, 0]]); span = np.ptp(a, 0); d = c - m; d[:, int(np.argmax(span))] *= .15
    if (n * d).sum() < 0: p.f = [t[::-1] for t in p.f]; p.uv = [u[::-1] for u in p.uv]; p.col = [u[::-1] for u in p.col]


def both_sides(p, ws=None):
    k = len(p.v); n = len(p.f); p.v += list(p.v); p.f += [tuple(i + k for i in t[::-1]) for t in p.f[:n]]; p.uv += [u[::-1] for u in p.uv[:n]]; p.col += [u[::-1] for u in p.col[:n]]
    if ws is not None: ws += list(ws)
    return p


# -- what they hold ----------------------------------------------------------

def thing(name, height=None, axis=None, tint=None):
    """A downloaded tool: its longest side (or `axis`) stands on z, the middle of its foot at 0."""
    p, _, _, new = R.load(os.path.join(SRC, name + ".glb"), False); [bpy.data.objects.remove(o) for o in new]; a = np.array(p.v)
    if axis == "long":
        c = a.mean(0); d = np.linalg.svd(a - c, full_matrices=False)[2][0]; q = V(d).rotation_difference(V((0, 0, 1))).to_matrix(); a = np.array([tuple(q @ V(x - c)) for x in a])
    lo, hi = a.min(0), a.max(0); k = height / (hi[2] - lo[2]); a = (a - [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]]) * k; p.v = [tuple(x) for x in a]; R.weld(p, 1e-4)
    if tint: R.recolour(p, tint if callable(tint) else lambda c, q: tint)
    return p


def moved(p, m): p.v = [tuple(m @ V(q)) for q in p.v]; return p


def rod(a, b, r, colour, n=6):
    q = K.Part("rod", None); K.loft(q, K.capsule_rings(V(a), V(b), r, r, n=n, rings=2), cap_start=True, cap_end=True); p = Piece(); p.v = [tuple(x) for x in q.verts]
    for f in q.faces: [(p.f.append((f[0], f[k], f[k + 1])), p.col.append([colour] * 3), p.uv.append([(0, 0)] * 3)) for k in range(1, len(f) - 1)]
    return p


def tool(name, grown):
    T, Rz, Rx, Ry = M.Translation, lambda a: M.Rotation(math.radians(a), 4, 'Z'), lambda a: M.Rotation(math.radians(a), 4, 'X'), lambda a: M.Rotation(math.radians(a), 4, 'Y'); wood = (.62, .42, .25)
    if name == "sickle": return moved(thing("sickle", .40), T((0, 0, -.09)) @ Rz(90))
    if name == "oar":
        p = thing("paddle", 2.0, "long"); a = np.array(p.v); wide = lambda s: np.ptp(a[s][:, :2], 0).max(); up = wide(a[:, 2] > 1.6) > wide(a[:, 2] < .4); m = (T((0, 0, .62)) @ Rx(180)) if up else T((0, 0, -1.38)); return moved(R.recolour(p, lambda c, q: (.72, .50, .30) if (c.z > 1.5) == up else wood) or p, m)
    if name == "stick":
        p = thing("stick", .98, "long", (.46, .29, .17)); a = np.array(p.v); top = np.ptp(a[a[:, 2] > .85][:, :2], 0).max() > np.ptp(a[a[:, 2] < .12][:, :2], 0).max(); return moved(p, T((0, 0, -.92)) if top else T((0, 0, .06)) @ Rx(180))
    if name == "flag": return moved(thing("flag", .62, tint=lambda c, q: (.16, .56, .30) if q[0] > q[1] * 1.9 else wood), T((0, 0, -.08)) @ Rz(180))
    if name == "kettle": p = thing("kettle", .21, tint=lambda c, q: (.72, .75, .78) if q[2] > .4 else (.22, .20, .20)); a = np.array(p.v); x = a[:, 0].min(); return moved(p, Rz(-90) @ T((-x - .016, 0, -.095)))
    if name == "cup": p = thing("cup", .085, tint=lambda c, q: (.99, .97, .92)); p.add(moved(ball((0, 0, 0), (.032, .032, .006), (.62, .34, .16), 8, 3), T((0, 0, .078)))); return moved(p, T((0, -.045, -.02)))
    if name == "book":
        p = thing("book", .24 if grown else .20, tint=lambda c, q: (.13, .46, .34) if q[0] < .5 and q[2] < .3 else ((.95, .78, .36) if q[2] < .45 else (.96, .93, .85))); return moved(p, T((.075, -.030, -.06)) @ Rz(90))
    if name == "book_open": p = thing("book_open", .052, tint=lambda c, q: (.13, .46, .34) if q[1] < .32 else (.97, .94, .86)); return moved(p, T((.05, -.14, .02)) @ M(((0, 0, -1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    if name == "bag":
        q = K.Part("bag", None); K.loft(q, [K.ring(V((0, 0, z)), V((1, 0, 0)), V((0, 1, 0)), r, r * .8, 12) for z, r in ((-.21, .055), (-.20, .080), (-.13, .088), (-.07, .070), (-.03, .026), (.0, .022), (.03, .044))], cap_start=True); p = Piece(); p.v = [tuple(x) for x in q.verts]
        for f in q.faces: [(p.f.append((f[0], f[k], f[k + 1])), p.col.append([(.80, .64, .42)] * 3), p.uv.append([(0, 0)] * 3)) for k in range(1, len(f) - 1)]
        p.add(ball((0, 0, .0), (.030, .030, .010), (.72, .26, .20), 8, 3)); return p
    if name in ("fruit_basket", "back_basket"):
        p = thing("basket", 1, tint=lambda c, q: (.80, .60, .34) if q[2] < .75 else (.99, .99, .99)); R.drop(p, lambda c: c.z > .62); z = max(q[2] for q in p.v); w = max(q[0] for q in p.v); low = name == "fruit_basket"; k = (.17 / w, .17 / w, .13 / z) if low else (.155 / w, .135 / w, .36 / z); p.v = [(x * k[0], y * k[1], v * k[2]) for x, y, v in p.v]; p = R.thin(p, [(0, 0, 1)] * len(p.v), [[0] * 3 for _ in p.f], min(1, (420 if low else 380) / len(p.f)))[0]
        if low:
            for i, (x, y, c) in enumerate(((-.07, .03, (.96, .56, .14)), (.06, .06, (.96, .56, .14)), (0, -.07, (.95, .60, .18)), (.08, -.04, (.80, .20, .16)), (-.08, -.05, (.80, .20, .16)), (0, .02, (.62, .78, .28)))): p.add(ball((x, y, .135 + .012 * (i % 2)), .046, c, 8, 5))
            return moved(p, T((-.10, -.13, -.07)))
        for x, y in ((-.06, .02), (.06, .03), (0, -.04), (.02, .06)): p.add(ball((x, y, .35), (.075, .065, .045), (.36, .62, .20), 7, 4))
        return p
    if name == "net":
        p = Piece(); line = (.93, .94, .90); n = 14
        def strip(a, b, w): a, b = V(a), V(b); s = (b - a).cross(V((0, 0, 1))).normalized() * w; i = len(p.v); p.v += [tuple(q) for q in (a - s, b - s, b + s, a + s)]; p.f += [(i, i + 1, i + 2), (i, i + 2, i + 3)]; p.col += [[line] * 3] * 2; p.uv += [[(0, 0)] * 3] * 2
        h = lambda r: .20 * (1 - r) ** 1.5 + .02
        for i in range(n):
            a = 2 * math.pi * i / n; d = lambda r, a: (r * math.cos(a), r * math.sin(a), h(r))
            for r0, r1 in ((.02, .35), (.35, .68), (.68, 1)): strip(d(r0, a), d(r1, a), .010)
            for r in (.22, .42, .62, .81, 1): strip(d(r, a), d(r, a + 2 * math.pi / n), .009 if r < 1 else .020)
        return both_sides(p)
    if name == "balloon": p = rod((0, 0, -.05), (0, -.03, .52), .0035, (.95, .95, .95), 4); p.add(ball((0, -.03, .68), (.125, .125, .155), (.92, .26, .28), 12, 8)); p.add(ball((-.05, -.12, .74), (.022, .012, .034), (1, .82, .82), 6, 4)); return p


# -- one person ---------------------------------------------------------------

STATE = {}


def setup():
    """Both skeletons, once: the child's is also the tailor's dummy."""
    for grown in (True, False):
        arm, acts = moves.skeleton(grown); arm.name = "Grown" if grown else "Child"; STATE[grown] = (arm, acts)
    for grown in (True, False):
        arm, acts = STATE[grown]; h = wear.head_of("man" if grown else "child"); d = K.joint(arm, "Head") - K.joint(STATE[False][0], "Head"); e = h.point(V(P.EYE_DIR).normalized()).z + d.z; m = h.point(V(P.MOUTH_DIR).normalized()).z + d.z; STATE[grown] = moves.Mover(arm, acts, grown, e, m)
    STATE["clips"] = {}


def clips_of(grown):
    if grown not in STATE["clips"]: STATE["clips"][grown] = moves.clips(STATE[grown])
    return STATE["clips"][grown]


def make(who, low=False):
    d = wear.PEOPLE[who]; grown = d["face"] != "child"; small = STATE[False].arm; parts, head = wear.person(who, small); t = Tailor(small, STATE[True].arm if grown else None, d.get("girth")); for_ = sew(parts, t, STATE[grown] if d.get("sits") else None); [setattr(b, "rotation_quaternion", (1, 0, 0, 0)) for b in small.pose.bones]
    p, w, fl = Piece(), [], []
    for face in (False, True):
        q, ws = Piece(), []
        for f, a, b in for_:
            if f == face: q.add(a); ws += b
        top = 1200 if low else 3500
        if not face: print("  sewn", who, len(q.f))
        if not face and len(q.f) > top: q, ws, _ = R.thin(q, ws, [[0] * 3 for _ in q.f], top / len(q.f))
        p.add(q); w += ws; fl += [[0] * 3 for _ in q.f]
    for name, bone in d["hold"]:
        q = tool(name, grown)
        if low and len(q.f) > 160: q = R.thin(q, [(0, 0, 1)] * len(q.v), [[0] * 3 for _ in q.f], max(.4, 160 / len(q.f)))[0]
        if name == "back_basket":
            a = t.a["spine_03"]; moved(q, M.Translation((0, .245, a.z - .22)))
            for s in (1, -1):   # its straps over the shoulders
                pts = [(.075 * s, .20, a.z + .02), (.085 * s, .06, a.z + .165), (.088 * s, -.075, a.z + .13), (.095 * s, -.125, a.z + .02), (.115 * s, -.06, a.z - .10), (.12 * s, .10, a.z - .15)]
                for x, y in zip(pts, pts[1:]): q.add(rod(x, y, .011, (.74, .52, .28), 5))
        p.add(q); w += [(IDX[bone],) * 2 + (1,)] * len(q.v); fl += [[1] * 3 for _ in q.f]
    pic = bpy.data.images.get("T_People.png") or bpy.data.images.load(SHEET); return p, w, fl, pic, type("Rig", (), {"names": moves.NAMES}), clips_of(grown), dict(size=d["size"])


def export(who):
    for low in (False, True):
        p, w, fl, pic, rg, _, s = make(who, low); o = R.build_mesh(who + ("_low" if low else ""), p, w, fl, 1); print("BUILT %-20s %5d tris" % (o.name, len(p.f)), flush=True); os.makedirs(OUT, exist_ok=True)
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, o.name + ".glb"), export_format='GLB', use_selection=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)


def rigs():
    for grown in (True, False):
        rows, meta = [], {}; m = STATE[grown]; foot = m.at["ball_l"]
        for k, (n, f) in clips_of(grown).items():
            fr = [f(i / n) for i in range(n)]; meta[k] = [len(rows), n]; rows += [[c for b in moves.NAMES for r in (C @ g[b] @ Ci)[:3] for c in r] for g in fr]
            if "walk" in k or k in ("hand", "carry"): y = [(g["foot_l"] @ foot).y for g in fr]; meta[k].append(round(float((max(y) - min(y)) / .62 * moves.FPS / n), 3))
        name = "rig_grown" if grown else "rig_child"; os.makedirs(WORK, exist_ok=True); np.array(rows, dtype='<f2').tofile(os.path.join(WORK, name + ".bin")); json.dump({"bones": len(moves.NAMES), "rows": len(rows), "fps": moves.FPS, "clips": meta}, open(os.path.join(WORK, name + ".json"), "w")); print("RIG", name, len(rows), "rows", meta)


args = sys.argv[sys.argv.index("--") + 1:]; bpy.ops.wm.read_factory_settings(use_empty=True)
if "paint" in args or not os.path.exists(SHEET): paint(); bpy.ops.wm.read_factory_settings(use_empty=True)
setup(); names = [a for a in args if a in wear.PEOPLE] or list(wear.PEOPLE); mk = lambda n: make(n, "low" in args); clip = {"boatman": "row", "elder": "old", "imam": "read", "student_boy": "walk_book", "student_girl": "walk_book", "fisherman": "idle", "tea_worker": "pluck"}
if "export" in args: [export(n) for n in names]
if "rigs" in args: rigs()
for a in args:
    if a.startswith("sheet="): R.picture(a[6:], [(n, n, clip.get(n, "idle"), 0, 25) for n in names], min(8, len(names)), .06, mk, (.95, 1.95), 1)
    if a.startswith("turn="): R.picture(a[5:], [(f"{n} {y}", n, clip.get(n, "idle"), 0, y) for n in names for y in (0, 45, 90, 180)], 8, .06, mk, (.95, 1.95), 1)
    if a.startswith("moves="): f, _, cl = a[6:].rpartition(":"); R.picture(f, [(f"{c} {t}", n, c, t, 35) for n in names for c in cl.split(",") for t in (0, .2, .4, .6, .8)], 10, .06, mk, (1.25, 2.1), 1)
    if a.startswith("close="): f, _, cl = a[6:].rpartition(":"); R.picture(f, [(f"{c} {t} {y}", n, c, t, y) for n in names for c in cl.split(",") for t, y in ((0, 0), (.25, 40), (.5, 90), (.7, 180))], 4, .06, mk, (1.2, 1.35) if "maktab_imam" in names else (.85, .95), 1)
