# Playbook: how we design and build this game

For any Claude session that works on the game, alone or beside another one.
Written 2026-12-27. Add to it whenever something is learned; correct what
turns out wrong. The repo is public: nothing private here.

## 1. Read in this order

1. `CLAUDE.md`: the rules.
2. `docs/HANDOFF.md`: where the work stands today and what is next.
3. This file: how we work and what we have learned.
4. `docs/stages/STAGE-01.md`: the plan of the stage being built.
5. Only when needed: `docs/IDEAS.md` (all ideas, who said what),
   `docs/learning-world.md` (how the learning code works),
   `docs/visual-overhaul/` (look, models, speed), `docs/IMPROVEMENTS.md`.

Who does what: the owner is a hafez and decides Arabic, religion and taste.
Claude is the designer and builder. GPT's plans are ideas to take from, not
orders. The owner plays each part and says yes before the next one.

## 2. The game in ten lines

- For children of 5 to 7. Aim: after this game a child needs one or two
  months with a teacher and can start Ampara.
- Book: Noorani Qaida, Nadiyatul Quran edition. Version 1 goes up to PDF page
  16 (printed 15), just before tashdid. Every letter, mark and word up to there.
- 15 stages. A stage has levels, a level has activities, an activity has rounds.
- Every stage carries two stories: a true one (Quran or sound hadith), told in
  the maktab, and an invented one in the child's own village, where the child
  does something that shows the same lesson. They are never mixed.
- The run and the rides stay: this is a runner.
- What the child does must change the village where the child can see it.
- Quality target: a game that can stand beside the best children's apps in the
  world, on a cheap Android phone.

## 3. What we learned about children and touch

Sources: [S] Sesame Workshop, *Best Practices: Designing Touch Tablet
Experiences for Preschoolers* (2012, 50+ touch studies, read in full);
[N1] and [N2] Nielsen Norman Group (children 3 to 12). Mostly younger children
than ours or a wide age range, so treat them as good defaults, then watch real children.

| Rule | From |
|---|---|
| Tap first. Tracing and dragging work too, but accept a lifted finger and go on from there. Never pinch, tilt, double-tap or two hands at once | S, N1 |
| Everything that can be dragged can also be done by tapping | S, N1 |
| Big targets, far apart: 2 cm is advised for young children. On a 6.5 inch 20:9 phone a page 900 units high gives about 13 units per mm, so 150 units is only 11 mm. Aim for 200 or more for answers | N1, own sum |
| Nothing important along the bottom edge: wrists rest there | S |
| React when the finger goes down, not when it lifts, with a sound at once | S |
| A child can't read: every instruction is spoken AND shown. Say the action last ("to open the gate, touch the letter") | S |
| Short lines; the child may skip them on a replay. Story lines are the exception: no buttons until the line ends | S |
| Silent child: help after 6 to 8 s in a game, 3 to 5 s in a story | S |
| Wrong 1: "try again". Wrong 2: say the goal again and give a hint. Wrong 3: hint and light up the right one | S |
| Praise names what was learned ("you found Ba!"), with sound and movement | S |
| Only what can be touched looks touchable (it moves or glows a little) | S |
| All that matters fits on one screen. No scrolling down | S, N2 |
| Always offer the next thing; don't send the child back to a menu | N1 |
| Doel greets, guides and says goodbye: one friend all the way | S |
| Fast loading: attention is short | S |

Right to left: the sources say left to right, for English. Our Arabic goes from
right to left, always; paths and trains with letters too.

## 4. What we learned about teaching letters

- **A stage is its pages of the owner's Qaida, no more and no less** (owner, 2026-12-27). Words with vowel signs and
  a "look ahead" of joined letters stood in stage 1 because GPT's texts and good recordings were there; the owner
  saw them at once. Before a stage is called done: lay every screen beside the printed page, type the page from the
  paper into the stage's check (`_the_book()` in `tests/stage1_check.gd`), and let the check forbid what comes later.
  Nothing of the page waits for a better recording: build it with what is there.
| Rule | Strength of the proof |
|---|---|
| The learning must BE the play (you mend the bridge by knowing the letter), not a quiz between plays. A 2011 study (Habgood and Ainsworth, 58 children of 7 to 11, maths) found more learning and far more free play; a later repeat did not find the motivation part | Medium. Read from summaries |
| Noise, movement and side games that have nothing to do with the goal make children drift away. While a letter is asked, the scene is calm | Medium [A] |
| Tapping is not thinking. Ask something the child has to decide | Medium [A] |
| A story helps when it carries the learning goal | Medium [A] |
| Look-alike letters: a well-known expert says to teach one well before its twin comes [R]. The Qaida puts ب ت ث side by side. **Our answer:** keep the book's order, but inside a level bring one letter at a time, first beside a letter that looks different, and only at the end the twins together | Expert opinion, no trial on Arabic letters |
| Most Arabic letters share a shape and differ only by dots, and children mix them up in spelling too (27 % of errors were about the look of letters, Yassin and others 2020). So dots deserve their own game | Good, but older children |
| Writing by hand helps letter learning in several studies with 3 to 5 year olds; copying or tracing beat typing (2025, 5-year-olds). Another study saw a gain only from free writing, not from tracing, and only from about 4 and a half. So: trace when new, write alone later | Medium. Read from summaries |
| Come back to a letter later the same day, then after 1, 3, 7 and 14 days | Already in `mastery.gd` |
| Of 124 "educational" children's apps most scored low; rewards and effects unrelated to learning were named as a fault | Read from summaries |

Not proven anywhere we looked: the best length of a session, the best number of
answers, how long a spoken line may be. Decide by watching children.

## 5. Story rules (owner's, not to be broken)

- No picture, shadow, shape, model or voice of any prophet, angel or anything
  unseen. Not even "a smile" in a picture. Say it in words only.
- Nobody plays a prophet or companion. No invented words in their mouths.
- Source: the ayah or sound hadith is written down beside the text. A scholar
  reads it before it goes out.
- The village story is openly invented. Animals of the village don't speak;
  only Doel does. Doel is never the hudhud, and never sits on a Quran or Qaida.
- Arabic is only the owner's own voice. Doel's Bangla may be an AI voice.
- No musical instruments. No fake decorative Arabic.
- Stories are for hearing; only reading is tested.

## 6. The look

Base: `.claude/skills/game-art-director/SKILL.md` and
`docs/visual-overhaul/art-direction.md`. On top of that:

- **Letters are the stars.** 3D plates: cream face, gold edge, dark green
  letter, real thickness, soft shadow. The letter itself is never bent, tilted
  or decorated; dots stay in their true place. All answers get the same light.
- **One picture, one job.** The brightest colour and the only movement belong
  to what the child should touch next.
- **Small worlds (the ant).** What others learned: build a huge world, don't
  shrink the hero (Grounded, Obsidian); put the camera low; use things everybody
  knows (a leaf, a spoon, a sugar grain) so the size is felt.
  Compatibility has no depth of field, so fake it: a soft painted background,
  light mist, big dark grass blades close to the camera.
- **Camera:** ease with `1 - exp(-rate * delta)`, rate 5 to 12, never a fixed
  lerp per frame. It stands still before a question comes. No shake.
- **Feel:** things get ready, act, and settle (small squash, 0.1 to 0.3 s).
  Vary a sound's pitch by at most one semitone. Never a flash more than three
  times a second.
- **Sound level:** aim for about -18 LUFS on phones, peaks under -1 dB. The
  village goes quiet while a letter is heard.

## 7. Godot 4.6 on phones with 4 GB

The owner, 2026-12-27: everybody has 4 GB / 128 GB now, 2 GB phones are no
longer a target. So Low may show more than before; cheap 4 GB phones still have
weak graphics chips, so see-through layers and real-time lights stay few.

Compatibility renderer. From the 4.6 docs unless marked *ours*.

- Not there: depth of field, decals, volumetric fog, screen reflections, TAA,
  FXAA, automatic instancing (use MultiMesh). There: MSAA 3D, simple glow,
  simple SSAO, depth and height fog, baked lightmaps (baked on a PC).
- See-through things are the most expensive: few, small, not in layers.
  Use alpha scissor for leaves. `ALPHA` in a shader makes it all see-through.
- First use stutters: show every effect and material once, in view, while
  loading. The pre-compile tricks of other renderers don't work here.
- No shadows on small things; ambient light as a plain colour on Low.
- *Ours:* draw calls are the cost, not triangles. Measured on Low (desktop):
  fishing 80, home 151, runs 168 to 222. **A new scene stays under 150 on Low.**
- *Ours:* join still scenery with `stage.join_still(self)` or `WorldBatch`.
  Pages hide what is under them with `KidUI.hide_world(self)`.
- *Ours:* no phone has been measured yet. Never claim phone speed before
  measuring. A phone also slows down when warm: play for 15 minutes.

- *Ours:* the best look for the least cost is light worked out in Blender and
  painted in (the maktab, the ant's world: 8 draw calls). Give the scene a
  LINEAR tonemap, or the painted colours turn grey.

Blender traps:
- Baking lights the side a face looks to: a ball built inside out bakes black.
- Baked corner colours are only exported when `color_attributes.render_color_index`
  is set and the mesh has no materials.
- A plant shader that reads the wind from `COLOR.a` moves everything when the
  colours are missing.

GDScript traps that cost us time:
- A texture loaded inside `_draw` and not kept shows as white.
- Lambdas copy local variables; use a Dictionary to count.
- `queue_free`d nodes keep their name until the frame ends.
- Bangla text that starts with an Arabic letter needs `text_direction = LTR`.
- Dots and dashes drawn one by one are one draw call each: `draw_multiline`.
- `await` on something that was freed never comes back; check
  `is_inside_tree()` after waiting. `animation_finished` never comes from a loop.
- `look_at()` does nothing when the target is straight above or at the same point.
- JSON turns every number into a float: `int()` when reading a save.

## 8. How a stage is built

1. **Plan** in `docs/stages/STAGE-NN.md`. The owner says yes.
2. **Lists first:** every letter, word, spoken line, recording and model. All
   Arabic to record in one go, never drop by drop.
3. **Slice:** the first two levels, finished in look and sound. The owner plays
   it. Fix until it feels right. Measure it.
4. **The rest** of the levels at the same quality.
5. **Tests**, pictures, one short film, draft PR. The owner merges.

A level, about 5 to 7 minutes (our own aim, to be checked with children):

| Step | What | Code today |
|---|---|---|
| Story | 10 to 20 s in the place itself | new |
| Meet | one letter at a time: hear, see, trace once | `lesson_page.gd`, `letter_trace.gd` |
| Work | the job of the story, done by knowing the letters | `activities/` |
| Ride | 45 to 60 s with letter gates, on the way to the next place | runs, `listen_manager.gd` |
| Alone | 4 to 5 questions without help | `learning_check.gd` |
| Change | the map or village shows what the child has done | `village_story.gd`, `map_world.gd` |

These are the steps `mission_screen.gd` already has, so a level is mostly data
in `curriculum.gd` plus its own place and story. Reuse before you write.

A new place: tables in a `*_stage.gd` or `preset_stage.gd`, then
`python tools/blender/places/plan.py <name>`. Models are made by Blender 5.1
scripts under `tools/blender/` (children, animals, village, maktab); never out
of boxes in game code. A new animal starts from `tools/blender/animals`.

**Learned with levels 1.1 to 1.4 (2026-12-27):**

- A level is a row in `Curriculum.STAGE1`: its steps, and `set` for what a step
  is told. A bot (`tests/stage1_bot.gd`) plays whole levels from the home
  screen, runs too; look at its pictures after every change.
- Watch the film as a critic before anybody else does. In pictures of single
  scenes all was well; only the whole flow showed signs flying behind the
  title, a letter not yet taught on a gate, and a black wheel track.
- A long shirt opens like a lampshade when the child sits on its heels. Up on
  the knees, it hangs straight.
- `blend_mul` without light turns white into black in Compatibility. Use a dark
  colour with ALPHA for marks on the ground.
- Noise in a shader looks like paper, not sand. Render the bed once in Blender
  and draw only what moves (the furrow) in the shader.
- A small child leaves half-way: keep the step (`Journey.keep_place`).
- A tap before the sound has ended is a guess and earns nothing; bots must wait.

**Learned with levels 1.5 to 1.17 (2026-12-27):**

- Most new games are `medals.gd` (letters in golden frames) with a new place,
  a new carrier and a new thing that happens when it is right: 40 to 80 lines.
- One place, many times of day. The canal is seen by day, at sunset, by night
  and at dawn, so five levels have one land and a story that moves on.
- Every level writes in something else (sand, water, clay, light, paint, ink,
  mango juice, cloud, mist, sugar) with the same strokes. The bed is one
  picture; a shader digs the finger's way into it.
- What the child makes must stay: the bridge of 1.8 is crossed in 1.9 and by the
  cart in 1.17, the signs of 1.15 stand in 1.17, the ant of 1.1 comes home.
- `bare` (a static of `place_stage.gd`) keeps grass out of where a game stands.
  Clear it again after `build`.
- Put a camera look into a picture before going on: heads, palm leaves and
  oxen stand in front of it more often than one thinks.
- Animals may be `ready_up` more than once (scene on top of a place).
- The 29th letter: `ListenManager.HAMZA`. `get_all_letters()` still gives 28,
  for the album and the garden.
- In the whole level a row of steps pushes the task down, and it hid the dot of ن:
  another letter for the child. `stage1_check` now fails when a letter stands
  behind the task, and single scenes show the row too. Prove a new check on the
  old fault first; the first version of this one let it through.
- The end card's present (bridge, station, shop) must fit the story:
  `VillageStory.STAGE1_ORDER`.
- **A level ends on the map** (owner, 2026-12-27): "লেভেল ৪ শেষ!", its stars land,
  the next lock opens, the hero walks on, the locked ones stand ahead; only then
  "চলো". Never straight from one level into the next: a child must see where it
  is and what waits. A level begins with its number. In the hub: `_go_on`.
- **Do not repeat too much** (owner): two letters 3 or 4 rounds, three letters 5,
  more letters 6 (`AgePreset.rounds_for`). Not the runs: they are fun, they keep all their gates.
- **Look at every game as a child who has never played and does nothing**
  (`S1_FRESH=1 S1_STILL=1` with `tests/stage1.tscn`). The bot marks all help as
  seen and never waits, so it hid two hands at once, a hand that gave the answer
  away, and a tree before the eye. A game with a hand of its own says so in
  `_teaches_itself`.
- Revision asks what this level has not asked yet, weakest first (`weak_first`).

- A game told `only` some letters must also draw its questions from them:
  `signs` asked for a letter that had no sign, and the level stood still. Play
  every changed level to its end with the bot, not only its single games.
- A question that is not about one letter ("two dots above") uses `asks` or
  `dot_asks` (MiniGame): Doel says it, and nothing of it goes into Mastery.
- The font draws the small mark inside kaf as a piece of its own, like a dot.
  Whether a letter has a nukta comes from the Qaida's list
  (`ant_store.gd`, `DOTTED`), never from the shape.
- A machine's ear is a poor judge of Bangla text-to-speech; a line that names
  Allah or a prophet is heard by a person before it goes to children.

## 9. Finished means

- [ ] A child who can't read knows what to do from voice and picture alone.
- [ ] The letter is the clearest thing on the screen; dots are easy to see.
- [ ] Right, wrong 1, 2 and 3, silence, and leaving half-way all work.
- [ ] Dragging can also be done by tapping; answers are 200 units or more.
- [ ] Nothing breaks an old save; learned letters stay learned.
- [ ] Every spoken line has an id in `voice_lines.gd`; no words painted into a
      picture (so that English can come later).
- [ ] Draw calls on Low: places under 150, rides no worse than today (168 to 222);
      no stutter at first use.
- [ ] Story rules of section 5 kept; source written down.
- [ ] Outside files are in `CREDITS.md`.
- [ ] Looked at in pictures and in a film by Claude, then played by the owner.
- [ ] The six tests of `CLAUDE.md` pass, each with its own `APPDATA` and
      `LOCALAPPDATA` folder (else they write into the owner's real save).
- [ ] `HANDOFF.md`, `PROGRESS.md` and this file are up to date.

## 10. Several sessions at once

- One session, one job, one branch, one `git worktree`. Say in `HANDOFF.md`
  which files you hold: "in work: <job>, <branch>, <files>".
- Only one session at a time touches `curriculum.gd`, `voice_lines.gd`,
  `mission_screen.gd`, `CREDITS.md` and the docs that everybody writes.
- Safe side by side: models in Blender, a new place, a new activity in its own
  file, tests, recordings.
- A new worktree lacks the git-ignored `.import` files: copy them, or models
  are missing and measurements are wrong.
- Never two Blender exports into the same texture folder at once.
- Never commit the owner's own changes (list in `HANDOFF.md`). No `git add -A`.

## 11. International

- Google Play's "Teacher Approved" badge: its help page does not support
  language-learning apps, apps for classrooms or apps to be used with an adult,
  and Bangla is not among its languages (Arabic and English are). So we may not
  get the badge; judge ourselves by what it scores: design, appeal, enrichment,
  fit for the age, no ads. A second language opens more doors.
- Families policy: honest answers in Play Console, no advertising ids, no
  location, only SDKs allowed for children. We use none.
- English comes after stage 1 is good in Bangla. Until then: ids for every
  line, no words in pictures.

## 12. Skills and guides

| Skill | Where | Use |
|---|---|---|
| game-art-director, blender-asset-pipeline, visual-quality-reviewer | `.claude/skills/` | every visual job |
| stage-builder | `.claude/skills/` | starts from this file |
| awesome-gamedev-agent-skills (Apache-2.0, 82 skills) | [GitHub](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | not installed |
| Randroids-Dojo Godot skill (MIT) | [GitHub](https://github.com/Randroids-Dojo/Godot-Claude-Skills) | not installed; needs a changed Godot |

From the awesome-gamedev skills thirteen were read on 2026-12-27 (Godot 3D, GDScript,
animation, shaders, camera, level design, game feel, UI, audio, visuals,
assets, saves, performance); what fits us is written above. They are written
for Godot 4.7 and 4.8 and carry scripts nobody here has checked, so they were
not installed. To read one: `skills/disciplines/<name>/SKILL.md` or
`skills/godot/<name>/SKILL.md` in that repo.

Godot questions: look in the 4.6 docs first (context7, `/websites/godotengine_en`).

## 13. Godot or Unity (looked at 2026-12-27, the owner decides)

Advice: stay with Godot.
- A Godot project cannot run in Unity and no tool turns a whole one over. Code
  (66,000 lines of GDScript in 254 files, 17,000 lines of tests), 70 scenes,
  shaders and pages would be written again. Models (679), sounds (760),
  pictures and Blender scripts would come along.
- Unity gives more on strong phones (depth of field, decals, more ready-made
  tools). On cheap phones both must do without those, so the look comes from
  models, colour and light painted in beforehand.
- The present look is good but not the most Godot can give. Best gains, in
  order: light and soft shade baked for outdoor places, as the maktab has;
  softer trees and leaves; livelier grass; a softer far edge of the land; finer
  faces of the villagers. Do them in each new place, not all at once.

### Learned in Batch A2 (levels 1.12, 1.13)

- An answer to a question of faith never gets a random "close, try again":
  give it a line of its own (`line_no` in the story scenes).
- What the child made (its kite) comes back in the next games, but without a
  letter on it: a letter that is always in sight answers for the child.
- An answer can be a way that is laid and then set going (lever, then train).
  Then the child may change its mind before it counts.
- Say what a game shares in numbers once in each language and write in both
  places where the other one stands (`post.py`, `rail_ways.gd`).
- Things under the teller's panel (the lowest 28 %) are not seen: in a told
  scene the eye looks a little below what matters.
- The sun can be shown for real: turn the stage's own light to where it stands
  in the sky (`story_sun.gd: rising()`), no painted disc.

### Learned in Batch A3 (levels 1.14, 1.15)

- Letters side by side need air: س ش ص ض that touch look joined. Give a page
  one size of letter and look at its widest row.
- A road one drives along is a line in numbers (`ox_road.gd`), and the painted
  map is made from the same numbers. The painted land ends at z 16: where the
  eye turns to all sides, lay a ground under it and trees behind it.
- What a camera drives past must not stand before it: signs shrink away once
  the cart is through.
- A check that says "0 failed" can still have stopped half-way: read the log
  for SCRIPT ERROR and compare how many passed.
- Never delete a test's folder while another command may be writing there.

### Learned in Batch A4 (levels 1.16, 1.17)

- An id of a spoken line belongs to one line only. `s116_open_2` was given twice
  and level 1.18 would have said the words of 1.16: `stage1_check` now looks
  for ids that stand twice.
- Three choices before a boat: the middle one higher and further off, the eye
  higher (`high`) and looking up a little (`aim`), so neither the child, the task
  nor Doel's words cover a letter.
- Letters by night need their own light (`place.bright`).
- A heap of finished letters looks like joined writing: let them go into the
  crate.
- What a hall stands on is seen when the eye goes to its side: water needs a
  ground that ends at its edge.

### Learned in Batch A5 (levels 1.18, 1.19)

- To walk oneself needs little: a rectangle, a few circles to go round, touch the
  ground or the thing (`letter_search.gd`). The eye looks well above the hero, or
  the header hides what is to be found.
- The same place in several scenes is one script with parts that are put in one by
  one (`reading_room.gd`): unfinished, being built, done, and small in My Village.
- Rows of the same thing in many colours: one MultiMesh with a colour for each
  (books), not a node with a tint of its own: 163 draws became 118.
- A letter is cut into puzzle pieces by a shader that leaves out what lies beyond the
  cut (`wood_puzzle.gd`): the letter itself is never changed.
- Lists of ids for the voice script end with a space or a new line, else two files read
  together become one name.
- Play every new game with two misses a round, several times: that found two places
  where a child would have been stuck (a card out of sight; places for the finger that
  lay over each other, so that the upper shelf gave the middle one).
- Look at a model's measure (`session_tools/box.gd`) before a size is given to it.
- When many hands are at work the list in `HANDOFF.md` is ticked and pushed after every
  part (`session_tools/save.sh`).

### Learned in Batch A6 (levels 1.20, 1.21)

- The check of a whole stage is a list of questions made at its start (`light_final.gd`,
  `plan()`): no letter twice, the kinds with few letters are taken first (only ya has two
  dots below), and a test makes 200 lists and looks that each question has one right answer.
- Done and right are two things: a lantern burns for a question that is done; the stars
  count the first touch. What was wrong is seen again (`look_again.gd`): right by itself
  then is enough to go on, never the third star.
- Half-way closed: `MissionSession.results` goes to the save with `Journey.keep_place`, so a
  game can keep its own place there. Test it with a save that went through JSON (whole
  numbers come back as 1.0).
- My Village can stand in any scene (`invite.gd`): build it behind the veil, call `spot()` for all
  that waits, free the place before. Seen from high above, a floor that lies on the grass flickers:
  lift it a little.
- An eye that goes from one side of a thing to the other flies through it: cut behind the veil.
- A test that waits for a scene that does not compile waits for ever: `tests/stage1.gd` stops at once.

### Learned in Batch A7 (level 1.22)

- What was open to a child stays open: when stage 2 was shut the save had to tell who had it before. A level that is
  passed for the first time from now on wears a mark (`a7`); a save without it is an older one (`Journey.was_open_before`).
- No new recording was needed for a whole level: look first through what is spoken already
  (`voice_lines.gd`); a line can also be cut at its pause (ffmpeg `silencedetect`, then let the service listen).
- A memory of an earlier level is a picture taken of that level (`S1_CLEAN=1`), not the level built again; without the
  hero in it, for every child has its own.
- Met and known well are two numbers, in the book and on the certificate.

### Learned in Batch A8 (the audit)

- A game that sometimes cannot be won passes most tests: a question had two letters where there was one sign, one time in four.
  Ask of every game: is the right answer always among what is shown (`_answerable` in `stage1_check`), and play
  each several times (`stuck.py`).
- When a step is taken out of a level, look what only that step said: a sentence of the book was lost with it.
  `stage1_check` now looks for the book's own sentences.
- Never loosen a test to make it pass without asking what it was guarding.
- Counting what is known: right alone, in two games, on two days. One slip brings a letter back today, but does not
  make it unknown.

## 14. Sources

- [S] https://joanganzcooneycenter.org/wp-content/uploads/2020/02/SesameWorkshop-2012.pdf
- [N1] https://www.nngroup.com/articles/children-ux-physical-development/
- [N2] https://www.nngroup.com/articles/childrens-websites-usability-issues/
- [A] https://www.psychologicalscience.org/publications/educational-apps.html
- [R] https://www.readingrockets.org/blogs/shanahan-on-literacy/why-instructional-sequence-doesnt-always-matter
- 124 apps: https://pubmed.ncbi.nlm.nih.gov/35282402/ (summaries only)
- Learning inside the play: https://nottingham-repository.worktribe.com/output/23577510 (summaries only)
- Writing by hand: https://pmc.ncbi.nlm.nih.gov/articles/PMC4710970 , https://www.uv.es/mperea/HandwritingJECP.pdf , https://can.lab.indiana.edu/publications/pub-files/2018-zemlock-vinci-booher-and-james-read-writ.pdf (summaries only)
- Arabic spelling errors: https://pmc.ncbi.nlm.nih.gov/articles/PMC7497809 (summary only)
- Grounded: https://www.gamesradar.com/behind-the-tiny-biomes-and-giant-bugs-of-obsidians-grounded
- Play: https://support.google.com/googleplay/android-developer/answer/10075896 , https://support.google.com/googleplay/android-developer/answer/9893335
- Godot 4.6: https://docs.godotengine.org/en/4.6/tutorials/performance/optimizing_3d_performance.html , .../gpu_optimization.html , .../pipeline_compilations.html , https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html

## Lessons of stage 2 (night of 2026-12-28)

- All shapes of a letter have one name. A question says the room too ("মাঝে", then the name), or shows it; never the sound alone.
- A joined shape is drawn with a kashida, and the font keeps that arm as a piece of its own: `Letters3D.parts` counted it as a dot
  until 2.13 stood still. Count dots after every change there (ba 1, ta 2, shin 3, ya 2, ha 0).
- Every game says its own next right move (`right_move()`), so one bot plays all levels, and `stage2_check` plays them with a clumsy
  child. A new game without `right_move()` cannot be tested.
- New line ids: look for doubles. `gift_1` was already a line of a true story, and the bookseller said it.
- A film copy of the project (git worktree) needs the `.import` files and `.godot` too: copy the folders, `git checkout` is not enough.
- A single town model stays under 10,000 triangles (`script_check`): far windows are flat shapes, far trees two blobs.
- Look for shapes that mean something else: a post with a bar became a cross, a red and golden book a mushaf.
- A bot that starts at level N does not show that a child gets there. All 24 levels passed one by one, and still nobody could go from 2.1
  to 2.2: unlocking looked at the old World 2 list. `stage2_check` now goes through the stage in order from an empty save (`_in_order`).
  Look at the last picture of a film too: the grey lock was in it.
- A game is first looked at inside its level's own head (`town_play`, `heads.sh`): the row of steps pushes the task down, and what stood free alone
  lies under it there. `_under_head()` makes a board a little smaller.
- Measure a drag by the finger's place (`global_position`), not by `relative`: a finger may begin on a thing that lies on what is dragged, and
  a thing that moves under the finger has no measure of its own.
- What is placed by `project()` stands at the corner for the first frame. Hide it until it stands right: the bot, and a quick child, touch it there.
- A new told scene goes into `SCENES`, a game into `ACTIVITIES` (mission_screen.gd). In the wrong list the level stands still after it.
- `Model.frame(a, b, points, W, H, ...)` in Blender takes the width of the band, not the height of a wall; `arch_wall` makes a wall with a door in it.
- Forgetting is not not-knowing: a memory game writes nothing down against a letter (`shape_orbs`).
- Hamza sits on several seats at one place, so no game asks "hamza in the middle"; it is only asked whose face it is.
- Stage 2's runs go through the town (`town_run.gd`): `ListenManager.mission_run["town"]` names the quarter, `"town_next"` the one its last level
  comes into, `"cargo"` what the ride carries. Look at a run with `RUN_TOWN=market RUN_RIDES=boat RUN_WANT=road tests/run_p3.tscn`.
- `tests/town_look.tscn` (`LOOK_AREAS=port,market LOOK_DIR=...`) photographs a quarter from three sides. Look there for a bare field at the edge.
- A workshop inside is `town_workshop` with other furniture (`bindery`, `pottery`, `sealery`); a game goes there by `"area"` in its set.
- What a child has made is shown again by `own_things.gd` (reward page, bicycle, village), never by a stock picture.
- A test that ends without its summary line did not pass: it ran out of time. Run it in parts (`LEARN_PARTS`, `QAIDA_PARTS`, `S2_PART=0/3`).

### Learned in the polish of 2.11 to 2.24
- Two answers that look the same must never stand side by side with only one of them right. Take the choices by what is **seen** (dots and side), not by the letter behind them.
- `Kit.patch()` is a scaled NinePatchRect: words put into it shrink, and setting its `scale` breaks its size. Put patch and words into one plain Control and move or scale that.
- The people of the maktab (`maktab_*`) are made sitting: they have no walk. Who has to come nearer is a `student_*` or `visitor_child`; the seated rejoice with `maktab_joy`.
- A known thing comes back larger instead of a new one: the friends' sprites got wider bellies and an own hat each, and four games became easier to read at once.
- "Mastered" needs two days by design. A film made in one sitting shows 0; say so on the page, never bend the number.
- Show the owner of a polish only what was polished: pictures, short clips where movement matters, one file.

### Learned in the grand farewell
- Save first, then celebrate. Whatever long thing comes after the last question, the level is kept before its first picture; the celebration only shows what was won.
- A show that can be passed over: every wait asks "is this still my performance?" (a running number), every tween is kept in a list, every guest on the board too. Then one function ends it at any moment.
- One 3D world at a time: the next one is built behind a dark veil, the old one is gone before.
- `add_glow` is a flat card that looks at +z: seen from the side it is a line. Turn it, or use `add_glows` (it turns itself to the eye, and many are one draw).
- Check a carried thing in every pose: the boatman's wave lifts an oar before the camera.
- A film window that is minimised (Win+D, "Show desktop") is not drawn: the picture stands still while the game goes on, and what waits for a picture (writing) waits for ever. Keep the window open while filming, and look for frozen pictures afterwards (`ffmpeg ... freezedetect=n=0.0001:d=4`).
- A tint of things made by `put()`: they hang on `stage.world`, not on the place.

### Stage 3 (lost islands), learned on 2026-12-28

- One place for a whole island: map, tales, games and the way in are the same
  `TownArea` ("coral") seen from other sides. What one sees from the boat is
  what one walks to, and a mended thing is mended everywhere.
- A joined word is cut where the font's own glyphs end (`MkWord.spans`), not by
  a guess: each letter can shine, be touched and move away.
- A murakkab's sound is an `AudioStreamPlaylist` of the owner's letter
  recordings, so gates, cards and games need nothing new.
- In the run a plant has its "kit_..." name (`NatureMeshes.ALIAS`); a plain
  model name draws nothing and only warns.
- A prompt is checked against the scan before building: one of twelve was wrong.
- "dash" in a tale turns in radians, `face` of the folk list in degrees.
- A new island is one file (`bamboo_isle.gd`: THINGS, SPOTS, FOLK, EYE, WAY, GONE, set_up, live, dots) in `TownArea.ISLES`, one entry in `IslePlan.AREAS`, one quarter in `TownRun.QUARTERS`. What the child has mended is asked through `place.state` ({"cable": 0}); without it the save answers.
- The same game twice in a level: a second name for it in `ACTIVITIES` ("mk_open_b"), because `set` is kept by step name.
- What stands before a camera is found only by looking: put big plants behind the place, never between it and the front (z > 5). A game whose eye travels hides whole kinds with `hides`.
- A picture that is loaded for the first time while something draws comes out white: load it when the node is made.
- Children (rayhan, student_boy ...) have no clip "give", "pour", "carry" ...: only idle, look, talk, wave, walk, sit. A missing clip is an error in every frame.
- Turquoise, blue and other clear roofs: use the "white" strip with a tint. The "tiles" strip is reddish and turns them nearly black.
- A flat ring or disc must be drawn with its face to the front: Blender's picture shows both sides, the phone only one (`plate` in cloud.py).
- A model that is far below or above its origin (a cable car, a crate on a rope) is not seen in the model sheet: look at it in the game.
- Before a new scene is looked at, run `--import`; else its models are simply not there.
- A camera inside a court must stand on this side of the gate: check what stands between the eye and the child.
- Long murakkab: the whole stays joined and in sight, only the light moves from group to group (`mk_groups`).
- A game may be played inside another one (`mk_memories`): it only needs `isle`, `items` and the frame's settings; the outer stage is frozen meanwhile.
- The games of stage 3 take any number of letters; what changes is told in `set` (`items`, `at`, `lights`, `line`, `game_title`). A new place to play is one line in `SEEN_FROM` and one in `STANDS` (`mk_game.gd`).
- A big model whose walls come out brown: the soft shadow is baked at the corners only. Set `m.baked = True` for buildings with large flat walls.
- `tools/godot/voice_list.tscn` must not run while `learning_world_check` runs (it reads the list): one false failure came from that.
- A finale (`isle_finale`): `crank` tells what the handle does, `then` goes on in another place; the level is saved before it.
- After a change by script run `script_check` (5 s) before a whole level: a wrong indent cost three minutes twice.
- A tile that has faded away (`modulate.a` 0) still took touches and came to the front, over the next game. `ShapeGame.Tile._has_point` now refuses them; do not hide a control of another kind by its alpha alone.
- Film every level and look at all the sheets one after the other: the child cut off at the edge, a hedge or a pillar before the eye, a bird in the lens, Doel's old words beside a new question were all missed by the tests.
- Where the child stands at a place: about 0.7 of the half breadth to the left of the middle, 7 to 9 m before the eye; then face and feet are in the picture beside the paper.
- `S1_FROM` in a film gives the parts of the islands before it too (`stage1_bot.gd`), else the blue book shows 1/8 on the fourth island.
- `place.put` builds village models only; for plants (`flower_*`, `grass_*`, `bush_*`) call `stage.add_nature`, else nothing is seen and nothing complains.
- A camera that goes along with something must be looked at over its whole way in short steps (`P_EVERY=0.5`): one frame inside a roof or a lantern is missed otherwise.
- What is won in a scene is saved when the scene begins, not at its best moment: a child presses the arrow. And a list of things won is healed from the levels that are passed.
- `ShapeGame.Tile` comes to the front when touched. Where tiles may overlap, bring back to the front what is still to be done, or its middle is covered and the touch does nothing.
- `S3_FROM`, `S3_TO`, `S3_LEVEL`, `S3_STEP` limit `stage3_check`. `mk_memories` (seven games in one) needs three to four minutes alone. `--fixed-fps 20` is much quicker, but the voice still runs in real time, so a game that waits for it can seem to stand still.
- A test that fails is run again several times at once before it is called slow: the covered medallion of 3.29 showed itself in one run out of three.
- Never `git stash` here: it takes along the owner's own files that are not committed.
- A new village model shows only when its name stands in `PremiumMeshes` (`scripts/world/premium_meshes.gd`) and it was imported; otherwise nothing is seen and nothing complains.
- A memory of another place is a picture made from the real scene and seen with the child's own eyes (`tools/godot/memory_shot.gd`): it fits every hero, and no second world is loaded.
- A tale can have beats before the handle (`"first"`), and the finger can turn the thing itself (`"crank": {"on": place}`).
- `celebrate` need not be the last step of a level (3.32): `MissionScreen` goes on after it, keeps the place, and ends the level after the real last step.
- Before a camera is moved back look for what stands behind it: before the great book it is the gate (z 9.6).

## Speed, memory and two languages (Batches 07, 08, 2026-12-30)

- **Look at the picture, not only at the number.** The first lighter grass had half the triangles and a perfect table, and stood in front of the question. (The alpha of the colour, which hides it, was lost in the export.) Same place, before and after, side by side, always.
- **A font keeps every size it ever drew.** 60 sizes of the Arabic font were 300 MB. `UITheme.forget_letters()` throws them away between two steps. Do not make new sizes without need.
- **Never `draw_circle` in a loop.** Each is a drawing of its own; `SmallShapes.circle / star` come from one picture and are one. 855 -> 182.
- **`preload` in Home costs the first start.** Pages are paths there (`home_hub.gd`), fetched behind Home. A new page: add its path to `SOON`, not a preload.
- **A function nobody calls fails silently.** 3.28 had `_ask_repeat`, the button calls `_ask_again`. When you override, grep the name in the base.
- **An id that begins like another kind of id** (`letter_learn` like `letter_05_jim`) played the wrong voice for weeks. A list made from the other side (every file: does a line use it?) found it in a second.
- **Places were measured for Bangla.** In English `Lang.fit` makes the letters smaller till the words fit and never cuts a word. Order of words: `"%2$s of %1$s"` works in `en.json`.
- **Name what is not there.** English has text, no voices: say "English text", never "full English".

## ভুল, সাহায্য আর প্রমাণ (Batch 03)

- **"পারে" কথাটা আসে শেষের কয়েকটা উত্তর থেকে, মোট সংখ্যা থেকে নয়।** মোট গুনলে আর গোনার সীমা থাকলে (৯) পুরনো ভুল শিশুকে চিরকাল আটকে রাখে।
- নতুন খেলা বানালে `scripts/learning/skills.gd: OF`-এ লিখতে হবে সে কী মাপে (`audio`, `context`, `place`, `sequence`, `joining`, `error`; কান লাগলে `:ear`)। `tests/skill_list.tscn` না চিনলে ফেল করে।
- উত্তর দেখানোর পরের ঠিক উত্তর সব সময় "সাহায্যে"। `_round_hinted = true` রাখলেই `Mastery` সেটা বোঝে।
- যাচাইয়ের ভেতরে উত্তর দেখানো হয় না (পরের প্রশ্ন নষ্ট হয়); দেখানো হয় শেষে, তারা দেওয়ার পরে।
- তারা দুই জায়গায় হিসাব হয় (`_show_celebrate` আর `_save_early`): দুটোই `_stars_won()` ডাকে। একটা বদলে অন্যটা ভুললে ৩.৩২-এর শেষ পাতা হারিয়ে যায়।
- নতুন লেখা যোগ করলে `tools/godot/voice_list.tscn` আর `art_source/session_tools/tsv.py` চালাতে হবে।
- ভিডিও আর মাপ আলাদা কপি থেকে চালাও: চলার সময় কোড বদলালে Godot মাঝপথে ভেঙে যায়।

## প্রতিটা হরফের হিসাব (Batch 02)

- উত্তর লেখার একটাই পথ: `mk_game.gd: answered(item, spot, right, ear, help)`। নতুন হরফ-ধরে খেলা বানালে এটা ডাকতে হবে, আর `tests/position_play.gd: _look()`-এ তার চোখ দিতে হবে।
- "নিজে পেরেছে" মানে প্রথম ছোঁয়া, আর কোনো সাহায্য নয়: নামটা আগে বলে দেওয়া হয়নি, দেখে নকল করার ছবি নেই, দোয়েল দেখায়নি। সারি, গাঢ় অংশ, পুরো মুরাক্কাব ঠিক হলে কোনো একটা হরফের প্রমাণ হয় না।
- কোন হরফ চাওয়া হবে তা `Positions.pick()` ঠিক করে, রাউন্ডের নম্বর দিয়ে নয়। আগে রাউন্ড নম্বর দিয়ে হতো, তাই একই মুরাক্কাবে সব সময় একই হরফ আসত।
- পুরনো সেভে যা জানা নেই, তা "জানা নেই"-ই থাকে; বানিয়ে কিছু লেখা হয় না।
- ৭ বা বেশি হরফে "অষ্টম হরফ কোনটা?" নয়: ওটা গোনার পরীক্ষা হয়ে যায়। হরফটা রঙিন করে জিজ্ঞেস করা হয়।
- আগের অবস্থা মাপতে: আগে শুধু হিসাব রাখার কোড বসিয়ে commit, সেটার আলাদা কপিতে (git worktree, সাথে `.godot` আর সব `*.import`) মাপা, তারপর নিয়ম বদলানো।

## প্রশ্ন বানানোর নিয়ম (Batch 01)

- ভুল উত্তর এমন হবে যে তাকে বাদ দিতে **পড়তে বা শুনতে** হয়। একটা মাত্র চিহ্ন (প্রথম নাম, শেষ নাম, দৈর্ঘ্য, "বাকি দুটোর সাথে মেলে", "এটাই শুধু শুনলাম") যেন ঠিকটা ধরিয়ে না দেয়।
- তিনটা সারির ঠিকটা যদি সব সময় বাকি দুটোর মাঝামাঝি হয়, সেটাই ফাঁস। তাই একেকবার একেকটা মাঝে থাকে।
- এক হরফের প্রশ্নে তিন উত্তর: ঠিকটা, ওই মুরাক্কাবেরই আরেকটা, আর বাইরের একটা যেটা ওই দুটোর কোনো একটার মতো দেখতে বা শুনতে।
- উত্তর বানানোর কোড দৃশ্য ছাড়া চলে (`mk_questions.gd`, `mk_check.gd: offers()`), তাই গেম আর টেস্ট একই জিনিস চালায়। নতুন ধরনের প্রশ্ন এলে `tests/question_bots.gd`-তে তার সঠিকতার নিয়ম (`_is_right`) লিখতে হবে।
- মাপার বট কখনো `right_move()` ডাকে না; না চেনা খেলা পেলে UNSUPPORTED বলে থামে। অনেক রান একসাথে চালালে শেষে গুনতে হবে **কতগুলো রান সত্যিই শেষ হয়েছে**, শুধু "0 failed" খোঁজা নয়: একবার বট `mk_open`-এ শব্দ না খুলে দাঁড়িয়ে ছিল, আর সেটা প্রায় চোখ এড়িয়ে যাচ্ছিল।

## Batch 08.5: ready for later stages

- A list of names in the code ("letters", "joined", "murakkab") is a promise that there will never be a fourth. Ask the registry (`StageBook`).
- Scripts that `preload` each other in a ring stay in memory with all their text: one line cost 6.6 MB. In a base script use `load()` inside the function. How it was found: the same places measured with the old and the new code, both from a fresh start.
- Memory numbers of level_perf grow with the number of levels one window has seen. Compare only runs with the same division.
- Frame times are only worth something when nothing else runs. Never run a test beside `p7t.sh`.
- A tool that reads a game right after opening it reads its starting values (the 21 "equal" hint times of Batch 04).
- A first explanation is a guess until it was measured again. Twice in this batch the second measurement corrected it.
- "Whatever the reason" in a comment, and a list without two of the reasons in the code: read both.
- A checking tool is only believed when it has caught something: every rule has one broken example (`tests/future/stage_bad.gd`).
- In a test `Lang.use()` in `_ready` is undone by the deferred `Lang.start()`: use TAJWEED_LANG.
- The test's hand must wait like a child: a tap within 0.35 s is not counted.
- Whatever walks to a goal takes the smaller of its step and what is left. A test at 8 times the speed is a slow phone: a level that stands still there is not "only the robot".
