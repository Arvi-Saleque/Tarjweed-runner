# Counts how much of an inner layer pokes out through the garment over it,
# frame by frame, for every outfit. Run after changing weights or profiles:
# blender -b --python check_clipping.py -- [outfit ...]
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import bpy
from mathutils.bvhtree import BVHTree
import kidlib as K
import kidanim as A
import build_kid as BK
import outfits as O

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
# inner part (name starts with) -> the garment that must cover it
LAYERS = {
    "panjabi": [("Shin", "Pajama"), ("Pajama", "Panjabi")],
    "lungi": [("Shin", "Lungi"), ("Fotua", "Lungi")],
    "school": [("Shin", "Trousers")],
    "salwar": [("Shin", "Salwar"), ("Salwar", "Kameez")],
    "frock": [("Shin", "Leggings"), ("Leggings", "Frock")],
    "school_girl": [("Shin", "Salwar"), ("Salwar", "Tunic")],
}
CLIPS = ("Idle", "Walk", "Run", "Sprint", "Jump_Start", "Jump_Idle", "Jump_Land", "Celebrate", "Cycling", "RideDrive", "Rowing", "Digging")
DEPTH = 0.002  # metres outside the cloth that count as poking through


def evaluated(ob, dg):
    e = ob.evaluated_get(dg)
    me = e.to_mesh()
    verts = [ob.matrix_world @ v.co for v in me.vertices]
    faces = [tuple(p.vertices) for p in me.polygons]
    e.to_mesh_clear()
    return verts, faces


def run(outfit):
    arm, actions, objs, _ = BK.build(outfit)
    clips = A.take_ual(arm, actions)
    clips.update(A.custom_clips(arm))
    K.set_action(arm, clips["Idle"], 0)
    rows = []
    for inner_name, outer_name in LAYERS[outfit]:
        inner = [o for o in objs if o.name.startswith(K.MESH_PREFIX + inner_name)]
        outer = [o for o in objs if o.name.startswith(K.MESH_PREFIX + outer_name)]
        # Only inner points that the garment covers at rest are checked, with
        # a margin at the hem: a leg below the hem is meant to be seen.
        hem = min(v.co.z for o in outer for v in o.data.vertices) + 0.03
        top = max(v.co.z for o in outer for v in o.data.vertices)
        # Which side is "out" differs per mesh (face winding), so learn it at
        # rest, where the garment does cover the inner part.
        K.set_action(arm, None)
        for pb in arm.pose.bones:
            pb.matrix_basis.identity()
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        rest = [BVHTree.FromPolygons(*evaluated(o, dg)) for o in outer]
        signs = {}
        for o in inner:
            for v, p in zip(o.data.vertices, evaluated(o, dg)[0]):
                if hem < v.co.z < top:
                    i, h = min(((i, t.find_nearest(p)) for i, t in enumerate(rest)), key=lambda x: x[1][3])
                    signs[i] = signs.get(i, 0) + (1 if (p - h[0]).dot(h[1]) > 0 else -1)
        signs = {i: (1 if s < 0 else -1) for i, s in signs.items()}
        for clip in CLIPS:
            act = clips[clip]
            f0, f1 = (int(x) for x in act.frame_range)
            worst, where, total, seen = 0, f0, 0, 0
            for f in range(f0, f1 + 1, max(2, (f1 - f0) // 10)):
                K.set_action(arm, act, f)
                dg = bpy.context.evaluated_depsgraph_get()
                trees = [BVHTree.FromPolygons(*evaluated(o, dg)) for o in outer]
                n = 0
                for o in inner:
                    verts, _f = evaluated(o, dg)
                    for v, p in zip(o.data.vertices, verts):
                        if not hem < v.co.z < top:
                            continue
                        i, h = min(((i, t.find_nearest(p)) for i, t in enumerate(trees)), key=lambda x: x[1][3])
                        # outside only if it is outside the nearest garment piece
                        if (p - h[0]).dot(h[1]) * signs.get(i, 1) > DEPTH:
                            n += 1
                total += n
                seen += 1
                if n > worst:
                    worst, where = n, f
            rows.append((outfit, inner_name, outer_name, clip, worst, where, total / max(1, seen)))
    for r in rows:
        if r[4]:
            print("CLIP %-11s %-8s through %-8s %-10s worst %3d verts at frame %3d, mean %.1f" % r)
    print("CLIPSUM %-11s %.1f mean verts over %d clip/layer pairs" % (outfit, sum(r[6] for r in rows) / len(rows), len(rows)))


if __name__ == "__main__":
    for name in (ARGS or O.BOY + O.GIRL):
        run(name)
