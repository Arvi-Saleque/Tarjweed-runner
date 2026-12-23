# P1-C: nature, ground, water and light

**Stage 1 of 2: only the Home scene.** The owner looks at it first; My
Village, the mini-games and the runs still have the old plants. Nothing in
gameplay, curriculum, recordings, saves or button functions changed.

![Before and after](home_before_after.jpg)
![Low and High](home_low_high.jpg)
![Plants](plants.jpg)

## How it is made

- **Plants** (`tools/blender/nature/plants.py`, 30 models, 4 to 930 triangles,
  each with a lighter `_low` version): a crown is a few dark leafy balls with
  ragged leaf cards round them. The leaves, ferns, flowers, bark and rock are
  cut from Quaternius' Stylized Nature MegaKit and laid together again as
  mango, jackfruit, krishnachura, coconut, palmyra, banana and bamboo. The
  pack's own trees have 3,000 to 10,000 triangles each, too many for a 2 GB
  phone.
- **One texture, one material** for every plant (`T_Nature.png`, 1024). The
  vertex colour carries the paint; its alpha says how far the wind moves that
  point, so plants still sway after being joined into one mesh.
- **Ground**: one painted map of the whole place (`T_HomeMap.png`, 512: earth,
  wet sand, soft shadow, depth of the water) over a plain mesh. The shader
  breaks the edges with a small detail texture, so paths fade into grass and
  no pattern repeats. The soft shadow is there on Low too.
- **Water**: colour by depth from that map, a breathing line of foam, light
  nets, rings round the ducks and a wake behind the sail boat (all rings in
  one draw call). Low reads one noise texture instead of two and has no glints.
- **Plan**: `home_plan.py` holds the river, paths, rice and the places of the
  buildings and trees. Move something there and in `home_village.gd` together.
- **Light**: mood `clear`: blue sky, soft clouds, neutral sun, no yellow haze.
- **Camera**: lower; the whole child is in view, and Doel sits on a rock
  beside the child and looks at the player.

```
python tools/blender/nature/paint.py
blender -b --python tools/blender/nature/build_nature.py -- all export
```

## Cost of Home compared with P1-B

PC only (RTX 3060 Ti, 1600x900, Compatibility renderer), same scene, seed and
time, 240 frames, the two versions in turn. **The camera is not the same**: it
moved on purpose. The PC was busy during part of the measuring, so the times
are the quietest run of each version (3 or more runs each).

| | Draw calls | Triangles | Frame ms | GPU ms | Textures MB |
|---|---|---|---|---|---|
| Low | 145 → 153 | 110k → 79k | 1.7 → 1.5 | 0.51 → 0.49 | 36.5 → 38.7 |
| Medium | 169 → 173 | 187k → 181k | 1.8 → 1.7 | 1.00 → 1.04 | 98.5 → 100.6 |
| High | 169 → 173 | 187k → 181k | 1.9 → 1.7 | 1.01 → 1.04 | 98.5 → 100.6 |

The nature files add about 3.0 MB to an Android build before compression.

**No phone was measured.** Leaf cards are cut out with alpha, which costs a
phone's graphics chip more than a PC's. That is the first thing to look at on
a 2 to 3 GB phone.

## Sources and licenses

| Used | Author | Source | License | In |
|---|---|---|---|---|
| Leaves, fern, flowers, bark, rock texture; three rocks | Quaternius, "Stylized Nature MegaKit" (Standard, free) | [quaternius.itch.io/stylized-nature-megakit](https://quaternius.itch.io/stylized-nature-megakit) | CC0 1.0 | `T_Nature.png`, `rock_a` to `rock_c` |
| Ground054, Ground103 (earth) | ambientCG | [Ground054](https://ambientcg.com/a/Ground054), [Ground103](https://ambientcg.com/a/Ground103) | CC0 1.0 | green channel of `T_Ground.png` |

Everything else (fronds, banana leaf, bamboo, rice, reeds, kash, shapla,
clouds, grass blades, all plant shapes) is painted or built by the scripts.

Downloaded and not used: ambientCG Ground037, Ground048, Grass001, Grass004;
nine Quaternius models from Poly Pizza (five palms, two bamboos, a lily pad,
a plant), all CC0, too angular beside the new set. Seen and not taken: the
banana trees, water lilies and lotus on Poly Pizza are CC-BY; no free mango,
jackfruit or rice model with a clear license was found.
