# মুরাক্কাব: কান থেকে চোখে, কাজের পরিকল্পনা

## সংক্ষেপে

- স্টেজ ২ আর ৩-এর ৫৬ লেভেলের যে ৩৬২টা ধাপে জোড়া হরফ আছে, সব দেখা হয়েছে। **২০৯টা থাকবে (সবুজ), ১১৮টার প্রশ্ন বদলাবে (হলুদ), ৩৫টার প্রশ্ন নতুন হবে (লাল)।** এখনো কিছু বানানো হয়নি।
- **আপনার কথাই ঠিক।** "নাম শুনে বাছো" খেলায় তিন বা বেশি হরফ হলে ১০০টার মধ্যে ৯২টা প্রশ্নে প্রথম দুই হরফ শুনলেই উত্তর ধরা যায়। দৌড়ে প্রথম হরফ শুনলেই প্রতিবার।
- **স্টেজ ২ প্রায় ঠিকই আছে** (১৯২টার ১৮৮টা সবুজ), কারণ সেখানে এক হরফের একটাই নাম।
- স্টেজ ৩-এ গল্প, দ্বীপ, ছবি আর যন্ত্র সব থাকবে। বদলাবে শুধু প্রশ্ন: আগে দেখা আর ভাবা, নাম শোনা পরে।
- প্রায় সব বদল অল্প কয়েকটা মূল ফাইলে। তাই ছোট ছোট আট ভাগে করা যায়।
- **একটা নতুন কথা:** দুই হরফে "উপরে আলাদা হরফ, নিচে তিনটা মুরাক্কাব" দারুণ চলে। তিন হরফ থেকে বইয়ের মুরাক্কাবগুলো একে অন্যের থেকে এত আলাদা যে একটা হরফ দেখলেই ধরা যায়। সেখানে ভালো হবে "কোনটার মাঝে ج আছে?" আর "উপরে মুরাক্কাব, নিচে তিন সারি আলাদা হরফ"।
- **আপনাকে ঠিক করতে হবে** পাঁচটা কথা, নিচে।

## মালিকের সিদ্ধান্ত লাগবে

1. **محمد, رسول, اسمعيل, ابراهيم**: এখন رسول, اسمعيل আর ابراهيم খুলে আলাদা হয় (৩.১৩, ৩.২৫, ৩.২৭), আর ৩.১৩-তে محمد আর رسول টুকরা হরফ থেকে বানানো হয়। এগুলোও কি আল্লাহর নামের মতো সবসময় আস্ত থাকবে? (আমার মত: হ্যাঁ। আলিমকেও দেখানো ভালো।)
2. **৩.০১ থেকে ৩.১৫ আপনি আগে মেনে নিয়েছেন।** সেখানেও ৭৭টা ধাপের প্রশ্ন বদলাতে হবে। চেহারা একই থাকবে, শুধু প্রশ্ন বদলাবে। ঠিক আছে?
3. **বইয়ে নেই এমন ভুল জোড়া** (যেমন كتب-এর জায়গায় كثب) কি দেখানো যাবে? (আমার মত: না। ভুলটা থাকবে নিচের আলাদা হরফে। নইলে অজান্তে অন্য অর্থের শব্দ হয়ে যেতে পারে।)
4. **শেষ পরীক্ষার "শুনে চিনি" অংশ (৩.৩১)** কি চোখের প্রশ্ন হবে, না একটা শোনার পরীক্ষা থাকবে? (আমার মত: চোখের।)
5. **জোড়া মেলানোর কার্ড** চার জায়গায় বসাতে চাই: ৩.০৩ (বুদবুদ), ৩.০৫ (পাতা), ৩.২৫ (মেঘ), ৩.২৯ (স্মৃতির দেয়াল)। আরও চান?

---

The rest is for whoever builds it. Counts come from `MURAKKAB-ACTIVITY-MATRIX.csv` (column `fix_batch`), evidence from `MURAKKAB-FULL-INVENTORY.md`.

## Rules for every batch

- First the eye, then the hand, the names last: they are heard **after** the right answer (letter by letter, each shining) or when the child touches the speaker. Teaching steps (`mk_meet`, the opening in `mk_open`) keep their voice.
- The place, the story, the machine and what happens after a right answer (`_taken`, `_done`, `_right_one`) are not touched. Only the question changes.
- Whole murakkab only from the book. Wrong ones only as separate letters.
- Names of Allah are never split, hidden, mixed or shown wrong. No harakat, no meaning.
- An answer given by eye is noted as eye: `answered(..., ear = false)` and `Skills.OF` (now `mk_pick` counts as `audio`, `mk_make` as `sequence:ear`, `mk_open` as `place:ear`; `skills.gd:27-28`). Else the parents' page tells something wrong.
- After a miss the answers change places (shared work of HANDOFF, part খ). Do not build a second shuffle here.
- Each new kind of question gets its rule in `tests/question_bots.gd` (`_is_right`) and its eyes in `tests/position_play.gd` (`_look`); `right_move()` stays true.

## Order of work

| Batch | what | shared file | steps it repairs | cost of the shared change | new Doel lines |
|---|---|---|---|---|---|
| **B0** | names of the four that are not Allah's names stay whole (only after decision 1) | `mk_word.gd` (`WHOLE`), `mk_make.gd:61` | 3 `mk_open` steps and `mk_lock` | S | none |
| **B1** | silence at the start | `mk_lamps.gd`, `mk_fault.gd` | 12 yellow | S | none |
| **B2** | "hear and pick" becomes "look and pick" | `mk_pick.gd` | 21 red | M | up to 14 |
| **B3** | dictation becomes "take the joined one apart" | `mk_make.gd`; `mk_discs`, `mk_ropes`, `mk_wagons` | 23 yellow | S | up to 6 |
| **B4** | `whole`, `order`, `missing` by eye | `mk_check.gd`, `mk_questions.gd` | 44 yellow, 1 red | M | question lines |
| **B5** | first the question, then the opening | `mk_open.gd`, `mk_groups.gd` | 34 yellow (3 of them with B0) | S, `mk_groups` M | one or two |
| **B6** | the run, visual first | `listen_manager.gd`, `listen_hud.gd`, `mission_screen.gd` | 10 red | L | one or two |
| **B7** | memory cards: murakkab and separated letters | new small game on the rules of `memory_match.gd` | 3 red, 1 yellow | M | up to 3, and one for the cards |
| **B8** | stage 2, small things | `shape_build.gd` and six others, `shape_hide.gd` | 4 yellow (and 45 green a little better) | S | none |

In the matrix "cost S" of a B2 to B5 step means: once the shared change is there, only its texts and a look at it are left.

S, M, L are sizes, not days: S = a few lines in one place, M = a new question form in one shared script with its tests, L = several systems.

**Why this order.** B1 needs no new recording and no new picture and ends plain mistakes. B2 is the owner's main complaint and one file. B3 uses what `mk_hide` does already (`show_model = 9`). B4 comes after B2, because it uses the same new question. The run comes late, because it is the largest and should take over a question form that the owner has already liked standing still. B8 can be done at any time.

### B1: silence at the start

- `mk_lamps`: `_ask_again` is called by itself at the start of a round. Say the letter only when the child touches the speaker (as `_told` was meant). Colour the letter that is asked, so nobody has to count.
- `mk_fault`: no names until the right letter stands there.
- Done when: a test hears no letter between the start of the round and the first touch.

### B2: look and pick

One new question in `mk_pick`, in three forms; the level tells which (`"ask"` in `set`), so no game needs its own code:

| form | above | on the three things | for |
|---|---|---|---|
| `join` (no. 1) | separated letters | murakkab | two letters: planks, crane, climb, baskets, rafts, ride; also tunnel, and `mk_ascend` (its murakkab share 3 to 4 places with others) |
| `rows` (no. 2) | the murakkab | rows of separated letters (`MkQuestions.rows`) | canal, scoops, tram, sailing |
| `place` (no. 8) | one letter and its place: start, middle, end | murakkab | whirl, stones, maze, wind, cross, lake, crystals, way, sky |

- `place` needs a new function in `mk_questions.gd`: a letter of the murakkab and two others that have it elsewhere. All items of these steps have at least two such others (computed). Only one answer may fit; a letter that stands twice counts at both places.
- Lengths: prefer others as long as the right one. Where there are none (3.15, 3.22, 3.25), `rows` and `place` do not suffer from it.
- `mk_tunnel` and `mk_lake` have two ways only: after a wrong way another murakkab is asked.
- The texts on the pill ("শুনে ...") change in all 21 games. 14 of their recorded opening lines speak of hearing names and must be said anew; the lines of climb, ride, maze, tram, wind, sailing and cross can stay. (The three games of B7 have such lines too.)
- Small pieces: first the shared change with planks (3.01) and stones (3.11) as samples for the owner, then island by island.

### B3: take the joined one apart

- The murakkab stands above from the first round, the voice is silent, the child sets its letters from the right to the left; then they join and are named. In the 14 games that show the letters over a 3D place there is little room above: look at each.
- Later rounds may hide the picture after a moment; that is up to the owner after seeing it.
- `mk_wagons`: the coupling (who holds whose hand) stays exactly as it is. It is the best game about the joining rule we have.
- Opening lines that say "নাম শুনে": `mk_make_first`, `mk_make_all`, `mk_gears`, `mk_clock`, `mk_wagons`, `mk_exam_make`.

### B4: the checks

- `whole`: `join` for two letters, `place` or `rows` after that.
- `order` becomes `parts` (the joined writing above). Where a check has both, one of them becomes `place`.
- `missing`: the whole murakkab stands above; below its letters in a row with one empty place. Never for names of the clean list (`NEVER_CLEAN` stays).
- The stars: compare the bots before and after (`tests/question_bots.gd`): who knows all must still get three stars every time, who knows only two letters must not pass more often than now.
- 3.31 part 2: decision 4.

### B5: first the question, then the opening

- `mk_open`: the closed murakkab, one letter coloured: which one is it? Then the child opens it and hears all names, so it sees by itself whether it was right. The first round of a level may stay as it is (teaching).
- `mk_groups`: the lit letters are named by the child first; the hidden letter is asked without the voice.

### B6: the run

- A fixed board at the top shows the target as separated letters **before** the gates come into sight; before the gates the run becomes slower; two letters first, then three; from 3.21 on the board asks for one letter and its place instead (reading five letters while running is too much).
- More murakkab in the pool than the three of `focus` (now the same three stand at every row).
- After a miss the right form is shown for a moment and comes again later (`_schedule_review` does that already).
- First as an own test scene, not in a level.

### B7: memory cards

- One card bears the murakkab, its partner the separated letters; what does not match stays open for 2 to 3 seconds; 4 to 6 cards at first, 8 to 12 later. Cards change places only between rounds.
- The cover is what the place has already: bubbles (3.03), leaves (3.05), clouds (3.25), medallions (3.29).
- Names of Allah: not on these cards (their letters may not stand apart).

### B8: stage 2

- `shape_build._start_round` and the six games that make their answers themselves: sometimes two wrong ones with the same place, sometimes two of the same letter, so that the right one is not always the one between them.
- Scrolls of the six friends: their colours change from round to round.
- 2.01, the run: joined faces that are known (or the letters in the same place) beside ب.

## What stays as it is

`mk_meet`, `mk_lens`, `mk_hands`, `mk_differ`, `mk_alone`, `mk_teach`, the eye questions of the checks (`parts`, `first`, `middle`, `last`, `gap`, `twice`, `wrong`, `chunk`, `read`), nearly all of stage 2, and everything in 3.32.

## Not certain yet

- Nothing was played for this audit. Whether the letters above the 3D places can be read well must be looked at in every game.
- The computed shares are for a new child with the middle amount of help. With more help only two answers lie there, with less help four.
- Lam-alif (لا, ظلام): the cut between lam and alif was read from the font, not seen.
- The number of new recordings is the most that can be needed; some lines may pass with another text on the pill.
