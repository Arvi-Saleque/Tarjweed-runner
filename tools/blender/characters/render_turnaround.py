# Turnaround sheet for a saved character .blend (after build_*.py export).
# blender -b art_source/characters/work/<name>.blend --python render_turnaround.py -- <name> <height> <clip>
import sys, os, math, bpy
sys.path.insert(0, os.path.dirname(__file__))
import kidlib as K

name, height, clip = sys.argv[sys.argv.index("--") + 1:][:3]
height = float(height)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
act = bpy.data.actions.get(clip)
K.set_action(arm, act, 8)
# drop any render setup saved in the .blend (lights, camera, ground)
for o in list(bpy.data.objects):
    if o.type in ("LIGHT", "CAMERA") or o.name.startswith("Ground"):
        bpy.data.objects.remove(o, do_unlink=True)
K.setup_render(res=(800, 1000), samples=64)
sc = bpy.context.scene
cam = sc.camera
out = os.path.join(K.BLENDER_OUT, "turnaround")
os.makedirs(out, exist_ok=True)
dist = height * 2.9
for i, yaw in enumerate(range(0, 360, 45)):
    K.look_at(cam, (0, 0, height * 0.5), dist, yaw, 6, 50)
    sc.render.filepath = os.path.join(out, f"{name}_{i}.png")
    bpy.ops.render.render(write_still=True)
if height < 0.5:  # Doel: the head is a bigger share of the bird
    K.look_at(cam, (0, -0.03, height * 0.66), 0.62, 30, 6, 60)
else:
    K.look_at(cam, (0, 0, height * 0.82), height * 0.95, 18, 4, 60)
sc.render.filepath = os.path.join(out, f"{name}_face.png")
bpy.ops.render.render(write_still=True)
print("TURNAROUND", out)
