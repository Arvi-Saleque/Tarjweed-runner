"""Takes a downloaded model apart: every loose piece of one material becomes a
Part that can be moved, painted, left out or replaced."""
import bpy, bmesh
from mathutils import Matrix, Vector


class Part:
    def __init__(self, mat, faces):
        self.mat = mat; self.faces = faces; self.measure()

    def measure(self):
        c = [p for f in self.faces for p in f]; self.lo = Vector(map(min, zip(*c))); self.hi = Vector(map(max, zip(*c))); self.mid = (self.lo + self.hi) / 2; self.size = self.hi - self.lo
        self.tris = sum(len(f) - 2 for f in self.faces)

    def bend(self, fn):
        """fn moves one point."""
        self.faces = [[Vector(fn(p)) for p in f] for f in self.faces]; self.measure(); return self

    def copy(self):
        return Part(self.mat, [[p.copy() for p in f] for f in self.faces])


def load(path, turn=0.0, size=None, ratio=1.0, ground=True, weld=1e-4, up=0.0, center=None):
    """-> [Part]. turn: degrees round z (then up: round x) so the front is +y. size: metres along y."""
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path); new = [o for o in bpy.data.objects if o not in before]; bpy.context.view_layer.update()
    raw = []; import math
    R = Matrix.Rotation(math.radians(up), 4, 'X') @ Matrix.Rotation(math.radians(turn), 4, 'Z')
    for o in new:
        if o.type != 'MESH': continue
        me = o.data.copy(); me.transform(R @ o.matrix_world); raw.append((me, [m.name if m else "" for m in me.materials] or [""], o.name))
    for o in new: bpy.data.objects.remove(o, do_unlink=True)
    pts = [v.co for me, _, _ in raw for v in me.vertices]; lo = Vector(map(min, zip(*pts))); hi = Vector(map(max, zip(*pts))); k = size / (hi.y - lo.y) if size else 1.0
    base = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z if ground else (lo.z + hi.z) / 2)); out = []
    for me, names, oname in raw:
        for v in me.vertices: v.co = (v.co - base) * k
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=weld * max(1e-3, size or 1.0))
        bmesh.ops.dissolve_limit(bm, angle_limit=0.02, verts=bm.verts[:], edges=bm.edges[:], delimit={'MATERIAL'})
        if ratio < 1.0:
            t = bpy.data.meshes.new("d"); bm.to_mesh(t); ob = bpy.data.objects.new("d", t); [t.materials.append(None) for _ in names]; bpy.context.scene.collection.objects.link(ob)
            md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = ratio; ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); bm.free(); bm = bmesh.new(); bm.from_mesh(ev.to_mesh()); bpy.data.objects.remove(ob, do_unlink=True)
        bm.normal_update(); seen = set()
        for f0 in bm.faces:
            if f0 in seen: continue
            piece, todo = [], [f0]; seen.add(f0)
            while todo:
                f = todo.pop(); piece.append([v.co.copy() for v in f.verts])
                for e in f.edges:
                    for g in e.link_faces:
                        if g not in seen and g.material_index == f.material_index: seen.add(g); todo.append(g)
            p = Part(names[min(f0.material_index, len(names) - 1)], piece); p.name = oname; out.append(p)
        bm.free()
    return out


def dump(ps, least=0):
    for i, p in enumerate(ps):
        if p.tris >= least: print("PART %3d %-16s t%5d  mid %6.2f %6.2f %6.2f  size %5.2f %5.2f %5.2f" % (i, p.mat[:16], p.tris, *p.mid, *p.size))
