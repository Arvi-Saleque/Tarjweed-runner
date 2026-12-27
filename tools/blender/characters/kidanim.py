# Animations for the kid rig: UAL clips renamed to the names the game asks
# for, plus hand-keyed clips the UAL free packs do not have.
#
# Poses are written as rotations in the rig's rest (T-pose) frame, in
# degrees about world axes X (right), Y (back), Z (up), for the LEFT side;
# mirror() makes the right side. Left arm down = +Y, forward = -Z.
import math
import bpy
from mathutils import Quaternion, Euler, Vector, Matrix

FPS = 30

# game name -> UAL clip. Several game names may point at one clip.
UAL_CLIPS = {
    "Idle": "Idle_Loop",
    "Walk": "Walk_Loop",
    "Run": "Jog_Fwd_Loop",
    "Sprint": "Sprint_Loop",
    "Jump_Start": "Jump_Start",
    "Jump": "Jump_Start",
    "Jump_Idle": "Jump_Loop",
    "Jump_Land": "Jump_Land",
    "Slide_Loop": "Slide_Loop",
    "Hit_Knockback": "Hit_Knockback",
    "Death": "Death01",
    "PickUp": "PickUp_Table",
    "Digging": "Fixing_Kneeling",
    "Sit": "Sitting_Idle_Loop",
    "SitDown": "Sitting_Enter",
    "StandUp": "Sitting_Exit",
    "Driving": "Driving_Loop",
    "Talk": "Idle_Talking_Loop",
    "Happy": "Yes",
    "Swim": "Swim_Fwd_Loop",
    "Push": "Push_Loop",
    "Carry": "Walk_Carry_Loop",
    "Dance": "Dance_Loop",
}

# Extra outward turn of the upper arms (degrees) so the arms clear the
# child's round body in every clip.
ARM_SPREAD = 11.0


def fcurves(action):
    out = []
    for layer in action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


def bone_of(fc):
    p = fc.data_path
    if p.startswith('pose.bones["'):
        return p.split('"')[1]
    return None


def rest_q(arm, bone):
    return arm.data.bones[bone].matrix_local.to_quaternion()


def local_q(arm, bone, world_q):
    r = rest_q(arm, bone)
    return r.inverted() @ world_q @ r


def ensure_quat_curves(action, slot, bone):
    """Returns the 4 quaternion fcurves of a bone, creating them if needed."""
    bag = action.layers[0].strips[0].channelbag(slot, ensure=True)
    path = f'pose.bones["{bone}"].rotation_quaternion'
    curves = []
    for i in range(4):
        fc = bag.fcurves.find(path, index=i)
        if fc is None:
            fc = bag.fcurves.new(path, index=i, group_name=bone)
        curves.append(fc)
    return curves


def spread_arms(arm, action, deg=ARM_SPREAD):
    """q_new = q_off @ q_old on the upper arms (an outward turn in the rest
    frame about the world forward axis)."""
    for side, sign in (("l", -1), ("r", 1)):
        bone = f"upperarm_{side}"
        # turning the T-pose arm about world Y: +Y moves the left arm down,
        # so outward-from-the-body for a hanging arm is -Y on the left.
        q_off = local_q(arm, bone, Quaternion(Vector((0, 1, 0)), math.radians(sign * deg)))
        curves = [fc for fc in fcurves(action) if bone_of(fc) == bone and fc.data_path.endswith("rotation_quaternion")]
        if len(curves) != 4:
            continue
        curves.sort(key=lambda c: c.array_index)
        frames = sorted({round(k.co.x, 3) for c in curves for k in c.keyframe_points})
        vals = {f: Quaternion([c.evaluate(f) for c in curves]) for f in frames}
        for c in curves:
            c.keyframe_points.clear()
        for f in frames:
            q = q_off @ vals[f]
            for i, c in enumerate(curves):
                c.keyframe_points.insert(f, q[i], options={"FAST"})
        for c in curves:
            c.update()


def scale_locations(action, s):
    for fc in fcurves(action):
        if fc.data_path.endswith(".location"):
            for k in fc.keyframe_points:
                k.co.y *= s
                k.handle_left.y *= s
                k.handle_right.y *= s
            fc.update()


def soften(action, bones, k):
    """Moves these bones only k of the way from rest to their keyed pose
    (smaller knee lifts in the run, so a knee stays inside a long dress)."""
    rest = Quaternion()
    for bone in bones:
        curves = [fc for fc in fcurves(action) if bone_of(fc) == bone and fc.data_path.endswith("rotation_quaternion")]
        if len(curves) != 4:
            continue
        curves.sort(key=lambda c: c.array_index)
        frames = sorted({round(kp.co.x, 3) for c in curves for kp in c.keyframe_points})
        vals = {f: Quaternion([c.evaluate(f) for c in curves]) for f in frames}
        for c in curves:
            c.keyframe_points.clear()
        for f in frames:
            q = rest.slerp(vals[f], k)
            for i, c in enumerate(curves):
                c.keyframe_points.insert(f, q[i], options={"FAST"})
        for c in curves:
            c.update()


LEGS = ("thigh_l", "thigh_r", "calf_l", "calf_r")


def zero_location(action, bone="pelvis"):
    """Takes the up/down move out of a clip's bone (a riding clip: the vehicle
    puts the hips on the seat itself)."""
    for fc in fcurves(action):
        if bone_of(fc) == bone and fc.data_path.endswith(".location"):
            for k in fc.keyframe_points:
                k.co.y = 0.0
                k.handle_left.y = 0.0
                k.handle_right.y = 0.0
            fc.update()


def take_ual(arm, ual_actions, loc_scale=0.5, clips=UAL_CLIPS):
    """Copies the wanted UAL clips under the game names, scaled to the
    child and with the arms spread. Returns {game_name: action}."""
    out = {}
    for game, src in clips.items():
        a = ual_actions.get(src)
        if a is None:
            print("MISSING UAL CLIP", src)
            continue
        b = a.copy()
        b.name = game
        b.use_fake_user = True
        scale_locations(b, loc_scale)
        spread_arms(arm, b)
        add_finger_rest(arm, b)
        out[game] = b
    for name in ("Run", "Sprint"):
        if name in out:
            soften(out[name], LEGS, 0.72)
    if "Driving" in out:
        ride = out["Driving"].copy()
        ride.name = "RideDrive"
        ride.use_fake_user = True
        zero_location(ride)
        out["RideDrive"] = ride
    return out


# -------------------------------------------------------------- hand keyed

def mirror_val(val):
    if isinstance(val, Quaternion):
        return Quaternion((val.w, val.x, -val.y, -val.z))
    x, y, z = val
    return (x, -y, -z)


def mirror(pose):
    """Left-side pose dict -> right side (and keeps centre bones)."""
    out = {}
    for bone, val in pose.items():
        if bone.endswith("_l"):
            out[bone[:-2] + "_r"] = mirror_val(val)
        out[bone] = val
    return out


def q_world(xyz):
    if isinstance(xyz, Quaternion):
        return xyz
    x, y, z = (math.radians(a) for a in xyz)
    return Euler((x, y, z), "XYZ").to_quaternion()


def keyed_action(arm, name, keys, loop=True, pelvis_z=None, loc_bone="pelvis", loc=None):
    """keys: [(frame, {bone: (x, y, z) degrees})]. Bones missing at a key
    get rest. pelvis_z: [(frame, metres up)]."""
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    slot = act.slots.new("OBJECT", "KidRig")
    layer = act.layers.new("Layer")
    layer.strips.new(type="KEYFRAME")
    # Every bone gets keys with a tiny breathing sway: Godot drops tracks
    # that never change on import, and a bone without a track would keep
    # the pose of the clip played before.
    length = max(f for f, _ in keys) or 1
    for n, bone in enumerate(b.name for b in arm.data.bones):
        curves = ensure_quat_curves(act, slot, bone)
        for f, pose in keys:
            val = pose.get(bone, (0, 0, 0))
            sway = 0.35 * math.sin(2 * math.pi * f / length + n * 0.7)
            if isinstance(val, Quaternion):
                q = local_q(arm, bone, Quaternion((1, 0, 0), math.radians(sway)) @ val)
            else:
                x, y, z = val
                q = local_q(arm, bone, q_world((x + sway, y, z)))
            for i, c in enumerate(curves):
                c.keyframe_points.insert(f, q[i])
    bag = act.layers[0].strips[0].channelbag(slot, ensure=True)
    # loc: [(frame, (x, y, z))] in the bone's local axes; pelvis_z is the
    # short form for the kids (pelvis local Y points up the spine).
    if loc is None:
        loc = [(f, (0.0, z, 0.0)) for f, z in pelvis_z] if pelvis_z else [(f, (0.0, 0.0, 0.0)) for f, _ in keys]
    for axis in range(3):
        fc = bag.fcurves.new(f'pose.bones["{loc_bone}"].location', index=axis, group_name=loc_bone)
        for f, val in loc:
            fc.keyframe_points.insert(f, val[axis] + (0.0015 * math.sin(2 * math.pi * f / length) if axis == 1 else 0.0))
    for fc in fcurves(act):
        for k in fc.keyframe_points:
            k.interpolation = "BEZIER"
            k.easing = "AUTO"
    return act


def blend_pose(a, b, t):
    out = {}
    for bone in set(a) | set(b):
        va, vb = a.get(bone, (0, 0, 0)), b.get(bone, (0, 0, 0))
        out[bone] = tuple(x + (y - x) * t for x, y in zip(va, vb))
    return out


# ------------------------------------------------------------ custom clips

FINGERS = ("index", "middle", "ring", "pinky")


def hand_pose(side_curl=30.0, index_curl=None):
    """Left-hand finger curl (mirror() makes the right). +Y curls down."""
    p = {}
    for f in FINGERS:
        c = side_curl if (f != "index" or index_curl is None) else index_curl
        p[f"{f}_01_l"] = (0, c * 0.5, 0)
        p[f"{f}_02_l"] = (0, c * 0.9, 0)
        p[f"{f}_03_l"] = (0, c * 0.7, 0)
    return p


RELAXED = hand_pose(40)
FIST = hand_pose(80)
ARMS_DOWN = {"upperarm_l": (0, 72, -6), "lowerarm_l": (0, 0, -16), "hand_l": (0, 6, 0)}


def side_r(vals):
    """A rotation written for the left side, used on the right."""
    x, y, z = vals
    return (x, -y, -z)


def P(*dicts, **bones):
    """Merges pose dicts; left-side dicts are mirrored to the right first.
    Keyword bones are taken as given (centre bones or one-sided)."""
    out = {}
    for d in dicts:
        out.update(mirror(d))
    out.update(bones)
    return out


def r(bone_l, vals):
    """{right bone: mirrored vals} for one-sided poses written left-handed."""
    return {bone_l[:-2] + "_r": side_r(vals)}


def custom_clips(arm):
    c = {}
    base = P(ARMS_DOWN, RELAXED)

    # Wave: right forearm up, swinging side to side.
    def wave(f, sway):
        p = dict(base)
        p.update(r("upperarm_l", (0, -30, -14)))
        p.update(r("lowerarm_l", (0, -52 - sway, 0)))
        p.update(r("hand_l", (0, -8, 0)))
        for k, v in hand_pose(8).items():
            p[k[:-2] + "_r"] = side_r(v)
        p["spine_03"] = (0, -4, 0)
        p["Head"] = (0, -7, 4)
        return f, p
    c["Wave"] = keyed_action(arm, "Wave", [wave(0, -14), wave(12, 22), wave(24, -14), wave(36, 22), wave(48, -14)])

    # Clap: both hands meet in front of the chest, twice.
    def clap(f, closed):
        z = -76 if closed else -58
        p = P({"upperarm_l": (0, 40, z), "lowerarm_l": (0, 0, -52), "hand_l": (25, 0, 0)}, hand_pose(10))
        p["spine_03"] = (4 if closed else 0, 0, 0)
        return f, p
    c["Clap"] = keyed_action(arm, "Clap", [clap(0, False), clap(7, True), clap(14, False), clap(21, True), clap(30, False)],
                             pelvis_z=[(0, 0.0), (7, -0.012), (14, 0.0), (21, -0.012), (30, 0.0)])

    # Think: right hand at the chin, left arm across the tummy, head tilts.
    def think(f, tilt):
        p = P({"upperarm_l": (0, 74, -22), "lowerarm_l": (0, 0, -92)}, RELAXED)
        p.update(r("upperarm_l", (0, 60, -58)))
        p.update(r("lowerarm_l", (0, 0, -142)))
        p.update(r("hand_l", (0, -25, 0)))
        p["Head"] = (6, tilt, 0)
        p["neck_01"] = (3, tilt * 0.4, 0)
        return f, p
    c["Think"] = keyed_action(arm, "Think", [think(0, 9), think(45, 14), think(90, 9)])

    # Point: right arm straight forward, index finger out.
    def point(f, lift):
        p = dict(base)
        p.update(r("upperarm_l", (0, 12 - lift, -80)))
        p.update(r("lowerarm_l", (0, 0, -4)))
        for k, v in hand_pose(85, index_curl=0).items():
            p[k[:-2] + "_r"] = side_r(v)
        p["spine_03"] = (5, 0, -6)
        p["Head"] = (2, 0, -4)
        return f, p
    c["Point"] = keyed_action(arm, "Point", [point(0, 0), point(20, 4), point(40, 0)])

    # Celebrate (also Victory): two hops, arms up high.
    def cheer(f, up):
        a = -62 if up else -40
        p = P({"upperarm_l": (0, a, -10), "lowerarm_l": (0, -15 if up else -35, 0)}, hand_pose(12))
        bend = 0 if up else 1
        p.update(P({"thigh_l": (-22 * bend, 0, 0), "calf_l": (44 * bend, 0, 0), "foot_l": (-20 * bend, 0, 0)}))
        p["spine_03"] = (-6 if up else 4, 0, 0)
        p["Head"] = (-8 if up else 0, 0, 0)
        return f, p
    hops = [(0, -0.035), (10, 0.07), (20, -0.035), (30, 0.07), (40, -0.035)]
    for name in ("Celebrate", "Victory"):
        c[name] = keyed_action(arm, name, [cheer(0, False), cheer(10, True), cheer(20, False), cheer(30, True), cheer(40, False)],
                               pelvis_z=hops)

    # LookAround: turns the head left and right.
    def look(f, yaw):
        p = dict(base)
        p["Head"] = (0, 0, yaw)
        p["neck_01"] = (0, 0, yaw * 0.35)
        p["spine_03"] = (0, 0, yaw * 0.25)
        return f, p
    c["LookAround"] = keyed_action(arm, "LookAround", [look(0, 0), look(30, 38), look(55, 38), look(90, -38), look(115, -38), look(140, 0)])

    # Fishing: both hands on a rod held out in front, small tugs.
    def fish(f, tug):
        p = P(FIST)
        p.update({"upperarm_l": (0, 58 + tug, -46), "lowerarm_l": (0, 0, -62)})
        p.update(r("upperarm_l", (0, 38 + tug, -56)))
        p.update(r("lowerarm_l", (0, 0, -48)))
        p["spine_03"] = (5, 0, 0)
        p["Head"] = (8, 0, 0)
        return f, p
    c["Fishing"] = keyed_action(arm, "Fishing", [fish(0, 0), fish(20, 6), fish(26, -2), fish(40, 0), fish(60, 0)])

    # Sitting base for rides.
    sit_legs = {"thigh_l": (-82, 0, 4), "calf_l": (84, 0, 0), "foot_l": (-8, 0, 0)}

    # Cycling: sitting, hands on the handlebar, legs pedal.
    def cycle(f):
        ph = 2 * math.pi * f / 24
        p = P({"upperarm_l": (0, 46, -58), "lowerarm_l": (0, 0, -22)}, FIST)
        for side, off in (("l", 0.0), ("r", math.pi)):
            p[f"thigh_{side}"] = (-70 - 18 * math.sin(ph + off), 0, 4 if side == "l" else -4)
            p[f"calf_{side}"] = (72 + 22 * math.cos(ph + off), 0, 0)
            p[f"foot_{side}"] = (-10 + 10 * math.sin(ph + off), 0, 0)
        p["spine_01"] = (12, 0, 0)
        p["Head"] = (-8, 0, 0)
        return f, p
    c["Cycling"] = keyed_action(arm, "Cycling", [cycle(f) for f in range(0, 25, 3)])

    # Rowing: sitting, legs forward, pulling two oars.
    def row(f, pull):
        p = P({"thigh_l": (-84, 0, 6), "calf_l": (24, 0, 0)}, FIST)
        p.update(P({"upperarm_l": (0, lerp_(32, 62, pull), lerp_(-74, -22, pull)), "lowerarm_l": (0, 0, lerp_(-6, -88, pull))}))
        p["spine_01"] = (lerp_(22, -10, pull), 0, 0)
        p["Head"] = (lerp_(-10, 6, pull), 0, 0)
        return f, p
    c["Rowing"] = keyed_action(arm, "Rowing", [row(0, 0), row(18, 1), row(30, 1), row(48, 0)])

    # Reading: a book held at the chest, eyes along the lines, a page turn.
    def read(f, yaw, turn=0.0):
        p = P({"upperarm_l": (0, 70, -24), "lowerarm_l": (0, 0, -102), "hand_l": (-30, 0, 0)}, hand_pose(40))
        p.update(r("lowerarm_l", (0, -8 * turn, -102 + 30 * turn)))
        p["Head"] = (20, 0, yaw)
        p["neck_01"] = (6, 0, 0)
        return f, p
    c["Reading"] = keyed_action(arm, "Reading", [read(0, -8), read(30, 8), read(40, -8), read(60, -2, 1), read(70, 8), read(90, -8)])

    # Squat: up on the knees (a long shirt hangs straight), leaning to look at something small on the ground; SquatPoint shows it with a finger.
    legs = {"thigh_l": (-8, 0, 5), "calf_l": (98, 0, 0), "foot_l": (48, 0, 0)}

    def squat(f, nod, finger):
        p = P({**legs, "upperarm_l": (0, 58, -40), "lowerarm_l": (0, 0, -40), "hand_l": (0, 14, 0)}, RELAXED)
        if finger:
            p.update(r("upperarm_l", (0, 40 - nod, -76)))
            p.update(r("lowerarm_l", (0, 0, -6)))
            for k, v in hand_pose(85, index_curl=0).items():
                p[k[:-2] + "_r"] = side_r(v)
        p["spine_01"] = (15, 0, 0)
        p["spine_03"] = (10, 0, -8 if finger else 0)
        p["neck_01"] = (2, 0, 0)
        p["Head"] = (6 + nod, 0, 4 * nod * .2)
        return f, p
    for name, finger in (("Squat", False), ("SquatPoint", True)):
        keys_ = [squat(0, 0, finger), squat(28, 5, finger), squat(60, 0, finger)]
        low = _drop(arm, keys_[0][1])
        c[name] = keyed_action(arm, name, keys_, pelvis_z=[(0, -low), (28, -low - .008), (60, -low)])
    return c


def _drop(arm, pose):
    """How far the hips must come down so that the feet of this pose stand on the ground."""
    def foot():
        bpy.context.view_layer.update()
        dg = arm.evaluated_get(bpy.context.evaluated_depsgraph_get())
        return min((dg.matrix_world @ dg.pose.bones[b].head).z for b in ("foot_l", "foot_r", "calf_l", "calf_r"))
    old = arm.animation_data.action if arm.animation_data else None
    heights = []
    for p in ({}, pose):
        act = keyed_action(arm, "_try", [(0, p), (10, p)])
        arm.animation_data_create()
        arm.animation_data.action = act
        arm.animation_data.action_slot = act.slots[0]
        bpy.context.scene.frame_set(0)
        heights.append(foot())
        arm.animation_data.action = None
        bpy.data.actions.remove(act)
    arm.animation_data.action = old
    print("DROP", heights)
    return heights[1] - heights[0]


def lerp_(a, b, t):
    return a + (b - a) * t


def add_finger_rest(arm, action, pose=None):
    """Composes a relaxed finger curl onto a clip (the UAL clips keep the
    fingers straight)."""
    pose = mirror(pose or RELAXED)
    for bone, rot in pose.items():
        if bone not in arm.data.bones:
            continue
        q_off = local_q(arm, bone, q_world(rot))
        curves = [fc for fc in fcurves(action) if bone_of(fc) == bone and fc.data_path.endswith("rotation_quaternion")]
        if len(curves) != 4:
            continue
        curves.sort(key=lambda c: c.array_index)
        frames = sorted({round(k.co.x, 3) for c in curves for k in c.keyframe_points})
        vals = {f: Quaternion([c.evaluate(f) for c in curves]) for f in frames}
        for c in curves:
            c.keyframe_points.clear()
        for f in frames:
            q = q_off @ vals[f]
            for i, c in enumerate(curves):
                c.keyframe_points.insert(f, q[i], options={"FAST"})
        for c in curves:
            c.update()
