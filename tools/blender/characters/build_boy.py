# Builds the premium boy (panjabi, pajama, tupi, sandals) on the kid rig.
# blender -b --python build_boy.py -- [render <tag>]
#
# Materials (3):
#   Body    - skin, face, hair, sandals (T_Boy_Body, fixed colours)
#   Clothes - panjabi cloth, painted near-white so the game can tint it with
#             the picked colour (PlayerOutfits COLOR_CHOICES)
#   Trim    - collar, cuffs, placket, hem embroidery, buttons, pajama, tupi
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import importlib
import numpy as np
import kidlib as K
import kidparts as P
import kidanim as A
importlib.reload(K); importlib.reload(P); importlib.reload(A)
from kidlib import v, smoothstep, lerp
from kidparts import srgb, blend, soft, noise, grid, smoothstep_np
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
NAME = "kid_boy"
TEX = os.path.join(K.BLENDER_OUT, "textures")
HEAD_C = (0.0, -0.004, 0.946)

# Clothes atlas (tinted)
CL_KURTA = (0.0, 0.0, 0.6, 1.0)
CL_SLEEVE = (0.6, 0.0, 0.4, 1.0)
# Trim atlas (fixed colours)
TR_COLLAR = (0.0, 0.90, 1.0, 0.10)
TR_CUFF = (0.0, 0.80, 1.0, 0.10)
TR_HEM = (0.0, 0.70, 1.0, 0.10)
TR_PLACKET = (0.0, 0.40, 0.12, 0.30)
TR_BUTTON = (0.12, 0.60, 0.08, 0.10)
TR_CAP = (0.20, 0.40, 0.80, 0.30)
TR_PAJAMA = (0.0, 0.0, 1.0, 0.40)

GOLD = srgb(0.93, 0.76, 0.38)
GOLD_DARK = srgb(0.72, 0.52, 0.22)
THREAD_WHITE = srgb(0.98, 0.96, 0.90)
CREAM = srgb(0.97, 0.94, 0.86)
MAROON = srgb(0.60, 0.16, 0.20)

# panjabi profile: z, half width, front depth, back depth
KURTA = [
    (0.772, 0.047, 0.044, 0.042),
    (0.762, 0.080, 0.058, 0.055),
    (0.752, 0.112, 0.070, 0.066),
    (0.735, 0.130, 0.080, 0.074),
    (0.700, 0.137, 0.089, 0.079),
    (0.650, 0.136, 0.097, 0.081),
    (0.595, 0.134, 0.104, 0.083),
    (0.540, 0.136, 0.109, 0.086),
    (0.490, 0.140, 0.110, 0.089),
    (0.440, 0.146, 0.109, 0.094),
    (0.380, 0.153, 0.112, 0.100),
    (0.320, 0.161, 0.117, 0.106),
    (0.275, 0.168, 0.121, 0.110),
]
HEM_Z = KURTA[-1][0]


def body_ring(z, rx, rf, rb, n=32, grow=0.0):
    out = []
    for j in range(n):
        t = 2 * math.pi * j / n + math.pi / 2  # seam at the back (+Y)
        s = math.sin(t)
        ry = rf if s < 0 else rb
        out.append(Vector((math.cos(t) * (rx + grow), s * (ry + grow), z)))
    return out


def kurta_at(z):
    rows = KURTA
    if z >= rows[0][0]:
        return rows[0][1:]
    for (z0, *a), (z1, *b) in zip(rows, rows[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return tuple(lerp(x, y, t) for x, y in zip(a, b))
    return rows[-1][1:]


def kurta_front(x, z):
    rx, rf, rb = kurta_at(z)
    return -rf * math.sqrt(max(0.0, 1 - (x / rx) ** 2))


def torso_weights(arm):
    spine = K.by_axis_weights(arm, ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01"], blend=0.035)
    arm_l = K.chain_weights(arm, ["clavicle_l", "upperarm_l"], 0.02)
    arm_r = K.chain_weights(arm, ["clavicle_r", "upperarm_r"], 0.02)
    hip_z = K.joint(arm, "pelvis").z

    def f(p):
        w = dict(spine(p))
        # skirt follows the thighs a little, split left/right
        k = 0.92 * smoothstep(hip_z + 0.02, 0.32, p.z)
        if k > 0:
            wl = smoothstep(-0.035, 0.035, p.x)
            w = {b: x * (1 - k) for b, x in w.items()}
            w["thigh_l"] = w.get("thigh_l", 0) + k * wl
            w["thigh_r"] = w.get("thigh_r", 0) + k * (1 - wl)
        # shoulder corners ride with the arms
        ka = smoothstep(0.075, 0.13, abs(p.x)) * smoothstep(0.64, 0.72, p.z)
        if ka > 0:
            aw = arm_l(p) if p.x > 0 else arm_r(p)
            w = {b: x * (1 - ka) for b, x in w.items()}
            for b, x in aw.items():
                w[b] = w.get(b, 0) + x * ka
        return w
    return f


# ---------------------------------------------------------------- textures

def flowers(x, y, period, size, petals=5):
    """Repeating small flowers along x (all in metres). Returns petal, centre masks."""
    px = np.mod(x, period) - period / 2
    r = np.sqrt(px * px + y * y)
    th = np.arctan2(y, px)
    edge = size * (0.55 + 0.45 * np.abs(np.cos(petals / 2 * th)))
    return soft(r - edge, size * 0.18), soft(r - size * 0.28, size * 0.15)


def paint_clothes(name, size=512):
    """Near-white cloth with weave, soft painted folds and shading."""
    img = np.zeros((size, size, 3), np.float32)
    ys, xs, U, V = grid(size, size, CL_KURTA)
    base = np.full(U.shape + (3,), 0.93, np.float32)
    weave = 0.5 * noise(U.shape, 2.0, 31) + 0.5 * noise(U.shape, 1.0, 32)
    col = base * (0.95 + 0.06 * weave[..., None])
    # skirt folds: soft vertical streaks below the waist
    folds = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 7 + 1.3 * np.sin(U * 2 * math.pi * 2))
    col = col * (1 - 0.07 * (folds * smoothstep_np(0.45, 0.95, V))[..., None])
    # under-arm and side shading (u = 0.25 / 0.75 are the sides)
    side = np.exp(-((np.abs(U - 0.5) - 0.25) / 0.06) ** 2)
    col = col * (1 - 0.06 * (side * (1 - smoothstep_np(0.0, 0.3, V)))[..., None])
    col = col * (1 - 0.08 * smoothstep_np(0.85, 1.0, V)[..., None])  # inside of the hem
    img[ys, xs] = col
    ys, xs, U, V = grid(size, size, CL_SLEEVE)
    base = np.full(U.shape + (3,), 0.93, np.float32)
    weave = 0.5 * noise(U.shape, 2.0, 33) + 0.5 * noise(U.shape, 1.0, 34)
    col = base * (0.95 + 0.06 * weave[..., None])
    # elbow wrinkles and a darker underside (u = 0.75 is the bottom)
    wr = np.exp(-((V - 0.55) / 0.10) ** 2) * (0.5 + 0.5 * np.sin(V * 90 + U * 9))
    under = np.exp(-((U - 0.75) / 0.18) ** 2)
    col = col * (1 - (0.06 * wr + 0.06 * under)[..., None])
    img[ys, xs] = col
    return P.image_from_array(name, img, TEX)


def paint_trim(name, size=1024):
    img = np.zeros((size, size, 3), np.float32)
    img[:] = CREAM
    # collar: cream band, gold lines, little maroon/gold flowers
    for rect, length in ((TR_COLLAR, 0.34), (TR_CUFF, 0.30), (TR_HEM, 0.95)):
        ys, xs, U, V = grid(size, size, rect)
        col = np.zeros(U.shape + (3,), np.float32)
        col[:] = CREAM * (0.96 + 0.05 * noise(U.shape, 2, 41)[..., None])
        y = (V - 0.5) * (0.03 if rect is not TR_HEM else 0.036)
        x = U * length
        for yy in (-0.0105, 0.0105):
            col = blend(col, GOLD, soft(np.abs(y - yy) - 0.0013, 0.0006))
        petal, centre = flowers(x, y, 0.016, 0.0058)
        col = blend(col, MAROON, 0.9 * petal)
        col = blend(col, GOLD, centre)
        dots, _ = flowers(x + 0.008, y, 0.016, 0.0018, 4)
        col = blend(col, GOLD_DARK, dots)
        img[ys, xs] = col
    # placket: cream strip, gold border, a vine of flowers
    ys, xs, U, V = grid(size, size, TR_PLACKET)
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = CREAM
    x = (U - 0.5) * 0.034
    yv = V * 0.17
    col = blend(col, GOLD, soft(np.abs(np.abs(x) - 0.0145) - 0.0012, 0.0006))
    vine = soft(np.abs(x - 0.004 * np.sin(yv * 260)) - 0.0008, 0.0005)
    col = blend(col, GOLD_DARK, vine)
    petal, centre = flowers(yv, x, 0.024, 0.0050)
    col = blend(col, MAROON, 0.85 * petal)
    col = blend(col, GOLD, centre)
    img[ys, xs] = col
    # buttons: gold with a highlight ring
    ys, xs, U, V = grid(size, size, TR_BUTTON)
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = GOLD
    col = blend(col, GOLD_DARK, 0.5 * smoothstep_np(0.4, 1.0, V))
    img[ys, xs] = col
    # tupi: white crochet, rows of little holes, a ribbed band at the edge
    ys, xs, U, V = grid(size, size, TR_CAP)
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = srgb(0.97, 0.97, 0.95)
    rows = 22
    cols = 64
    fu = np.mod(U * cols + 0.5 * (np.floor(V * rows) % 2), 1.0) - 0.5
    fv = np.mod(V * rows, 1.0) - 0.5
    hole = soft(np.sqrt(fu ** 2 + fv ** 2) - 0.22, 0.10)
    col = blend(col, srgb(0.80, 0.80, 0.78), 0.55 * hole * (V < 0.80))
    rib = 0.5 + 0.5 * np.sin(U * cols * 2 * math.pi)
    col = col * (1 - 0.10 * (rib * (V >= 0.80))[..., None])
    col = blend(col, srgb(0.86, 0.86, 0.84), 0.6 * soft(np.abs(V - 0.80) - 0.006, 0.004))
    img[ys, xs] = col
    # pajama: white cotton, soft folds, gathered at the ankle
    ys, xs, U, V = grid(size, size, TR_PAJAMA)
    col = np.zeros(U.shape + (3,), np.float32)
    col[:] = srgb(0.96, 0.96, 0.93)
    folds = 0.5 + 0.5 * np.sin(U * 2 * math.pi * 5 + 2 * noise(U.shape, 30, 51))
    col = col * (1 - 0.06 * folds[..., None])
    gather = np.exp(-((V - 0.92) / 0.05) ** 2) * (0.5 + 0.5 * np.sin(U * 2 * math.pi * 14))
    col = col * (1 - 0.10 * gather[..., None])
    img[ys, xs] = col
    return P.image_from_array(name, img, TEX)


# ------------------------------------------------------------------ build

def build():
    K.clear_scene()
    arm, actions = K.load_ual()
    K.shrink_to_kid(arm)

    m_body = K.material("Body", image=P.paint_body(TEX, "T_Boy_Body"), rough=0.65)
    m_cloth = K.material("Clothes", image=paint_clothes("T_Boy_Clothes"), rough=0.85)
    m_cloth.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*P.lin((0.62, 0.86, 0.76)), 1)
    # preview tint (mint); the game multiplies the picked colour in the same way
    tint = m_cloth.node_tree.nodes.new("ShaderNodeMix")
    tint.data_type = "RGBA"
    tint.blend_type = "MULTIPLY"
    tint.inputs[0].default_value = 1.0
    tint.inputs[7].default_value = (*P.lin((0.62, 0.86, 0.76)), 1)
    tex = [n for n in m_cloth.node_tree.nodes if n.type == "TEX_IMAGE"][0]
    bsdf = m_cloth.node_tree.nodes["Principled BSDF"]
    m_cloth.node_tree.links.new(tex.outputs["Color"], tint.inputs[6])
    m_cloth.node_tree.links.new(tint.outputs[2], bsdf.inputs["Base Color"])
    m_trim = K.material("Trim", image=paint_trim("T_Boy_Trim"), rough=0.75)

    head = P.kid_head(HEAD_C)
    parts = []
    parts += P.head_parts(arm, head, m_body, m_body)
    parts.append(P.ears(arm, head, m_body))
    parts.append(P.neck(arm, m_body))
    parts += P.hands(arm, m_body)
    parts += P.feet(arm, m_body)
    parts += P.sandals(arm, m_body, m_body)

    # hair: short, black, clumpy edge, a soft fringe at the front
    def hairline(lon):
        a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)  # 0 front .. pi back
        base = lerp(0.50, -0.05, smoothstep(0.3, 1.45, a))      # forehead -> temple
        base = lerp(base, -0.30, smoothstep(1.2, 1.5, a) * (1 - smoothstep(1.5, 1.75, a)))  # sideburn
        base = lerp(base, -0.55, smoothstep(1.7, 2.9, a))       # nape
        fringe = 0.07 * (1 - smoothstep(0.2, 1.0, a)) * (0.5 + 0.5 * math.cos(lon * 9))
        clumps = 0.035 * smoothstep(0.9, 1.4, a) * (0.5 + 0.5 * math.cos(lon * 16))
        return base - fringe - clumps
    hair = K.Part("Hair", m_body, K.const("Head"))
    K.shell(hair, head, hairline, lambda t, lon: lerp(0.016, 0.004, t) + 0.003 * t * (0.5 + 0.5 * math.cos(lon * 16)),
            n_lon=48, rows=7, rim=0.0005, rect=P.HAIR)
    parts.append(hair)

    # tupi: a rounded white crochet cap on the crown, tilted back a little
    cap = K.Part("Tupi", m_trim, K.const("Head"))
    K.shell(cap, head, lambda lon: 0.30 + 0.04 * math.cos(lon), lambda t, lon: lerp(0.020, 0.018, t) + 0.004 * math.sin(math.pi * t),
            n_lon=32, rows=7, tilt=math.radians(-14), rim=0.008, rect=TR_CAP)
    parts.append(cap)

    # panjabi
    tw = torso_weights(arm)
    kurta = K.Part("Panjabi", m_cloth, tw)
    rings = [body_ring(*row) for row in KURTA]
    z, rx, rf, rb = KURTA[-1]
    rings.append(body_ring(z + 0.02, rx - 0.010, rf - 0.010, rb - 0.010))  # hem turned in
    K.loft(kurta, rings, CL_KURTA)
    parts.append(kurta)

    # hem embroidery band (on top of the cloth)
    hem = K.Part("HemBand", m_trim, tw)
    rows = [(z, *kurta_at(z)) for z in (HEM_Z + 0.036, HEM_Z + 0.018, HEM_Z)]
    rings = [body_ring(z, rx, rf, rb, grow=0.0022) for z, rx, rf, rb in rows]
    rings.append(body_ring(HEM_Z + 0.004, rows[-1][1] - 0.006, rows[-1][2] - 0.006, rows[-1][3] - 0.006))
    K.loft(hem, rings, TR_HEM)
    parts.append(hem)

    # placket (front opening strip) with three buttons
    pl = K.Part("Placket", m_trim, tw)
    zs = [0.772 - 0.17 * k / 8 for k in range(9)]
    xs_ = [-0.017 + 0.034 * i / 4 for i in range(5)]
    rows = [[Vector((x, kurta_front(x, z) - 0.0018, z)) for x in xs_] for z in reversed(zs)]
    K.loft(pl, rows, TR_PLACKET, u_wrap=False)
    parts.append(pl)
    btn = K.Part("Buttons", m_trim, tw)
    for z in (0.728, 0.692, 0.656):
        y = kurta_front(0, z) - 0.003
        rr = [K.ring(Vector((0, y + dy, z)), v(1, 0, 0), v(0, 0, 1), r, r, 8) for dy, r in ((0.002, 0.0072), (-0.001, 0.0072), (-0.003, 0.005))]
        K.loft(btn, rr, TR_BUTTON, cap_end=True)
    parts.append(btn)

    # sleeves (T-pose, along X) and embroidered cuffs
    for side, sx in (("l", 1), ("r", -1)):
        sw = K.chain_weights(arm, [f"clavicle_{side}", f"upperarm_{side}", f"lowerarm_{side}", f"hand_{side}"], 0.035)
        sl = K.Part("Sleeve_" + side, m_cloth, sw)
        sh = K.joint(arm, "upperarm_" + side)
        prof = ((0.085, 0.040), (0.11, 0.047), (0.16, 0.048), (0.21, 0.046), (0.26, 0.044), (0.31, 0.044), (0.338, 0.046), (0.340, 0.040))
        rr = [K.ring(Vector((sx * x, sh.y, sh.z - 0.002)), v(0, 1, 0), v(0, 0, 1), r, r * 0.97, 14) for x, r in prof]
        K.loft(sl, rr, CL_SLEEVE)
        parts.append(sl)
        cuff = K.Part("Cuff_" + side, m_trim, sw)
        rr = [K.ring(Vector((sx * x, sh.y, sh.z - 0.002)), v(0, 1, 0), v(0, 0, 1), r, r * 0.97, 14)
              for x, r in ((0.318, 0.0475), (0.326, 0.049), (0.344, 0.049), (0.350, 0.046), (0.345, 0.041))]
        K.loft(cuff, rr, TR_CUFF)
        parts.append(cuff)

    # mandarin collar: lower at the front opening
    cw = K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=0.02)
    collar = K.Part("Collar", m_trim, cw)

    def collar_ring(z, r, n=24):
        out = []
        for q in body_ring(z, r, r * 0.97, r * 0.93, n):
            front = max(0.0, -q.y / r) ** 3
            out.append(Vector((q.x, q.y, q.z - 0.016 * front)))
        return out
    rings = [collar_ring(z, r) for z, r in ((0.760, 0.056), (0.776, 0.054), (0.792, 0.051), (0.795, 0.046), (0.782, 0.045))]
    K.loft(collar, rings, TR_COLLAR)
    parts.append(collar)

    # pajama legs
    for side, sx in (("l", 1), ("r", -1)):
        lw = K.chain_weights(arm, [f"thigh_{side}", f"calf_{side}", f"foot_{side}"], 0.04)
        lg = K.Part("Pajama_" + side, m_trim, lw)
        cx = K.joint(arm, "thigh_" + side).x
        prof = ((0.50, 0.060), (0.44, 0.059), (0.37, 0.056), (0.30, 0.054), (0.23, 0.053), (0.16, 0.051), (0.11, 0.049), (0.088, 0.045), (0.085, 0.036))
        rr = [K.ring(Vector((cx, -0.004, z)), v(1, 0, 0), v(0, 1, 0), r, r * 0.95, 14) for z, r in prof]
        K.loft(lg, rr, TR_PAJAMA)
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
        pose_list = [(anims[n], f) for n, f in (("Idle", 10), ("Wave", 12), ("Clap", 7), ("Think", 45), ("Point", 20), ("Celebrate", 10),
                                                 ("LookAround", 30), ("Fishing", 20), ("Cycling", 6), ("Rowing", 18), ("Reading", 30), ("Happy", 30))]
        print("POSES", K.render_poses(arm, pose_list, os.path.join(K.BLENDER_OUT, "renders", "poses", NAME)))
    if "export" in ARGS:
        objs = K.join_by_material(objs, keep=(K.MESH_PREFIX + "Face",))
        print("MESHES", [(o.name, K.tri_count([o])) for o in objs])
        if "sprites" in ARGS:
            if bpy.context.scene.camera is None:
                K.setup_render()
            poses = [("idle", anims["Idle"], 0, {"Smile": 0.5}), ("cheer", anims["Celebrate"], 10, {"Happy": 1.0, "Smile": 1.0, "BrowUp": 0.5})]
            print("SPRITES", K.render_kid_sprites(NAME, os.path.join(K.GAME_OUT, "sprites"), arm, poses, {"base": None, "cloth": K.MESH_PREFIX + "Clothes"}))
        print("GLB", K.export_glb(os.path.join(K.GAME_OUT, NAME + ".glb"), arm, objs, list(anims.values())))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(K.BLENDER_OUT, NAME + ".blend"))
