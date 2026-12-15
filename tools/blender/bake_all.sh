#!/usr/bin/env bash
# Rebuilds every model in assets/Kit/ from the free CC0 source packs.
#
#   QUAT=/path/to/"FreeModels by Quaternius[Patreon]"   (github.com/beep2bleep/FreeAssetsByKenneyNLandQuaternius)
#   KNAT=/path/to/kenney_natureKit_2.1                   (kenney.nl/assets/nature-kit, mirror github.com/ETdoFresh/kenney.nl)
#   KTOY=/path/to/"Toy Car Kit/Models/GLB format"      (kenney.nl/assets/toy-car-kit)
#   PY=python with the bpy module (pip install bpy)      or: blender -b --python bake_kit.py -- ...
#
#   QUAT=... KNAT=... KTOY=... PY=... tools/blender/bake_all.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
PY="${PY:-python3}"
B="tools/blender/bake_kit.py"
N="assets/Kit/nature"; S="assets/Kit/sky"; F="assets/Kit/fish"; V="assets/Kit/vehicles"
mkdir -p "$N" "$S" "$F" "$V"
FN="$QUAT/Nature/.Textured Fantasy Nature - Mar 2017/Blends"
TP="$QUAT/Nature/TreePack - Jul 2016/Blends"
BP="$QUAT/Nature/Bush Pack - Jun 2016/Blends"
RP="$QUAT/Nature/RocksFlowersGrassPack - Jul 2016/Blends"
CP="$QUAT/Nature/Cloud Pack - Jun 2016/Blends"
FP="$QUAT/Characters and Animals/Fish Pack Animated - Apr 2018/Blends"
KG="$KNAT/Models/GLTF format"
bake() { "$PY" "$B" "$@" >/dev/null 2>&1 || { echo "FAILED: $*"; exit 1; }; echo "ok ${*: -1}"; }

# Big round village trees (Quaternius), leaves pushed to Bangladeshi greens.
bake --in "$FN/BigTree.blend"   --mode prop --canopy 0.32 --foliage 4FA23F --height 7.5 --out "$N/puffy_tree_a.glb"
bake --in "$FN/BigTree2.blend"  --mode prop --canopy 0.32 --foliage 3C8E3E --height 8.5 --out "$N/puffy_tree_b.glb"
bake --in "$FN/Tree.blend"      --mode prop --canopy 0.32 --foliage 74B53A --height 6.0 --out "$N/puffy_tree_c.glb"
bake --in "$FN/SmallTree.blend" --mode prop --canopy 0.32 --foliage 5DAA48 --height 3.6 --out "$N/puffy_tree_small.glb"
# Flowering trees of Bangladesh: krishnachura (flame red) and radhachura (yellow).
bake --in "$FN/Tree.blend"      --mode prop --canopy 0.32 --foliage E9522B --height 6.5 --out "$N/krishnachura.glb"
bake --in "$FN/BigTree.blend"   --mode prop --canopy 0.32 --foliage F2C230 --height 7.0 --out "$N/radhachura.glb"
bake --in "$FN/BigBush.blend"    --mode prop --canopy 0.32 --foliage 4C9C44 --height 1.6 --out "$N/puffy_bush_a.glb"
bake --in "$FN/BiggerBush.blend" --mode prop --canopy 0.32 --foliage 3F8F45 --height 2.2 --out "$N/puffy_bush_b.glb"
bake --in "$FN/Bush.blend"       --mode prop --canopy 0.32 --foliage 68AE45 --height 1.2 --out "$N/puffy_bush_c.glb"
bake --in "$FN/Flower.blend"  --mode prop --height 0.9 --out "$N/flower_a.glb"
bake --in "$FN/Flower2.blend" --mode prop --height 0.8 --out "$N/flower_b.glb"
bake --in "$FN/Flower3.blend" --mode prop --height 0.8 --out "$N/flower_c.glb"
bake --in "$TP/Tree1.blend" --mode prop --foliage 4E9A3A --height 6.5 --out "$N/round_tree_a.glb"
bake --in "$TP/Tree2.blend" --mode prop --foliage 5AA542 --height 5.5 --out "$N/round_tree_b.glb"
for r in 1 3 5 7; do bake --in "$RP/Rock$r.blend" --mode prop --saturate 0.2 --bevel 0.02 --out "$N/rock_$r.glb"; done
# Kenney Nature Kit: palms, lilies, grass, bamboo, logs, rocks.
kn() { local k=$1 h=$2; shift 2; bake --in "$KG/$k.glb" --mode prop --height "$h" "$@" --out "$N/k_$k.glb"; }
kn tree_palmDetailedTall 9.0 --foliage 3E9A3A --bark 8C7A64
kn tree_palmBend 7.5 --foliage 48A23E --bark 8C7A64
kn tree_palmDetailedShort 6.0 --foliage 3A9238 --bark 8C7A64
kn plant_bushDetailed 1.1 --foliage 5DAA48
kn grass_large 0.55 --foliage 6CB54C
kn crops_bambooStageB 4.5 --foliage 7DB144
kn rock_largeA 1.3 --foliage 5DAA48
kn rock_largeC 1.6 --foliage 5DAA48
kn rock_smallB 0.6 --foliage 5DAA48
kn rock_smallFlatA 0.2 --foliage 5DAA48
kn lily_large 0.32 --leaf-hues-only --foliage 3E9A4C
kn lily_small 0.14 --leaf-hues-only --foliage 3E9A4C
kn flower_redA 0.6 --leaf-hues-only --foliage 4F9E40
kn flower_yellowA 0.5 --leaf-hues-only --foliage 4F9E40
kn flower_purpleA 0.55 --leaf-hues-only --foliage 4F9E40
kn log 0.5
kn stump_round 0.6
# Clouds.
for c in "" 2 5 9; do bake --in "$CP/Cloud$c.blend" --mode prop --height 4 --out "$S/cloud$c.glb"; done
# Fish (animated, kept as they are).
for i in 1 2 3; do bake --in "$FP/Fish$i.blend" --mode keep --out "$F/fish$i.glb"; done
# Cars: Kenney Toy Car Kit 1.2 (kenney.nl/assets/toy-car-kit, mirror
# github.com/eturner58/game-assets "kenney/3D assets/Toy Car Kit"), set
# KTOY to its "Models/GLB format" folder. Open toy cars, so the child's hero
# shows in the seat; the main colour becomes the garage's "Paint" surface.
for c in suv speedster racer; do
  bake --in "$KTOY/vehicle-$c.glb" --mode vehicle --scale 3.0 --out "$V/toy_$c.glb"
done
