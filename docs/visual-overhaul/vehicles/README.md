# P2-A Vehicles: the four flagships

First checkpoint. One car, one bicycle, one traditional boat and one airplane are
new; **every other vehicle is unchanged** until the owner has seen these.
Lessons, speeds, lanes, collisions, unlocks, saves and vehicle ids are as before.

![Before and after](before_after.jpg)

![Turnaround, Blender](turnaround.jpg)

![In the game](in_game.jpg)

![Garage](garage.jpg)

![All six outfits](six_outfits.jpg)

## Inventory: what there is

| Mode | Vehicle (id) | Opens with | Was made of | Now |
|---|---|---|---|---|
| Car | Jeep (`jeep`) | from the start | Kenney toy car | **new** |
| Car | Small car (`mini`) | from the start | Kenney toy car | later |
| Car | CNG (`cng`) | 4 stars | built in code | later |
| Car | Pickup (`pickup`) | 10 stars | built in code | later |
| Car | Sports car (`sports`) | 18 stars | Kenney toy car | later |
| Bike | Bicycle (`bicycle`) | from the start | built in code | **new** |
| Bike | Scooter (`scooter`) | from the start | built in code | later |
| Bike | Rickshaw (`rickshaw`) | 4 stars | built in code | later |
| Bike | Motorbike (`motorbike`) | 10 stars | built in code | later |
| Boat | Dingi (`dingi`) | from the start | built in code | **new** |
| Boat | Painted boat (`painted`) | from the start | built in code | later |
| Boat | Sail boat (`sail`) | 4 stars | built in code | later |
| Boat | Fishing boat (`fishing`) | 10 stars | built in code | later |
| Plane | Small propeller plane (`small`) | the one children fly | Quaternius | **new** |
| Plane | Jet, airliner, seaplane, biplane, stunt plane | cannot be chosen in the learning game | Quaternius | later, if wanted |

- **Stars** come only from learning letters. Nothing is bought.
- **Looks:** 7 colours (gold opens by learning), 3 wheels (3 sails for boats), 5 stickers, saved per vehicle (`garage_car`, `garage_bike`, `garage_boat`).
- **The garage has three tabs: car, bike, boat.** Planes have no tab, no colour choice and no unlocks in the learning game; children always fly the small one. Adding a plane tab would be a new feature, so it was not done.

## What is new

| | Model | Movement |
|---|---|---|
| **Jeep** | rounded open body, cage, windscreen, dashboard with dials, steering wheel, seats, mirrors, lamps front and back, spare wheel, number plate, tyres with tread, spoked rims | wheels roll with the speed, front wheels and steering wheel turn, springs, a little roll in a turn, squash after a hop |
| **Bicycle** | bent step-through frame, spokes, chain, mudguards, carrier, bell, lamps, woven basket with maktab books | pedals and crank turn, **feet stay on the pedals**, pedals stay level, bars turn, leans into a lane change |
| **Dingi** | planked hull lifted at both ends, painted plank and yellow stripe, eye on the bow, marigold garland, ribs, floor boards, seat with a gamchha, guavas, rope | **real strokes**: the blade goes in ahead, pulls back through the water, comes out and swings forward; after four strokes the paddle changes sides and the hands change places. Drops and a ring where it dips, a wake, rocking |
| **Small plane** | chubby body, one low wing with turned-up tips, roundels in the flag's colours, radial engine, open cockpit with padded rim, dials and stick, wheels in spats | propeller, banking, bobbing, soft wing-tip trails, white exhaust puffs |

**The child is part of it.** `scripts/adventure/rider_hold.gd` bends each arm and leg after the riding
clip so that hands and feet reach their places. All six outfits share the skeleton, so it
fits all. In the plane the child used to be invisible; now it sits in the open cockpit.

Two old mistakes went on the way: star and moon stickers, and the star wheels, stood
edge-on and could hardly be seen (all vehicles); the bicycle ignored the chosen wheels.

## Letters stay free

`adventure_check` measures how much of a letter card the ride hides from 35 m to 5 m. The child's
head in the plane first hid 17% of a card (10% is allowed), so this plane flies 0.36 m
lower. Now 0% for car, bicycle, boat and plane. The lifted cards are untouched.

## How it is made

- Base models from [poly.pizza](https://poly.pizza), all Poly by Google, **CC BY 3.0** (commercial use allowed with the
  name; checked on each model's page): "Truck", "Tire", "Steering wheel", "Bicycle", "Canoe", "Paddle", "Airplane". Links in `CREDITS.md`;
  the names also stand in the game (Settings > ছবি). 293 models were looked through there, and Sketchfab's list of
  free licences. Its Bangladeshi boats are 14 to 115 thousand triangles and need a login to download.
- `tools/blender/vehicles/`: `parts.py` takes a model apart, `shop.py` paints and bakes the soft shadow,
  `build_vehicles.py -- jeep bicycle dingi small` builds full and Low models, `render.py` makes the turnaround.
- **One material, one picture:** the village's `T_Village.png`. The vertex alpha says what a face is made of (garage
  colour, second colour, shiny, lamp, matt), so the garage colour costs no extra draw call.

| | Draw calls | Triangles, before | Triangles now | Low |
|---|---|---|---|---|
| Jeep | 8 → 7 | 9,558 | 11,086 | 4,784 |
| Bicycle | 41 → 7 | 4,368 | 5,883 | 3,567 |
| Dingi | 18 → 3 (with its wake) | 4,692 | 6,508 | 3,510 |
| Small plane | 4 → 4 | 880 | 5,885 | 2,953 |

Added to the game: about 1.3 MB before the package is compressed. No new picture.

## Cost (this PC only)

Old = P1-D.3 (`a232f0d`, #67), new = this branch. Median of five runs each, old and new in turn;
1600x900, no frame limit. "Village run" has no vehicle and the same code in both: its difference (up to
0.6 ms on High) shows how much the measuring itself wavers.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Village run | 191 → 191 | 76 → 76 | 2.69 → 2.68 | 3.73 → 3.29 | 0.67 → 0.67 | 57 → 57 |
| Bicycle, Sylhet | 223 → 203 | 85 → 92 | 2.87 → 2.84 | 3.85 → 4.03 | 0.75 → 0.72 | 58 → 58 |
| Car, Marine Drive | 232 → 227 | 114 → 108 | 2.89 → 2.84 | 3.72 → 3.49 | 0.85 → 0.84 | 59 → 59 |
| Boat, haor | 225 → 215 | 84 → 91 | 3.01 → 3.20 | 4.09 → 4.50 | 0.90 → 0.87 | 60 → 60 |
| Airplane | 192 → 204 | 69 → 87 | 2.28 → 2.38 | 2.98 → 3.15 | 0.65 → 0.77 | 60 → 60 |
| Fair | 194 → 194 | 87 → 87 | 2.76 → 2.64 | 3.47 → 3.36 | 0.80 → 0.81 | 63 → 63 |
| Boat, Barishal | 217 → 206 | 97 → 103 | 2.76 → 2.81 | 3.43 → 3.74 | 0.78 → 0.79 | 64 → 64 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Village run | 273 → 273 | 174 → 174 | 3.89 → 3.68 | 5.09 → 4.56 | 0.93 → 0.93 | 61 → 61 |
| Bicycle, Sylhet | 249 → 247 | 156 → 171 | 3.47 → 3.23 | 5.09 → 4.13 | 0.95 → 0.94 | 63 → 63 |
| Car, Marine Drive | 280 → 276 | 198 → 209 | 3.66 → 3.69 | 4.50 → 4.73 | 1.08 → 1.10 | 63 → 63 |
| Boat, haor | 255 → 247 | 139 → 151 | 3.65 → 3.51 | 4.54 → 4.33 | 0.97 → 1.05 | 65 → 65 |
| Airplane | 261 → 276 | 159 → 196 | 3.49 → 3.37 | 4.43 → 4.04 | 0.94 → 1.02 | 65 → 65 |
| Fair | 269 → 271 | 200 → 205 | 3.48 → 3.59 | 4.17 → 4.96 | 1.05 → 1.07 | 68 → 68 |
| Boat, Barishal | 270 → 274 | 213 → 225 | 3.59 → 3.77 | 4.50 → 5.06 | 1.13 → 1.08 | 69 → 69 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Village run | 318 → 318 | 547 → 547 | 4.47 → 3.89 | 6.07 → 4.88 | 1.10 → 1.14 | 63 → 63 |
| Bicycle, Sylhet | 275 → 272 | 424 → 436 | 3.18 → 3.51 | 3.79 → 4.24 | 0.97 → 1.02 | 65 → 65 |
| Car, Marine Drive | 352 → 349 | 433 → 452 | 4.08 → 4.63 | 5.09 → 5.76 | 1.24 → 1.25 | 65 → 65 |
| Boat, haor | 293 → 303 | 235 → 278 | 3.66 → 4.13 | 4.31 → 4.97 | 1.04 → 1.18 | 67 → 67 |
| Airplane | 326 → 315 | 521 → 499 | 3.62 → 3.55 | 4.63 → 4.31 | 1.10 → 1.16 | 67 → 67 |
| Fair | 328 → 331 | 494 → 508 | 3.95 → 3.80 | 4.94 → 4.81 | 1.26 → 1.29 | 70 → 70 |
| Boat, Barishal | 336 → 325 | 521 → 513 | 4.05 → 3.92 | 4.82 → 4.57 | 1.21 → 1.17 | 71 → 71 |

Nothing here is clearly slower or faster: the differences are as large as the wavering. **Not measured on a phone.** 30 FPS
on a low-end Android phone stays a target, not a result.

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks.
- New in `script_check`: all six outfits ride all four vehicles; no hand or foot stays more than 5 cm short of its place (worst: 4.4 cm, at the far end of a paddle stroke).
- `tests/vehicle_fit.tscn` shows a rider from four sides or in six outfits; `tests/life_film.tscn` with `FILM_ORBIT=1` goes round a moving vehicle.

Videos on the owner's PC: `art_source/p2a_flagships.mp4`, `art_source/p2a_before_after.mp4`.

## Also in this branch

A little more life where the owner asked for it, on Medium and High only: children waiting for the waves and
fish in the surf at the beach, a buyer on the middle boat of the floating market, a child
hurrying to the wheel and an old man resting at the fair.

## The other ten

Made in P3 scene 11 the same way, with their numbers there: [the garage](../garage/README.md).
