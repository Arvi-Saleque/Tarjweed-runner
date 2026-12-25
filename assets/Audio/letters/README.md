# Letter sounds for the Letters (Listen & Pick) mode

One short recording per Arabic letter lives in this folder. The game picks them up by file name.

- Format: `.ogg` (best), `.wav` or `.mp3`. Mono, 44.1 kHz, about 1 second, no silence at the start.
- Say the letter's name the way it is taught in Qaida (for example "baa" for ب).
- Keep the volume of all files about the same.
- If a file is missing, the game shows that letter's Bangla name on screen instead, so the mode still works.

| File name | Letter | Bangla name |
|---|---|---|
| `01_alif.ogg` | ا | আলিফ |
| `02_ba.ogg` | ب | বা |
| `03_ta.ogg` | ت | তা |
| `04_tha.ogg` | ث | ছা |
| `05_jim.ogg` | ج | জিম |
| `06_hha.ogg` | ح | হা (ح) |
| `07_kha.ogg` | خ | খা |
| `08_dal.ogg` | د | দাল |
| `09_dhal.ogg` | ذ | জাল |
| `10_ra.ogg` | ر | রা |
| `11_zay.ogg` | ز | যা |
| `12_sin.ogg` | س | সিন |
| `13_shin.ogg` | ش | শিন |
| `14_sad.ogg` | ص | সোয়াদ |
| `15_dad.ogg` | ض | দোয়াদ |
| `16_taa.ogg` | ط | তোয়া |
| `17_zaa.ogg` | ظ | জোয়া |
| `18_ain.ogg` | ع | আইন |
| `19_ghain.ogg` | غ | গাইন |
| `20_fa.ogg` | ف | ফা |
| `21_qaf.ogg` | ق | ক্বাফ |
| `22_kaf.ogg` | ك | কাফ |
| `23_lam.ogg` | ل | লাম |
| `24_mim.ogg` | م | মিম |
| `25_nun.ogg` | ن | নুন |
| `26_waw.ogg` | و | ওয়াও |
| `27_ha.ogg` | ه | হা (ه) |
| `28_ya.ogg` | ي | ইয়া |

Levels use these letters: level 1 = 01, 02, 23, 24; level 2 adds 03, 10, 12, 25; level 3 adds 05, 08, 20, 22, 26, 28; level 4 adds 04, 07, 09, 11, 13, 19, 21, 27; level 5 adds 06, 14, 15, 16, 17, 18.

## Source of the current recordings

All 28 `.ogg` files are the game owner's own voice, recorded on 25 December 2026. They replace the earlier third-party set (MIT), which is no longer in the game.

- Processing: high-pass at 70 Hz, silence cut at both ends, loudness evened out (about -18 LUFS), mono, 44.1 kHz, Ogg Vorbis quality 6.
- The cut keeps the soft breath before the voice (ث, ح, ف, س). A plain -42 dB cut removes most of it from ث and ح.
- The Web export preset includes `assets/Audio/letters/*` explicitly, because that preset only exports resources used by scenes and these files are loaded by name at runtime.
