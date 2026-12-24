# The shared clip library of the premium kids (every outfit, boy and girl,
# uses the same rig): assets/premium/characters/kid_anims.glb
# blender -b --python build_anims.py
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import importlib
import kidlib as K
import kidanim as A
for m in (K, A):
    importlib.reload(m)

K.clear_scene()
arm, actions = K.load_ual()
K.shrink_to_kid(arm)
clips = A.take_ual(arm, actions)
clips.update(A.custom_clips(arm))
print("CLIPS", len(clips), sorted(clips))
print("GLB", K.export_anim_library(os.path.join(K.GAME_OUT, "kid_anims.glb"), arm, list(clips.values())))
