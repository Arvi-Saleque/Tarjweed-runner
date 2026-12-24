"""The letter balloon of the fair: white, the game gives each its colour.
  blender -b --python tools/blender/fair/things.py"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy, bmesh
from mathutils import Vector as V
import fish as F, things as T

F.OUT = os.path.join(F.ROOT, "assets", "premium", "fair")


def balloon():
    """0 = its middle, .5 m round, a knot and a curly string down to -1.5."""
    bm = bmesh.new(); prof = [(.05, -.64), (.035, -.60), (.10, -.55), (.28, -.40), (.42, -.18), (.48, .08), (.42, .32), (.27, .47), (.10, .53)]; n = 16; R = [[bm.verts.new((math.cos(6.2832 * i / n) * r, math.sin(6.2832 * i / n) * r, z)) for i in range(n)] for r, z in prof]; top = bm.verts.new((0, 0, .545))
    for a, b in zip(R, R[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for i in range(n): bm.faces.new((R[-1][i], R[-1][(i + 1) % n], top))
    P = [V((.05 * math.sin(k * 1.1), .03 * math.cos(k * 1.4), -.62 - .11 * k)) for k in range(9)]; S = [[bm.verts.new(p + V((math.cos(2.0944 * j), math.sin(2.0944 * j), 0)) * .010) for j in range(3)] for p in P]
    for a, b in zip(S, S[1:]):
        for j in range(3): bm.faces.new((a[j], a[(j + 1) % 3], b[(j + 1) % 3], b[j]))
    return T.coloured("letter_balloon", bm, lambda v, c: F.mix((.70,) * 3, (1, 1, 1), F.sm(-.55, .45, v.z + .35 * v.x - .3 * v.y)))


bpy.ops.wm.read_factory_settings(use_empty=True); T.send(balloon()); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(F.ROOT, "art_source", "fair", "work", "fair_things.blend"), compress=True)
