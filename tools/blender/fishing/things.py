"""Land and water of the pond (plan.py), rod, float, lotus, dragonfly and the drop of water.
  blender -b --python tools/blender/fishing/things.py -- [render=<png>]"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "nature")]
import bpy, bmesh
from mathutils import Vector as V, Matrix as M
import fish as F, plan
from plants import Plant

OUT = F.OUT; rgb, mix, sm = F.rgb, F.mix, F.sm


def grid():
    """Fine round the pond, coarse further off; points near the shore move onto it."""
    xs = [i * .55 for i in range(-20, 21)]; s = .7
    while xs[-1] < 78: xs = [-xs[-1] - s] + xs + [xs[-1] + s]; s *= 1.32
    zs = [6.0 - i * .5 for i in range(0, 28)]; s = .7
    while zs[-1] > -76: zs.append(zs[-1] - s); s *= 1.22
    zs = [16.0, 11.5, 9.0, 7.4, 6.6] + zs; P = {}
    for i, x in enumerate(xs):
        for j, z in enumerate(zs):
            a, b = x, z
            for _ in range(3):
                d = plan.bank(a, b)
                if abs(d) > .36 or abs(x) > 12: break
                gx, gz = (plan.bank(a + .05, b) - d) / .05, (plan.bank(a, b + .05) - d) / .05; g = gx * gx + gz * gz + 1e-6; a -= d * gx / g; b -= d * gz / g
            if math.hypot(a - x, b - z) > .42: a, b = x, z
            P[i, j] = (a, b)
    return xs, zs, P


def surface(name, keep, up, col):
    p = Plant(name); xs, zs, P = grid(); D = {k: plan.bank(*q) for k, q in P.items()}; H = {k: up(*q) for k, q in P.items()}; nor = lambda x, z: V((-(up(x + .3, z) - up(x - .3, z)) / .6, (up(x, z + .3) - up(x, z - .3)) / .6, 1)).normalized(); N = {k: nor(*q) for k, q in P.items()}
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            ks = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if not keep([D[k] for k in ks]): continue
            t = [(0, 1, 2), (0, 2, 3)] if abs(D[ks[0]] - D[ks[2]]) <= abs(D[ks[1]] - D[ks[3]]) else [(0, 1, 3), (1, 2, 3)]
            if zs[1] > zs[0]: t = [a[::-1] for a in t]
            for a in t: p.face([(P[ks[k]][0], -P[ks[k]][1], H[ks[k]]) for k in a], [(.5, .5)] * 3, "white", [col(*P[ks[k]]) for k in a], 0, [N[ks[k]] for k in a])
    return p


def send(p, uv=False):
    o = p.build() if isinstance(p, Plant) else p; o.data.materials.clear(); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4); bm.to_mesh(o.data); bm.free()
    if isinstance(p, Plant):
        for q in o.data.polygons: q.use_smooth = True
    F.export(o, F.OUT); print("THING", o.name, sum(len(q.vertices) - 2 for q in o.data.polygons), "tris"); return o


def coloured(name, bm, col, alpha=lambda v: 1.0, smooth=True):
    """A mesh with a colour and an alpha per corner: col(place, face) -> rgb."""
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); me = bpy.data.meshes.new(name); bm.to_mesh(me); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER')
    for p in me.polygons:
        p.use_smooth = smooth
        for l in p.loop_indices: v = me.vertices[me.loops[l].vertex_index].co; ca.data[l].color = (*col(v, p.center), alpha(v))
    bm.free(); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def rod():
    """A village rod: a bamboo cane with knots, 1 long, up along z, in many rings so that it can bend."""
    bm = bmesh.new()
    n, rings = 7, 26; rows = []
    for i in range(rings + 1):
        t = i / rings; r = .0125 * (1 - t) ** .8 + .0030; k = 1 + .22 * max(0, math.cos(t * 9 * 2 * math.pi)) ** 14; rows.append([bm.verts.new((math.cos(6.2832 * j / n) * r * k, math.sin(6.2832 * j / n) * r * k, t)) for j in range(n)])
    for a, b in zip(rows, rows[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); knot = lambda z: max(0, math.cos(z * 9 * 2 * math.pi)) ** 14
    return coloured("rod", bm, lambda v, c: (rgb("8E2F2A") if v.z < .15 else mix(mix(rgb("E0B45E"), rgb("F2D58E"), v.z), rgb("8A5A28"), .75 * knot(v.z))))


def painted(name, tris, place, tint=None, alpha=lambda v: 1.0, out=None):
    """A downloaded model in the colours of its materials or its picture."""
    b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(F.SRC, name + ".glb")); new = [o for o in bpy.data.objects if o not in b4]; bm = bmesh.new(); lay = bm.faces.layers.float_vector.new("c")
    for o in new:
        if o.type != 'MESH': continue
        me = o.data; uv = me.uv_layers.active; vs = [bm.verts.new(o.matrix_world @ v.co) for v in me.vertices]; pics = []
        for m in me.materials:
            b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None); im = next((n.image for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image), None); pics.append((tuple(max(0, c) ** (1 / 2.2) for c in b.inputs[0].default_value[:3]) if b else (.8,) * 3, (im.size[0], im.size[1], im.pixels[:]) if im else None))
        for p in me.polygons:
            c, im = pics[p.material_index] if pics else ((.8,) * 3, None)
            if im and uv: u = sum((uv.data[i].uv for i in p.loop_indices), V((0, 0))) / len(p.loop_indices); w, h, px = im; j = (int(u.y % 1 * h) * w + int(u.x % 1 * w)) * 4; c = px[j:j + 3]
            try: f = bm.faces.new([vs[i] for i in p.vertices]); f[lay] = c
            except ValueError: pass
    for o in new: bpy.data.objects.remove(o, do_unlink=True)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
    if len(bm.faces) > tris:
        me = bpy.data.meshes.new("d"); bm.to_mesh(me); ob = bpy.data.objects.new("d", me); bpy.context.scene.collection.objects.link(ob); md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = tris / len(bm.faces); ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); bm.free(); bm = bmesh.new(); bm.from_mesh(ev.to_mesh()); lay = bm.faces.layers.float_vector.get("c"); bpy.data.objects.remove(ob, do_unlink=True)
    co = [v.co.copy() for v in bm.verts]; lo = V(map(min, zip(*co))); hi = V(map(max, zip(*co)))
    me = bpy.data.meshes.new(out); vs, fs, cs = [], [], []
    for f in bm.faces: b = len(vs); c = tuple(f[lay]); q = [place(v.co, lo, hi) for v in f.verts]; vs += [tuple(v) for v in q]; fs.append(tuple(range(b, b + len(q)))); cs += [(*(tint(c, v) if tint else c), alpha(v)) for v in q]
    me.from_pydata(vs, [], fs); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER')
    for i, c in enumerate(cs): ca.data[i].color = c
    o = bpy.data.objects.new(out, me); bpy.context.scene.collection.objects.link(o); return o


def bobber():
    """A round float, red over white, on its stick; the waterline at 0."""
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=9, radius=.105); bmesh.ops.create_cone(bm, segments=6, radius1=.016, radius2=.012, depth=.40, cap_ends=True, matrix=M.Translation((0, 0, .10)))
    return coloured("bobber", bm, lambda v, c: rgb("FFF6E4") if abs(c.x) + abs(c.y) < .03 and abs(c.z) > .11 else (rgb("E23B2E") if c.z > .012 else rgb("FFFDF4")))


def lotus():
    pad = lambda c, v: (rgb("4FAE62") if c[1] > max(c[0], c[2]) else (mix(rgb("F48FB4"), rgb("FFE3EC"), sm(.10, .42, v.z)) if min(c) < .75 or c[0] > .6 else c))
    o = painted("bunaVqCTDSZ", 620, lambda v, lo, hi: V((v.x - (lo.x + hi.x) / 2, v.y - (lo.y + hi.y) / 2, v.z - lo.z - (hi.z - lo.z) * .40)) * .52, pad, out="lotus"); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.calc_center_median().z < -.12], context='FACES'); lay = bm.loops.layers.float_color.get("Color")
    for x, y, r, t in ((.52, .20, .42, .4), (-.46, .30, .36, 2.2), (.08, -.52, .44, 4.4)):   # big round leaves on the water
        c = bm.verts.new((x, y, .012)); rim = [bm.verts.new((x + math.cos(t + .16 + a * 5.96 / 13) * r, y + math.sin(t + .16 + a * 5.96 / 13) * r, .030)) for a in range(14)]
        for a, b in zip(rim, rim[1:]):
            f = bm.faces.new((c, a, b))
            for l in f.loops: l[lay] = (*(rgb("9FD673") if l.vert is c else rgb("3E9A52")), 1)
    bm.to_mesh(o.data); bm.free(); return o


def dragonfly():
    """Head to -y; the wings' vertex alpha falls to their tips."""
    return painted("UIxtFAD1ve", 400, lambda v, lo, hi: M.Rotation(math.pi, 3, "Z") @ (v - (lo + hi) / 2) * 4.0, lambda c, v: mix(c, (.80, .95, 1.0), .75) if abs(v.x) > .055 else rgb("2F86D8") if v.y < .12 else rgb("F2B33A"), lambda v: 1 - min(1, max(0, (abs(v.x) - .05) / .42)), "dragonfly")


def drop(): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1); return coloured("drop", bm, lambda v, c: (1, 1, 1))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]; bpy.ops.wm.read_factory_settings(use_empty=True)
    haze = lambda x, z: (sm(-20, -62, z), .5 + .25 * math.sin(x * .55 + 2 * math.sin(z * .31)) + .25 * math.sin(z * .63 + 1.7 * math.sin(x * .27)), 1)
    objs = [send(surface("pond_land", lambda d: True, plan.height, haze)), send(surface("pond_water", lambda d: min(d) < .10, lambda x, z: 0.0, lambda x, z: (1, 1, 1)))] + [send(f()) for f in (rod, bobber, lotus, dragonfly, drop)]
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(F.WORK, "pond_things.blend"), compress=True)
    r = next((a[7:] for a in args if a.startswith("render=")), None)
    if r:
        for o in objs[:2] + objs[-1:]: bpy.data.objects.remove(o, do_unlink=True)
        for o, s in zip(objs[2:-1], (1, 2.2, 1, 1)): o.scale = (s,) * 3
        F.look(objs[2:-1], r, 1.05)
