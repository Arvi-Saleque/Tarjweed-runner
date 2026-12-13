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
- One main thing per screen. The menu has one big "খেলো" button.

## Feedback

- Every tap gives a sound and a movement (Kenney Interface Sounds, CC0).
  (Google)
- A right answer gets a cheer: the card bounces, stars fly, a chime plays.
- A wrong answer is never punished: no red shaking, no lost points; the right
  letter is shown and said again. The game-over screen says "দারুণ চেষ্টা!".
  (Google: positive feedback even on mistakes)

## Grown-up things

- Things only parents should change (open all stages, keyboard keys) sit on
  a "বড়দের জন্য" tab, and opening all stages asks a small sum first
  (a "parental gate"). (Google)
- No ads, no streaks, no reward loops that push a child to play longer.
  (Smashing: intrinsic motivation)

## Sources

- https://www.nngroup.com/articles/children-ux-physical-development/
- https://developers.google.com/building-for-kids/designing-engaging-apps
- https://www.smashingmagazine.com/2024/02/practical-guide-design-children/
