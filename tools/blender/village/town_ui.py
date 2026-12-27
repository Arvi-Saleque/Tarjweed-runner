"""Pictures for the games of stage 2: the room of a letter, a tile, a dot chip, the great open book. Rendered from the front, on nothing.
blender -b --python tools/blender/village/town_ui.py -- <folder for png>"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from town import *
from town import Q4, both
import bpy
CREAM_ = (1.0, .96, .86); NIGHT = (.12, .20, .46)


def flat(m, pts, y, tint, strip="white"): m.face([(x, y, z) for x, z in pts][::-1] if area(pts) < 0 else [(x, y, z) for x, z in pts], [(.5, .5)] * len(pts), strip, tint)


def slab(m, x0, z0, x1, z1, y, thick, r, tint, side=None):
    """A slab with round corners, its face at y."""
    n = 6; c = [(x1 - r, z1 - r, 0), (x0 + r, z1 - r, 1), (x0 + r, z0 + r, 2), (x1 - r, z0 + r, 3)]; p = [(cx + r * math.cos((q + k / n) * math.pi / 2), cz + r * math.sin((q + k / n) * math.pi / 2)) for cx, cz, q in c for k in range(n + 1)]
    flat(m, p, y, tint)
    for a, b in zip(p, p[1:] + p[:1]): m.face([(a[0], y, a[1]), (b[0], y, b[1]), (b[0], y + thick, b[1]), (a[0], y + thick, a[1])][::-1], Q4, "white", side or mul(tint, .8), True)


def ui_room():
    """A little gate with a cream wall in it: here a letter lives. 3 x 3.7."""
    m = Model("ui_room"); W, H = 3.0, 3.7; a = arch(0, 2.24, .30, 3.0, 12); slab(m, -W / 2, 0, W / 2, H, 0, .5, .16, SAND); slab(m, -W / 2 + .10, .10, W / 2 - .10, H - .10, -.03, .1, .12, TEAL); hole = a
    n = 9
    for i in range(n): star(m, (-W / 2 + .30 + (W - .60) * i / (n - 1), -.05, H - .30), (1, 0, 0), (0, 0, 1), .13, SAND_L, GOLD)
    for s in (-1, 1): [star(m, (s * (W / 2 - .26), -.05, .55 + .42 * k), (1, 0, 0), (0, 0, 1), .10, TEAL_L, GOLD, 6) for k in range(7)]
    flat(m, a, -.09, CREAM_); m.push((0, -.06, 0)); m.frame((-W / 2, 0), (W / 2, 0), [(p + W / 2, q) for p, q in a], .13, .12, GOLD, "white"); m.pop(); m.box((0, -.16, .22), (2.7, .36, .20), "white", SAND_L, .04); return m


def ui_tile(rim=TEAL):
    m = Model("ui_tile"); slab(m, -1.5, 0, 1.5, 3, 0, .4, .42, GOLD); slab(m, -1.40, .10, 1.40, 2.90, -.05, .1, .36, rim); slab(m, -1.20, .30, 1.20, 2.70, -.10, .1, .26, CREAM_)
    for x in (-1.27, 1.27):
        for z in (.23, 2.77): star(m, (x, -.13, z), (1, 0, 0), (0, 0, 1), .12, SAND_L, GOLD)
    return m


def ui_chip():
    m = Model("ui_chip"); n = 36; c = lambda r: [(r * math.cos(math.tau * i / n), 1.5 + r * math.sin(math.tau * i / n)) for i in range(n)]; [flat(m, c(r), y, t) for r, y, t in ((1.5, 0, mul(GOLD, .8)), (1.42, -.04, GOLD), (1.20, -.08, TEAL), (1.08, -.12, CREAM_))]
    for i in range(12): t = math.tau * i / 12; star(m, (1.31 * math.cos(t), -.06, 1.5 + 1.31 * math.sin(t)), (1, 0, 0), (0, 0, 1), .08, SAND_L, None, 5)
    return m


def ui_book():
    """The great open book, 15 x 7.6: two cream leaves, a golden line round each, a plain cover."""
    m = Model("ui_book"); slab(m, -7.6, -.25, 7.6, 7.55, .1, .5, .35, (.10, .42, .46)); slab(m, -7.45, -.10, 7.45, 7.40, .05, .1, .30, GOLD); slab(m, -7.35, 0, 7.35, 7.3, .02, .1, .25, (.94, .86, .68))
    for s in (-1, 1):
        k = 14
        for i in range(k):
            f, g = i / k, (i + 1) / k; t = lambda q: mix((.80, .70, .50), PAPER, min(1, (q * 4) ** .7)); x = lambda q: s * 7.15 * q; q = [(x(f), -.02, .12), (x(g), -.02, .12), (x(g), -.02, 7.18), (x(f), -.02, 7.18)]; col = [t(f), t(g), t(g), t(f)]; m.face(q if s > 0 else q[::-1], Q4, "white", col if s > 0 else col[::-1])
        for (x0, z0, x1, z1) in ((.55, .42, 6.85, .48), (.55, 6.82, 6.85, 6.88), (.55, .42, .61, 6.88), (6.79, .42, 6.85, 6.88)): q = [(s * x0, -.04, z0), (s * x1, -.04, z0), (s * x1, -.04, z1), (s * x0, -.04, z1)]; m.face(q if s > 0 else q[::-1], Q4, "white", GOLD)
        for x in (.58, 6.82):
            for z in (.45, 6.85): star(m, (s * x, -.06, z), (1, 0, 0), (0, 0, 1), .20, TEAL, GOLD)
    return m


def ui_box():
    """An open box from the front; its lid stands behind it, a cream sign on its front for a letter."""
    m = Model("ui_box"); W = 3.0; slab(m, -1.42, 1.15, 1.42, 2.55, .5, .2, .3, mul(OAK, .72)); slab(m, -1.28, 1.2, 1.28, 2.42, .42, .1, .25, (.34, .20, .12)); slab(m, -1.5, 0, 1.5, 1.45, 0, .5, .10, OAK); m.box((0, -.02, 1.36), (3.06, .12, .16), "white", GOLD, .03); m.box((0, -.02, .08), (3.06, .12, .16), "white", GOLD, .03)
    for s in (-1, 1): m.box((s * 1.38, -.05, .72), (.20, .10, 1.44), "white", GOLD, .02); star(m, (s * 1.0, -.04, .72), (1, 0, 0), (0, 0, 1), .22, GOLD, OAK_D)
    slab(m, -.72, .22, .72, 1.24, -.10, .1, .18, GOLD); slab(m, -.64, .30, .64, 1.16, -.14, .1, .14, CREAM_); return m


PAPER = (1.0, .96, .84)
if __name__ == "__main__":
    out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out, exist_ok=True)
    for f, (w, h, x, z) in {ui_room: (420, 518, 3.0, 3.7), ui_tile: (360, 360, 3, 3), ui_chip: (300, 300, 3, 3), ui_book: (1520, 800, 15.2, 7.8), ui_box: (480, 420, 3.0, 2.62)}.items():
        reset(); m = f(); m.build(); sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y = w, h
        l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 2.6; l.data.color = (1, .97, .90); l.rotation_euler = (.75, .25, 0); sc.collection.objects.link(l); wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .55
        c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); c.data.type = 'ORTHO'; c.data.ortho_scale = max(x * 1.03, z * 1.03 * max(1, 1)) if w >= h else z * 1.03; c.location = (0, -20, z / 2 - (.25 if f is ui_book else 0) + (.08 if f is ui_book else 0)); c.rotation_euler = (math.pi / 2, 0, 0); sc.collection.objects.link(c); sc.camera = c; sc.eevee.taa_render_samples = 32; sc.render.filepath = os.path.join(out, m.name + ".png"); bpy.ops.render.render(write_still=True); print("UI", m.name)
