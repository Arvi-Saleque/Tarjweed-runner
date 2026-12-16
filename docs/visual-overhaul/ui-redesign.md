# Home, garage and Extreme launcher redesign

Research used (2026-12-16): NN/g "Children's UX: physical development"
(touch targets at least 2 x 2 cm for ages 3-8, avoid precise dragging and
double taps, offer more than one way to act) and Google "Building for kids:
designing engaging apps" (icons over text, navigation always visible, sound
never alone, reward with animation and sound, gentle wrong-answer feedback,
parent area behind an adult-only check). Our older notes: `docs/ui-guidelines.md`.

## Shared look

- One style kit: Kenney UI Pack 9-slice panels and buttons, re-coloured per
  mode. Learning: cream, pastel, rounded, soft shadow. Extreme: dark glass,
  sharp corners, orange/cyan edge glow.
- Buttons for kids at least 2 x 2 cm on a phone (about 160 px tall at the
  1600x900 UI size); every button has an icon, a word and a voice line.
- Gameplay popups (+points, combos): one slot queue, newest pushes older
  up and fades, never two on top of each other (fixes the overlap).

## Home (Learning)

- The living 3D picture stays as the background (hero in vehicle, place
  gliding past), with the new models.
- One giant Play button (bottom centre), map and garage as large round
  buttons left and right, stars and coins top. Nothing else on screen.
- Parent area (settings, Extreme toggle) behind the existing adult check.

## Garage

- 3D showroom stays; new podium, soft studio light, turntable.
- Bottom carousel of large vehicle cards (3 visible, swipe or arrow buttons).
- Colour chips as big round swatches; locked items show what unlocks them.
- Learning garage: playful; Extreme garage: same screen with the dark style
  and stats bars (speed, grip, handling) shown only in Extreme.

## Extreme launcher

- Full-screen 3D: the chosen ride on a wet road at dusk with headlights on.
- Left: ride cards (car, runner, bike, boat) as tall image cards.
- Centre bottom: level picker as three bold tiles (Hard, Extreme,
  Nightmare) with colour and short line; big START.
- Right: record panel for the chosen ride and level.
- Settings (sound, music-free) behind a small gear, not on the main screen.
