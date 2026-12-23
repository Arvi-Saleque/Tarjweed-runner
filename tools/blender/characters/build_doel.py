# Builds Doel, the game's magpie-robin mascot: model, rig, clips, sprites.
# blender -b --python build_doel.py -- [render <tag>] [poses] [export] [sprites]
#
# One material ("Doel", T_Doel 512). Z up, faces -Y, ~0.30 m tall.
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import importlib
import numpy as np
import bpy
import kidlib as K
import kidparts as P
import kidanim as A
importlib.reload(K); importlib.reload(P); importlib.reload(A)
from kidlib import v, smoothstep, lerp
from kidparts import srgb, blend, soft, noise, grid, smoothstep_np
from mathutils import Vector, Quaternion, Matrix

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
NAME = "doel"
TEX = os.path.join(K.BLENDER_OUT, "textures")

BLACK = srgb(0.10, 0.11, 0.16)
SHEEN = srgb(0.30, 0.36, 0.56)
WHITE = srgb(0.97, 0.97, 0.94)
GREY = srgb(0.30, 0.30, 0.33)

R_BODY = (0.0, 0.5, 0.5, 0.5)
R_HEAD = (0.5, 0.5, 0.5, 0.5)
R_WING = (0.0, 0.25, 0.5, 0.25)
R_TAIL = (0.5, 0.25, 0.5, 0.25)
R_EYE = (0.0, 0.0, 0.25, 0.25)
R_GREY = (0.25, 0.0, 0.25, 0.25)
R_BEAK = (0.5, 0.0, 0.25, 0.25)

BODY_C = (0.0, 0.006, 0.108)
HEAD_C = (0.0, -0.046, 0.212)

BONES = [
    # name, head, tail, parent
    ("root", (0, 0, 0), (0, 0, 0.05), None),
    ("body", (0, 0.012, 0.085), (0, -0.030, 0.165), "root"),
    ("neck", (0, -0.030, 0.165), (0, -0.040, 0.192), "body"),
    ("head", (0, -0.040, 0.192), (0, -0.040, 0.280), "neck"),
    ("beak_low", (0, -0.100, 0.202), (0, -0.140, 0.196), "head"),
    ("wing_l", (0.056, -0.012, 0.150), (0.066, 0.048, 0.112), "body"),
    ("wingtip_l", (0.066, 0.048, 0.112), (0.062, 0.102, 0.084), "wing_l"),
    ("wing_r", (-0.056, -0.012, 0.150), (-0.066, 0.048, 0.112), "body"),
    ("wingtip_r", (-0.066, 0.048, 0.112), (-0.062, 0.102, 0.084), "wing_r"),
    ("tail", (0, 0.066, 0.092), (0, 0.118, 0.140), "body"),
    ("tail_tip", (0, 0.118, 0.140), (0, 0.160, 0.215), "tail"),
    ("leg_l", (0.024, 0.004, 0.058), (0.027, 0.000, 0.016), "body"),
    ("foot_l", (0.027, 0.000, 0.016), (0.027, -0.028, 0.002), "leg_l"),
    ("leg_r", (-0.024, 0.004, 0.058), (-0.027, 0.000, 0.016), "body"),
    ("foot_r", (-0.027, 0.000, 0.016), (-0.027, -0.028, 0.002), "leg_r"),
]


def make_rig():
    ad = bpy.data.armatures.new("DoelRig")
    arm = bpy.data.objects.new("DoelRig", ad)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, h, t, parent in BONES:
        b = ad.edit_bones.new(name)
        b.head, b.tail = Vector(h), Vector(t)
        b.roll = 0.0
        if parent:
            b.parent = ad.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm


# ------------------------------------------------------------------ mesh

def wing_rings(arm, side, n=12):
    a = K.joint(arm, f"wing_{side}")
    m = K.joint(arm, f"wingtip_{side}")
    b = K.joint(arm, f"wingtip_{side}", tail=True)
    sx = 1 if side == "l" else -1
    rings = []
    back = (a - m).normalized()
    pts = [(a + back * 0.010, 0.016, 0.008), (a, 0.030, 0.012), (a.lerp(m, 0.5), 0.038, 0.012), (m, 0.036, 0.010),
           (m.lerp(b, 0.5), 0.026, 0.007), (m.lerp(b, 0.85), 0.014, 0.005), (b, 0.004, 0.002)]
    for i, (c, w, th) in enumerate(pts):
        nxt = pts[min(i + 1, len(pts) - 1)][0]
        prv = pts[max(i - 1, 0)][0]
        axis = (nxt - prv).normalized()
        out = Vector((sx, 0, 0))
        up = axis.cross(out).normalized()  # the wing's broad side lies along the body
        rr = K.ring(c + out * 0.004, up, out, w, th, n)
        rings.append(rr)
    return rings


def tail_rings(arm, n=12):
    a = K.joint(arm, "tail")
    m = K.joint(arm, "tail_tip")
    b = K.joint(arm, "tail_tip", tail=True)
    pts = [(a, 0.016, 0.012), (a.lerp(m, 0.6), 0.022, 0.009), (m, 0.028, 0.007), (m.lerp(b, 0.5), 0.036, 0.006),
           (m.lerp(b, 0.8), 0.040, 0.005), (m.lerp(b, 0.95), 0.032, 0.004), (b + (b - m).normalized() * 0.006, 0.014, 0.003)]
    rings = []
    for i, (c, w, th) in enumerate(pts):
        nxt = pts[min(i + 1, len(pts) - 1)][0]
        prv = pts[max(i - 1, 0)][0]
        axis = (nxt - prv).normalized()
        side = Vector((1, 0, 0))
        up = axis.cross(side).normalized()
        sq = lambda t: 1.0 / (abs(math.cos(t)) ** 4 + abs(math.sin(t)) ** 4) ** 0.25
        rings.append(K.ring(c, side, up, w, th, n, sq))
    return rings


def build_mesh(arm, mat):
    parts = []
    body = K.Head(BODY_C, a=0.066, b=0.080, c=0.068, taper=0.0, bumps=(
        ((0, -0.75, 0.45), 0.012, 0.45),    # proud round chest
        ((0, 0.6, -0.5), 0.006, 0.4),
    ))
    bw = K.mix((K.chain_weights(arm, ["body", "neck"], 0.03), 1.0))
    bp = K.Part("Body", mat, lambda p: {"body": 1.0} if p.z < 0.17 else {"body": 0.5, "neck": 0.5})
    K.head_mesh(bp, body, n_lon=24, n_lat=14, rect=R_BODY, lon0=math.pi)
    parts.append(bp)

    head = K.Head(HEAD_C, a=0.070, b=0.068, c=0.066, taper=0.0, bumps=(
        ((0.6, -0.6, -0.3), 0.006, 0.4), ((-0.6, -0.6, -0.3), 0.006, 0.4),  # round cheeks
    ))
    hp = K.Part("Head", mat, K.const("head"))
    K.head_mesh(hp, head, n_lon=24, n_lat=14, rect=R_HEAD, lon0=math.pi)
    parts.append(hp)

    # beak: upper on the head, lower on its own bone (talks)
    bk = K.Part("Beak", mat, K.const("head"))
    base = Vector((0, -0.100, 0.206))
    tip = Vector((0, -0.150, 0.200))
    rings = [K.ring(base.lerp(tip, t), v(1, 0, 0), v(0, 0, 1), r * 1.0, r * 0.7, 8) for t, r in ((0, 0.013), (0.45, 0.008), (0.8, 0.004), (1.0, 0.0008))]
    K.loft(bk, rings, R_BEAK)
    parts.append(bk)
    bl = K.Part("BeakLow", mat, K.const("beak_low"))
    base = Vector((0, -0.098, 0.197))
    tip = Vector((0, -0.138, 0.194))
    rings = [K.ring(base.lerp(tip, t), v(1, 0, 0), v(0, 0, 1), r * 1.0, r * 0.55, 8) for t, r in ((0, 0.010), (0.5, 0.006), (1.0, 0.0008))]
    K.loft(bl, rings, R_BEAK)
    parts.append(bl)

    # eyes: big, round, a white ring, dark iris, two highlights. Shape keys.
    face = K.Part("Face", mat, K.const("head"))
    eyes = []
    for side in (1, -1):
        f = P.Feature(head, (0.55 * side, -0.80, 0.10), 0.050, 0.056, 0.0015)
        P.disc_patch(face, f, R_EYE, rings=3, segs=14)
        eyes.append(f)

    def eye_key(fn):
        pts = list(face.verts)
        for f in eyes:
            for i, s, t in f.idx:
                pts[i] = f.place(*fn(s, t))
        return pts
    face.shape_keys = {
        "Blink": eye_key(lambda s, t: (s, -0.25 + 0.15 * (1 - s * s) + 0.07 * t)),
        "Happy": eye_key(lambda s, t: (s * 1.05, -0.25 + 0.50 * max(0.0, 1 - s * s) ** 0.8 + 0.10 * t)),
        "Wide": eye_key(lambda s, t: (s * 1.12, t * 1.14)),
        "Sad": eye_key(lambda s, t: (s, min(t, 0.35 - 0.25 * s * (1 if s > 0 else -1)))),
    }
    parts.append(face)

    for side in ("l", "r"):
        w = K.Part("Wing_" + side, mat, K.chain_weights(arm, [f"wing_{side}", f"wingtip_{side}"], 0.02))
        K.loft(w, wing_rings(arm, side), R_WING, cap_start=True, cap_end=True)
        parts.append(w)
    tl = K.Part("Tail", mat, K.chain_weights(arm, ["tail", "tail_tip"], 0.02))
    K.loft(tl, tail_rings(arm), R_TAIL, cap_start=True, cap_end=True)
    parts.append(tl)

    for side, sx in (("l", 1), ("r", -1)):
        lg = K.Part("Leg_" + side, mat, K.chain_weights(arm, [f"leg_{side}", f"foot_{side}"], 0.01))
        a = K.joint(arm, f"leg_{side}")
        b = K.joint(arm, f"foot_{side}")
        K.loft(lg, K.capsule_rings(a, b, 0.0060, 0.0050, n=6, rings=3), R_GREY, cap_start=True, cap_end=True)
        for d in ((0.010, -0.030), (0.0, -0.034), (-0.010, -0.030), (0.0, 0.018)):
            toe = b + Vector((sx * d[0], d[1], -0.016))
            K.loft(lg, K.capsule_rings(b + Vector((0, 0, -0.012)), toe, 0.004, 0.0028, n=5, rings=2), R_GREY, cap_start=True, cap_end=True)
        parts.append(lg)
    return parts, head


# ----------------------------------------------------------------- texture

def paint(name, size=512):
    img = np.zeros((size, size, 3), np.float32)
    img[:] = BLACK

    def dirs(U, V):
        lon = math.pi + 2 * math.pi * U
        lat = -math.pi / 2 + math.pi * V
        return np.sin(lon) * np.cos(lat), -np.cos(lon) * np.cos(lat), np.sin(lat)

    # body: black back and breast, white belly and vent
    ys, xs, U, V = grid(size, size, R_BODY)
    dx, dy, dz = dirs(U, V)
    col = np.zeros(U.shape + (3,), np.float32) + BLACK
    belly = soft(dz + 0.18 - 0.30 * np.clip(-dy, 0, 1) + 0.25 * np.abs(dx), 0.08)
    col = blend(col, WHITE, belly)
    sheen = np.exp(-((dz - 0.55) ** 2 + (dx * 0.8) ** 2) / 0.10) * (0.6 + 0.4 * noise(U.shape, 8, 81))
    col = blend(col, SHEEN, 0.30 * sheen * (1 - belly))
    feathers = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 18 + V * 30)
    col = col * (0.94 + 0.08 * feathers[..., None])
    img[ys, xs] = col
    # head: glossy black, soft blue sheen on the crown, a little blush
    ys, xs, U, V = grid(size, size, R_HEAD)
    dx, dy, dz = dirs(U, V)
    col = np.zeros(U.shape + (3,), np.float32) + BLACK
    col = blend(col, SHEEN, 0.38 * np.exp(-((dz - 0.75) ** 2 + dx ** 2 + (dy + 0.1) ** 2) / 0.12))
    for side in (1, -1):
        col = blend(col, srgb(0.88, 0.45, 0.55), 0.55 * np.exp(-((dx - 0.62 * side) ** 2 + (dy + 0.62) ** 2 + (dz + 0.25) ** 2) / 0.012))
    img[ys, xs] = col
    # wing: black with the white bar along it
    ys, xs, U, V = grid(size, size, R_WING)
    col = np.zeros(U.shape + (3,), np.float32) + BLACK
    # the ring starts on the broad side facing out (u 0) -> stripe along the wing
    bar = soft(np.abs(U - 0.25) - 0.075, 0.025) * soft(np.abs(V - 0.45) - 0.27, 0.06)
    col = blend(col, WHITE, bar)
    quill = 0.5 + 0.5 * np.sin(V * 2 * math.pi * 7)
    col = col * (0.92 + 0.1 * quill[..., None])
    img[ys, xs] = col
    # tail: black centre, white outer feathers
    ys, xs, U, V = grid(size, size, R_TAIL)
    col = np.zeros(U.shape + (3,), np.float32) + BLACK
    edge = np.minimum(np.minimum(np.abs(U), np.abs(U - 0.5)), np.abs(U - 1.0))
    outer = soft(edge - 0.13, 0.03)
    col = blend(col, WHITE, outer * smoothstep_np(0.25, 0.45, V))
    img[ys, xs] = col
    # eye: white ring, warm dark-brown iris, highlights
    ys, xs, U, V = grid(size, size, R_EYE)
    s = 2 * U - 1
    t = 2 * V - 1
    r = np.sqrt(s * s + t * t)
    col = np.zeros(U.shape + (3,), np.float32) + WHITE
    iris = srgb(0.42, 0.24, 0.12) * 1.0
    col = blend(col, iris, soft(r - 0.70, 0.03))
    col = blend(col, srgb(0.62, 0.40, 0.20), 0.6 * soft(np.abs(np.sqrt(s * s + (t + 0.15) ** 2) - 0.45) - 0.12, 0.05) * (t < 0.0))
    col = blend(col, srgb(0.06, 0.035, 0.03), soft(np.sqrt(s * s + (t + 0.02) ** 2) - 0.42, 0.04))
    col = blend(col, srgb(0.06, 0.035, 0.03), soft(0.94 - r, 0.03))
    col = blend(col, WHITE, soft(np.sqrt((s + 0.28) ** 2 + (t - 0.30) ** 2) - 0.22, 0.03))
    col = blend(col, WHITE, 0.9 * soft(np.sqrt((s - 0.26) ** 2 + (t + 0.30) ** 2) - 0.09, 0.03))
    img[ys, xs] = col
    ys, xs, U, V = grid(size, size, R_GREY)
    img[ys, xs] = GREY * (0.9 + 0.15 * noise(U.shape, 6, 91)[..., None])
    ys, xs, U, V = grid(size, size, R_BEAK)
    img[ys, xs] = srgb(0.13, 0.13, 0.15) * (0.9 + 0.2 * V[..., None])
    return P.image_from_array(name, img, TEX)


# ------------------------------------------------------------------- clips

def wing_q(spread, flap, twist=90.0):
    """Left wing, folded = 0. spread turns it out to the side, twist lays it
    flat, flap moves it up (-) and down (+)."""
    qz = Quaternion((0, 0, 1), math.radians(-spread))
    qx = Quaternion((1, 0, 0), math.radians(twist * spread / 90.0))
    qy = Quaternion((0, 1, 0), math.radians(flap))
    return qy @ qx @ qz


def clips(arm):
    c = {}
    M = A.mirror
    perch = {"leg_l": (0, 0, 4), "foot_l": (0, 0, 0)}

    def key(name, frames, loc=None):
        c[name] = A.keyed_action(arm, name, frames, loc_bone="root", loc=loc)

    # Idle: breathing, tail flicks, a look around
    key("Idle", [(0, M({**perch, "tail": (0, 0, 0)})),
                 (20, M({**perch, "tail": (-14, 0, 0), "body": (3, 0, 0), "head": (0, 0, 18)})),
                 (40, M({**perch, "tail": (4, 0, 0), "head": (0, 8, -10)})),
                 (60, M({**perch, "tail": (0, 0, 0)}))])
    # Talk: beak opens and shuts, head bobs
    talk = [(f, M({**perch, "beak_low": (32 if k % 2 else 0, 0, 0), "head": (8 if k % 2 else -4, 0, 0)})) for k, f in enumerate(range(0, 25, 4))]
    talk[-1] = (24, talk[0][1])
    key("Talk", talk)
    key("HeadTilt", [(0, M(perch)), (12, M({**perch, "head": (0, 28, 0)})), (28, M({**perch, "head": (0, 28, 0)})), (40, M(perch))])
    # HappyJump: little hops, wings flick, tail up
    def hop(f, up):
        return f, M({**perch, "wing_l": wing_q(25 * up, 0, 0), "tail": (-25 * up, 0, 0), "body": (-6 * up, 0, 0), "leg_l": (25 * (1 - up), 0, 0)})
    key("HappyJump", [hop(0, 0), hop(6, 1), hop(12, 0), hop(18, 1), hop(24, 0)],
        loc=[(0, (0, 0, 0)), (6, (0, 0.05, 0)), (12, (0, 0, 0)), (18, (0, 0.05, 0)), (24, (0, 0, 0))])
    # WingCelebrate: wings open wide and flutter
    def cele(f, k):
        return f, M({**perch, "wing_l": wing_q(80, -30 + 40 * k), "wingtip_l": (0, 0, -10), "tail": (-30, 0, 0), "head": (-12, 0, 0)})
    key("WingCelebrate", [cele(0, 0), cele(5, 1), cele(10, 0), cele(15, 1), cele(20, 0), cele(25, 1), cele(30, 0)],
        loc=[(0, (0, 0, 0)), (15, (0, 0.025, 0)), (30, (0, 0, 0))])
    # Fly: body level, legs tucked, big flaps
    def fly(f, k, speed=1.0):
        return f, M({"body": (48, 0, 0), "head": (-34, 0, 0), "neck": (-12, 0, 0), "leg_l": (70, 0, 0), "foot_l": (40, 0, 0),
                     "wing_l": wing_q(88, -55 + 105 * k), "wingtip_l": (0, -25 * k + 10, 0), "tail": (25, 0, 0)})
    key("Fly", [fly(0, 0), fly(4, 1), fly(8, 0.5), fly(12, 0), fly(16, 0)])
    def hover(f, k):
        return f, M({"body": (-8, 0, 0), "leg_l": (30, 0, 0), "wing_l": wing_q(85, -60 + 100 * k), "wingtip_l": (0, -20 * k, 0), "tail": (-10, 0, 0)})
    key("Hover", [hover(0, 0), hover(3, 1), hover(6, 0), hover(9, 1), hover(12, 0)],
        loc=[(0, (0, 0.10, 0)), (6, (0, 0.11, 0)), (12, (0, 0.10, 0))])
    key("Takeoff", [(0, M(perch)), (5, M({**perch, "body": (12, 0, 0), "leg_l": (-20, 0, 0)})), hover(9, 0), hover(12, 1), hover(15, 0), hover(18, 1), hover(20, 0)],
        loc=[(0, (0, 0, 0)), (5, (0, -0.01, 0)), (12, (0, 0.06, 0)), (20, (0, 0.10, 0))])
    key("Land", [hover(0, 0), hover(3, 1), hover(6, 0), hover(9, 1), (14, M({**perch, "wing_l": wing_q(40, 0), "body": (10, 0, 0)})), (20, M(perch))],
        loc=[(0, (0, 0.10, 0)), (9, (0, 0.04, 0)), (14, (0, 0, 0)), (20, (0, 0, 0))])
    # Point: the right wing points forward
    pt = {**M(perch), "wing_r": A.mirror_val(wing_q(140, -18, 60)), "wingtip_r": A.mirror_val((0, 0, -10)), "head": (0, 0, -12), "body": (-4, 0, 0)}
    pt2 = dict(pt); pt2["wing_r"] = A.mirror_val(wing_q(140, -26, 60))
    key("Point", [(0, M(perch)), (8, pt), (20, pt2), (32, pt), (40, M(perch))])
    # Surprise: a hop back, wings out
    sur = M({**perch, "wing_l": wing_q(60, -20, 40), "head": (-18, 0, 0), "tail": (-35, 0, 0), "body": (-10, 0, 0)})
    key("Surprise", [(0, M(perch)), (5, sur), (22, sur), (30, M(perch))],
        loc=[(0, (0, 0, 0)), (5, (0, 0.04, 0.03)), (12, (0, 0.0, 0.03)), (30, (0, 0, 0))])
    # Think: head tilted, a wing tip at the chin
    th = {**M(perch), "head": (6, 22, 10), "wing_l": wing_q(125, 35, 40), "wingtip_l": (0, -40, -20)}
    th2 = dict(th); th2["head"] = (2, 26, 16)
    key("Think", [(0, th), (30, th2), (60, th)])
    # Sleep: head tucked, slow breathing
    sl = M({**perch, "neck": (28, 0, 0), "head": (32, 10, 0), "body": (6, 0, 0), "tail": (8, 0, 0)})
    sl2 = M({**perch, "neck": (28, 0, 0), "head": (32, 10, 0), "body": (9, 0, 0), "tail": (8, 0, 0)})
    key("Sleep", [(0, sl), (45, sl2), (90, sl)])
    return c


# ------------------------------------------------------------------ sprites

# 2D moods used by StoryArt.doel: name -> (clip, frame, eye shape key)
SPRITES = {
    "happy": ("Idle", 0, "Happy"), "cheer": ("WingCelebrate", 5, "Happy"),
    "think": ("Think", 30, None), "scared": ("Surprise", 10, "Wide"),
    "sad_soft": ("HeadTilt", 20, "Sad"), "sleep": ("Sleep", 0, "Blink"),
    "yawn": ("Sleep", 30, "Blink"), "talk": ("Talk", 4, None), "point": ("Point", 20, None),
}


def render_sprites(arm, face_ob, clips_, folder, size=256):
    sc = bpy.context.scene
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = size
    g = bpy.data.objects.get("Ground")
    if g:
        g.hide_render = True
    cam = sc.camera
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 0.46
    # side-ish view, facing right like the 2D art
    K.look_at(cam, (0, 0.03, 0.15), 2.0, -78, 4)
    os.makedirs(folder, exist_ok=True)
    out = []
    for mood, (clip, frame, shape) in SPRITES.items():
        K.set_action(arm, clips_[clip], frame)
        for kb in face_ob.data.shape_keys.key_blocks[1:]:
            kb.value = 1.0 if kb.name == shape else 0.0
        if mood == "talk":
            pass
        sc.render.filepath = os.path.join(folder, f"doel_{mood}.png")
        bpy.ops.render.render(write_still=True)
        out.append(sc.render.filepath)
    K.restore_scene((), face_ob)
    return out


def build():
    K.clear_scene()
    arm = make_rig()
    mat = K.material("Doel", image=paint("T_Doel"), rough=0.45)
    parts, head = build_mesh(arm, mat)
    objs = [K.build_object(p, arm) for p in parts]
    print("TRIS", K.tri_count(objs), "OBJECTS", len(objs))
    return arm, objs


if __name__ == "__main__":
    arm, objs = build()
    cl = clips(arm) if any(a in ARGS for a in ("poses", "export", "sprites")) else {}
    if "render" in ARGS:
        tag = ARGS[ARGS.index("render") + 1]
        K.setup_render()
        views = [("front", 0, 8, 0.15, 1.1, 50), ("three_quarter", 35, 10, 0.15, 1.1, 50), ("side", 90, 6, 0.15, 1.1, 50),
                 ("back", 180, 8, 0.15, 1.1, 50), ("face", 25, 5, 0.21, 0.55, 60), ("gameplay", 160, 20, 0.15, 3.5, 40)]
        print("RENDERED", K.render_views(os.path.join(K.BLENDER_OUT, "renders", f"{NAME}_{tag}"), views=views))
    if "poses" in ARGS:
        if bpy.context.scene.camera is None:
            K.setup_render()
        cam = bpy.context.scene.camera
        out = []
        sc = bpy.context.scene
        sc.render.resolution_x, sc.render.resolution_y = 420, 420
        for name, f in (("Idle", 20), ("Talk", 4), ("HappyJump", 6), ("WingCelebrate", 5), ("Fly", 4), ("Fly", 12),
                        ("Hover", 3), ("Point", 20), ("Surprise", 10), ("Think", 30), ("Sleep", 45), ("HeadTilt", 20)):
            K.set_action(arm, cl[name], f)
            K.look_at(cam, (0, 0.03, 0.16), 1.3, 40, 10, 50)
            sc.render.filepath = os.path.join(K.BLENDER_OUT, "renders", "poses", f"doel_{name}_{f}.png")
            bpy.ops.render.render(write_still=True)
            out.append(sc.render.filepath)
        print("POSES", len(out))
    face_ob = bpy.data.objects[K.MESH_PREFIX + "Face"]
    if "sprites" in ARGS:
        if bpy.context.scene.camera is None:
            K.setup_render()
        print("SPRITES", render_sprites(arm, face_ob, cl, os.path.join(K.GAME_OUT, "sprites")))
    if "export" in ARGS:
        objs = K.join_by_material(objs, keep=(K.MESH_PREFIX + "Face",))
        print("MESHES", [(o.name, K.tri_count([o])) for o in objs])
        print("GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + ".glb"), arm, objs, list(cl.values())))
        # low graphics level: ~1,300 triangles (the face keeps its shape keys)
        face = K.MESH_PREFIX + "Face"
        face_tris = K.tri_count([o for o in objs if o.name == face])
        ratio = (1300 - face_tris) / max(1, K.tri_count(objs) - face_tris)
        low = K.make_lod(objs, ratio, keep=(face,))
        print("LOW", K.tri_count(low))
        print("GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + "_low.glb"), arm, low, list(cl.values())))
        for o in low:
            bpy.data.objects.remove(o, do_unlink=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.BLENDER_OUT, NAME + ".blend"))
