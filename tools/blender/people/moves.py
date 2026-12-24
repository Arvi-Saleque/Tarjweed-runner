"""How the people move. One skeleton (Quaternius' Universal Animation Library, CC0) in two sizes,
grown-up and child, and one list of clips for each. A clip is a function(f 0..1) that returns every
bone's 4x4. Poses are degrees round the world's axes in the T-pose, written for the left side
(characters/kidanim.py): +Y lowers the left arm, -Z brings it forward."""
import math, os, sys
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
import bpy
from mathutils import Vector as V, Matrix as M, Quaternion
import kidlib as K, kidanim as A
import maktab_moves
from rig import keys, smooth, sin, cos, turn, TAU

BONES = ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "upperarm_l", "lowerarm_l", "hand_l", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r",
         "thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]
EXTRA = ["eyes", "mouth", "tool_l", "tool_r", "hang_l", "hang_r", "net"]   # not in the skeleton: blinking, talking, what a fist holds, what hangs upright from a hand
NAMES = BONES + EXTRA
FPS = 15

GROWN = {"root": 1, "pelvis": .81, "spine_01": .80, "spine_02": .80, "spine_03": .80, "neck_01": .74, "Head": .66, "clavicle": .86, "upperarm": .86, "lowerarm": .80, "hand": .80, "finger": .64, "thigh": .98, "calf": .80, "foot": .78, "ball": .80}


def skeleton(grown):
    """(armature, the library's clips); the clips fit both sizes."""
    arm, acts = K.load_ual()
    K.shrink_to_kid(arm, GROWN if grown else K.BONE_SCALE, {"foot": (0, 0, -.012), "ball": (0, 0, -.004), "upperarm": (0, -.045, 0)} if grown else K.BONE_NUDGE)
    return arm, acts


class Mover:
    def __init__(self, arm, acts, grown, eye_z, mouth_z):
        self.arm, self.acts, self.grown = arm, acts, grown; self.loc = .81 if grown else .5; b = arm.data.bones; self.eye_z, self.mouth_z = eye_z, mouth_z
        self.rest = {n: b[n].matrix_local.copy() for n in BONES}; self.up = {n: (b[n].parent.name if b[n].parent and b[n].parent.name in BONES else None) for n in BONES}; self.at = {n: K.joint(arm, n) for n in BONES}; self.fps = bpy.context.scene.render.fps
        # The grip: a tool stands on its own z axis; in the fist that is where the thumb points.
        self.grip = {s: M.Translation(self.at["hand_" + s] + V(((.085 if grown else .050) * (1 if s == "l" else -1), -.004, -.030 if grown else -.016))) @ M.Rotation(math.pi / 2, 4, 'X') for s in "lr"}

    # -- the library's clips -------------------------------------------------
    def library(self, name):
        """[{bone: (turn, move)}] at FPS."""
        a = self.acts[name]; o = self.arm; o.animation_data_create(); o.animation_data.action = a
        if hasattr(o.animation_data, "action_slot") and a.slots: o.animation_data.action_slot = a.slots[0]
        t0, t1 = a.frame_range; n = max(2, round((t1 - t0) / self.fps * FPS)); out = []; sc = bpy.context.scene
        for i in range(n):
            t = t0 + (t1 - t0) * i / n; sc.frame_set(int(t), subframe=t % 1); e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); out.append({b: (e.pose.bones[b].matrix_basis.to_quaternion(), e.pose.bones[b].matrix_basis.to_translation()) for b in BONES})
        o.animation_data.action = None; return out

    def turned(self, bone, xyz): r = self.rest[bone].to_quaternion(); return r.inverted() @ A.q_world(xyz) @ r

    def build(self, basis, blink=0, talk=0, tools=None, up=(0, 0, 0), net=None):
        """basis: {bone: (quaternion, move)} -> every bone's matrix from the T-pose."""
        g = {}
        for n in BONES:
            q, l = basis.get(n, (Quaternion(), V((0, 0, 0)))); u = self.up[n]; rel = (self.rest[u].inverted() @ self.rest[n]) if u else self.rest[n]; g[n] = (g[u] if u else M.Translation(up)) @ rel @ M.Translation(l * self.loc) @ q.to_matrix().to_4x4()
        out = {n: g[n] @ self.rest[n].inverted() for n in BONES}; h = out["Head"]
        out["eyes"] = h @ turn((0, 0, self.eye_z), size=(1, 1, max(.08, 1 - blink))); out["mouth"] = h @ turn((0, 0, self.mouth_z), size=(1 - .12 * talk, 1, 1 + 1.6 * talk))
        for s in "lr":
            out["tool_" + s] = out["hand_" + s] @ self.grip[s]
            o = out["tool_" + s]; way = o.to_3x3() @ V((1 if s == "l" else -1, 0, 0)); way = V((way.x, way.y, 0)) + V((0, -.6, 0)); a = math.atan2(way.x, -way.y); out["hang_" + s] = M.Translation(o.translation) @ M.Rotation(a, 4, 'Z')
        if tools: out.update(tools(out))
        out["net"] = net(out) if net else gathered(out["hang_r"].translation); return out

    # -- clips ---------------------------------------------------------------
    def from_library(self, name, over=None, add=None, talk=0, speed=1, tools=None, close=0):
        """over: {bone: pose} instead of the library's; add: turned on top of it. Both may be functions of f."""
        fr = self.library(name); spread = 5 if self.grown else A.ARM_SPREAD; n = max(2, round(len(fr) / speed)); rl = A.mirror(A.RELAXED)

        def f(t):
            i = t * len(fr); a, b = fr[int(i) % len(fr)], fr[(int(i) + 1) % len(fr)]; k = i % 1; q = {x: (a[x][0].slerp(b[x][0], k), a[x][1].lerp(b[x][1], k)) for x in BONES}
            for s, x in (("l", -1), ("r", 1)):   # the library stands like a fighter: feet closer
                if self.grown and close: q["thigh_" + s] = (self.turned("thigh_" + s, (0, -x * close, 0)) @ q["thigh_" + s][0], q["thigh_" + s][1]); q["foot_" + s] = (self.turned("foot_" + s, (0, x * close, 0)) @ q["foot_" + s][0], q["foot_" + s][1])
                q["upperarm_" + s] = (self.turned("upperarm_" + s, (0, x * spread, 0)) @ q["upperarm_" + s][0], q["upperarm_" + s][1])
            for x, v in (over(t) if callable(over) else over or {}).items(): q[x] = (self.turned(x, v), V((0, 0, 0)))
            for x, v in (add(t) if callable(add) else add or {}).items(): q[x] = (self.turned(x, v) @ q[x][0], q[x][1])
            return self.build(q, blinks(t), talk * max(0, sin(5 * t)) * abs(sin(1.5 * t)), tools)
        return n, f

    def posed(self, n, pose, talk=0, tools=None, net=None):
        """pose(f) -> {bone: degrees}, "up": (x, y, z) moves the hips."""
        def f(t):
            p = dict(pose(t)); up = p.pop("up", (0, 0, 0)); tk = p.pop("talk", 0); return self.build({b: (self.turned(b, v), V((0, 0, 0))) for b, v in p.items() if b in BONES}, blinks(t), max(tk, talk * max(0, sin(5 * t))), tools, up, (lambda o: net(t, o)) if net else None)
        return n, f


def gathered(at, wide=.085): return M.Translation(at + V((0, -.02, -.52))) @ M.Diagonal((wide, wide, 2.5, 1))


def upright(o):
    """A walking stick: from the hand straight down to the ground."""
    a = o["hang_r"].translation; return {"hang_r": M.Translation(a) @ M.Diagonal((1, 1, max(.3, a.z / .92), 1))}


def blinks(f): return max(keys(f, (0, 0), (a, 0), (a + .03, 1), (a + .07, 0), (1, 0)) for a in (.30, .78))


def mix(a, b, t): return {k: tuple(x + (y - x) * t for x, y in zip(a.get(k, (0, 0, 0)), b.get(k, (0, 0, 0)))) for k in set(a) | set(b)}


def path(f, *ks):
    """Eased way through (time, pose) pairs."""
    for (a, p), (b, q) in zip(ks, ks[1:]):
        if f <= b: return mix(p, q, smooth(a, b, f))
    return ks[-1][1]


def two(l=(0, 72, -6), le=(0, 0, -16), lh=(0, 6, 0), r=None, re=None, rh=None, **more):
    """Both arms, written left-handed; the right one mirrors the left unless given."""
    m = A.side_r; return {"upperarm_l": l, "lowerarm_l": le, "hand_l": lh, "upperarm_r": m(r or l), "lowerarm_r": m(re or le), "hand_r": m(rh or lh), **more}


def between(m, low=.0):
    """A long shaft held in both hands: from the right hand through the left."""
    def tools(o):
        a, b = (o["hand_" + s] @ (m.at["hand_" + s] + V((.08 * (1 if s == "l" else -1), 0, -.03))) for s in "rl"); z = (a - b).normalized(); y = z.cross(V((0, 0, 1)) if abs(z.z) < .95 else V((0, 1, 0))).normalized(); x = y.cross(z)
        return {"tool_r": M(((x.x, y.x, z.x, a.x), (x.y, y.y, z.y, a.y), (x.z, y.z, z.z, a.z), (0, 0, 0, 1)))}
    return tools


def clips(m):
    """Everything a grown-up or a child of the village does."""
    L = m.from_library; P = m.posed; c = {}; base = two(); breath = lambda f, k=1: {"spine_03": (1.4 * k * sin(f), 0, 0)}
    c["idle"] = L("Idle_Loop", close=8); c["walk"] = L("Walk_Loop"); c["talk"] = L("Idle_Talking_Loop", talk=.8, close=8)

    def look(f): y = keys(f, (0, 0), (.12, 0), (.24, 32), (.44, 32), (.60, -30), (.80, -30), (.94, 0), (1, 0)); return {**base, **breath(f), "Head": (0, 0, y * .75), "neck_01": (0, 0, y * .25), "spine_02": (0, 0, y * .18)}
    c["look"] = P(75, look)

    def wave(f): s = 18 * sin(2.5 * f); return {**two(r=(0, -30, -14), re=(0, -56 - s, 0), rh=(0, -8 - .3 * s, 0)), **breath(f), "Head": (0, -6, -5), "talk": .5 * max(0, sin(3 * f))}
    c["wave"] = P(45, wave)

    def salam(f):   # the right hand goes to the heart, with a small bow
        k = keys(f, (0, 0), (.25, 1), (.70, 1), (.95, 0), (1, 0)); return {**mix(base, two(r=(0, 62, -46), re=(0, -10, -128), rh=(0, -10, 0)), k), "spine_02": (9 * k, 0, 0), "Head": (10 * k, 0, 0), "talk": .7 * max(0, sin(4 * f)) * k}
    c["salam"] = P(45, salam)
    c["sit"] = L("Sitting_Idle_Loop"); c["sit_talk"] = L("Sitting_Talking_Loop", talk=.8)

    def read(f): t = max(0, math.sin(math.pi * max(0, min(1, (f - .60) / .14)))); return {**two((0, 68, -26), (0, 0, -98), (-24, 0, 0), re=(0, -8 * t, -98 + 26 * t)), "Head": (20, 0, 8 * sin(2 * f)), "neck_01": (6, 0, 0), "talk": .6 * max(0, sin(4 * f))}
    c["read"] = P(60, read)
    c["walk_book"] = L("Walk_Loop", over={"upperarm_l": (0, 66, -24), "lowerarm_l": (0, 0, -112), "hand_l": (-10, 0, 0)})
    # Child on the left hand of a grown-up.
    c["hand"] = L("Walk_Loop", over=lambda f: {"upperarm_r": A.side_r((0, 58 + 3 * sin(f), -10))} | {"lowerarm_r": A.side_r((0, 0, -12)), "hand_r": (0, 0, 0)} if m.grown else {"upperarm_l": (0, -18 + 3 * sin(f), -8), "lowerarm_l": (0, -14, 0), "hand_l": (0, 0, 0)})
    c.update(maktab_moves.clips(m))
    if not m.grown: return c

    c["fold"] = L("Idle_FoldArms_Loop", close=6); c["carry"] = L("Walk_Carry_Loop"); c["harvest"] = L("Farm_Harvest"); c["plant"] = L("Farm_PlantSeed")

    def row(f):   # standing at the stern: lean out, dip, pull the long oar home
        k = .5 - .5 * cos(f); d = sin(f); return {**mix(two((0, 34, -88), (0, 0, -12), r=(0, 10, -84), re=(0, 0, -22)), two((0, 62, -34), (0, 0, -72), r=(0, 34, -40), re=(0, 0, -86)), k), "spine_01": (16 - 22 * k, 0, 0), "spine_02": (4 - 6 * k, 0, -8 * d), "Head": (-6 + 8 * k, 0, 6), **knees(.05 + .03 * d, .10)}
    c["row"] = P(36, row, tools=between(m))

    def cast(f):
        ready = two((0, 60, -40), (0, 0, -60), r=(0, 58, -20), re=(0, 0, -70)); back = two((0, 40, -96), (0, 0, -40), r=(0, 40, 18), re=(0, 0, -50), spine_02=(6, 0, -26), spine_03=(0, 0, -18)); out = two((0, 0, -74), (0, 0, -8), r=(0, -6, -80), re=(0, 0, -10), spine_02=(-4, 0, 14), spine_03=(0, 0, 10)); pull = two((0, 52, -80), (0, 0, -30), r=(0, 60, -40), re=(0, 0, -86), spine_01=(12, 0, 0))
        return {**path(f, (0, ready), (.18, back), (.30, out), (.52, out), (.62, pull), (.70, two((0, 60, -40), (0, 0, -84), r=(0, 50, -84), re=(0, 0, -26), spine_01=(10, 0, 0))), (.78, pull), (.88, ready), (1, ready)), "Head": (4, 0, 0), **knees(.07, .12)}

    def net(f, o):
        a = (o["tool_l"].translation + o["tool_r"].translation) / 2; g = keys(f, (.22, .085), (.40, 1), (.58, 1), (.82, .085)); d = keys(f, (0, 0), (.20, 0), (.42, 1), (.58, 1), (.84, .05), (1, 0)); z = a.z * (1 - d) + .9 * math.sin(math.pi * min(1, d)) * (1 if f < .43 else 0); t = smooth(.085, .5, g); h = gathered(a, g); return M.Translation(h.translation.lerp(V((0, a.y - 2.1 * d, max(z, .02))), t)) @ M.Diagonal((g, g, 2.5 - 1.7 * t, 1))
    c["cast"] = P(75, cast, net=net)

    def pluck(f):
        a, b = smooth(-.4, .6, sin(f)), smooth(-.4, .6, sin(f + .5)); far, near = ((0, 20, -82), (0, 0, -16)), ((0, 46, -44), (0, 0, -98)); mx = lambda k: tuple(tuple(x + (y - x) * k for x, y in zip(p, q)) for p, q in zip(far, near)); (l, le), (r, re) = mx(a), mx(b); return {**two(l, le, (0, 20, 0), r, re), "spine_01": (13, 0, 0), "spine_02": (5, 0, 7 * sin(f)), "Head": (12, 0, 9 * sin(f)), **knees(.02)}
    c["pluck"] = P(36, pluck)

    def teach(f): k = .5 + .5 * sin(2 * f); return {**two((0, 68, -24), (0, 0, -96), (-24, 0, 0), r=(0, 30 - 18 * k, -52), re=(0, -46 * k, -60)), **breath(f), "Head": (4 + 5 * sin(f), 0, 14 * sin(f)), "spine_02": (0, 0, 5 * sin(f)), "talk": .9 * max(0, sin(6 * f)) * abs(sin(1.5 * f))}
    c["teach"] = P(60, teach)

    def pour(f): k = keys(f, (0, 0), (.22, 1), (.68, 1), (.88, 0), (1, 0)); return {**mix(two((0, 60, -46), (0, 0, -74), (0, 0, 0), r=(0, 60, -40), re=(0, 0, -78)), two((0, 62, -52), (0, 0, -78), (0, 0, 0), r=(0, 8, -62), re=(0, 0, -72), rh=(-52, 0, 0)), k), "Head": (16 * k + 4, 0, 6), "spine_02": (4 * k, 0, 0)}
    def tilt(o): a = o["hang_r"]; k = max(0, min(1, (a.translation.z - o["hang_l"].translation.z - .04) / .12)); return {"hang_r": a @ turn((0, 0, 0), 44 * k)}
    c["pour"] = P(54, pour, tools=tilt)

    def give(f): k = keys(f, (0, 0), (.26, 1), (.58, 1), (.82, 0), (1, 0)); return {**mix(two((0, 66, -30), (0, 0, -70), r=(0, 66, -30), re=(0, 0, -74)), two((0, 64, -34), (0, 0, -72), r=(0, 44, -82), re=(0, 0, -14), rh=(0, -14, 0)), k), "spine_01": (9 * k, 0, 0), "Head": (2, 0, -3 + 5 * sin(f)), "talk": .8 * max(0, sin(6 * f)) * abs(sin(f))}
    c["give"] = P(54, give)

    def flag(f): s = sin(2 * f); return {**two(r=(0, -58 + 10 * s, -16), re=(0, -14 + 10 * s, 0), rh=(0, 0, 0)), **breath(f), "Head": (-3, 0, -8)}
    c["signal"] = P(45, flag)
    stoop = {"spine_01": (13, 0, 0), "spine_02": (9, 0, 0), "spine_03": (6, 0, 0), "neck_01": (-9, 0, 0), "Head": (-12, 0, 0)}; lean = {"upperarm_r": A.side_r((0, 62, -30)), "lowerarm_r": A.side_r((0, 0, -46)), "hand_r": A.side_r((14, 0, 0))}
    c["old"] = L("Idle_Loop", over=lean, add=stoop, close=8, tools=upright); c["old_walk"] = L("Walk_Loop", over=lambda f: {**lean, "upperarm_r": A.side_r((0, 60, -34 + 16 * sin(f)))}, add=lambda f: {**stoop, "thigh_l": (0, 0, 0)}, speed=.72, tools=upright)
    return c


def knees(bend, apart=0.04):
    """Bent knees, feet on the ground (bend: how far the hips go down, metres; roughly)."""
    a = math.degrees(math.acos(max(-1, 1 - bend / .66))); w = math.degrees(apart / .66); return {"thigh_l": (-a, -w, 0), "calf_l": (2 * a, 0, 0), "foot_l": (-a, w, 0), "thigh_r": (-a, w, 0), "calf_r": (2 * a, 0, 0), "foot_r": (-a, -w, 0), "up": (0, 0, -bend)}
