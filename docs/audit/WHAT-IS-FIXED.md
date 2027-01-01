# What is new since the branch `audit/stage1`

`audit/stage1` holds the code of 2026-12-31. This branch adds the work of 2027-01-01. The same things need not be reported again, but **do check whether they are really mended**.

| What | How it is now | Where | Test |
|---|---|---|---|
| Voices lay on each other or were cut off | everything that is said waits in one line; nobody is interrupted | `scripts/learning/speech.gd`, `voice_lines.gd`, `scripts/autoload/listen_manager.gd` | `voice_check`, `voice_run` |
| A letter was said again after the right answer | once the answer is right, the question is not said again | `scripts/ui/mini_games/mini_game.gd` | `voice_check` |
| Doel showed the answer unasked | she offers help; only the button makes her show it | `scripts/learning/doel_helper.gd`, `mini_game.gd` | `help_check` |
| The help button did nothing in about 30 kinds of games | it points at what is to be done | as above | `help_check` |
| Pressing one answer after the other led through | after a miss the answers change places (not in the very first games of stage 1, in memory cards, or where the place has a meaning) | `mini_game.gd`, `town/shape_game.gd` | `mix_check` |
| The word after a miss did not fit ("listen" where one looks) | it fits the kind of game; 9 new lines are recorded | `voice_lines.gd` (`after_miss`) | `voice_check` |
| Stage 2: the name was said for every one of the four faces | once, when all of them sit in their places; the speaker says it whenever it is touched | `town/shape_rooms.gd`, `shape_locks.gd`, `shape_sew.gd`, `shape_find.gd` | `stage2_check` |
| Buttons under the hole of the camera | all pages keep clear of it | `scripts/ui/kid_ui.gd` (`room`) | `docs/DEVICE-COMPATIBILITY.md` |
| People in stories slid, turned or jumped | mended | `scripts/player/kid_character.gd`, `town/town_tale.gd`, `town_end.gd`, `town_area.gd` | `move_check` |
| Stage 1, level by level | `docs/STAGE-1-FIX-MATRIX.md`, `docs/STAGE-1-REMAINING-ISSUES.md`, `docs/STAGE-1-FULL-QA.md` | | |

**Stage 3 is being changed just now** (joined letters are to be asked by the eye and not by the ear: `docs/MURAKKAB-REDESIGN-PLAN.md`). In this branch its levels still ask the old way; the new games can be seen apart in `scenes/previews/murakkab_gallery.tscn`. "In stage 3 one can answer after hearing two names" is known.

**Never tested:** a real phone, a real child.
