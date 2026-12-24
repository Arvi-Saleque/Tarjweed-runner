"""Loading, softening, rigging and clips for the animals. Works in "model units": the
animal stands on z = 0, looks along -Y, and is about 1 high (see species.py).

A bone is (name, parent, head, tail, radius): the vertices follow the two nearest bones.
A clip is a function(f 0..1) that returns every bone's 4x4 (Rig.pose). +X rotation turns the nose down, +Z turns it to the animal's left."""
import math
import bpy, bmesh
import numpy as np
from mathutils import Vector as V, Matrix as M, Euler

TAU = math.tau
sin, cos = lambda f: math.sin(TAU * f), lambda f: math.cos(TAU * f)


def smooth(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)


def keys(f, *pairs):
    """Eased curve through (time, value) pairs."""
    for (a, u), (b, w) in zip(pairs, pairs[1:]):
        if f <= b: return u + (w - u) * smooth(a, b, f)
    return pairs[-1][1]


def turn(at, rx=0, ry=0, rz=0, move=(0, 0, 0), size=(1, 1, 1)):
    """Turn (degrees) and stretch round a point, then move."""
    at = V(at); s = M.Diagonal((*size, 1)); return M.Translation(at + V(move)) @ Euler([math.radians(a) for a in (rx, ry, rz)]).to_matrix().to_4x4() @ s @ M.Translation(-at)


# -- loading ----------------------------------------------------------------

def srgb(c): return tuple(12.92 * x if x <= .0031308 else 1.055 * x ** (1 / 2.4) - .055 for x in c[:3])


class Piece:
    """Triangles with a paint and a picture place at each corner."""
    def __init__(self): self.v, self.f, self.col, self.uv = [], [], [], []

    def add(self, other):
        n = len(self.v); self.v += other.v; self.f += [tuple(i + n for i in f) for f in other.f]; self.col += other.col; self.uv += other.uv


def side_by_side(pics):
    a = [np.array(i.pixels[:], dtype=np.float32).reshape(i.size[1], i.size[0], -1) for i in pics]; h = min(q.shape[0] for q in a); a = [q[::q.shape[0] // h, ::q.shape[0] // h, :4] for q in a]; a = np.concatenate(a, 1); img = bpy.data.images.new('pic', a.shape[1], a.shape[0]); img.pixels = a.ravel(); return img


def load(path, painted):
    """The downloaded model; its flat colours become corner colours (a painted one keeps its picture)."""
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path); new = [o for o in bpy.data.objects if o not in old]; p = Piece(); picture = None; arm = None; pics = []
    bpy.context.view_layer.update()
    for o in new:
        if o.type == 'ARMATURE': arm = o
        if o.type != 'MESH' or o.name.startswith('Icosphere'): continue
        me = o.data; me.calc_loop_triangles(); uv = me.uv_layers.active; look = []
        for m in me.materials:
            node = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None); s = node.inputs['Base Color']; img = None; base = tuple(s.default_value)
            if s.links:
                walk = [s.links[0].from_node]
                while walk:
                    n = walk.pop()
                    if n.type == 'TEX_IMAGE': img = n.image; break
                    walk += [l.from_node for i in n.inputs for l in i.links]
                    for i in n.inputs:
                        if n.type == 'MIX' and i.type == 'RGBA' and not i.links and i.enabled: base = tuple(i.default_value)
            px = None
            if img: px = np.array(img.pixels[:]).reshape(img.size[1], img.size[0], -1); base = (1, 1, 1, 1)
            if img and painted and img not in pics: pics.append(img)
            look.append((px, base, pics.index(img) if img in pics else 0))
        n = len(p.v); p.v += [tuple(o.matrix_world @ v.co) for v in me.vertices]
        for t in me.loop_triangles:
            p.f.append(tuple(i + n for i in t.vertices)); px, base, pic = look[t.material_index] if look else (None, (1, 1, 1, 1), 0); c = [uv.data[l].uv[:] if uv else (0, 0) for l in t.loops]
            if px is not None and not painted:
                h, w = px.shape[:2]; m = (sum(a[0] for a in c) / 3, sum(a[1] for a in c) / 3); q = px[int(m[1] % 1 * h) % h, int(m[0] % 1 * w) % w]; col = [tuple(q[:3])] * 3
            else: col = [(1, 1, 1)] * 3 if painted and px is not None else [srgb(base)] * 3
            p.col.append(col); p.uv.append([(u + pic, v) for u, v in c] if painted else c)
    if pics: picture, p.uv = side_by_side(pics), [[(u / len(pics), v) for u, v in c] for c in p.uv]
    return p, picture, arm, new


def fit(p, k=None, at=None):
    """Stand on z = 0 in the middle of x and y, about 1 high."""
    a = np.array(p.v); lo, hi = a.min(0), a.max(0); d = hi - lo; k = k or 1 / max(d[2], d[1] / 1.8, d[0] / 1.1); c = at if at is not None else np.array([(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]])
    p.v = [tuple(q) for q in (a - c) * k]; return M.Scale(k, 4) @ M.Translation(-V(c))


def weld(p, eps=1e-3):
    """One vertex where the model has many, so that the light runs softly over it."""
    seen, new, v = {}, [], []
    for q in p.v:
        key = tuple(round(x / eps) for x in q)
        if key not in seen: seen[key] = len(v); v.append(q)
        new.append(seen[key])
    keep = [i for i, f in enumerate(p.f) if len({new[a] for a in f}) == 3]
    p.f, p.col, p.uv, p.v = [tuple(new[a] for a in p.f[i]) for i in keep], [p.col[i] for i in keep], [p.uv[i] for i in keep], v
    return new


def drop(p, test):
    """Take away the triangles whose centre passes the test."""
    keep = [i for i, f in enumerate(p.f) if not test(sum((V(p.v[a]) for a in f), V((0, 0, 0))) / 3)]
    p.f, p.col, p.uv = [p.f[i] for i in keep], [p.col[i] for i in keep], [p.uv[i] for i in keep]


def recolour(p, paint):
    """paint(centre, colour) -> colour, for every triangle."""
    for i, f in enumerate(p.f):
        c = sum((V(p.v[a]) for a in f), V((0, 0, 0))) / 3; p.col[i] = [tuple(paint(c, q)) for q in p.col[i]]


def corners(p, paint):
    """Like recolour, but at every corner, so that the colours run into each other."""
    p.col = [[tuple(paint(V(p.v[i]), q)) for i, q in zip(f, c)] for f, c in zip(p.f, p.col)]


def rounder(p):
    """One step of subdivision for the coarse ones."""
    bm = bmesh.new(); vs = [bm.verts.new(v) for v in p.v]; bm.verts.ensure_lookup_table(); lay = bm.loops.layers.float_color.new('c'); luv = bm.loops.layers.uv.new('u')
    for f, c, u in zip(p.f, p.col, p.uv):
        try: b = bm.faces.new([vs[a] for a in f])
        except ValueError: continue
        for l, q, w in zip(b.loops, c, u): l[lay] = (*q, 1); l[luv].uv = w
    me = bpy.data.meshes.new('t'); bm.to_mesh(me); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new('s', 'SUBSURF'); m.levels = 1; m.boundary_smooth = 'PRESERVE_CORNERS'; dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg).to_mesh(); e.calc_loop_triangles()
    p.v = [tuple(v.co) for v in e.vertices]; cl = e.color_attributes['c'].data; ul = e.uv_layers['u'].data; p.f = [tuple(t.vertices) for t in e.loop_triangles]; p.col = [[tuple(cl[l].color[:3]) for l in t.loops] for t in e.loop_triangles]; p.uv = [[tuple(ul[l].uv) for l in t.loops] for t in e.loop_triangles]; bpy.data.objects.remove(o)


def ball(at, r, colour, seg=8, rings=5):
    p = Piece(); at = V(at); r = V(r) if hasattr(r, '__len__') else V((r, r, r))
    for i in range(rings + 1):
        for j in range(seg): a, b = math.pi * i / rings, TAU * j / seg; p.v.append(tuple(at + V((r.x * math.sin(a) * math.cos(b), r.y * math.sin(a) * math.sin(b), r.z * math.cos(a)))))
    for i in range(rings):
        for j in range(seg):
            a, b, c, d = i * seg + j, i * seg + (j + 1) % seg, (i + 1) * seg + (j + 1) % seg, (i + 1) * seg + j
            for t in ((a, d, c), (a, c, b)): p.f.append(t); p.col.append([colour] * 3); p.uv.append([(0, 0)] * 3)
    return p


def ear(at, way, wide, colour, inner):
    """A soft leaf-shaped ear from `at` along `way`, paler inside (the front)."""
    p = Piece(); at, way = V(at), V(way); up = V((0, -.25, 1)).normalized(); side = way.cross(up).normalized(); up = side.cross(way).normalized() * wide; pts = [at, at + way * .35 + up, at + way * .75 + up * .7, at + way, at + way * .75 - up * .7, at + way * .35 - up]
    for off, c, flip in ((V((0, .012, 0)), colour, 1), (V((0, -.004, 0)), inner, -1)):
        n = len(p.v); m = at + way * .5 + off + V((0, .02, 0)); p.v += [tuple(q + off) for q in pts] + [tuple(m)]
        for i in range(6): a, b = n + i, n + (i + 1) % 6; p.f.append((a, b, n + 6)[::flip * (1 if way.x > 0 else -1)]); p.col.append([colour if i in (0, 5) and flip < 0 else c] * 3); p.uv.append([(0, 0)] * 3)
    return p


def on_skin(p, at, r):
    """The eye sits a little sunk into the head at this height and depth."""
    from mathutils.bvhtree import BVHTree
    hit = BVHTree.FromPolygons(p.v, p.f).ray_cast(V((abs(at[0]) + .5, at[1], at[2])), V((-1, 0, 0)))[0]; return V((hit.x - r * .38 if hit and hit.x > 0 else at[0], at[1], at[2]))


def spread(old, w, new):
    """Bone shares for a re-shaped mesh: mixed from the four nearest old points, the two strongest kept."""
    from mathutils.kdtree import KDTree
    t = KDTree(len(old)); out = []
    for i, v in enumerate(old): t.insert(v, i)
    t.balance()
    for v in new:
        s = {}
        for _, i, d in t.find_n(v, 4):
            q = 1 / (d * d + 1e-6)
            for b, k in ((w[i][0], w[i][2]), (w[i][1], 1 - w[i][2])): s[b] = s.get(b, 0) + q * k
        a = sorted(s.items(), key=lambda x: -x[1])[:2]; a += a[:1] * (2 - len(a)); out.append((a[0][0], a[1][0], 1.0 if a[0][0] == a[1][0] else a[0][1] / (a[0][1] + a[1][1])))
    return out


def eyes(at, r, out=.72, colour=(.07, .05, .05), ring=None, low=False, iris=None, flat=1.0):
    """Two big dark eyes with a spark of light; at = the right one (x > 0). out: how far they look sideways."""
    p = Piece(); s, n = (6, 4) if low else (8, 5); R = V((r, r * flat, r))   # flat: eyes that look forward lie in the face
    for x in (1, -1):
        c = V((at[0] * x, at[1], at[2])); look = V((out * x, -math.sqrt(1 - out * out), 0))
        if ring: p.add(ball(c - look * r * .50, r * 1.30, ring, s, n))
        if iris: p.add(ball(c, R, iris, s, n)); p.add(ball(c + look * r * .30 * flat, V((r * .56, r * .82 * flat, r * .82)), colour, s, n))
        else: p.add(ball(c, R, colour, s, n))
        p.add(ball(c + look * r * .84 * flat + V((r * .12, 0, r * .36)), V((r, r * flat, r)) * .28, (1.6, 1.6, 1.6), 5, 3))
    return p


# -- mesh -------------------------------------------------------------------

def thin(p, w, flag, share):
    """The Low model: fewer triangles, the weights and paint of the nearest old corner."""
    me = bpy.data.meshes.new('t'); me.from_pydata(p.v, [], p.f); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); a = me.color_attributes.new('c', 'FLOAT_COLOR', 'CORNER'); u = me.uv_layers.new(name='u')
    for i, (c, q, g) in enumerate(zip(p.col, p.uv, flag)):
        for j in range(3): a.data[i * 3 + j].color = (*c[j], g[j]); u.data[i * 3 + j].uv = q[j]
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = share; e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles(); q = Piece(); q.v = [tuple(v.co) for v in e.vertices]; nw = spread(p.v, w, q.v); ca, ua = e.color_attributes['c'].data, e.uv_layers['u'].data; fl = []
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


def paint_mat(pic):
    m = bpy.data.materials.new('p'); m.use_nodes = True; m.use_backface_culling = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = .9; a = t.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Col'; g = t.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 2.2; t.links.new(a.outputs[0], g.inputs[0]); out = g.outputs[0]
    if pic: i = t.nodes.new('ShaderNodeTexImage'); i.image = pic; u = t.nodes.new('ShaderNodeUVMap'); u.uv_map = 'UVMap'; t.links.new(u.outputs[0], i.inputs[0]); x = t.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; q = t.nodes.new('ShaderNodeMath'); q.operation = 'SUBTRACT'; q.inputs[0].default_value = 1; t.links.new(a.outputs[1], q.inputs[1]); t.links.new(q.outputs[0], x.inputs[0]); t.links.new(out, x.inputs[6]); t.links.new(i.outputs[0], x.inputs[7]); out = x.outputs[2]
    t.links.new(out, b.inputs['Base Color']); return m


def picture(path, cells, cols, view=.12, make=None, step=(1.75, 1.35), zoom=None):
    """cells: [(label, name, clip, frame 0..1, yaw)]"""
    sc = bpy.context.scene; done = {}; rows = (len(cells) + cols - 1) // cols
    for i, (label, name, clip, f, yaw) in enumerate(cells):
        if name not in done: done[name] = make(name)
        p, w, fl, pic, R, clips, s = done[name]; n, fn = clips[clip]; g = fn(int(f * n) / n); q = Piece(); q.v = posed(p, w, g, R.names); q.f, q.col, q.uv = p.f, p.col, p.uv; o = build_mesh(label, q, w, fl, 1)
        if len(o.data.materials) == 0: o.data.materials.append(done.setdefault(name + "*", paint_mat(pic)))
        o.rotation_euler = (0, 0, math.radians(yaw)); wide = any(c in clip for c in ("fly", "glide", "flap")); k = zoom or (.80 if wide else 1.0) * (1.55 if name in ("butterfly", "crab") else 1); o.scale = (k,) * 3; o.location = (i % cols * step[0], 0, -(i // cols) * step[1] + (.25 if name in ("butterfly", "fish") else 0))
        t = bpy.data.objects.new('t', bpy.data.curves.new('t', 'FONT')); t.data.body = label; t.data.size = .10; t.location = (i % cols * step[0] - .8, -.7, -(i // cols) * step[1] - .10); t.rotation_euler = (math.pi / 2, 0, 0); tm = bpy.data.materials.get('ink') or bpy.data.materials.new('ink'); tm.use_nodes = True; tm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.05, .09, .06, 1); t.data.materials.append(tm); sc.collection.objects.link(t)
    wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (.66, .80, .84, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .85; l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 3; l.data.color = (1, .95, .86); l.rotation_euler = (.75, .1, -.7); sc.collection.objects.link(l)
    W, H = cols * step[0], rows * step[1] + .1; c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; c.data.ortho_scale = max(W, H); c.data.clip_end = 200; c.location = ((cols - 1) * step[0] / 2, -40, step[1] - .23 - H / 2 + 40 * math.tan(view)); c.rotation_euler = (math.pi / 2 - view, 0, 0); sc.render.resolution_x = 1900; sc.render.resolution_y = int(1900 * H / W); sc.view_settings.view_transform = 'Standard'; sc.render.filepath = path; bpy.ops.render.render(write_still=True)


# -- rig --------------------------------------------------------------------

class Rig:
    def __init__(self, bones): self.b = [(n, q, V(h), V(t), r) for n, q, h, t, r in bones]; self.names = [b[0] for b in self.b]; self.at = {b[0]: b[2] for b in self.b}; self.tail = {b[0]: b[3] for b in self.b}

    def weights(self, pts, hard=5):
        """Two bones for each point: the nearest, measured in the bone's own thickness."""
        out = []
        for i, q in enumerate(pts):
            q = V(q); s = []
            for k, (n, _, h, t, r) in enumerate(self.b):
                if r <= 0: continue
                d = t - h; u = max(0, min(1, (q - h).dot(d) / max(d.length_squared, 1e-9))); s.append(((max(1e-4, (q - h - d * u).length) / r) ** -hard, k))
            s.sort(reverse=True); (a, i0), (b, i1) = s[0], s[1] if len(s) > 1 else (0, s[0][1]); out.append((i0, i1, a / (a + b)))
        return out

    def pose(self, local, fixed={}):
        """All bones' matrices: `local` ones on top of their parent, `fixed` ones as they are (legs on the ground)."""
        g = {}
        for n, q, *_ in self.b: g[n] = fixed[n] if n in fixed else (g[q] if q else M()) @ local.get(n, M())
        return g


def leg(g, hip, knee, foot, to, bend):
    """Two-bone leg in the side plane: hip goes with g, the foot stands at `to`; bend -1 or +1 (which way the knee breaks)."""
    H = g @ V(hip); a, b = (V(knee) - V(hip)).length, (V(foot) - V(knee)).length; d = V(to) - H; r = min(math.hypot(d.y, d.z), (a + b) * .999); base = math.atan2(d.z, d.y)
    k = base + bend * math.acos(max(-1, min(1, (a * a + r * r - b * b) / (2 * a * r)))); K = V((H.x, H.y + a * math.cos(k), H.z + a * math.sin(k))); e = V((H.x, H.y + r * math.cos(base), H.z + r * math.sin(base))) - K
    ang = lambda p, q: math.atan2(q.z - p.z, q.y - p.y); up = k - ang(V(hip), V(knee)); lo = math.atan2(e.z, e.y) - ang(V(knee), V(foot))
    return M.Translation(H) @ M.Rotation(up, 4, 'X') @ M.Translation(-V(hip)), M.Translation(K) @ M.Rotation(lo, 4, 'X') @ M.Translation(-V(knee))
