# Credits and licenses

Every outside file the game uses should be listed here with where it came from
and its license. Add a line whenever a new asset goes in.

## Added in the polish batch (feat/polish-ui-ux)

| What | Where in the repo | Source | License |
|---|---|---|---|
| UI sounds: drop_002, select_001, maximize_006, minimize_006, toggle_001, confirmation_004, glass_002 | `assets/Audio/UI/kenney_interface/` | Kenney, "Interface Sounds" (kenney.nl), taken from the mirror https://github.com/Calinou/kenney-interface-sounds | CC0 1.0 (public domain), see `License.txt` there |
| Baloo Da 2 SemiBold (rounded Bangla font for titles and buttons) | `fonts/Baloo_Da_2/` | Google Fonts repository, https://github.com/google/fonts/tree/main/ofl/balooda2 . The static SemiBold file was made from the variable font with fontTools (`varLib.instancer wght=600`) | SIL Open Font License 1.1, see `OFL.txt` |
| Noto Sans Symbols, small subset (✓ ✗ ✕ ★ ☆ ⚙ ♪ ☀ ⌂ and a few more) | `fonts/Noto_Sans_Symbols/` | https://github.com/google/fonts/tree/main/ofl/notosanssymbols , cut down with fontTools `pyftsubset` (wght 600) | SIL Open Font License 1.1, see `OFL.txt` |
| Noto Sans Symbols 2, small subset (▶ ◀ ● ○ ♥ ❀ ⛰ ✦ ⏸ and a few more) | `fonts/Noto_Sans_Symbols_2/` | https://github.com/google/fonts/tree/main/ofl/notosanssymbols2 , cut down with fontTools `pyftsubset` | SIL Open Font License 1.1, see `OFL.txt` |

The village backdrop on the main menu and map, the star burst after a right
answer, the slider knob and the candy buttons are drawn in code
(`scripts/ui/village_backdrop.gd`, `scripts/ui/star_burst.gd`,
`scripts/ui/kid_ui.gd`), so they need no credit.

## Added in the kid-flow batch (feat/kid-flow-weather)

No new outside files. The fireflies, butterflies, bumps, rain, storm,
leaves and lightning are built in code (`scripts/ui/bug_art.gd`,
`scripts/world/firefly_pickups.gd`, `scripts/world/path_bump.gd`,
`scripts/world/weather.gd`), and the catch chimes, whoosh, rain and far
rumble sounds are made in code too (`scripts/world/chime.gd`), so they need
no credit.

## Added in the festivals and leaderboard batch (feat/festivals-leaderboard-security)

No new outside files. The Pohela Boishakh and Bijoy Dibosh pictures (fair,
fair wheel, kites, alpona, sunrise, flowers), the road decorations and the
flags are drawn in code (`scripts/story/story_art.gd`,
`scripts/ui/festival_badge.gd`, `scripts/world/festival_decor.gd`). The flag
follows the Bangladesh flag's own proportions (10:6, red disc of radius one
fifth of the length, set a little toward the pole), so it needs no credit.

## Already in the game before

| What | Where | Source | License |
|---|---|---|---|
| Letter sounds (28 letters) | `assets/Audio/letters/` | see `LICENSE-audio.txt` there | MIT |
| Morning birds, pond, level-complete birds | `assets/Audio/ambience/` | Yellowstone National Park Sound Library (NPS), see `README.md` there | Public domain (US government work) |
| Atkinson Hyperlegible | `fonts/Atkinson_Hyperlegible/` | Google Fonts | SIL OFL 1.1 |
| Fredoka | `fonts/Fredoka/` | Google Fonts | SIL OFL 1.1 |
| Noto Naskh Arabic | `fonts/Noto_Naskh_Arabic/` | Google Fonts | SIL OFL 1.1 |
| Noto Sans Bengali | `fonts/Noto_Sans_Bengali/` | Google Fonts | SIL OFL 1.1 |
| Kenney UI packs (adventure, input prompts, icons, Kenney Future font), older UI clicks | `assets/UI/kenney_*`, `assets/UI/Icons`, `assets/UI/Fonts`, `assets/Audio/UI/*.ogg` | Kenney (kenney.nl) | CC0 1.0 (Kenney's usual license; the pack files in the repo don't carry their own license text) |

## Still to check before the Play Store

The repo has no source note yet for the 3D models and textures in
`assets/Characters`, `assets/Environment`, `assets/Obstacles`,
`assets/Collectibles`, `assets/world`, the gameplay sounds in
`assets/Audio/Gameplay`, and the old music files. Their sources should be
found and added here before the game is published.
