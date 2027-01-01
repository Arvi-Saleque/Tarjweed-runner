# The revision system: what it is, what it does for the child (phase 17, 1 January 2027)

**In one line:** the engine that the plan asks for was already in the game since Batch 04 (30 December 2026) as "আজকের ছোট্ট অভিযান". Tonight it was measured against the plan and played to the end by a bot in three worlds. No second prototype was built beside it: two engines would keep two different books about the same child.

Everything stays on the phone: no account, no internet, no service.

## What is written down about each letter, shape and murakkab

| Asked for | Where it is | Name |
|---|---|---|
| Right alone | `mastery.gd` | `ic`, and `acts` (in which games), `days` (on which days) |
| Missed on the first try | `mastery.gd` | `recent` (last ten first tries), `aw`, `vw` |
| Missed again and again | `mastery.gd` | `recent`, state "weak" |
| Right with help | `mastery.gd` | `ac`, `h`. Two answers left, or a hand that showed the way, count as help |
| Taken for another | `mastery.gd` | `conf` (which one, how often) |
| Met before | `mastery.gd` | any count above 0 (`Daily.met`) |
| Missed earlier | `mastery.gd` | box 0, `due` today |
| How long since it was right alone | `mastery.gd` | `last`, `due`, `box` (again after 0, 1, 3, 7, 14, 30 days) |
| One letter inside a murakkab | `isles/mk_positions.gd` | first, middle or last letter, each by itself |

Taps before the sound could be heard are counted as guesses (`quick`) and prove nothing.

## How today's few things are chosen (`scripts/learning/daily.gd`)

Seven reasons, the strongest first: missed the last time; missed often lately; its day has come; often taken for another; a middle or last letter never found alone; found only with help; known well, its far day has come.

| The plan's rule | How it is kept | Seen by |
|---|---|---|
| 1. Weak things are found | reasons 1, 2, 4, 5 | `daily_check` |
| 2. Not the same question too often | what came yesterday steps back; another game than the last time; one letter never twice in one go | `daily_check`, `daily_cover` |
| 3. What was missed comes back later | the boxes; one place always belongs to what has waited longest | `daily_cover` |
| 4. Easy and hard mixed | at most half comes from what went wrong; it begins with something that can be done | `daily_check` |
| 5. Inside the book's order | only from a stage with a finished level | `daily_check` |
| 6. Nothing that was not taught | only what the child has answered before (`met`) | `daily_check` |
| 7. Help is not the same as alone | a helped answer never moves a thing to a later box | `daily_check` |

Names that stand on clean leaves only are never taken apart, hidden or shown wrong.

## What it does not do

It is never on the way: no gate, no lock. It gives no stars and takes none. A level that was left half-way is not touched. A child that was away for weeks gets the same few minutes and is not told how much waits.

## Checked tonight

- `daily_check`: 3390 passed, 0 failed.
- `daily_play` (a bot opens the real screen and plays with real taps) in letters, shapes and murakkab, and once left in the middle and opened again: no fault in the game. The test itself was mended once: it took a letter that was *seen inside* a murakkab for one that was asked.

## Different from the plan, and open

| Point | Now | Who decides |
|---|---|---|
| Length | made for 1 to 3 minutes; the bot needs 40 to 72 seconds for five things, a child more. The plan says 3 to 5 minutes | Owner. One number (`LONG`, 3 to 6 questions) makes it longer |
| Is it right for real children? | nobody has measured that. The days 1, 3, 7, 14, 30 are the usual ones, not tested with our children | children who play |
