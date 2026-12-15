#!/usr/bin/env bash
# Rebuilds every model in assets/Kit/ from the free CC0 source packs.
#
#   QUAT=/path/to/"FreeModels by Quaternius[Patreon]"   (github.com/beep2bleep/FreeAssetsByKenneyNLandQuaternius)
#   KNAT=/path/to/kenney_natureKit_2.1                   (kenney.nl/assets/nature-kit, mirror github.com/ETdoFresh/kenney.nl)
#   KCAR=/path/to/kenney_car-kit                         (kenney.nl/assets/car-kit, mirror github.com/Arslan12216775/kenney_car-kit)
#   PY=python with the bpy module (pip install bpy)      or: blender -b --python bake_kit.py -- ...
#
#   QUAT=... KNAT=... KCAR=... PY=... tools/blender/bake_all.sh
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
bake --in "$FN/BigTree.blend"   --mode prop --foliage 4FA23F --height 7.5 --out "$N/puffy_tree_a.glb"
bake --in "$FN/BigTree2.blend"  --mode prop --foliage 3C8E3E --height 8.5 --out "$N/puffy_tree_b.glb"
bake --in "$FN/Tree.blend"      --mode prop --foliage 74B53A --height 6.0 --out "$N/puffy_tree_c.glb"
bake --in "$FN/SmallTree.blend" --mode prop --foliage 5DAA48 --height 3.6 --out "$N/puffy_tree_small.glb"
# Flowering trees of Bangladesh: krishnachura (flame red) and radhachura (yellow).
bake --in "$FN/Tree.blend"      --mode prop --foliage E9522B --height 6.5 --out "$N/krishnachura.glb"
bake --in "$FN/BigTree.blend"   --mode prop --foliage F2C230 --height 7.0 --out "$N/radhachura.glb"
bake --in "$FN/BigBush.blend"    --mode prop --foliage 4C9C44 --height 1.6 --out "$N/puffy_bush_a.glb"
bake --in "$FN/BiggerBush.blend" --mode prop --foliage 3F8F45 --height 2.2 --out "$N/puffy_bush_b.glb"
bake --in "$FN/Bush.blend"       --mode prop --foliage 68AE45 --height 1.2 --out "$N/puffy_bush_c.glb"
bake --in "$FN/Flower.blend"  --mode prop --height 0.9 --out "$N/flower_a.glb"
bake --in "$FN/Flower2.blend" --mode prop --height 0.8 --out "$N/flower_b.glb"
bake --in "$FN/Flower3.blend" --mode prop --height 0.8 --out "$N/flower_c.glb"
bake --in "$TP/Tree1.blend" --mode prop --foliage 4E9A3A --height 6.5 --out "$N/round_tree_a.glb"
bake --in "$TP/Tree2.blend" --mode prop --foliage 5AA542 --height 5.5 --out "$N/round_tree_b.glb"
for r in 1 3 5 7; do bake --in "$RP/Rock$r.blend" --mode prop --saturate 0.2 --bevel 0.02 --out "$N/rock_$r.glb"; done
# Kenney Nature Kit: palms, lilies, grass, bamboo, logs, rocks.
for k in tree_palmDetailedTall tree_palmBend tree_palmDetailedShort plant_bushDetailed grass_large crops_bambooStageB rock_largeA rock_largeC rock_smallB rock_smallFlatA; do
  bake --in "$KG/$k.glb" --mode prop --foliage 5DAA48 --out "$N/k_$k.glb"
done
for k in lily_large lily_small; do bake --in "$KG/$k.glb" --mode prop --leaf-hues-only --foliage 3E9A4C --out "$N/k_$k.glb"; done
for k in flower_redA flower_yellowA flower_purpleA; do bake --in "$KG/$k.glb" --mode prop --leaf-hues-only --foliage 4F9E40 --out "$N/k_$k.glb"; done
for k in log stump_round; do bake --in "$KG/$k.glb" --mode prop --out "$N/k_$k.glb"; done
# Clouds.
for c in "" 2 5 9; do bake --in "$CP/Cloud$c.blend" --mode prop --height 4 --out "$S/cloud$c.glb"; done
# Fish (animated, kept as they are).
for i in 1 2 3; do bake --in "$FP/Fish$i.blend" --mode keep --out "$F/fish$i.glb"; done
# Cars (Kenney Car Kit): the main body colour goes to a "Paint" surface the garage recolours.
for c in suv hatchback-sports truck sedan-sports; do
  bake --in "$KCAR/Models/GLB format/$c.glb" --mode vehicle --out "$V/car_$c.glb"
done
