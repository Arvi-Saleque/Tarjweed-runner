"""Sitting on the carpet of the maktab: reading from a rehal with the finger on the line, listening,
reading aloud, teaching. The legs are crossed and the hands laid on the book by their places
(two-bone reach), so the same moves fit the child's and the grown-up's skeleton.
Used for the villagers (moves.py) and for the child's own hero (characters/build_maktab_anims.py)."""
import math
from mathutils import Vector as V, Matrix as M
from rig import turn

TAU = 2 * math.pi
sin = lambda f: math.sin(TAU * f)
blinks = lambda f: max(_keys(f, ((0, 0), (a, 0), (a + .03, 1), (a + .07, 0), (1, 0))) for a in (.30, .78))


def frame(d, s):
    """Axes: along d, then s made square to it."""
    d = d.normalized(); s = (s - d * s.dot(d)).normalized(); t = d.cross(s); return M((d, s, t)).transposed()


def placed(joint0, d0, s0, joint, d, s):
    """The move that carries a bone from its rest (joint, along, side) to a new one."""
    return M.Translation(joint) @ (frame(d, s) @ frame(d0, s0).transposed()).to_4x4() @ M.Translation(-joint0)


def bend(a, to, l1, l2, pole):
    way = to - a; far = max(abs(l1 - l2) + .005, min((l1 + l2) * .998, way.length)); way.normalize(); x = (l1 * l1 - l2 * l2 + far * far) / (2 * far); h = math.sqrt(max(0, l1 * l1 - x * x)); p = (pole - way * pole.dot(way)).normalized(); return a + way * x + p * h, a + way * far


def limb(m, o, names, to, pole, fold):
    """names: upper, lower, last bone. fold +1: an elbow (folds forward), -1: a knee."""
    p, q, e = (m.at[n] for n in names); up = m.up[names[0]]; a = o[up] @ p; mid, end = bend(a, to, (q - p).length, (e - q).length, pole); u, l = (mid - a).normalized(), (end - mid).normalized(); front = V((0, -1, 0))
    o[names[0]] = placed(p, q - p, front, a, u, l * fold); o[names[1]] = placed(q, e - q, front, mid, l, -u * fold); return end


def seated(m, hands):
    """Changes what Mover.build() gives: crossed legs hands at `hands` {side: (place, fingers' way)}; what the fists held is put away."""
    k = 1.0 if not m.grown else 1.36

    def tools(o):
        o = dict(o)
        for s, x in (("l", 1), ("r", -1)):
            front = s == "l"   # the left shin lies in front
            ankle, pole, toe, sole = V((-x * .035, -.215 if front else -.130, .050)) * k, V((x * 1.0, -.55, .10)), V((-x * 1.0, -.30, -.12)), V((0, -.45, 1))
            end = limb(m, o, ("thigh_" + s, "calf_" + s, "foot_" + s), ankle, pole, -1); o["foot_" + s] = placed(m.at["foot_" + s], V((0, -1, 0)), V((0, 0, 1)), end, toe, sole); o["ball_" + s] = o["foot_" + s]
            at, way = hands[s]; end = limb(m, o, ("upperarm_" + s, "lowerarm_" + s, "hand_" + s), at, V((x * .55, .35, -1)), 1)
            o["hand_" + s] = placed(m.at["hand_" + s], V((x, 0, 0)), V((0, 0, 1)), end, way, V((x * .25, .15, 1)))
            o["tool_" + s] = o["hang_" + s] = M.Translation(end) @ M.Diagonal((1e-4, 1e-4, 1e-4, 1))
        return o
    return tools


def scale(m): return 1.0 if not m.grown else 1.36
def down(m): return (0, 0, .118 * scale(m) - m.at["thigh_l"].z)   # how far the hips sink


LEGS = ("Pajama", "Salwar", "Shin", "Foot", "Sandal", "Shoe")
WAIST = .50   # of the child in its T-pose; below it the cloth lies in the lap


def lap(m, r, z, hem, waist):
    """Where the cloth of a long shirt or dress lies when its wearer sits cross-legged: over the knees and
    down to the carpet, legs and all beneath it. r: the point as sewn, z: its height on the child, waist: (rx, ry, height) there."""
    k = scale(m); t = min(1.0, (WAIST - z) / (WAIST - hem)); a = math.atan2(r.x / waist[0], -r.y / waist[1]); near = lambda c, w: math.exp(-((abs(a) - c) / w) ** 2)   # 0 = in front
    long = .205 + .155 * near(.95, .55) + .030 * near(0, .5) - .015 * near(math.pi, .8) + .010 * math.sin(11 * a) * t; e = t ** .9
    x = math.sin(a) * (waist[0] * (1 - e) + long * k * e); y = -math.cos(a) * (waist[1] * (1 - e) + long * .92 * k * e)
    top = waist[2] + down(m)[2]; knee = .060 * near(.95, .48) - .022 * near(0, .35)
    h = .008 * k + (top - .008 * k) * (1 - t ** 1.9) + knee * k * math.sin(math.pi * t ** .85)   # a soft hill, higher over the knees
    return V((x, y, h)) - V(down(m))


def clips(m):
    """{name: (frames, function)}; the hips come down to `low`, the open book lies `book` in front of them."""
    k = 1.0 if not m.grown else 1.36; up = down(m); y0 = m.at["thigh_l"].y
    B = V((0, y0 - .335 * k, .205 * k)); c = {}; key = lambda f, *ks: _keys(f, ks)

    def make(n, body, hands):
        def f(t):
            p = body(t); talk = p.pop("talk", 0); q = {b: (m.turned(b, v), V((0, 0, 0))) for b, v in p.items()}
            return seated(m, hands(t))(m.build(q, blinks(t), talk, None, up))   # the limbs are laid last
        return n, f

    rest_l = (B + V((.115, .075, -.005)) * k, V((-.45, -.75, -.25)))
    lap = {"l": (V((.135, y0 - .16, .175)) * k, V((-.1, -1, -.25))), "r": (V((-.135, y0 - .16, .175)) * k, V((.1, -1, -.25)))}

    def line(t):
        """The reading finger: right to left along three lines, then it turns the page (the right hand to the left leaf's corner and over)."""
        if t < .78:
            r = t / .78 * 3; i = int(min(2, r)); g = r - i; g = g / .86 if g < .86 else 1 - (g - .86) / .14; return B + V((-.075 + .13 * min(1, g), .020 + .028 * i, .030 + .012 * (1 if r - i > .86 else 0))) * k
        a = (t - .78) / .22; b = V((.075, .03, .035)); e = V((-.075, .020, .030))
        return B + (b.lerp(e, _s(0, 1, a)) + V((0, 0, .085 * math.sin(math.pi * a)))) * k

    def read(t): return {"spine_01": (10, 0, 0), "spine_02": (6 + 1.6 * sin(2 * t), 0, 0), "spine_03": (4, 0, 0), "neck_01": (-2, 0, 0), "Head": (2 + 2 * sin(2 * t), 0, -7 + 14 * ((t / .78 * 3) % 1 if t < .78 else 0)), "talk": .55 * max(0, math.sin(TAU * 7 * t)) * (t < .76)}
    c["maktab_read"] = make(105, read, lambda t: {"l": rest_l, "r": (line(t) + V((-.035, .070, .012)) * k, V((.25, -1, -.38)))})

    def say(t):   # to and fro while saying it aloud, the way every maktab sounds
        s = sin(3 * t); return {"spine_01": (13 + 5 * s, 0, 0), "spine_02": (6 + 3 * s, 0, 0), "spine_03": (4, 0, 0), "neck_01": (2, 0, 0), "Head": (7 - 3 * s, 0, 0), "talk": .9 * max(0, math.sin(TAU * 9 * t))}
    c["maktab_say"] = make(90, say, lambda t: {"l": rest_l, "r": (B + V((-.115, .075, -.005)) * k, V((.45, -.75, -.25)))})

    def listen(t):
        nod = 9 * max(0, math.sin(TAU * 3 * t)) * (.35 < t < .70); y = key(t, (0, 0), (.15, 14), (.80, 14), (1, 0)); return {"spine_01": (5, 0, 0), "spine_02": (2 + 1.2 * sin(t), 0, y * .2), "neck_01": (-2, 0, y * .4), "Head": (-3 + nod, 0, y)}
    c["maktab_listen"] = make(75, listen, lambda t: lap)
    if not m.grown:
        def joy(t):   # a right answer: both arms up, then two claps over the book
            up_ = key(t, (0, 0), (.14, 1), (.42, 1), (.58, 0), (1, 0)); hop = max(0, math.sin(TAU * 2 * t)) * up_; return {"spine_01": (4 - 5 * up_, 0, 0), "spine_02": (2 - 3 * up_, 0, 5 * sin(2 * t)), "neck_01": (-2, 0, 0), "Head": (-4 - 5 * hop, 7 * sin(2 * t), 0), "talk": .5 * up_}

        def cheer(t):
            up_ = key(t, (0, 0), (.14, 1), (.42, 1), (.58, 0), (1, 0)); part = .055 * abs(math.cos(TAU * 1.25 * (t - .6))) if t > .6 else .055
            return {s: (V((x * part, y0 - .235, .335)).lerp(V((x * .235, y0 - .075, .620 + .030 * sin(4 * t))), up_), V((-x * .15, -.75, .65)).lerp(V((x * .30, -.12, 1)), up_)) for s, x in (("l", 1), ("r", -1))}
        c["maktab_joy"] = make(45, joy, cheer); return c

    def praise(t):   # a right answer: the hand goes to the heart, two slow nods and a wide smile
        k_ = key(t, (0, 0), (.18, 1), (.80, 1), (1, 0)); return {"spine_01": (5 + 3 * k_, 0, 0), "spine_02": (2, 0, 0), "neck_01": (0, 0, 0), "Head": (-3 + 13 * max(0, math.sin(TAU * 2.5 * (t - .15))) * (.15 < t < .75), 4 * k_, 4 * k_)}

    def heart(t):
        k_ = key(t, (0, 0), (.18, 1), (.80, 1), (1, 0)); return {"l": rest_l, "r": ((B + V((-.115, .075, -.005)) * k).lerp(V((.010, y0 / k - .128, .372)) * k, k_), V((.45, -.75, -.25)).lerp(V((1, -.05, .12)), k_))}

    def smiling(n, f):
        def g(t):
            o = f(t); k_ = key(t, (0, 0), (.15, 1), (.85, 1), (1, 0)); o["mouth"] = o["Head"] @ turn((0, 0, m.mouth_z), size=(1 + .32 * k_, 1, 1 + .45 * k_)); o["eyes"] = o["Head"] @ turn((0, 0, m.eye_z), size=(1, 1, 1 - .45 * k_)); return o
        return n, g
    c["maktab_praise"] = smiling(*make(48, praise, heart))

    def teach(t):
        y = 20 * sin(t); return {"spine_01": (7, 0, 0), "spine_02": (3 + 1.5 * sin(2 * t), 0, y * .2), "neck_01": (2, 0, y * .3), "Head": (2 + 6 * max(0, sin(2 * t)), 0, y * .7), "talk": .9 * max(0, math.sin(TAU * 8 * t)) * abs(math.sin(TAU * 1.5 * t))}

    def hand(t):   # the finger on the letter, then the open hand to the class, twice
        g = _s(.0, 1, .5 - .5 * math.cos(TAU * 2 * t)); a = B + V((-.05, .06, .05)) * k; b = V((-.20, y0 / k - .30, .47)) * k; return a.lerp(b, g), V((.1, -1, -.4)).lerp(V((-.25, -1, .55)), g)
    c["maktab_teach"] = make(120, teach, lambda t: {"l": rest_l, "r": hand(t)})

    def show(t):   # the open left hand holds towards the letter cards; he looks there and says it
        return {"spine_01": (4, 0, 0), "spine_02": (1.5 + 1.2 * sin(2 * t), 0, 3), "neck_01": (-2, 0, 0), "Head": (-5 + 2 * sin(2 * t), 0, 6 * sin(t) - 6), "talk": .8 * max(0, math.sin(TAU * 6 * t)) * (.08 < t < .62)}
    c["maktab_show"] = make(75, show, lambda t: {"l": (V((.300 + .012 * sin(t), y0 / k - .215, .520 + .018 * sin(2 * t))) * k, V((.80, -.40, .48))), "r": (B + V((-.115, .075, -.005)) * k, V((.45, -.75, -.25)))}); return c


def _s(a, b, x): x = max(0, min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x)


def _keys(f, ks):
    for (a, p), (b, q) in zip(ks, ks[1:]):
        if f <= b: return p + (q - p) * _s(a, b, f)
    return ks[-1][1]
