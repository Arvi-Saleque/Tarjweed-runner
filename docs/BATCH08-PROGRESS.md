# BATCH 08 - the whole game in English too, two languages, sheets for the voice recordings (progress)

Begins by itself when Batch 07 is finished; then STOP. LOCAL ONLY. No paid voices, no text-to-speech, no AI Arabic, approved recordings untouched, no music, no Stage 4, no push.
All 78 levels must be understood in English from the first screen to the end of stage 3. Bangla stays complete. Arabic and what is learned never change. Later languages can be added.

- **8A** list of every text seen at run time (gd, tscn, data, signs, pictures with text, certificates, parents, errors, credits), sorted by kind. Ids, save keys, paths stay.
- **8B** bn and en with Godot's own translation; lasting keys (menu.play, stage1.level01.title ...); placeholders, plural, numbers (১/1), letters put in, she/he where needed, fallback and report of missing ones; no double level scripts; nothing per frame.
- **8C** choice "বাংলা / English" in the game's own look: first start by the phone's language (others: English), but a child who has played in Bangla stays in Bangla; easy way back from the wrong one, not by words only (picture/flag-like sign); progress, clock, all kept; live where safe, else at a safe point.
- **8D** English for 5 to 10: short, warm, spoken, clear verbs, no slang, no baby talk, few "!". Keep the exact meaning: exactly twice / more than once, first, last, second, middle, coloured, joined, alone, start/middle/end, right to left. Tone: "Let's try again!", "Can you find the missing letter?", "Look closely at the dots.", "Which letter comes first?", "Which letter is here twice?", "Now it's your turn! Say each letter's name.", "Great job!", "Let's see what's ahead!"
- **8E** stories as they are; Bangladesh stays Bangladesh; Doyel playful and short, child natural, elders warm, bookkeeper kind, imam clear and calm; the words of 2.24 come back alike in 3.32.
- **Names**: Tajweed Runner; Doyel; My Village; My Qaida; My Collection; Parents' Corner; Today's Little Adventure; Today, I'm the Teacher!; Letter Explorer; The Little Inventor; The Living Book; The City of Knowledge; The Trail of Tiny Footsteps; The Kingdom of Letters; Uncle Hakim; Uncle Bookkeeper (working name for বই চাচা, decide and write down); Coral Island, Whispering Bamboo Forest, Valley of a Thousand Waterfalls, Clockwork City, Island of Sails, Firefly Island, Cloud Island, Island of Inventions. A glossary.
- **8F** letter names, not words; honorifics; no made-up quotes, verses, hadith or sources; list of what a scholar, teacher or the owner must read; prophets, Al-Jazari and Allah's names as before.
- **8G** every page: also daily, parents, clock, break, graphics, reset, garage, certificates, credits. Wrap, widths, RTL inside LTR, 16:9 to 20:9 and 4:3; never solved by tiny letters.
- **8H** sound: Arabic in both; Bangla voices only in Bangla; in English text and subtitles with right timing, no empty waiting, no error shown; clean place for English voices later; no overlaps.
- **8I** master list of all spoken lines with the 25 columns asked (Voice ID, key, stage, level, scene, speaker, character, bn, en, emotion, pace, pronunciation, length bn/en, bn status + file, en status, file names, where used, uses, priority, placeholders, religious review, human review); lists by speaker and state; no raw placeholders for the speaker; sums; no made-up prices.
- **8J** folders for the recordings (outside the game's export), sheets per speaker, tool that checks files (missing, unexpected, double, format, empty, unused, wrong language). No fake files.
- **8K** audit tool for missing/empty/mismatched/hard-coded/overflow/glyphs; all 78 levels in both; switching bn-en-bn at 12 kinds of places. **8L** same seeds, same questions, answers, stars in both. **8M** pictures side by side (26 places), 14 films in English. **8N** cost in start, memory, size.
- **ZIP 1**: 01-BATCH08-EXECUTIVE-SUMMARY, 02-LOCALIZATION-ARCHITECTURE, 03-BENGALI-ENGLISH-COVERAGE, 04-LANGUAGE-SWITCHING, 05-STORY-LOCALIZATION, 06-ISLAMIC-CONTENT-REVIEW, 07-UI-AND-FONT-VALIDATION, 08-AUDIO-FALLBACK, 09-GAMEPLAY-PARITY, 10-REGRESSION-RESULTS, 11-PERFORMANCE-IMPACT, 12-REMAINING-ISSUES, 13-CHANGED-FILES (.md), BATCH08-PROGRESS.md; inventory, missing CSV, glossary, religious checklist, tools, logs, pictures, films.
- **ZIP 2**: MASTER-VOICE-INVENTORY.csv/.xlsx, BENGALI-EXISTING-RECORDINGS, BENGALI-MISSING-RECORDINGS, ENGLISH-MISSING-RECORDINGS, ARABIC-APPROVED-INVENTORY, REUSABLE-DIALOGUE, DYNAMIC-DIALOGUE, RECORDING-PRIORITIES, VOICE-DURATION-ESTIMATES (.csv), VOICE-RECORDING-GUIDE.md, AUDIO-INTEGRATION-GUIDE.md, scripts per speaker in folders; no audio inside. Say apart: % of text, untranslated, bn voice, en voice, Arabic, missing, what people must review, phone tests. Never call it full English sound.

| Phase | State |
|---|---|
| 8A, 8B | done: `scripts/i18n/lang.gd`, `tools/i18n/`, 4,383 texts with lasting keys (`docs/localization/catalog.csv`) |
| 8C | done: two cards at the first start, "অ A" in the settings; players from before stay in Bangla; 109 checks at twelve points |
| 8D, 8E | done: English of every text (draft of Claude, nobody has read it over yet); glossary `docs/localization/GLOSSARY.md` |
| 8F | done: list of 127 texts for an alim (English drafts); nothing added to them |
| 8G | done: 729 steps and all pages open in English without a Bangla letter and without a cut word |
| 8H | done: English is text only; Arabic as before; `assets/Audio/voice_en/` is looked at when there are files |
| 8I, 8J | done: `tools/voice/inventory.py`, `check_recordings.py`; sheets per speaker (1,680 Bangla lines recorded, 130 missing; 1,566 English to record) |
| 8K, 8L | done: `tools/i18n/audit.py`, `tests/lang_check.gd`; 47,139 questions the same in both languages |
| 8M | done: pictures side by side, 14 films in English |
| 8N | done: 70 ms and 2 MB when English is chosen, nothing in Bangla (PC) |
| ZIP | `art_source/tajweed-runner-batch08_2026-12-30.zip`, `art_source/tajweed-runner-voice-recording_2026-12-30.zip` |
