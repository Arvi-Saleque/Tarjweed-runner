# A smooth wooden signboard, seen from above: here the child paints a letter (wood_trace.gd).
# blender -b --python wood_bed.py -> assets/premium/ui/play/T_WoodBed.webp (with alpha)
import bpy, bmesh, math, os
from mathutils import Vector
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../..")); OUT = os.path.join(ROOT, "assets/premium/ui/play/T_WoodBed.webp"); W, H = 7.8, 6.6
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene


def wood(name, dark, light, scale, seed):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; N, K = nt.nodes, nt.links; b = N["Principled BSDF"]; b.inputs["Roughness"].default_value = .5
    co = N.new("ShaderNodeTexCoord"); mp = N.new("ShaderNodeMapping"); mp.inputs["Location"].default_value = (seed, seed * 2.3, 0); mp.inputs["Scale"].default_value = (.35, 2.6, 1); K.new(co.outputs["Object"], mp.inputs["Vector"])
    w = N.new("ShaderNodeTexNoise"); w.inputs["Scale"].default_value = scale; w.inputs["Detail"].default_value = 6; w.inputs["Distortion"].default_value = 1.2; K.new(mp.outputs["Vector"], w.inputs["Vector"])
    r = N.new("ShaderNodeValToRGB"); r.color_ramp.elements[0].position = .34; r.color_ramp.elements[0].color = (*dark, 1); r.color_ramp.elements[1].position = .66; r.color_ramp.elements[1].color = (*light, 1); K.new(w.outputs["Fac"], r.inputs["Fac"]); K.new(r.outputs["Color"], b.inputs["Base Color"])
    f = N.new("ShaderNodeBump"); f.inputs["Strength"].default_value = .18; K.new(w.outputs["Fac"], f.inputs["Height"]); K.new(f.outputs["Normal"], b.inputs["Normal"]); return m


def slab(x, y, z, sx, sy, sz, m, bevel=.05, turn=0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); [setattr(v, "co", Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))) for v in bm.verts]; bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=4, affect='EDGES', profile=.6)
    me = bpy.data.meshes.new("s"); bm.to_mesh(me); bm.free(); me.materials.append(m)
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new("s", me); o.location = (x, y, z); o.rotation_euler = (0, 0, turn); sc.collection.objects.link(o)


h = (H - .95) / 5
for k in range(5): slab(0, -(H - .95) / 2 + h * (k + .5), .1, W - .8, h - .012, .2, wood("p%d" % k, (.66, .42, .20), (.86, .62, .36), 2.2, k * 3.7), .022)
D = wood("frame", (.24, .10, .035), (.42, .20, .08), 2.6, 9)
for s in (-1, 1): slab(0, s * (H / 2 - .27), .22, W - .2, .42, .42, D, .10); slab(s * (W / 2 - .32), 0, .24, H - .2, .42, .42, D, .10, math.pi / 2)
g = bpy.data.materials.new("gold"); g.use_nodes = True; b = g.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (.95, .62, .14, 1); b.inputs["Metallic"].default_value = .7; b.inputs["Roughness"].default_value = .3
for x in (-1, 1):
    for y in (-1, 1):
        q = bmesh.new(); bmesh.ops.create_uvsphere(q, u_segments=24, v_segments=12, radius=.13); me = bpy.data.meshes.new("n"); q.to_mesh(me); q.free(); me.materials.append(g); [setattr(p, "use_smooth", True) for p in me.polygons]; o = bpy.data.objects.new("n", me); o.location = (x * (W / 2 - .32), y * (H / 2 - .27), .45); o.scale = (1, 1, .55); sc.collection.objects.link(o)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.4; sun.data.angle = .06; sun.data.color = (1, .94, .84); sun.rotation_euler = (math.radians(44), math.radians(-30), 0); sc.collection.objects.link(sun)
w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.8, .88, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .8; sc.world = w
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); cam.data.type = "ORTHO"; cam.data.ortho_scale = W; cam.location = (0, 0, 10); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x = 1024; sc.render.resolution_y = round(1024 * H / W); sc.render.image_settings.file_format = "WEBP"; sc.render.image_settings.color_mode = "RGBA"; sc.render.image_settings.quality = 88; sc.render.filepath = OUT
bpy.ops.render.render(write_still=True); print("SAVED", OUT)
