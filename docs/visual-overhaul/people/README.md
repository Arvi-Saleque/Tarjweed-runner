# P1-D.2 Living world: the people

First checkpoint: sixteen villagers are made and move; **only Home** has a few of
them. The other places (P1-D.3) wait for the owner's review.

![All sixteen](people.jpg)

![Every side](turnarounds.jpg)

## Who they are

| Person | Clothes and things | Work |
|---|---|---|
| Farmer | vest, short check lungi, gamchha, mathal (bamboo hat), sickle | harvests, sows |
| Boatman | fotua, lungi, gamchha round the head, long oar | rows standing |
| Fisherman | vest, lungi, gamchha, net | throws the net, pulls it in |
| Imam, maktab teacher | long white panjabi, tupi, beard, book | teaches, reads |
| Maktab boy and girl | panjabi and tupi; dress and white hijab; book | walk with the book, read |
| Village mother | kameez, salwar, orna over the head | talks, walks |
| Shopkeeper | fotua, apron, lungi, a bag of goods | hands things over, talks |
| Tea seller | fotua, lungi, gamchha, kettle, cup | pours, serves |
| Tea garden worker | sari over the head, blouse, basket on the back | picks with both hands |
| Fruit seller | fotua, lungi, tupi, fruit basket | sells, sits and talks |
| Elder | panjabi, shawl, white beard, tupi, stick | leans on the stick, walks slowly |
| Station master | navy uniform, cap, green flag | gives the signal |
| Fair visitors | father, mother, a girl with a balloon | walk hand in hand |

Everybody also stands, blinks, walks, looks round, talks, greets (salam with the
hand on the heart), waves and sits: 24 clips for grown-ups, 11 for children.

![The clips](clips.jpg)

![Hand in hand](family.jpg)

## Home

![Home with people](home_people.jpg)

- the boatman stands in the red-sailed boat and rows it up and down the river;
- the farmer cuts the golden rice beside the path;
- two pupils come over the bamboo bridge with their books and go into the maktab,
  and come again after a while;
- the shopkeeper stands by his stall at the fair.

Five people, no more. Two small birds and a butterfly left to make room, so Home
has 31 living things on Medium and 23 on Low (one pupil). No button is covered.

![Home on Low](home_low.jpg)

## How it works

- **Not enlarged children.** Grown-ups have their own proportions (about 4.7 heads
  tall, the hero 3.6), skull, nose, jaw, smaller eyes, stronger brows, and hands
  and shoulders to match; the elder stoops. Faces, eyes, cloth and hands come
  from the P0.5 kit, so they belong to the hero's family.
- **One skeleton in two sizes, one cloth picture for all.** `wear.py` sews clothes
  from the same pieces (lungi, fotua, panjabi, sari, gamchha, beard, tupi ...) on
  the child's pose, `build_people.py` stretches them to the grown-up skeleton,
  `moves.py` holds the clips (half from the library, half made here).
- **In the game** people run in the animals' system (`scripts/world/animals.gd`): the
  graphics chip bends the bodies, no skeleton per person. New ways of life: `route`
  (a walk that starts again) and `ride` (on a boat).
- **Light:** 3,800 to 5,000 triangles each, 1,500 to 2,300 in the light model. Low
  uses the light models for all; on every level the distant ones use them and are
  thought about on every second frame. Nothing runs while Home is hidden.
- Rebuild: `build_people.py -- paint export rigs`, then `pack_animals.gd`.
  `tests/animal_gallery.tscn` with `WHO=people` shows everybody.

## Cost (PC only)

Against #65 (animals only), five runs of each in turn, the middle run.

| Home | Draw calls | Triangles | Frame, median | Frame, p95 | Graphics chip | Textures |
|---|---|---|---|---|---|---|
| Low | 159 → 163 | 89k → 95k | 1.78 → 1.79 ms | 2.37 → 2.25 ms | 0.51 → 0.52 ms | 40 → 42 MB |
| Medium | 187 → 197 | 229k → 253k | 2.17 → 2.30 ms | 2.98 → 3.06 ms | 1.07 → 1.07 ms | 102 → 104 MB |
| High | 187 → 197 | 229k → 253k | 2.20 → 2.20 ms | 2.75 → 2.85 ms | 1.07 → 1.07 ms | 102 → 104 MB |

Low and High moved less than runs differ from each other; Medium is about 6 %
slower. **Android: not verified**; 30 FPS on a 2 to 3 GB phone is still a target.

## Search and licenses

Looked for ready villagers first: Quaternius' Universal Base Characters and
Modular Outfits (CC0), his animated men and women, KayKit, Kenney, and people on
Poly Pizza. All wear western or medieval clothes and have another kind of face; no
free lungi, panjabi, sari, hijab or gamchha was found. So bodies and clothes come
from our own kit, the skeleton and half the clips from Quaternius (CC0), and what
they hold from Poly Pizza:

| Model | Maker | Page | License | Held by |
|---|---|---|---|---|
| "Kettle" | Isa Lousberg | https://poly.pizza/m/vhYEWaQZvT | CC0 1.0 | tea seller |
| "Sickle" | Pichuliru | https://poly.pizza/m/tQOrJKM3pz | CC0 1.0 | farmer |
| "Open Book" | Quaternius | https://poly.pizza/m/FsCIGEfTEs | CC0 1.0 | imam |
| "Book" | Quaternius | https://poly.pizza/m/LC0w7VI75u | CC0 1.0 | pupils |
| "Raft Paddle" | Quaternius | https://poly.pizza/m/XLwljDJQZ7 | CC0 1.0 | boatman's oar |
| "Cup Tea" | Kenney | https://poly.pizza/m/M2sVC8jbmi | CC0 1.0 | tea seller |
| "Flag" | Quaternius | https://poly.pizza/m/FuOkF3WBrx | CC0 1.0 | station master |
| "Basket" | Poly by Google | https://poly.pizza/m/a0umk-CRRwo | CC-BY 3.0 | tea worker, fruit seller |
| "Walking stick" | Poly by Google | https://poly.pizza/m/91iXx7Bqnrq | CC-BY 3.0 | elder |

The two CC BY models are named in `CREDITS.md` and inside the app (Settings, ছবি).
Downloaded and not used: hoe, bucket, orange, banana (CC0), fruit bowl (CC BY 3.0).
