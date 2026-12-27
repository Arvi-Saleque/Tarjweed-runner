# A slab of soft wet clay in a frame of split bamboo, seen from above: here the child writes in clay (clay_trace.gd).
# blender -b --python clay_bed.py -> assets/premium/ui/play/T_ClayBed.webp (with alpha)
import bpy, bmesh, math, os, random
from mathutils import Vector, noise
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../..")); OUT = os.path.join(ROOT, "assets/premium/ui/play/T_ClayBed.webp"); W, H = 7.8, 6.6
random.seed(3); bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene


def mat(name, c, rough, spec=.5):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Specular IOR Level"].default_value = spec; return m


bm = bmesh.new(); nx, ny = 420, 340; g = []
for j in range(ny + 1):
    row = []
    for i in range(nx + 1):
        x, y = (i / nx - .5) * (W - .75), (j / ny - .5) * (H - .75); d = min((W - .75) / 2 - abs(x), (H - .75) / 2 - abs(y))
        h = .30 - .16 * math.exp(-d * 5) + .045 * noise.noise(Vector((x * .7, y * .7, 1))) + .018 * noise.noise(Vector((x * 2.6, y * 2.6, 4))) + .004 * noise.noise(Vector((x * 16, y * 16, 2)))
        row.append(bm.verts.new((x, y, h)))
    g.append(row)
for j in range(ny):
    for i in range(nx): bm.faces.new((g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i])).smooth = True
me = bpy.data.meshes.new("clay"); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new("clay", me); sc.collection.objects.link(o)
m = mat("clay", (.50, .26, .14), .38, .55); nt = m.node_tree; t = nt.nodes.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = 1.4; t.inputs["Detail"].default_value = 5; r = nt.nodes.new("ShaderNodeValToRGB"); r.color_ramp.elements[0].position = .32; r.color_ramp.elements[0].color = (.40, .19, .10, 1); r.color_ramp.elements[1].position = .70; r.color_ramp.elements[1].color = (.60, .33, .18, 1)
co = nt.nodes.new("ShaderNodeTexCoord"); nt.links.new(co.outputs["Object"], t.inputs["Vector"]); nt.links.new(t.outputs["Fac"], r.inputs["Fac"]); nt.links.new(r.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"]); me.materials.append(m)
cane = [mat("c%d" % i, c, .42) for i, c in enumerate([(.50, .56, .16), (.60, .60, .20), (.42, .48, .13)])]; knot = mat("knot", (.36, .36, .10), .5); rope = mat("rope", (.74, .56, .30), .85)


def rod(a, b, r_, m_, n=20):
    a, b = Vector(a), Vector(b); me_ = bpy.data.meshes.new("rod"); q = bmesh.new(); bmesh.ops.create_cone(q, segments=n, radius1=r_, radius2=r_, depth=(b - a).length, cap_ends=True); q.to_mesh(me_); q.free()
    for p in me_.polygons: p.use_smooth = True
    me_.materials.append(m_); ob = bpy.data.objects.new("rod", me_); ob.location = (a + b) / 2; ob.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler(); sc.collection.objects.link(ob)


x0, y0 = W / 2 - .30, H / 2 - .30
for k, (a, b) in enumerate((((-x0 - .22, y0, .30), (x0 + .22, y0, .30)), ((-x0 - .22, -y0, .30), (x0 + .22, -y0, .30)), ((-x0, -y0 - .22, .46), (-x0, y0 + .22, .46)), ((x0, -y0 - .22, .46), (x0, y0 + .22, .46)))):
    rod(a, b, .155, cane[k % 3])
    for f in (.17, .39, .62, .84): c = Vector(a).lerp(Vector(b), f + .02 * math.sin(k * 3 + f * 9)); d = (Vector(b) - Vector(a)).normalized() * .025; rod(c - d, c + d, .170, knot)
for sx in (-1, 1):
    for sy in (-1, 1):
        for q in range(-2, 3):
            rod((sx * x0 - .24, sy * y0 - .24 + .05 * q, .62), (sx * x0 + .24, sy * y0 + .24 + .05 * q, .62), .034, rope, 10); rod((sx * x0 - .24, sy * y0 + .24 + .05 * q, .66), (sx * x0 + .24, sy * y0 - .24 + .05 * q, .66), .034, rope, 10)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.6; sun.data.angle = .06; sun.data.color = (1, .92, .78); sun.rotation_euler = (math.radians(46), math.radians(-32), 0); sc.collection.objects.link(sun)
w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.78, .86, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .8; sc.world = w
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); cam.data.type = "ORTHO"; cam.data.ortho_scale = W; cam.location = (0, 0, 10); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x = 1024; sc.render.resolution_y = round(1024 * H / W); sc.render.image_settings.file_format = "WEBP"; sc.render.image_settings.color_mode = "RGBA"; sc.render.image_settings.quality = 88; sc.render.filepath = OUT
bpy.ops.render.render(write_still=True); print("SAVED", OUT)
