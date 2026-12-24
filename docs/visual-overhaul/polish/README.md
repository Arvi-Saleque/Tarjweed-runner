# P2-B.8 Polish of all places together

Every place of P2-B was walked through from near by (left, middle, right, High and Low) with a new test scene,
`tests/place_tour.tscn`, and every game was looked at from its first frame on.

![All places](places.jpg)

## Found and put right

| Kind | What | Now |
|---|---|---|
| Wrong reaction | My Village: a tap on the paper lanterns, the stars or the hill's lamps would have blown them up to several times their size | they swell and come back to their own size; a new check taps everything that can be earned, twice (`tests/village_poke_check.tscn`) |
| Floating | Clouds: Doel stood in the air; the boat lay on grass, its pond was under the land | she sits on a little cloud; pond and boat on the flat part |
| World's edge | Clouds: the far woods ended in a hard line above the land; valley: the hills' cut lower edge showed | both sunk into the land |
| Clipping | A farmer stood in a bush, a cow in the haystack (valley); a moored boat lay before the left landing place (boat race) | moved |
| Letters covered | Harakat factory: the middle bubble hid the dot of ب on the sign; stars and doors touched the sign | lower and nearer |
| Letters covered | Fruit garden: the fruit hung before the hero's face | the hero holds it at the side |
| Broken shape | Detective: the wall beside the doors had a gap, the leaf was lost in the wall | rebuilt |
| Ragged | Mustard rows stood at odd angles and showed as spikes | in rows |
| Transition | Board games: the way in of the railway and of the shop began too near, behind the sign | only a small drift behind the sign |
| Pictures | Small pictures on the sign were white boxes for a frame (nobody held the texture) | kept while the game runs |
| Text | Hints over trees were hard to read (boat race, butterflies, fireflies, tracing) | outlined |
| Letters covered | Worlds 3 and 5 to 7, where a recording is still missing: the Bangla name in its place lay over the new sign, in the door game over the middle door's letters (#75 alone still has this) | a small plate on the sign's lower edge; doors and lamps stand a little nearer |
| Letters covered | The right bridge: the joined letters stood on the picture of the bridge | the bridge stands further right |
| Home | The board by the maktab's steps was built from boxes | the letter board of My Village, same letters |

Also gone: the code-built toy models nobody uses any more (`props3d.gd`: chest, ducks, train, doors, nest, fruit ...) and
the people of the three old presets.

## What was looked at and left as it is

- Speech boxes of Doel can lie over the lower left thing for the three seconds she explains a game; they step aside from
  letters where there is room, as before. This belongs to the interface (P3).
- The palms far away are flat pictures. From the games' own cameras this does not show.

## Cost

See the table of all places in `docs/visual-overhaul/overnight-review/README.md`. PC only, **not measured on a phone**.

## Checked

- The whole suite: 41 of 41 parts, 0 failed checks, no script errors (one part is new: `village_poke_check`).
- `tests/place_tour.tscn`: fifteen places, High and Low.
