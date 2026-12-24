# The child's own hero on the carpet of the maktab.
# blender -b --python build_maktab_kids.py -- <outfit>|all|clips
# <outfit>: assets/premium/characters/models/kid_<outfit>_sit.gltf - the same clothes and textures,
#   sewn as they lie when their wearer sits cross-legged (people/maktab_moves.py).
# clips: assets/premium/characters/kid_maktab.glb - reading, reading aloud, listening, joy.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "people"), os.path.join(HERE, "..", "animals")]
import bpy
import kidlib as K, kidanim as A, kidparts as P, build_boy as B, outfits as O, moves, maktab_moves as S

ARGS = sys.argv[sys.argv.index("--") + 1:]
ROBE = {"panjabi": "Panjabi", "lungi": "Lungi", "salwar": "Kameez", "frock": "Frock", "school_girl": "Tunic"}   # the trousers of "school" show
OVER = {"Fotua": .007, "HemBand": .003, "Lace": .003, "Belt": .003}      # lies on top of it, this much higher


def ready():
    K.clear_scene(); arm, acts = K.load_ual(); K.shrink_to_kid(arm); return arm, acts, moves.Mover(arm, acts, False, 1, 1)


def clips():
    arm, _, m = ready(); fingers = A.mirror(A.hand_pose(46)); one = {k: v for k, v in fingers.items() if not (k.startswith("index") and k.endswith("_r"))}; out = []
    for name, (n, f) in S.clips(m).items():
        keys = []; hips = []
        for i in range(0, n + 1, 3):
            o = f((i / n) % 1.0); q = {b: o[b].to_3x3().normalized().to_quaternion() for b in moves.BONES}; pose = {}
            for b in moves.BONES: u = m.up[b]; pose[b] = q[u].inverted() @ q[b] if u else q[b]
            keys.append((i * 2, {**(one if name == "maktab_read" else fingers), **pose})); hips.append((i * 2, S.down(m)[2]))
        out.append(A.keyed_action(arm, {"maktab_read": "MaktabRead", "maktab_say": "MaktabSay", "maktab_listen": "MaktabListen", "maktab_joy": "MaktabJoy"}[name], keys, pelvis_z=hips))
    print("GLB", K.export_anim_library(os.path.join(K.GAME_OUT, "kid_maktab.glb"), arm, out))


def sit(outfit):
    arm, acts, m = ready(); parts, _ = O.build(arm, outfit, P.kid_head(B.HEAD_C)); robe = next((p for p in parts if p.name == ROBE.get(outfit)), None); print("PARTS", outfit, [p.name for p in parts])
    if robe:
        hem = min(a.z for a in robe.verts); z = min((a.z for a in robe.verts), key=lambda z: abs(z - S.WAIST)); ring = [a for a in robe.verts if abs(a.z - z) < .004]; waist = (max(abs(a.x) for a in ring), max(abs(a.y) for a in ring), z); parts = [p for p in parts if not p.name.startswith(S.LEGS)]
        for p in parts:
            if p is not robe and p.name not in OVER: continue
            shares = [p.vweights[i] if p.vweights else p.weights(a) for i, a in enumerate(p.verts)]; up = OVER.get(p.name, 0)
            for i, a in enumerate(p.verts):
                if a.z >= S.WAIST: continue
                q = S.lap(m, a, a.z, hem, waist); q.x *= 1 + up * 3; q.y *= 1 + up * 3; q.z += up; p.verts[i] = q; shares[i] = {"pelvis": 1.0}
            p.vweights = shares
    objs = K.join_by_material([K.build_object(p, arm) for p in parts], keep=(K.MESH_PREFIX + "Face",)); print("SIT", outfit, K.tri_count(objs)); K.export_model(os.path.join(K.GAME_OUT, "models", "kid_%s_sit.gltf" % outfit), arm, objs)


if "clips" in ARGS: clips()
for o in O.BOY + O.GIRL:
    if o in ARGS or "all" in ARGS: sit(o)
