"""The ground and the water of the canal (plan.py), made as those of the fishing pond are.
  blender -b --python tools/blender/canal/land.py"""
import math, os, sys, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy
import things as T
spec = importlib.util.spec_from_file_location("canal_plan", os.path.join(HERE, "plan.py")); plan = importlib.util.module_from_spec(spec); spec.loader.exec_module(plan)
T.plan = plan; T.F.OUT = os.path.join(plan.ROOT, "assets", "premium", "canal")
bpy.ops.wm.read_factory_settings(use_empty=True); sm = T.F.sm
haze = lambda x, z: (sm(-20, -62, z), .5 + .25 * math.sin(x * .55 + 2 * math.sin(z * .31)) + .25 * math.sin(z * .63 + 1.7 * math.sin(x * .27)), 1)
T.send(T.surface("canal_land", lambda d: True, plan.height, haze)); T.send(T.surface("canal_water", lambda d: min(d) < .10, lambda x, z: 0.0, lambda x, z: (1, 1, 1)))
