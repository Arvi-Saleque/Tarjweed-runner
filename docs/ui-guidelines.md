# UI guidelines for Tajweed Runner (ages 5 to 7)

Short rules used in the polish batch, with the sources they come from.
Keep new screens to the same rules.

## Size and touch

- Tap targets at least 2 cm on a phone; in the 1600x900 layout that means
  about 75 px or more, and the main action much bigger (the play button is
  236 px). Small children tap with the whole finger and miss small targets.
  (Nielsen Norman Group, "Physical Development in Children";
  Smashing Magazine, "A Practical Guide To Designing For Children")
- Keep space between buttons, and keep important buttons away from the very
  bottom edge, where hands rest and taps happen by accident. (Smashing)
- Buttons squish when pressed and grow a little on hover
  (`scripts/ui/button_feel.gd`), and have a darker bottom lip so they look
  pressable (`KidUI.apply_candy_style`).

## Words and pictures

- Bangla everywhere a child reads; big text (titles 46 to 86 px, buttons
  26 to 36 px). Children 5 to 7 are just learning to read, so every main
  action also has a picture sign (▶ play, ⚙ settings, ⌂ home, ✓ done, ✕ close).
  (Google, "Designing engaging apps for kids")
- Numbers in Bangla digits.
- One main thing per screen. The home screen has one big green "▶ খেলো"
  button; everything else is a picture tile around it.

## One home, one way back (the kid-flow batch)

- The home screen is the map itself: the path with its six stops, the big
  "▶ খেলো", the difficulty chips (সহজ / মাঝারি / কঠিন) under it, খেলাঘর
  and আমার ঝুলি at the bottom corners, the hero chip, sound and
  "বড়দের কোণা" at the top. No second menu, no setup popup.
- Colours mean the same thing on every screen:
  green = play / go on, orange = fun things for the child (খেলাঘর, ঝুলি),
  blue = grown-ups (behind a small sum), red round ✕ = close / go back.
- Every screen closes with the same red ✕ in the top-right corner.
- Tapping a stop opens a small card (its five levels and "▶ খেলো N");
  a locked stop wiggles and says what opens it.
- The level-end screen has one big green next step and two small ones.
- Settings for the child are only sound and pictures (with the weather);
  keys and "open all stages" live in the grown-ups' corner.

## Excitement without pressure

- The run has its own small joys: fireflies and butterflies to catch on the
  path (a jar counts them), a short dash after every right answer, a
  "সুপার দৌড়" after three in a row, a firefly swarm once a level, rain and
  storms, soft bumps to jump on মাঝারি and কঠিন.
- None of these can be lost: no lives, no stars taken away, a bump only
  slows the runner for a moment. Storms flash softly; no loud thunder.

## Feedback

- Every tap gives a sound and a movement (Kenney Interface Sounds, CC0).
  (Google)
- A right answer gets a cheer: the card bounces, stars fly, a chime plays.
- A wrong answer is never punished: no red shaking, no lost points; the right
  letter is shown and said again. The game-over screen says "দারুণ চেষ্টা!".
  (Google: positive feedback even on mistakes)

## Grown-up things

- Things only parents should change (open all stages, keyboard keys, the
  report, family play, play time) sit in "বড়দের কোণা", which asks a small
  sum first (a "parental gate"). (Google)
- No ads, no streaks, no reward loops that push a child to play longer.
  (Smashing: intrinsic motivation)

## Sources

- https://www.nngroup.com/articles/children-ux-physical-development/
- https://developers.google.com/building-for-kids/designing-engaging-apps
- https://www.smashingmagazine.com/2024/02/practical-guide-design-children/
