"""The village workshop: walls with arches, roofs, domes, bamboo, and
downloaded CC0 pieces brought into the one shared look.

Every model is one mesh with one material: the strip atlas (atlas.py) times
the vertex colour, which carries the tint and the baked soft shadow (AO).
Blender axes: x right, y back, z up; the front of a building faces -y
(+z in Godot). Sizes in metres.
"""
import json, math, os, random
import bpy, bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import tessellate_polygon

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "premium", "village")
WORK = os.path.join(ROOT, "art_source", "village", "work")
PP = os.path.join(ROOT, "art_source", "village", "downloads", "poly_pizza")
MK = os.path.join(ROOT, "art_source", "village", "downloads", "medieval_megakit", "Medieval Village MegaKit[Standard]", "glTF")
ATLAS = json.load(open(os.path.join(HERE, "atlas.json")))

# tints (sRGB, times the strip)
WHITE = (1.0, 0.98, 0.94); CREAM = (0.98, 0.91, 0.76); BRICK = (1.0, 1.0, 1.0); MUD = (0.86, 0.66, 0.46); MUD_D = (0.70, 0.50, 0.34)
GREEN = (0.25, 0.64, 0.47); GREEN_L = (0.42, 0.78, 0.60); GOLD = (1.0, 0.78, 0.24)
WOOD = (0.80, 0.55, 0.33); WOOD_D = (0.52, 0.33, 0.20); BAMBOO = (0.95, 0.80, 0.44); BAMBOO_G = (0.70, 0.74, 0.36); THATCH = (1.0, 0.94, 0.80)
STONE = (0.80, 0.77, 0.72); GREY = (0.66, 0.66, 0.68); DARK = (0.17, 0.13, 0.12)
TIN = (0.90, 0.92, 0.95); TIN_BLUE = (0.45, 0.68, 0.84); TIN_RED = (0.86, 0.42, 0.33); TIN_GREEN = (0.45, 0.70, 0.52)
RED = (0.86, 0.22, 0.20); BLUE = (0.20, 0.48, 0.78); YELLOW = (0.98, 0.78, 0.24); LEAF = (0.36, 0.62, 0.24); PINK = (0.94, 0.42, 0.56)


def mul(c, k):
    return tuple(max(0.0, min(1.0, x * k)) for x in c)


def mix(a, b, t):
    return tuple(x * (1 - t) + y * t for x, y in zip(a, b))


class Model:
    def __init__(self, name, low=False):
        self.name, self.low = name, low
        self.v, self.f, self.uv, self.col, self.smooth = [], [], [], [], []
        self.stack = [Matrix.Identity(4)]
        self.hang = set()                                  # faces that stay upright on the turning wheel (vertex alpha 0)

    # -- placing groups --------------------------------------------------
    def push(self, loc=(0, 0, 0), rot=0.0, scale=1.0, rx=0.0, ry=0.0):
        m = Matrix.Translation(loc) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Rotation(rx, 4, 'X') @ Matrix.Rotation(ry, 4, 'Y')
        s = scale if isinstance(scale, (tuple, list)) else (scale,) * 3
        self.stack.append(self.stack[-1] @ m @ Matrix.Diagonal((*s, 1.0)))
        return self

    def pop(self):
        self.stack.pop()

    # -- raw face: points, uv (u repeats, v 0..1 inside the strip) --------
    def face(self, pts, uvs, strip, tint, smooth=False):
        m = self.stack[-1]; base = len(self.v)
        pts = [m @ Vector(p) for p in pts]
        if m.determinant() < 0:
            pts, uvs = pts[::-1], uvs[::-1]
        self.v += pts; self.f.append(tuple(range(base, base + len(pts))))
        lo, hi = ATLAS[strip]
        self.uv.append([(u, lo + (hi - lo) * max(0.0, min(1.0, v))) for u, v in uvs])
        self.col.append(tint if isinstance(tint[0], (tuple, list)) else [tint] * len(pts)); self.smooth.append(smooth)

    # -- a flat panel with holes; v_m = metres one strip covers upwards ---
    def panel(self, origin, ux, uy, outer, holes, strip, tint, u_m=3.0, v_m=None, grad=None):
        """outer/holes: 2D loops in the (ux, uy) frame. grad: (tint at bottom, tint at top)."""
        origin, ux, uy = Vector(origin), Vector(ux).normalized(), Vector(uy).normalized()
        n = ux.cross(uy); loops = [[Vector((p[0], p[1], 0)) for p in l] for l in [outer] + list(holes)]
        flat = [p for l in loops for p in l]; bm = bmesh.new(); bv = [bm.verts.new(p) for p in flat]
        for t in tessellate_polygon(loops):
            a, b, c = (flat[i] for i in t)
            if (b - a).cross(c - a).length < 1e-9: continue
            if (b - a).cross(c - a).z < 0: t = t[::-1]
            try: bm.faces.new([bv[i] for i in t])
            except ValueError: pass
        y0, y1 = min(p.y for p in loops[0]), max(p.y for p in loops[0])
        if v_m:
            k = math.floor(y0 / v_m) + 1
            while k * v_m < y1 - 1e-4:
                bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, k * v_m, 0), plane_no=(0, 1, 0)); k += 1
        bmesh.ops.dissolve_limit(bm, angle_limit=0.001, verts=bm.verts[:], edges=[e for e in bm.edges if not v_m or not all(abs(v.co.y / v_m - round(v.co.y / v_m)) < 1e-4 for v in e.verts)])
        for f in bm.faces:
            row = math.floor(f.calc_center_median().y / v_m) * v_m if v_m else y0
            h = v_m if v_m else max(1e-6, y1 - y0)
            vs = [l.vert.co for l in f.loops]
            if f.normal.z < 0: vs = vs[::-1]
            cols = [mix(grad[0], grad[1], (p.y - y0) / max(1e-6, y1 - y0)) for p in vs] if grad else tint
            self.face([origin + ux * p.x + uy * p.y for p in vs], [(p.x / u_m, (p.y - row) / h) for p in vs], strip, cols)
        bm.free(); return n

    # -- a wall of some thickness from a to b, openings cut through -------
    def wall(self, a, b, z0, z1, thick, strip, tint, holes=(), u_m=3.0, v_m=None, reveal=None, inside=None, top=True, grad=None):
        """The outside is on the right of a->b (so a front wall runs left to right). holes: 2D loops (along, up)."""
        a, b = Vector((*a, 0)), Vector((*b, 0)); d = (b - a); L = d.length; d.normalize(); up = Vector((0, 0, 1)); out = d.cross(up)
        outer = [(0, z0), (L, z0), (L, z1), (0, z1)]; back = -out * thick
        self.panel(a, d, up, outer, holes, strip, tint, u_m, v_m, grad)
        mir = lambda l: [(L - x, z) for x, z in l][::-1]
        self.panel(b + back, -d, up, mir(outer), [mir(h) for h in holes], "plaster" if inside else strip, inside or tint, u_m, None if inside else v_m)
        rt = reveal or mul(CREAM, 0.96)
        for h in holes:
            h = h if area(h) < 0 else h[::-1]
            for p, q in zip(h, h[1:] + h[:1]):
                P, Q = a + d * p[0] + up * p[1], a + d * q[0] + up * q[1]
                self.face([P, Q, Q + back, P + back], [(0, 0), (0.1, 0), (0.1, 1), (0, 1)], "plaster", rt)
        ends = [(a, a + back, z0, z1), (b + back, b, z0, z1)]
        for p, q, lo, hi in ends:
            self.face([q + up * lo, p + up * lo, p + up * hi, q + up * hi], [(0, 0), (thick / u_m, 0), (thick / u_m, 1), (0, 1)], "plaster" if strip == "brick" else strip, rt if strip == "brick" else tint)
        if top:
            self.face([a + up * z1, b + up * z1, b + back + up * z1, a + back + up * z1], [(0, 0), (L / u_m, 0), (L / u_m, 1), (0, 1)], "plaster", rt)

    # -- a moulding that follows an opening -------------------------------
    def frame(self, a, b, loop, width, depth, tint, strip="plaster", closed=False):
        a, b = Vector((*a, 0)), Vector((*b, 0)); d = (b - a).normalized(); up = Vector((0, 0, 1)); out = d.cross(up)
        n = len(loop); ring = []
        for i, p in enumerate(loop):
            q0 = Vector(loop[(i - 1) % n] if closed or i else loop[i]); q1 = Vector(loop[(i + 1) % n] if closed or i < n - 1 else loop[i])
            t = (q1 - q0).normalized(); nn = Vector((-t.y, t.x)); ring.append((Vector(p), Vector(p) + nn * width))
        P = lambda v, k: a + d * v.x + up * v.y + out * k
        rng = range(n if closed else n - 1); s = 0.0
        for i in rng:
            (i0, o0), (i1, o1) = ring[i], ring[(i + 1) % n]; e = s + (i1 - i0).length
            quad = [((i0, depth), (i1, depth), (o1, depth), (o0, depth)), ((i0, 0), (i1, 0), (i1, depth), (i0, depth)), ((o0, depth), (o1, depth), (o1, 0), (o0, 0))]
            for q in quad:
                pts = [P(*x) for x in q]; nn = (pts[1] - pts[0]).cross(pts[3] - pts[0]); 
                uv = [(s / 3, 0), (e / 3, 0), (e / 3, 1), (s / 3, 1)]
                if q is quad[0] and nn.dot(out) < 0: pts, uv = pts[::-1], uv[::-1]
                if q is not quad[0]:
                    c = sum(pts, Vector()) / 4; mid = P((i0 + o0 + i1 + o1) / 4, depth / 2)
                    if nn.dot(c - mid) < 0: pts, uv = pts[::-1], uv[::-1]
                self.face(pts, uv, strip, tint)
            s = e

    # -- boxes ------------------------------------------------------------
    def box(self, c, size, strip="plaster", tint=WHITE, bevel=0.0, rot=0.0, u_m=2.0, along=None, tilt=(0, 0), skip=""):
        """Grain runs along the longest side (or `along`='x','y','z'). skip: faces to leave out, e.g. 'bottom'."""
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
        if "bottom" in skip: bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.z < -0.9], context='FACES')
        if bevel and not self.low:
            bmesh.ops.bevel(bm, geom=[e for e in bm.edges if len(e.link_faces) == 2], offset=bevel, segments=1, profile=0.5, affect='EDGES')
        ax = "xyz".index(along) if along else max(range(3), key=lambda i: size[i])
        M = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Rotation(tilt[0], 4, 'X') @ Matrix.Rotation(tilt[1], 4, 'Y')
        for f in bm.faces:
            n = f.normal; k = max(range(3), key=lambda i: abs(n[i])); u = ax if ax != k else [i for i in range(3) if i != k][0]
            w = [i for i in range(3) if i not in (k, u)][0]; ps = [v.co for v in f.verts]
            self.face([M @ p for p in ps], [(p[u] / u_m, p[w] / size[w] + 0.5) for p in ps], strip, tint)
        bm.free()

    # -- poles, bamboo, beams between two points --------------------------
    def pole(self, p0, p1, r0, r1=None, strip="wood", tint=WOOD, n=8, u_m=2.0, caps=True, bend=0.0, segs=1):
        r1 = r0 if r1 is None else r1; n = max(5, n - 3) if self.low else n; p0, p1 = Vector(p0), Vector(p1); d = p1 - p0; L = d.length; d.normalize()
        side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized(); up = side.cross(d); rings = []
        for s in range(segs + 1):
            f = s / segs; c = p0.lerp(p1, f) + Vector((0, 0, 1)) * bend * 4 * f * (1 - f); r = r0 + (r1 - r0) * f
            rings.append([c + side * math.cos(t) * r + up * math.sin(t) * r for t in (2 * math.pi * i / n for i in range(n))])
        w = lambda i: 0.5 - 0.5 * math.cos(2 * math.pi * i / n)
        for s in range(segs):
            u0, u1 = L * s / segs / u_m, L * (s + 1) / segs / u_m
            for i in range(n):
                j = (i + 1) % n
                self.face([rings[s][i], rings[s + 1][i], rings[s + 1][j], rings[s][j]], [(u0, w(i)), (u1, w(i)), (u1, w(i + 1)), (u0, w(i + 1))], strip, tint, True)
        if caps:
            for ring in (rings[0], rings[-1][::-1]):
                self.face(ring, [(0.02 * math.cos(i), 0.5 + 0.1 * math.sin(i)) for i in range(n)], "white", mul(tint, 0.92))

    # -- turned shapes: domes, columns, pots ------------------------------
    def lathe(self, c, profile, n=16, strip="plaster", tint=WHITE, ribs=0.0, u_rep=2.0, squash=1.0, blend=False):
        """profile: [(radius, height)]. ribs: every other slice a little darker."""
        n = max(6, int(n * 0.6) // 2 * 2) if self.low else n; c = Vector(c); hs = [p[1] for p in profile]; z0, z1 = min(hs), max(hs)
        P = lambda i, k: c + Vector((profile[k][0] * math.cos(2 * math.pi * i / n), profile[k][0] * squash * math.sin(2 * math.pi * i / n), profile[k][1]))
        for k in range(len(profile) - 1):
            for i in range(n):
                t0, t1 = (tint[k], tint[min(k + 1, len(tint) - 1)] if blend else tint[k]) if isinstance(tint, list) else (tint, tint)
                if ribs and i % 2: t0, t1 = mul(t0, 1 - ribs), mul(t1, 1 - ribs)
                t = [t0, t0, t1, t1]
                va, vb = (profile[k][1] - z0) / max(1e-6, z1 - z0), (profile[k + 1][1] - z0) / max(1e-6, z1 - z0); u0, u1 = i / n * u_rep, (i + 1) / n * u_rep
                pts = [P(i, k), P(i + 1, k), P(i + 1, k + 1), P(i, k + 1)]; uv = [(u0, va), (u1, va), (u1, vb), (u0, vb)]
                if profile[k][0] < 1e-5: pts, uv, t = [pts[0], pts[2], pts[3]], [uv[0], uv[2], uv[3]], [t0, t1, t1]
                elif profile[k + 1][0] < 1e-5: pts, uv, t = pts[:3], uv[:3], [t0, t0, t1]
                self.face(pts, uv, strip, t, True)

    # -- roofs ------------------------------------------------------------
    def slope(self, a, b, c, d, strip, tint, thick=0.05, u_m=3.0, segs=1, under=None, sag=0.0):
        """A roof sheet: a-b along the eave (left to right seen from outside), d-c along the ridge."""
        a, b, c, d = (Vector(p) for p in (a, b, c, d)); n = (b - a).cross(d - a).normalized(); L = (b - a).length; segs = 1 if self.low and not sag else segs
        top = lambda f, g: (a.lerp(b, f)).lerp(d.lerp(c, f), g) + Vector((0, 0, -sag * 4 * f * (1 - f) * (0.4 + 0.6 * g)))
        off = -n * thick; u = lambda f, g: (a.lerp(b, f).lerp(d.lerp(c, f), g) - a).dot((b - a).normalized()) / u_m; ut = under or mul(tint, 0.62)
        for s in range(segs):
            f0, f1 = s / segs, (s + 1) / segs; q = [top(f0, 0), top(f1, 0), top(f1, 1), top(f0, 1)]; uv = [(u(f0, 0), 0), (u(f1, 0), 0), (u(f1, 1), 1), (u(f0, 1), 1)]
            if (q[2] - q[3]).length < 1e-4: q, uv = q[:3], uv[:3]
            self.face(q, uv, strip, tint, sag > 0)
            self.face([p + off for p in q][::-1], [(x * 0.3, y) for x, y in uv][::-1], "wood" if strip != "thatch" else strip, ut)
            self.face([q[0] + off, q[1] + off, q[1], q[0]], [(uv[0][0], 0), (uv[1][0], 0), (uv[1][0], 0.06), (uv[0][0], 0.06)], strip, mul(tint, 0.80))
        for f, flip in ((0.0, False), (1.0, True)):
            q = [top(f, 0), top(f, 1), top(f, 1) + off, top(f, 0) + off]
            self.face(q[::-1] if flip else q, [(0, 0), (0.5, 0), (0.5, 0.1), (0, 0.1)], strip, mul(tint, 0.82))

    def gable(self, cx, cy, w, d, z0, z1, strip, tint, thick=0.05, sag=0.0, segs=1, ridge=None, u_m=3.0, shift=0.0):
        """Ridge along x. w, d include the overhang."""
        x0, x1, y0, y1, ym = cx - w / 2, cx + w / 2, cy - d / 2, cy + d / 2, cy + shift
        self.slope((x0, y0, z0), (x1, y0, z0), (x1, ym, z1), (x0, ym, z1), strip, tint, thick, u_m, segs, sag=sag)
        self.slope((x1, y1, z0), (x0, y1, z0), (x0, ym, z1), (x1, ym, z1), strip, tint, thick, u_m, segs, sag=sag)
        if ridge:
            self.pole((x0 - 0.03, ym, z1), (x1 + 0.03, ym, z1), ridge, ridge, strip="white" if strip != "thatch" else "thatch", tint=mul(tint, 0.9), n=8, bend=-sag * 1.02 if sag else 0.0, segs=max(1, segs))

    def hip(self, cx, cy, w, d, z0, z1, ridge_len, strip, tint, thick=0.05, u_m=3.0, ridge=0.07, segs=1, ridge_tint=None):
        x0, x1, y0, y1, r = cx - w / 2, cx + w / 2, cy - d / 2, cy + d / 2, ridge_len / 2
        A, B, C, D, R0, R1 = (x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (cx - r, cy, z1), (cx + r, cy, z1)
        self.slope(A, B, R1, R0, strip, tint, thick, u_m, segs); self.slope(C, D, R0, R1, strip, tint, thick, u_m, segs)
        self.slope(B, C, R1, R1, strip, tint, thick, u_m, segs); self.slope(D, A, R0, R0, strip, tint, thick, u_m, segs)
        s = "thatch" if strip == "thatch" else "white"; t = ridge_tint or mul(tint, 0.92)
        if ridge:
            for p, q in ((A, R0), (D, R0), (B, R1), (C, R1), (R0, R1)):
                if (Vector(p) - Vector(q)).length > 0.05: self.pole(p, q, ridge * 0.8, ridge, strip=s, tint=t, n=6)

    # -- a downloaded CC0 piece, repainted with our strips ----------------
    def piece(self, path, remap, loc=(0, 0, 0), size=None, rot=0.0, ratio=1.0, keep=None, axis=None, rx=0.0, u_m=2.0, smooth=False):
        """remap: {part of a material name: (strip, tint)}; '' = the rest. size: length of the longest side after scaling (or a 3-tuple)."""
        before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path); new = [o for o in bpy.data.objects if o not in before]
        bm = bmesh.new(); names = []
        for o in new:
            if o.type != 'MESH' or (keep and not keep(o)): continue
            me = o.data.copy(); me.transform(o.matrix_world); slot = [m.name if m else "" for m in me.materials] or [""]; k = len(names); names += slot
            for p in me.polygons: p.material_index = min(p.material_index, len(slot) - 1)
            t = bmesh.new(); t.from_mesh(me); 
            for f in t.faces: f.material_index += k
            tm = bpy.data.meshes.new("t"); t.to_mesh(tm); t.free(); bm.from_mesh(tm); bpy.data.meshes.remove(tm)
        for o in new: bpy.data.objects.remove(o, do_unlink=True)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
        bmesh.ops.dissolve_limit(bm, angle_limit=0.02, verts=bm.verts[:], edges=bm.edges[:], delimit={'MATERIAL'})
        if self.low: ratio *= 0.5
        if ratio < 1.0:
            me = bpy.data.meshes.new("d"); bm.to_mesh(me); ob = bpy.data.objects.new("d", me); bpy.context.scene.collection.objects.link(ob)
            md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = ratio; ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); bm.free(); bm = bmesh.new(); bm.from_mesh(ev.to_mesh()); bpy.data.objects.remove(ob, do_unlink=True)
        co = [v.co for v in bm.verts]; lo = Vector(map(min, zip(*co))); hi = Vector(map(max, zip(*co))); ext = hi - lo
        sc = Vector(size[i] / max(1e-6, ext[i]) for i in range(3)) if isinstance(size, (tuple, list)) else Vector((1, 1, 1)) * ((size / max(ext)) if size else 1.0)
        base = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)); M = Matrix.Translation(loc) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Rotation(rx, 4, 'X')
        for v in bm.verts: v.co = Vector(((v.co[i] - base[i]) * sc[i] for i in range(3)))
        bm.normal_update(); seen = set()
        for f0 in bm.faces:                                   # each loose part: grain along its longest side
            if f0 in seen: continue
            part, todo = [], [f0]; seen.add(f0)
            while todo:
                f = todo.pop(); part.append(f)
                for e in f.edges:
                    for g in e.link_faces:
                        if g not in seen and g.material_index == f.material_index: seen.add(g); todo.append(g)
            pc = [v.co for f in part for v in f.verts]; pl = Vector(map(min, zip(*pc))); ph = Vector(map(max, zip(*pc))); pe = ph - pl; order = sorted(range(3), key=lambda i: -pe[i])
            if axis is not None: order = [axis] + [i for i in order if i != axis]
            nm = names[part[0].material_index]; key = next((k for k in remap if k and k.lower() in nm.lower()), ""); look = remap.get(key)
            if look is None: continue
            strip, tint = look
            for f in part:
                k = max(range(3), key=lambda i: abs(f.normal[i])); u = next(i for i in order if i != k); w = next(i for i in range(3) if i not in (k, u)); ps = [v.co for v in f.verts]
                self.face([M @ p for p in ps], [((p[u] - pl[u]) / u_m, (p[w] - pl[w]) / max(1e-6, pe[w])) for p in ps], strip, tint, smooth)
        bm.free()

    # -- finish -----------------------------------------------------------
    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def bake(self, rays=28, reach=0.95, strength=0.52, ground=True):
        """Soft shadow in the corners, into the vertex colours."""
        verts = list(self.v); faces = list(self.f)
        if ground:
            b = len(verts); verts += [Vector((-60, -60, -0.01)), Vector((60, -60, -0.01)), Vector((60, 60, -0.01)), Vector((-60, 60, -0.01))]; faces.append((b, b + 1, b + 2, b + 3))
        tree = BVHTree.FromPolygons(verts, faces); rnd = random.Random(4); dirs = []
        for i in range(rays):
            z = math.sqrt((i + 0.5) / rays); t = i * 2.39996; r = math.sqrt(1 - z * z); dirs.append(Vector((r * math.cos(t), r * math.sin(t), z)))
        shade, share = [], {}
        for k, f in enumerate(self.f):
            pts = [self.v[i] for i in f]; n = Vector(); shade.append([])
            for a, b in zip(pts, pts[1:] + pts[:1]): n += a.cross(b)
            if n.length < 1e-12: continue
            n.normalize(); c = sum(pts, Vector()) / len(pts); q = n.to_track_quat('Z', 'Y')
            for p in pts:
                e = c - p; o = p + e * min(0.30, 0.22 / max(0.01, e.length)) + n * 0.012; hit = 0.0   # a big wall is not dark because its corner is
                for d in dirs:
                    h = tree.ray_cast(o, q @ d, reach)
                    if h[0] is not None: hit += 1.0 - h[3] / reach * 0.7
                key = tuple(round(x, 2) for x in (*p, *n)); s = share.setdefault(key, [0.0, 0]); s[0] += 1.0 - strength * min(1.0, hit / rays * 1.25); s[1] += 1; shade[k].append(key)
        for k, keys in enumerate(shade):                      # one shade where flat pieces meet
            if keys: self.col[k] = [tuple(x * w for x, w in zip(col, ((share[q][0] / share[q][1]) ** 0.92, share[q][0] / share[q][1], (share[q][0] / share[q][1]) ** 1.06))) for col, q in zip(self.col[k], keys)]

    def build(self, sharp=38):
        seen = set()                                       # the back of a thin cloth: a hair behind its front, or welding eats it
        for f in self.f:
            k = frozenset(tuple(round(x, 3) for x in self.v[i]) for i in f)
            if k in seen:
                n = (self.v[f[1]] - self.v[f[0]]).cross(self.v[f[-1]] - self.v[f[0]]).normalized() * 0.004
                for i in f: self.v[i] = self.v[i] + n
            seen.add(k)
        me = bpy.data.meshes.new(self.name); me.from_pydata([tuple(v) for v in self.v], [], self.f)
        uv = me.uv_layers.new(name="UVMap"); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER'); i = 0
        for k, (p, us, cs, sm) in enumerate(zip(me.polygons, self.uv, self.col, self.smooth)):
            p.use_smooth = sm
            for u, c in zip(us, cs): uv.data[i].uv = u; ca.data[i].color = (*c, 0.0 if k in self.hang else 1.0); i += 1
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-5)
        bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free(); me.set_sharp_from_angle(angle=math.radians(sharp))
        ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob); me.materials.append(material()); return ob


PX = {"brick": 192, "plaster": 96, "tin": 112, "thatch": 112, "tiles": 104, "wood": 80, "darkwood": 48, "stone": 56, "bamboo": 48, "books": 56, "lattice": 64, "border": 40, "white": 16}


def um(strip, h):
    """Metres one full strip covers along, when it is h metres high: no stretching."""
    return h * 1024.0 / PX[strip]


def area(l):
    return 0.5 * sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(l, l[1:] + l[:1]))


def material():
    m = bpy.data.materials.get("Village")
    if m: return m
    m = bpy.data.materials.new("Village"); m.use_nodes = True; t = m.node_tree; bsdf = t.nodes["Principled BSDF"]; bsdf.inputs["Roughness"].default_value = 0.85
    im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(OUT, "T_Village.png"), check_existing=True)
    col = t.nodes.new("ShaderNodeVertexColor"); col.layer_name = "Color"; g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2
    mx = t.nodes.new("ShaderNodeMix"); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1.0
    t.links.new(col.outputs[0], g.inputs[0]); t.links.new(im.outputs[0], mx.inputs[6]); t.links.new(g.outputs[0], mx.inputs[7]); t.links.new(mx.outputs[2], bsdf.inputs["Base Color"])
    return m


# -- opening shapes (2D loops: along, up), clockwise so frames grow outwards

def rect(x, w, z0, h):
    return [(x - w / 2, z0), (x - w / 2, z0 + h), (x + w / 2, z0 + h), (x + w / 2, z0)]


def arch(x, w, z0, h, n=8, cusp=0.0):
    """Pointed Mughal arch: straight sides, then two curves that meet in a point."""
    r = w / 2; rise = r * 1.18; hs = h - rise; pts = [(x - r, z0), (x - r, z0 + hs)]
    curve = []
    for i in range(1, n + 1):
        t = i / n * math.pi / 2; px = -r * math.cos(t) ** 0.92; pz = rise * (0.80 * math.sin(t) + 0.20 * (i / n) ** 3)
        k = cusp * abs(math.sin(i / n * math.pi * 3)); curve.append((x + px * (1 + k), z0 + hs + pz * (1 - k * 0.3)))
    pts += curve; pts += [(2 * x - a, b) for a, b in curve[:-1][::-1]] + [(x + r, z0 + hs), (x + r, z0)]
    return pts


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def export(model, kind=None):
    ob = model.build(); os.makedirs(OUT, exist_ok=True); bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, model.name + ".glb"), export_format='GLB', use_selection=True, export_apply=True, export_yup=True,
        export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)
    return ob
