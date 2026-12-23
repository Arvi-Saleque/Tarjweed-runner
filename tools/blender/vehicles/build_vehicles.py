"""The vehicles of the learning adventure, made from downloaded models.

  blender -b --factory-startup -P tools/blender/vehicles/build_vehicles.py -- jeep bicycle dingi small

Sources (Poly by Google, CC BY 3.0, from poly.pizza): see
docs/visual-overhaul/vehicles/README.md.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils.bvhtree import BVHTree
from shop import *
from parts import load, Part

UP = Vector((0, 0, 1))


# =============================================================================
# wheels
# =============================================================================

def tyre(m, c, R, w, side=1, spokes=True, tread=16):
    """A real car tyre (Poly by Google, "Tire") with a tread of our own. side: which way the rim looks."""
    c = Vector(c); ps = load(pp("tire_b"), ground=False, ratio=.55 if m.low else .85); ps.sort(key=lambda p: p.size.y); ps = [ps[0], ps[-1], ps[1]]      # spokes, tyre, rim (thinning reorders them)
    k = R / (ps[1].size.y / 2); kx = w / ps[1].size.x
    for i, (tint, code) in enumerate(((CHROME, SHINY), (RUBBER, MATT), (STEEL, SHINY))):
        if m.low and i == 2: continue
        p = ps[i].copy().bend(lambda q: Vector((q.x * kx * side, q.y * k * (1.0 if i != 1 else 0.985), q.z * k * (1.0 if i != 1 else 0.985))) + c)
        if side < 0: p.faces = [f[::-1] for f in p.faces]
        m.add(p, tint, code)
    m.as_(SHINY).turned(c + Vector((side * w * 0.36, 0, 0)), [(R * .19, 0), (R * .17, w * .10), (R * .08, w * .16), (0, w * .17)], 'x', 12, CHROME, flip=side < 0); m.as_(MATT)
    if not m.low:
        for i in range(tread):                                # shoulder blocks, left and right in turn
            for s in (-1, 1):
                a = 2 * math.pi * (i + (0.5 if s > 0 else 0)) / tread; m.push(c, 0); m.stack[-1] = m.stack[-1] @ Matrix.Rotation(a, 4, 'X'); m.box((s * w * .26, 0, R * .945), (w * .40, R * .22, R * .11), "white", RUBBER_L, skip="bottom", tilt=(0, s * .16)); m.pop()


# =============================================================================
# 1. the jeep (Poly by Google "Truck": the open-topped one)
# =============================================================================

def jeep(low):
    ps = load(pp("truck_open"), turn=180, size=2.2, ratio=0.32 if low else 0.62); whole = ("01", "02"); ps = [p for p in ps if p.mat[:2] not in whole] + [p for p in load(pp("truck_open"), turn=180, size=2.2) if p.mat[:2] in whole]      # (body and panes are not thinned)
    sx, sy, sz, lift = 1.16, 1.20, 1.10, 0.12
    put = lambda q: Vector((q.x * sx, q.y * sy, q.z * sz + lift))
    b = V("body", low=low); g = V("glass", low=low); belt = 0.0
    for p in ps:
        c, s, t = p.mid, p.size, p.tris
        if s.x < .13 and s.y > .30 and abs(c.x) > .6 and s.y < .40 and s.z > .30: continue            # its little wheels
        if abs(c.x) > .68 and s.y < .14 and s.z < .14: continue                                      # hubs and their caps
        if s.z < .001 and s.y > .1: continue
        if "02" in p.mat: 
            if c.y > .20: g.add(p.copy().bend(put), (0.80, 0.93, 1.0))
            continue
        if abs(c.y) < .75 and c.z > .40 and s.x > .2 and s.x < .30 and s.z > .2 and s.z < .26: continue      # its steering wheel
        if s.x > .9 and s.x < 1.10 and c.y < .22 and c.z < .85 and "01" not in p.mat: continue               # its bench and boot floor
        q = p.copy().bend(put)
        if "01" in p.mat: b.add(q, WHITE, PAINT)
        elif "08" in p.mat: b.add(q, (WARM if c.z > .55 else AMBER) if c.y > 0 else TAIL, LAMP)
        elif s.x < .2 and s.z < .2 and abs(c.y) > 1.0: b.add(q, CHROME, SHINY)                        # rings round the lamps
        elif c.z > .8 and s.z > .4: b.add(q, COAL, SHINY)                                             # the roll cage
        elif c.y > .9 and s.x > .6: b.add(q, CHROME, SHINY)                                           # the bar in front of the grille
        elif c.y > .9 and s.z > .3: b.add(q, (0.10, 0.11, 0.13), MATT)
        else: b.add(q, COAL, MATT)
    # Two warm lamps low on the back and a number plate.
    for s in (-1, 1): b.as_(LAMP).pad((s * .60, -1.335, .60), (.13, .04, .075), AMBER, .015)
    b.as_(MATT).pad((-.36, -1.355, .50), (.34, .03, .115), IVORY, .012); b.pad((-.36, -1.372, .50), (.27, .008, .05), (0.18, 0.42, 0.30), .002)
    # Seat: low back, so the child is seen; stitched in three rolls.
    seat = Vector((0, -.16, .60)); b.as_(MATT).pad(seat + Vector((0, .02, -.06)), (.60, .50, .13), SEAT, .05)
    for i in (-1, 0, 1): b.pad(seat + Vector((i * .185, -.27, .16)), (.19, .13, .40), SEAT if i else mul(SEAT, 1.10), .05, (-.16, 0))
    for i in (-1, 1): b.pad(seat + Vector((i * .31, .02, -.03)), (.06, .46, .15), SEAT_D, .025)
    b.pad((0, -.76, .70), (1.06, .30, .12), SEAT, .05); b.pad((0, -.93, .86), (1.06, .11, .30), SEAT, .05, (-.12, 0))         # the bench behind
    b.box((0, -.30, .445), (1.12, 1.55, .04), "white", (0.20, 0.21, 0.24))                                                    # floor
    # Dashboard: hood, two dials, a radio, a glove box.
    y = .56; b.pad((0, y, .885), (1.16, .20, .20), COAL, .06); b.pad((0, y + .02, .985), (1.18, .24, .05), mul(COAL, 1.25), .025)
    for x, r in ((-.15, .062), (.0, .072), (.15, .062)):
        b.as_(SHINY).turned((x, y - .098, .90), [(r * 1.18, 0), (r * 1.18, .014), (r, .018)], 'y', 14, CHROME, flip=True); b.as_(LAMP).turned((x, y - .110, .90), [(r, 0), (0, .001)], 'y', 14, IVORY, flip=True)
        if not low: b.as_(MATT).box((x + r * .22, y - .116, .90 + r * .22), (r * .16, .004, r * .85), "white", TAIL, tilt=(0, .8))
    b.as_(MATT).pad((.40, y - .10, .885), (.26, .02, .10), mul(COAL, 1.5), .02); b.pad((-.40, y - .10, .885), (.24, .02, .09), mul(COAL, 1.5), .02)
    if not low:
        for i in range(3): b.as_(SHINY).turned((-.47 + .07 * i, y - .11, .885), [(.017, 0), (.017, .02), (0, .022)], 'y', 8, CHROME, flip=True)
    # Mirrors on their stalks, door handles, a filler cap, mud flaps, a snorkel-free bonnet with two latches.
    for s in (-1, 1):
        b.as_(MATT).tube([(s * .70, .47, .98), (s * .80, .48, 1.02), (s * .86, .47, 1.10)], .016, 6, COAL); b.as_(PAINT).pad((s * .885, .47, 1.15), (.17, .07, .125), WHITE, .03, rot=s * .12); b.as_(SHINY).pad((s * .885, .432, 1.15), (.135, .012, .09), (0.80, 0.92, 1.0), .02, rot=s * .12)
        b.as_(SHINY).pad((s * .30, 1.00, .965), (.05, .10, .035), CHROME, .012)
        b.as_(MATT).pad((s * .74, -1.02, .30), (.20, .025, .22), RUBBER, .01)
        if not low:                                          # bolts on the arches
            for k in range(5): a = math.pi * (k + .5) / 5; [b.as_(SHINY).turned((s * .80, cy + math.cos(a) * .40, .40 + math.sin(a) * .36), [(.014, 0), (0, .010)], 'x', 6, STEEL, flip=s < 0) for cy in (.735, -.69)]
    b.as_(SHINY).turned((.735, -.92, .80), [(.055, 0), (.055, .018), (0, .024)], 'x', 12, CHROME)
    # Wide arches over the bigger wheels.
    R, W, wx = .36, .25, .70; ys = (.735, -.69)
    for s in (-1, 1):
        for cy in ys:
            n = 8 if low else 14
            for i in range(n):
                a0, a1 = math.pi * (.04 + .92 * i / n), math.pi * (.04 + .92 * (i + 1) / n); A = lambda a, r, x: Vector((s * x, cy + math.cos(a) * r, .38 + math.sin(a) * r)); r = R + .065
                for q in ([A(a0, r, .66), A(a1, r, .66), A(a1, r + .012, .86), A(a0, r + .012, .86)], [A(a0, r, .86), A(a1, r, .86), A(a1, r + .05, .84), A(a0, r + .05, .84)], [A(a0, r + .05, .84), A(a1, r + .05, .84), A(a1, r + .055, .62), A(a0, r + .055, .62)]):
                    c0 = Vector((s * .74, cy + math.cos((a0 + a1) / 2) * (r + .028), .38 + math.sin((a0 + a1) / 2) * (r + .028))); nn = (q[1] - q[0]).cross(q[3] - q[0]); b.as_(MATT).face(q if nn.dot(sum(q, Vector()) / 4 - c0) > 0 else q[::-1], [(0, .5)] * 4, "white", COAL, True)
    # The spare wheel: the child sees it all the way.
    sp = V("tmp", low=low); tyre(sp, (0, 0, 0), .31, .19, 1, tread=12); M = Matrix.Translation((.24, -1.44, .74)) @ Matrix.Rotation(-math.pi / 2, 4, 'Z')
    for f, uv, col, a, sm in zip(sp.f, sp.uv, sp.col, sp.a, sp.smooth): b.v += [M @ sp.v[i] for i in f]; b.f.append(tuple(range(len(b.v) - len(f), len(b.v)))); b.uv.append(uv); b.col.append(col); b.a.append(a); b.smooth.append(sm)
    b.as_(PAINT).turned((.24, -1.545, .74), [(.17, 0), (.165, .02), (.11, .034), (0, .036)], 'y', 16, WHITE, flip=True)
    # Steering wheel, its own part: turns about its column.
    st = V("steering", (0, .33, .90), low); tilt = Matrix.Translation((0, .33, .90)) @ Matrix.Rotation(math.radians(62), 4, 'X')
    for p in load(pp("steering"), size=.36, ground=False, ratio=.35 if low else .6): st.add(p, COAL if "Black" in p.mat else CHROME, MATT if "Black" in p.mat else SHINY, xf=tilt)
    st.as_(PAINT).stack.append(tilt); st.turned((0, 0, .02), [(.042, 0), (.036, .014), (0, .02)], 'z', 10, WHITE); st.stack.pop(); b.as_(MATT).tube([(0, .36, .885), (0, .56, .80)], .026, 8, COAL)
    shade([b]); wheels = []
    for n, s, cy in (("wheel_fl", -1, ys[0]), ("wheel_fr", 1, ys[0]), ("wheel_bl", -1, ys[1]), ("wheel_br", 1, ys[1])):
        w = V(n, (s * wx, cy, R), low); tyre(w, (s * wx, cy, R), R, W, s); shade([w], False, .35); wheels.append(w)
    return [b, g, st] + wheels, {"seat": (0, -.085, .72), "grip_l": (-.165, .30, .955), "grip_r": (.165, .30, .955), "foot_l": (-.13, .47, .50), "foot_r": (.13, .47, .50), "sticker": (.737, .52, .905), "lamp_l": (-.52, 1.34, .78), "lamp_r": (.52, 1.34, .78)}


# =============================================================================
# 2. the bicycle (Poly by Google "Bicycle": the one with the bent frame)
# =============================================================================

def bicycle(low):
    k = 1.32; ps = load(pp("bike_curved"), turn=180, size=1.3 * k, ratio=.55 if low else 1.0); R = .33; b = V("body", low=low); f = V("fork", (0, .40, .86), low); st = lambda q: q
    hubs = (Vector((0, .555, R)), Vector((0, -.53, R))); crank = Vector((0, -.125, .27)); fat = lambda q, a=1.35: q
    for p in ps:
        c, s = p.mid / k, p.size / k
        if s.x < .035 and s.y > .10 and s.z > .10 and abs(c.z - .235) < .04 and (abs(c.y - .42) < .05 or abs(c.y + .41) < .05): continue        # its wheels
        if p.mat.endswith("Mat.4") and c.z < .30: continue                                     # its spokes, hubs, cranks
        if c.z < .25 and abs(c.y + .09) < .10 and "Mat.1" in p.mat: continue                    # chain ring and pedals
        up = .045; front = c.y > .20 or ("Mat.3" in p.mat and c.y > 0); seat = "Mat.3" in p.mat and c.y < 0
        def go(q):
            q = q.copy(); q.x *= 1.5 if abs(q.x) < .05 else 1.0; q.z += up
            if seat: q.x *= 1.25; q.z -= .10
            if front and "Mat.2" not in p.mat: q.y -= .10; q.z += .02                    # the bars reach back to the child
            return q
        look_ = (WHITE, PAINT) if "Mat.2" in p.mat else (SEAT, MATT) if "Mat.3" in p.mat else (CHROME, SHINY)
        if "Mat.4" in p.mat and c.y < 0 and c.z > .5: continue                                    # seat post: a shorter one below
        (f if front else b).add(p.copy().bend(go), *look_)
    b.as_(SHINY).tube([(0, -.262, .70), (0, -.272, .86)], .021, 8, CHROME)
    # Tyres with a white wall, bright rims and real spokes.
    def wheel(n, c):
        w = V(n, c, low); w.ring(c, R - .034, .034, 'x', 28, 8, RUBBER, flat=1.05); w.as_(SHINY).ring(c, R - .072, .014, 'x', 28, 6, CHROME, flat=1.7)
        for i in range(10 if low else 18): a = 2 * math.pi * i / (10 if low else 18); d = Vector((0, math.cos(a), math.sin(a))); e = Vector((0, -d.z, d.y)); s = .028 if i % 2 else -.028; w.pole(c + Vector((s, 0, 0)) + e * .026, c + d * (R - .075), .0045, strip="white", tint=CHROME, n=5, caps=False)
        w.as_(PAINT).turned(c - Vector((.045, 0, 0)), [(0, 0), (.030, .004), (.036, .02), (.024, .045), (.036, .07), (.030, .086), (0, .09)], 'x', 10, WHITE)
        w.as_(LAMP).pad(c + Vector((0, 0, R * .52)), (.018, .05, .085), AMBER, .008); return w
    # Chain ring, chain, chain guard: the chain runs where a child looks for it.
    ck = V("crank", crank, low); ck.as_(SHINY).ring(crank + Vector((.055, 0, 0)), .078, .010, 'x', 20, 6, CHROME, flat=.8)
    for i in range(5): a = 2 * math.pi * i / 5; ck.pole(crank + Vector((.055, 0, 0)), crank + Vector((.055, math.cos(a) * .075, math.sin(a) * .075)), .008, strip="white", tint=CHROME, n=5, caps=False)
    ck.pole(crank - Vector((.10, 0, 0)), crank + Vector((.10, 0, 0)), .020, strip="white", tint=STEEL, n=8); arm = .125
    for s in (-1, 1): ck.tube([crank + Vector((s * .098, 0, 0)), crank + Vector((s * .104, 0, s * -arm))], .015, 6, CHROME)
    pd = []
    for n, s in (("pedal_l", -1), ("pedal_r", 1)):
        c = crank + Vector((s * .165, 0, s * -arm)); p = V(n, c, low); p.pad(c, (.105, .10, .030), COAL, .010); p.as_(LAMP); [p.pad(c + Vector((0, y, 0)), (.06, .012, .016), AMBER, .004) for y in (-.052, .052)]; p.as_(SHINY).pole(c - Vector((s * .065, 0, 0)), c, .009, strip="white", tint=STEEL, n=6); pd.append(p)
    top, bot = crank + Vector((.055, 0, .080)), crank + Vector((.055, 0, -.080)); rh = hubs[1] + Vector((.055, 0, 0))
    b.as_(MATT).tube([top, rh + Vector((0, 0, .036))], .007, 5, COAL, caps=False); b.tube([bot, rh - Vector((0, 0, .036))], .007, 5, COAL, caps=False); b.as_(SHINY).ring(rh, .036, .007, 'x', 12, 5, STEEL)
    b.as_(PAINT).tube([crank + Vector((.078, .10, .06)), crank + Vector((.078, 0, .105)), rh + Vector((.018, 0, .065))], .018, 6, WHITE)
    # Carrier behind the seat, red light, reflector.
    for s in (-1, 1): b.as_(SHINY).tube([(s * .055, -.30, .71), (s * .075, -.36, .735), (s * .075, -.80, .735), (0, -.84, .735)], .010, 6, CHROME); b.tube([(s * .072, -.70, .73), (s * .060, -.54, R + .02)], .008, 5, CHROME)
    for i in range(4): b.pole((-.075, -.42 - .105 * i, .735), (.075, -.42 - .105 * i, .735), .008, strip="white", tint=CHROME, n=5, caps=False)
    b.as_(LAMP).pad((0, -.865, .70), (.085, .035, .060), TAIL, .016)
    # Handlebar grips, bell, lamp, and a woven basket with a book for the maktab.
    f.as_(SHINY).tube([(0, .300, .88), (0, .285, 1.00), (0, .285, 1.065)], .022, 8, CHROME); f.turned((.12, .30, 1.095), [(.030, 0), (.030, .016), (.018, .034), (0, .038)], 'z', 10, CHROME)
    f.as_(MATT).turned((0, .50, .90), [(.030, 0), (.054, .03), (.058, .085)], 'y', 12, COAL); f.as_(LAMP).turned((0, .585, .90), [(.054, 0), (.036, .014), (0, .020)], 'y', 12, WARM)
    c = Vector((0, .515, .985)); f.as_(MATT); n = 4; W0, W1, D0, D1, H = .15, .19, .10, .135, .20; top_, base = [c + Vector((x * W1, y * D1, H / 2)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [c + Vector((x * W0, y * D0, -H / 2)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for i in range(4):
        j = (i + 1) % 4; q = [base[i], base[j], top_[j], top_[i]]; w = (base[j] - base[i]).length; uv = [(0, 0), (w * 2.2, 0), (w * 2.2, 1), (0, 1)]; f.face(q, uv, "thatch", (0.95, 0.78, 0.52)); f.face([p + (c - p) * .06 for p in q][::-1], uv[::-1], "thatch", (0.66, 0.50, 0.32)); f.pole(top_[i], top_[j], .013, strip="bamboo", tint=(0.86, 0.62, 0.34), n=6)
    f.face(base[::-1], [(0, 0), (.3, 0), (.3, 1), (0, 1)], "thatch", (0.6, 0.45, 0.3)); f.face([p + UP * .012 for p in base], [(0, 0), (.3, 0), (.3, 1), (0, 1)], "thatch", (0.6, 0.45, 0.3))
    f.pad(c + Vector((.02, 0, .06)), (.20, .055, .22), (0.16, 0.46, 0.36), .010, (.12, .10)); f.pad(c + Vector((.024, .004, .064)), (.185, .040, .222), IVORY, .004, (.12, .10)); f.pad(c + Vector((-.05, .055, .03)), (.18, .045, .19), (0.80, 0.30, 0.24), .010, (-.05, -.08))
    f.as_(SHINY).tube([(-.06, .40, .94), (0, .29, .97), (.06, .40, .94)], .008, 5, CHROME)
    shade([b, f]); shade([ck], False, .3); wf, wr = wheel("wheel_f", hubs[0]), wheel("wheel_r", hubs[1])
    return [b, f, wf, wr, ck] + pd, {"seat": (0, -.285, .985), "grip_l": (-.262, .235, 1.070), "grip_r": (.262, .235, 1.070), "sticker": (.030, -.36, .54)}


# =============================================================================
# 3. the dingi (Poly by Google "Canoe", planked and bent the Bengali way)
# =============================================================================

def dingi(low):
    L, W = 3.5, 1.12; hull = max(load(pp("canoe_red"), size=2.8), key=lambda p: p.tris); k = L / hull.size.y; kx = W / hull.size.x; b = V("body", low=low); z0 = hull.lo.z
    bm = bmesh.new(); seen = {}
    for f in hull.faces:
        vs = [seen.setdefault(tuple(round(x, 4) for x in p), None) or seen.__setitem__(tuple(round(x, 4) for x in p), bm.verts.new(p)) or seen[tuple(round(x, 4) for x in p)] for p in f]
        try: bm.faces.new(vs)
        except ValueError: pass
    # Cut along the planks and across, so it bends and shows its strakes.
    cutz = [.07, .14, .205, .27, .335]; cuty = [-1.2, -.9, -.6, -.3, 0, .3, .6, .9, 1.2] if not low else [-1.1, -.6, 0, .6, 1.1]
    for z in cutz: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, z0 + z), plane_no=(0, 0, 1))
    for y in cuty: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, y, 0), plane_no=(0, 1, 0))
    bm.normal_update(); base = -.21
    def bend(q):
        t = q.y / 1.4; up = (.44 if t > 0 else .60) * abs(t) ** 2.7; h = (q.z - z0); return Vector((q.x * kx * (1 - .10 * abs(t) ** 4), q.y * k, h * 1.32 * (1 - .22 * abs(t) ** 2) + up + base))
    tones = [(0.40, 0.24, 0.16), (0.52, 0.32, 0.20), (0.60, 0.38, 0.23), (0.55, 0.34, 0.21), (0.62, 0.40, 0.25), (0.62, 0.40, 0.25)]
    for f in bm.faces:
        c = f.calc_center_median(); h = c.z - z0; out = f.normal.dot(Vector((c.x, 0, c.z - z0 - .35))) > 0; row = sum(h > z for z in cutz); lo = ([0] + cutz)[row]; hi = (cutz + [.60])[row]
        ps = [bend(v.co) for v in f.verts]; uv = [(p.y / 1.6 + row * .31, (v.co.z - z0 - lo) / (hi - lo)) for p, v in zip(ps, f.verts)]
        if out and row == 5: b.as_(PAINT).face(ps, uv, "darkwood", WHITE, True)
        elif out and row == 4: b.as_(MATT).face(ps, uv, "darkwood", (1.0, 0.84, 0.42), True)
        elif out: b.as_(MATT).face(ps, uv, "darkwood", tones[row], True)
        else: b.as_(MATT).face(ps, uv, "wood", (0.86, 0.60, 0.37), True)
    # The gunwale and the inside of the hull at any y, measured where it was cut across.
    prof = []
    for y in [-1.4 + 1e-3] + cuty + [1.4 - 1e-3]:
        vs = [v.co for v in bm.verts if abs(v.co.y - y) < (2e-3 if abs(y) < 1.39 else .02)]
        if not vs: continue
        top = max(vs, key=lambda q: q.z + abs(q.x) * .01); g_ = bend(top); prof.append((g_.y, abs(g_.x), g_.z, sorted((bend(q).z, abs(bend(q).x)) for q in vs)))
    bm.free()
    def lerp_at(y, f_):
        y = max(prof[0][0], min(prof[-1][0], y))
        for a, c in zip(prof, prof[1:]):
            if a[0] <= y <= c[0]: t = (y - a[0]) / max(1e-6, c[0] - a[0]); return f_(a) * (1 - t) + f_(c) * t
        return f_(prof[-1])
    def edge(y): return lerp_at(y, lambda a: a[1]), lerp_at(y, lambda a: a[2])
    def inside(y, z):                                         # half width of the hull at a height
        def at(a):
            under = [q for q in a[3] if q[0] <= z]; over = [q for q in a[3] if q[0] > z]
            if not under: return 0.0
            u = max(under, key=lambda q: q[1])[1]; o = min(over, key=lambda q: q[0]) if over else None
            if o is None: return u
            u0 = max(under, key=lambda q: q[0]); t = (z - u0[0]) / max(1e-6, o[0] - u0[0]); return max(q[1] for q in under if abs(q[0] - u0[0]) < .03) * (1 - t) + o[1] * t
        return lerp_at(y, at)
    n = 12 if low else 22; line = [-L / 2 * .985 + L * .985 * i / n for i in range(n + 1)]
    for s in (-1, 1):
        pts = [(s * max(.012, edge(y)[0]), y, edge(y)[1] + .008) for y in line]
        for p, q in zip(pts, pts[1:]): b.as_(MATT).pole(p, q, .030, strip="darkwood", tint=(0.74, 0.48, 0.28), n=7, caps=False)
        if not low:                                           # white dots along the painted plank, and the eye on the bow
            for i in range(9): y = -1.05 + i * .262; w, z = edge(y); b.as_(MATT).turned((s * (w * .985 + .008), y, z - .085), [(.024, 0), (.018, .008), (0, .010)], 'x', 8, IVORY, flip=s < 0)
        w, z = edge(1.36); M = Vector((s * (w + .012), 1.36, z - .085)); b.as_(SHINY).turned(M, [(.056, 0), (.050, .010), (0, .016)], 'x', 14, IVORY, flip=s < 0); b.turned(M + Vector((s * .012, .010, 0)), [(.026, 0), (.020, .010), (0, .013)], 'x', 10, (0.08, 0.08, 0.10), flip=s < 0)
    # The horns at both ends: brass bands, a marigold garland on the bow.
    for s in (1, -1): w, z = edge(s * 1.70); b.as_(SHINY).pad((0, s * 1.705, z - .03), (.085, .085, .17), GOLD, .03, (s * -.5, 0)); b.as_(PAINT).pad((0, s * 1.735, z + .075), (.070, .070, .11), WHITE, .03, (s * -.5, 0))
    w, z = edge(1.50); n = 11 if low else 17
    for i in range(n): a = math.pi * i / (n - 1); b.as_(MATT).turned((math.cos(a) * (w + .05), 1.50 + math.sin(a) * .27, z + .05 - math.sin(a) * .13), [(0, -.032), (.032, -.012), (.034, .010), (0, .030)], 'z', 7, (1.0, 0.56, 0.12) if i % 2 else (1.0, 0.76, 0.18))
    # Ribs, floor boards with gaps, two thwarts.
    fz = .035
    for y in (-1.0, -.5, 0, .5, 1.0):
        z = edge(y)[1]; zs = [fz + (z - .03 - fz) * i / (2 if low else 5) for i in range(3 if low else 6)]
        for s_ in (-1, 1):
            pts = [(s_ * (inside(y, h) * .955 - .012), y, h) for h in zs]
            for p, q in zip(pts, pts[1:]): b.as_(MATT).pole(p, q, .022, strip="wood", tint=(0.62, 0.40, 0.24), n=5, caps=False)
    keel = lambda y: lerp_at(y, lambda a: a[3][0][0]); yy = [-1.2 + .15 * i for i in range(17)]; yy = [y for y in yy if keel(y) < fz - .015]; yy = yy[::2] + ([yy[-1]] if len(yy) % 2 == 0 else []) if low else yy      # above the water outside, from side to side
    for y0, y1 in zip(yy, yy[1:]):
        w0, w1 = inside(y0, fz) * .97, inside(y1, fz) * .97
        for i in range(6):
            a, c_ = -1 + i / 3, -1 + (i + 1) / 3; gap = .006; q = [Vector((w0 * a + gap, y0, fz)), Vector((w0 * c_ - gap, y0, fz)), Vector((w1 * c_ - gap, y1, fz)), Vector((w1 * a + gap, y1, fz))]
            b.as_(MATT).face(q, [(y0 / 1.6 + i * .37, 0), (y0 / 1.6 + i * .37, 1), (y1 / 1.6 + i * .37, 1), (y1 / 1.6 + i * .37, 0)], "wood", mul((0.92, 0.66, 0.41), .90 + .06 * (i % 3)))
        b.face([Vector((-w0, y0, fz - .008)), Vector((w0, y0, fz - .008)), Vector((w1, y1, fz - .008)), Vector((-w1, y1, fz - .008))], [(0, .5)] * 4, "white", (0.22, 0.14, 0.09))
    for y, d in ((-.36, .30), (.74, .20)): w, z = edge(y); b.box((0, y, z - .115), (w * 1.88, d, .045), "wood", (0.78, 0.50, 0.29), .012, along='x')
    w, z = edge(-.36); b.pad((0, -.36, z - .080), (.52, .27, .045), (0.86, 0.30, 0.26), .020)                         # a folded red gamchha to sit on
    for x in (-.16, 0, .16): b.box((x, -.36, z - .056), (.035, .272, .006), "white", IVORY)
    seat_z = z - .058
    # A basket of guavas in front, a coil of rope and a lantern behind.
    c = Vector((0, 1.02, fz)); b.as_(MATT).turned(c, [(.13, 0), (.19, .15), (.205, .17), (.185, .165), (.12, .05)], 'z', 14, [(0.92, 0.74, 0.46), (0.98, 0.80, 0.50), (0.86, 0.62, 0.34), (0.60, 0.44, 0.26), (0.5, 0.36, 0.2)], "thatch", 1.6)
    for i in range(5 if low else 9): a = i * 2.4; r = .035 * math.sqrt(i) * 1.25; b.as_(SHINY).turned(c + Vector((math.cos(a) * r, math.sin(a) * r, .14 + .035 * (1 - r / .12))), [(0, -.048), (.040, -.028), (.052, .006), (.034, .040), (0, .050)], 'z', 8, (0.66, 0.84, 0.30) if i % 3 else (0.95, 0.82, 0.32))
    for i in range(3): b.as_(MATT).ring((0, -1.02, fz + .02 + .030 * i), .125 - .012 * i, .019, 'z', 16, 6, (0.86, 0.72, 0.48))
    # The paddle: its own part. Pivot in the middle; the blade points down.
    p = load(pp("paddle"))[0]; H = 1.42; q = p.copy(); kk = H / q.size.z; pv = Vector((0, 0, 0)); pa = V("paddle", (0, 0, 0), low); lo_, hi_ = q.lo.z, q.hi.z; flip = q.size.x; 
    wide = lambda z: max(abs(v.x) for f in p.faces for v in f if abs(v.z - z) < p.size.z * .12)
    down = 1 if wide(lo_) > wide(hi_) else -1
    q.bend(lambda v: Vector((v.x * kk * .78, v.y * kk * 1.5, ((v.z - (lo_ + hi_) / 2) * kk) * down)))
    if down < 0: q.faces = [f[::-1] for f in q.faces]
    pa.add(q, lambda m: (0.88, 0.62, 0.36) if m.z > -.30 else (0.96, 0.90, 0.78), MATT, "wood", False); pa.as_(PAINT).pad((0, 0, -.50), (.205, .050, .09), WHITE, .015); pa.as_(MATT).pad((0, 0, H / 2 + .012), (.15, .045, .045), (0.70, 0.44, 0.25), .018)
    shade([b]); shade([pa], False, .2)
    return [b, pa], {"seat": (0, -.36, seat_z + .105), "foot_l": (-.17, .24, fz + .09), "foot_r": (.17, .24, fz + .09), "sticker": (edge(.40)[0] * .985 + .006, .40, edge(.40)[1] - .100), "grip_top": (0, 0, H / 2 - .02), "grip_low": (0, 0, .10), "blade": (0, 0, -H / 2 + .10)}


# =============================================================================
# 4. the little plane (Poly by Google "Airplane", with one wing and an open cockpit)
# =============================================================================

def cut(part, planes, holes=None):
    """Slices a piece along planes [(point, normal)]; holes(center) -> True leaves a face out."""
    bm = bmesh.new(); vs = {}
    for f in part.faces:
        q = []
        for p in f:
            k = tuple(round(x, 4) for x in p)
            if k not in vs: vs[k] = bm.verts.new(p)
            if vs[k] not in q: q.append(vs[k])
        if len(q) > 2:
            try: bm.faces.new(q)
            except ValueError: pass
    for co, no in planes: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no)
    out = [[v.co.copy() for v in f.verts] for f in bm.faces if not (holes and holes(f.calc_center_median()))]; bm.free(); return Part(part.mat, out)


def small(low):
    K = 2.85 / 2.06; ps = load(pp("plane_chubby"), turn=-90, size=2.85, ratio=.6 if low else 1.0); b = V("body", low=low); g = V("glass", low=low); ax = .74 * K; hub = Vector((0, .985 * K, 0)); pr = V("prop", hub, low); wing = .90
    P = lambda x, y, z: Vector((x * K, y * K, (z - .74) * K)); hole = P(0, .13, 1.02); hx, hy = .325, .345
    for p in ps:
        p.bend(lambda q: Vector((q.x - .028, q.y, q.z - ax))); fat = 1.17; c, s = p.mid / K, p.size / K; c.z += .74
        if c.z > 1.2 or (abs(abs(c.x) - .96) < .06 and s.z > .7): continue                       # the upper wing and what held it
        if p.mat.startswith("07") and s.x < .30: continue                                       # its heavy wheels
        if "13" in p.mat and abs(c.y - .17) < .06 and s.z > .2 and s.z < .33 and s.y > .4 and s.y < .5: continue        # the old cockpit
        if "13" in p.mat and s.y < .20 and s.z < .20 and c.z < .45: continue                     # hubs
        if c.y > .95 and s.x > 1.0 or (c.y > .9 and s.y < .06 and s.x > .9):                     # the propeller
            pr.add(cut(p.copy().bend(lambda q: Vector((q.x * .56, q.y, q.z * .72))), [((x, 0, 0), (1, 0, 0)) for x in (-.62, .62, -.70, .70)]), lambda m: GOLD if .62 < abs(m.x) < .70 else IVORY, SHINY); continue
        if "13" in p.mat and s.z < .20 and s.x > .3 and s.x < .45 and c.z > .95: g.add(p.copy().bend(lambda q: Vector((q.x * 1.12, q.y + .07, (q.z - .30) * 1.25 + .30))), (0.80, 0.93, 1.0)); continue
        if s.x > 1.0 and False: continue
        if c.z < .62 and s.y > .7:                                                              # the one wing: wide tips turned up a little
            def lift(q): t = max(0.0, abs(q.x) - .40); return Vector((q.x * wing, q.y * (1 - .10 * t) - .02, q.z + t * .085))
            q = cut(p.copy().bend(lift), [((x, 0, 0), (1, 0, 0)) for x in (-1.22, 1.22, -1.14, 1.14)]); w = lambda m: abs(m.x)
            for lo, hi, code, t in ((0, 1.14, PAINT, WHITE), (1.14, 1.22, MATT, GOLD), (1.22, 9, SECOND, WHITE)):
                fs = [f for f in q.faces if lo <= abs((sum(f, Vector()) / len(f)).x) < hi]
                if fs: b.add(Part(q.mat, fs), t, code)
            continue
        if abs(c.x) < .05 and s.z > .5 and s.y > 1.0:                                           # the fuselage: an open cockpit and a cheat line
            grid = [((0, y * K, 0), (0, 1, 0)) for y in (-.16, -.09, -.02, .05, .12, .19, .26, .33, .40)] + [((x * K, 0, 0), (1, 0, 0)) for x in (-.21, -.14, -.07, .07, .14, .21)] + [((0, 0, z * K), (0, 0, 1)) for z in (-.045, .045, .165)]
            q = cut(p.bend(lambda q: Vector((q.x * fat, q.y, q.z * 1.03))), [((0, 0, z * K), (0, 0, 1)) for z in (-.045, .045)]); near = [f for f in q.faces if all(v.z > .06 for v in f)]; rest = [f for f in q.faces if not all(v.z > .06 for v in f)]; n = 14 if low else 24
            ring_ = [Vector((math.cos(2 * math.pi * k / n) * hx, hole.y + math.sin(2 * math.pi * k / n) * hy, 0)) for k in range(n)]; top = Part(p.mat, near); tree = BVHTree.FromPolygons([v for f in near for v in f], [tuple(range(sum(len(x) for x in near[:k]), sum(len(x) for x in near[:k + 1]))) for k in range(len(near))])
            for v in ring_: h = tree.ray_cast(Vector((v.x, v.y, 3)), Vector((0, 0, -1))); v.z = h[0].z if h[0] else .28 * K
            raw = [v.copy() for v in ring_]
            for _ in range(3): hs = [v.z for v in ring_]; [setattr(v, 'z', (hs[k - 1] + hs[k] * 2 + hs[(k + 1) % n]) / 4) for k, v in enumerate(ring_)]
            planes = [(v, (math.cos(2 * math.pi * (k + .5) / n) / hx, math.sin(2 * math.pi * (k + .5) / n) / hy, 0)) for k, v in enumerate(ring_)]
            top = cut(top, planes, lambda m: all((m - Vector(co)).dot(Vector(no)) < 1e-4 for co, no in planes)); q = Part(p.mat, rest + top.faces)
            for v in raw:                                     # the edge as it was really cut
                zs = [w.z for f in top.faces for w in f if math.hypot(w.x - v.x, w.y - v.y) < .006]
                if zs: v.z = min(zs)
                else: zs = sorted((math.hypot(w.x - v.x, w.y - v.y), w.z) for f in top.faces for w in f)[:1]; v.z = zs[0][1]
            for v, w in zip(ring_, raw): v.z = w.z
            for _ in range(2): hs = [v.z for v in ring_]; [setattr(v, 'z', max(hs[k], (hs[k - 1] + hs[k] * 2 + hs[(k + 1) % n]) / 4)) for k, v in enumerate(ring_)]
            print('RIM', [round(v.z, 2) for v in raw])
            for band in (0, 1): fs = [f for f in q.faces if (abs((sum(f, Vector()) / len(f)).z) < .045 * K) == bool(band)]; b.add(Part(q.mat, fs), WHITE, SECOND if band else PAINT)
            continue
        if c.y > .85: b.add(p.bend(lambda q: Vector((q.x * 1.10, q.y, q.z * 1.02))), COAL, MATT); continue                                             # the engine's face
        if c.y > .55: b.add(p.bend(lambda q: Vector((q.x * 1.10, q.y, q.z * 1.02))), WHITE, SECOND); continue                                          # the cowling
        if abs(c.x) > .2 and c.y < -.3: b.add(p, WHITE, PAINT); continue                         # tailplanes
        if c.y < -.3 and c.z > .85: b.add(p.bend(lambda q: Vector((q.x - c.x * K, q.y, q.z))), WHITE, SECOND); continue                            # the fin
        if c.z < .5: b.add(p, STEEL, SHINY); continue                                            # legs
        b.add(p.bend(lambda q: Vector((q.x * 1.10, q.y, q.z * 1.02))) if s.z > .3 else p, WHITE, PAINT if s.y > .42 and s.z > .3 else SECOND)
    # Cockpit: a padded rim, a dark tub, a seat, a panel with dials and a stick.
    n = 14 if low else 24; rim = [v + UP * .006 for v in ring_]
    for p, q in zip(rim, rim[1:] + rim[:1]): b.as_(MATT).pole(p, q, .040, strip="white", tint=SEAT, n=6 if low else 8, caps=False)
    for i in range(n): j = (i + 1) % n; o = Vector((raw[i].x + raw[j].x, (raw[i].y + raw[j].y) - 2 * hole.y, 0)).normalized() * .02; b.as_(MATT).face([raw[i] + o - UP * .03, raw[j] + o - UP * .03, rim[j] + o, rim[i] + o], [(0, .5)] * 4, "white", SEAT_D, True)      # leather down to the body
    tub = [[Vector((v.x * k_, hole.y + (v.y - hole.y) * k_, v.z * (1 - d) + d * -.10)) for v in rim] for k_, d in ((1, 0), (.97, .45), (.80, .85), (0.02, 1.0))]
    for r0, r1 in zip(tub, tub[1:]):
        for i in range(n): j = (i + 1) % n; b.face([r0[j], r0[i], r1[i], r1[j]][::-1], [(0, .5)] * 4, "white", (0.30, 0.24, 0.22), True)
    b.pad((0, hole.y - .235, .17), (.36, .08, .34), SEAT, .035, (-.16, 0)); b.pad((0, hole.y + .235, .275), (.40, .05, .14), COAL, .02)
    for x in (-.115, 0, .115): b.as_(SHINY).turned((x, hole.y + .208, .285), [(.046, 0), (.046, .010), (.038, .012)], 'y', 12, CHROME, flip=True); b.as_(LAMP).turned((x, hole.y + .200, .285), [(.038, 0), (0, .001)], 'y', 12, IVORY, flip=True)
    b.as_(MATT).tube([(0, hole.y + .17, -.02), (0, hole.y + .15, .20)], .016, 6, COAL); b.as_(SHINY).ring((0, hole.y + .145, .245), .072, .013, 'y', 16, 6, COAL)
    # A radial engine behind the propeller, exhaust pipes, a spinner.
    for i in range(7): a = 2 * math.pi * i / 7 + .2; d = Vector((math.cos(a), 0, math.sin(a))); o = Vector((0, .955 * K, 0)); b.as_(SHINY).pole(o + d * .08, o + d * .235, .040, .034, strip="white", tint=STEEL, n=8); [b.pole(o + d * (.12 + .035 * j), o + d * (.128 + .035 * j), .050, strip="white", tint=COAL, n=8) for j in range(3 if not low else 0)]
    for s in (-1, 1): b.as_(SHINY).tube([(s * .23, .70 * K, -.22), (s * .33, .60 * K, -.27), (s * .33, .40 * K, -.29)], .032, 8, CHROME)
    pr.as_(SECOND).turned(hub - Vector((0, .05, 0)), [(.135, 0), (.130, .07), (.100, .16), (.050, .22), (0, .24)], 'y', 16, WHITE)
    disc = V("glass_disc", hub, low); disc.turned(hub, [(.74, 0), (.10, .004)], 'y', 28, (0.90, 0.95, 1.0)); disc.turned(hub, [(.74, 0), (.10, .004)], 'y', 28, (0.90, 0.95, 1.0), flip=True)
    # Fat little wheels in spats.
    for x, y, r in ((-.21, .41, .125), (.21, .41, .125), (0, -.70, .072)):
        c = P(x, y, .74) + Vector((0, 0, -.62 * K + (r - .125) * K + (0 if y > 0 else .25 * K))); b.as_(MATT).ring(c, r * K * .70, r * K * .34, 'x', 20, 8, RUBBER, flat=1.25); b.as_(SECOND)
        for f_ in (False, True): b.turned(c + Vector((.052 * (-1 if f_ else 1), 0, 0)), [(r * K * .46, 0), (r * K * .30, .022), (0, .028)], 'x', 12, WHITE, flip=f_)
        if y > 0: b.as_(PAINT).pad(c + Vector((0, -.03, r * K * .72)), (.17, .40, .13), WHITE, .055)
    # Roundels in the colours of the flag, lamps at the tips, dark lines where the flaps move.
    for s in (-1, 1):
        wx, wy = s * .93, .16 * K; wz = P(0, 0, .555).z + (.93 / wing - .40) * .085 + .052
        b.as_(MATT).turned((wx, wy, wz), [(.20, -.03), (.20, .004), (.135, .005)], 'z', 20, (0.10, 0.45, 0.30)); b.turned((wx, wy, wz + .003), [(.135, 0), (0, .001)], 'z', 20, (0.90, 0.18, 0.16))
        b.as_(LAMP).pad((s * 1.485, .18 * K, P(0, 0, .55).z + .115), (.05, .11, .05), TAIL if s < 0 else (0.25, 0.92, 0.45), .02)
        b.as_(MATT).box((s * .72, -.145 * K + .055, P(0, 0, .555).z + .078), (.80, .012, .006), "white", COAL, tilt=(0, -s * .085))
    b.as_(LAMP).pad((0, -1.045 * K, .02), (.05, .04, .05), IVORY, .018)
    shade([b], False, .42); shade([pr], False, .2)
    return [b, g, pr, disc], {"seat": (0, hole.y - .075, -.045), "grip_l": (-.072, hole.y + .13, .25), "grip_r": (.072, hole.y + .13, .25), "foot_l": (-.10, hole.y + .56, -.24), "foot_r": (.10, hole.y + .56, -.24), "tip_l": (-1.49, .02, .02), "tip_r": (1.49, .02, .02), "pipe_l": (-.33, .38 * K, -.29), "pipe_r": (.33, .38 * K, -.29)}


BUILD = {"jeep": jeep, "bicycle": bicycle, "dingi": dingi, "small": small}

if __name__ == "__main__":
    want = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(BUILD)
    for name in [w for w in want if w in BUILD]:
        for low in (True, False):
            bpy.ops.wm.read_factory_settings(use_empty=True); models, spots = BUILD[name](low); export(name, models, spots, low)
        os.makedirs(WORK, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, name + ".blend"), compress=True)
