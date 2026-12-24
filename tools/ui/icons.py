"""Pictures for the three places on Home and the small doors of the mission map, taken of
real models in Blender: the open book (Quaternius, CC0), the game's own kite, a ball and a
map; the game's own treasure chest, a village home and the flag of the running field.

    python tools/ui/icons.py ["path/to/blender.exe"]

Writes tools/ui/icons/{book,map,kite,chest,home,field}.png; tools/ui/kit.py packs them.
"""
import math
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TMP = os.path.join(os.environ.get("TEMP", "/tmp"), "ui_icons")
BOOK = ROOT + "/art_source/people/downloads/poly_pizza/book_open.glb"
KITE = ROOT + "/assets/premium/village/kite_gold.glb"


def paint():
    """The printed pages, the map and the ball's stripes."""
    from PIL import Image, ImageDraw
    os.makedirs(TMP, exist_ok=True)
    im = Image.new("RGBA", (1000, 700), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    g, dark = (0, 150, 94, 255), (0, 106, 68, 255)
    # left page: a little maktab with its dome; right page: lines to read
    d.rounded_rectangle([120, 400, 430, 560], 14, fill=g)
    d.pieslice([165, 205, 385, 470], 180, 360, fill=g)
    d.rectangle([165, 335, 385, 405], fill=g)
    d.line([275, 215, 275, 160], fill=dark, width=14)
    d.ellipse([257, 140, 293, 176], fill=(255, 190, 50, 255))
    d.rectangle([145, 388, 405, 412], fill=dark)
    for x in (170, 250, 330):
        d.pieslice([x, 445, x + 56, 515], 180, 360, fill=(255, 246, 223, 255))
        d.rectangle([x, 480, x + 56, 560], fill=(255, 246, 223, 255))
    for i, w in enumerate((290, 250, 290, 210, 270)):
        d.rounded_rectangle([890 - w, 190 + i * 78, 890, 216 + i * 78], 13, fill=(76, 160, 120, 255))
    im.save(TMP + "/page.png")

    im = Image.new("RGB", (1000, 640), (250, 232, 190))
    d = ImageDraw.Draw(im)
    d.polygon([(640, 640), (690, 520), (800, 470), (780, 380), (1000, 300), (1000, 400), (870, 430), (880, 520), (780, 560), (760, 640)], fill=(70, 178, 226))
    for x, y, r in ((225, 175, 78), (300, 205, 60), (165, 215, 56), (690, 330, 62), (755, 350, 48)):
        d.ellipse([x - r, y - r * 0.72, x + r, y + r * 0.72], fill=(92, 182, 96))
    for x, y, r in ((215, 160, 40), (700, 318, 30)):
        d.ellipse([x - r, y - r * 0.7, x + r, y + r * 0.7], fill=(140, 208, 120))
    way = [(150, 520), (250, 470), (350, 500), (440, 440), (520, 360), (600, 250), (690, 190)]
    pts = []
    for (x0, y0), (x1, y1) in zip(way, way[1:]):
        pts += [(x0 + (x1 - x0) * i / 40, y0 + (y1 - y0) * i / 40) for i in range(40)]
    run = 0.0
    for a, b in zip(pts, pts[1:]):
        run += math.dist(a, b)
        if run % 62 < 38:
            d.ellipse([a[0] - 13, a[1] - 13, a[0] + 13, a[1] + 13], fill=(224, 58, 50))
    im.save(TMP + "/map.png")

    im = Image.new("RGB", (600, 60))
    d = ImageDraw.Draw(im)
    for i, c in enumerate(((226, 55, 62), (255, 246, 223), (22, 143, 213), (255, 190, 50), (255, 246, 223), (0, 150, 94))):
        d.rectangle([i * 100, 0, i * 100 + 99, 60], fill=c)
    im.save(TMP + "/ball.png")


def render():
    import bpy
    from mathutils import Matrix, Vector

    def mat(color=None, image=None, rough=0.45, alpha=False):
        m = bpy.data.materials.new("m")
        m.use_nodes = True
        p = m.node_tree.nodes["Principled BSDF"]
        p.inputs["Roughness"].default_value = rough
        if image:
            t = m.node_tree.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(TMP + "/" + image)
            m.node_tree.links.new(t.outputs[0], p.inputs[0])
            if alpha:
                m.node_tree.links.new(t.outputs[1], p.inputs["Alpha"])
        else:
            p.inputs[0].default_value = [((c + 0.055) / 1.055) ** 2.4 for c in color] + [1]
        return m

    def fresh():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        s = bpy.context.scene
        s.render.engine = "CYCLES"
        s.cycles.samples = 96
        s.cycles.use_denoising = True
        s.render.film_transparent = True
        s.render.resolution_x = s.render.resolution_y = 560
        s.view_settings.view_transform = "Standard"
        w = bpy.data.worlds.new("w")
        s.world = w
        w.use_nodes = True
        w.node_tree.nodes["Background"].inputs[0].default_value = (0.86, 0.92, 1, 1)
        w.node_tree.nodes["Background"].inputs[1].default_value = 0.62
        for at, size, power in (((-3, -4, 5), 2.2, 300), ((4, -3, 1), 3, 60)):
            l = bpy.data.objects.new("l", bpy.data.lights.new("l", "AREA"))
            l.data.energy, l.data.size = power, size
            l.location = at
            l.rotation_euler = (-Vector(at)).to_track_quat("-Z", "Y").to_euler()
            s.collection.objects.link(l)
        c = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
        c.data.type = "ORTHO"
        c.location = (0, -6, 0)
        c.rotation_euler = (math.pi / 2, 0, 0)
        s.collection.objects.link(c)
        s.camera = c
        return s

    def shot(s, name, width, mid=(0, 0)):
        s.camera.data.ortho_scale = width
        s.camera.location.x, s.camera.location.z = mid
        s.render.filepath = HERE + "/icons/" + name + ".png"
        bpy.ops.render.render(write_still=True)

    def glb(path):
        old = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path)
        return [o for o in bpy.data.objects if o not in old and o.type == "MESH"][0]

    def new(name, verts, faces, uvs, m, smooth=True):
        me = bpy.data.meshes.new(name)
        me.from_pydata(verts, [], faces)
        lay = me.uv_layers.new()
        for poly in me.polygons:
            poly.use_smooth = smooth
            for li in poly.loop_indices:
                lay.data[li].uv = uvs[me.loops[li].vertex_index]
        me.materials.append(m)
        o = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(o)
        return o

    # The book, opened towards us, leaning back a little.
    s = fresh()
    turn = Matrix.Rotation(math.radians(90 - 20), 4, "X")
    o = glb(BOOK)
    for i, sl in enumerate(o.material_slots):
        n = sl.material.name
        sl.material = mat((1.0, 0.965, 0.875)) if n.startswith("Beige") else mat((0.86, 0.22, 0.52)) if n.startswith("DarkRed") else mat((1.0, 0.75, 0.2), rough=0.3)
    o.matrix_world = turn @ o.matrix_world
    page = new("page", [turn @ Vector(v) for v in ((-0.44, -0.33, 0.086), (0.44, -0.33, 0.086), (0.44, 0.33, 0.086), (-0.44, 0.33, 0.086))], [(0, 1, 2, 3)],
               [(0, 0), (1, 0), (1, 1), (0, 1)], mat(image="page.png", alpha=True, rough=0.8), False)
    page.visible_shadow = False
    shot(s, "book", 1.02)

    # The map: one sheet, rolled up at both ends.
    s = fresh()
    left = [(-0.42 + (0.05 + 0.035 * i / 36) * math.cos(math.radians(430 - 340 * i / 36)), -0.085 + (0.05 + 0.035 * i / 36) * math.sin(math.radians(430 - 340 * i / 36))) for i in range(37)]
    mid = [(-0.42 + 0.84 * i / 12, 0.0 + 0.012 * math.sin(math.pi * i / 12)) for i in range(1, 12)]
    prof = left + mid + [(-x, y) for x, y in reversed(left)]
    n = len(prof)
    verts, uvs = [], []
    for z, v in ((-0.31, 0), (0.31, 1)):
        for i, (x, y) in enumerate(prof):
            verts.append((x, y, z))
            uvs.append((min(max((x + 0.40) / 0.80, 0.001), 0.999) if len(left) <= i < n - len(left) else (0.002 if i < n / 2 else 0.998), v))
    faces = [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)]
    sheet = new("map", verts, faces, uvs, mat(image="map.png", rough=0.7))
    sol = sheet.modifiers.new("s", "SOLIDIFY")
    sol.thickness = 0.012
    # the pin where the way ends
    red = mat((0.90, 0.16, 0.18), rough=0.25)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=0.075, location=(0.17, -0.10, 0.22))
    bpy.context.object.data.materials.append(red)
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_cone_add(vertices=32, radius1=0.066, radius2=0.004, depth=0.15, location=(0.17, -0.10, 0.125), rotation=(math.pi, 0, 0))
    bpy.context.object.data.materials.append(red)
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=0.032, location=(0.17, -0.165, 0.225))
    bpy.context.object.data.materials.append(mat((1, 1, 1), rough=0.3))
    bpy.ops.object.shade_smooth()
    root = bpy.data.objects.new("root", None)
    s.collection.objects.link(root)
    for ob in list(s.collection.all_objects):
        if ob.type == "MESH":
            ob.parent = root
    root.rotation_euler = (math.radians(-8), math.radians(-3), 0)
    shot(s, "map", 1.10)

    # The kite, flying, with a ball under it.
    s = fresh()
    o = glb(KITE)
    o.parent = None
    for m in o.data.materials:   # brighter than under the village sun
        t = m.node_tree
        p = t.nodes["Principled BSDF"]
        link = p.inputs[0].links[0]
        hue = t.nodes.new("ShaderNodeHueSaturation")
        hue.inputs["Saturation"].default_value, hue.inputs["Value"].default_value = 1.9, 1.05
        t.links.new(link.from_socket, hue.inputs["Color"])
        t.links.new(hue.outputs[0], p.inputs[0])
    o.matrix_world = Matrix.Translation((0.09, 0, 0.19)) @ Matrix.Rotation(math.radians(-16), 4, "Y") @ Matrix.Rotation(math.radians(-8), 4, "X") @ Matrix.Scale(0.92, 4)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=0.205, location=(0, 0, 0))
    b = bpy.context.object
    b.data.materials.append(mat(image="ball.png", rough=0.28))
    bpy.ops.object.shade_smooth()
    b.matrix_world = Matrix.Translation((-0.24, -0.3, -0.33)) @ Matrix.Rotation(math.radians(28), 4, "Y") @ Matrix.Rotation(math.radians(52), 4, "X") @ Matrix.Rotation(math.radians(20), 4, "Z")
    shot(s, "kite", 1.36, (0.02, -0.05))

    def dressed(path, atlas=None, at=(0, 0, 0), turn=0.0, size=1.0, bright=1.12, dye=None, open_=0.0):
        """A model of the game: its vertex colours, times the village's picture."""
        o = glb(path)
        m = bpy.data.materials.new("d")
        m.use_nodes = True
        t, p = m.node_tree, m.node_tree.nodes["Principled BSDF"]
        p.inputs["Roughness"].default_value = 0.5
        col, gam = t.nodes.new("ShaderNodeVertexColor"), t.nodes.new("ShaderNodeGamma")
        col.layer_name = o.data.color_attributes[0].name
        gam.inputs[1].default_value = 2.2
        t.links.new(col.outputs[0], gam.inputs[0])
        out = gam.outputs[0]
        if atlas:
            im, mx = t.nodes.new("ShaderNodeTexImage"), t.nodes.new("ShaderNodeMix")
            im.image = bpy.data.images.load(ROOT + "/assets/premium/village/T_Village.png", check_existing=True)
            mx.data_type, mx.blend_type = "RGBA", "MULTIPLY"
            mx.inputs[0].default_value = 1.0
            t.links.new(im.outputs[0], mx.inputs[6])
            t.links.new(out, mx.inputs[7])
            out = mx.outputs[2]
        hue = t.nodes.new("ShaderNodeHueSaturation")
        hue.inputs["Saturation"].default_value, hue.inputs["Value"].default_value = 1.25, bright
        t.links.new(out, hue.inputs["Color"])
        t.links.new(hue.outputs[0], p.inputs[0])
        o.data.materials.clear()
        o.data.materials.append(m if dye is None else mat(dye, rough=0.12))
        o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Rotation(open_, 4, "X") @ Matrix.Scale(size, 4) @ o.matrix_world
        return o

    def over(s, tilt, width, mid):
        """The eye a little above, looking down."""
        s.camera.location = (0, -30 * math.cos(tilt), 30 * math.sin(tilt))
        s.camera.rotation_euler = (math.pi / 2 - tilt, 0, 0)
        s.camera.data.ortho_scale = width
        s.camera.data.clip_end = 100
        s.camera.data.shift_x, s.camera.data.shift_y = mid[0] / width, mid[1] / width

    def mound(r, z=0.0):
        """A piece of green to stand on."""
        bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=r, location=(0, 0, z), scale=(1, 0.86, 0.16))
        bpy.context.object.data.materials.append(mat((0.42, 0.74, 0.26), rough=0.7))
        bpy.ops.object.shade_smooth()

    def suns(s, k):
        for o in s.objects:
            if o.type == "LIGHT":
                o.data.energy *= k * k
                o.data.size *= k
                o.location *= k

    TREASURE, VILLAGE = ROOT + "/assets/premium/treasure/", ROOT + "/assets/premium/village/"
    # The chest, open, with three jewels.
    s = fresh()
    base = dressed(TREASURE + "chest_base.glb", turn=0.35)
    top = max((base.matrix_world @ Vector(c)).z for c in base.bound_box)
    wide = max(base.dimensions)
    back = Matrix.Rotation(0.35, 4, "Z") @ Vector((0, 0.459, 0.7425))   # its hinge, as in the game
    dressed(TREASURE + "chest_lid.glb", at=back, turn=0.35, open_=-1.15)
    for i, (n, c) in enumerate(zip("abc", ((0.92, 0.12, 0.22), (0.10, 0.45, 0.95), (0.10, 0.72, 0.36)))):
        dressed(TREASURE + "jewel_%s.glb" % n, at=((i - 1) * wide * 0.22, -0.03 * wide, top * 0.96), turn=i * 0.9, size=0.85, dye=c)
    suns(s, wide)
    over(s, 0.42, wide * 1.55, (0, wide * 0.42))
    s.render.filepath = HERE + "/icons/chest.png"
    bpy.ops.render.render(write_still=True)
    # A home of the village.
    s = fresh()
    mound(4.0)
    dressed(VILLAGE + "house_tin_b.glb", True, at=(0, 0, 0.45), turn=0.42, size=1.0)
    dressed(VILLAGE + "flower_bed.glb", True, at=(1.9, -2.5, 0.35), turn=0.2, size=0.8)
    suns(s, 4.5)
    over(s, 0.36, 8.3, (0, 1.55))
    s.render.filepath = HERE + "/icons/home.png"
    bpy.ops.render.render(write_still=True)
    # The running field: its flag beside a sandy lane.
    s = fresh()
    mound(1.7)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=1.72, location=(0.30, -0.02, 0.012), rotation=(0, 0, -0.30), scale=(0.40, 0.84, 0.162))
    bpy.context.object.data.materials.append(mat((0.93, 0.74, 0.44), rough=0.8))
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.062, depth=2.6, location=(-0.85, 0.1, 1.45))
    bpy.context.object.data.materials.append(mat((0.96, 0.76, 0.30), rough=0.4))
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=0.12, location=(-0.85, 0.1, 2.80))
    bpy.context.object.data.materials.append(mat((1.0, 0.72, 0.10), rough=0.2))
    bpy.ops.object.shade_smooth()
    for colour, odd in (((0.92, 0.16, 0.18), 0), ((1.0, 0.98, 0.93), 1)):   # a waving flag of squares
        vs, fs = [], []
        for i in range(4):
            for j in range(3):
                if (i + j) % 2 != odd:
                    continue
                for a in range(6):
                    k = len(vs)
                    for x, z in ((i + a / 6, j), (i + (a + 1) / 6, j), (i + (a + 1) / 6, j + 1), (i + a / 6, j + 1)):
                        vs.append((-0.80 + x * 0.42, 0.1 - 0.14 * math.sin(x * 1.75), 1.52 + z * 0.37 + 0.07 * math.sin(x * 1.75)))
                    fs.append((k, k + 1, k + 2, k + 3))
        new("flag", vs, fs, [(0, 0)] * len(vs), mat(colour, rough=0.5), False)
    suns(s, 2.6)
    over(s, 0.34, 3.75, (0, 1.28))
    s.render.filepath = HERE + "/icons/field.png"
    bpy.ops.render.render(write_still=True)


if "bpy" in sys.modules or os.path.basename(sys.executable or "").lower().startswith("blender") or "--render" in sys.argv:
    render()
else:
    paint()
    blender = sys.argv[1] if len(sys.argv) > 1 else "C:/Program Files/Blender Foundation/Blender 5.1/blender.exe"
    out = subprocess.run([blender, "-b", "-P", os.path.abspath(__file__), "--", "--render"], capture_output=True, text=True)
    print("\n".join(l for l in (out.stdout + out.stderr).split("\n") if "Error" in l or "line " in l or "Saved" in l))
