# The six outfits of the premium kids. Every outfit uses the same head,
# face, hands, body and rig (the child's identity stays), and only its
# clothes differ. Used by build_kid.py.
#
# Materials:
#   Body    - T_Kid_Body (shared by all outfits): skin, face, hair, sandals
#   Clothes - tinted with the picked colour (T_Kid_ClothPlain / ClothPrint)
#   Hijab   - tinted with a pastel of the picked colour (hijab, orna)
#   Veil    - the same hijab texture, not tinted (white school hijab)
#   Trim    - one atlas per outfit: embroidery, prints, white cotton, shoes
import math
import numpy as np
import kidlib as K
import kidparts as P
import build_boy as B
import build_girl as G
from kidlib import v, smoothstep, lerp
from kidparts import srgb, blend, soft, noise, grid, smoothstep_np
from mathutils import Vector

TEX = B.TEX
CL_BODY = B.CL_KURTA          # (0, 0, 0.6, 1): tunic, trousers, skirt
CL_SLEEVE = B.CL_SLEEVE       # (0.6, 0, 0.4, 1): sleeves, tie, ribbons
TR_SHOE = (0.12, 0.40, 0.08, 0.20)
# plain colours for sewn-on flowers (girls wear no cap: its place in the atlas is free)
SW_PETAL = (0.22, 0.42, 0.10, 0.10)
SW_HEART = (0.36, 0.42, 0.10, 0.10)
SW_LEAF = (0.50, 0.42, 0.10, 0.10)

BOY = ("panjabi", "lungi", "school")
GIRL = ("salwar", "frock", "school_girl")
# game outfit id -> outfit
GAME_IDS = {"bd_panjabi": "panjabi", "bd_lungi": "lungi", "bd_school": "school",
            "bd_salwar": "salwar", "bd_frock": "frock", "bd_school_girl": "school_girl"}
# preview tints (the game tints with the picked colour instead)
PREVIEW = {"panjabi": (0.62, 0.86, 0.76), "lungi": (0.93, 0.66, 0.20), "school": (0.16, 0.22, 0.42),
           "salwar": (0.95, 0.66, 0.78), "frock": (0.88, 0.30, 0.30), "school_girl": (0.55, 0.75, 0.95)}

WHITE = srgb(0.90, 0.90, 0.87)   # white cloth, kept below pure white so it does not glare


# ----------------------------------------------------------------- weights

def skirt_weights(arm, calf_follow=0.0, hem_z=0.2, follow=0.94, split=0.03, full_z=0.32):
    """Torso to hem: spine by height, the skirt below the hips follows the
    thighs (and near the hem a little of the shins), shoulders the arms.
    follow: how much it goes with the thighs. split: half width of the band
    where left turns into right (wide = one soft drape, no peak at a knee).
    full_z: the height from which it follows fully (higher = covers a lap)."""
    spine = K.by_axis_weights(arm, ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01"], blend=0.035)
    arm_l = K.chain_weights(arm, ["clavicle_l", "upperarm_l"], 0.02)
    arm_r = K.chain_weights(arm, ["clavicle_r", "upperarm_r"], 0.02)
    hip_z = K.joint(arm, "pelvis").z
    knee_z = K.joint(arm, "calf_l").z

    def f(p):
        w = dict(spine(p))
        k = follow * smoothstep(hip_z + 0.02, full_z, p.z)
        if k > 0:
            wl = smoothstep(-split, split, p.x)
            kc = calf_follow * smoothstep(knee_z + 0.02, hem_z, p.z)
            w = {b: x * (1 - k) for b, x in w.items()}
            for side, ws in (("l", wl), ("r", 1 - wl)):
                w[f"thigh_{side}"] = w.get(f"thigh_{side}", 0) + k * ws * (1 - kc)
                w[f"calf_{side}"] = w.get(f"calf_{side}", 0) + k * ws * kc
        ka = smoothstep(0.075, 0.13, abs(p.x)) * smoothstep(0.64, 0.72, p.z)
        if ka > 0:
            aw = arm_l(p) if p.x > 0 else arm_r(p)
            w = {b: x * (1 - ka) for b, x in w.items()}
            for b, x in aw.items():
                w[b] = w.get(b, 0) + x * ka
        return w
    return f


def sleeve_weights(arm, side):
    return K.chain_weights(arm, [f"clavicle_{side}", f"upperarm_{side}", f"lowerarm_{side}", f"hand_{side}"], 0.035)


def leg_weights(arm, side):
    return K.chain_weights(arm, [f"thigh_{side}", f"calf_{side}", f"foot_{side}"], 0.04)


# ------------------------------------------------------------ garment parts

def rows_at(rows, z):
    for (z0, *a), (z1, *b) in zip(rows, rows[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return tuple(lerp(x, y, t) for x, y in zip(a, b))
    return rows[-1][1:] if z < rows[-1][0] else rows[0][1:]


def front_at(rows, x, z):
    rx, rf, rb = rows_at(rows, z)
    return -rf * math.sqrt(max(0.0, 1 - (x / rx) ** 2))


def tunic(name, rows, mat, rect, weights, turn=True):
    p = K.Part(name, mat, weights)
    rings = [B.body_ring(*row) for row in rows]
    if turn:
        z, rx, rf, rb = rows[-1]
        rings.append(B.body_ring(z + 0.02, rx - 0.010, rf - 0.010, rb - 0.010))
    K.loft(p, rings, rect)
    return p


def band(name, rows, z0, z1, mat, rect, weights, grow=0.0022, turn=False):
    """A band on top of a garment between heights z0 > z1 (hem, belt)."""
    p = K.Part(name, mat, weights)
    zs = (z0, (z0 + z1) / 2, z1)
    rings = [B.body_ring(z, *rows_at(rows, z), grow=grow) for z in zs]
    if turn:
        rx, rf, rb = rows_at(rows, z1)
        rings.append(B.body_ring(z1 + 0.004, rx - 0.006, rf - 0.006, rb - 0.006))
    K.loft(p, rings, rect)
    return p


def sleeves(arm, name, prof, mat, rect, turn=False):
    out = []
    for side, sx in (("l", 1), ("r", -1)):
        sl = K.Part(f"{name}_{side}", mat, sleeve_weights(arm, side))
        sh = K.joint(arm, "upperarm_" + side)
        # Closed at the shoulder: a round cap that goes into the tunic.
        x0, r0 = prof[0]
        pr = ([(x0 - 0.040, r0 * 0.40), (x0 - 0.024, r0 * 0.80)] if x0 < 0.1 else []) + list(prof)
        if turn:
            x, r = pr[-1]
            pr.append((x - 0.006, r - 0.008))
        rr = [K.ring(Vector((sx * x, sh.y, sh.z - 0.002)), v(0, 1, 0), v(0, 0, 1), r, r * 0.97, 14) for x, r in pr]
        if sx < 0:   # (so that both sleeves look outwards)
            rr = [r[::-1] for r in rr]
        K.loft(sl, rr, rect, cap_start=x0 < 0.1)
        out.append(sl)
    return out


def forearms(arm, mat):
    """Bare forearms for short sleeves."""
    out = []
    for side, sx in (("l", 1), ("r", -1)):
        p = K.Part("Forearm_" + side, mat, sleeve_weights(arm, side))
        sh = K.joint(arm, "upperarm_" + side)
        a = Vector((sx * 0.15, sh.y, sh.z - 0.002))
        b = Vector((sx * 0.352, sh.y, sh.z - 0.002))
        K.loft(p, K.capsule_rings(a, b, 0.034, 0.026, n=10, rings=4), P.SKIN_BODY, cap_start=True, cap_end=True)
        out.append(p)
    return out


def legs(arm, name, prof, mat, rect):
    out = []
    for side in ("l", "r"):
        lg = K.Part(f"{name}_{side}", mat, leg_weights(arm, side))
        cx = K.joint(arm, "thigh_" + side).x
        rr = [K.ring(Vector((cx, -0.004, z)), v(1, 0, 0), v(0, 1, 0), r, r * 0.95, 14) for z, r in prof]
        K.loft(lg, rr, rect)
        out.append(lg)
    return out


def shoes(arm, mat, rect):
    # keep the UVs inside the shoe colour (the caps sit on the rect edges)
    rect = (rect[0] + rect[2] * 0.15, rect[1] + rect[3] * 0.15, rect[2] * 0.7, rect[3] * 0.7)
    out = []
    for side in ("l", "r"):
        sh = K.Part("Shoe_" + side, mat, K.chain_weights(arm, ["foot_" + side, "ball_" + side], 0.02))
        K.loft(sh, P.foot_rings(arm, side, scale=1.08, lift=-0.010), rect, cap_start=True, cap_end=True)
        out.append(sh)
    return out


def boy_hair(head, mat):
    def hairline(lon):
        a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)
        base = lerp(0.50, -0.05, smoothstep(0.3, 1.45, a))
        base = lerp(base, -0.30, smoothstep(1.2, 1.5, a) * (1 - smoothstep(1.5, 1.75, a)))
        base = lerp(base, -0.55, smoothstep(1.7, 2.9, a))
        fringe = 0.07 * (1 - smoothstep(0.2, 1.0, a)) * (0.5 + 0.5 * math.cos(lon * 9))
        clumps = 0.035 * smoothstep(0.9, 1.4, a) * (0.5 + 0.5 * math.cos(lon * 16))
        return base - fringe - clumps
    hair = K.Part("Hair", mat, K.const("Head"))
    K.shell(hair, head, hairline, lambda t, lon: lerp(0.016, 0.004, t) + 0.003 * t * (0.5 + 0.5 * math.cos(lon * 16)),
            n_lon=48, rows=7, rim=0.0005, rect=P.HAIR_UV)
    return hair


def boy_hair_full(head, mat):
    """Boy without a cap: a little more volume on top and a side fringe."""
    def hairline(lon):
        a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)
        base = lerp(0.46, -0.05, smoothstep(0.35, 1.45, a))
        base = lerp(base, -0.30, smoothstep(1.2, 1.5, a) * (1 - smoothstep(1.5, 1.75, a)))
        base = lerp(base, -0.55, smoothstep(1.7, 2.9, a))
        fringe = 0.09 * (1 - smoothstep(0.1, 0.9, a)) * (0.5 + 0.5 * math.cos(lon * 7 + 0.6))
        return base - fringe
    hair = K.Part("Hair", mat, K.const("Head"))
    K.shell(hair, head, hairline, lambda t, lon: lerp(0.026, 0.005, t) + 0.004 * (1 - t) * (0.5 + 0.5 * math.cos(lon * 11))
            + 0.004 * t * (0.5 + 0.5 * math.cos(lon * 16)),
            n_lon=48, rows=8, rim=0.0005, rect=P.HAIR_UV, lat_top=math.pi / 2 - 0.08)
    # a swept fringe of broad flat locks over the forehead, and a tuft at the crown
    for k, (lon, lat, down, swing, w) in enumerate(((-0.66, 0.84, 0.56, -0.12, 0.040), (-0.38, 0.92, 0.60, 0.04, 0.044), (-0.08, 0.95, 0.60, 0.16, 0.046), (0.22, 0.95, 0.62, 0.26, 0.044), (0.50, 0.90, 0.60, 0.30, 0.040), (0.74, 0.80, 0.54, 0.24, 0.034))):
        rows_ = []
        for i in range(6):
            t = i / 5
            wide = w * (0.75 + 0.45 * math.sin(math.pi * min(1.0, t * 1.15))) * (1 - t ** 3 * 0.88)
            up = 0.017 + 0.007 * math.sin(math.pi * t) - 0.011 * t + 0.0012 * (k % 2)
            line = []
            for j in range(5):
                s = -1 + j / 2
                d = K.sphere_dir(lon + swing * t + s * wide / 0.178, lat - down * t)
                line.append(head.point(d, up + 0.005 * (1 - s * s) - (0.010 if abs(s) == 1 else 0)))
            rows_.append(line)
        K.loft(hair, rows_[::-1], P.HAIR_UV, u_wrap=False)
    a = head.point(K.sphere_dir(3.0, 1.2), 0.018)
    K.loft(hair, K.capsule_rings(a, a + Vector((0.004, 0.022, 0.026)), 0.012, 0.003, n=8, rings=3), P.HAIR_UV, cap_start=True, cap_end=True)
    return hair


def girl_hair(arm, head, mat, ribbon_mat, ribbon_rect):
    """Neat hair with a soft fringe and two short plaits tied with ribbons."""
    def hairline(lon):
        a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)
        base = lerp(0.42, -0.20, smoothstep(0.30, 1.45, a))
        base = lerp(base, -0.85, smoothstep(1.5, 2.9, a))
        fringe = 0.05 * (1 - smoothstep(0.15, 0.85, a)) * (0.5 + 0.5 * math.cos(lon * 10))
        return base - fringe
    hair = K.Part("Hair", mat, K.const("Head"))
    K.shell(hair, head, hairline, lambda t, lon: lerp(0.020, 0.007, t), n_lon=40, rows=7, rim=0.0006,
            rect=P.HAIR_UV, lat_top=math.pi / 2 - 0.08)
    ribbons = K.Part("Ribbons", ribbon_mat, K.const("Head"))
    for side in (1, -1):
        d = Vector((0.80 * side, 0.50, -0.30)).normalized()
        top = head.point(d, -0.004)
        bot = top + Vector((0.012 * side, 0.020, -0.120))
        K.loft(hair, K.capsule_rings(top, bot, 0.024, 0.012, n=10, rings=5), P.HAIR_UV, cap_start=True, cap_end=True)
        knot = top.lerp(bot, 0.22)
        rr = [K.ring(knot + Vector((0, 0, dz)), v(1, 0, 0), v(0, 1, 0), r, r, 10) for dz, r in ((0.008, 0.019), (0.0, 0.026), (-0.008, 0.019))]
        K.loft(ribbons, rr, ribbon_rect, cap_start=True, cap_end=True)
        for wing in (1, -1):  # bow loops
            c = knot + Vector((0, 0.012 * wing, 0.004))
            K.loft(ribbons, K.capsule_rings(knot, c + Vector((0.012 * side, 0.020 * wing, 0.010)), 0.011, 0.008, n=6, rings=3),
                   ribbon_rect, cap_start=True, cap_end=True)
    return [hair, ribbons]


def blooms(part, place, spots, out):
    """Sewn-on flowers. place(u, v): the cloth at u metres to the side and v up; spots: (u, v, size, turn);
    out(p): which way the cloth looks there."""
    def leaf(c, ang, long, wide, rect, lift):
        q = [(0, 0), (long * .35, wide), (long * .75, wide * .8), (long, 0), (long * .75, -wide * .8), (long * .35, -wide)]
        ps = [place(c[0] + x * math.cos(ang) - y * math.sin(ang), c[1] + x * math.sin(ang) + y * math.cos(ang)) for x, y in q]
        n = out(ps[0]); ids = [part.add_vert(p + n * lift) for p in ps]
        nn = (ps[1] - ps[0]).cross(ps[3] - ps[0]) + (ps[3] - ps[0]).cross(ps[5] - ps[0])
        part.faces.append(tuple(ids if nn.dot(n) > 0 else ids[::-1])); part.uvs.append([K.uv_rect(rect, .5, .5)] * 6)
    for u, v_, r, turn in spots:
        for k in (0, 1): leaf((u, v_), turn + 0.9 + k * 2.1, r * 1.55, r * .30, SW_LEAF, 0.0010)
        for k in range(5): leaf((u, v_), turn + 2 * math.pi * k / 5, r, r * .42, SW_PETAL, 0.0020)
        for k in range(1): leaf((u - r * .24, v_), 0.0, r * .48, r * .24, SW_HEART, 0.0030)


def hijab(arm, head, mat, trim_mat):
    """The salwar hijab: hood with a curved face opening, drape with folds,
    lace at the drape hem."""
    hood = K.Part("Hood", mat, K.const("Head"))
    K.shell(hood, head, G.hijab_edge, lambda t, lon: 0.012 + 0.012 * t * t, n_lon=44, rows=10, rim=0.006,
            rect=G.HJ_HOOD, lat_top=math.pi / 2 - 0.10)
    hw = K.by_axis_weights(arm, ["spine_03", "neck_01", "Head"], blend=0.03)
    drape = K.Part("Drape", mat, hw)
    rows = [
        (0.850, 0.126, 0.080, 0.126, 0.0, 0.058),
        (0.815, 0.140, 0.098, 0.130, 0.006, 0.042),
        (0.785, 0.150, 0.114, 0.125, 0.015, 0.032),
        (0.755, 0.160, 0.126, 0.118, 0.028, 0.036),
        (0.720, 0.168, 0.136, 0.116, 0.040, 0.052),
        (0.685, 0.172, 0.144, 0.116, 0.045, 0.070),
    ]
    rings = [G.drape_ring(z, rx, rf, rb, folds=fo, hem_drop=hd) for z, rx, rf, rb, fo, hd in rows]
    z, rx, rf, rb, fo, hd = rows[-1]
    rings.append(G.drape_ring(z + 0.012, rx - 0.008, rf - 0.008, rb - 0.008, folds=fo, hem_drop=hd))
    K.loft(drape, rings, G.HJ_DRAPE)
    out = [hood, drape]
    if trim_mat is not None:
        lace = K.Part("DrapeLace", trim_mat, hw)
        rings = [G.drape_ring(z + dz, rx + g, rf + g, rb + g, folds=fo, hem_drop=hd) for dz, g in ((0.010, 0.0025), (0.0, 0.0028), (-0.012, 0.0010))]
        K.loft(lace, rings, B.TR_COLLAR)
        out.append(lace)
    return out


def orna(arm, mat):
    """A light scarf over the shoulders, crossing at the front."""
    hw = K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.03)
    p = K.Part("Orna", mat, hw)
    rows = [(0.790, 0.090, 0.074, 0.070, 0.0, 0.04), (0.775, 0.128, 0.094, 0.090, 0.01, 0.06),
            (0.755, 0.150, 0.108, 0.096, 0.03, 0.09), (0.735, 0.158, 0.114, 0.098, 0.04, 0.12)]
    rings = [G.drape_ring(z, rx, rf, rb, folds=fo, hem_drop=hd) for z, rx, rf, rb, fo, hd in rows]
    z, rx, rf, rb, fo, hd = rows[-1]
    rings.append(G.drape_ring(z + 0.010, rx - 0.006, rf - 0.006, rb - 0.006, folds=fo, hem_drop=hd))
    K.loft(p, rings, G.HJ_DRAPE)
    return p


def collar_band(name, mat, rect, weights, low_front=0.016, r0=0.056):
    """Round or mandarin neck band (lower at the front opening)."""
    p = K.Part(name, mat, weights)

    def cring(z, r, n=24):
        out = []
        for q in B.body_ring(z, r, r * 0.97, r * 0.93, n):
            front = max(0.0, -q.y / r) ** 3
            out.append(Vector((q.x, q.y, q.z - low_front * front)))
        return out
    k = r0 / 0.056
    rings = [cring(z, r * k) for z, r in ((0.760, 0.056), (0.776, 0.054), (0.792, 0.051), (0.795, 0.046), (0.782, 0.045))]
    K.loft(p, rings, rect)
    return p


def placket(name, rows, mat, rect, weights, z_top=0.772, length=0.17, n_buttons=3, btn_rect=None, wide=0.017):
    out = []
    pl = K.Part(name, mat, weights)
    zs = [z_top - length * k / 8 for k in range(9)]
    xs = [-wide + 2 * wide * i / 4 for i in range(5)]
    grid_ = [[Vector((x, front_at(rows, x, z) - 0.0018, z)) for x in xs] for z in reversed(zs)]
    K.loft(pl, grid_, rect, u_wrap=False)
    out.append(pl)
    if n_buttons:
        btn = K.Part(name + "Buttons", mat, weights)
        for k in range(n_buttons):
            z = z_top - 0.044 - 0.036 * k
            y = front_at(rows, 0, z) - 0.003
            rr = [K.ring(Vector((0, y + dy, z)), v(1, 0, 0), v(0, 0, 1), r, r, 8) for dy, r in ((0.002, 0.0072), (-0.001, 0.0072), (-0.003, 0.005))]
            K.loft(btn, rr, btn_rect or B.TR_BUTTON, cap_end=True)
        out.append(btn)
    return out


# ------------------------------------------------------------- profiles

KURTA = B.KURTA
# below the lungi's waist (0.525) it is tucked in, well inside the lungi
FOTUA = KURTA[:8] + [(0.500, 0.128, 0.098, 0.080), (0.450, 0.124, 0.094, 0.078)]
SHIRT = KURTA[:9]                               # tucked in at the waist
DRESS = G.DRESS
FROCK = DRESS[:8] + [(0.430, 0.158, 0.122, 0.108), (0.360, 0.186, 0.146, 0.128),
                     (0.300, 0.205, 0.162, 0.142), (0.262, 0.214, 0.168, 0.149)]
SCHOOL_TUNIC = DRESS[:9] + [(0.360, 0.166, 0.128, 0.110), (0.300, 0.178, 0.138, 0.118), (0.268, 0.184, 0.142, 0.122)]
# the kameez a little fuller at the knees (room for a running knee)
DRESS = DRESS[:9] + [(z, rx * 1.04, rf * 1.16, rb * 1.02) for z, rx, rf, rb in DRESS[9:]]
LUNGI = [(0.525, 0.141, 0.112, 0.092), (0.470, 0.147, 0.111, 0.096), (0.400, 0.151, 0.113, 0.100),
         (0.320, 0.154, 0.116, 0.104), (0.240, 0.156, 0.118, 0.107), (0.175, 0.157, 0.119, 0.108)]

LONG_SLEEVE = ((0.080, 0.047), (0.11, 0.050), (0.16, 0.048), (0.21, 0.046), (0.26, 0.044), (0.31, 0.044), (0.338, 0.046), (0.340, 0.040))
GIRL_SLEEVE = ((0.080, 0.048), (0.115, 0.054), (0.15, 0.054), (0.20, 0.047), (0.26, 0.044), (0.31, 0.045), (0.338, 0.047), (0.340, 0.040))
SHORT_SLEEVE = ((0.080, 0.047), (0.11, 0.050), (0.15, 0.048), (0.19, 0.047), (0.205, 0.046))
PUFF_SLEEVE = ((0.085, 0.044), (0.115, 0.058), (0.15, 0.061), (0.175, 0.054), (0.188, 0.044))
INNER_SLEEVE = ((0.15, 0.040), (0.21, 0.040), (0.26, 0.039), (0.31, 0.040), (0.338, 0.042), (0.340, 0.036))
CUFF = ((0.318, 0.0475), (0.326, 0.049), (0.344, 0.049), (0.350, 0.046), (0.345, 0.041))

# Hidden under a skirt the thighs are slim, so a lifted or seated leg stays
# inside it (check_clipping.py measures this).
PAJAMA = ((0.50, 0.046), (0.44, 0.046), (0.37, 0.047), (0.30, 0.052), (0.23, 0.053), (0.16, 0.051), (0.11, 0.049), (0.080, 0.044), (0.074, 0.035))
SALWAR = ((0.41, 0.029), (0.34, 0.030), (0.26, 0.044), (0.19, 0.054), (0.13, 0.052), (0.096, 0.047), (0.080, 0.040), (0.076, 0.033))
PANTS = ((0.53, 0.062), (0.46, 0.060), (0.38, 0.056), (0.30, 0.052), (0.22, 0.049), (0.15, 0.047), (0.10, 0.046), (0.082, 0.045), (0.078, 0.036))
LEGGINGS = ((0.42, 0.040), (0.34, 0.039), (0.26, 0.039), (0.18, 0.037), (0.12, 0.035), (0.090, 0.034), (0.080, 0.028))
SOCKS = ((0.140, 0.034), (0.110, 0.034), (0.085, 0.034), (0.080, 0.028))


# -------------------------------------------------------------- textures

def plaid(U, V, a, b, line, cell, seed=0):
    """A woven check: two colours and thin light lines."""
    x = U * cell
    y = V * cell
    bx = (np.floor(x) % 2).astype(np.float32)
    by = (np.floor(y) % 2).astype(np.float32)
    col = np.zeros(U.shape + (3,), np.float32) + a
    col = blend(col, b, 0.5 * bx + 0.5 * by)
    fx = np.abs(np.mod(x, 1.0) - 0.5)
    fy = np.abs(np.mod(y, 1.0) - 0.5)
    col = blend(col, line, 0.8 * (soft(fx - 0.04, 0.02) + soft(fy - 0.04, 0.02)).clip(0, 1))
    return col * (0.95 + 0.06 * noise(U.shape, 2, seed)[..., None])


def white_cotton(U, V, seed=0, gather=True):
    col = np.zeros(U.shape + (3,), np.float32) + WHITE
    folds = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 5 + 2 * noise(U.shape, 30, seed))
    col = col * (1 - 0.06 * folds[..., None])
    if gather:
        g = np.exp(-((V - 0.92) / 0.05) ** 2) * (0.5 + 0.5 * np.sin(U * 2 * math.pi * 14))
        col = col * (1 - 0.10 * g[..., None])
    return col


def paint_outfit_trim(outfit, size=1024):
    """Starts from the boy's embroidery atlas, then repaints what this
    outfit needs. Returns the image."""
    import bpy
    name = f"T_Trim_{outfit}"
    tmp = name + "_base"
    base = G.paint_girl_trim(tmp, size) if outfit in GIRL else B.paint_trim(tmp, size)
    # read the painted pixels, then make a fresh image: changing pixels of a
    # packed image and saving it would write the old packed data again
    px = np.array(base.pixels[:], np.float32).reshape(size, size, 4)
    bpy.data.images.remove(base)

    def put(rect, fn):
        ys, xs, U, V = grid(size, size, rect)
        px[ys, xs, :3] = fn(U, V)

    put(B.TR_PAJAMA, lambda U, V: white_cotton(U, V, 51))
    shoe = {"school": srgb(0.10, 0.09, 0.09), "school_girl": srgb(0.10, 0.09, 0.09),
            "salwar": srgb(0.60, 0.20, 0.28), "frock": srgb(0.72, 0.24, 0.34)}.get(outfit, srgb(0.38, 0.21, 0.12))
    put(TR_SHOE, lambda U, V: shoe * (0.90 + 0.15 * smoothstep_np(0.2, 1.0, V))[..., None])
    if outfit in ("salwar", "frock"):
        for rect, c in ((SW_PETAL, srgb(0.98, 0.95, 0.90)), (SW_HEART, srgb(0.93, 0.68, 0.24)), (SW_LEAF, srgb(0.62, 0.74, 0.52) if outfit == "salwar" else srgb(0.95, 0.86, 0.72))):
            put(rect, lambda U, V, c=c: np.zeros(U.shape + (3,), np.float32) + c)
    if outfit == "panjabi":
        put(B.TR_CAP, lambda U, V: _crochet(U, V))
    if outfit == "lungi":
        put(B.TR_PAJAMA, lambda U, V: plaid(U, V, srgb(0.16, 0.30, 0.58), srgb(0.14, 0.48, 0.34), srgb(0.90, 0.90, 0.84), 9, 52))
        put(B.TR_CAP, lambda U, V: plaid(U, V, srgb(0.78, 0.14, 0.12), srgb(0.52, 0.06, 0.08), srgb(0.95, 0.90, 0.80), 7, 53))
    if outfit == "school":
        put(B.TR_COLLAR, lambda U, V: white_cotton(U, V, 54, False))
        put(B.TR_BUTTON, lambda U, V: np.zeros(U.shape + (3,), np.float32) + srgb(0.94, 0.94, 0.92))
        put(B.TR_CAP, lambda U, V: _belt(U, V))
        put(B.TR_HEM, lambda U, V: white_cotton(U, V, 55, False) * (1 - 0.08 * (0.5 + 0.5 * np.sin(U * 120)))[..., None])
    if outfit == "school_girl":
        put(B.TR_CAP, lambda U, V: white_cotton(U, V, 56, False))
        put(B.TR_CUFF, lambda U, V: white_cotton(U, V, 57, False))
        put(B.TR_HEM, lambda U, V: white_cotton(U, V, 58, False) * (1 - 0.08 * (0.5 + 0.5 * np.sin(U * 120)))[..., None])
    return P.image_from_array(name, px[..., :3], TEX)


def _crochet(U, V):
    col = np.zeros(U.shape + (3,), np.float32) + srgb(0.90, 0.90, 0.88)
    rows, cols = 22, 64
    fu = np.mod(U * cols + 0.5 * (np.floor(V * rows) % 2), 1.0) - 0.5
    fv = np.mod(V * rows, 1.0) - 0.5
    hole = soft(np.sqrt(fu ** 2 + fv ** 2) - 0.22, 0.10)
    col = blend(col, srgb(0.74, 0.74, 0.72), 0.55 * hole * (V < 0.80))
    rib = 0.5 + 0.5 * np.sin(U * cols * 2 * math.pi)
    return col * (1 - 0.10 * (rib * (V >= 0.80))[..., None])


def _belt(U, V):
    col = np.zeros(U.shape + (3,), np.float32) + srgb(0.10, 0.09, 0.09)
    col = blend(col, srgb(0.78, 0.70, 0.45), soft(np.abs(U - 0.5) - 0.02, 0.005) * soft(np.abs(V - 0.5) - 0.3, 0.05))
    return col


# ----------------------------------------------------------------- build

def materials(outfit):
    """The four or five materials of an outfit (shared textures are made
    once and reused by name)."""
    import bpy
    tint = PREVIEW[outfit]
    body_img = bpy.data.images.get("T_Kid_Body") or P.paint_body(TEX, "T_Kid_Body")
    if outfit in ("salwar", "frock"):
        cloth_img = bpy.data.images.get("T_Kid_ClothPrint") or G.paint_cloth("T_Kid_ClothPrint")
    else:
        cloth_img = bpy.data.images.get("T_Kid_ClothPlain") or B.paint_clothes("T_Kid_ClothPlain")
    M = {
        "body": K.material("Body", image=body_img, rough=0.65),
        "cloth": G.tinted("Clothes", cloth_img, tint, 0.85),
        "trim": K.material("Trim", image=paint_outfit_trim(outfit), rough=0.8),
    }
    if outfit in ("salwar", "frock", "school_girl"):
        hj = bpy.data.images.get("T_Kid_Hijab") or G.paint_hijab("T_Kid_Hijab")
        if outfit == "school_girl":
            M["veil"] = K.material("Veil", image=hj, rough=0.92)
        else:
            M["hijab"] = G.tinted("Hijab", hj, tuple(min(1.0, c * 0.4 + 0.6) for c in tint), 0.92)
    return M


def build(arm, outfit, head):
    M = materials(outfit)
    body, cloth, trim = M["body"], M["cloth"], M["trim"]
    girl = outfit in GIRL
    parts = []
    parts += P.head_parts(arm, head, body, body, lashes=girl)
    parts.append(P.neck(arm, body))
    parts += P.hands(arm, body)
    # bare under the lungi, so whole there; hidden in trousers elsewhere
    parts += P.shins(arm, body, 0.0, 0.030) if outfit == "lungi" else P.shins(arm, body)
    if outfit not in ("salwar", "school_girl"):
        parts.append(P.ears(arm, head, body))

    if outfit == "panjabi":
        tw = skirt_weights(arm)
        parts.append(boy_hair(head, body))
        cap = K.Part("Tupi", trim, K.const("Head"))
        K.shell(cap, head, lambda lon: 0.30 + 0.04 * math.cos(lon), lambda t, lon: lerp(0.020, 0.018, t) + 0.004 * math.sin(math.pi * t),
                n_lon=32, rows=7, tilt=math.radians(-14), rim=0.008, rect=B.TR_CAP)
        parts.append(cap)
        parts.append(tunic("Panjabi", KURTA, cloth, CL_BODY, tw))
        parts.append(band("HemBand", KURTA, KURTA[-1][0] + 0.036, KURTA[-1][0], trim, B.TR_HEM, tw, turn=True))
        parts += placket("Placket", KURTA, trim, B.TR_PLACKET, tw)
        parts += sleeves(arm, "Sleeve", LONG_SLEEVE, cloth, CL_SLEEVE)
        parts += sleeves(arm, "Cuff", CUFF, trim, B.TR_CUFF)
        parts.append(collar_band("Collar", trim, B.TR_COLLAR, K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02)))
        parts += legs(arm, "Pajama", PAJAMA, trim, B.TR_PAJAMA)
        parts += P.feet(arm, body)
        parts += P.sandals(arm, body, body)

    elif outfit == "lungi":
        tw = skirt_weights(arm)
        lw = skirt_weights(arm, calf_follow=0.55, hem_z=LUNGI[-1][0])
        parts.append(boy_hair_full(head, body))
        parts.append(tunic("Fotua", FOTUA, cloth, CL_BODY, tw))
        parts += placket("Placket", FOTUA, trim, B.TR_PLACKET, tw, length=0.11, n_buttons=2)
        parts += sleeves(arm, "Sleeve", SHORT_SLEEVE, cloth, CL_SLEEVE, turn=True)
        parts += forearms(arm, body)
        parts.append(collar_band("Neckband", trim, B.TR_COLLAR, K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02), low_front=0.03, r0=0.060))
        parts.append(tunic("Lungi", LUNGI, trim, B.TR_PAJAMA, lw))
        # gamchha round the neck, its ends hanging over the chest
        gw = K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02)
        gam = K.Part("Gamchha", trim, gw)
        rings = [G.drape_ring(z, rx, rf, rb, n=28, hem_drop=hd) for z, rx, rf, rb, hd in
                 ((0.800, 0.066, 0.066, 0.062, 0.02), (0.785, 0.080, 0.078, 0.070, 0.03), (0.770, 0.084, 0.080, 0.072, 0.035))]
        K.loft(gam, rings, B.TR_CAP)
        for sx in (1, -1):
            top = Vector((sx * 0.045, front_at(FOTUA, sx * 0.045, 0.74) - 0.012, 0.745))
            rows_ = [[top + Vector((sx * 0.004 * k + dx, -0.003 * k, -0.035 * k)) for dx in (-0.016, 0.0, 0.016)] for k in range(5)]
            K.loft(gam, rows_, B.TR_CAP, u_wrap=False)
        parts.append(gam)
        parts += P.feet(arm, body)
        parts += P.sandals(arm, body, body)

    elif outfit == "school":
        tw = skirt_weights(arm)
        parts.append(boy_hair_full(head, body))
        parts.append(tunic("Shirt", SHIRT, trim, B.TR_PAJAMA, tw, turn=False))
        parts += placket("Placket", SHIRT, trim, B.TR_COLLAR, tw, length=0.20, n_buttons=4)
        parts += sleeves(arm, "Sleeve", SHORT_SLEEVE, trim, B.TR_PAJAMA, turn=True)
        parts += forearms(arm, body)
        cw = K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02)
        parts.append(collar_band("Collar", trim, B.TR_COLLAR, cw, low_front=0.022, r0=0.058))
        # collar points and the tie
        tie = K.Part("Tie", cloth, cw)
        for sx in (1, -1):
            a = Vector((sx * 0.010, front_at(SHIRT, 0.01, 0.768) - 0.004, 0.770))
            b = Vector((sx * 0.050, front_at(SHIRT, 0.05, 0.742) - 0.004, 0.742))
            c = Vector((sx * 0.044, front_at(SHIRT, 0.044, 0.770) - 0.003, 0.776))
            fl = K.Part("CollarPoint", trim, cw)
            K.loft(fl, [[a, c], [a + Vector((0, -0.002, -0.004)), b]], B.TR_COLLAR, u_wrap=False)
            parts.append(fl)
        knot_z = 0.758
        kn = Vector((0, front_at(SHIRT, 0, knot_z) - 0.008, knot_z))
        K.loft(tie, [K.ring(kn + Vector((0, 0, dz)), v(1, 0, 0), v(0, 1, 0), r, r * 0.7, 8) for dz, r in ((0.010, 0.008), (0.0, 0.012), (-0.010, 0.008))],
               CL_SLEEVE, cap_start=True, cap_end=True)
        blade = []
        for k, (z, w) in enumerate(((0.748, 0.010), (0.70, 0.015), (0.64, 0.019), (0.585, 0.020), (0.565, 0.0))):
            y = front_at(SHIRT, 0, z) - 0.006
            blade.append([Vector((-w, y, z)), Vector((0, y - 0.003, z)), Vector((w, y, z))])
        K.loft(tie, blade, CL_SLEEVE, u_wrap=False)
        parts.append(tie)
        parts += legs(arm, "Trousers", PANTS, cloth, CL_BODY)
        belt_rows = [(0.535, 0.140, 0.108, 0.090), (0.505, 0.141, 0.110, 0.091)]
        parts.append(band("Belt", belt_rows, 0.532, 0.508, trim, B.TR_CAP, tw, grow=0.002))
        parts += legs(arm, "Sock", SOCKS, trim, B.TR_HEM)
        parts += shoes(arm, trim, TR_SHOE)

    elif outfit == "salwar":
        dw = skirt_weights(arm, calf_follow=0.25, hem_z=DRESS[-1][0], follow=0.75, split=0.10)
        parts += hijab(arm, head, M["hijab"], trim)
        parts.append(tunic("Kameez", DRESS, cloth, CL_BODY, dw))
        parts.append(band("HemBand", DRESS, DRESS[-1][0] + 0.036, DRESS[-1][0], trim, B.TR_HEM, dw, turn=True))
        # A worked strip down the front, a row of flowers over the hem, three on the hijab.
        parts += placket("Yoke", DRESS, trim, B.TR_PLACKET, dw, z_top=0.700, length=0.230, n_buttons=0, wide=0.021)
        sewn = K.Part("Sewn", trim, dw)
        on = lambda u, w: Vector((u, front_at(DRESS, u, w) - 0.0062, w))
        z0 = DRESS[-1][0] + 0.066
        blooms(sewn, on, [(x, z0 + (0.010 if i % 2 else 0.0), 0.0165 if i % 2 == 0 else 0.0125, 0.3 * i) for i, x in enumerate((-0.135, -0.090, -0.045, 0.0, 0.045, 0.090, 0.135))], lambda p: Vector((p.x * 2.0, -0.2, 0)).normalized())
        parts.append(sewn)
        pins = K.Part("Pins", trim, K.const("Head"))
        for lon, lat, r, t in ((0.86, 0.46, 0.0190, 0.2), (0.98, 0.24, 0.0150, 0.9), (0.70, 0.66, 0.0140, 1.5)):
            blooms(pins, lambda u, w, lon=lon, lat=lat: head.point(K.sphere_dir(lon + u / 0.18, lat + w / 0.18), 0.0265), [(0, 0, r, t)], lambda p: (p - Vector(head.c)).normalized())
        parts.append(pins)
        parts += sleeves(arm, "Sleeve", GIRL_SLEEVE, cloth, CL_SLEEVE)
        parts += sleeves(arm, "Cuff", CUFF, trim, B.TR_CUFF)
        parts += legs(arm, "Salwar", SALWAR, trim, B.TR_PAJAMA)
        parts += shoes(arm, trim, TR_SHOE)

    elif outfit == "frock":
        fw = skirt_weights(arm, calf_follow=0.12, hem_z=FROCK[-1][0], follow=0.75, split=0.10)
        parts += girl_hair(arm, head, body, cloth, CL_SLEEVE)
        parts.append(tunic("Frock", FROCK, cloth, CL_BODY, fw))
        parts.append(band("Lace", FROCK, FROCK[-1][0] + 0.030, FROCK[-1][0] - 0.004, trim, B.TR_COLLAR, fw, grow=0.003, turn=True))
        sewn = K.Part("Sewn", trim, fw)
        blooms(sewn, lambda u, w: Vector((u, front_at(FROCK, u, w) - 0.0062, w)), [(x, FROCK[-1][0] + 0.062 + (0.010 if i % 2 else 0.0), 0.0165 if i % 2 == 0 else 0.0125, 0.3 * i) for i, x in enumerate((-0.144, -0.096, -0.048, 0.0, 0.048, 0.096, 0.144))], lambda p: Vector((p.x * 2.0, -0.2, 0)).normalized())
        parts.append(sewn)
        parts += sleeves(arm, "Puff", PUFF_SLEEVE, cloth, CL_SLEEVE, turn=True)
        parts += sleeves(arm, "Inner", INNER_SLEEVE, trim, B.TR_PAJAMA)
        parts += sleeves(arm, "Cuff", CUFF, trim, B.TR_CUFF)
        parts.append(collar_band("Neckband", trim, B.TR_COLLAR, K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02), low_front=0.024, r0=0.060))
        parts.append(orna(arm, M["hijab"]))
        parts += legs(arm, "Leggings", LEGGINGS, trim, B.TR_PAJAMA)
        parts += shoes(arm, trim, TR_SHOE)

    elif outfit == "school_girl":
        dw = skirt_weights(arm, calf_follow=0.25, hem_z=SCHOOL_TUNIC[-1][0])
        parts += hijab(arm, head, M["veil"], None)
        parts.append(tunic("Tunic", SCHOOL_TUNIC, cloth, CL_BODY, dw))
        parts.append(band("Belt", SCHOOL_TUNIC, 0.500, 0.474, trim, B.TR_CAP, dw, grow=0.003))
        parts += sleeves(arm, "Sleeve", GIRL_SLEEVE, cloth, CL_SLEEVE)
        parts += sleeves(arm, "Cuff", CUFF, trim, B.TR_CUFF)
        parts += legs(arm, "Salwar", SALWAR, trim, B.TR_PAJAMA)
        parts += shoes(arm, trim, TR_SHOE)
    return parts, M
