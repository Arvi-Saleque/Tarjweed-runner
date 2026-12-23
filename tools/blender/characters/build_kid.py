# Builds one premium kid outfit (both kids share head, body and rig).
# blender -b --python build_kid.py -- <outfit> [render <tag>] [poses] [export] [sprites]
#   outfit: panjabi lungi school salwar frock school_girl (or "all" with export)
# export writes assets/premium/characters/models/kid_<outfit>.gltf (detailed)
# and kid_<outfit>_low.gltf (low graphics level), textures shared in
# models/textures/. The clips are in kid_anims.glb (build_anims.py).
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import importlib
import bpy
import kidlib as K
import kidparts as P
import kidanim as A
import build_boy as B
import build_girl as G
import outfits as O
for m in (K, P, A, B, G, O):
    importlib.reload(m)

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
MODELS = os.path.join(K.GAME_OUT, "models")
LOW_TRIS = 4200   # low graphics level target (detailed model ~7,000)


def build(outfit):
    K.clear_scene()
    arm, actions = K.load_ual()
    K.shrink_to_kid(arm)
    head = P.kid_head(B.HEAD_C)
    parts, M = O.build(arm, outfit, head)
    objs = [K.build_object(p, arm) for p in parts]
    print("TRIS", outfit, K.tri_count(objs), "OBJECTS", len(objs))
    return arm, actions, objs, M


def run(outfit):
    name = "kid_" + outfit
    arm, actions, objs, M = build(outfit)
    anims = {}
    if any(a in ARGS for a in ("poses", "sprites")):
        anims = A.take_ual(arm, actions)
        anims.update(A.custom_clips(arm))
    if "render" in ARGS:
        tag = ARGS[ARGS.index("render") + 1]
        K.setup_render()
        print("RENDERED", K.render_views(os.path.join(K.BLENDER_OUT, "renders", f"{name}_{tag}")))
    if "poses" in ARGS:
        if bpy.context.scene.camera is None:
            K.setup_render()
        pose_list = [(anims[n], f) for n, f in (("Idle", 10), ("Run", 5), ("Run", 16), ("Jump_Idle", 10), ("Wave", 12),
                                                 ("Celebrate", 10), ("Sit", 10), ("Cycling", 6), ("Digging", 60))]
        print("POSES", len(K.render_poses(arm, pose_list, os.path.join(K.BLENDER_OUT, "renders", "poses", name))))
    if "export" in ARGS or "sprites" in ARGS:
        face = K.MESH_PREFIX + "Face"
        objs = K.join_by_material(objs, keep=(face,))
        full = K.tri_count(objs)
        face_tris = K.tri_count([o for o in objs if o.name == face])
        print("MESHES", [(o.name, K.tri_count([o])) for o in objs])
        if "export" in ARGS:
            K.export_model(os.path.join(MODELS, name + ".gltf"), arm, objs)
            ratio = max(0.2, min(1.0, (LOW_TRIS - face_tris) / max(1, full - face_tris)))
            low = K.make_lod(objs, ratio, keep=(face,))
            print("LOW", K.tri_count(low), [(o.name, K.tri_count([o])) for o in low])
            K.export_model(os.path.join(MODELS, name + "_low.gltf"), arm, low)
            for o in low:
                bpy.data.objects.remove(o, do_unlink=True)
        if "sprites" in ARGS:
            if bpy.context.scene.camera is None:
                K.setup_render()
            layers = {"base": None, "cloth": K.MESH_PREFIX + "Clothes"}
            if "hijab" in M:
                layers["hijab"] = K.MESH_PREFIX + "Hijab"
            poses = [("idle", anims["Idle"], 0, {"Smile": 0.5}), ("cheer", anims["Celebrate"], 10, {"Happy": 1.0, "Smile": 1.0, "BrowUp": 0.5})]
            print("SPRITES", len(K.render_kid_sprites(name, os.path.join(K.GAME_OUT, "sprites"), arm, poses, layers)))
    os.makedirs(K.BLENDER_OUT, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.BLENDER_OUT, name + ".blend"))


if __name__ == "__main__":
    which = ARGS[0] if ARGS else "panjabi"
    for outfit in (O.BOY + O.GIRL if which == "all" else (which,)):
        run(outfit)
