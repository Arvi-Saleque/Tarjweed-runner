"""Little pictures of the game's own models, for what the board games draw on their sign (transparent PNG).
  blender -b --python tools/blender/games/sprites.py"""
import math, os
import bpy
from mathutils import Vector as V

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); P = os.path.join(ROOT, "assets", "premium"); OUT = os.path.join(P, "games")
T, W = "train/", "village/"
wheels = lambda xs: [(T + "wheel_small", (x, 0, .134), 1) for x in xs]
engine = [(T + "engine", (0, 0, 0), 1)] + [(T + "wheel_big", (x, 0, .194), 1) for x in (-.051, -.467, -.883)] + wheels((.716, .294)) + [(T + "rod_side", (-.467, -.56, .15), 1)]
SHEET = {"S_Engine": (engine, 256)}
for i, c in enumerate(("car_coach_red", "car_mango", "car_coach_blue", "car_flowers", "car_summer", "car_pots")): SHEET["S_Car%d" % i] = ([(W + c, (0, 0, 0), 1)] + wheels((-.42, .42)), 200)
SHEET["S_Door"] = ([(W + "secret_door", (0, 0, 0), 1)], 256); SHEET["S_DoorLeaf"] = ([(W + "secret_leaf", (0, 0, 0), 1)], 200); SHEET["S_Bridge"] = ([(W + "bridge_wood", (0, 0, 0), 1)], 512); SHEET["S_Rider"] = ([("vehicles/learning/jeep", (0, 0, 0), 1)], 256); SHEET["S_Stone"] = ([(W + "step_stone", (0, 0, 0), 1)], 128)


def material(atlas):
    m = bpy.data.materials.new("m"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .8; a = t.nodes.new("ShaderNodeVertexColor"); g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2; t.links.new(a.outputs[0], g.inputs[0])
    if atlas: i = t.nodes.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(os.path.join(P, "village", "T_Village.png"), check_existing=True); x = t.nodes.new("ShaderNodeMix"); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; t.links.new(g.outputs[0], x.inputs[6]); t.links.new(i.outputs[0], x.inputs[7]); t.links.new(x.outputs[2], b.inputs[0])
    else: t.links.new(g.outputs[0], b.inputs[0])
    return m


for name, (parts, width) in SHEET.items():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; obs = []
    for f, at, s in parts:
        b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(P, f + ".glb"))
        for o in [o for o in bpy.data.objects if o not in b4]:
            if "vehicles" in f and o.parent is None: o.rotation_mode = 'XYZ'; o.rotation_euler = (0, 0, math.pi / 2)
            if o.parent is None: o.location = V(o.location) + V(at)
            if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(material(f.startswith(W))); obs.append(o)
    bpy.context.view_layer.update(); Q = [o.matrix_world @ V(c) for o in obs for c in o.bound_box]; tilt = .20; up = V((0, math.sin(tilt), math.cos(tilt))); xs = [q.x for q in Q]; ys = [q.dot(up) for q in Q]; w, h = max(xs) - min(xs), max(ys) - min(ys); pad = 1.04
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; fwd = V((0, math.cos(tilt), -math.sin(tilt))); mid = V(((max(xs) + min(xs)) / 2, 0, 0)) + up * (max(ys) + min(ys)) / 2; c.location = mid - fwd * 20; c.rotation_euler = fwd.to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x = width; sc.render.resolution_y = max(8, round(width * h / w)); c.data.ortho_scale = max(w, h) * pad
    l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 3.0; l.rotation_euler = (.8, -.35, -.3); sc.collection.objects.link(l); wo = bpy.data.worlds.new('w'); sc.world = wo; wo.use_nodes = True; wo.node_tree.nodes['Background'].inputs[0].default_value = (.80, .86, .95, 1); wo.node_tree.nodes['Background'].inputs[1].default_value = .75
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True; sc.render.image_settings.color_mode = 'RGBA'; sc.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True); print("SPRITE", name, sc.render.resolution_x, sc.render.resolution_y)
