# How it looks and moves (phase 15, 1 January 2027)

**In one line:** all 393 stories of the four stages were watched frame by frame by a new test. 31 times somebody turned round within one picture, leapt to another place or glided along without moving the feet. 29 of them are mended; the other two are too small to see.

Before and after (PC only): `art_source/polish_2027-01-01/` (`walk_before_after.jpg`: old above, new below; `places_after.jpg`; `mv_before.txt`: the 31).

## The new test: `tests/move_check`

It plays every story by itself and watches whoever has legs: walking backwards or sideways, gliding while standing, treading on the spot, leaping, turning at once. What happens behind a cut of the camera does not count. Six parts at once take one minute.

**What it does not see:** 50 of the 53 stories of stage 1 and 22 later ones wait for a special movement of the finger; the test follows them only up to there (or for 150 seconds). Stage 1 was looked at in its 22 films. It judges the child and Doel, not the villagers.

## Mended

| What was wrong | Where | Why, and what was done |
|---|---|---|
| The child turned round within one picture before it walked | 19 stories of stages 2, 3, 4 | the turn was set at once; it takes a quarter of a second now, the short way round |
| People stood somewhere else all at once while the camera glided on | 4.02, 4.06, 4.07, 4.09, 4.13 | the picture goes soft for a moment, and there they stand |
| The child leapt into the cart and the basket | 4.15, 4.17, 4.19 | a small hop into the seat, half a second |
| Three people glided over the hanging bridge with still feet | 4.19 | they walk now |
| The child trod on the spot after a gesture | 3.9 | two gestures at once: the first one's end brought back an old walk. Mended at the root (`kid_character.gd`), for every gesture in the game. It could also leave a child waving for ever |
| Waving in the middle of a walk | any place with a story walk | no idle gesture while the feet go |
| Doel giant at the upper edge as the camels start | 4.25 | her place moved |
| Signs over Uncle Hamid's face | 4.21 (book and map) | he stands beside them; the three of the map hang lower |

No character, place or approved picture was replaced; no step was added or taken away.

## The rest of the list

| Point | Finding |
|---|---|
| Blinking, smiling, small movements at rest | there already: each child blinks in its own time, smiles now and then, looks round |
| Shaking camera | none in lessons. In the run only a short, small one when something is hit |
| Missing textures, flicker, edges of the world | none seen on more than 2,000 pictures of this night. Flicker shows only in movement: the films (22 of stage 1, 21 of murakkab) show none |
| Arabic under effects | none after the mending in phases 3 and 8 |
| New shaders, more particles | none added |

## Open

2. In many lessons the board covers a part of the child behind it. It is meant so (the letter comes first) and was approved.
3. Doel's bubble in 4.25 lies over the riders' heads for a few seconds.
4. In 1.13 something glides for 0.4 seconds as the letter arrives; not to be seen with the eye.
5. Do feet slide a little *while* walking? Only the eye of a person on a phone can tell; the test measures direction and standing still, not the length of each step.
