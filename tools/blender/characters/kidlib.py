# Shared helpers for the premium kid characters (boy, girl) of Tajweed Runner.
# Run from Blender (bpy). Blender 5.1. Z is up, the character faces -Y,
# its left side is +X (glTF export turns this into Godot's Y-up).
#
# The skeleton is the Quaternius Universal Animation Library rig (CC0),
# shrunk to child proportions with every bone keeping its direction and
# roll, so the UAL animations play on it unchanged.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix, Quaternion

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
ART = os.path.join(REPO, "art_source", "characters")
UAL_DIR = os.path.join(ART, "downloads")
UAL1 = os.path.join(UAL_DIR, "Universal Animation Library[Standard]", "Universal Animation Library[Standard]", "Unreal-Godot", "UAL1_Standard.glb")
UAL2 = os.path.join(UAL_DIR, "Universal Animation Library 2[Standard]", "Universal Animation Library 2[Standard]", "Unreal-Godot", "UAL2_Standard.glb")
BLENDER_OUT = os.path.join(ART, "work")
GAME_OUT = os.path.join(REPO, "assets", "premium", "characters")


def v(x, y, z):
    return Vector((x, y, z))


def smoothstep(e0, e1, x):
    if e0 == e1:
        return 0.0 if x < e0 else 1.0
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def lerp(a, b, t):
    return a + (b - a) * t


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for coll in (bpy.data.actions, bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.armatures):
        for item in list(coll):
            coll.remove(item)


# ---------------------------------------------------------------- skeleton

# Scale of each bone's offset from its parent (and of its own length).
# Child: ~1.10 m tall, head ~0.31 m (3.6 heads).
BONE_SCALE = {
    "root": 1.0, "pelvis": 0.50,
    "spine_01": 0.46, "spine_02": 0.46, "spine_03": 0.46,
    "neck_01": 0.40, "Head": 0.40,
    "clavicle": 0.55, "upperarm": 0.60, "lowerarm": 0.45, "hand": 0.44,
    "finger": 0.36,
    "thigh": 0.72, "calf": 0.47, "foot": 0.43, "ball": 0.50,
}


def _bone_group(name):
    base = name.rsplit("_", 1)[0] if name.endswith(("_l", "_r")) else name
    for f in ("index", "middle", "ring", "pinky", "thumb"):
        if base.startswith(f):
            return "finger"
    if base.startswith("ball"):
        return "ball"
    return base


def load_ual(paths=(UAL1, UAL2)):
    """Imports the UAL glbs. Returns (armature, {action_name: action}).
    The mannequin meshes are deleted; only the first armature is kept."""
    arm = None
    actions = {}
    for p in paths:
        before = set(bpy.data.objects)
        before_actions = set(bpy.data.actions)
        bpy.ops.import_scene.gltf(filepath=p)
        new = [o for o in bpy.data.objects if o not in before]
        for a in bpy.data.actions:
            if a not in before_actions:
                a.use_fake_user = True
                actions.setdefault(a.name, a)
                a.name = "UAL_" + a.name  # keeps the clean names free for the game clips
        for o in new:
            if o.type == "ARMATURE" and arm is None:
                arm = o
        for o in new:
            if o is not arm:
                bpy.data.objects.remove(o, do_unlink=True)
    if arm.animation_data:
        arm.animation_data.action = None
    arm.name = "KidRig"
    arm.data.name = "KidRig"
    return arm, actions


# Joint nudges after scaling (heads only; children follow). Moving a head
# does not turn the bone, so animations still fit.
BONE_NUDGE = {
    "foot": (0, 0, -0.025), "ball": (0, 0, -0.008),
    "upperarm": (0, -0.025, 0),
}


def shrink_to_kid(arm, scale=BONE_SCALE, nudge=BONE_NUDGE):
    """Scales every bone's offset from its parent and its length. Directions
    and rolls stay, so the bone-local animation keys still fit."""
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    # The UAL armature object carries a scale (cm import); apply it first.
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    old = {b.name: (b.head.copy(), b.tail.copy(), b.roll) for b in eb}
    new_head = {}

    def place(b):
        oh, ot, roll = old[b.name]
        s = scale[_bone_group(b.name)]
        if b.parent is None:
            nh = oh * s
        else:
            if b.parent.name not in new_head:
                place(b.parent)
            ph = old[b.parent.name][0]
            nh = new_head[b.parent.name] + (oh - ph) * s
        g = _bone_group(b.name)
        if g in nudge and not b.name.startswith("ball_leaf"):
            nh = nh + Vector(nudge[g])
        new_head[b.name] = nh
    for b in eb:
        place(b)
    for b in eb:
        b.use_connect = False
    for b in eb:
        oh, ot, roll = old[b.name]
        s = scale[_bone_group(b.name)]
        b.head = new_head[b.name]
        b.tail = new_head[b.name] + (ot - oh) * s
        b.roll = roll
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm


def joint(arm, name, tail=False):
    b = arm.data.bones[name]
    return arm.matrix_world @ (b.tail_local if tail else b.head_local)


# ------------------------------------------------------------- mesh making

class Part:
    """Geometry collected before it becomes a Blender mesh: verts, quads or
    tris, per-corner UVs (already placed in the material's atlas rect)."""

    def __init__(self, name, material, weights=None):
        self.name = name
        self.material = material
        self.verts = []
        self.faces = []
        self.uvs = []  # per face, list of (u, v)
        self.weights = weights  # function(Vector) -> {bone: w}
        self.vweights = None  # optional explicit per-vertex weights list
        self.shape_keys = {}  # name -> list of Vector (same count as verts)
        self.smooth = True

    def add_vert(self, p):
        self.verts.append(Vector(p))
        return len(self.verts) - 1


def uv_rect(rect, u, vv):
    x, y, w, h = rect
    return (x + u * w, y + vv * h)


def loft(part, rings, rect=(0, 0, 1, 1), cap_start=False, cap_end=False, u_wrap=True):
    """Quads between consecutive rings (all the same size). UV u goes round
    the ring (0..1), v along the rings by arc length."""
    n = len(rings[0])
    base = len(part.verts)
    for ring in rings:
        for p in ring:
            part.add_vert(p)
    # v by arc length of the ring centres
    centres = [sum(r, Vector()) / n for r in rings]
    acc = [0.0]
    for i in range(1, len(rings)):
        acc.append(acc[-1] + (centres[i] - centres[i - 1]).length)
    total = acc[-1] or 1.0
    vv = [a / total for a in acc]
    cols = n if u_wrap else n - 1
    for i in range(len(rings) - 1):
        for j in range(cols):
            j2 = (j + 1) % n
            a = base + i * n + j
            b = base + i * n + j2
            c = base + (i + 1) * n + j2
            d = base + (i + 1) * n + j
            part.faces.append((a, b, c, d))
            u0, u1 = j / n if u_wrap else j / (n - 1), (j + 1) / n if u_wrap else (j + 1) / (n - 1)
            part.uvs.append([uv_rect(rect, u0, vv[i]), uv_rect(rect, u1, vv[i]),
                             uv_rect(rect, u1, vv[i + 1]), uv_rect(rect, u0, vv[i + 1])])
    for cap, idx, vcoord in ((cap_start, 0, 0.0), (cap_end, len(rings) - 1, 1.0)):
        if not cap:
            continue
        c = part.add_vert(centres[idx])
        for j in range(n):
            j2 = (j + 1) % n
            a = base + idx * n + j
            b = base + idx * n + j2
            tri = (a, b, c) if idx == len(rings) - 1 else (b, a, c)
            part.faces.append(tri)
            part.uvs.append([uv_rect(rect, j / n, vcoord)] * 3)
    return base


def ring(center, ax_u, ax_v, ru, rv, n, shape=None, phase=0.0):
    """Ellipse ring. shape(theta) -> radius multiplier (theta 0 = +ax_u)."""
    out = []
    for j in range(n):
        t = phase + 2 * math.pi * j / n
        m = shape(t) if shape else 1.0
        out.append(center + ax_u * (math.cos(t) * ru * m) + ax_v * (math.sin(t) * rv * m))
    return out


def front_back(front=1.0, back=1.0, side=1.0):
    """Radius multiplier for rings around Z (theta 0 = +X, -pi/2 = front -Y)."""
    def f(t):
        s = math.sin(t)
        c = abs(math.cos(t))
        m = (front if s < 0 else back)
        return lerp(side, m, abs(s) ** 1.5) if c < 1 else side
    return f


def capsule_rings(a, b, r0, r1, n=10, rings=6, end_round=True):
    """Rings along segment a->b with radius going r0->r1, rounded ends."""
    axis = (b - a).normalized()
    up = Vector((0, 0, 1)) if abs(axis.z) < 0.9 else Vector((0, 1, 0))
    u = axis.cross(up).normalized()
    w = axis.cross(u).normalized()
    out = []
    steps = []
    if end_round:
        for k in (0.35, 0.75):
            steps.append((-(1 - k) * r0, r0 * math.sqrt(1 - (1 - k) ** 2)))
    L = (b - a).length
    for i in range(rings):
        t = i / (rings - 1)
        steps.append((t * L, lerp(r0, r1, t)))
    if end_round:
        for k in (0.75, 0.35):
            steps.append((L + (1 - k) * r1, r1 * math.sqrt(1 - (1 - k) ** 2)))
    for d, r in steps:
        out.append(ring(a + axis * d, u, w, r, r, n))
    return out


# ------------------------------------------------------------ analytic head

class Head:
    """A child's head as a radius function over directions, so face pieces
    (eyes, brows, mouth, hair, cap) can sit exactly on its surface."""

    def __init__(self, center, a=0.158, b=0.150, c=0.160, bumps=(), taper=0.13):
        self.c = Vector(center)
        self.taper = taper
        self.a, self.b, self.cz = a, b, c
        self.bumps = [(Vector(d).normalized(), amp, s) for d, amp, s in bumps]

    def radius(self, n):
        n = n.normalized()
        r = 1.0 / math.sqrt((n.x / self.a) ** 2 + (n.y / self.b) ** 2 + (n.z / self.cz) ** 2)
        # lower face narrows into a small soft chin
        low = smoothstep(-0.15, -0.95, n.z)
        side = math.sqrt(n.x * n.x + n.y * n.y)
        r *= 1.0 - self.taper * low * side
        for d, amp, s in self.bumps:
            r += amp * math.exp(-((n - d).length_squared) / (s * s))
        return r

    def point(self, n, offset=0.0):
        n = n.normalized()
        return self.c + n * (self.radius(n) + offset)

    def normal(self, n, eps=0.01):
        n = n.normalized()
        t1 = n.cross(Vector((0, 0, 1)) if abs(n.z) < 0.95 else Vector((1, 0, 0))).normalized()
        t2 = n.cross(t1).normalized()
        p0 = self.point(n)
        pa = self.point(n + t1 * eps)
        pb = self.point(n + t2 * eps)
        nn = (pa - p0).cross(pb - p0).normalized()
        return nn if nn.dot(n) > 0 else -nn


def sphere_dir(lon, lat, tilt=0.0):
    """lat +pi/2 = top. lon 0 = front (-Y), increases toward +X (left)."""
    d = Vector((math.sin(lon) * math.cos(lat), -math.cos(lon) * math.cos(lat), math.sin(lat)))
    if tilt:
        d = Matrix.Rotation(tilt, 3, "X") @ d
    return d


def head_mesh(part, head, n_lon=32, n_lat=20, rect=(0, 0, 1, 1), lon0=0.0):
    """UV sphere sampled on the head function (poles top and bottom)."""
    rings = []
    for i in range(1, n_lat):
        lat = -math.pi / 2 + math.pi * i / n_lat
        rings.append([head.point(sphere_dir(lon0 + 2 * math.pi * j / n_lon, lat)) for j in range(n_lon)])
    base = loft(part, rings, rect)
    # poles
    n = n_lon
    bottom = part.add_vert(head.point(Vector((0, 0, -1))))
    top = part.add_vert(head.point(Vector((0, 0, 1))))
    last = base + (len(rings) - 1) * n
    for j in range(n):
        j2 = (j + 1) % n
        part.faces.append((base + j2, base + j, bottom))
        part.uvs.append([uv_rect(rect, (j + 1) / n, 0), uv_rect(rect, j / n, 0), uv_rect(rect, (j + .5) / n, 0)])
        part.faces.append((last + j, last + j2, top))
        part.uvs.append([uv_rect(rect, j / n, 1), uv_rect(rect, (j + 1) / n, 1), uv_rect(rect, (j + .5) / n, 1)])


def shell(part, head, lat_edge, offset, n_lon=32, rows=6, tilt=0.0, rect=(0, 0, 1, 1),
          edge_offset=None, lat_top=math.pi / 2 - 0.12, rim=0.0):
    """A cap of the head from near the top down to lat_edge(lon) (hair, cap).
    offset(t) gives the lift off the skin, t = 0 top .. 1 edge. rim > 0 folds
    the edge back in toward the skin (a thick edge)."""
    rings = []
    for k in range(rows + 1):
        t = k / rows
        rr = []
        for j in range(n_lon):
            lon = 2 * math.pi * j / n_lon
            lat = lerp(lat_top, lat_edge(lon), t)
            d = sphere_dir(lon, lat, tilt)
            rr.append(head.point(d, offset(t, lon)))
        rings.append(rr)
    if rim > 0:
        inner = []
        for j in range(n_lon):
            lon = 2 * math.pi * j / n_lon
            d = sphere_dir(lon, lat_edge(lon) + 0.02, tilt)
            inner.append(head.point(d, rim))
        rings.append(inner)
    base = loft(part, rings, rect, cap_start=True)
    # the cap's middle belongs on the dome; the ring's flat centre lies under
    # the scalp and left a bald spot on the crown
    part.verts[-1] = head.point(sphere_dir(0.0, math.pi / 2, tilt), offset(0.0, 0.0))
    return base


def patch(part, head, center_dir, width, height, nu=8, nv=6, offset=0.002, rect=(0, 0, 1, 1), outline=None):
    """A grid lying on the head surface around center_dir (eyes, brows, mouth).
    Grid u runs to the character's left (+X), v up. outline(s,t) can bend the
    grid (s,t in -1..1) and returns (s', t')."""
    m = center_dir.normalized()
    tu = Vector((0, 0, 1)).cross(m).normalized()  # +X-ish for a front dir (-Y)
    if tu.x < 0:
        tu = -tu
    tv = m.cross(tu).normalized()
    if tv.z < 0:
        tv = -tv
    base = len(part.verts)
    R = head.radius(m)
    for j in range(nv + 1):
        for i in range(nu + 1):
            s, t = -1 + 2 * i / nu, -1 + 2 * j / nv
            if outline:
                s, t = outline(s, t)
            d = (m * R + tu * (s * width / 2) + tv * (t * height / 2)).normalized()
            part.add_vert(head.point(d, offset))
    for j in range(nv):
        for i in range(nu):
            a = base + j * (nu + 1) + i
            part.faces.append((a, a + 1, a + nu + 2, a + nu + 1))
            part.uvs.append([uv_rect(rect, i / nu, j / nv), uv_rect(rect, (i + 1) / nu, j / nv),
                             uv_rect(rect, (i + 1) / nu, (j + 1) / nv), uv_rect(rect, i / nu, (j + 1) / nv)])
    return base


# --------------------------------------------------------------- weights

def chain_weights(arm, bones, blend=0.03):
    """Weight function for a limb or spine: bones in order along the chain.
    Each vertex goes to the segment it projects on, blended at joints."""
    pts = [joint(arm, b) for b in bones] + [joint(arm, bones[-1], tail=True)]

    def f(p):
        best, best_d, best_t = 0, 1e9, 0.0
        for i in range(len(bones)):
            a, b = pts[i], pts[i + 1]
            ab = b - a
            t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
            d = (a + ab * t - p).length
            if d < best_d - 1e-6:
                best, best_d, best_t = i, d, t
        w = {bones[best]: 1.0}
        seg = (pts[best + 1] - pts[best]).length
        along = best_t * seg
        if best > 0 and along < blend:
            k = 0.5 * (1 - along / blend)
            w = {bones[best]: 1 - k, bones[best - 1]: k}
        elif best < len(bones) - 1 and seg - along < blend:
            k = 0.5 * (1 - (seg - along) / blend)
            w = {bones[best]: 1 - k, bones[best + 1]: k}
        return w
    return f


def by_axis_weights(arm, bones, axis=2, blend=0.03):
    """Like chain_weights but only by one coordinate (a spine through a wide
    torso): vertex height picks the bone."""
    hs = [joint(arm, b)[axis] for b in bones]

    def f(p):
        x = p[axis]
        w = {}
        for i, b in enumerate(bones):
            lo = hs[i]
            hi = hs[i + 1] if i + 1 < len(bones) else 1e9
            if lo <= x < hi or (i == 0 and x < lo):
                w[b] = 1.0
                if i + 1 < len(bones) and hi - x < blend:
                    k = 0.5 * (1 - (hi - x) / blend)
                    w = {b: 1 - k, bones[i + 1]: k}
                elif i > 0 and x - lo < blend:
                    k = 0.5 * (1 - (x - lo) / blend)
                    w = {b: 1 - k, bones[i - 1]: k}
                return w
        return {bones[-1]: 1.0}
    return f


def mix(*pairs):
    """Blend weight functions: pairs of (fn, factor_fn(p))."""
    def f(p):
        out = {}
        for fn, k in pairs:
            kk = k(p) if callable(k) else k
            if kk <= 0:
                continue
            for b, w in fn(p).items():
                out[b] = out.get(b, 0) + w * kk
        tot = sum(out.values()) or 1
        return {b: w / tot for b, w in out.items()}
    return f


def const(bone):
    return lambda p: {bone: 1.0}


# ------------------------------------------------------------ build objects

MESH_PREFIX = "Kid_"


def build_object(part, arm, collection=None):
    me = bpy.data.meshes.new(part.name)
    me.from_pydata([tuple(p) for p in part.verts], [], part.faces)
    me.update()
    uvl = me.uv_layers.new(name="UVMap")
    li = 0
    for poly, uvs in zip(me.polygons, part.uvs):
        for k, loop_index in enumerate(poly.loop_indices):
            uvl.data[loop_index].uv = uvs[k]
    for poly in me.polygons:
        poly.use_smooth = part.smooth
    # mesh object names get a prefix: a node called "Head" would clash with
    # the Head bone in glTF and Godot would rename the bone.
    ob = bpy.data.objects.new(MESH_PREFIX + part.name, me)
    (collection or bpy.context.scene.collection).objects.link(ob)
    if part.material:
        me.materials.append(part.material)
    if arm is not None:
        groups = {}
        for i, p in enumerate(part.verts):
            ws = part.vweights[i] if part.vweights else part.weights(p)
            for b, w in ws.items():
                if w <= 0.001:
                    continue
                if b not in groups:
                    groups[b] = ob.vertex_groups.new(name=b)
                groups[b].add([i], w, "REPLACE")
        mod = ob.modifiers.new("Armature", "ARMATURE")
        mod.object = arm
        ob.parent = arm
    if part.shape_keys:
        ob.shape_key_add(name="Basis", from_mix=False)
        for name, pts in part.shape_keys.items():
            sk = ob.shape_key_add(name=name, from_mix=False)
            sk.value = 0.0
            for i, p in enumerate(pts):
                sk.data[i].co = p
    return ob


def merge_by_distance(ob, dist=0.0002):
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=dist)
    bm.to_mesh(ob.data)
    bm.free()


def tri_count(objs):
    t = 0
    for o in objs:
        if o.type == "MESH":
            t += sum(len(p.vertices) - 2 for p in o.data.polygons)
    return t


# ------------------------------------------------------------- materials

def material(name, color=(0.8, 0.8, 0.8), rough=0.75, image=None, emission=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.25
    if image is not None:
        tex = m.node_tree.nodes.new("ShaderNodeTexImage")
        tex.image = image
        m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return m


# ------------------------------------------------------------- rendering

def setup_render(res=(900, 1200), samples=32):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.film_transparent = False
    sc.view_settings.view_transform = "Standard"
    try:
        sc.eevee.taa_render_samples = samples
    except Exception:
        pass
    world = bpy.data.worlds.new("W")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.78, 0.86, 0.93, 1)
    bg.inputs["Strength"].default_value = 0.9
    # key, fill, rim (soft, warm key like the game's morning sun)
    def sun(name, rot, energy, color, angle=0.25):
        ld = bpy.data.lights.new(name, "SUN")
        ld.energy = energy
        ld.color = color
        ld.angle = angle
        ob = bpy.data.objects.new(name, ld)
        sc.collection.objects.link(ob)
        ob.rotation_euler = rot
        return ob
    sun("Key", (math.radians(50), 0, math.radians(-35)), 3.2, (1.0, 0.95, 0.86))
    sun("Fill", (math.radians(65), 0, math.radians(60)), 0.9, (0.80, 0.88, 1.0), 0.6)
    sun("Rim", (math.radians(110), 0, math.radians(180)), 1.6, (1.0, 0.97, 0.92))
    # ground
    bpy.ops.mesh.primitive_plane_add(size=8)
    g = bpy.context.object
    g.name = "Ground"
    g.data.materials.append(material("Ground", (0.55, 0.66, 0.45), 0.95))
    cam_d = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_d)
    sc.collection.objects.link(cam)
    sc.camera = cam
    return cam


def look_at(cam, target, dist, yaw_deg, pitch_deg=8.0, lens=50):
    yaw = math.radians(yaw_deg)
    pitch = math.radians(pitch_deg)
    d = Vector((math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), math.sin(pitch)))
    cam.location = Vector(target) + d * dist
    rot = (Vector(target) - cam.location).to_track_quat("-Z", "Y")
    cam.rotation_euler = rot.to_euler()
    cam.data.lens = lens


def render_views(path_prefix, height=1.1, views=None):
    cam = bpy.context.scene.camera
    views = views or [
        ("front", 0, 8, height * 0.5, 3.2, 50),
        ("three_quarter", 35, 10, height * 0.5, 3.2, 50),
        ("side", 90, 6, height * 0.5, 3.2, 50),
        ("back", 180, 8, height * 0.5, 3.2, 50),
        ("face", 15, 4, height * 0.84, 1.0, 60),
        ("gameplay", 180, 22, height * 0.5, 7.5, 40),
    ]
    out = []
    for name, yaw, pitch, tz, dist, lens in views:
        look_at(cam, (0, 0, tz), dist, yaw, pitch, lens)
        bpy.context.scene.render.filepath = f"{path_prefix}_{name}.png"
        bpy.ops.render.render(write_still=True)
        out.append(bpy.context.scene.render.filepath)
    return out


# ------------------------------------------------------------- animation io

def set_action(arm, act, frame=None):
    if arm.animation_data is None:
        arm.animation_data_create()
    arm.animation_data.action = act
    if act is not None and act.slots:
        arm.animation_data.action_slot = act.slots[0]
    if frame is not None:
        bpy.context.scene.frame_set(int(frame))


def render_poses(arm, poses, prefix, views=((0, "front"), (90, "side")), height=1.1):
    """poses: [(action, frame)] -> one png per pose and view."""
    cam = bpy.context.scene.camera
    sc = bpy.context.scene
    old = sc.render.resolution_x, sc.render.resolution_y
    sc.render.resolution_x, sc.render.resolution_y = 420, 560
    out = []
    for act, frame in poses:
        set_action(arm, act, frame)
        for yaw, vname in views:
            look_at(cam, (0, 0, height * 0.5), 3.4, yaw, 6, 50)
            sc.render.filepath = f"{prefix}_{act.name}_{int(frame)}_{vname}.png"
            bpy.ops.render.render(write_still=True)
            out.append(sc.render.filepath)
    sc.render.resolution_x, sc.render.resolution_y = old
    return out


def join_by_material(objs, keep=()):
    """One mesh per material (fewer draw calls). Objects named in keep (the
    face with its shape keys) stay apart."""
    groups = {}
    for o in objs:
        if o.name in keep or o.type != "MESH":
            continue
        groups.setdefault(o.data.materials[0].name, []).append(o)
    out = [o for o in objs if o.name in keep]
    for mat, group in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in group:
            o.select_set(True)
        bpy.context.view_layer.objects.active = group[0]
        if len(group) > 1:
            bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.name = MESH_PREFIX + mat
        ob.data.name = MESH_PREFIX + mat
        out.append(ob)
    return out


def export_glb(path, arm, objs, actions):
    """Keeps only `actions` (and their shape-key partners), exports one GLB
    with embedded textures."""
    keep = set(actions)
    for a in list(bpy.data.actions):
        if a not in keep:
            bpy.data.actions.remove(a)
    set_action(arm, None)
    bpy.context.scene.frame_set(0)
    for o in bpy.context.scene.objects:
        o.select_set(o == arm or o in objs)
    bpy.context.view_layer.objects.active = arm
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True,
        export_animations=True, export_animation_mode="ACTIONS",
        export_force_sampling=True, export_frame_step=1,
        export_skins=True, export_morph=True, export_morph_normal=False,
        export_image_format="AUTO", export_texcoords=True, export_normals=True,
        export_apply=False, export_yup=True, export_optimize_animation_size=True,
        export_def_bones=False, export_rest_position_armature=True,
    )
    return path


def render_kid_sprites(prefix, folder, arm, poses, layers, size=(256, 320), ortho=1.25):
    """2D pictures of a kid for the game's drawn screens (StoryArt.hero).
    poses: [(name, action, frame, {shape: value})]. layers: {suffix: object
    name or None}; None = the whole kid with the tinted cloth in white, a
    name = only that object (the game tints it). Transparent PNGs."""
    sc = bpy.context.scene
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y = size
    g = bpy.data.objects.get("Ground")
    if g:
        g.hide_render = True
    cam = sc.camera
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ortho
    look_at(cam, (0, 0, ortho / 2 - 0.03), 4.0, 22, 4)
    # tinted materials show white (their own painted shading only)
    saved_tints = []
    for m in bpy.data.materials:
        if m.node_tree is None:
            continue
        for n in m.node_tree.nodes:
            if n.type == "MIX" and n.blend_type == "MULTIPLY":
                saved_tints.append((n, tuple(n.inputs[7].default_value)))
                n.inputs[7].default_value = (1, 1, 1, 1)
    meshes = [o for o in sc.objects if o.type == "MESH" and o.name != "Ground"]
    face = next((o for o in meshes if o.data.shape_keys), None)
    os.makedirs(folder, exist_ok=True)
    out = []
    for pname, act, frame, shapes in poses:
        set_action(arm, act, frame)
        if face:
            for kb in face.data.shape_keys.key_blocks[1:]:
                kb.value = shapes.get(kb.name, 0.0)
        for suffix, only in layers.items():
            for o in meshes:
                o.is_holdout = only is not None and o.name != only
            sc.render.filepath = os.path.join(folder, f"{prefix}_{pname}_{suffix}.png")
            bpy.ops.render.render(write_still=True)
            out.append(sc.render.filepath)
    for o in meshes:
        o.is_holdout = False
    restore_scene(saved_tints, face)
    return out


def restore_scene(saved_tints=(), face=None):
    """Puts the scene back the way an artist opens it: tints, rest face,
    ground shown, perspective camera, no transparent film."""
    for n, val in saved_tints:
        n.inputs[7].default_value = val
    if face is not None and face.data.shape_keys:
        for kb in face.data.shape_keys.key_blocks[1:]:
            kb.value = 0.0
    sc = bpy.context.scene
    sc.render.film_transparent = False
    g = bpy.data.objects.get("Ground")
    if g:
        g.hide_render = False
    if sc.camera:
        sc.camera.data.type = "PERSP"


# ------------------------------------------------- P0.5: models, LOD, anims

def export_model(path, arm, objs, tex_dir="textures"):
    """A model without clips (the clips live in one shared library), as
    .gltf + .bin with its textures in a shared folder, so outfits that use
    the same texture (the body atlas) share one file in the game."""
    set_action(arm, None)
    bpy.context.scene.frame_set(0)
    for o in bpy.context.scene.objects:
        o.select_set(o == arm or o in objs)
    bpy.context.view_layer.objects.active = arm
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLTF_SEPARATE", export_texture_dir=tex_dir,
        use_selection=True, export_animations=False,
        export_skins=True, export_morph=True, export_morph_normal=False,
        export_image_format="AUTO", export_texcoords=True, export_normals=True,
        export_apply=False, export_yup=True, export_def_bones=False,
        export_rest_position_armature=True,
    )
    return path


def export_anim_library(path, arm, actions):
    """The rig and its clips only. A one-triangle mesh skinned to the pelvis
    makes Godot build a Skeleton3D, so the track paths match the models."""
    me = bpy.data.meshes.new("AnimAnchor")
    p = joint(arm, "pelvis")
    me.from_pydata([tuple(p), tuple(p + Vector((0.001, 0, 0))), tuple(p + Vector((0, 0, 0.001)))], [], [(0, 1, 2)])
    ob = bpy.data.objects.new("AnimAnchor", me)
    bpy.context.scene.collection.objects.link(ob)
    ob.vertex_groups.new(name="pelvis").add([0, 1, 2], 1.0, "REPLACE")
    ob.modifiers.new("Armature", "ARMATURE").object = arm
    ob.parent = arm
    out = export_glb(path, arm, [ob], actions)
    bpy.data.objects.remove(ob, do_unlink=True)
    return out


def make_lod(objs, ratio, keep=()):
    """Lower-detail copies of the meshes (Decimate, collapse). The face (with
    its shape keys) is copied as it is. Returns the new objects."""
    out = []
    for o in objs:
        c = o.copy()
        c.data = o.data.copy()
        c.name = o.name + "_LOD1"
        bpy.context.scene.collection.objects.link(c)
        if o.name not in keep and not c.data.shape_keys:
            mod = c.modifiers.new("Decimate", "DECIMATE")
            mod.decimate_type = "COLLAPSE"
            mod.ratio = ratio
            mod.use_collapse_triangulate = False
            bpy.context.view_layer.objects.active = c
            # the decimate must run before the armature modifier
            while c.modifiers[0].name != "Decimate":
                bpy.ops.object.modifier_move_up(modifier="Decimate")
            bpy.ops.object.modifier_apply(modifier="Decimate")
        out.append(c)
    return out
