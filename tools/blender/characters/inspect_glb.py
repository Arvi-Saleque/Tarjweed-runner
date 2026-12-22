# Usage: blender -b --python inspect_glb.py -- <file.glb|.gltf> [...]
# Prints armature bones (with rest head positions), meshes (tris, materials) and actions.
import bpy, sys
for path in sys.argv[sys.argv.index("--") + 1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    print("=====", path)
    for ob in bpy.data.objects:
        if ob.type == "ARMATURE":
            print("ARMATURE", ob.name, len(ob.data.bones), "bones")
            for b in ob.data.bones:
                h = ob.matrix_world @ b.head_local
                print("  bone %-28s parent=%-20s head=(%.3f %.3f %.3f)" % (b.name, b.parent.name if b.parent else "-", h.x, h.y, h.z))
        elif ob.type == "MESH":
            me = ob.data
            tris = sum(len(p.vertices) - 2 for p in me.polygons)
            print("MESH", ob.name, "tris", tris, "mats", [m.name for m in me.materials if m], "shapekeys", [k.name for k in me.shape_keys.key_blocks] if me.shape_keys else [])
    acts = sorted(bpy.data.actions, key=lambda a: a.name)
    print("ACTIONS", len(acts))
    print("  " + ", ".join("%s(%d)" % (a.name, a.frame_range[1] - a.frame_range[0]) for a in acts))
