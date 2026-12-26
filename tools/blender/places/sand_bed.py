# The bed of wet sand in which the child writes (sand_trace.gd), seen from above:
# blender -b --python sand_bed.py   -> assets/premium/ui/play/T_SandBed.webp (with alpha)
import bpy, bmesh, math, os, random
from mathutils import Vector, noise
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = os.path.join(ROOT, "assets/premium/ui/play/T_SandBed.webp")
W, H = 7.8, 6.6        # the bed of sand_trace.gd (780 x 660)



random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene


def mat(name, build):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    build(nt, nt.nodes["Principled BSDF"])
    return m


def edge(x, y):
    """1 in the middle, 0 at the ragged rim."""
    a = math.atan2(y / H, x / W)
    n = noise.noise(Vector((math.cos(a) * 1.6, math.sin(a) * 1.6, 3.1))) * .13 + noise.noise(Vector((math.cos(a) * 6, math.sin(a) * 6, 1.7))) * .035
    r = ((abs(x) / (W / 2)) ** 5 + (abs(y) / (H / 2)) ** 5) ** .2
    return max(0.0, min(1.0, (.915 + n - r) / .11))


def height(x, y):
    e = edge(x, y)
    e = e * e * (3 - 2 * e)
    warp = noise.noise(Vector((x * .30, y * .30, 5))) * 1.7
    ripple = math.sin((y * 1.0 + x * .22 + warp) * 4.6)
    calm = min(1.0, max(0.0, ((x / (W * .5)) ** 2 + (y / (H * .5)) ** 2 - .18) / .5))   # flat where the letter stands
    h = .34 * e
    h += (.008 + .034 * calm) * ripple * e
    h += .05 * noise.noise(Vector((x * .8, y * .8, 0))) * e
    h += .010 * noise.noise(Vector((x * 7, y * 7, 2))) + .006 * noise.noise(Vector((x * 19, y * 19, 4)))
    return h


nx = 560
ny = int(nx * H / W)
bm = bmesh.new()
grid = [[bm.verts.new((x := (i / nx - .5) * W * 1.0, y := (j / ny - .5) * H * 1.0, height(x, y))) for i in range(nx + 1)] for j in range(ny + 1)]
for j in range(ny):
    for i in range(nx):
        q = (grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i])
        if max(edge(v.co.x, v.co.y) for v in q) > .02:
            bm.faces.new(q).smooth = True
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
me = bpy.data.meshes.new("sand"); bm.to_mesh(me); bm.free()
sand = bpy.data.objects.new("sand", me); sc.collection.objects.link(sand)


def sand_look(nt, bsdf):
    N, L = nt.nodes, nt.links
    co = N.new("ShaderNodeTexCoord")
    big, fine, dots = (N.new("ShaderNodeTexNoise") for _ in range(3))
    for n, s, d in ((big, .55, 4), (fine, 60, 2), (dots, 34, 1)):
        n.inputs["Scale"].default_value = s; n.inputs["Detail"].default_value = d
        L.new(co.outputs["Object"], n.inputs["Vector"])
    ramp = N.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = .32; ramp.color_ramp.elements[0].color = (.60, .37, .17, 1)
    ramp.color_ramp.elements[1].position = .68; ramp.color_ramp.elements[1].color = (.82, .58, .31, 1)
    L.new(big.outputs["Fac"], ramp.inputs["Fac"])
    speck = N.new("ShaderNodeValToRGB")
    speck.color_ramp.elements[0].position = .30; speck.color_ramp.elements[0].color = (.52, .42, .34, 1)
    speck.color_ramp.elements[1].position = .42; speck.color_ramp.elements[1].color = (1, 1, 1, 1)
    L.new(dots.outputs["Fac"], speck.inputs["Fac"])
    mix = N.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs["Factor"].default_value = .55
    L.new(ramp.outputs["Color"], mix.inputs[6]); L.new(speck.outputs["Color"], mix.inputs[7])
    L.new(mix.outputs[2], bsdf.inputs["Base Color"])
    bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = .55; bump.inputs["Distance"].default_value = .03
    L.new(fine.outputs["Fac"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    bsdf.inputs["Roughness"].default_value = .85


me.materials.append(mat("sand", sand_look))


def plain(name, colour, rough=.5):
    def b(nt, bsdf):
        bsdf.inputs["Base Color"].default_value = (*colour, 1); bsdf.inputs["Roughness"].default_value = rough
    return mat(name, b)


stones = [plain("s%d" % i, c, .45) for i, c in enumerate([(.42, .40, .38), (.55, .47, .38), (.30, .30, .33), (.70, .63, .54)])]
shell = [plain("shell%d" % i, c, .35) for i, c in enumerate([(.93, .78, .66), (.95, .88, .78), (.88, .62, .52)])]


def rim_place():
    while True:
        x, y = random.uniform(-.5, .5) * W, random.uniform(-.5, .5) * H
        r = max(abs(x) / (W / 2), abs(y) / (H / 2))
        if .70 < r and edge(x, y) > .25:
            return x, y


def add(me_, m, at, scale, turn):
    o = bpy.data.objects.new(me_.name, me_); o.data.materials.clear(); o.data.materials.append(m)
    o.location, o.scale, o.rotation_euler = at, scale, turn
    sc.collection.objects.link(o)


for i in range(120):
    b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=3, radius=1)
    seed = random.random() * 50
    for v in b.verts:
        v.co *= 1 + .22 * noise.noise(v.co * 1.1 + Vector((seed, 0, 0)))
    for f in b.faces: f.smooth = True
    m_ = bpy.data.meshes.new("stone"); b.to_mesh(m_); b.free()
    x, y = rim_place(); s = random.choice([.035, .05, .06, .09, .13]) * random.uniform(.8, 1.2)
    add(m_, random.choice(stones), (x, y, height(x, y) + s * .15), (s, s * random.uniform(.7, 1), s * .6), (0, 0, random.random() * 6))
for i in range(11):   # fan shells
    b = bmesh.new(); n = 60; rows = 14
    vs = [[b.verts.new((math.sin(a := (k / n - .5) * 2.5) * (r := (j + .25) / rows) * (1 + .05 * math.cos(k / n * 11 * 2 * math.pi) * r), math.cos(a) * r, .34 * math.sin(math.pi * min(1, r * .92)) + .035 * math.cos(k / n * 11 * 2 * math.pi) * r)) for k in range(n + 1)] for j in range(rows + 1)]
    for j in range(rows):
        for k in range(n):
            b.faces.new((vs[j][k], vs[j + 1][k], vs[j + 1][k + 1], vs[j][k + 1])).smooth = True
    m_ = bpy.data.meshes.new("shell"); b.to_mesh(m_); b.free()
    x, y = rim_place(); s = random.uniform(.17, .30)
    add(m_, random.choice(shell), (x, y, height(x, y) + .01), (s, s, s), (random.uniform(-.2, .2), random.uniform(-.2, .2), random.random() * 6.3))

sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.4; sun.data.angle = .06; sun.data.color = (1, .93, .80)
sun.rotation_euler = (math.radians(50), math.radians(-34), 0); sc.collection.objects.link(sun)
w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.72, .84, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75; sc.world = w
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); cam.data.type = "ORTHO"; cam.data.ortho_scale = max(W, H); cam.location = (0, 0, 10); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x = 1024; sc.render.resolution_y = round(1024 * H / W); sc.render.resolution_percentage = 100
sc.render.image_settings.file_format = "WEBP"; sc.render.image_settings.color_mode = "RGBA"; sc.render.image_settings.quality = 88
sc.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print("SAVED", OUT)
