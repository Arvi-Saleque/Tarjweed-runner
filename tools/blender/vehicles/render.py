"""Turnaround pictures of a finished vehicle (from its .blend).
  blender -b art_source/vehicles/work/jeep.blend -P tools/blender/vehicles/render.py -- <outdir> <name> [paint hex] [second hex] [yaws]
"""
import sys, os, math, bpy
from mathutils import Vector
BOATS = ("dingi", "painted", "sail", "fishing"); a = sys.argv[sys.argv.index("--") + 1:]; out, name = a[0], a[1]; hexes = (a[2:4] + ["4C9A3F", "F4F6FA"])[:2] if len(a) > 2 else ["4C9A3F", "F4F6FA"]; yaws = [float(y) for y in a[4].split(",")] if len(a) > 4 else [35, 145, 90, 0, 180, -145]
lin = lambda h: tuple((lambda c: c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4)(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1,)
nt = bpy.data.materials["Vehicle"].node_tree.nodes; nt["Paint"].outputs[0].default_value = lin(hexes[0]); nt["Second"].outputs[0].default_value = lin(hexes[1])
S = bpy.context.scene; S.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE_NEXT'
S.render.resolution_x, S.render.resolution_y = 900, 640; S.view_settings.view_transform = 'Standard'; w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.72, 0.84, 0.95, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.75
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); sun.data.energy = 3.0; sun.data.angle = .08; sun.data.color = (1, .95, .86); sun.rotation_euler = (math.radians(48), 0, math.radians(35)); S.collection.objects.link(sun)
ms = [o for o in bpy.data.objects if o.type == 'MESH']; P = [o.matrix_world @ Vector(c) for o in ms for c in o.bound_box]; lo = Vector(map(min, zip(*P))); hi = Vector(map(max, zip(*P))); c = (lo + hi) / 2; r = (hi - lo).length
if name != "small":
    bpy.ops.mesh.primitive_circle_add(vertices=64, radius=r * .75, fill_type='NGON', location=(0, 0, 0 if name in BOATS else lo.z)); d = bpy.context.object; m = bpy.data.materials.new("floor"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (0.20, 0.42, 0.50, 1) if name in BOATS else (0.70, 0.62, 0.48, 1); d.data.materials.append(m)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); S.collection.objects.link(cam); S.camera = cam; cam.data.lens = 55; os.makedirs(out, exist_ok=True)
for i, y in enumerate(yaws):
    t = math.radians(y); d = Vector((math.sin(t), math.cos(t), .42 if y not in (0, 90, 180) else .16)).normalized(); cam.location = c + d * r * 1.75; cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler(); S.render.filepath = os.path.join(out, f"{name}_{i}.png"); bpy.ops.render.render(write_still=True)
print("RENDERED", name)
