"""blender -b --python tools/blender/nature/build_nature.py -- [names|all] [export] [sheet=<file.png>] [low]"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector
import plants as P, land, map_land

args = sys.argv[sys.argv.index("--") + 1:]; ONE = [land.home_land, land.home_water] + map_land.ALL; table = {f.__name__: f for f in P.ALL + ONE}; names = [a for a in args if a in table] or list(table); sheet = next((a[6:] for a in args if a.startswith("sheet=")), None)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
obs = []
for n in names:
    for low in ((False,) if table[n] in ONE else (False, True) if "export" in args else ("low" in args,)):
        p = table[n](low); print("BUILT %-18s %5d tris" % (p.name, p.tris()), flush=True)
        if not p.tris(): continue                                             # a section without water
        ob = p.build()
        if "export" in args:
            os.makedirs(P.OUT, exist_ok=True); bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
            bpy.ops.export_scene.gltf(filepath=os.path.join(P.OUT, p.name + ".glb"), export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)
        if not low or "low" in args: obs.append(ob)
if "export" in args and not names[0].startswith("map_"): os.makedirs(P.WORK, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(P.WORK, "nature.blend" if len(names) == len(table) else "nature_part.blend"), compress=True)
if sheet:
    sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .78, .95, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .85
    l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 3; l.data.color = (1, .95, .86); l.rotation_euler = (.75, .1, -.7); sc.collection.objects.link(l); cols = 5 if len(obs) > 8 else 4; rows = (len(obs) + cols - 1) // cols
    for i, ob in enumerate(obs):
        pts = [Vector(c) for c in ob.bound_box]; lo = Vector(map(min, zip(*pts))); hi = Vector(map(max, zip(*pts))); k = 2 / max(hi - lo); ob.scale = (k,) * 3; ob.location = Vector((i % cols * 2.4, 0, -(i // cols) * 2.5)) - (lo + hi) / 2 * k
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; c.data.clip_end = 200; c.data.ortho_scale = max(cols * 2.4, rows * 2.5); c.location = ((cols - 1) * 1.2, -40, -(rows - 1) * 1.25 + 40 * math.tan(.32)); c.rotation_euler = (math.pi / 2 - .32, 0, 0); sc.render.resolution_x = cols * 300; sc.render.resolution_y = int(rows * 312); sc.render.filepath = sheet; bpy.ops.render.render(write_still=True)
