# Body parts both kids share: head and face, neck, ears, hands, feet, and the
# painted textures for skin and face. Clothes live in build_boy / build_girl.
import math, os
import numpy as np
import bpy
from mathutils import Vector
import kidlib as K
from kidlib import v, smoothstep, lerp

# --------------------------------------------------------------- colours

def srgb(*c):
    return np.array(c, dtype=np.float32)


def lin(c):
    c = np.asarray(c, dtype=np.float32)
    return tuple(np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4))


SKIN = srgb(0.80, 0.57, 0.42)
SKIN_SHADE = srgb(0.70, 0.46, 0.33)
BLUSH = srgb(0.94, 0.56, 0.52)
EYE_DARK = srgb(0.09, 0.05, 0.035)
EYE_BROWN = srgb(0.45, 0.26, 0.13)
EYE_AMBER = srgb(0.66, 0.42, 0.20)
BROW = srgb(0.13, 0.08, 0.06)
MOUTH = srgb(0.48, 0.14, 0.14)
MOUTH_LINE = srgb(0.30, 0.09, 0.07)
TONGUE = srgb(0.90, 0.48, 0.46)

# Body atlas (one 1024 texture, one material "Body"): rects (x, y, w, h)
SKIN_HEAD = (0.0, 0.5, 1.0, 0.5)
SKIN_BODY = (0.0, 0.375, 0.5, 0.125)
FACE_EYE = (0.5, 0.25, 0.25, 0.25)
FACE_MOUTH = (0.75, 0.375, 0.125, 0.125)
FACE_BROW = (0.875, 0.375, 0.125, 0.125)
HAIR = (0.0, 0.0, 0.5, 0.375)
# UVs stay off the atlas border: there the texture wraps to the skin above
# (a bald spot on the crown).
HAIR_UV = (0.012, 0.012, 0.476, 0.351)
SANDAL = (0.5, 0.0, 0.25, 0.25)
SHOE = (0.75, 0.0, 0.25, 0.375)
HAIR_COLOR = srgb(0.10, 0.07, 0.06)
SANDAL_COLOR = srgb(0.38, 0.21, 0.12)


def disc(s, t):
    """Square -> disc (the same map the eye patch geometry uses)."""
    return s * math.sqrt(max(0.0, 1 - t * t / 2)), t * math.sqrt(max(0.0, 1 - s * s / 2))


# ----------------------------------------------------------------- images

def image_from_array(name, arr, folder):
    """arr: (h, w, 3|4) float sRGB, row 0 = bottom (v = 0)."""
    h, w = arr.shape[:2]
    if arr.shape[2] == 3:
        arr = np.concatenate([arr, np.ones((h, w, 1), np.float32)], axis=2)
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(np.clip(arr, 0, 1).astype(np.float32).ravel())
    os.makedirs(folder, exist_ok=True)
    img.filepath_raw = os.path.join(folder, name + ".png")
    img.file_format = "PNG"
    img.save()
    img.pack()
    return img


def grid(w, h, rect):
    """Pixel centre UVs for a rect of a w x h image: (ys, xs, u, v) local 0..1."""
    x0, y0 = int(rect[0] * w), int(rect[1] * h)
    x1, y1 = int((rect[0] + rect[2]) * w), int((rect[1] + rect[3]) * h)
    xs = np.arange(x0, x1)
    ys = np.arange(y0, y1)
    u = (xs + 0.5 - x0) / (x1 - x0)
    vv = (ys + 0.5 - y0) / (y1 - y0)
    U, V = np.meshgrid(u, vv)
    return slice(y0, y1), slice(x0, x1), U, V


def blend(base, color, a):
    a = np.clip(a, 0, 1)[..., None]
    return base * (1 - a) + np.asarray(color, np.float32) * a


def soft(d, edge):
    """1 inside (d < 0), 0 outside, soft over `edge`."""
    return np.clip(0.5 - d / edge, 0, 1)


def noise(shape, scale, seed):
    """Cheap smooth value noise (hand-painted unevenness)."""
    rng = np.random.default_rng(seed)
    h, w = shape
    gh, gw = max(2, int(h / scale) + 2), max(2, int(w / scale) + 2)
    g = rng.random((gh, gw)).astype(np.float32)
    yy = np.linspace(0, gh - 1.001, h)
    xx = np.linspace(0, gw - 1.001, w)
    y0 = yy.astype(int); x0 = xx.astype(int)
    fy = (yy - y0)[:, None]; fx = (xx - x0)[None, :]
    fy = fy * fy * (3 - 2 * fy); fx = fx * fx * (3 - 2 * fx)
    a = g[y0][:, x0]; b = g[y0][:, x0 + 1]; c = g[y0 + 1][:, x0]; d = g[y0 + 1][:, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


# ------------------------------------------------------------------- head

def kid_head(center):
    return K.Head(center, a=0.178, b=0.163, c=0.166, taper=0.04, bumps=(
        ((0.55, -0.68, -0.48), 0.018, 0.36),   # cheeks
        ((-0.55, -0.68, -0.48), 0.018, 0.36),
        ((0.0, -0.55, -0.83), 0.003, 0.28),    # chin
        ((0.0, -0.99, -0.18), 0.009, 0.10),    # nose
        ((0.0, 0.60, 0.55), 0.010, 0.60),      # round back of the skull
    ))


EYE_DIR = (0.34, -0.93, -0.13)
EYE_W, EYE_H = 0.071, 0.081
BROW_DIR = (0.33, -0.89, 0.12)
BROW_W, BROW_H = 0.049, 0.011
MOUTH_DIR = (0.0, -0.84, -0.54)
MOUTH_W, MOUTH_H = 0.053, 0.034


class Feature:
    """A face piece lying on the head: its vertices keep their (s, t)
    grid coordinates so shape keys can re-place them."""

    def __init__(self, head, dir_, w, h, off):
        self.head, self.m, self.w, self.h, self.off = head, Vector(dir_).normalized(), w, h, off
        m = self.m
        tu = Vector((0, 0, 1)).cross(m).normalized()
        self.tu = tu if tu.x >= 0 else -tu
        tv = m.cross(self.tu).normalized()
        self.tv = tv if tv.z >= 0 else -tv
        self.R = head.radius(m)
        self.idx = []  # (vertex index, s, t)

    def place(self, s, t, w=None):
        w = self.w if w is None else w
        d = (self.m * self.R + self.tu * (s * w / 2) + self.tv * (t * self.h / 2)).normalized()
        return self.head.point(d, self.off)


def disc_patch(part, feat, rect, rings=5, segs=22):
    """Round patch: centre + rings. UV is planar (s, t) in the rect."""
    c = part.add_vert(feat.place(0, 0))
    feat.idx.append((c, 0.0, 0.0))
    first = len(part.verts)
    # (The last ring is only the dark line of the lids: a closed eye shows nothing else.)
    radii = [0.92 * k / (rings - 1) for k in range(1, rings)] + [1.0]
    for r in radii:
        for j in range(segs):
            a = 2 * math.pi * j / segs
            s, t = r * math.cos(a), r * math.sin(a)
            i = part.add_vert(feat.place(s, t))
            feat.idx.append((i, s, t))
    uv = lambda s, t: K.uv_rect(rect, 0.5 + 0.5 * s, 0.5 + 0.5 * t)
    st = {i: (s, t) for i, s, t in feat.idx}
    for j in range(segs):
        a, b = first + j, first + (j + 1) % segs
        part.faces.append((c, a, b))
        part.uvs.append([uv(*st[c]), uv(*st[a]), uv(*st[b])])
    for k in range(rings - 1):
        for j in range(segs):
            a = first + k * segs + j
            b = first + k * segs + (j + 1) % segs
            c2 = b + segs
            d = a + segs
            part.faces.append((a, d, c2, b))
            part.uvs.append([uv(*st[a]), uv(*st[d]), uv(*st[c2]), uv(*st[b])])


def grid_patch(part, feat, rect, nu, nv):
    base = len(part.verts)
    for j in range(nv + 1):
        for i in range(nu + 1):
            s, t = -1 + 2 * i / nu, -1 + 2 * j / nv
            k = part.add_vert(feat.place(s, t))
            feat.idx.append((k, s, t))
    for j in range(nv):
        for i in range(nu):
            a = base + j * (nu + 1) + i
            part.faces.append((a, a + 1, a + nu + 2, a + nu + 1))
            part.uvs.append([K.uv_rect(rect, i / nu, j / nv), K.uv_rect(rect, (i + 1) / nu, j / nv),
                             K.uv_rect(rect, (i + 1) / nu, (j + 1) / nv), K.uv_rect(rect, i / nu, (j + 1) / nv)])


def lash_patch(part, feat, side, rect):
    """Three curved lashes at the outer top corner of an eye; they keep
    eye (s, t) coordinates so blinking takes them along."""
    for a, long, bend in ((56, 0.20, -6), (37, 0.27, -9), (18, 0.24, -12)):
        ids = []
        for r, b in ((0.93, a + 8.5), (0.93, a - 8.5), (1.0 + long * 0.55, a - 3.5 + bend * 0.5), (1.0 + long, a + bend), (1.0 + long * 0.55, a + 4.0 + bend * 0.5)):
            s, t = side * r * math.cos(math.radians(b)), r * math.sin(math.radians(b))
            i = part.add_vert(feat.place(s, t))
            feat.idx.append((i, s, t))
            ids.append(i)
        for f in ((0, 1, 2, 4), (4, 2, 3)):
            q = [ids[k] for k in (f if side < 0 else f[::-1])]
            part.faces.append(tuple(q))
            part.uvs.append([K.uv_rect(rect, 0.5, 0.5)] * len(q))


def head_parts(arm, head, skin_mat, face_mat, lashes=False):
    """Head mesh and the face (eyes, brows, mouth) with shape keys:
    Blink, Happy, Wide, Talk, Smile, Oh, BrowUp, BrowSad, BrowThink."""
    hp = K.Part("Head", skin_mat, K.const("Head"))
    K.head_mesh(hp, head, n_lon=36, n_lat=22, rect=SKIN_HEAD, lon0=math.pi)

    face = K.Part("Face", face_mat, K.const("Head"))
    eyes, brows = [], []
    for side in (1, -1):
        f = Feature(head, (EYE_DIR[0] * side, EYE_DIR[1], EYE_DIR[2]), EYE_W, EYE_H, 0.0016)
        disc_patch(face, f, FACE_EYE)
        if lashes:
            lash_patch(face, f, side, FACE_BROW)
        eyes.append(f)
    for side in (1, -1):
        f = Feature(head, (BROW_DIR[0] * side, BROW_DIR[1], BROW_DIR[2]), BROW_W, BROW_H, 0.0016)
        f.side = side
        grid_patch(face, f, FACE_BROW, 6, 1)
        brows.append(f)
    mouth = Feature(head, MOUTH_DIR, MOUTH_W, MOUTH_H, 0.0013)
    grid_patch(face, mouth, FACE_MOUTH, 8, 2)

    def eye_key(fn):
        pts = list(face.verts)
        for f in eyes:
            for i, s, t in f.idx:
                pts[i] = f.place(*fn(s, t))
        return pts

    def mouth_key(upper, lower, width=1.0):
        pts = list(face.verts)
        for i, s, t in mouth.idx:
            y = lerp(lower(s), upper(s), (t + 1) / 2)
            pts[i] = mouth.place(s, y, MOUTH_W * width)
        return pts

    def brow_key(lift, tilt, arch=0.9):
        pts = list(face.verts)
        for f in brows:
            for i, s, t in f.idx:
                inner = -s * f.side  # +1 at the nose end
                thick = 0.35 + 0.65 * (1 - s * s) ** 0.5 + 0.15 * inner
                y = t * thick + lift + tilt * inner + arch * (1 - s * s)
                pts[i] = f.place(s, y)
        return pts

    rim = lambda s, t: 1.0 if s * s + t * t > 0.94 else 0.0
    smile_up = lambda s: -0.20 + 0.62 * s * s
    smile_lo = lambda s: smile_up(s) - 0.34 * (1 - s * s) - 0.10
    neutral = mouth_key(smile_up, smile_lo)
    nb = brow_key(0, 0)
    for f in brows:
        for i, s, t in f.idx:
            neutral[i] = nb[i]
    face.verts = neutral
    face.shape_keys = {
        "Blink": eye_key(lambda s, t: (s, -0.30 + 0.16 * (1 - s * s) + 0.09 * t * rim(s, t))),
        "Happy": eye_key(lambda s, t: (s * 1.05, -0.28 + 0.52 * max(0.0, 1 - s * s) ** 0.8 + 0.13 * t * rim(s, t))),
        "Wide": eye_key(lambda s, t: (s * 1.08, t * 1.10)),
        "Talk": mouth_key(lambda s: -0.10 + 0.40 * s * s, lambda s: -0.10 + 0.40 * s * s - 1.45 * max(0.0, 1 - s * s) ** 0.7 - 0.05, 0.92),
        "Smile": mouth_key(lambda s: -0.30 + 0.70 * s * s, lambda s: -0.30 + 0.70 * s * s - 1.25 * (1 - s * s) - 0.06, 1.18),
        "Oh": mouth_key(lambda s: 0.45 * math.sqrt(max(0, 1 - s * s)) + 0.10, lambda s: -1.0 * math.sqrt(max(0, 1 - s * s)) - 0.10, 0.50),
        "BrowUp": brow_key(1.8, 0),
        "BrowSad": brow_key(0.8, 1.5, 0.3),
        "BrowThink": brow_key(1.0, -1.2),
    }
    return [hp, face]


def ears(arm, head, skin_mat):
    p = K.Part("Ears", skin_mat, K.const("Head"))
    for side in (1, -1):
        d = Vector((side * 1.0, 0.06, -0.10)).normalized()
        c = head.point(d, -0.006)
        rings = []
        for k in range(5):
            t = -1 + 2 * k / 4
            x = c.x + side * (0.016 * t + 0.004)
            r = math.sqrt(max(0.0, 1 - t * t)) * 0.95 + 0.05
            rings.append(K.ring(Vector((x, c.y + 0.004, c.z)), Vector((0, 1, 0)), Vector((0, 0, 1)), 0.025 * r, 0.036 * r, 10))
        K.loft(p, rings, SKIN_BODY, cap_start=True, cap_end=True)
    return p


def neck(arm, skin_mat, top=0.84):
    p = K.Part("Neck", skin_mat, K.chain_weights(arm, ["neck_01", "Head"], 0.02))
    a = K.joint(arm, "spine_03")
    rings = [K.ring(v(0, 0.005, z), v(1, 0, 0), v(0, 1, 0), 0.040, 0.038, 12) for z in (0.70, 0.75, 0.80, top)]
    K.loft(p, rings, SKIN_BODY)
    return p


def hands(arm, skin_mat):
    out = []
    for side, sx in (("l", 1), ("r", -1)):
        bones = ["hand_" + side]
        fingers = {}
        for f in ("index", "middle", "ring", "pinky", "thumb"):
            fingers[f] = [f"{f}_0{i}_{side}" for i in (1, 2, 3)]

        def wfn(p, side=side, fingers=fingers):
            hand = K.joint(arm, "hand_" + side)
            best = None
            for f, ch in fingers.items():
                fn = K.chain_weights(arm, ch, 0.006)
                a = K.joint(arm, ch[0])
                b = K.joint(arm, ch[-1], tail=True)
                ab = b - a
                t = max(0, min(1, (p - a).dot(ab) / ab.length_squared))
                d = (a + ab * t - p).length
                if best is None or d < best[0]:
                    best = (d, fn, a)
            # palm vertices (between wrist and knuckles) stay on the hand
            d, fn, a = best
            along = (p - hand).dot(Vector((sx, 0, 0)))
            knuck = (a - hand).dot(Vector((sx, 0, 0)))
            if d > 0.012 or along < knuck - 0.004:
                return {"hand_" + side: 1.0}
            return fn(p)
        p = K.Part("Hand_" + side, skin_mat, wfn)
        wrist = K.joint(arm, "hand_" + side)
        kn = K.joint(arm, "middle_01_" + side)
        # palm: rounded box loft along X
        rings = []
        for k, (x, ry, rz) in enumerate(((-0.012, 0.022, 0.016), (0.0, 0.026, 0.018), (0.02, 0.031, 0.019),
                                         (0.036, 0.032, 0.018), (0.046, 0.029, 0.014))):
            c = Vector((wrist.x + sx * x, wrist.y + 0.002, wrist.z - 0.001))
            sq = lambda t: 1.0 / (abs(math.cos(t)) ** 3 + abs(math.sin(t)) ** 3) ** (1 / 3)
            rings.append(K.ring(c, v(0, 1, 0), v(0, 0, 1), ry, rz, 12, sq))
        K.loft(p, rings, SKIN_BODY, cap_start=True, cap_end=True)
        mid_y = K.joint(arm, "middle_01_" + side).y
        for f, ch in fingers.items():
            a = K.joint(arm, ch[0])
            b = K.joint(arm, ch[-1], tail=True)
            if f != "thumb":
                # fingers held close together: a soft, rounded child's hand
                a = Vector((a.x, mid_y + (a.y - mid_y) * 0.62, a.z))
                b = Vector((b.x, mid_y + (b.y - mid_y) * 0.55, b.z))
            if f == "thumb":
                r0, r1 = 0.0118, 0.0100
            elif f == "pinky":
                r0, r1 = 0.0090, 0.0082
            else:
                r0, r1 = 0.0105, 0.0094
            K.loft(p, K.capsule_rings(a - (b - a).normalized() * 0.004, b, r0, r1, n=6, rings=3), SKIN_BODY,
                   cap_start=True, cap_end=True)
        out.append(p)
    return out


def shins(arm, skin_mat, below_knee=0.13, r0=0.022):
    """Lower legs inside the trousers, so no hole shows when a hem lifts.
    They start below the knee: a cap at the joint pokes out when it bends."""
    out = []
    for side in ("l", "r"):
        p = K.Part("Shin_" + side, skin_mat, K.chain_weights(arm, ["calf_" + side, "foot_" + side], 0.04))  # bends like the trousers
        a = K.joint(arm, "calf_" + side) + Vector((0, 0, -below_knee))
        b = K.joint(arm, "foot_" + side)
        K.loft(p, K.capsule_rings(a, b + Vector((0, 0, -0.012)), r0, min(r0, 0.025), n=8, rings=3), SKIN_BODY,
               cap_start=True, cap_end=True)
        out.append(p)
    return out


def foot_rings(arm, side, scale=1.0, lift=0.0):
    f = K.joint(arm, "foot_" + side)
    cx = f.x
    rings = []
    prof = ((0.040, 0.040, 0.028, 0.028), (0.022, 0.042, 0.036, 0.034), (-0.010, 0.037, 0.040, 0.030),
            (-0.045, 0.031, 0.043, 0.024), (-0.075, 0.027, 0.041, 0.020), (-0.098, 0.024, 0.033, 0.015),
            (-0.110, 0.022, 0.018, 0.010))
    for y, zc, rx, rz in prof:
        def shp(t):
            return 0.75 if math.sin(t) < 0 else 1.0
        r = K.ring(Vector((cx, y, zc + lift)), v(1, 0, 0), v(0, 0, 1), rx * scale, rz * scale, 12)
        r = [Vector((q.x, q.y, max(q.z, 0.012 + lift))) for q in r]
        rings.append(r)
    return rings


def feet(arm, skin_mat):
    out = []
    for side in ("l", "r"):
        p = K.Part("Foot_" + side, skin_mat, K.chain_weights(arm, ["foot_" + side, "ball_" + side], 0.02))
        K.loft(p, foot_rings(arm, side, scale=0.92), SKIN_BODY, cap_start=True, cap_end=True)
        out.append(p)
    return out


def sandals(arm, mat, strap_mat):
    out = []
    for side in ("l", "r"):
        f = K.joint(arm, "foot_" + side)
        p = K.Part("Sandal_" + side, mat, K.chain_weights(arm, ["foot_" + side, "ball_" + side], 0.02))
        sole_shape = lambda t: 1.0 - 0.18 * max(0.0, math.sin(t))  # narrower heel (+Y)
        rings = [K.ring(Vector((f.x, -0.035, z)), v(1, 0, 0), v(0, 1, 0), 0.048, 0.085, 16, sole_shape) for z in (0.0, 0.013)]
        K.loft(p, rings, SANDAL, cap_start=True, cap_end=True)
        # straps: arcs over the foot
        for y, wdt in ((-0.052, 0.014), (0.004, 0.012)):
            arcs = []
            for yy in (y - wdt / 2, y + wdt / 2):
                arc = []
                for j in range(9):
                    t = math.pi * j / 8
                    # just outside the foot: toe strap and ankle strap
                    rx = 0.043 if y < -0.02 else 0.040
                    rz = 0.039 if y < -0.02 else 0.063
                    arc.append(Vector((f.x + math.cos(t) * rx, yy, 0.012 + math.sin(t) * rz)))
                arcs.append(arc)
            K.loft(p, arcs, (SANDAL[0], SANDAL[1] + SANDAL[3] * 0.5, SANDAL[2], SANDAL[3] * 0.5), u_wrap=False)
        out.append(p)
    return out


# ---------------------------------------------------------------- textures

def _paint_head(reg_shape):
    ys_, xs_, U, V = reg_shape
    lon = math.pi + 2 * math.pi * U
    lat = -math.pi / 2 + math.pi * V
    dx = np.sin(lon) * np.cos(lat)
    dy = -np.cos(lon) * np.cos(lat)
    dz = np.sin(lat)
    reg = np.zeros(U.shape + (3,), np.float32)
    reg[:] = SKIN
    reg = blend(reg, SKIN_SHADE, 0.55 * np.clip((-dz - 0.55) / 0.35, 0, 1))      # under the chin
    reg = blend(reg, srgb(0.86, 0.64, 0.50), 0.35 * np.exp(-(dx ** 2 + (dy + 0.85) ** 2 + (dz - 0.35) ** 2) / 0.12))
    for side in (1, -1):
        d2 = (dx - 0.50 * side) ** 2 + (dy + 0.78) ** 2 + (dz + 0.32) ** 2
        reg = blend(reg, BLUSH, 0.70 * np.exp(-d2 / 0.026))
    # nose: warm tip, a soft shadow under it
    reg = blend(reg, srgb(0.88, 0.58, 0.46), 0.40 * np.exp(-(dx ** 2 + (dy + 1.0) ** 2 + (dz + 0.17) ** 2) / 0.004))
    reg = blend(reg, SKIN_SHADE, 0.35 * np.exp(-((dx / 1.6) ** 2 + (dy + 0.98) ** 2 + (dz + 0.27) ** 2) / 0.0025))
    n = noise(U.shape, 18, 3)[..., None]
    return reg * (0.97 + 0.06 * n)


def _paint_eye(U, V):
    sd = 2 * U - 1
    td = 2 * V - 1
    r = np.sqrt(sd * sd + td * td)
    # The white, a little shaded under the lid; a big brown iris that almost fills it.
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = srgb(0.97, 0.96, 0.95)
    col = blend(col, srgb(0.74, 0.70, 0.72), 0.55 * np.clip((td - 0.10) / 0.7, 0, 1))
    ir = np.sqrt((sd / 0.79) ** 2 + ((td + 0.03) / 1.04) ** 2)
    iris = np.zeros(U.shape + (3,), np.float32)
    iris[:] = EYE_BROWN
    iris = blend(iris, EYE_DARK, 0.92 * np.clip((td + 0.10) / 0.85, 0, 1) ** 1.2)
    ring_a = soft(np.abs(np.sqrt(sd ** 2 + (td + 0.12) ** 2) - 0.54) - 0.16, 0.06) * np.clip(-td * 1.4 + 0.2, 0, 1)
    iris = blend(iris, EYE_AMBER, 0.85 * ring_a)
    iris = blend(iris, EYE_DARK, soft(np.sqrt(sd ** 2 + (td + 0.05) ** 2) - 0.33, 0.05))
    iris = blend(iris, EYE_DARK, 0.85 * soft(0.90 - ir, 0.05))
    col = blend(col, iris, soft(ir - 1.0, 0.035))
    # The dark line of the lid: strong above, thin below.
    lash = 0.925 - 0.17 * np.clip(td + 0.10, 0, 1) ** 1.3
    col = blend(col, EYE_DARK, soft(lash - r, 0.035))
    col = blend(col, srgb(1, 1, 1), soft(np.sqrt((sd + 0.30) ** 2 + (td - 0.30) ** 2) - 0.24, 0.035))
    col = blend(col, srgb(1, 1, 1), 0.9 * soft(np.sqrt((sd - 0.30) ** 2 + (td + 0.38) ** 2) - 0.10, 0.03))
    return col


def _paint_mouth(U, V):
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = MOUTH
    col = blend(col, TONGUE, soft(V - 0.34, 0.08) * soft(np.abs(U - 0.5) - 0.32, 0.08))
    edge = np.minimum(np.minimum(U, 1 - U) * 3.0, np.minimum(V, 1 - V))
    return blend(col, MOUTH_LINE, soft(edge - 0.10, 0.06))


def _paint_hair(U, V, color):
    """U round the head, V from the crown (0) to the hairline (1)."""
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = color
    strands = noise((U.shape[0], U.shape[1]), 3, 11)
    strands = 0.5 * strands + 0.5 * noise((U.shape[0], U.shape[1]), 1.5, 12)
    col = col * (0.80 + 0.45 * strands[..., None])
    sheen = np.exp(-((V - 0.42) / 0.10) ** 2) * (0.55 + 0.45 * strands)
    col = blend(col, color * 2.6 + srgb(0.10, 0.10, 0.14), 0.45 * sheen)
    col = blend(col, color * 0.6, 0.6 * smoothstep_np(0.85, 1.0, V))
    return col


def smoothstep_np(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def paint_body(folder, name, size=1024, hair_color=None, shoe_color=None):
    """Skin + face + hair + footwear atlas for one kid."""
    img = np.zeros((size, size, 3), np.float32)
    img[:] = SKIN
    g = grid(size, size, SKIN_HEAD)
    img[g[0], g[1]] = _paint_head(g)
    ys, xs, U, V = grid(size, size, SKIN_BODY)
    img[ys, xs] = SKIN * (0.97 + 0.05 * noise(U.shape, 10, 5)[..., None])
    ys, xs, U, V = grid(size, size, FACE_EYE)
    img[ys, xs] = _paint_eye(U, V)
    ys, xs, U, V = grid(size, size, FACE_MOUTH)
    img[ys, xs] = _paint_mouth(U, V)
    ys, xs, U, V = grid(size, size, FACE_BROW)
    img[ys, xs] = BROW
    ys, xs, U, V = grid(size, size, HAIR)
    img[ys, xs] = _paint_hair(U, V, HAIR_COLOR if hair_color is None else hair_color)
    ys, xs, U, V = grid(size, size, SANDAL)
    c = np.zeros(U.shape + (3,), np.float32)
    c[:] = SANDAL_COLOR
    c = c * (0.90 + 0.15 * noise(U.shape, 6, 21)[..., None])
    edge = np.minimum(V, 1 - V)
    img[ys, xs] = blend(c, SANDAL_COLOR * 0.6, soft(edge - 0.05, 0.03))
    ys, xs, U, V = grid(size, size, SHOE)
    sc = SANDAL_COLOR if shoe_color is None else shoe_color
    img[ys, xs] = sc * (0.92 + 0.12 * noise(U.shape, 8, 22)[..., None])
    return image_from_array(name, img, folder)
