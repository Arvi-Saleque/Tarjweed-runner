"""The soft cloud of the rainbow and cloud games: one skin over a handful of balls.
  blender -b --python tools/blender/games/things.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy
import fish as F

F.OUT = os.path.join(F.ROOT, "assets", "premium", "games"); bpy.ops.wm.read_factory_settings(use_empty=True)
mb = bpy.data.metaballs.new("c"); mb.resolution = .13; mb.threshold = .32; o = bpy.data.objects.new("c", mb); bpy.context.scene.collection.objects.link(o)
for x, z, y, r in ((0, .06, 0, .82), (-.80, -.10, .05, .60), (.82, -.08, -.05, .64), (.28, .42, .08, .62), (-.38, .34, -.04, .54), (-1.30, -.22, 0, .36), (1.34, -.20, 0, .38), (.0, -.14, -.22, .60)): e = mb.elements.new(); e.co = (x, y, z); e.radius = r * 1.32
bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); me.name = "soft_cloud"; bpy.data.objects.remove(o); c = bpy.data.objects.new("soft_cloud", me); bpy.context.scene.collection.objects.link(c)
for v in me.vertices: v.co.z = max(v.co.z, -.46) if v.co.z < -.46 else v.co.z
d = c.modifiers.new("d", 'DECIMATE'); d.ratio = min(1, 900 / max(1, sum(len(p.vertices) - 2 for p in me.polygons))); bpy.context.view_layer.objects.active = c; bpy.ops.object.modifier_apply(modifier="d")
for p in c.data.polygons: p.use_smooth = True
F.export(c, F.OUT); print("THING soft_cloud", sum(len(p.vertices) - 2 for p in c.data.polygons), "tris"); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(F.ROOT, "art_source", "games", "work", "games_things.blend"), compress=True)
