# Background nature sounds

Two looping background tracks. They replace the old instrumental music.

| File | What you hear | Length |
|---|---|---|
| `morning_birds.ogg` | Many birds singing at dawn | about 59 s |
| `pond_frogs_birds.ogg` | A steady frog chorus with a few birds | about 61 s |

The player picks one in **সেটিংস > শব্দ > প্রকৃতির শব্দ** (Settings > Sound > nature sound):

- **Mixed** (default): birds in the menu, pond during play
- **Birds**: birds everywhere
- **Pond**: pond everywhere

## Source and license

Both tracks are made from recordings in the Yellowstone National Park Sound Library
(National Park Service): https://www.nps.gov/yell/learn/photosmultimedia/soundlibrary.htm

The park says: "The files available here were recorded in the park and are in the public
domain. They may be downloaded and used without limitation; however, please credit the
'National Park Service' where appropriate."

Recordings used:

- `morning_birds.ogg`: "Birds - Dawn Chorus"
- `pond_frogs_birds.ogg`: "Boreal Chorus Frogs", "Bird - Warbling Vireo", "Bird - Western Meadow Lark"
- `level_complete_birds.ogg`: one short song phrase from "Bird - Warbling Vireo" (plays when a level is passed)

Credit line for the store page or an about screen:

> Nature sounds: National Park Service (Yellowstone Sound Library), public domain.

## How they were made

Each recording was filtered (high-pass to remove low rumble, light noise reduction),
mixed to mono 44.1 kHz, made into a seamless loop with a 3 second crossfade, set to about
-18 LUFS and saved as Ogg Vorbis (quality 3).

`level_complete_birds.ogg` is a 2.3 second cut of one song phrase, high-passed at 1200 Hz,
noise-reduced, faded in and out, about -20 LUFS, Ogg Vorbis (quality 4). It replaces the old
`victory.wav` jingle in Letters mode; `victory.wav` is now only a fallback if the file is missing.
