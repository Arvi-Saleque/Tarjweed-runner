"""The vehicle workshop. Works with the village kit (tools/blender/village/kit.py):
same strip atlas, same baked soft shadow, but a vehicle is several meshes (body,
wheels, steering, propeller ...) and its vertex ALPHA says what a face is made of:

  0.00  garage colour      0.25  second colour (planes)      0.50  own colour, shiny
  0.75  own colour, a lamp  1.00  own colour, matt

Blender axes: x right, y FORWARD, z up (Godot: -z forward). Metres, in the size
of the child who rides (hip 0.80 above the ground when standing, 1.8 m tall
with the big head, arms reach 0.50, legs 0.80 from the hip to the sole).
"""
import math, os, sys
import bpy, bmesh
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "village")]
import kit, parts
from kit import Model, mul, mix, ATLAS, WHITE, CREAM, GOLD, WOOD, WOOD_D, BAMBOO, RED, YELLOW, LEAF, PINK

OUT = os.path.join(ROOT, "assets", "premium", "vehicles", "learning"); WORK = os.path.join(ROOT, "art_source", "vehicles", "work"); PP = os.path.join(ROOT, "art_source", "vehicles", "downloads", "poly_pizza")
PAINT, SECOND, SHINY, LAMP, MATT = 0.0, 0.25, 0.5, 0.75, 1.0
RUBBER = (0.17, 0.17, 0.19); RUBBER_L = (0.24, 0.24, 0.26); COAL = (0.23, 0.24, 0.28); CHROME = (0.84, 0.86, 0.90); STEEL = (0.62, 0.65, 0.70); SEAT = (0.62, 0.36, 0.20); SEAT_D = (0.46, 0.26, 0.15)
WARM = (1.0, 0.93, 0.68); AMBER = (1.0, 0.62, 0.16); TAIL = (0.95, 0.20, 0.16); IVORY = (0.98, 0.94, 0.84)


def pp(name): return os.path.join(PP, name + ".glb")


class V(Model):
    """One moving part of a vehicle."""
    def __init__(self, name, pivot=(0, 0, 0), low=False):
        super().__init__(name, low); self.a = []; self.code = MATT; self.pivot = Vector(pivot)

    def face(self, pts, uvs, strip, tint, smooth=False):
        super().face(pts, uvs, strip, tint, smooth); self.a.append(self.code)

    def as_(self, code):
        self.code = code; return self

    def add(self, part, tint, code=MATT, strip="white", smooth=True, u=2.0, xf=None):
        """A downloaded piece with a look of ours."""
        old = self.code; self.code = code; s = part.size; ax = max(range(3), key=lambda i: s[i])
        for f in part.faces:
            n = (f[1] - f[0]).cross(f[-1] - f[0]); k = max(range(3), key=lambda i: abs(n[i])); a = ax if ax != k else [i for i in range(3) if i != k][0]; b = [i for i in range(3) if i not in (k, a)][0]
            t = tint(sum(f, Vector()) / len(f)) if callable(tint) else tint; ps = [xf @ p for p in f] if xf else f
            self.face(ps, [((p[a] - part.lo[a]) / u, (p[b] - part.lo[b]) / max(1e-5, s[b])) for p in f], strip, t, smooth)
        self.code = old; return self

    def ring(self, c, R, r, axis='x', n=24, m=8, tint=RUBBER, squash=1.0, flat=1.0, strip="white"):
        """A torus. flat > 1: wider along its axis (a balloon tyre)."""
        n, m = (max(10, n * 5 // 8), max(5, m - 2)) if self.low else (n, m); c = Vector(c); ax = "xyz".index(axis); i, j = [k for k in range(3) if k != ax]
        def P(a, b):
            q = [0, 0, 0]; q[ax] = math.sin(b) * r * flat; d = R + math.cos(b) * r; q[i] = math.cos(a) * d; q[j] = math.sin(a) * d * squash; return c + Vector(q)
        for x in range(n):
            for y in range(m):
                a0, a1, b0, b1 = (2 * math.pi * v for v in (x / n, (x + 1) / n, y / m, (y + 1) / m)); q = [P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1)]
                mid = c + Vector([0 if k == ax else (math.cos((a0 + a1) / 2) if k == i else math.sin((a0 + a1) / 2) * squash) * R for k in range(3)])
                if (q[1] - q[0]).cross(q[3] - q[0]).dot(sum(q, Vector()) / 4 - mid) < 0: q = q[::-1]
                self.face(q, [(0, .5)] * 4, strip, tint, True)
        return self

    def turned(self, c, profile, axis='x', n=16, tint=WHITE, strip="white", u_rep=1.0, flip=False):
        """A lathe shape round any axis: profile [(radius, along)]."""
        rot = {'z': Matrix.Identity(4), 'x': Matrix.Rotation(math.pi / 2, 4, 'Y'), 'y': Matrix.Rotation(-math.pi / 2, 4, 'X')}[axis]
        self.stack.append(self.stack[-1] @ Matrix.Translation(c) @ rot @ (Matrix.Rotation(math.pi, 4, 'X') if flip else Matrix.Identity(4))); self.lathe((0, 0, 0), profile, n, strip, tint, u_rep=u_rep); self.stack.pop(); return self

    def tube(self, pts, r, n=8, tint=CHROME, strip="white", caps=True, taper=None):
        """A bent pipe through points (rounded at the corners)."""
        pts = [Vector(p) for p in pts]; path = [pts[0]]
        for a, b, c in zip(pts, pts[1:], pts[2:]):
            k = min((b - a).length, (c - b).length) * 0.35; p, q = b + (a - b).normalized() * k, b + (c - b).normalized() * k; steps = 2 if self.low else 4
            path += [p.lerp(b, t).lerp(b.lerp(q, t), t) for t in (i / steps for i in range(steps + 1))]
        path.append(pts[-1]); n = max(5, n - 2) if self.low else n; side = None; rings = []
        for i, p in enumerate(path):
            d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized(); side = (d.orthogonal() if side is None else side - d * side.dot(d)).normalized(); up = d.cross(side); rr = r if taper is None else r + (taper - r) * i / (len(path) - 1)
            rings.append([p + (side * math.cos(t) + up * math.sin(t)) * rr for t in (2 * math.pi * j / n for j in range(n))])
        for a, b in zip(rings, rings[1:]):
            for j in range(n): self.face([a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]], [(0, .3), (0, .7), (.1, .7), (.1, .3)], strip, tint, True)
        if caps: self.face(rings[0][::-1], [(0, .5)] * n, strip, mul(tint, .92)); self.face(rings[-1], [(0, .5)] * n, strip, mul(tint, .92))
        return self

    def pad(self, c, size, tint, bevel=0.04, tilt=(0, 0), rot=0.0, strip="white", seg=2, code=None):
        """A soft box: rounded edges, smooth."""
        old = self.code; self.code = old if code is None else code; bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bevel, min(size) * 0.49), segments=1 if self.low else seg, profile=0.5, affect='EDGES'); M = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Rotation(tilt[0], 4, 'X') @ Matrix.Rotation(tilt[1], 4, 'Y')
        for f in bm.faces:
            ps = [v.co for v in f.verts]; k = max(range(3), key=lambda i: abs(f.normal[i])); a, b = sorted([i for i in range(3) if i != k], key=lambda i: -size[i]); self.face([M @ p for p in ps], [(p[a] / 2, p[b] / size[b] + .5) for p in ps], strip, tint, True)
        bm.free(); self.code = old; return self

    def make(self, sharp=42):
        me = bpy.data.meshes.new(self.name); me.from_pydata([tuple(v - self.pivot) for v in self.v], [], self.f)
        uv = me.uv_layers.new(name="UVMap"); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER'); i = 0
        for p, us, cs, sm, a in zip(me.polygons, self.uv, self.col, self.smooth, self.a):
            p.use_smooth = sm
            for u, c in zip(us, cs): uv.data[i].uv = u; ca.data[i].color = (*c, a); i += 1
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=2e-4); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-5); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
        me.set_sharp_from_angle(angle=math.radians(sharp)); ob = bpy.data.objects.new(self.name, me); ob.location = self.pivot; bpy.context.scene.collection.objects.link(ob); me.materials.append(look()); return ob


def shade(models, ground=True, strength=0.50):
    """One baked soft shadow for all parts that stand still against each other."""
    one = Model("all"); spans = []
    for m in models: spans.append((m, len(one.f))); b = len(one.v); one.v += m.v; one.f += [tuple(i + b for i in f) for f in m.f]; one.col += m.col
    one.bake(rays=24, reach=0.60, strength=strength, ground=ground)
    for m, k in spans: m.col = [c if a not in (LAMP,) else o for c, a, o in zip(one.col[k:k + len(m.f)], m.a, m.col)]


def spin(at, axis, angle):
    return Matrix.Translation(at) @ Matrix.Rotation(angle, 4, axis) @ Matrix.Translation(-Vector(at))


def look():
    """The game's shader, for the pictures from Blender: the alpha picks paint and shine."""
    m = bpy.data.materials.get("Vehicle")
    if m: return m
    m = bpy.data.materials.new("Vehicle"); m.use_nodes = True; t = m.node_tree; L = t.links.new; bs = t.nodes["Principled BSDF"]
    im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(ROOT, "assets", "premium", "village", "T_Village.png"), check_existing=True); vc = t.nodes.new("ShaderNodeVertexColor"); vc.layer_name = "Color"; g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2; L(vc.outputs[0], g.inputs[0])
    def mult(a, b):
        x = t.nodes.new("ShaderNodeMix"); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1.0; L(a, x.inputs[6]); L(b, x.inputs[7]); return x.outputs[2]
    def near(v):
        c = t.nodes.new("ShaderNodeMath"); c.operation = 'COMPARE'; c.inputs[1].default_value = v; c.inputs[2].default_value = 0.1; L(vc.outputs[1], c.inputs[0]); return c.outputs[0]
    base = mult(im.outputs[0], g.outputs[0])
    for name, v in (("Paint", PAINT), ("Second", SECOND)):
        rgb = t.nodes.new("ShaderNodeRGB"); rgb.name = name; rgb.outputs[0].default_value = (0.10, 0.32, 0.05, 1); x = t.nodes.new("ShaderNodeMix"); x.data_type = 'RGBA'; L(near(v), x.inputs[0]); L(base, x.inputs[6]); L(mult(base, rgb.outputs[0]), x.inputs[7]); base = x.outputs[2]
    L(base, bs.inputs["Base Color"]); r = t.nodes.new("ShaderNodeMapRange"); L(near(MATT), r.inputs[0]); r.inputs[3].default_value = 0.28; r.inputs[4].default_value = 0.80; L(r.outputs[0], bs.inputs["Roughness"])
    L(base, bs.inputs["Emission Color"]); e = t.nodes.new("ShaderNodeMath"); e.operation = 'MULTIPLY'; e.inputs[1].default_value = 0.9; L(near(LAMP), e.inputs[0]); L(e.outputs[0], bs.inputs["Emission Strength"]); return m


def glass_look():
    m = bpy.data.materials.get("Glass")
    if m: return m
    m = bpy.data.materials.new("Glass"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (0.62, 0.84, 0.95, 1); b.inputs["Alpha"].default_value = 0.32; b.inputs["Roughness"].default_value = 0.08; m.surface_render_method = 'BLENDED'; return m


def export(name, models, spots, low=False):
    """models: parts; spots: {name: point} for the rider (seat, grips, pedals) and the lamps, as empties."""
    obs = [m.make() for m in models]
    for o in obs:
        if o.name.startswith("glass"): o.data.materials[0] = glass_look()
    for k, p in spots.items(): e = bpy.data.objects.new("at_" + k, None); e.empty_display_size = 0.05; e.location = p; bpy.context.scene.collection.objects.link(e); obs.append(e)
    os.makedirs(OUT, exist_ok=True); bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs]; bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ("_low" if low else "") + ".glb"), export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE',
        export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)
    tris = {o.name: len(o.data.polygons) for o in obs if o.type == 'MESH'}; print("BUILT", name, "low" if low else "full", "tris", sum(tris.values()), tris); return obs
