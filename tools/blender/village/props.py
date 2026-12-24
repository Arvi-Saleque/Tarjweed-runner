"""Bridges, dock, fences, playground, fair, boats and rocks (see kit.py)."""
import math, os
from kit import *
from buildings import bush, pot_plant, awning, goods, bananas, posts, lamp, crescent, jar, alpona

ALL = ["bridge_bamboo", "bridge_wood", "dock", "ghat", "fence", "gate", "swing_frame", "swing_seat", "slide", "seesaw", "ferris_stand", "ferris_wheel",
       "fair_tent", "stall", "stall_b", "stall_c", "pinwheel_pot", "pinwheel", "nouka", "sail_boat", "cave_hill", "rocks_a", "rocks_b", "haystack", "well", "track", "bunting", "jetty", "sanko", "market_boat", "moon_boat", "beach_umbrella", "fishing_macha", "bamboo_deck", "letter_gate", "letter_gate_water", "letter_gate_sky", "letter_badge", "star_coin", "road_bridge", "bump_hay", "bump_pots", "bump_basket", "bump_branch", "bump_puddle", "bump_log", "bump_float", "lift_net", "fish_trap", "fish_basket", "perch_post"]
BU = um("bamboo", 0.16)


def bam(m, p, q, r=0.05, tint=BAMBOO, n=8, **k):
    n = 5 if m.low else n
    m.pole(p, q, r, strip="bamboo", tint=tint, n=n, u_m=BU, **k)


def tie(m, p, r=0.075, tint=(0.62, 0.40, 0.22)):
    """Rope wound round a joint."""
    if not m.low: m.lathe((p[0], p[1], p[2] - 0.045), [(r, 0), (r * 1.08, 0.045), (r, 0.09)], 8, "white", tint)


def bridge_bamboo(low=False):
    """The arched bamboo bridge of the concept picture: along x, 6.4 m, deck 1.5 m wide."""
    m = Model("bridge_bamboo" + ("_low" if low else ""), low); L = 6.4; H = 0.95; hw = 0.78; n = 12 if low else 24; z = lambda x: H * (1 - (2 * x / L) ** 2) + 0.10
    for i in range(n):                                                     # split-bamboo deck
        x = -L / 2 + L * (i + 0.5) / n; a = math.atan2(z(x + 0.05) - z(x - 0.05), 0.1); m.box((x, 0, z(x)), (L / n * 0.94, hw * 2, 0.07), "bamboo", mul((0.98, 0.80, 0.50), 0.92 + 0.10 * ((i * 7) % 3) / 2), 0.0, along='y', tilt=(0, -a), u_m=BU * 0.8)
    k = 4 if low else 8
    for s in (-1, 1):
        xs = [-L / 2 + L * i / k for i in range(k + 1)]
        for x0, x1 in zip(xs, xs[1:]):
            bam(m, (x0, s * hw * 0.92, z(x0) - 0.09), (x1, s * hw * 0.92, z(x1) - 0.09), 0.075, mul(BAMBOO, 0.9)); bam(m, (x0, s * hw, z(x0) + 0.82), (x1, s * hw, z(x1) + 0.82), 0.060); bam(m, (x0, s * hw, z(x0) + 0.44), (x1, s * hw, z(x1) + 0.44), 0.040, mul(BAMBOO, 0.95))
        for i, x in enumerate(xs):
            big = i in (0, k); r = 0.095 if big else 0.055; bam(m, (x, s * hw, z(x) - (0.35 if not big else 0.55)), (x, s * hw, z(x) + (1.05 if big else 0.86)), r); tie(m, (x, s * hw, z(x) + 0.82), r + 0.03)
            if big: tie(m, (x, s * hw, z(x) + 0.44), r + 0.03)
        for x in (-1.45, 1.45): m.lathe((x, s * hw * 0.85, -1.35), [(0.20, 0), (0.17, 0.10), (0.16, 1.35 + z(x) - 0.12), (0.19, 1.35 + z(x) - 0.08)], 9, "wood", WOOD_D)
    for x in (-1.45, 1.45): bam(m, (x, -hw, -0.05), (x, hw, -0.05), 0.06, mul(BAMBOO, 0.85))
    return m


def bridge_wood():
    """A flat plank bridge (from the Quaternius small bridge, CC0), with our rails."""
    m = Model("bridge_wood"); m.piece(os.path.join(PP, "j4KsIuJYnq.glb"), {"": ("wood", WOOD)}, (0, 0, 0), (4.6, 1.7, 1.55), 0.0, 0.55); return m


def dock():
    """The pond-side landing: planks on posts with rope (Quaternius dock, CC0), a lantern and a mooring ring. Runs toward -y."""
    m = Model("dock"); m.piece(os.path.join(PP, "XndOrGa7rN.glb"), {"String": ("white", (0.90, 0.80, 0.58)), "LightWood": ("wood", mul(WOOD, 1.08)), "": ("wood", mul(WOOD, 0.92))}, (0, -1.6, -0.75), (1.9, 3.6, 1.70), 0.0, 0.62)
    bam(m, (0.82, -3.2, 0.2), (0.82, -3.2, 1.75), 0.045); m.pole((0.82, -3.2, 1.70), (0.48, -3.2, 1.70), 0.022, tint=WOOD_D, n=5); lamp(m, 0.50, -3.2, 1.70, 1.1); return m


def ghat():
    """Brick steps to the water between two seats: landing 0.55 high at the back, seven steps down toward -y (as the old ghat)."""
    m = Model("ghat"); top = 0.55; n = 7; sd = 0.5; sh = (top + 0.25) / n
    m.box((0, 0.9, top / 2), (4.2, 1.8, top), "brick", BRICK, 0.0, u_m=um("brick", top), skip="bottom"); m.box((0, 0.9, top + 0.02), (3.1, 1.86, 0.06), "stone", (0.90, 0.86, 0.80), 0.01, u_m=um("stone", 0.9))
    for i in range(n):
        z = top - sh * (i + 1); y = -sd * (i + 0.5); m.box((0, y, z - 0.11), (3.0, sd, 0.22), "brick", mul(BRICK, 1 - 0.05 * i), 0.0, u_m=um("brick", 0.44), skip="bottom"); m.box((0, y, z + 0.005), (3.04, sd + 0.05, 0.05), "stone", mix((0.92, 0.88, 0.80), (0.56, 0.66, 0.46), max(0, i - 3) / 4), 0.0, u_m=um("stone", 0.5))
    for s in (-1, 1):
        x = s * 1.8; m.box((x, 0.9, 0.52), (0.60, 1.8, 1.04), "brick", BRICK, 0.0, u_m=um("brick", 1.0), skip="bottom"); m.box((x, 0.9, 1.08), (0.72, 1.94, 0.10), "plaster", CREAM, 0.02)
        for k in range(4): z = 1.05 - 0.22 * (k + 1); y = -0.4375 - 0.875 * k; m.box((x, y, (z - 0.3) / 2), (0.52, 0.875, z + 0.3), "brick", mul(BRICK, 0.95), 0.0, u_m=um("brick", 0.8), skip="bottom"); m.box((x, y, z + 0.03), (0.62, 0.90, 0.07), "plaster", CREAM, 0.015)
        m.box((x, 1.60, 1.40), (0.46, 0.46, 0.56), "plaster", CREAM, 0.03); m.lathe((x, 1.60, 1.68), [(0.27, 0), (0.27, 0.06), (0.15, 0.08), (0.20, 0.20), (0.16, 0.33), (0, 0.42)], 10, "plaster", (0.36, 0.68, 0.52))
    return m


def fence():
    """One 2.4 m module of bamboo fence, posts at both ends: repeat every 2.4 m along x."""
    m = Model("fence")
    for i in range(7): x = -1.2 + 0.4 * i; big = i in (0, 6); bam(m, (x, 0, 0), (x, 0, 1.0 if big else 0.80 + 0.05 * (i % 2)), 0.055 if big else 0.034, mul(BAMBOO, 0.94 + 0.08 * (i % 2)), 7)
    for z in (0.30, 0.64): bam(m, (-1.24, -0.045, z), (1.24, -0.045, z), 0.034, mul(BAMBOO, 0.88), 6)
    for x in (-1.2, 1.2): tie(m, (x, 0, 0.64), 0.07); tie(m, (x, 0, 0.30), 0.07)
    return m


def gate():
    """The village gate: bamboo towers, a little thatched roof, bunting and a green pennant. Opening 2.9 m."""
    m = Model("gate"); w = 1.62
    for s in (-1, 1):
        for y in (-0.22, 0.22): bam(m, (s * w, y, 0), (s * w, y, 3.05), 0.085)
        for z in (0.55, 1.35, 2.15): bam(m, (s * w, -0.26, z), (s * w, 0.26, z), 0.045, mul(BAMBOO, 0.88), 6)
        bam(m, (s * w, 0, 2.05), (s * (w - 0.70), 0, 2.72), 0.045, n=6); m.lathe((s * w, 0, 0), [(0.40, 0), (0.36, 0.16), (0.26, 0.24), (0, 0.24)], 8, "stone", STONE); bush(m, s * (w + 0.42), -0.25, 0.16, 0.26, PINK if s > 0 else YELLOW)
    for z in (2.62, 2.90): bam(m, (-w - 0.35, 0, z), (w + 0.35, 0, z), 0.065)
    for i in range(6): x = -1.35 + 0.54 * i; bam(m, (x, 0, 2.62), (x, 0, 2.90), 0.03, mul(BAMBOO, 0.9), 5)
    m.gable(0, 0, 4.5, 1.25, 2.95, 3.55, "thatch", THATCH, 0.13, ridge=0.09, u_m=um("thatch", 0.8)); m.box((0, -0.10, 2.36), (1.9, 0.07, 0.42), "wood", (0.98, 0.86, 0.48), 0.02); m.box((0, -0.142, 2.36), (1.72, 0.012, 0.26), "border", GREEN, u_m=um("border", 0.26))
    flags(m, (-w, -0.30, 2.55), (w, -0.30, 2.55), 9, 0.34, 0.24); return m


def flags(m, a, b, n, sag, size=0.26, back=True):
    a, b = Vector(a), Vector(b); cols = [RED, YELLOW, GREEN_L, BLUE, (0.96, 0.56, 0.22)]; f = lambda t: a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t))); u = (b - a).normalized(); k = 6 if m.low else 10
    for i in range(k): m.pole(f(i / k), f((i + 1) / k), 0.010, strip="white", tint=(0.92, 0.86, 0.72), n=5, caps=False)
    for i in range(n):
        p = f((i + 0.5) / n); q = [p - u * size * 0.42, p + Vector((0, 0, -size)), p + u * size * 0.42]; c = cols[i % 5]; m.face(q, [(0, .5)] * 3, "white", c); m.face(q[::-1], [(0, .5)] * 3, "white", mul(c, 0.88))


def bunting():
    """Eight metres of flags between two bamboo poles, along y (Godot z), like the old one."""
    m = Model("bunting"); 
    for y in (0.0, 8.0): bam(m, (0, y, 0), (0, y, 3.9), 0.06); m.lathe((0, y, 3.88), [(0.06, 0), (0.09, 0.06), (0, 0.16)], 7, "white", GOLD)
    flags(m, (0, 0, 3.75), (0, 8, 3.75), 16, 0.75, 0.34); return m


# -- playground ---------------------------------------------------------

def swing_frame():
    m = Model("swing_frame")
    for s in (-1, 1):
        for y in (-0.62, 0.62): m.pole((s * 1.16, y, 0), (s * 1.0, 0, 2.38), 0.065, strip="white", tint=RED if s < 0 else BLUE, n=8)
        m.pole((s * 1.10, -0.38, 0.92), (s * 1.10, 0.38, 0.92), 0.04, strip="white", tint=YELLOW, n=6); m.lathe((s * 1.0, 0, 2.28), [(0.10, 0), (0.12, 0.10), (0.10, 0.20)], 8, "white", GOLD)
    m.pole((-1.22, 0, 2.38), (1.22, 0, 2.38), 0.07, strip="white", tint=YELLOW, n=8); return m


def swing_seat():
    """Hangs from its own origin (the top bar)."""
    m = Model("swing_seat")
    for x in (-0.34, 0.34): m.pole((x, 0, 0), (x, 0, -1.66), 0.018, strip="white", tint=(0.90, 0.82, 0.62), n=5, caps=False)
    m.box((0, 0, -1.68), (0.86, 0.34, 0.07), "wood", (0.96, 0.62, 0.30), 0.015); return m


def slide():
    """The slide comes down toward +x, like the old one."""
    m = Model("slide"); tx = -0.55; H = 1.62
    for x in (-1.12, tx): [m.pole((x, y, 0), (x, y, H + 0.72), 0.05, strip="white", tint=BLUE, n=8) for y in (-0.38, 0.38)]
    m.box(((tx - 1.12) / 2, 0, H), (0.72, 0.84, 0.08), "wood", YELLOW, 0.02); m.gable((tx - 1.12) / 2, 0, 0.95, 1.12, H + 0.72, H + 1.12, "tin", TIN_RED, 0.03, ridge=0.035, u_m=5.6)
    for s in (-1, 1): m.box(((tx - 1.12) / 2, s * 0.40, H + 0.28), (0.52, 0.04, 0.34), "wood", GREEN_L)
    n = 8; prof = [(tx + 1.75 * i / n, 0.16 + (H - 0.14) * (0.5 + 0.5 * math.cos(math.pi * min(1, (i / n) ** 0.9)))) for i in range(n + 1)]
    for (x0, z0), (x1, z1) in zip(prof, prof[1:]):
        q = [(x0, -0.32, z0), (x1, -0.32, z1), (x1, 0.32, z1), (x0, 0.32, z0)]; m.face(q, [(0, .5)] * 4, "white", RED, True); m.face([(a, b, c - 0.04) for a, b, c in q][::-1], [(0, .5)] * 4, "white", mul(RED, 0.75), True)
        for s in (-1, 1): m.box(((x0 + x1) / 2, s * 0.35, (z0 + z1) / 2 + 0.07), (math.hypot(x1 - x0, z1 - z0) * 1.03, 0.06, 0.20), "white", YELLOW, tilt=(0, -math.atan2(z1 - z0, x1 - x0)))
    for i in range(5): z = 0.24 + 0.30 * i; m.pole((-1.12 - 0.42 * (1 - z / H), -0.30, z), (-1.12 - 0.42 * (1 - z / H), 0.30, z), 0.03, strip="white", tint=YELLOW, n=6)
    for y in (-0.32, 0.32): m.pole((-1.56, y, 0), (-1.12, y, H), 0.04, strip="white", tint=BLUE, n=6)
    return m


def seesaw():
    m = Model("seesaw"); m.lathe((0, 0, 0), [(0.36, 0), (0.30, 0.12), (0.12, 0.42), (0.12, 0.46)], 8, "white", BLUE); m.box((0, 0, 0.54), (2.7, 0.28, 0.08), "wood", YELLOW, 0.02, tilt=(0, 0.16))
    for s in (-1, 1): x = s * 1.12; z = 0.54 - s * 0.18; m.box((x, 0, z + 0.07), (0.36, 0.34, 0.06), "wood", RED, 0.02, tilt=(0, 0.16)); m.pole((s * 0.86, 0, z + 0.03), (s * 0.86, 0, z + 0.42), 0.028, strip="white", tint=RED, n=6); m.pole((s * 0.86, -0.17, z + 0.40), (s * 0.86, 0.17, z + 0.40), 0.026, strip="white", tint=RED, n=6)
    return m


# -- the fair -----------------------------------------------------------
HUB = 7.2; R = 5.25                                                   # as PlaceMeshes: hub height, wheel size

def ferris_stand(low=False):
    m = Model("ferris_stand" + ("_low" if low else ""), low)
    for y in (-1.05, 1.05):
        for s in (-1, 1): m.pole((s * 3.0, y * 1.35, 0), (0, y, HUB), 0.27, 0.19, strip="white", tint=RED, n=8)
        m.pole((-1.75, y * 1.2, 3.0), (1.75, y * 1.2, 3.0), 0.12, strip="white", tint=YELLOW, n=6); m.lathe((0, y, HUB - 0.36), [(0, 0), (0.36, 0.02), (0.40, 0.36), (0.36, 0.70), (0, 0.72)], 10, "white", GOLD)
    m.pole((0, -1.2, HUB), (0, 1.2, HUB), 0.17, strip="white", tint=GREY, n=8); m.box((0, 0, 0.12), (7.2, 3.6, 0.24), "wood", WOOD, 0.04, along='y', u_m=2.5, skip="bottom"); m.box((0, -1.95, 0.08), (2.2, 0.5, 0.16), "wood", WOOD_D, 0.02); return m


def ferris_wheel(low=False):
    """Turns round y through its own origin (the hub). Eight painted cabins."""
    m = Model("ferris_wheel" + ("_low" if low else ""), low); n = 8; seg = 16 if low else 32; ys = (-0.62, 0.62)
    P = lambda t, r, y: Vector((math.sin(t) * r, y, math.cos(t) * r))
    for y in ys:
        for i in range(seg):
            t0, t1 = 2 * math.pi * i / seg, 2 * math.pi * (i + 1) / seg; m.pole(P(t0, R - .45, y), P(t1, R - .45, y), 0.10, strip="white", tint=YELLOW, n=6, caps=False)
            if not low: m.pole(P(t0, R - 1.75, y), P(t1, R - 1.75, y), 0.055, strip="white", tint=(0.98, 0.92, 0.80), n=5, caps=False)
        for i in range(n): t = 2 * math.pi * i / n; m.pole(P(t, 0.4, y), P(t, R - .4, y), 0.085, strip="white", tint=RED if i % 2 else YELLOW, n=6, caps=False)
        m.push((0, y, 0), 0, 1, math.pi / 2); m.lathe((0, 0, -0.14), [(0, 0), (0.86, 0), (0.95, 0.14), (0.86, 0.28), (0, 0.28)], 12, "white", RED); m.pop()
        for k in range(5):                                             # the star on the hub
            t = 2 * math.pi * k / 5; o = -0.16 if y < 0 else 0.16; q = [P(t, 0.62, y + o), P(t + .63, 0.27, y + o), Vector((0, y + o, 0)), P(t - .63, 0.27, y + o)]; m.face(q if y > 0 else q[::-1], [(0, .5)] * 4, "white", GOLD)
    cols = [RED, BLUE, YELLOW, GREEN_L, (0.96, 0.56, 0.22), PINK, (0.56, 0.42, 0.78), (0.30, 0.70, 0.80)]
    for i in range(n):
        t = 2 * math.pi * i / n; c = P(t, R - .45, 0); m.pole(c + Vector((0, -0.75, 0)), c + Vector((0, 0.75, 0)), 0.07, strip="white", tint=GREY, n=6)
        # cabins are drawn hanging for the upright pose; the wheel turns slowly and they turn with it
        k0 = len(m.f); o = c - Vector((0, 0, 0.25)); m.lathe(o - Vector((0, 0, 1.0)), [(0.30, 0), (0.55, 0.12), (0.62, 0.52), (0.64, 0.56), (0.56, 0.56), (0.50, 0.16), (0, 0.14)], 8, "white", [mul(cols[i], .85), cols[i], WHITE, WHITE, mul(cols[i], .8), mul(cols[i], .7)]); m.lathe(o - Vector((0, 0, 0.02)), [(0.70, -0.06), (0.60, 0.10), (0, 0.34)], 8, "white", [cols[i], WHITE])
        for a in range(4): an = math.pi / 4 + a * math.pi / 2; m.pole(o + Vector((math.cos(an) * .56, math.sin(an) * .56, -0.46)), o + Vector((math.cos(an) * .56, math.sin(an) * .56, -0.04)), 0.028, strip="white", tint=WHITE, n=5, caps=False)
        m.hang.update(range(k0, len(m.f)))
    return m


def fair_tent(low=False):
    """The striped big tent, open to the front, 4.6 m wide."""
    m = Model("fair_tent" + ("_low" if low else ""), low); n = 16; R0 = 2.35; zE, zT = 2.05, 3.95; P = lambda i, r, z: Vector((math.sin(2 * math.pi * i / n) * r, -math.cos(2 * math.pi * i / n) * r, z))
    for i in range(n):
        c = RED if i % 2 else WHITE; prof = [(R0 + 0.22, zE), (R0 * 0.62, zE + 0.62), (R0 * 0.26, zE + 1.28), (0.05, zT)]
        for (r0, z0), (r1, z1) in zip(prof, prof[1:]): q = [P(i, r0, z0), P(i + 1, r0, z0), P(i + 1, r1, z1), P(i, r1, z1)]; m.face(q, [(0, .5)] * 4, "white", c, True)
        q = [P(i, R0 + .22, zE), P(i + 1, R0 + .22, zE), P(i, 0.05, zT)]; m.face([p - Vector((0, 0, .04)) for p in q][::-1], [(0, .5)] * 3, "white", mul(c, 0.70))
        a, b = P(i, R0 + .23, zE), P(i + 1, R0 + .23, zE); mid = (a + b) / 2; d = Vector((0, 0, 1)); sc = [a, a - d * .22, a.lerp(b, .25) - d * .34, a.lerp(b, .75) - d * .34, b - d * .22, b]; m.face(sc, [(0, .5)] * 6, "white", GOLD if i % 2 else RED); m.face(sc[::-1], [(0, .5)] * 6, "white", mul(RED, .7))
        if i not in (n - 2, n - 1, 0, 1):
            q = [P(i, R0, 0), P(i + 1, R0, 0), P(i + 1, R0, zE), P(i, R0, zE)]; m.face(q, [(0, 0), (.1, 0), (.1, 1), (0, 1)], "plaster", mix(c, CREAM, 0.25)); m.face(q[::-1], [(0, 0), (.1, 0), (.1, 1), (0, 1)], "plaster", mul(mix(c, CREAM, 0.4), 0.72))
        if i % 2 == 0: m.pole(P(i, R0 + .02, 0), P(i, R0 + .02, zE + .05), 0.055, tint=WOOD, n=6)
    m.lathe((0, 0, 0.0), [(R0 - .05, 0.03), (0, 0.03)], 16, "white", (0.86, 0.66, 0.42)); m.lathe((0, 0, zT - .06), [(0.10, 0), (0.15, 0.10), (0.05, 0.20), (0.03, 0.75), (0, 0.76)], 8, "white", GOLD); q = [Vector((0.02, 0, zT + .68)), Vector((0.62, 0, zT + .54)), Vector((0.02, 0, zT + .38))]; m.face(q, [(0, .5)] * 3, "white", RED); m.face(q[::-1], [(0, .5)] * 3, "white", mul(RED, .9))
    m.box((0, 0.6, 0.45), (1.7, 0.6, 0.9), "wood", TIN_BLUE, 0.03, along='z'); m.box((0, 0.6, 0.94), (1.85, 0.75, 0.08), "wood", WOOD, 0.02); goods(m, [-0.6 + 0.3 * i for i in range(5)], 0.55, 0.98, 4); return m


def _stall(name, low, a, b, wood, wares):
    """A market stall: four posts, striped cloth, a counter with wares."""
    m = Model(name + ("_low" if low else ""), low)
    for x in (-1.42, 1.42):
        m.pole((x, -0.98, 0), (x, -0.98, 1.98), 0.055, tint=wood, n=7); m.pole((x, 0.86, 0), (x, 0.86, 2.00), 0.055, tint=wood, n=7); m.pole((x, -0.98, 0.42), (x, 0.86, 0.42), 0.035, tint=wood, n=5)
    m.box((0, 0.80, 0.80), (2.8, 0.05, 1.5), "wood", mul(wood, 0.92), 0.0, along='x')
    awning(m, 0, -1.25, 0.0, 3.3, 1.92, 2.45, a, b, 8, 0.22); m.push((0, 0, 0), math.pi); awning(m, 0, -1.05, 0.0, 3.3, 1.98, 2.45, a, b, 8, 0.16); m.pop()
    m.box((0, -0.42, 0.45), (2.6, 0.07, 0.72), "wood", mix(a, WHITE, 0.15), 0.0, along='z'); m.box((0, -0.40, 0.86), (2.8, 0.75, 0.07), "wood", WOOD, 0.015); m.box((0, -0.462, 0.52), (2.45, 0.012, 0.26), "border", mix(b, YELLOW, 0.5), u_m=um("border", .26)); wares(m); return m


def stall(low=False):
    def toys(m):
        goods(m, [-1.15 + 0.30 * i for i in range(5)], -0.42, 0.90, 11); cols = [RED, YELLOW, BLUE, GREEN_L]
        for i in range(4): m.lathe((0.42 + 0.24 * i, -0.45, 0.90), [(0, 0), (0.09, 0.05), (0.09, 0.12), (0, 0.18)], 8, "white", [cols[i], WHITE, cols[i]])
    return _stall("stall", low, RED, WHITE, WOOD, toys)


def stall_b(low=False):
    def fruit(m):
        for k, (x, c) in enumerate(((-1.0, YELLOW), (-0.40, (0.94, 0.42, 0.20)), (0.20, (0.55, 0.76, 0.28)), (0.80, RED))):
            m.lathe((x, -0.42, 0.90), [(0.18, 0), (0.25, 0.13), (0.20, 0.12)], 9, "thatch", (0.92, 0.72, 0.46)); [m.lathe((x + math.cos(i * 2.4) * .12 * (i > 0), -0.42 + math.sin(i * 2.4) * .12 * (i > 0), 0.98 + (.07 if i == 0 else 0)), [(0, 0), (0.07, 0.05), (0.065, 0.09), (0, 0.13)], 6, "white", c) for i in range(6)]
        bananas(m, 1.15, -0.95, 1.75)
    return _stall("stall_b", low, GREEN, WHITE, mul(WOOD, 0.9), fruit)


def stall_c(low=False):
    def pots(m):
        for i, x in enumerate((-1.0, -0.50, 0.0, 0.52, 1.02)): jar(m, x, -0.42, 0.90, 0.62 - 0.10 * (i % 2), [(0.80, 0.42, 0.28), (0.70, 0.36, 0.24), (0.88, 0.56, 0.36)][i % 3])
        jar(m, -1.05, -1.05, 0, 0.95); jar(m, 1.10, -1.0, 0, 0.8, (0.70, 0.36, 0.24))
    return _stall("stall_c", low, BLUE, YELLOW, WOOD, pots)


def pinwheel_pot():
    """The basket that holds the pinwheel's stick; the wheel itself turns (pinwheel), 1.35 m up."""
    m = Model("pinwheel_pot"); m.lathe((0, 0, 0), [(0.20, 0), (0.29, 0.34), (0.32, 0.38), (0.26, 0.38), (0, 0.32)], 10, "thatch", (0.92, 0.70, 0.42)); m.pole((0, 0.03, 0.3), (0, 0.03, 1.36), 0.025, strip="bamboo", tint=BAMBOO, n=6); m.pole((0.10, 0.02, 0.3), (0.22, 0.03, 0.98), 0.02, strip="bamboo", tint=BAMBOO, n=5); return m


def pinwheel():
    m = Model("pinwheel"); cols = [RED, YELLOW, BLUE, GREEN_L, (0.96, 0.52, 0.22), (0.62, 0.40, 0.78)]
    for i in range(6):
        t = 2 * math.pi * i / 6; P = lambda a, r, y: Vector((math.sin(a) * r, y, math.cos(a) * r)); q = [Vector((0, -0.05, 0)), P(t - 0.05, 0.44, 0.02), P(t + 0.62, 0.42, -0.09)]; c = cols[i]; m.face(q, [(0, .5)] * 3, "white", c); m.face(q[::-1], [(0, .5)] * 3, "white", mul(c, 0.78)); h = [Vector((0, -0.055, 0)), P(t + 0.62, 0.42, -0.09), P(t + 0.52, 0.20, -0.12)]; m.face(h, [(0, .5)] * 3, "white", mix(c, WHITE, .45)); m.face(h[::-1], [(0, .5)] * 3, "white", mix(c, WHITE, .3))
    m.push((0, -0.07, 0), 0, 1, math.pi / 2); m.lathe((0, 0, -0.02), [(0, 0), (0.05, 0.01), (0.05, 0.05), (0, 0.06)], 8, "white", GOLD); m.pop(); return m


# -- boats ---------------------------------------------------------------

def hull(m, L, w, h, tint, rim, rise=0.62, inside=WOOD):
    """A country boat's hull, bow along +x, both ends lifted."""
    n = 14; k = 5; xs = [-1 + 2 * i / n for i in range(n + 1)]; secs = []
    for t in xs:
        ww = w / 2 * (1 - abs(t) ** 2.6) ** 0.75 + 0.015; up = rise * abs(t) ** 3.0; sec = []
        for j in range(2 * k + 1): a = -math.pi / 2 + math.pi * j / (2 * k); sec.append(Vector((t * L / 2, math.sin(a) * ww, up + h * (1 - math.cos(a) ** 0.75) - h * 0.45)))
        secs.append(sec)
    for i in range(n):
        for j in range(2 * k):
            q = [secs[i][j], secs[i][j + 1], secs[i + 1][j + 1], secs[i + 1][j]]; uv = [(i / n * L / 2, j / 10), (i / n * L / 2, (j + 1) / 10), ((i + 1) / n * L / 2, (j + 1) / 10), ((i + 1) / n * L / 2, j / 10)]; c = q[0].copy(); nn = (q[1] - q[0]).cross(q[3] - q[0]); f = nn.z > 0 or (abs(nn.z) < 1e-6 and nn.y * q[0].y < 0)
            m.face(q[::-1] if f else q, uv[::-1] if f else uv, "darkwood", mul(tint, 0.8 + 0.04 * min(j, 2 * k - j)), True); s = Vector((0, 0, 0.03)); qi = [Vector((p.x, p.y * 0.90, p.z)) + s for p in q]; m.face(qi if f else qi[::-1], uv if f else uv[::-1], "wood", inside, True)
        for j in (0, 2 * k): m.pole(secs[i][j], secs[i + 1][j], 0.045, strip="white", tint=rim, n=6, caps=i in (0, n - 1))


def nouka(low=False):
    """The covered country boat (chhoi nouka): same length and direction as the old boat."""
    m = Model("nouka" + ("_low" if low else ""), low); L = 5.6; hull(m, L, 1.36, 0.52, (0.62, 0.38, 0.24), RED, 0.72)
    for x in (-1.75, 1.45, 2.0): m.box((x, 0, 0.10), (0.24, 0.98 if abs(x) < 1.9 else 0.70, 0.05), "wood", WOOD)
    m.box((-0.15, 0, 0.0), (2.6, 0.98, 0.04), "bamboo", BAMBOO, along='x', u_m=BU); n = 8; r = 0.62; x0, x1 = -1.20, 0.98     # the woven hood
    for i in range(n):
        a0, a1 = math.pi * i / n, math.pi * (i + 1) / n; P = lambda x, a, k=1.0: Vector((x, math.cos(a) * r * k, 0.10 + math.sin(a) * r * 1.22 * k)); q = [P(x0, a0), P(x0, a1), P(x1, a1), P(x1, a0)]; uv = [(0, i / n), (0, (i + 1) / n), (1.1, (i + 1) / n), (1.1, i / n)]
        m.face(q[::-1], uv[::-1], "thatch", (0.96, 0.82, 0.58), True); m.face([P(x0, a0, .95), P(x0, a1, .95), P(x1, a1, .95), P(x1, a0, .95)], uv, "thatch", (0.60, 0.46, 0.30), True)
        for x in (x0, (x0 + x1) / 2, x1): m.pole(P(x, a0, 1.02), P(x, a1, 1.02), 0.030, strip="bamboo", tint=BAMBOO_G, n=5, caps=False)
    m.pole((-2.35, 0.52, 0.55), (-1.0, 0.72, 0.02), 0.022, tint=WOOD, n=5); m.box((-0.92, 0.735, -0.02), (0.42, 0.03, 0.16), "wood", WOOD); return m


def sail_boat(low=False):
    """The red-sailed boat of the concept picture. Mast forward; bow +x, same size as the old one."""
    m = Model("sail_boat" + ("_low" if low else ""), low); hull(m, 5.4, 1.45, 0.60, (0.66, 0.40, 0.25), (0.94, 0.74, 0.40), 0.62); m.box((0, 0, 0.12), (3.2, 1.05, 0.05), "wood", WOOD, u_m=2); [m.box((x, 0, 0.24), (0.22, 1.05, 0.06), "wood", WOOD_D) for x in (-1.5, 1.3)]
    m.pole((0.45, 0, 0.0), (0.45, 0, 5.05), 0.075, 0.045, tint=WOOD, n=8); m.pole((0.45, 0, 0.98), (-2.15, 0, 0.92), 0.05, tint=WOOD, n=6); n = 5
    for i in range(n):                                                    # the sail bellies out
        for j in range(n):
            S = lambda a, b: Vector((0.38 - (1 - b) * a * 2.5 - 0.10 * b, -0.55 * math.sin(math.pi * a) * math.sin(math.pi * min(1, b * 0.92 + .08)) * (1 - b * .5), 1.06 + b * 3.75 - 0.10 * a)); q = [S(i / n, j / n), S((i + 1) / n, j / n), S((i + 1) / n, (j + 1) / n), S(i / n, (j + 1) / n)]; c = mix((0.84, 0.18, 0.16), (0.96, 0.34, 0.24), j / n)
            if j == n - 1: pass
            m.face(q[::-1], [(0, .5)] * 4, "white", c, True); m.face(q, [(0, .5)] * 4, "white", mul(c, 0.86), True)
    q = [Vector((0.45, 0, 5.02)), Vector((-0.25, 0, 4.90)), Vector((0.45, 0, 4.72))]; m.face(q, [(0, .5)] * 3, "white", YELLOW); m.face(q[::-1], [(0, .5)] * 3, "white", YELLOW); m.lathe((-1.05, 0.15, 0.15), [(0.19, 0), (0.23, 0.20), (0.19, 0.42), (0, 0.42)], 8, "wood", WOOD); return m


# -- land ------------------------------------------------------------------

def rock(m, x, y, z, r, seed, tint=(0.66, 0.65, 0.66), flat=0.75):
    """A faceted boulder with soft shoulders."""
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1 if m.low or r < 0.35 else 2, radius=1.0); rd = random.Random(seed); ax = [(Vector((rd.gauss(0, 1), rd.gauss(0, 1), rd.gauss(0, 1))).normalized(), rd.uniform(0.62, 0.92)) for _ in range(7)]
    for v in bm.verts:
        for d, k in ax:
            e = v.co.dot(d)
            if e > k: v.co -= d * (e - k)
        v.co = Vector((v.co.x * r * rd.uniform(1.08, 1.10), v.co.y * r, max(-0.30, v.co.z) * r * flat))
    bm.normal_update()
    for f in bm.faces:
        if f.normal.z < -0.8: continue
        t = mix(tint, (0.82, 0.80, 0.76), max(0, f.normal.z) * 0.55); t = mix(t, (0.46, 0.60, 0.32), 0.45 if f.normal.z > 0.86 and seed % 3 == 0 else 0); ps = [v.co for v in f.verts]; m.face([p + Vector((x, y, z)) for p in ps], [(p.x / 3 + p.y / 5, 0.5 + p.z / r * 0.35) for p in ps], "plaster", t, r > 0.5)
    bm.free()


def rocks_a():
    m = Model("rocks_a"); [rock(m, *a, i + 3) for i, a in enumerate(((0, 0, 0.16, 0.72), (0.86, -0.12, 0.08, 0.44), (-0.72, -0.30, 0.06, 0.36), (0.42, -0.62, 0.03, 0.22)))]; return m


def rocks_b():
    m = Model("rocks_b"); [rock(m, *a, i + 20) for i, a in enumerate(((0, 0, 0.12, 0.50), (0.62, 0.10, 0.06, 0.32), (-0.50, 0.22, 0.05, 0.26)))]; return m


def cave_hill():
    """The mystery cave on the island: boulders round a dark mouth, vines, a flag on top. Mouth to -y; about 5.4 m wide."""
    m = Model("cave_hill"); big = [(-1.75, 0.45, 0.5, 1.25), (1.80, 0.50, 0.5, 1.30), (0.0, 1.55, 0.75, 1.85), (-1.15, 0.55, 1.65, 1.05), (1.15, 0.60, 1.70, 1.08), (0.05, 0.60, 2.35, 1.12), (-2.55, -0.10, 0.20, 0.72), (2.60, -0.05, 0.22, 0.78), (0.0, 0.9, 1.4, 1.4)]
    for i, a in enumerate(big): rock(m, *a, 40 + i, (0.60, 0.58, 0.58), 0.95)
    n = 12; loop = arch(0, 1.35, 0, 1.62, 7); m.panel((0, -0.32, 0), (1, 0, 0), (0, 0, 1), loop[::-1], [], "white", (0.16, 0.10, 0.10), grad=((0.62, 0.34, 0.16), (0.10, 0.07, 0.09)))
    for i, (x, z) in enumerate(loop[::1]):
        if i % 2 == 0 or z > 0.9: rock(m, x * 1.16, -0.42, max(0.10, z * 1.04), 0.30 + 0.05 * (i % 3), 60 + i, (0.70, 0.67, 0.64), 0.95)
    rd = random.Random(9)
    for i in range(8): a = rd.uniform(-2.0, 2.0); bush(m, a, 0.05 + rd.uniform(-.25, .35), 2.75 - abs(a) * 0.72 + rd.uniform(-.2, .1), rd.uniform(0.26, 0.42), PINK if i % 3 == 0 else None, (0.34, 0.60, 0.24), i)
    m.pole((0.55, 0.75, 3.0), (0.55, 0.75, 5.0), 0.05, strip="bamboo", tint=BAMBOO, n=6, u_m=BU); q = [Vector((0.58, 0.75, 4.95)), Vector((1.62, 0.70, 4.70)), Vector((0.58, 0.75, 4.32))]; m.face(q[::-1], [(0, .5)] * 3, "white", RED); m.face(q, [(0, .5)] * 3, "white", mul(RED, 0.9)); return m


def haystack():
    m = Model("haystack"); m.lathe((0, 0, 0), [(0.92, 0.0), (1.02, 0.35), (1.0, 0.95), (0.80, 1.70), (0.46, 2.45), (0.14, 3.0), (0.05, 3.05)], 14, "thatch", [mul(THATCH, 0.85), THATCH, THATCH, mul(THATCH, 1.0), THATCH, THATCH], u_rep=1.0, blend=True); m.pole((0, 0, 2.7), (0, 0, 3.5), 0.05, tint=WOOD_D, n=6)
    for z, r in ((1.15, 0.99), (2.05, 0.66)): [m.pole((math.cos(a) * r, math.sin(a) * r, z), (math.cos(a + .449) * r, math.sin(a + .449) * r, z), 0.028, strip="white", tint=(0.72, 0.52, 0.28), n=5, caps=False) for a in (i * .4488 for i in range(14))]
    return m


def well():
    """The old brick well with a tin roof (Quaternius, CC0)."""
    m = Model("well"); m.piece(os.path.join(PP, "QlqncKYxXb.glb"), {"RoofTiles": ("tin", TIN_RED), "Stone": ("stone", STONE), "Bag": ("wood", WOOD_D), "": ("wood", WOOD)}, (0, 0, 0), 2.5, 0.0, 0.6); return m


def track():
    """Two metres of railway along x."""
    m = Model("track"); m.box((0, 0, 0.02), (2.0, 1.9, 0.06), "stone", (0.74, 0.70, 0.66), 0.0, u_m=um("stone", 0.9), along='x', skip="bottom")
    for i in range(4): m.box((-0.75 + 0.5 * i, 0, 0.085), (0.20, 1.6, 0.09), "wood", WOOD_D, 0.012, skip="bottom")
    for s in (-1, 1): m.box((0, s * 0.55, 0.17), (2.0, 0.09, 0.10), "white", (0.58, 0.60, 0.66), skip="bottom")
    return m


def jetty():
    """A long landing on posts, six metres out over the river (runs toward -y, deck 0.55 high)."""
    m = Model("jetty"); wd = {"String": ("white", (0.90, 0.80, 0.58)), "LightWood": ("wood", mul(WOOD, 1.08)), "": ("wood", mul(WOOD, 0.92))}
    for y in (-1.15, -4.45): m.piece(os.path.join(PP, "XndOrGa7rN.glb"), wd, (0, y, -0.40), (1.7, 3.4, 1.85), 0.0, 0.5)
    return m


def sanko():
    """The high one-pole bridge over the canal: WaterMeshes.sanko_height (keep in step: boats pass under it)."""
    m = Model("sanko"); H = 7.6; n = 18; f = lambda x: 0.35 + 4.3 * (1 - min(1, abs(x) / H) ** 2) - 0.1 * max(0, abs(x) - H); xs = [-H - 1.4 + (2 * H + 2.8) * i / n for i in range(n + 1)]
    for i, (a, b) in enumerate(zip(xs, xs[1:])):
        for y in (-0.13, 0.0, 0.13): bam(m, (a, y, f(a)), (b, y, f(b)), 0.065, mul(BAMBOO, 0.92 + 0.08 * (y == 0)), 6, caps=False)
        for y in (-0.36, 0.36): bam(m, (a, y, f(a) + 0.95), (b, y, f(b) + 0.95), 0.045, BAMBOO, 5, caps=False)
        if i % 2 == 0:
            for s in (-1, 1): bam(m, (a, s * 0.14, f(a) - 0.05), (a, s * 0.36, f(a) + 1.02), 0.038, mul(BAMBOO, 0.86), 5)
    for s in (-1, 1):
        for x in (5.0, 6.9):
            for e in (-1, 1): bam(m, (s * (x + 0.45 * e), 0.5 * e, -0.6), (s * x, -0.05 * e, f(x) + 0.25), 0.07, BAMBOO_G, 6)
            tie(m, (s * x, 0, f(x) - 0.05), 0.12)
    return m


def market_boat():
    """The floating market's boat: baskets of guava, 5 m along y."""
    m = Model("market_boat"); m.push((0, 0, 0.18), math.pi / 2); hull(m, 5.0, 1.30, 0.50, (0.56, 0.36, 0.24), (0.98, 0.76, 0.30), 0.42); m.box((0, 0, 0.02), (3.4, 0.95, 0.05), "wood", WOOD, u_m=2); fr = [(0.62, 0.80, 0.30), (0.96, 0.78, 0.26), (0.94, 0.46, 0.22)]
    for i, x in enumerate((-1.25, -0.45, 0.35, 1.15)):
        m.lathe((x, 0, 0.04), [(0.27, 0), (0.37, 0.26), (0.40, 0.30), (0.33, 0.29), (0, 0.27)], 10, "thatch", (0.94, 0.74, 0.46)); c = fr[i % 3]
        for k in range(7): a = k * 1.047; r = 0.20 * (k > 0); m.lathe((x + math.cos(a) * r, math.sin(a) * r, 0.30 + 0.09 * (k == 0)), [(0, 0), (0.105, 0.06), (0.10, 0.12), (0, 0.18)], 6, "white", [c, mul(c, 1.08), c])
    m.pop(); return m


def moon_boat():
    """The crescent fishing boat of Cox's Bazar, drawn up on the sand: painted eyes, flags, 7 m."""
    m = Model("moon_boat"); m.push((0, 0, .50)); hull(m, 7.0, 1.70, .72, (.24, .22, .24), (.98, .78, .24), 1.55, (.62, .42, .28))
    for x in (-1.3, -.2, .9): m.box((x, 0, .26), (.18, 1.30, .07), "wood", WOOD)
    for s in (-1, 1): m.lathe((2.45, s * .52, .44), [(0, -.02), (.13, 0), (.13, .02), (0, .03)], 8, "white", WHITE)
    m.pole((.4, 0, .1), (.4, 0, 2.6), .045, tint=WOOD, n=6); flags(m, (-3.3, 0, 1.75), (.4, 0, 2.55), 7, .12, .26); flags(m, (.4, 0, 2.55), (3.3, 0, 1.75), 7, .12, .26); m.pop()
    for x in (-1.4, 1.4): m.pole((x, -.75, .10), (x, .75, .10), .10, tint=WOOD_D, n=6)
    return m


def beach_umbrella():
    """A striped parasol over two loungers (the beach chairs of Cox's Bazar). They look to -y."""
    m = Model("beach_umbrella"); n = 10; R0 = 1.45; P = lambda i, r, z: Vector((math.sin(6.2832 * i / n) * r, -math.cos(6.2832 * i / n) * r, z)); m.pole((0, .1, 0), (0, .1, 2.45), .035, strip="white", tint=WHITE, n=6)
    for i in range(n):
        c = [RED, WHITE, YELLOW, WHITE, BLUE][i % 5]
        for (r0, z0), (r1, z1) in (((R0, 1.98), (.8, 2.32)), ((.8, 2.32), (.03, 2.50))): q = [P(i, r0, z0), P(i + 1, r0, z0), P(i + 1, r1, z1), P(i, r1, z1)]; m.face(q, [(0, .5)] * 4, "white", c, True); m.face(q[::-1], [(0, .5)] * 4, "white", mul(c, .72), True)
        a, b = P(i, R0, 1.98), P(i + 1, R0, 1.98); d = Vector((0, 0, .16)); m.face([a - d, b - d, b, a], [(0, .5)] * 4, "white", mul(c, .92)); m.face([a, b, b - d, a - d], [(0, .5)] * 4, "white", mul(c, .70))
    for s in (-1, 1):
        x = s * .72; m.box((x, -.45, .34), (.56, 1.25, .06), "wood", WOOD, along='y'); m.box((x, -.45, .40), (.50, 1.20, .07), "white", BLUE if s < 0 else RED, .02); m.box((x, .38, .66), (.50, .08, .78), "white", BLUE if s < 0 else RED, .02, tilt=(-.55, 0))
        for y in (-.95, .05): [m.pole((x + e * .24, y, 0), (x + e * .24, y, .34), .025, tint=WOOD_D, n=5) for e in (-1, 1)]
    return m


# =====================================================================
# Round the fishing pond
# =====================================================================

def fishing_macha():
    """A bamboo platform to fish from, half over the water, under a little thatched roof. Its front looks to -y."""
    m = Model("fishing_macha"); hw, hd, z = 1.15, 1.25, .62; n = 13
    for x in (-hw, hw):
        for y in (-hd, 0, hd): bam(m, (x, y, -1.2), (x, y, 2.35 if y else z), .062); tie(m, (x, y, z - .06), .092)
        bam(m, (x, -hd - .12, z - .08), (x, hd + .12, z - .08), .055, mul(BAMBOO, .9)); bam(m, (x, -hd - .15, 2.18), (x, hd + .15, 2.18), .045); bam(m, (x, -hd, z - .55), (x, hd, z - .15), .035, mul(BAMBOO, .85))
        bam(m, (x, -hd * .2, z + .62), (x, hd, z + .62), .038)
    for y in (-hd, hd): bam(m, (-hw - .1, y, 2.24), (hw + .1, y, 2.24), .045)
    for i in range(n): y = -hd - .10 + (2 * hd + .20) * (i + .5) / n; bam(m, (-hw - .14, y, z), (hw + .14, y, z), .085, mul((.98, .82, .52), .90 + .05 * ((i * 5) % 3)), 6)
    m.gable(0, 0, 2 * hw + .9, 2 * hd + .8, 2.18, 3.05, "thatch", THATCH, .10, .04, 4, .09)
    for k in range(5): y = hd + .25 + .26 * k; m.box((0, y, z - .10 - .10 * k), (.95, .15, .06), "bamboo", mul(BAMBOO, .95), 0, along='x', u_m=BU)   # a gangway to the bank
    for x in (-.42, .42): bam(m, (x, hd, z - .06), (x, hd + 1.5, z - .62), .045, mul(BAMBOO, .85))
    m.lathe((-.62, .70, z + .08), [(.16, 0), (.21, .10), (.19, .24), (.13, .30)], 9, "bamboo", (.86, .66, .38)); lamp(m, .95, -1.05, 2.12, 1.05); return m


def bamboo_deck():
    """A low deck of thick bamboos out into the water, its posts wound with rope. Along x 4.4 m, 2.9 m deep; its front looks to -y."""
    m = Model("bamboo_deck"); hw, hd, z = 2.2, 1.45, .52; n = 15
    for x in (-hw + .15, 0, hd * 0 + hw - .15):
        for y in (-hd + .05, hd - .05):
            top = z + (.62 if y < 0 or x != 0 else .30); m.pole((x, y, -1.4), (x, y, top), .150, strip="bamboo", tint=mul(BAMBOO, .96), n=10, u_m=BU); m.lathe((x, y, top - .02), [(.150, 0), (.166, .025), (.150, .055), (.02, .060)], 10, "bamboo", mul((.98, .84, .56), .98))
            for k in range(4): m.lathe((x, y, z - .06 + .062 * k), [(.158, 0), (.186, .030), (.158, .060)], 10, "white", mul((.80, .62, .38), 1.0 if k % 2 else .90))   # rope
        bam(m, (x, -hd - .10, z - .22), (x, hd + .10, z - .22), .095, mul(BAMBOO, .82), 8); bam(m, (x, -hd, z - .95), (x, hd, z - .35), .055, mul(BAMBOO, .78), 7)
    for y in (-hd - .02, hd + .02): bam(m, (-hw - .10, y, z - .12), (hw + .10, y, z - .12), .085, mul(BAMBOO, .86), 8)
    for i in range(n):
        y = -hd - .02 + (2 * hd + .04) * (i + .5) / n; bam(m, (-hw - .22 - .05 * (i % 3), y, z), (hw + .20 + .06 * ((i * 2) % 3), y, z), .098, mul((1.0, .85, .54), .90 + .05 * ((i * 5) % 3)), 8)
    for x in (-1.1, 1.1):
        for i in range(0, n, 2): y = -hd - .02 + (2 * hd + .04) * (i + .5) / n; m.lathe((x, y, z - .03), [(.106, 0), (.114, .06), (.106, .12)], 6, "white", (.78, .60, .36))
    return m


# -- the letter gates of the run (one lane each: 2 m, 1.7 m free between the posts) --
ROPE = (.88, .70, .42)


def _arch(m, x, z0, rise, strip, tint, r, k, y=0.0):
    """A round bow from post to post."""
    f = lambda i: (x * -math.cos(math.pi * i / k), y, z0 + rise * math.sin(math.pi * i / k))
    for i in range(k): m.pole(f(i), f(i + 1), r, strip=strip, tint=mul(tint, .94 + .06 * (i % 2)), n=8, u_m=1.0, caps=i in (0, k - 1))


def _coil(m, x, z, r, n=3):
    if m.low: m.lathe((x, 0, z), [(r + .02, 0), (r + .028, .09), (r + .02, .18)], 8, "white", ROPE); return
    for i in range(n): m.lathe((x, 0, z + .052 * i), [(r, 0), (r + .030, .026), (r, .052)], 9, "white", mul(ROPE, 1.0 if i % 2 else .90))


def _gate(m, strip, tint, r, foot, top=3.02):
    x = .90; k = 7 if m.low else 12
    for s in (-1, 1):
        m.pole((s * x, 0, foot), (s * x, 0, top + .16), r, r * .94, strip=strip, tint=tint, n=10, u_m=1.4, segs=6); m.lathe((s * x, 0, top + .14), [(r, 0), (r + .025, .03), (r + .01, .08), (0, .12)], 9, strip, mul(tint, .92))
        _coil(m, s * x, top - .20, r); _coil(m, s * x, .46, r)
        if foot > -.5: m.lathe((s * x, 0, -.04), [(r + .085, 0), (r + .095, .16), (r + .05, .23), (r, .235)], 9, "stone", STONE)
    _arch(m, x, top - .06, .62, strip, tint, r * .82, k); _arch(m, x * .86, top - .10, .46, strip, mul(tint, .90), r * .62, k)
    for i in ([2, 5] if m.low else [2, 4, 8, 10]):
        a = math.pi * i / k; m.pole((x * .84 * -math.cos(a), 0, top - .10 + .44 * math.sin(a)), (x * -math.cos(a), 0, top - .06 + .62 * math.sin(a)), .042, strip="white", tint=ROPE, n=6)


def letter_gate(low=False):
    """A wooden gate over one lane of the road: two posts on stone feet, a double bow, rope."""
    m = Model("letter_gate" + ("_low" if low else ""), low); _gate(m, "wood", (.96, .63, .36), .096, -.10); return m


def letter_gate_water(low=False):
    """The same gate of thick bamboo, standing in the water."""
    m = Model("letter_gate_water" + ("_low" if low else ""), low); _gate(m, "bamboo", mul(BAMBOO, .98), .098, -1.10); return m


def letter_gate_sky(low=False):
    """The bow alone, carried by two striped balloons: the plane flies under it."""
    m = Model("letter_gate_sky" + ("_low" if low else ""), low); k = 7 if low else 12; x = .90; top = 3.02
    _arch(m, x, top - .06, .62, "bamboo", BAMBOO, .062, k); _arch(m, x * .86, top - .10, .46, "bamboo", mul(BAMBOO, .90), .048, k); n = 8 if low else 14
    for s, c in ((-1, (.93, .30, .26)), (1, (.98, .74, .22))):
        _coil(m, s * x, top - .22, .05); m.pole((s * x, 0, top - .30), (s * x, 0, top + .30), .055, strip="bamboo", tint=BAMBOO, n=8); m.pole((s * x, 0, top + .28), (s * x * .98, 0, top + .86), .012, strip="white", tint=ROPE, n=5, caps=False)
        prof = [(0, 0), (.07, .03), (.20, .18), (.36, .42), (.43, .66), (.41, .88), (.28, 1.08), (.10, 1.17), (0, 1.18)]
        for i in range(n):                                                 # gores in two colours
            for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
                f = lambda j, r: (s * x * .98 + r * math.cos(2 * math.pi * j / n), r * math.sin(2 * math.pi * j / n)); q = [(*f(i, r0), top + .84 + z0), (*f(i + 1, r0), top + .84 + z0), (*f(i + 1, r1), top + .84 + z1), (*f(i, r1), top + .84 + z1)]
                if r0 == 0: q = [q[0]] + q[2:]
                elif r1 == 0: q = q[:3]
                m.face(q, [(0, .5)] * len(q), "white", c if i % 2 else (.99, .95, .86), True)
        for j, t in enumerate((RED, YELLOW, GREEN_L)): m.face([(s * x, .0, top - .34 - .16 * j), (s * x + .20 * s, .0, top - .40 - .16 * j), (s * x, .0, top - .48 - .16 * j)][::s], [(0, .5)] * 3, "white", t); m.face([(s * x, .0, top - .34 - .16 * j), (s * x + .20 * s, .0, top - .40 - .16 * j), (s * x, .0, top - .48 - .16 * j)][::-s], [(0, .5)] * 3, "white", t)
        m.pole((s * x, 0, top - .28), (s * x, 0, top - .84), .012, strip="white", tint=ROPE, n=5)
    return m


def letter_badge(low=False):
    """The cream medallion with its golden rim, .58 m from middle to edge, on two ropes; it looks to -y."""
    m = Model("letter_badge" + ("_low" if low else ""), low); n = 18 if low else 36; gold = (1.0, .76, .24)
    m.push((0, 0, 0), rx=math.pi / 2)
    m.lathe((0, 0, -.045), [(0, 0), (.50, .0), (.575, .015), (.585, .045), (.575, .085), (.545, .105), (.515, .098), (.500, .075)], n, "white", gold); m.lathe((0, 0, .024), [(.505, 0), (.49, .012), (0, .016)], n, "white", (1.0, .97, .88)); m.pop()
    for s in (-1, 1): m.pole((s * .24, 0, .52), (s * .24, 0, .98), .020, strip="white", tint=ROPE, n=6, caps=False); m.lathe((s * .24, 0, .50), [(.05, 0), (.055, .04), (.03, .08)], 7, "white", gold)
    return m


# -- soft bumps on the run's path: low (under .56 m), one lane wide ------
def _ring(m, x, y, z, r, tube, tint, n=14, squash=1.0): [m.pole((x + r * math.cos(2 * math.pi * i / n), y + r * squash * math.sin(2 * math.pi * i / n), z), (x + r * math.cos(2 * math.pi * (i + 1) / n), y + r * squash * math.sin(2 * math.pi * (i + 1) / n), z), tube, strip="bamboo", tint=tint, n=5, caps=False) for i in range(n)]


def bump_hay():
    """Three round bundles of straw, tied with rope, one lying on the others."""
    m = Model("bump_hay")
    for y, z, r, k in ((-.20, .19, .20, 0), (.21, .19, .19, 1), (.0, .40, .15, 2)):
        f = lambda t, r=r, y=y, z=z: ((-.66 + 1.32 * t), y, z)
        for i, (a, b, ra, rb) in enumerate(((0, .10, r * 1.18, r * .98), (.10, .28, r * .98, r * .90), (.28, .5, r * .90, r), (.5, .72, r, r * .90), (.72, .90, r * .90, r * .98), (.90, 1, r * .98, r * 1.18))): m.pole(f(a), f(b), ra, rb, strip="thatch", tint=mul((1.0, .90, .58), .92 + .05 * ((i + k) % 3)), n=11, u_m=.7, caps=i in (0, 5))
        for t in (.28, .72): m.pole(f(t - .025), f(t + .025), r * .965, strip="white", tint=(.70, .46, .24), n=11, caps=False)
    for i in range(9): t = i * 1.9; m.pole((math.cos(t) * .5, math.sin(t) * .22, .02), (math.cos(t) * .62 + .14 * math.sin(i), math.sin(t) * .46, .04), .012, strip="thatch", tint=(1, .90, .56), n=4)
    return m


def bump_pots():
    """Two painted water pots (kolshi), a small one before them."""
    m = Model("bump_pots"); red = (.88, .46, .28)
    for x, y, s, c in ((-.36, .04, .92, red), (.34, .10, .86, mul(red, .90)), (.02, -.26, .56, (.94, .56, .34))):
        m.lathe((x, y, 0), [(.13 * s, 0), (.25 * s, .08 * s), (.305 * s, .21 * s), (.27 * s, .35 * s), (.14 * s, .45 * s), (.115 * s, .50 * s), (.18 * s, .565 * s), (.15 * s, .575 * s), (.09 * s, .50 * s), (0, .49 * s)], 16, "plaster", [mul(c, .72), mul(c, .92), c, mul(c, 1.04), c, mul(c, .86), mul(c, 1.10), mul(c, .8), mul(c, .4), mul(c, .3)])
        for i in range(12): t = 6.2832 * i / 12; m.lathe((x + math.cos(t) * .300 * s, y + math.sin(t) * .300 * s, .225 * s), [(0, -.022), (.020, 0), (0, .022)], 5, "white", (.98, .93, .80))
        _ring(m, x, y, .285 * s, .296 * s, .010, (1.0, .95, .82), 14); _ring(m, x, y, .165 * s, .296 * s, .010, (1.0, .95, .82), 14)
    return m


def bump_basket():
    """An upturned bamboo basket (dala), its bands woven one over the other."""
    m = Model("bump_basket"); prof = [(.62, 0), (.63, .05), (.59, .16), (.55, .28), (.49, .38), (.36, .45), (.16, .485), (0, .49)]
    m.lathe((0, 0, 0), prof, 20, "bamboo", [(.72, .50, .26), (.92, .70, .38), (.98, .78, .46), (.90, .68, .36), (.98, .78, .46), (.90, .68, .36), (.96, .76, .44), (.90, .68, .36)], ribs=.14)
    for z, r in ((.03, .635), (.165, .595), (.285, .552), (.385, .490)): _ring(m, 0, 0, z, r, .020, (.70, .46, .22), 18)
    for i in range(6): t = 6.2832 * i / 6; m.pole((math.cos(t) * .63, math.sin(t) * .63, .02), (math.cos(t) * .38, math.sin(t) * .38, .45), .016, strip="bamboo", tint=(.80, .56, .28), n=5)
    return m


def _spray(m, p, d, size, c):
    """A few leaves at the end of a twig."""
    p = Vector(p); d = Vector(d).normalized(); side = d.cross(Vector((0, 0, 1))).normalized()
    for k in range(5):
        a = -1.1 + .55 * k; w = (d * math.cos(a) + side * math.sin(a) + Vector((0, 0, .32 - .10 * abs(k - 2)))).normalized(); q = w.cross(Vector((0, 0, 1))).normalized(); tip = p + w * size; mid = p + w * size * .5 + Vector((0, 0, size * .10))
        col = mul(c, .86 + .10 * (k % 3)); f = [p, mid + q * size * .20, tip, mid - q * size * .20]; m.face(f, [(0, .5)] * 4, "white", [mul(col, .7), col, mul(col, 1.15), col], True); m.face(f[::-1], [(0, .5)] * 4, "white", [mul(col, .7), col, mul(col, 1.15), col], True)


def bump_branch():
    """A branch the storm has broken off, with its leaves."""
    m = Model("bump_branch"); bark = (.62, .42, .26); P = [(-.78, .10, .10), (-.36, .02, .17), (.05, -.05, .20), (.46, .02, .17), (.80, .12, .12)]
    for i in range(4): m.pole(P[i], P[i + 1], .115 - .018 * i, .115 - .018 * (i + 1), strip="wood", tint=mul(bark, 1 + .06 * (i % 2)), n=9, u_m=.8, caps=i in (0, 3))
    m.lathe((-.785, .10, .10), [(0, -.005), (.09, 0), (0, .01)], 9, "white", (.92, .74, .50))
    for a, b in (((-.30, .02, .20), (-.46, -.30, .40)), ((.10, -.05, .24), (.26, .28, .46)), ((.40, .02, .20), (.58, -.26, .40)), ((-.05, -.04, .22), (-.12, .30, .42)), ((.62, .06, .16), (.94, .30, .30)), ((-.55, .06, .16), (-.72, .32, .34))):
        m.pole(a, b, .030, .014, strip="wood", tint=bark, n=6); d = Vector(b) - Vector(a); _spray(m, b, d, .34, (.36, .66, .24)); _spray(m, Vector(a).lerp(Vector(b), .55), d + Vector((.2, .1, 0)), .26, (.46, .74, .28))
    return m


def bump_puddle():
    """Muddy rain water in a hollow of the road."""
    m = Model("bump_puddle"); n = 18; P = lambda i, r, z: ((r * (1 + .07 * math.sin(3 * i * 6.2832 / n + 1) + .04 * math.sin(5 * i * 6.2832 / n)) * math.cos(6.2832 * i / n)), r * .72 * (1 + .06 * math.cos(2 * i * 6.2832 / n)) * math.sin(6.2832 * i / n), z)
    R = [(.92, .004, (.60, .42, .26)), (.80, .060, (.50, .33, .19)), (.70, .035, (.40, .26, .15)), (.66, .030, (.42, .50, .52)), (.40, .032, (.56, .70, .76)), (0, .034, (.70, .84, .90))]
    for (r0, z0, c0), (r1, z1, c1) in zip(R, R[1:]):
        for i in range(n): q = [P(i, r0, z0), P(i + 1, r0, z0), P(i + 1, r1, z1), P(i, r1, z1)]; c = [c0, c0, c1, c1]; m.face(q[:3] if r1 == 0 else q, [(0, .5)] * (3 if r1 == 0 else 4), "white", c[:3] if r1 == 0 else c, True)
    for i in range(7): t = i * 1.7; m.lathe((math.cos(t) * .84, math.sin(t) * .62, .0), [(.07, 0), (.06, .04), (0, .06)], 6, "plaster", (.62, .46, .32))
    return m


def bump_log():
    """A floating trunk with a broken branch, moss and two leaves."""
    m = Model("bump_log"); bark = (.66, .46, .30)
    for i, (a, b) in enumerate(((-.82, -.28), (-.28, .28), (.28, .82))): m.pole((a, .02 * i, .05), (b, .02 * (i + 1), .05), .205 - .010 * i, .205 - .010 * (i + 1), strip="wood", tint=mul(bark, 1 + .05 * (i % 2)), n=11, u_m=.9, caps=i != 1)
    for x, s in ((-.825, -1), (.825, 1)): m.push((x, .02 if s < 0 else .06, .05), ry=s * math.pi / 2); m.lathe((0, 0, 0), [(.175, 0), (.120, .006), (.06, .010), (0, .012)], 11, "white", [(.72, .52, .32), (.94, .76, .52), (.80, .60, .38), (.96, .80, .56)]); m.pop()
    m.pole((.32, .0, .18), (.44, -.10, .46), .062, .042, strip="wood", tint=bark, n=7); _spray(m, (.44, -.10, .46), (.3, -.3, .3), .22, (.42, .72, .28))
    for x, y, r in ((-.42, .0, .17), (-.12, .05, .13), (.60, .03, .12)): m.lathe((x, y, .17), [(r, 0), (r * .86, .055), (r * .4, .085), (0, .09)], 8, "white", [(.30, .52, .20), (.42, .66, .26), (.52, .76, .32), (.56, .80, .36)])
    return m


def bump_float():
    """An empty bamboo basket afloat, mouth up."""
    m = Model("bump_float"); m.lathe((0, 0, -.10), [(.0, 0), (.34, .0), (.46, .12), (.55, .30), (.58, .38), (.52, .37), (.44, .16), (.32, .05), (0, .05)], 18, "bamboo", [(.70, .48, .24), (.80, .58, .30), (.94, .72, .40), (.98, .78, .46), (.80, .56, .28), (.80, .58, .32), (.66, .46, .24), (.56, .38, .20), (.52, .36, .18)], ribs=.12)
    for z, r in ((.03, .475), (.14, .520), (.27, .585)): _ring(m, 0, 0, z, r, .020, (.70, .46, .22), 18)
    return m


def road_bridge(low=False):
    """The road over a little canal: a floor of thick bamboos across the whole road (8.6 m), rails with rope on both sides. The road runs along y."""
    m = Model("road_bridge" + ("_low" if low else ""), low); hw, hl = 4.3, 2.75; n = 14 if low else 24
    for i in range(n): y = -hl + 2 * hl * (i + .5) / n; r = hl / n * 1.02; bam(m, (-hw - .05 * (i % 3), y, .045 - r), (hw + .06 * ((i * 2) % 3), y, .045 - r), r, mul((1.0, .85, .54), .88 + .06 * ((i * 5) % 3)), 6)
    if low: m.box((0, 0, .0), (hw * 2, hl * 2, .05), "bamboo", mul((1.0, .85, .54), .80), 0.0, u_m=BU)   # no road shows between the fewer bamboos
    for s in (-1, 1):
        x = s * (hw - .08); ys = (-hl - .15, -hl / 3, hl / 3, hl + .15)
        for y in ys: bam(m, (x, y, -.5), (x, y, 1.02), .075, mul(BAMBOO, .96), 8); m.lathe((x, y, 1.0), [(.075, 0), (.095, .03), (.085, .08), (0, .11)], 8, "bamboo", BAMBOO); _coil(m, x, .80, .072) if False else tie(m, (x, y, .86), .10, ROPE); tie(m, (x, y, .46), .10, ROPE)
        for z in (.46, .86): bam(m, (x, -hl - .45, z), (x, hl + .45, z), .055, mul(BAMBOO, .90), 7)
        for a, b in zip(ys, ys[1:]): bam(m, (x, a, .10), (x, b, .84), .035, mul(BAMBOO, .84), 5)
    return m


def star_coin():
    """A thick golden coin with a star on both sides, .29 m from middle to edge; it stands on edge."""
    m = Model("star_coin"); m.push((0, 0, 0), rx=math.pi / 2); gold = (1.0, .78, .20); n = 20
    m.lathe((0, 0, -.045), [(0, .012), (.215, .012), (.225, .0), (.275, .0), (.290, .018), (.290, .072), (.275, .090), (.225, .090), (.215, .078), (0, .078)], n, "white", [mul(gold, .88), mul(gold, .80), (1.0, .86, .34), gold, mul(gold, .90), gold, (1.0, .86, .34), mul(gold, .80), mul(gold, .88)])
    for s in (-1, 1):
        P = [((.165 if i % 2 == 0 else .072) * math.sin(math.pi * i / 5), (.165 if i % 2 == 0 else .072) * math.cos(math.pi * i / 5)) for i in range(10)]
        for i in range(10):
            a, b = P[i], P[(i + 1) % 10]; q = [(0, 0, s * .058), (a[0], a[1], s * .034), (b[0], b[1], s * .034)]; m.face(q if s < 0 else q[::-1], [(0, .5)] * 3, "white", (1.0, .95, .62) if i % 2 else (1.0, .90, .48))
    m.pop(); return m


def lift_net():
    """The lift net of the rivers (bhesal): two long bamboos swing a net over the water, a man's weight lifts it. It reaches out to -y."""
    m = Model("lift_net"); foot = (0, .3, .25)
    for s in (-1, 1): bam(m, (0, .5, .15), (s * 2.0, -4.3, 2.05), .055); bam(m, (s * .85, .9, -.2), (0, .1, 1.75), .060); bam(m, (s * .55, 1.9, -.1), (0, .1, 1.70), .045)
    bam(m, (0, 2.3, 1.0), (0, -.2, 1.62), .05); tie(m, (0, .1, 1.68), .11); bam(m, (-2.0, -4.3, 2.05), (2.0, -4.3, 2.05), .040); bam(m, (-1.05, -2.0, 1.12), (1.05, -2.0, 1.12), .040)
    line = (.93, .95, .90); g = 8; P = lambda u, v: ((-1 + 2 * u) * (1.00 + .95 * v), -1.95 - 2.30 * v, 1.12 + .93 * v - 1.55 * math.sin(math.pi * u) ** .8 * math.sin(math.pi * v) ** .8)
    for i in range(g + 1):
        for j in range(g):
            for a, b in ((P(i / g, j / g), P(i / g, (j + 1) / g)), (P(j / g, i / g), P((j + 1) / g, i / g))): m.pole(a, b, .011, strip="white", tint=line, n=3, caps=False)
    return m


def fish_trap():
    """A polo: the bell of split bamboo that is set over a fish in shallow water."""
    m = Model("fish_trap"); ring = lambda z, r, w=.022: m.lathe((0, 0, z), [(r + w, 0), (r + w, .035), (r - w, .035), (r - w, 0)], 14, "bamboo", (.72, .50, .26)); prof = [(.46, 0), (.45, .14), (.40, .32), (.29, .50), (.17, .62), (.13, .74)]
    for i in range(18):
        t = 2 * math.pi * i / 18; q = [(math.cos(t) * r, math.sin(t) * r, z) for r, z in prof]
        for a, b in zip(q, q[1:]): m.pole(a, b, .014, strip="bamboo", tint=mul(BAMBOO, .92 + .08 * (i % 2)), n=4, caps=False, u_m=BU)
    for z, r in ((0, .46), (.16, .445), (.34, .39), (.50, .29), (.70, .14)): ring(z, r)
    return m


def fish_basket():
    """A khalui, the round-bellied basket for the catch, two silver tails looking out."""
    m = Model("fish_basket"); m.lathe((0, 0, 0), [(.20, 0), (.30, .10), (.33, .24), (.27, .38), (.19, .47), (.22, .54), (.17, .54), (.0, .44)], 14, "bamboo", [(.80, .58, .32), (.88, .66, .38), (.80, .58, .32), (.90, .68, .40), (.74, .52, .28), (.66, .44, .24), (.40, .28, .18), (.30, .22, .16)], u_rep=3)
    for a, b in (((-.21, 0, .50), (0, 0, .82)), ((0, 0, .82), (.21, 0, .50))): m.pole(a, b, .018, strip="white", tint=(.62, .40, .22), n=5)
    for x, r in ((-.05, .4), (.07, -.5)):
        m.push((x, .02, .50), r)
        for s in (-1, 1): m.face([(0, .008, 0), (s * .13, .008, .19), (s * .03, .008, .12)][::s], [(0, .5)] * 3, "white", (.72, .84, .90)); m.face([(0, -.008, 0), (s * .13, -.008, .19), (s * .03, -.008, .12)][::-s], [(0, .5)] * 3, "white", (.80, .90, .94))
        m.pop()
    return m


def perch_post():
    """Doel's own seat: a thick bamboo with a short bar tied across it, 1.28 high."""
    m = Model("perch_post"); bam(m, (0, 0, -.5), (0, 0, 1.18), .085, n=10); m.lathe((0, 0, 1.14), [(.10, 0), (.115, .03), (.10, .07), (0, .08)], 10, "bamboo", mul(BAMBOO, .85)); bam(m, (-.42, 0, 1.20), (.42, 0, 1.20), .050, mul(BAMBOO, 1.0)); tie(m, (0, 0, 1.13), .115, (.76, .28, .22)); tie(m, (0, 0, .62), .098); bam(m, (.02, 0, .30), (.30, .10, -.20), .035, mul(BAMBOO, .8)); return m
