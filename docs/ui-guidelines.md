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

## One home, one way back

- Home shows one thing to do: a big round ▶ in the middle (it starts the
  next level), with the place and level on a plate under it. Two big
  tiles at the bottom: "পথ" (the village path map) and "খেলাঘর". The hero
  button (top left) opens আমার ঝুলি; sound and the blue "বড়দের" lock are
  top right. Nothing else.
- The map ("গ্রামের পথ") is its own screen: a parchment page on a wooden
  board, six stops on a dashed path over the river, stars under each stop,
  the hero standing on the current stop. A locked stop wiggles and says
  what opens it. Tapping a stop opens its card.
- A stop's card shows the place's letters on primer tiles, the five level
  medals with three stars each, a round "গল্প" button and one big
  "▶ খেলো N".
- Play speed (সহজ / মাঝারি / কঠিন) is a grown-up choice in বড়দের কোণা.
- Colours mean the same thing on every screen:
  green = play / go on, orange = fun things for the child (খেলাঘর, ঝুলি),
  blue = grown-ups (behind a small sum), red round ✕ = close / go back.
- Every screen closes with the same red ✕ in the top-right corner.
- The level-end screen has one big green ▶ and two round picture buttons
  (আবার, বাড়ি) beside it.
- Settings for the child are only sound and pictures (with the weather);
  keys and "open all stages" live in the grown-ups' corner.

## The look (storybook kit, scripts/ui/kit and kid_ui.gd)

- Screens are storybook boards: a wooden frame, a parchment page, a cloth
  ribbon carrying the title (`make_board`, `make_ribbon`).
- Buttons are glossy "candy": a darker lip under them that flattens when
  pressed, and a soft white shine on top (`apply_candy_style`,
  `add_shine`, `make_glossy_button`, `make_round_button`).
- Arabic letters are always dark ink (#2A1A0E) on a cream primer tile with
  a coloured rim (`make_letter_tile`); never light text on a colour.
- Rewards: glossy gold stars that spin in one by one (`make_star`,
  `pop`), confetti in the flag's green and red with gold (`add_confetti`),
  slow sun rays behind (`sun_rays.gd`).
- Every screen opens the same way (`open_screen`: fade plus a soft grow)
  and closes with `close_screen`. The one main button on a screen
  breathes slowly (`breathe`, on a holder so ButtonFeel keeps working);
  markers bob (`bob`).
- On the run, the HUD is small: coins and points as cream pills, a round
  pause, the listen button as a big round blue button, progress as dots
  that fill green.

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

## Heroes and the 3D look (Phase 3)

- The six heroes are the free Quaternius character models already in
  `assets/Characters/nature_variants`, dressed in code by
  `scripts/player/player_outfits.gd`: warm brown skin, dark eyes, a small
  smile and rosy cheeks, short black hair for the boys, a soft rounded hijab
  with an oval face opening for the girls, smooth (not faceted) shading and a
  light rim light. No new model files.
- Stage 1 (the paddy-field village, morning) is the benchmark light: deep blue
  sky, warm low sun, soft blue-tinted shadows, thin haze. Other stages keep
  their own presets in `environment_effects.gd`.
- Rain and storm grey the sky and haze and soften the shadows as they come in.
- Fireflies leave a short glow trail and coins twinkle, on Medium and High
  graphics only (Low stays as it was for small phones).
- Pause and end-of-run cards use the same storybook board as the level-done
  card: wooden frame, parchment page, ribbon title, round picture buttons.

## Game feel (letters run)

- Learning and running are separate. A wrong letter never slows the run or
  takes a life: the gate dims, the right letter is said again, and the next
  letter waits a moment and gives a little more listening time
  (`ListenManager` listen help). Three right in a row take that help back.
- A gate counts the lane the child reaches, even a quarter second late.
- The first run (no `letters_tutorial_done` setting) is slower and shows a
  golden "এই পথে" arrow over the right card until three letters are right.
- Bumps (hay, clay pots, a basket, puddles, branches) only wobble the runner
  and slow it a little; a clean jump gets a sparkle and "দারুণ লাফ!".
  They sit just after a gate, never on top of a letter call.
- No red for wrong answers, no loud flashes; lightning waits while a letter
  is being said. Effects and footsteps go quiet under the letter voice
  (`AudioManager.set_voice_duck`).
- Light cloth (white panjabi) stays below pure white so it keeps its folds.
- Check it: `godot --rendering-method gl_compatibility --path . res://tests/game_feel_check.tscn`
  (14 checks; add `--write-movie out.avi --fixed-fps 30` for a video).
