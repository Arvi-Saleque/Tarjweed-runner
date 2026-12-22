# Premium child game prototype (phase 1)

A first pass at a premium look for the child game, on five screens only.
The owner reviews this direction before it is applied to the whole game.

## What changed

| Area | Before | Now |
|---|---|---|
| Home | 3D road diorama, ribbon, rows of labelled cards | Living 3D village (`scripts/ui/premium/home_village.gd`): maktab, field, pond with ducks and ripples, butterflies, swaying trees, drifting clouds, chimney smoke, Doel flying between spots, the child's hero on the road. Three round pictures float over places: maktab = আমার কায়দা, field = খেলাঘর, road gate = the map. One big ▶ with the next letters under it. Rides behind one round picture. Tapping the hero, Doel or the pond makes them react. |
| World 1 map | Wooden board, 17 world buttons, mission grid, beige panel | Painted storybook land (`scripts/learning/premium/storybook_land.gd`): paddy and huts, river ghat, tea hills, Sundarbans with a deer, a fair with a turning nagordola, a river with two bridges. Drawn once into a texture; only a small layer moves. Done stops are gold medals with stars, the current stop is a big breathing ▶ with the hero, later stops are small stones. Worlds hide behind one round button. Other Worlds keep the old map for now. |
| First letter intro | Beige panel with plain tiles | The maktab classroom in 3D behind thick paper cards (`letter_card.gd`): coloured tab, speaker, copybook lines, soft lifted shadow. Each card is written in again right to left with a golden pen light while Doel names it. Step chips are now a trail of round pictures. |
| Fishing | Pull a float and let go over a fish | Row the boat (with the rod) to the fish; the hook drops; the right fish bites; pull the rod up and the fish leaps into the boat's basket. Wake, rocking lily pads. Tap a fish to row there. |
| Treasure | Lantern in a cave | Sunny village yard: carry the spade to a mound, dig (the hero digs, clods fly, the hole grows, the chest pushes up), then the key turns in the lock and the lid bounces open. |
| Train | Drag carriages, pull a lever at the end | After each carriage couples (with a jolt and steam), push the engine: it chugs off with smoke and comes round again. The lever still sends the full train at the end. |
| Completion | Beige panel, stars, buttons | The child's village in 3D: the hero cheers, Doel hops, three stars fly in one by one with bursts, collectibles flip in as round cards, the new village piece rises on a glowing ring, one big ▶ with village and map as round pictures. |
| Every mini-game header | "আবার শোনো" text button, beige title, "১/৩" | Round sound button, soft title pill, round progress dots. |

Shared drawn controls: `scripts/ui/premium/soft_ui.gd` (PlayOrb, OrbButton, PlaceBadge, Glow) and `soft_draw.gd`.

## Learning safety

- Answers are never shown before the child tries; mistakes, slips and hints are counted as before (input checks pass).
- Drag steps all keep a tap alternative.
- Harakat position fix: `act_factory` said to put every haraka on top of the letter. Now: যবর and পেশ on top, যের below. Two new lines for Worlds 5 and 7 (`act_factory_tanween`, `act_factory_khari`). `act_factory` keeps its ID but needs a new recording.
- No save keys, recording IDs or Qaida manifests changed.

## Tools

- `tests/premium_shots.tscn` full-resolution shots of the seven screens with draw calls and frame time (`PREMIUM_LEVEL=low` for the phone level).
- `tests/premium_demo.tscn` the review video (real finger gestures pushed as input).
