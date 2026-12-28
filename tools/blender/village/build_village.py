"""blender -b --python tools/blender/village/build_village.py -- [names|all] [export] [render=<folder>] [size=720]"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import kit as K
import buildings, props, places, garage, house, keepsakes, stage1, bridge, kites, post, sweets, works, reading, city, town, town_things, town_words, coral, bamboo, valley, gears, sails, glow, cloud, invent

MODELS = {}
for mod in (buildings, props, places, garage, house, keepsakes, stage1, bridge, kites, post, sweets, works, reading, city, town, town_things, town_words, coral, bamboo, valley, gears, sails, glow, cloud, invent):
    for n in getattr(mod, "ALL", [k for k in vars(mod) if callable(vars(mod)[k]) and getattr(vars(mod)[k], "__module__", "") == mod.__name__]):
        MODELS[n] = getattr(mod, n)


def stage(size):
    sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = sc.render.resolution_y = size; sc.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .76, .92, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.85
    l = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); l.data.energy = 3.1; l.data.color = (1, .93, .80); l.data.angle = 0.05; l.rotation_euler = (0.85, 0.10, -0.65); sc.collection.objects.link(l)
    c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); c.data.lens = 60; sc.collection.objects.link(c); sc.camera = c
    g = bpy.data.meshes.new('g'); g.from_pydata([(-60, -60, 0), (60, -60, 0), (60, 60, 0), (-60, 60, 0)], [], [(0, 1, 2, 3)]); go = bpy.data.objects.new('g', g); sc.collection.objects.link(go)
    mt = bpy.data.materials.new('grass'); mt.use_nodes = True; mt.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.20, .42, .10, 1); mt.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 1; g.materials.append(mt)
    return sc


def main():
    args = sys.argv[sys.argv.index("--") + 1:]; names = [a for a in args if a in MODELS] or list(MODELS); out = next((a[7:] for a in args if a.startswith("render=")), None); size = int(next((a[5:] for a in args if a.startswith("size=")), 720))
    for n in names:
        for low in ((False, True) if n in LOWS else (False,)):
            t = time.time(); K.reset(); m = MODELS[n](low) if n in LOWS else MODELS[n](); getattr(m, 'baked', False) or m.bake(rays=20 if low else 28)
            ob = K.export(m) if "export" in args else m.build(); print("BUILT %-18s %6d tris  %.1fs" % (m.name, m.tris(), time.time() - t), flush=True)
            if out:
                sc = stage(size); pts = [Vector(v) for v in m.v]; lo = Vector(map(min, zip(*pts))); hi = Vector(map(max, zip(*pts))); c = (lo + hi) / 2; r = (hi - lo).length
                sc.camera.location = c + Vector((0.55 if "turn" not in args else -0.6, -1, 0.42)).normalized() * r * 1.75; sc.camera.rotation_euler = (c - sc.camera.location).to_track_quat('-Z', 'Y').to_euler(); sc.camera.data.clip_end = 500
                os.makedirs(out, exist_ok=True); sc.render.filepath = os.path.join(out, m.name + ".png"); bpy.ops.render.render(write_still=True)
            if "export" in args and not low:
                os.makedirs(K.WORK, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.WORK, m.name + ".blend"), compress=True)


LOWS = {"road_bridge", "letter_gate", "letter_gate_water", "letter_gate_sky", "letter_badge", "isle_1", "isle_2", "isle_3", "isle_4", "isle_5", "isle_6", "isle_7", "library", "lighthouse", "tea_mound", "windmill", "mosque", "maktab", "station", "ferris_stand", "ferris_wheel", "shop_tea", "shop_grocery", "house_tin_a", "house_tin_b", "house_tin_c", "house_tin_d", "house_mud_a", "house_mud_b", "fair_tent", "stall", "stall_b", "stall_c", "bridge_bamboo", "nouka", "sail_boat"}
main()
