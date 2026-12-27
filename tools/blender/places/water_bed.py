# Clear shallow water between lotus leaves, seen from above: here the child writes with light
# (water_trace.gd). blender -b --python water_bed.py -> assets/premium/ui/play/T_WaterBed.webp (with alpha)
# The water's own colour is blue-green on purpose: the shader moves and lights only what is blue-green.
import bpy, bmesh, math, os, random
from mathutils import Vector, noise
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../..")); OUT = os.path.join(ROOT, "assets/premium/ui/play/T_WaterBed.webp")
W, H = 7.8, 6.6
random.seed(5)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene


def plain(name, colour, rough=.5, build=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*colour, 1); b.inputs["Roughness"].default_value = rough
    if build: build(m.node_tree, b)
    return m


def link(name, bm, m, at=(0, 0, 0), s=(1, 1, 1), r=(0, 0, 0), smooth=True):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(m)
    for p in me.polygons: p.use_smooth = smooth
    o = bpy.data.objects.new(name, me); o.location, o.scale, o.rotation_euler = at, s, r; sc.collection.objects.link(o); return o


def radius(a):   # the pool's edge, round and a little ragged
    return 1.0 + .030 * math.sin(3 * a + .6) + .022 * math.sin(5 * a + 2) + .012 * math.sin(11 * a)


# the pool: a disc of sand below, tinted by the water over it
bm = bmesh.new(); rings = 60; n = 180; rows = []
for j in range(rings + 1):
    k = j / rings; row = []
    for i in range(n):
        a = math.tau * i / n; q = (abs(math.cos(a)) ** 4 + abs(math.sin(a)) ** 4) ** -.25; r = k * radius(a) * q * .90
        x, y = r * math.cos(a) * W / 2, r * math.sin(a) * H / 2
        row.append(bm.verts.new((x, y, -.35 + .33 * k ** 7 + .035 * noise.noise(Vector((x * .9, y * .9, 1))) + .010 * noise.noise(Vector((x * 5, y * 5, 2))))))
    rows.append(row)
for j in range(rings):
    for i in range(n):
        if j == 0: continue
        bm.faces.new((rows[j][i], rows[j + 1][i], rows[j + 1][(i + 1) % n], rows[j][(i + 1) % n]))
c = bm.verts.new((0, 0, -.35)); [bm.faces.new((c, rows[1][i], rows[1][(i + 1) % n])) for i in range(n)]


def water(nt, b):
    N, L = nt.nodes, nt.links; co = N.new("ShaderNodeTexCoord"); t = N.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = .8; t.inputs["Detail"].default_value = 5; L.new(co.outputs["Object"], t.inputs["Vector"])
    ramp = N.new("ShaderNodeValToRGB"); e = ramp.color_ramp.elements; e[0].position = .34; e[0].color = (.035, .33, .34, 1); e[1].position = .68; e[1].color = (.12, .52, .48, 1); L.new(t.outputs["Fac"], ramp.inputs["Fac"])
    g = N.new("ShaderNodeNewGeometry"); s = N.new("ShaderNodeSeparateXYZ"); L.new(g.outputs["Position"], s.inputs["Vector"]); r = N.new("ShaderNodeMapRange"); r.inputs["From Min"].default_value = -.30; r.inputs["From Max"].default_value = -.10; L.new(s.outputs["Z"], r.inputs["Value"])
    m = N.new("ShaderNodeMix"); m.data_type = "RGBA"; L.new(r.outputs["Result"], m.inputs["Factor"]); L.new(ramp.outputs["Color"], m.inputs[6]); m.inputs[7].default_value = (.40, .70, .56, 1); L.new(m.outputs[2], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .9


link("pool", bm, plain("water", (0, .4, .4), .9, water))
peb = [plain("p%d" % i, c_, .6) for i, c_ in enumerate([(.10, .40, .40), (.16, .46, .42), (.07, .30, .33), (.24, .52, .45)])]
for i in range(150):
    a = random.random() * math.tau; k = random.uniform(.55, .93); q = (abs(math.cos(a)) ** 4 + abs(math.sin(a)) ** 4) ** -.25; x, y = k * q * .88 * math.cos(a) * W / 2, k * q * .88 * math.sin(a) * H / 2; s = random.uniform(.03, .09)
    b_ = bmesh.new(); bmesh.ops.create_icosphere(b_, subdivisions=2, radius=1); link("peb", b_, random.choice(peb), (x, y, -.30 + .25 * k ** 7), (s, s * random.uniform(.6, 1), s * .5), (0, 0, random.random() * 6))


def leafy(nt, b):
    N, L = nt.nodes, nt.links; v = N.new("ShaderNodeVertexColor"); v.layer_name = "Col"; L.new(v.outputs["Color"], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .42


leaf_m = plain("leaf", (.2, .6, .2), .4, leafy); dew = plain("dew", (.92, 1, 1), .05); petal = plain("petal", (.95, .42, .60), .5, leafy); heart = plain("heart", (1, .76, .16), .5)


def leaf(x, y, z, r, turn):
    b_ = bmesh.new(); lay = b_.loops.layers.color.new("Col"); n = 72; R = [0, .15, .35, .55, .75, .9, 1]; P = []
    for j, k in enumerate(R):
        P.append([b_.verts.new((r * k * (1 + .03 * math.sin(5 * a + turn) * k) * math.cos(a), r * k * (1 + .03 * math.sin(5 * a + turn) * k) * math.sin(a), r * (.10 * k ** 7 + (.035 * math.sin(6 * a) + .02 * math.sin(13 * a)) * k ** 5 - .012 * abs(math.sin(a * 6.5)) * (1 - k)))) for a in (.09 + (math.tau - .18) * i / n for i in range(n + 1))])
    for j in range(len(R) - 1):
        for i in range(n):
            vs = (P[j][i], P[j + 1][i], P[j + 1][i + 1], P[j][i + 1])
            if j == 0: vs = (P[0][i], P[1][i], P[1][i + 1])
            f = b_.faces.new(vs)
            for l in f.loops:
                kk = R[j + 1] if l.vert in P[j + 1] else R[j]; ii = P[j + 1].index(l.vert) if l.vert in P[j + 1] else (P[j].index(l.vert) if l.vert in P[j] else 0); ve = max(0, math.cos(ii / n * 13 * math.tau)) ** 8 * (1 - .4 * kk); base = [(.30, .62, .10), (.055, .33, .055)]; col = [base[0][q] * (1 - kk) + base[1][q] * kk for q in range(3)]; col = [cc * (1 - .55 * ve) + d_ * .55 * ve for cc, d_ in zip(col, (.46, .76, .22))]; l[lay] = (*col, 1)
    link("leaf", b_, leaf_m, (x, y, z), (1, 1, 1), (random.uniform(-.05, .05), random.uniform(-.05, .05), turn))
    for i in range(7):
        a, k = random.random() * math.tau, random.uniform(.35, .9); d_ = bmesh.new(); bmesh.ops.create_icosphere(d_, subdivisions=3, radius=1); s = r * random.uniform(.025, .055); link("dew", d_, dew, (x + r * k * math.cos(a), y + r * k * math.sin(a), z + r * .10 * k ** 7 + s * .4), (s, s, s * .7))


def lotus(x, y, z, r):
    for ring, (count, lean, long) in enumerate(((9, 1.05, 1.0), (8, .72, .86), (6, .36, .66))):
        for i in range(count):
            b_ = bmesh.new(); lay = b_.loops.layers.color.new("Col"); vs = []
            for u in range(9):
                t = u / 8; w = .30 * math.sin(math.pi * min(1, t * .92 + .06)) ** .8
                vs.append([b_.verts.new((w * s, t * long * math.sin(lean * (1.1 - .3 * t)), t * long * math.cos(lean * (1.1 - .3 * t)) + .10 * abs(s) * w * 3)) for s in (-1, -.5, 0, .5, 1)])
            for u in range(8):
                for s in range(4):
                    f = b_.faces.new((vs[u][s], vs[u][s + 1], vs[u + 1][s + 1], vs[u + 1][s]))
                    for l in f.loops: t = l.vert.co.length / long; l[lay] = (1.0, .82 - .55 * t, .86 - .40 * t, 1)
            link("petal", b_, petal, (x, y, z), (r, r, r), (0, 0, math.tau * (i + .5 * ring) / count))
    b_ = bmesh.new(); bmesh.ops.create_uvsphere(b_, u_segments=20, v_segments=10, radius=1); link("heart", b_, heart, (x, y, z + r * .12), (r * .22, r * .22, r * .16))


for x, y, r, t in ((-3.05, 2.55, .82, .4), (-3.45, 1.35, .56, 2.2), (-1.95, 2.95, .50, 4.2), (3.10, 2.55, .66, 1.2), (3.45, -1.5, .60, 2.8), (3.00, -2.55, .85, 5.2), (1.75, -2.95, .52, .9), (-3.25, -2.45, .72, 3.4), (-3.55, -1.35, .42, .2), (.55, 3.05, .40, 2.6)): leaf(x, y, .02 + .01 * r, r, t)
lotus(-2.45, 2.25, .08, .62); lotus(3.35, 1.75, .06, .52); lotus(2.35, -2.35, .10, .66)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.6; sun.data.angle = .05; sun.data.color = (1, .95, .84); sun.rotation_euler = (math.radians(38), math.radians(-26), 0); sc.collection.objects.link(sun)
w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.75, .88, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75; sc.world = w
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); cam.data.type = "ORTHO"; cam.data.ortho_scale = W; cam.location = (0, 0, 10); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"
sc.render.resolution_x = 1024; sc.render.resolution_y = round(1024 * H / W); sc.render.image_settings.file_format = "WEBP"; sc.render.image_settings.color_mode = "RGBA"; sc.render.image_settings.quality = 88; sc.render.filepath = OUT
bpy.ops.render.render(write_still=True); print("SAVED", OUT)
