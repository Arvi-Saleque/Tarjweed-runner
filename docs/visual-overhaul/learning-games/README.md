# P2-B.7 All the other learning games

Every learning game now plays in a finished place with real models. **The Arabic content, the right answers, the order of
recitation, the curriculum, voices, stars, saves and controls are as before.** No Arabic was invented for decoration: what
stands on boards and signs is the game's own question, in the project's own Arabic font. Nothing shows the answer early.

![World 1 games, before and after](world1.jpg)

![Games of Worlds 2 to 7, before and after](worlds2to7.jpg)

![Low and High](low_vs_high.jpg)

## Inventory

| Game | World | Place now | What moves for the child |
|---|---|---|---|
| জোনাকি ধরো (firefly) | 1 | summer night: lit home, lamp, pond, moon, stars | as before, the jar fills |
| নৌকা বাইচ (boat race) | 1 | the village river; was a flat drawing | the hero rows a real dingi, wake and splash, brick landing places |
| প্রজাপতি ধরো (butterfly) | 1 | mustard fields in flower; was a flat drawing | caught ones sit on real flowers |
| আঙুলে আঁকো (trace) | 1 | the maktab behind the slate | as before |
| নুকতা বসাও (dots), অক্ষর জোড়া (puzzle), আজ তুমি শিক্ষক (teacher) | 1 | maktab (P2-B.1) | P2-B.1 |
| শব্দ গোয়েন্দা (detective) | 1 | a lane with four painted homes | the door is knocked and swings open, a little animal hops out |
| জোড়া মেলাও (memory), হরফের পরিবার (family) | 1, 2 | courtyard, a woven shital pati | as before |
| মাছ ধরা, গুপ্তধন, ট্রেন | 1 | P2-B.2, B.3, B.4 | |
| বেলুন, দোকান | 1 | P2-B.5 | |
| দোয়েলের বাসা (nest) | 1 | courtyard, a mango bough | twigs, straw and cotton; the nest grows in seven steps to three blue eggs |
| ফলের বাগান (fruit) | 1 | orchard | mango, jackfruit, lychee fall into the hero's hands; baskets with signs |
| রংধনু তৈরি (rainbow) | 1 | valley after rain | the cloud rains itself empty, the sky clears step by step |
| লুকোচুরি (hide and seek) | 1 | courtyard in golden light | big jar, haystack, flower bushes; kid, cat, hen, duckling, chick jump out |
| মেঘ সরাও (clouds) | 1 | high over the village | little green islands under soft clouds, the child's own plane |
| দোয়েলের বাড়ি (maze) | 1 | garden with clipped hedges and brick gates | the gate's leaf swings open |
| হরফের বন্ধুত্ব, রূপ বদল, জোড়া হরফের ট্রেন, হারানো হরফ, বিচ্ছিন্ন করো, সঠিক সেতু | 2 | courtyard, lane, railway halt, night, valley, river | a painted wooden sign, baskets, carriages, jars, cards, stones |
| দোয়েলের ভুল ধরো | 2 | maktab (P2-B.1) | |
| রহস্যের দরজা, আকাশের তারা, হরফের ট্রেন, আলোর পথ, হরফ আলাদা করো | 3 | an old garden at sunset with doors, night, railway halt, night, valley | the right door swings open, stars, carriages, stones light up |
| হরকতের কারখানা, একই হরফ তিন ধ্বনি, ধ্বনির রাস্তা, হারানো হরকত, নিজে পড়ো, দুই ধ্বনির তফাত | 4 to 7 | the toy stall of the fair, courtyard, lane, orchard, maktab, courtyard | colour bowls, cards, a jeep on the sign, pots |
| দোয়েলের ভুল হরকত | 4 to 7 | maktab (P2-B.1) | |
| নিজে নিজে (the check at the end of a mission) | all | maktab, calm; was a flat drawing | as before, no help and no clock |

In every game: the letters are a little larger and tied to their thing by small bubbles, the hero stands by, claps for a
right answer and thinks for a moment after a wrong one, stars fall, Doel flies round. A wrong answer takes nothing away.

"Words" (শব্দ), madd and leen have no games of their own yet: Worlds 8 to 17 are not built, and this batch adds no curriculum.

## How it is made

`preset_stage.gd` holds ten places as tables; `tools/blender/places/plan.py games` paints their land from them.
`tools/blender/village/places.py` (section "The other learning games"), `tools/blender/nature/plants.py` (hedge),
`tools/blender/games/things.py` (cloud), `sign.py` (wooden sign, woven mat) and `sprites.py` (small pictures of our own models
for the sign). Everything here is our own.

## Cost (this PC only)

Old = before P2-B.2 (`c56c904`), new = this branch. Median of three runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Boat race | 54 → 56 | 4 → 27 | 0.56 → 0.81 | 0.71 → 1.11 | 0.09 → 0.25 | 15 → 37 | 6 → 8 |
| Clouds | 57 → 66 | 28 → 30 | 1.15 → 1.29 | 1.54 → 1.82 | 0.29 → 0.25 | 26 → 42 | 8 → 10 |
| Detective | 64 → 92 | 19 → 31 | 1.00 → 1.42 | 1.34 → 1.84 | 0.30 → 0.38 | 26 → 42 | 15 → 10 |
| Mysterious door | 64 → 80 | 12 → 24 | 1.00 → 1.32 | 1.33 → 1.75 | 0.32 → 0.40 | 26 → 49 | 15 → 10 |
| Harakat factory | 47 → 57 | 16 → 26 | 0.89 → 1.08 | 1.20 → 1.52 | 0.27 → 0.36 | 29 → 51 | 15 → 11 |
| Fruit garden | 65 → 88 | 19 → 32 | 0.94 → 1.22 | 1.27 → 1.65 | 0.29 → 0.35 | 26 → 42 | 8 → 9 |
| Nest | 70 → 88 | 18 → 31 | 1.05 → 1.37 | 1.44 → 1.85 | 0.30 → 0.35 | 26 → 42 | 8 → 9 |
| Rainbow | 53 → 63 | 18 → 26 | 0.95 → 1.16 | 1.29 → 1.60 | 0.29 → 0.35 | 26 → 42 | 8 → 9 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Boat race | 54 → 57 | 4 → 45 | 0.56 → 1.00 | 0.72 → 1.37 | 0.08 → 0.58 | 15 → 80 | 6 → 11 |
| Clouds | 70 → 65 | 70 → 46 | 1.39 → 1.47 | 1.84 → 1.98 | 0.55 → 0.53 | 70 → 85 | 9 → 14 |
| Detective | 82 → 94 | 73 → 57 | 1.25 → 1.65 | 1.68 → 2.20 | 0.54 → 0.69 | 70 → 85 | 10 → 14 |
| Mysterious door | 80 → 79 | 29 → 32 | 1.18 → 1.47 | 1.59 → 1.93 | 0.64 → 0.68 | 70 → 92 | 10 → 14 |
| Harakat factory | 59 → 59 | 76 → 50 | 1.13 → 1.29 | 1.56 → 1.76 | 0.55 → 0.67 | 72 → 94 | 11 → 15 |
| Fruit garden | 89 → 89 | 62 → 52 | 1.18 → 1.43 | 1.55 → 1.92 | 0.55 → 0.71 | 69 → 85 | 9 → 13 |
| Nest | 90 → 89 | 64 → 53 | 1.32 → 1.60 | 1.79 → 2.10 | 0.64 → 0.70 | 69 → 85 | 8 → 12 |
| Rainbow | 60 → 63 | 52 → 43 | 1.19 → 1.37 | 1.64 → 1.83 | 0.53 → 0.67 | 70 → 85 | 10 → 13 |

**Not measured on a phone.**

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks. After the last corrections (houses, colour bowls, stars, doors) the
  fourteen parts that play these games ran again: 0 failed.
- Played by the checks with drags, taps, slips, wrong and right answers in all seven worlds.

Videos on the owner's PC: `art_source/p2b7_learning_games.mp4` (with the game's sound), `art_source/p2b7_before_after.mp4`.
