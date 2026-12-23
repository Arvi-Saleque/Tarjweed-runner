# Builds the premium girl (hijab, long kameez, salwar, shoes) on the kid rig.
# blender -b --python build_girl.py -- [render <tag>] [poses] [export]
#
# Materials (4):
#   Body    - skin, face, shoes (T_Girl_Body, fixed colours)
#   Clothes - kameez, painted near-white; the game tints it (outfit colour)
#   Hijab   - painted near-white; the game tints it a pastel of that colour
#   Trim    - lace and embroidery bands, salwar
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import importlib
import numpy as np
import kidlib as K
import kidparts as P
import kidanim as A
import build_boy as B
importlib.reload(K); importlib.reload(P); importlib.reload(A); importlib.reload(B)
from kidlib import v, smoothstep, lerp
from kidparts import srgb, blend, soft, noise, grid, smoothstep_np
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
NAME = "kid_girl"
TEX = B.TEX
HEAD_C = B.HEAD_C

DRESS_TINT = (0.95, 0.66, 0.78)    # preview only: pink
HIJAB_TINT = (0.93, 0.86, 0.97)    # preview only: lavender

CL_DRESS = (0.0, 0.0, 0.6, 1.0)
CL_SLEEVE = (0.6, 0.0, 0.4, 1.0)
HJ_HOOD = (0.0, 0.0, 1.0, 0.5)
HJ_DRAPE = (0.0, 0.5, 1.0, 0.5)
TR_CUFF = B.TR_CUFF
TR_HEM = B.TR_HEM
TR_LACE = B.TR_COLLAR
TR_SALWAR = B.TR_PAJAMA

# kameez: z, half width, front depth, back depth (A-line to mid-calf)
DRESS = [
    (0.760, 0.090, 0.064, 0.060),
    (0.745, 0.118, 0.074, 0.068),
    (0.725, 0.128, 0.082, 0.074),
    (0.690, 0.133, 0.090, 0.078),
    (0.640, 0.132, 0.097, 0.080),
    (0.590, 0.130, 0.102, 0.082),
    (0.540, 0.133, 0.106, 0.085),
    (0.490, 0.139, 0.108, 0.090),
    (0.430, 0.150, 0.112, 0.100),
    (0.360, 0.165, 0.122, 0.112),
    (0.290, 0.180, 0.134, 0.124),
    (0.230, 0.192, 0.143, 0.133),
    (0.185, 0.200, 0.150, 0.140),
]
HEM_Z = DRESS[-1][0]


def dress_at(z):
    for (z0, *a), (z1, *b) in zip(DRESS, DRESS[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return tuple(lerp(x, y, t) for x, y in zip(a, b))
    return DRESS[-1][1:] if z < DRESS[-1][0] else DRESS[0][1:]


def dress_weights(arm):
    spine = K.by_axis_weights(arm, ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01"], blend=0.035)
    arm_l = K.chain_weights(arm, ["clavicle_l", "upperarm_l"], 0.02)
    arm_r = K.chain_weights(arm, ["clavicle_r", "upperarm_r"], 0.02)
    hip_z = K.joint(arm, "pelvis").z
    knee_z = K.joint(arm, "calf_l").z

    def f(p):
        w = dict(spine(p))
        k = 0.94 * smoothstep(hip_z + 0.02, 0.33, p.z)
        if k > 0:
            wl = smoothstep(-0.035, 0.035, p.x)
            kc = 0.40 * smoothstep(knee_z + 0.02, HEM_Z, p.z)  # the long hem follows the shins a little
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


def hijab_edge(lon):
    """Face opening: lat of the hood edge for each lon (0 = front)."""
    a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)
    pts = ((0.0, 0.40), (0.45, 0.30), (0.80, -0.10), (1.00, -0.55), (1.18, -0.95), (1.40, -1.32), (math.pi, -1.38))
    for (a0, l0), (a1, l1) in zip(pts, pts[1:]):
        if a0 <= a <= a1:
            t = (a - a0) / (a1 - a0)
            t = t * t * (3 - 2 * t)
            return lerp(l0, l1, t)
    return pts[-1][1]


def drape_ring(z, rx, rf, rb, n=40, folds=0.0, hem_drop=0.0, phase=0.0):
    out = []
    for j in range(n):
        t = 2 * math.pi * j / n + math.pi / 2
        s = math.sin(t)
        ry = rf if s < 0 else rb
        m = 1.0 + folds * math.sin(9 * t + phase)
        front = max(0.0, -s) ** 2
        out.append(Vector((math.cos(t) * rx * m, s * ry * m, z - hem_drop * front)))
    return out


# --------------------------------------------------------------- textures

def paint_cloth(name, size=512):
    img = np.zeros((size, size, 3), np.float32)
    for rect, seed in ((CL_DRESS, 61), (CL_SLEEVE, 62)):
        ys, xs, U, V = grid(size, size, rect)
        weave = 0.5 * noise(U.shape, 2.0, seed) + 0.5 * noise(U.shape, 1.0, seed + 1)
        col = np.full(U.shape + (3,), 0.93, np.float32) * (0.95 + 0.06 * weave[..., None])
        if rect is CL_DRESS:
            folds = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 9 + 1.2 * np.sin(U * 2 * math.pi * 3))
            col = col * (1 - 0.09 * (folds * smoothstep_np(0.35, 1.0, V))[..., None])
            # little printed flowers (a soft cotton print)
            x = U * 0.95
            y = V * 0.62
            petal, centre = B.flowers(x + 0.02 * np.floor(y / 0.05), np.mod(y, 0.05) - 0.025, 0.05, 0.007)
            col = blend(col, col * 0.80, 0.55 * petal)
            col = blend(col, srgb(1, 1, 1), 0.6 * centre)
        else:
            under = np.exp(-((U - 0.75) / 0.18) ** 2)
            col = col * (1 - 0.06 * under[..., None])
        img[ys, xs] = col
    return P.image_from_array(name, img, TEX)


def paint_hijab(name, size=512):
    img = np.zeros((size, size, 3), np.float32)
    ys, xs, U, V = grid(size, size, HJ_HOOD)
    base = 0.88 * (0.96 + 0.05 * noise(U.shape, 3, 71)[..., None])
    col = np.zeros(U.shape + (3,), np.float32) + base
    # rolled edge round the face (V near 1 = the edge)
    col = blend(col, srgb(1, 1, 1), 0.6 * smoothstep_np(0.80, 0.95, V))
    col = col * (1 - 0.08 * soft(np.abs(V - 0.80) - 0.01, 0.01)[..., None])
    img[ys, xs] = col
    ys, xs, U, V = grid(size, size, HJ_DRAPE)
    base = 0.88 * (0.96 + 0.05 * noise(U.shape, 3, 72)[..., None])
    folds = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 9)
    col = np.zeros(U.shape + (3,), np.float32) + base
    col = col * (1 - 0.10 * (folds * smoothstep_np(0.1, 0.9, V))[..., None])
    img[ys, xs] = col
    return P.image_from_array(name, img, TEX)


def paint_girl_trim(name, size=1024):
    """Reuses the boy's trim painter layout, then lace for the hijab hem."""
    img_path = B.paint_trim(name).filepath_raw
    import bpy
    img = bpy.data.images[name]
    px = np.array(img.pixels[:], np.float32).reshape(size, size, 4)
    ys, xs, U, V = grid(size, size, TR_LACE)
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = srgb(0.98, 0.97, 0.94)
    # scalloped lace: little arches with holes
    x = U * 1.2
    arch = np.mod(x, 0.02) - 0.01
    r = np.sqrt(arch ** 2 + ((V - 0.25) * 0.03) ** 2)
    col = blend(col, srgb(0.86, 0.84, 0.80), soft(np.abs(r - 0.006) - 0.0009, 0.0006))
    col = blend(col, srgb(0.86, 0.84, 0.80), soft(np.abs(V - 0.82) - 0.03, 0.02))
    px[ys, xs, :3] = col
    img.pixels.foreach_set(px.ravel())
    img.save()
    img.pack()
    return img


def tinted(name, image, tint, rough):
    m = K.material(name, image=image, rough=rough)
    nt = m.node_tree
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs[0].default_value = 1.0
    mix.inputs[7].default_value = (*P.lin(tint), 1)
    tex = [n for n in nt.nodes if n.type == "TEX_IMAGE"][0]
    nt.links.new(tex.outputs["Color"], mix.inputs[6])
    nt.links.new(mix.outputs[2], nt.nodes["Principled BSDF"].inputs["Base Color"])
    return m


# ------------------------------------------------------------------ build

def build():
    K.clear_scene()
    arm, actions = K.load_ual()
    K.shrink_to_kid(arm)

    m_body = K.material("Body", image=P.paint_body(TEX, "T_Girl_Body", shoe_color=srgb(0.62, 0.22, 0.30)), rough=0.65)
    m_cloth = tinted("Clothes", paint_cloth("T_Girl_Clothes"), DRESS_TINT, 0.85)
    m_hijab = tinted("Hijab", paint_hijab("T_Girl_Hijab"), HIJAB_TINT, 0.9)
    m_trim = K.material("Trim", image=paint_girl_trim("T_Girl_Trim"), rough=0.75)

    head = P.kid_head(HEAD_C)
    parts = []
    parts += P.head_parts(arm, head, m_body, m_body, lashes=True)
    parts.append(P.neck(arm, m_body))
    parts += P.hands(arm, m_body)

    # shoes: closed flats over the foot shape, with a strap
    for side in ("l", "r"):
        sh = K.Part("Shoe_" + side, m_body, K.chain_weights(arm, ["foot_" + side, "ball_" + side], 0.02))
        K.loft(sh, P.foot_rings(arm, side, scale=1.08, lift=-0.010), P.SHOE, cap_start=True, cap_end=True)
        parts.append(sh)

    # hijab hood (over the head, curved opening round the face)
    hood = K.Part("Hood", m_hijab, K.const("Head"))
    K.shell(hood, head, hijab_edge, lambda t, lon: 0.012 + 0.012 * t * t, n_lon=44, rows=10, rim=0.006,
            rect=HJ_HOOD, lat_top=math.pi / 2 - 0.10)
    parts.append(hood)

    # hijab drape: from under the chin over the shoulders and chest
    hw = K.mix(
        (K.by_axis_weights(arm, ["spine_03", "neck_01", "Head"], blend=0.03), lambda p: 1.0),
    )
    drape = K.Part("Drape", m_hijab, hw)
    # (z, half width, front, back, folds, front drop): the front starts
    # under the chin, the back high under the hood
    rows = [
        (0.850, 0.126, 0.080, 0.126, 0.0, 0.058),
        (0.815, 0.140, 0.098, 0.130, 0.006, 0.042),
        (0.785, 0.150, 0.114, 0.125, 0.015, 0.032),
        (0.755, 0.160, 0.126, 0.118, 0.028, 0.036),
        (0.720, 0.168, 0.136, 0.116, 0.040, 0.052),
        (0.685, 0.172, 0.144, 0.116, 0.045, 0.070),
    ]
    rings = [drape_ring(z, rx, rf, rb, folds=fo, hem_drop=hd) for z, rx, rf, rb, fo, hd in rows]
    z, rx, rf, rb, fo, hd = rows[-1]
    rings.append(drape_ring(z + 0.012, rx - 0.008, rf - 0.008, rb - 0.008, folds=fo, hem_drop=hd))
    K.loft(drape, rings, HJ_DRAPE)
    parts.append(drape)
    lace = K.Part("DrapeLace", m_trim, hw)
    rings = [drape_ring(z + dz, rx + g, rf + g, rb + g, folds=fo, hem_drop=hd) for dz, g in ((0.010, 0.0025), (0.0, 0.0028), (-0.012, 0.0010))]
    K.loft(lace, rings, TR_LACE)
    parts.append(lace)

    # kameez
    dw = dress_weights(arm)
    dress = K.Part("Kameez", m_cloth, dw)
    rings = [B.body_ring(*row) for row in DRESS]
    z, rx, rf, rb = DRESS[-1]
    rings.append(B.body_ring(z + 0.02, rx - 0.010, rf - 0.010, rb - 0.010))
    K.loft(dress, rings, CL_DRESS)
    parts.append(dress)
    hem = K.Part("HemBand", m_trim, dw)
    rows_ = [(z, *dress_at(z)) for z in (HEM_Z + 0.036, HEM_Z + 0.018, HEM_Z)]
    rings = [B.body_ring(z, rx, rf, rb, grow=0.0022) for z, rx, rf, rb in rows_]
    rings.append(B.body_ring(HEM_Z + 0.004, rows_[-1][1] - 0.006, rows_[-1][2] - 0.006, rows_[-1][3] - 0.006))
    K.loft(hem, rings, TR_HEM)
    parts.append(hem)

    # sleeves: a little puff at the shoulder, gathered cuffs
    for side, sx in (("l", 1), ("r", -1)):
        sw = K.chain_weights(arm, [f"clavicle_{side}", f"upperarm_{side}", f"lowerarm_{side}", f"hand_{side}"], 0.035)
        sl = K.Part("Sleeve_" + side, m_cloth, sw)
        sh = K.joint(arm, "upperarm_" + side)
        prof = ((0.085, 0.042), (0.115, 0.053), (0.15, 0.054), (0.20, 0.047), (0.26, 0.044), (0.31, 0.045), (0.338, 0.047), (0.340, 0.040))
        rr = [K.ring(Vector((sx * x, sh.y, sh.z - 0.002)), v(0, 1, 0), v(0, 0, 1), r, r * 0.97, 14) for x, r in prof]
        K.loft(sl, rr, CL_SLEEVE)
        parts.append(sl)
        cuff = K.Part("Cuff_" + side, m_trim, sw)
        rr = [K.ring(Vector((sx * x, sh.y, sh.z - 0.002)), v(0, 1, 0), v(0, 0, 1), r, r * 0.97, 14)
              for x, r in ((0.318, 0.0475), (0.326, 0.049), (0.344, 0.049), (0.350, 0.046), (0.345, 0.041))]
        K.loft(cuff, rr, TR_CUFF)
        parts.append(cuff)

    # salwar: loose, gathered at the ankle
    for side, sx in (("l", 1), ("r", -1)):
        lw = K.chain_weights(arm, [f"thigh_{side}", f"calf_{side}", f"foot_{side}"], 0.04)
        lg = K.Part("Salwar_" + side, m_trim, lw)
        cx = K.joint(arm, "thigh_" + side).x
        prof = ((0.50, 0.058), (0.42, 0.057), (0.34, 0.055), (0.26, 0.054), (0.19, 0.054), (0.13, 0.052), (0.098, 0.047), (0.090, 0.040), (0.088, 0.034))
        rr = [K.ring(Vector((cx, -0.004, z)), v(1, 0, 0), v(0, 1, 0), r, r * 0.95, 14) for z, r in prof]
        K.loft(lg, rr, TR_SALWAR)
        parts.append(lg)

    objs = [K.build_object(p, arm) for p in parts]
    print("TRIS", K.tri_count(objs), "OBJECTS", len(objs))
    return arm, objs, actions


if __name__ == "__main__":
    import bpy
    arm, objs, actions = build()
    os.makedirs(K.BLENDER_OUT, exist_ok=True)
    anims = {}
    if "anim" in ARGS or "export" in ARGS or "poses" in ARGS:
        anims = A.take_ual(arm, actions)
        anims.update(A.custom_clips(arm))
    if "render" in ARGS:
        tag = ARGS[ARGS.index("render") + 1]
        K.setup_render()
        print("RENDERED", K.render_views(os.path.join(K.BLENDER_OUT, "renders", f"{NAME}_{tag}")))
    if "poses" in ARGS:
        if bpy.context.scene.camera is None:
            K.setup_render()
        pose_list = [(anims[n], f) for n, f in (("Idle", 10), ("Run", 5), ("Run", 16), ("Jump_Idle", 10), ("Wave", 12), ("Celebrate", 10), ("Sit", 10), ("Digging", 60))]
        print("POSES", K.render_poses(arm, pose_list, os.path.join(K.BLENDER_OUT, "renders", "poses", NAME)))
    if "export" in ARGS:
        objs = K.join_by_material(objs, keep=(K.MESH_PREFIX + "Face",))
        print("MESHES", [(o.name, K.tri_count([o])) for o in objs])
        if "sprites" in ARGS:
            if bpy.context.scene.camera is None:
                K.setup_render()
            poses = [("idle", anims["Idle"], 0, {"Smile": 0.5}), ("cheer", anims["Celebrate"], 10, {"Happy": 1.0, "Smile": 1.0, "BrowUp": 0.5})]
            print("SPRITES", K.render_kid_sprites(NAME, os.path.join(K.GAME_OUT, "sprites"), arm, poses, {"base": None, "cloth": K.MESH_PREFIX + "Clothes", "hijab": K.MESH_PREFIX + "Hijab"}))
        print("GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + ".glb"), arm, objs, list(anims.values())))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.BLENDER_OUT, NAME + ".blend"))
