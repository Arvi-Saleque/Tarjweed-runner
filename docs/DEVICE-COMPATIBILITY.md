# Screens of other shapes (phase 14, 1 January 2027)

**In one line:** on eight shapes of screen, from a square tablet to a long phone, no button lies outside the screen, none covers another and no word is cut. One real fault was found and mended: buttons could come to lie under the camera hole.

All of it was measured on the PC, in windows of these shapes. **No real phone and no real tablet has been used.**

## What was looked at

One step of every kind of game of all four stages (250 steps: reading, listening, writing, dragging, joining, drawing), with a picture of each and a measurement: everything to touch on the screen, big enough, not on each other, no word wider than its place.

| Asked for | Shape | How it was seen | Result |
|---|---|---|---|
| 1280x720, 1600x900, 1920x1080 | 16:9 | 1280x720, all steps of all stages (phases 2 and 3). The three have the same shape and the game scales as a whole | good |
| 1920x900 | 19:9 | as it is | 11,036 passed, 2 known ones |
| 2340x1080 | 19.5:9 | as 1560x720, the same shape (the PC's own screen is too narrow for 2340) | 11,036 passed, 2 known ones |
| 2400x1080 | 20:9 | as 1600x720, all steps (phases 2 and 3) | good |
| 1280x800 | 16:10 | as it is | nothing outside, nothing covered; sizes see below |
| 1024x768 | 4:3 | as it is | nothing outside, nothing covered; sizes see below |

**The two known ones** are right as they are: in 2.02 the card hangs a little over its chest; in 4.21 the touch places of two joined letters meet.

**Sizes on tablets.** The test counts sizes as if the screen were a phone 68 mm high and then calls the round buttons (75 of 80) and "আবার শুনি" (63 of 80) small. A tablet is at least 120 mm high: there they are 10 mm or more. No change.

## Mended: the camera hole

Only Home left room for a camera hole. On every other page ← and ✕ went right out to the edge, and so did the stars, the pause and the jump button of the run. Now one helper (`KidUI.room`) tells every page how far its buttons may go: 32 files ask it. It keeps the same room on both sides, so that the page stays even. On a phone without a hole nothing changes, and pictures still fill the whole screen.

Seen with a played hole of 90 pixels at 1600x720 (Home, grown-ups' corner, run, lessons): `art_source/devices_2027-01-01/hole/after_hole_90px.jpg` (PC only; the red lines are the hole). `TAJWEED_CUTOUT=90` plays it on any PC.

## The rest of the list

| Point | State |
|---|---|
| Edge gestures | The game runs full screen ("immersive"); Android asks for a second swipe before it leaves. Back is handled (asks before leaving). Not felt on a phone |
| Words of Doel, long Bangla | measured and seen; the bubble grows with its words |
| Arabic cut off | seen on all pictures; see `docs/ARABIC-CONTENT-AUDIT.md` |
| Large murakkab | up to seven letters, on each shape: whole |
| Camera | a squarer screen sees as much from side to side as a wide one (`Stage3D._board`) |
| Dragging where the finger is | `learning_input_check`: 320 passed, 0 failed: real presses, pulls and letting go in twelve games, each also laid out at 2400x1080, 1440x1080 and 960x540 |
| Mouse and finger | the same path: a touch is turned into a mouse press by Godot. Two fingers at once: `monkey_check` |
| Two-finger zoom | never needed |

One finding is open: in the nest game Doel's bubble touched the board once in seven runs at 2400x1080 (the words are chosen by chance). No answer was covered.

## To be done by people

1. One phone with a camera hole, one without, one tablet: open Home, one lesson, one run.
2. A 4 GB phone for speed: `docs/MOBILE-PERFORMANCE-AUDIT.md`.
