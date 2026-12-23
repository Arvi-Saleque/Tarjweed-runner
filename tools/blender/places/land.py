"""The one meadow under all places without water: fine by the child, coarse further off, hills at the rim.
  blender -b --python tools/blender/places/land.py"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy
import fish as F, things as T
from mathutils import Vector as V
from plants import Plant

sm = F.sm
def height(x, z): return .9 * sm(-9, -17, z) + (sm(-26, -60, z) * (3.0 + 1.6 * math.sin(x * .13 + 1)) if z < -26 else 0)   # as PlaceStage.ground()
def haze(x, z): return (sm(-22, -62, z), .5 + .25 * math.sin(x * .55 + 2 * math.sin(z * .31)) + .25 * math.sin(z * .63 + 1.7 * math.sin(x * .27)), 1)


bpy.ops.wm.read_factory_settings(use_empty=True); F.OUT = os.path.join(F.ROOT, "assets", "premium", "places"); os.makedirs(F.OUT, exist_ok=True)
xs = [i * 1.4 for i in range(-10, 11)]; s = 1.9
while xs[-1] < 80: xs = [-xs[-1] - s] + xs + [xs[-1] + s]; s *= 1.35
zs = [18.0, 12.0, 8.0] + [6.0 - 1.4 * i for i in range(17)]; s = 1.8
while zs[-1] > -78: zs.append(zs[-1] - s); s *= 1.3
p = Plant("place_land"); nor = lambda x, z: V((-(height(x + .3, z) - height(x - .3, z)) / .6, (height(x, z + .3) - height(x, z - .3)) / .6, 1)).normalized()
for a, b in zip(xs, xs[1:]):
    for c, d in zip(zs, zs[1:]): q = [(b, d), (a, d), (a, c), (b, c)]; p.face([(x, -z, height(x, z)) for x, z in q], [(.5, .5)] * 4, "white", [haze(*k) for k in q], 0, [nor(*k) for k in q])
T.send(p)
