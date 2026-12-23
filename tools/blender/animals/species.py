"""The animals: which model, how big, how it is painted, where its bones sit, how it moves.
All places are in model units (see rig.py); `size` is the real height in metres."""
import math, os
from mathutils import Vector as V, Matrix as M
from rig import *

WHITE, ORANGE = (.97, .97, .94), (.96, .52, .16)


# -- birds ------------------------------------------------------------------

def bird(hip, foot, chest, rump, neck, head, beak, tail, r, wing=None, sway=1.0, eat=(28, 40, 35), sit=.33, legs_back=70, fly_neck=(0, 0, 0), tuck=(.6, .5, .4)):
    """hip, foot: the left leg. neck: list of points up to the head. r: body, neck, head, leg radius."""
    hx = hip[0]; mid = (0, hip[1], hip[2] + .02); B = [("root", None, (0, 0, 0), (0, 0, .01), 0), ("body", "root", chest, rump, r[0])]
    N = [f"neck{i + 1}" for i in range(len(neck))]; pts = neck + [head]
    for i, n in enumerate(N): B.append((n, N[i - 1] if i else "body", pts[i], pts[i + 1], r[1]))
    B += [("head", N[-1], head, beak, r[2]), ("eyes", "head", head, head, 0), ("tail", "body", rump, tail, r[1])]
    for s, x in (("l", 1), ("r", -1)): B.append((f"leg_{s}", "root", (hx * x, hip[1], hip[2]), (foot[0] * x, foot[1], foot[2]), r[3]))
    if wing:
        for s, x in (("l", 1), ("r", -1)): w = wing["at"]; B += [(f"wing_{s}", "body", (w[0] * x, w[1], w[2]), (w[0] * x, w[1], w[2]), 0), (f"tip_{s}", f"wing_{s}", ((w[0] + wing["span"] * .48) * x, w[1], w[2]), (0, 0, 0), 0)]
    R = Rig(B); at = R.at

    def make(body=(0, 0, 0), up=0, fwd=0, puff=0, neck_=(), head_=(0, 0, 0), tail_=(0, 0), legs=((0, 0), (0, 0)), wings=None, blink=0, root=0):
        L = {"root": M.Translation((0, 0, root)), "body": turn(mid, *body, move=(0, fwd, up), size=(1 + puff, 1, 1 + puff)), "head": turn(at["head"], *head_), "tail": turn(at["tail"], tail_[0], 0, tail_[1])}
        for n, a in zip(N, neck_): L[n] = turn(at[n], *a)
        e = eye_at(R); L["eyes"] = turn(e, size=(1, 1, max(.06, 1 - blink)))
        for (s, x), (a, lift) in zip((("l", 1), ("r", -1)), legs): L[f"leg_{s}"] = turn(at[f"leg_{s}"], a, 0, 0, move=(0, 0, lift), size=tuck if wings and abs(a) == legs_back else (1, 1, 1))
        if wing:
            o, a, b = wings or (0, 0, 0)
            for s, x in (("l", 1), ("r", -1)): k = max(.001, o); L[f"wing_{s}"] = turn(at[f"wing_{s}"], 0, -a * x, 0, size=(k, k, k)); L[f"tip_{s}"] = turn(at[f"tip_{s}"], 0, -b * x, 0)
        return R.pose(L)
    n = len(N); H = hip[2]; even = lambda a: [(a / n, 0, 0)] * n

    def idle(f):
        look = keys(f, (0, 0), (.10, 0), (.14, 38), (.34, 38), (.38, -30), (.58, -30), (.63, 0), (1, 0)); nod = keys(f, (0, 0), (.70, 0), (.75, 12), (.80, -4), (.86, 0), (1, 0)); bl = max(keys(f, (0, 0), (a, 0), (a + .02, 1), (a + .05, 0), (1, 0)) for a in (.22, .52, .90))
        return make(puff=.018 * sin(2 * f), up=.004 * sin(2 * f), neck_=[(0, 0, look * .3 / n)] * n, head_=(nod, .25 * look, look * .7), tail_=(0, 9 * sin(6 * f) * smooth(.62, .70, f) * (1 - smooth(.80, .9, f))), blink=bl)

    def walk(f):
        A = 32; w = lambda p: (-A * math.cos(TAU * p), max(0, sin(p)) * H * .28)
        return make((2, 3.5 * sway * sin(f), 3 * sway * sin(f)), up=.012 * abs(sin(f)), neck_=even(7 * sin(2 * f + .1)), head_=(-7 * sin(2 * f + .1), -3 * sway * sin(f), -3 * sway * sin(f)), tail_=(0, 7 * sway * sin(f)), legs=(w(f), w(f + .5)))

    def peck(f):
        d = keys(f, (0, 0), (.12, 1), (.78, 1), (.92, 0), (1, 0)); p = d * max(0, -math.cos(TAU * 5 * f)) * (1 if .14 < f < .78 else 0)
        return make((eat[0] * d + 5 * p, 0, 0), up=-.02 * d, neck_=even(eat[1] * d + 10 * p), head_=(eat[2] * d - 6 * p, 0, 12 * d * sin(2 * f)), tail_=(-10 * d, 4 * sin(4 * f) * d), blink=.9 * max(0, p - .7))
    C = {"idle": (60, idle), "walk": (10 if H < .25 else 14, walk), "eat": (40, peck)}
    if wing:
        def flap(f):
            o = keys(f, (0, 0), (.15, 1), (.80, 1), (.95, 0), (1, 0)); a = o * (22 + 42 * sin(5 * f)); return make((-16 * o, 0, 0), up=.02 * o, neck_=even(-10 * o), head_=(18 * o, 0, 0), tail_=(12 * o, 0), wings=(o, a, .7 * a - 10 * o), blink=0)

        def fly(f):
            a = 8 + 46 * sin(f); return make((8, 0, 0), up=.03 * -math.cos(TAU * (f - .02)), neck_=[(fly_neck[0], 0, 0)] + [(fly_neck[1], 0, 0)] * (n - 1), head_=(fly_neck[2], 0, 0), tail_=(-14, 0), legs=((legs_back, .02), (legs_back, .02)), wings=(1, a, 26 * sin(f - .16)))

        def glide(f): return make((3, 5 * sin(f), 0), neck_=[(fly_neck[0], 0, 0)] + [(fly_neck[1], 0, 0)] * (n - 1), head_=(fly_neck[2], 0, 6 * sin(f)), tail_=(-14, 0), legs=((legs_back, .02), (legs_back, .02)), wings=(1, 10 + 4 * sin(2 * f), -6 + 4 * sin(2 * f)))
        C.update(flap=(30, flap), fly=(10, fly), glide=(30, glide))
    return R, C, make, even


def eye_at(R): return R.eye


def swim(make, even, hip):
    """Paddling: the legs work under the water, the head nods, the tail wags."""
    return 24, lambda f: make((-3 + 2 * sin(f), 2.5 * sin(f + .2), 0), up=.010 * sin(2 * f), neck_=even(4 * sin(2 * f)), head_=(-4 * sin(2 * f), 0, 5 * sin(f)), tail_=(6, 10 * sin(3 * f) * (1 if f < .34 else 0)), legs=((30 * sin(f), .06), (30 * sin(f + .5), .06)))


def dabble(make, even):
    """Tail up, head under the water, then a shake."""
    def d(f):
        k = keys(f, (0, 0), (.18, 1), (.62, 1), (.78, 0), (1, 0)); sh = smooth(.80, .84, f) * (1 - smooth(.94, .99, f)); return make((62 * k, 0, 4 * sin(5 * f) * k), up=-.05 * k, neck_=even(46 * k), head_=(20 * k, 20 * sh * sin(12 * f), 24 * sh * sin(12 * f)), tail_=(-20 * k, 16 * sin(6 * f) * k + 18 * sh * sin(14 * f)), legs=((40 * sin(4 * f) * k, .06), (-40 * sin(4 * f) * k, .06)))
    return 45, d


# -- four legs --------------------------------------------------------------

def beast(fl, bl, chest, rump, neck, head, nose, tail, r, stride=.34, graze=(9, 58, 46, 18), wag=1.0, tail_up=0):
    """fl, bl: hip, knee, foot of the left front and back leg. neck: two points. tail: any number of points."""
    S = {"fl": (fl, 1, 1), "fr": (fl, -1, 1), "bl": (bl, 1, -1), "br": (bl, -1, -1)}; X = lambda p, x: (p[0] * x, p[1], p[2])
    B = [("body", None, chest, rump, r[0]), ("neck1", "body", neck[0], neck[1], r[1]), ("neck2", "neck1", neck[1], head, r[1]), ("head", "neck2", head, nose, r[2]), ("eyes", "head", head, head, 0)] + [(f"tail{i + 1}", f"tail{i}" if i else "body", tail[i], tail[i + 1], r[4]) for i in range(len(tail) - 1)]; T = len(tail) - 1
    for n, (l, x, _) in S.items(): B += [(n + "1", "body", X(l[0], x), X(l[1], x), r[3]), (n + "2", n + "1", X(l[1], x), X(l[2], x), r[3])]
    R = Rig(B); at = R.at; mid = ((V(chest) + V(rump)) / 2)[:]; front = -1 if fl[1][1] <= (fl[0][1] + fl[2][1]) / 2 else 1

    def make(body=(0, 0, 0), about=None, move=(0, 0, 0), puff=0, neck_=((0, 0, 0), (0, 0, 0)), head_=(0, 0, 0), tail_=((0, 0, 0), (0, 0, 0)), feet=None, blink=0, arm=None):
        L = {"body": turn(about or mid, *body, move=move, size=(1 + puff, 1, 1 + puff)), "neck1": turn(at["neck1"], *neck_[0]), "neck2": turn(at["neck2"], *neck_[1]), "head": turn(at["head"], *head_), **{f"tail{i + 1}": turn(at[f"tail{i + 1}"], *(tail_[i] if len(tail_) == T else [v * 2 / T for v in tail_[0 if i < T / 2 else 1]])) for i in range(T)}}
        L["eyes"] = turn(R.eye, size=(1, 1, max(.06, 1 - blink))); g = L["body"]; F = {}
        for n, (l, x, fr) in S.items():
            d = (feet or {}).get(n, (0, 0)); h, k, t = (X(q, x) for q in l); F[n + "1"], F[n + "2"] = leg(g, h, k, t, (t[0], t[1] + d[0], t[2] + d[1]), knee_side(l))
        if arm:
            for n, (a, b) in arm.items(): F.pop(n + "1"); F.pop(n + "2"); L[n + "1"] = turn(at[n + "1"], *a); L[n + "2"] = turn(at[n + "2"], *b)
        return R.pose(L, F)

    def blinks(f, *t): return max(keys(f, (0, 0), (a, 0), (a + .02, 1), (a + .05, 0), (1, 0)) for a in t)

    def swish(f, k=1.0): a = wag * k * (14 * sin(f) + 22 * sin(3 * f) * smooth(.45, .55, f) * (1 - smooth(.80, .95, f))); return ((tail_up, 0, a * .6), (0, 0, a))

    def wave(f, lift=0, k=1.0):
        """A cat's tail: a slow wave that runs up to the tip, which curls."""
        return [(lift if i == 0 else 6 * sin(f - .12 * i), 9 * k * sin(2 * f - .16 * i) * (.5 + .3 * i), 0) for i in range(T)]
    make.wave = wave

    def idle(f):
        look = keys(f, (0, 0), (.12, 0), (.22, 26), (.45, 26), (.56, -18), (.74, -18), (.86, 0), (1, 0)); return make(puff=.012 * sin(2 * f), neck_=((1.5 * sin(f), 0, look * .3), (0, 0, look * .3)), head_=(3 * sin(2 * f), look * .12, look * .5), tail_=swish(f), blink=blinks(f, .18, .50, .9))

    def walk(f):
        st = .62; F = {}
        for n, o in (("bl", 0), ("fl", .25), ("br", .5), ("fr", .75)): p = (f + o) % 1; F[n] = (stride * (p / st - .5), 0) if p < st else (stride * (.5 - smooth(0, 1, (p - st) / (1 - st))), stride * .34 * math.sin(math.pi * (p - st) / (1 - st)))
        return make((1.2 * sin(2 * f), 1.6 * sin(f), 1.5 * sin(f)), move=(0, 0, -.012 + .010 * sin(2 * f + .1)), neck_=((4 * sin(2 * f), 0, 0), (0, 0, 0)), head_=(-3 * sin(2 * f + .1), 0, -1.5 * sin(f)), tail_=((tail_up, 0, 10 * wag * sin(f)), (0, 0, 14 * wag * sin(f - .1))), feet=F)

    def eat(f):
        d = keys(f, (0, 0), (.14, 1), (.84, 1), (.98, 0), (1, 0)); c = d * sin(9 * f); return make((graze[0] * d, 0, 0), move=(0, 0, -.03 * d), neck_=((graze[1] * d, 0, 7 * d * sin(f)), (graze[2] * d + 1.5 * c, 0, 7 * d * sin(f))), head_=(graze[3] * d + 4 * c, 0, 0), tail_=swish(f), feet={"fl": (-.05 * d, 0), "fr": (.03 * d, 0)}, blink=blinks(f, .3, .62))

    def jump(f):
        c = smooth(0, .18, f) * (1 - smooth(.18, .30, f)) + smooth(.62, .74, f) * (1 - smooth(.74, .98, f)); u = math.sin(math.pi * max(0, min(1, (f - .24) / .42))); t = u * .30; q = (.10 * u, t * .9)
        return make((-13 * u * math.cos(math.pi * max(0, min(1, (f - .24) / .42))), 0, 0), move=(0, 0, t - .10 * c), neck_=((-8 * u, 0, 0), (0, 0, 0)), head_=(6 * u, 0, 0), tail_=((-30 * u, 0, 0), (-20 * u, 0, 0)), feet={"fl": q, "fr": q, "bl": (.12 * u, t), "br": (.12 * u, t)})
    return R, {"idle": (60, idle), "walk": (16, walk), "eat": (60, eat), "jump": (22, jump)}, make, swish, blinks


def tail_on(R, g, turns):
    """Another tail for a finished pose."""
    g = dict(g); q = g["body"]
    for i, a in enumerate(turns): n = f"tail{i + 1}"; q = g[n] = q @ turn(R.at[n], *a)
    return g


def knee_side(l):
    """Which way this leg bends in the model: +1 when the knee lies on the positive-angle side of hip -> foot."""
    h, k, f = (V(q) for q in l); a = math.atan2(k.z - h.z, k.y - h.y) - math.atan2(f.z - h.z, f.y - h.y); return 1 if a >= 0 else -1


# -- the list ---------------------------------------------------------------

def duck_like(wing_colour, **k): return bird(**k)


def ALL():
    A = {}

    def add(name, src, size, rig, clips, **k): A[name] = dict(src=src, size=size, rig=rig, clips=clips, **k)
    # Ducks: a white mother, yellow ducklings.
    W = dict(at=(.17, -.06, .47), span=.62, colour=(.96, .97, .95), tip=(.80, .83, .86)); R, C, mk, ev = bird((.10, .06, .28), (.10, .02, .03), (0, -.10, .42), (0, .22, .42), [(0, -.20, .52), (0, -.28, .72)], (0, -.36, .91), (0, -.55, .89), (0, .55, .30), (.20, .075, .10, .05), W, 1.4, (26, 74, -8), fly_neck=(48, 34, -72))
    C["swim"] = swim(mk, ev, .28); C["dabble"] = dabble(mk, ev); add("duck", "duck_white", .62, R, C, wing=W, eye=((.062, -.392, .945), .026), head=1.22, legs=1.25, water=.30, paint=lambda c, q: (.99, .98, .94) if min(q) > .6 else ((1.0, .58, .12) if q[0] > q[2] * 1.6 else q))
    R, C, mk, ev = bird((.17, .17, .28), (.18, .06, .03), (0, -.08, .52), (0, .22, .36), [(0, -.12, .68)], (0, -.17, .84), (0, -.38, .78), (0, .42, .34), (.24, .11, .15, .06), None, 1.7, (30, 45, 25)); C["swim"] = swim(mk, ev, .28); add("duckling", "duckling", .30, R, C, eye=((.115, -.235, .895), .034), head=1.28, round=True, water=.30, drop_eyes=(.92, 1), paint=lambda c, q: (1.0, .60, .16) if (c.z < .30 and abs(c.x) > .09) or (c.y < -.27 and c.z < .87 and c.z > .7) else (1.0, .78 + .06 * c.z, .20))
    # Hens at home: red-brown hen, bright rooster, yellow chicks.
    W = dict(at=(.17, -.10, .52), span=.46, colour=(.66, .29, .14), tip=(.36, .15, .09)); R, C, mk, ev = bird((.10, -.07, .19), (.12, -.08, .02), (0, -.16, .42), (0, .16, .46), [(0, -.24, .60)], (0, -.31, .85), (0, -.40, .88), (0, .36, .68), (.22, .10, .10, .035), W, .8, (42, 44, 28)); add("hen", "hen", .50, R, C, wing=W, eye=((.048, -.350, .905), .024), head=1.16, legs=1.2, paint=lambda c, q: (.70, .33, .17) if .3 < q[0] < .74 and q[1] < .4 else q); C.pop("fly"); C.pop("glide")
    W = dict(at=(.13, -.16, .55), span=.50, colour=(.14, .22, .28), tip=(.62, .16, .12)); R, C, mk, ev = bird((.07, -.17, .22), (.075, -.18, .02), (0, -.24, .42), (0, .02, .48), [(0, -.26, .62)], (0, -.33, .84), (0, -.42, .85), (0, .32, .62), (.19, .11, .11, .035), W, .7, (40, 44, 28))

    def crow(f, mk=mk, ev=ev): k = keys(f, (0, 0), (.20, 1), (.72, 1), (.90, 0), (1, 0)); q = k * sin(11 * f) * (1 if .25 < f < .7 else 0); return mk((-20 * k, 0, 0), up=.015 * k, neck_=ev(-14 * k), head_=(-14 * k + 2.5 * q, 0, 0), tail_=(10 * k, 0), wings=(.55 * k, -34 * k + 6 * q, 0), blink=.8 * k)
    C["crow"] = (40, crow); C.pop("fly"); C.pop("glide"); add("rooster", "rooster", .60, R, C, painted=True, wing=W, eye=((.050, -.375, .868), .021), head=1.10, legs=1.2)
    R, C, mk, ev = bird((.17, .24, .28), (.17, .22, .03), (0, -.10, .62), (0, .36, .62), [(0, -.18, .76)], (0, -.26, .82), (0, -.55, .74), (0, .58, .70), (.36, .16, .20, .06), None, .6, (26, 34, 20)); add("chick", "chick", .24, R, C, eye=((.125, -.375, .845), .036), head=1.12, drop_eyes=(.92, 1), paint=lambda c, q: (1.0, .80, .22) if q[0] > .8 and q[1] > .6 else ((1.0, .55, .15) if q[0] > .5 else q))
    # Birds of the water, the roof and the sea.
    W = dict(at=(.085, -.04, .56), span=.74, colour=(.98, .98, .97), tip=(.90, .93, .96)); R, C, mk, ev = bird((.05, .055, .33), (.05, .06, .01), (0, -.06, .54), (0, .16, .46), [(0, -.09, .60), (0, -.15, .76)], (0, -.22, .955), (0, -.38, .965), (0, .38, .34), (.12, .042, .05, .03), W, .4, (26, 74, 22), legs_back=84, tuck=(1, .35, 1), fly_neck=(44, -70, 24)); add("egret", "egret", 1.05, R, C, wing=W, eye=((.026, -.225, .968), .0125), head=1.12, legs=1.5, paint=lambda c, q: (.99, .99, .97) if c.z > .31 and c.y > -.265 else ((.98, .74, .20) if c.z > .5 else (.16, .17, .18)))
    W = dict(at=(.22, -.28, .62), span=.62, colour=(.62, .42, .27), tip=(.36, .25, .18)); R, C, mk, ev = bird((.16, -.22, .32), (.17, -.24, .02), (0, -.36, .56), (0, .06, .52), [(0, -.40, .66)], (0, -.48, .80), (0, -.78, .81), (0, .74, .22), (.27, .17, .20, .035), W, .3, (34, 24, 18), fly_neck=(6, 0, 0))

    def hop(f, mk=mk, ev=ev): u = math.sin(math.pi * max(0, min(1, (f - .15) / .6))); return mk((-8 + 14 * u, 0, 0), root=.17 * u, neck_=ev(-6 * u), tail_=(14 * u, 0), legs=((24 * sin(f), 0), (24 * sin(f), 0)))
    C["walk"] = (9, hop); add("sparrow", "sparrow", .30, R, C, painted=True, wing=W, eye=((.150, -.590, .835), .036), eye_ring=(.80, .74, .66), head=1.06, legs=1.2, hop=.55)
    W = dict(at=(.12, -.10, .60), span=.86, colour=(.62, .67, .73), tip=(.20, .22, .26)); R, C, mk, ev = bird((.09, -.05, .32), (.09, -.07, .02), (0, -.12, .52), (0, .22, .44), [(0, -.20, .64)], (0, -.32, .89), (0, -.55, .87), (0, .56, .28), (.18, .11, .11, .035), W, .8, (30, 55, 30)); add("seagull", "seagull", .62, R, C, wing=W, eye=((.068, -.365, .945), .021), head=1.10, legs=1.2, paint=lambda c, q: (1.0, .60, .20) if q[0] > .7 and q[2] < .75 and q[1] < .8 else q)
    # Four legs.
    goat = dict(fl=((.09, -.10, .44), (.09, -.085, .22), (.09, -.10, .02)), bl=((.09, .42, .50), (.09, .485, .24), (.09, .44, .02)), chest=(0, -.14, .53), rump=(0, .38, .54), neck=[(0, -.22, .60), (0, -.31, .74)], head=(0, -.355, .87), nose=(0, -.52, .80), tail=[(0, .49, .62), (0, .53, .63), (0, .56, .64)], r=(.17, .085, .10, .048, .03))
    def flesh(q):   # round ribs, shoulders and thighs that run softly into the legs
        x = abs(q.x); k = 1 + .22 * math.exp(-((q.y - .12) / .24) ** 2) * smooth(.36, .46, q.z) + .10 * math.exp(-((q.z - .40) / .10) ** 2) * (math.exp(-((q.y + .10) / .10) ** 2) + math.exp(-((q.y - .43) / .10) ** 2))
        return V((q.x * k, q.y, q.z - .030 * math.exp(-((q.y - .12) / .20) ** 2) * (1 - smooth(.38, .50, q.z)) * smooth(.33, .37, q.z)))

    def droop(at, big, colour=(.32, .24, .20)): return [("head", ear(at + (V((.052 * x, -.375, .900)) - at) * big, V((.085 * x, .012, -.075)) * big, .024 * big, colour, (.80, .58, .52))) for x in (1, -1)]
    R, C, *_ = beast(**goat, stride=.30, graze=(9, 66, 46, -44), wag=1.6); add("goat", "goat", .92, R, C, painted=True, round=True, hard=3.4, shape=flesh, extra=droop, light=(.80, 1.08, 1.0, .95), eye=((.062, -.405, .885), .022), head=1.18, eye_ring=(.30, .22, .18))
    R, C, *_ = beast(**goat, stride=.34, graze=(9, 66, 46, -44), wag=2.2); add("kid", "goat", .56, R, C, painted=True, round=True, hard=3.4, shape=flesh, extra=lambda at, big: droop(at, big, (.62, .44, .30)), eye=((.062, -.405, .885), .026), head=1.46, legs=1.12, short=.82, light=(.42, 1.0, .80, .58), crop=lambda c: c.z > .905 and c.y > -.385 and abs(c.x) < .075, eye_ring=(.30, .22, .18))
    R, C, mk, sw, bl = beast(fl=((.055, -.13, .40), (.055, -.125, .20), (.055, -.16, .02)), bl=((.06, .33, .42), (.06, .385, .17), (.06, .31, .02)), chest=(0, -.24, .43), rump=(0, .32, .44), neck=[(0, -.36, .52), (0, -.41, .54)], head=(0, -.45, .565), nose=(0, -.58, .54), tail=[(0, .46, .55), (0, .53, .65), (0, .555, .76), (0, .55, .87), (0, .56, .99)], r=(.14, .09, .11, .05, .04), stride=.26, graze=(14, 26, 20, -12), wag=1.0)

    def sit(f, mk=mk, bl=bl): look = keys(f, (0, 0), (.15, 0), (.24, 30), (.42, 30), (.55, -24), (.72, -24), (.84, 0), (1, 0)); q = 12 * sin(f) + 10 * sin(2 * f); return mk((-33, 0, 0), about=(0, .30, .22), move=(0, .02, -.085), neck_=((14, 0, look * .3), (8, 0, look * .2)), head_=(10 + 3 * sin(2 * f), look * .15, look * .5), tail_=mk.wave(f, 62, 1.3), feet={"fl": (.10, 0), "fr": (.10, 0), "bl": (-.10, 0), "br": (-.10, 0)}, blink=bl(f, .2, .48, .52, .9))

    def stretch(f, mk=mk): d = keys(f, (0, 0), (.25, 1), (.65, 1), (.9, 0), (1, 0)); return mk((17 * d, 0, 0), about=(0, .3, .42), move=(0, .03 * d, -.02 * d), neck_=((-14 * d, 0, 0), (-10 * d, 0, 0)), head_=(-6 * d, 0, 0), tail_=mk.wave(f, -14 * d, 1.0), feet={"fl": (-.15 * d, 0), "fr": (-.15 * d, 0)}, blink=.95 * d)
    C["sit"] = (75, sit); C["stretch"] = (45, stretch); idle, walk = C["idle"][1], C["walk"][1]

    def living(old, k):   # the same clip with the long tail alive
        return lambda f, mk=mk, R=R: tail_on(R, old(f), mk.wave(f, 0, k))
    C["idle"] = (60, living(idle, 1.2)); C["walk"] = (16, living(walk, .8))

    def ginger(c, q):
        if (q[0] > q[2] * 1.15 and q[0] > .6): return (.97, .62, .56)          # inside the ears
        if min(q) > .8 or (c.y < -.50 and c.z < .56) or (c.z < .33 and abs(c.x) < .05 and c.y < .30): return (1.0, .97, .92)
        return (.93, .57, .25)

    def tabby(c, q):   # stripes over the back, the tail and the brow
        if q[2] > .5: return q
        band = c.y * 6.2 if c.y < .46 else c.z * 7.0; on = smooth(.0, .7, math.sin(band * math.tau)) * (smooth(.44, .52, c.z) * smooth(-.34, -.26, c.y) if c.y < .46 else 1); on = max(on, smooth(-.44, -.48, c.y) * smooth(.63, .655, c.z) * (abs(math.sin(c.x * 95)) > .7)); return tuple(a + (b - a) * .95 * on for a, b in zip(q, (.76, .39, .13)))

    def face(at, big):
        g = lambda x, y, z: at + (V((x, y, z)) - at) * big; out = [("head", ball(g(0, -.598, .556), V((.0105, .007, .0075)) * big, (.93, .47, .47), 6, 4)), ("head", ball(g(0, -.588, .533), V((.012, .004, .0028)) * big, (.55, .28, .24), 6, 3))]
        for x in (1, -1):
            out.append(("head", ball(g(.013 * x, -.585, .541), V((.018, .014, .0125)) * big, (1.0, .97, .92), 7, 4)))
            for k in (-1, 0, 1):
                p = Piece(); a, b = g(.022 * x, -.592, .543 + .004 * k), g(.085 * x, -.575, .545 + .016 * k); u = V((0, 0, .0016)) * big; p.v = [tuple(a - u), tuple(b), tuple(a + u)]; p.f = [(0, 1, 2), (2, 1, 0)]; p.col = [[(.99, .98, .95)] * 3] * 2; p.uv = [[(0, 0)] * 3] * 2; out.append(("head", p))
        return out
    add("cat", "cat", .52, R, C, eye=((.0265, -.559, .590), .0205), head=1.50, legs=1.12, round=True, hard=4, paint=ginger, late=tabby, eye_out=.30, iris=(.62, .74, .30), flat=.55, extra=face, shape=lambda q: V((q.x * (1.10 if q.y < -.40 else 1.12), q.y, q.z)))
    R, C, *_ = beast(fl=((.10, -.12, .50), (.10, -.095, .26), (.10, -.13, .02)), bl=((.10, .48, .58), (.10, .565, .30), (.10, .46, .02)), chest=(0, -.16, .60), rump=(0, .46, .65), neck=[(0, -.27, .66), (0, -.36, .75)], head=(0, -.43, .86), nose=(0, -.62, .81), tail=[(0, .57, .77), (0, .62, .68), (0, .63, .60)], r=(.18, .085, .10, .05, .03), stride=.32, graze=(12, 58, 44, -42), wag=1.4); add("deer", "deer_spotted", 1.15, R, C, painted=True, eye=((.066, -.485, .885), .024), head=1.20, eye_ring=(.42, .28, .20))
    R, C, mk, sw, bl = beast(fl=((.075, -.60, .44), (.075, -.555, .21), (.075, -.645, .02)), bl=((.085, -.19, .42), (.08, -.10, .16), (.075, -.17, .02)), chest=(0, -.62, .47), rump=(0, -.17, .47), neck=[(0, -.69, .53), (0, -.73, .56)], head=(0, -.77, .59), nose=(0, -.88, .57), tail=[(0, -.06, .52), (0, .30, .52), (0, .86, .515)], r=(.13, .08, .12, .05, .045), stride=.26, graze=(12, 24, 16, 10), wag=1.1, tail_up=-28)

    def nibble(f, mk=mk, bl=bl):
        h = 6 * sin(8 * f); look = keys(f, (0, 0), (.30, 0), (.38, 28), (.58, 28), (.68, 0), (1, 0)); return mk((-46, 0, 0), about=(0, -.17, .30), move=(0, .03, -.14), neck_=((22, 0, look * .3), (16, 0, look * .2)), head_=(12 + .5 * h, 0, look * .4), tail_=((40, 0, 8 * sin(f)), (6, 0, 10 * sin(f))), feet={"bl": (-.13, 0), "br": (-.13, 0)}, arm={"fl": ((-6 + .6 * h, 0, -14), (-96 + h, 0, 0)), "fr": ((-12 + .6 * h, 0, 14), (-90 + h, 0, 0))}, blink=bl(f, .2, .5, .85))
    C["sit"] = (60, nibble); add("monkey", "monkey_walk", .62, R, C, painted=True, eye=((.036, -.862, .612), .0165), head=1.32, eye_ring=(.95, .80, .66), eye_out=.35, tint=(1.0, .86, .74))
    return A
