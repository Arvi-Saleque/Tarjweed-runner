extends Node
## ListenManager — "Listen & Pick" letter game for young kids.
##
## A gate row with Arabic letters (one per lane) comes toward the runner. When
## it gets close, the sound of one letter plays. The child moves into the lane
## whose gate shows that letter.
##
## The game is split into STAGES (a village path on the stage map). Stages 1-4
## teach 7 letters each in the game's easy-first order; stage 5 is a review of
## letters that sound alike; stage 6 shows every letter in the shapes it takes
## inside a word (start, middle, end). Every stage has the same 5 levels:
##   1 intro (3 letters, only 2 lanes, the third lane is a flower)
##   2 new friends (+2 letters)
##   3 whole group (all 7)
##   4 catch the twins (look-alike letters side by side, with earlier stages)
##   5 festival run (earlier stages' letters come back)
##
## A missed letter comes back a little later (spaced: about 1, 3, 6 and 13
## gates after the miss). Speed goes up a little after 3 right answers in a
## row and down a little after a miss, within a small range.
##
## Letter audio lives in AUDIO_DIR, one file per letter, named by LETTERS[i].id
## (for example res://assets/Audio/letters/02_ba.ogg). .ogg, .wav and .mp3 work.
## When a letter's file is missing, the HUD shows the letter's Bangla name
## instead, so the mode stays playable while audio is being recorded.

signal question_changed(question: Dictionary)   # {} when no gate is active
signal answer_result(correct: bool, chosen_lane: int, correct_lane: int)
signal wrong_answer_letter(letter: Dictionary)  # the letter that was right
signal progress_changed(correct_count: int, target: int)
signal level_completed(level: int, stars: int, is_stage_complete: bool)
signal firefly_caught(kind: String)   # a firefly / butterfly on the path was caught

const PlayDifficultyScript = preload("res://scripts/settings/play_difficulty.gd")
const WeatherChoiceScript = preload("res://scripts/settings/weather_choice.gd")
const FamilyPlayScript = preload("res://scripts/family/family_play.gd")
const MasteryScript = preload("res://scripts/learning/mastery.gd")
const AgePresetScript = preload("res://scripts/learning/age_preset.gd")
const QaidaBookScript = preload("res://scripts/learning/qaida_book.gd")
const StageBookScript = preload("res://scripts/learning/stage_book.gd")
const MurakkabScript = preload("res://scripts/learning/isles/murakkab.gd")
const MkToolsScript = preload("res://scripts/learning/murakkab/mk_tools.gd")
const AUDIO_DIR := "res://assets/Audio/letters/"
const AUDIO_EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
const OLD_PROGRESS_KEY := "listen_stage_progress"   # single 5-level stage (before stages)
const PROGRESS_KEY := "letters_progress"            # stages + levels
const LEVEL_COUNT: int = 5
const STAGE_COUNT: int = 6

# Gate timing (seconds before the gate reaches the runner).
const ANNOUNCE_SECONDS: float = 4.6      # first time the letter sound plays
const REPLAY_AFTER_SECONDS: float = 2.0  # automatic second play
const REPLAY_MIN_SECONDS_LEFT: float = 1.1
const RESOLVE_Z: float = 0.0             # gate reaches the runner here
const FIRST_GATE_DISTANCE: float = 62.0  # metres from the start line
const NEXT_TRACK_Z_KEY := "_listen_next_track_z"
const MUSIC_DUCK_DB: float = 9.0

# Learning help is kept apart from running speed. Running speed comes only
# from the level, the সহজ / মাঝারি / কঠিন choice and the weather. The
# letters adapt in their own way: after a miss the next letter is called a
# little earlier (more time to listen and think); a run of right answers
# slowly takes that extra time away again. A right or wrong answer never
# makes the run faster or slower.
const STREAK_FOR_LESS_HELP: int = 3
const LISTEN_HELP_STEP: float = 0.5      # seconds added after a miss
const LISTEN_HELP_EASE: float = 0.25     # seconds taken away after 3 right in a row
const LISTEN_HELP_MAX: float = 1.5
const SPEED_MIN: float = 7.0
const SPEED_MAX: float = 11.5
# A child who moves to the right lane just a moment late still counts as
# right: the gate waits this long (seconds) after reaching the runner.
const LATE_GRACE_SECONDS: float = 0.28
# After a miss the right letter is heard once more; the next letter waits
# this long so the two never cut each other off.
const AFTER_MISS_QUIET_MS: int = 1100
# First letter run ever: the run is a little slower and a hand shows the way
# for the first right answers (see listen_hud.gd). Saved once done.
const TUTORIAL_KEY := "letters_tutorial_done"
const TUTORIAL_RIGHT_NEEDED: int = 3
const TUTORIAL_SPEED_FACTOR: float = 0.82

# A missed letter is asked again this many gates later (counted from the next
# gate that is built; a gate or two are usually built ahead of the runner).
const REVIEW_OFFSETS: Array[int] = [0, 2, 5, 12]

# Standard order of the 28 letters. "id" is also the audio file name.
const LETTERS: Array[Dictionary] = [
	{"id": "01_alif", "letter": "ا", "bangla": "আলিফ"},
	{"id": "02_ba", "letter": "ب", "bangla": "বা"},
	{"id": "03_ta", "letter": "ت", "bangla": "তা"},
	{"id": "04_tha", "letter": "ث", "bangla": "ছা"},
	{"id": "05_jim", "letter": "ج", "bangla": "জিম"},
	{"id": "06_hha", "letter": "ح", "bangla": "পেট কাটা হা"},
	{"id": "07_kha", "letter": "خ", "bangla": "খা"},
	{"id": "08_dal", "letter": "د", "bangla": "দাল"},
	{"id": "09_dhal", "letter": "ذ", "bangla": "জাল"},
	{"id": "10_ra", "letter": "ر", "bangla": "রা"},
	{"id": "11_zay", "letter": "ز", "bangla": "যা"},
	{"id": "12_sin", "letter": "س", "bangla": "সিন"},
	{"id": "13_shin", "letter": "ش", "bangla": "শিন"},
	{"id": "14_sad", "letter": "ص", "bangla": "সোয়াদ"},
	{"id": "15_dad", "letter": "ض", "bangla": "দোয়াদ"},
	{"id": "16_taa", "letter": "ط", "bangla": "তোয়া"},
	{"id": "17_zaa", "letter": "ظ", "bangla": "জোয়া"},
	{"id": "18_ain", "letter": "ع", "bangla": "আইন"},
	{"id": "19_ghain", "letter": "غ", "bangla": "গাইন"},
	{"id": "20_fa", "letter": "ف", "bangla": "ফা"},
	{"id": "21_qaf", "letter": "ق", "bangla": "ক্বাফ"},
	{"id": "22_kaf", "letter": "ك", "bangla": "কাফ"},
	{"id": "23_lam", "letter": "ل", "bangla": "লাম"},
	{"id": "24_mim", "letter": "م", "bangla": "মিম"},
	{"id": "25_nun", "letter": "ن", "bangla": "নুন"},
	{"id": "26_waw", "letter": "و", "bangla": "ওয়াও"},
	{"id": "27_ha", "letter": "ه", "bangla": "গোল হা"},
	{"id": "28_ya", "letter": "ي", "bangla": "ইয়া"},
]

# The stage map: 4 stages of 7 letters in the game's easy-first order, then a
# review stage of letters that sound alike. "letters" is in teaching order.
const STAGES: Array[Dictionary] = [
	{
		"name": "ধানক্ষেতের পথ", "place": "গ্রাম",
		"letters": ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta", "25_nun", "10_ra"],
	},
	{
		"name": "নদীর ঘাট", "place": "ঘাট",
		"letters": ["12_sin", "08_dal", "20_fa", "22_kaf", "26_waw", "28_ya", "05_jim"],
	},
	{
		"name": "চা বাগান", "place": "চা বাগান",
		"letters": ["04_tha", "07_kha", "09_dhal", "11_zay", "13_shin", "19_ghain", "21_qaf"],
	},
	{
		"name": "সুন্দরবন", "place": "বন",
		"letters": ["27_ha", "06_hha", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain"],
	},
	{
		"name": "অক্ষর মেলা", "place": "মেলা", "review": true,
		# Sound-alike groups: ت ط, س ص ث, ح ه خ, ك ق, ذ ز ظ, ا ع
		"letters": [
			"03_ta", "16_taa", "12_sin", "14_sad", "04_tha",
			"06_hha", "27_ha", "07_kha",
			"22_kaf", "21_qaf", "09_dhal", "11_zay", "17_zaa", "01_alif", "18_ain",
		],
	},
	{
		# Letter forms: the gate shows the letter as it looks at the start,
		# middle or end of a word; the sound is still the letter's own name.
		"name": "অক্ষরের রূপ", "place": "সৈকত", "forms": true,
		"letters": [
			"01_alif", "02_ba", "24_mim", "23_lam", "03_ta", "25_nun", "10_ra",
			"12_sin", "08_dal", "20_fa", "22_kaf", "26_waw", "28_ya", "05_jim",
			"04_tha", "07_kha", "09_dhal", "11_zay", "13_shin", "19_ghain", "21_qaf",
			"27_ha", "06_hha", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain",
		],
	},
]

# The 5 levels of stages 1-4. "letter_count" = how many of the stage's letters
# (from the start of its list) are in play.
const STAGE_LEVELS: Array[Dictionary] = [
	{"name": "পরিচয়", "letter_count": 3, "lanes": 2, "correct_needed": 5,
		"speed": 8.0, "gate_gap": 62.0, "similar_chance": 0.0},
	{"name": "নতুন বন্ধু", "letter_count": 5, "lanes": 3, "correct_needed": 6,
		"speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.0},
	{"name": "পুরো দল", "letter_count": 7, "lanes": 3, "correct_needed": 7,
		"speed": 9.0, "gate_gap": 58.0, "similar_chance": 0.25},
	{"name": "যমজ ধরো", "letter_count": 7, "lanes": 3, "correct_needed": 8,
		"speed": 9.5, "gate_gap": 56.0, "similar_chance": 0.8, "look_alike": true, "with_earlier": true},
	{"name": "উৎসব দৌড়", "letter_count": 7, "lanes": 3, "correct_needed": 10,
		"speed": 10.0, "gate_gap": 54.0, "similar_chance": 0.35, "with_earlier": true, "review_earlier": true},
]

# The 5 levels of the review stage (sound-alike letters, then all 28).
const REVIEW_LEVELS: Array[Dictionary] = [
	{"name": "কান খাড়া", "letter_count": 5, "lanes": 3, "correct_needed": 6,
		"speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.9, "sound_alike": true},
	{"name": "আরও জোড়া", "letter_count": 8, "lanes": 3, "correct_needed": 7,
		"speed": 9.0, "gate_gap": 58.0, "similar_chance": 0.9, "sound_alike": true},
	{"name": "সব জোড়া", "letter_count": 15, "lanes": 3, "correct_needed": 8,
		"speed": 9.0, "gate_gap": 58.0, "similar_chance": 0.85, "sound_alike": true},
	{"name": "সব অক্ষর", "letter_count": 15, "lanes": 3, "correct_needed": 8,
		"speed": 9.5, "gate_gap": 56.0, "similar_chance": 0.6, "all_letters": true},
	{"name": "উৎসব দৌড়", "letter_count": 15, "lanes": 3, "correct_needed": 10,
		"speed": 10.0, "gate_gap": 54.0, "similar_chance": 0.5, "all_letters": true},
]

# The 5 levels of the letter-forms stage. "form" is the shape every gate of a
# row shows; "mixed" picks start, middle or end per row, "any" adds the plain
# letter too. "letter_stages" = letters of stages 1..n are in play;
# "connectors_only" keeps out ا د ذ ر ز و, which never join the next letter
# (their start form is the plain letter).
const FORMS_LEVELS: Array[Dictionary] = [
	{"name": "শুরুর রূপ", "form": "initial", "letter_stages": 2, "connectors_only": true,
		"lanes": 2, "correct_needed": 6, "speed": 8.0, "gate_gap": 62.0, "similar_chance": 0.0},
	{"name": "মাঝের রূপ", "form": "medial", "letter_stages": 2, "connectors_only": true,
		"lanes": 3, "correct_needed": 7, "speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.2},
	{"name": "শেষের রূপ", "form": "final", "letter_stages": 3,
		"lanes": 3, "correct_needed": 7, "speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.25},
	{"name": "রূপের যমজ", "form": "mixed", "letter_stages": 4,
		"lanes": 3, "correct_needed": 8, "speed": 9.0, "gate_gap": 58.0, "similar_chance": 0.8, "look_alike": true},
	{"name": "উৎসব দৌড়", "form": "any", "letter_stages": 4,
		"lanes": 3, "correct_needed": 10, "speed": 9.5, "gate_gap": 56.0, "similar_chance": 0.4},
]

const TATWEEL: String = "\u0640"
## Letters that never join the letter after them.
const NON_CONNECTORS: Array[String] = ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]
const FORM_INITIAL: String = "initial"
const FORM_MEDIAL: String = "medial"
const FORM_FINAL: String = "final"
const FORM_ISOLATED: String = "isolated"
const FORM_NAMES_BN: Dictionary = {
	FORM_ISOLATED: "একা",
	FORM_INITIAL: "শুরুতে",
	FORM_MEDIAL: "মাঝে",
	FORM_FINAL: "শেষে",
}
## Example letters the forms intro card shows for each level.
const FORMS_INTRO_LETTERS: Array = [
	["02_ba", "24_mim", "23_lam"],
	["02_ba", "12_sin", "05_jim"],
	["02_ba", "10_ra", "27_ha"],
	["18_ain", "27_ha", "22_kaf"],
	[],
]

# Letters that look alike (same body, different dots). Used by "catch the twins".
const LOOK_ALIKE_GROUPS: Array = [
	["02_ba", "03_ta", "04_tha", "25_nun", "28_ya"],
	["05_jim", "06_hha", "07_kha"],
	["08_dal", "09_dhal"],
	["10_ra", "11_zay"],
	["12_sin", "13_shin"],
	["14_sad", "15_dad"],
	["16_taa", "17_zaa"],
	["18_ain", "19_ghain"],
	["20_fa", "21_qaf"],
	["22_kaf", "23_lam"],
	["24_mim", "27_ha"],
]

# Letters that sound alike. Used by the review stage.
const SOUND_ALIKE_GROUPS: Array = [
	["03_ta", "16_taa"],
	["12_sin", "14_sad", "04_tha"],
	["06_hha", "27_ha", "07_kha"],
	["22_kaf", "21_qaf"],
	["09_dhal", "11_zay", "17_zaa"],
	["01_alif", "18_ain"],
	["08_dal", "15_dad"],
	["19_ghain", "07_kha"],
]

var _letter_by_id: Dictionary = {}
## The 29th letter of the printed Qaida, between ha and ya. It is asked only in stage 1 (level 1.15 on);
## lists of "all letters" (album, garden, runs) keep the 28. Heard in the owner's own recording for the Qaida.
const HAMZA := {"id": "29_hamza", "letter": "ء", "bangla": "হামযা"}
const HAMZA_KEY := "l01_hamza"
## Hamza has no arms of its own: joined to others it sits on a seat (Qaida page 12). The three first are its rooms in the games;
## the others are its further faces in the book's tables.
const HAMZA_FORMS := {"isolated": "ء", "initial": "ئـ", "medial": "ـئـ", "final": "ـئ", "initial_alif": "أ", "final_alif": "ـأ", "final_waw": "ـؤ"}

## A Learning World mission's run (scripts/learning/mission_screen.gd):
## {"focus": [ids], "earlier": [ids], "config": {level config}, "kind": ...}.
## While it is set, the run plays these letters and saves nothing to the
## stage map; its result goes to mission_result. Empty for every other run.
var mission_run: Dictionary = {}
var mission_result: Dictionary = {}
var _audio_cache: Dictionary = {}   # id -> AudioStream or null

var _active: bool = false
var _stage: int = 1
var _level: int = 1
var _focus: Array[String] = []      # letters this level teaches (right answers)
var _earlier: Array[String] = []    # letters from earlier stages in play
var _pool: Array[String] = []       # every letter that may show on a gate
var _recent: Array[String] = []
var _review_due: Array[Dictionary] = []   # [{"id", "due"}] missed letters to ask again
var _correct_count: int = 0
var _mistakes: int = 0
var _streak: int = 0
## The weather of the run playing now (sun, rain or storm), set by Weather.
var run_weather: String = "sun"
var _listen_help: float = 0.0       # extra listening seconds; kept for the whole app session
var _hold_announce_until_ms: int = 0
var _tutorial: bool = false
var _tutorial_right: int = 0
var _letter_results: Dictionary = {}   # id -> {"right", "wrong"} for this run
## The same of the run that has just ended, for its result page.
var last_run_results: Dictionary = {}
var _row_form_bag: Array[String] = []   # forms stage: shapes still to show this cycle
var _resolved_rows: Dictionary = {}   # row instance id -> true
var _next_row_id: int = 1

var _current_row: Node3D = null
var _current_question: Dictionary = {}
var _announced_at_ms: int = -1
var _replayed: bool = false

## Family play (scripts/family/family_play.gd) turns these off: in "বড়রা বলবে"
## the grown-up says the letter, so the app stays quiet (the speaker button
## still plays it); on a grown-up's turn the answers don't count in the
## child's letter report.
var prompt_voice_enabled: bool = true
var record_letter_stats: bool = true

var _voice_player: AudioStreamPlayer
## One voice at a time: all that is spoken goes through it.
const SpeechScript = preload("res://scripts/learning/speech.gd")
const VoiceLinesScript = preload("res://scripts/learning/voice_lines.gd")
var speech: Node
var _jingle_player: AudioStreamPlayer
var _music_duck_active: bool = false
var _music_db_before_duck: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for entry in LETTERS:
		_letter_by_id[entry["id"]] = entry
	_letter_by_id[HAMZA["id"]] = HAMZA

	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = AudioManager.BUS_VOICE
	_voice_player.name = "LetterVoice"
	_voice_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)
	speech = SpeechScript.new()
	speech.name = "Speech"
	add_child(speech)

	_jingle_player = AudioStreamPlayer.new()
	_jingle_player.name = "LevelJingle"
	_jingle_player.bus = &"SFX"
	_jingle_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_jingle_player)

	_migrate_old_progress()
	_open_stages_after_finished_ones()
	GameManager.current_listen_stage = get_unlocked_stage()
	GameManager.current_listen_level = get_unlocked_level_in(GameManager.current_listen_stage)

	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over_triggered.connect(_on_game_over)


# =============================================================================
# Public API: stages and levels
# =============================================================================

func get_stage() -> int:
	return _stage


func get_level() -> int:
	return _level


func get_stage_count() -> int:
	return STAGE_COUNT


func get_level_count() -> int:
	return LEVEL_COUNT


func get_stage_info(stage: int) -> Dictionary:
	return STAGES[clampi(stage, 1, STAGE_COUNT) - 1]


func get_stage_name(stage: int) -> String:
	return str(get_stage_info(stage).get("name", ""))


## The Arabic letters a stage teaches, in teaching order.
func get_stage_letters(stage: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for letter_id in get_stage_info(stage).get("letters", []):
		result.append(get_letter(str(letter_id)))
	return result


func get_level_config_for(stage: int, level: int) -> Dictionary:
	if not mission_run.is_empty():
		var config: Dictionary = STAGE_LEVELS[1].duplicate()
		config.merge(mission_run.get("config", {}), true)
		config["name"] = str(mission_run.get("title", config.get("name", "")))
		return config
	var info: Dictionary = get_stage_info(stage)
	var table: Array[Dictionary] = STAGE_LEVELS
	if bool(info.get("review", false)):
		table = REVIEW_LEVELS
	elif bool(info.get("forms", false)):
		table = FORMS_LEVELS
	return table[clampi(level, 1, LEVEL_COUNT) - 1]


func is_mission_run() -> bool:
	return not mission_run.is_empty()


## True for the letter-forms stage (start, middle and end shapes).
func is_forms_stage(stage: int) -> bool:
	return bool(get_stage_info(stage).get("forms", false))


## A letter's shapes: {"isolated", "initial", "medial", "final"}. A kashida
## (U+0640) stands in for the neighbouring letters, so the font joins it.
func get_letter_forms(letter_id: String) -> Dictionary:
	var plain: String = str(get_letter(letter_id).get("letter", ""))
	if plain.is_empty():
		return {}
	if letter_id == str(HAMZA["id"]):
		return HAMZA_FORMS
	if NON_CONNECTORS.has(letter_id):
		return {
			FORM_ISOLATED: plain,
			FORM_INITIAL: plain,
			FORM_MEDIAL: TATWEEL + plain,
			FORM_FINAL: TATWEEL + plain,
		}
	return {
		FORM_ISOLATED: plain,
		FORM_INITIAL: plain + TATWEEL,
		FORM_MEDIAL: TATWEEL + plain + TATWEEL,
		FORM_FINAL: TATWEEL + plain,
	}


## The letter entry with "letter" swapped for one of its shapes. The plain
## letter stays in "plain", the shape name in "form".
func get_letter_in_form(letter_id: String, form: String) -> Dictionary:
	var entry: Dictionary = get_letter(letter_id).duplicate()
	if entry.is_empty():
		return entry
	var forms: Dictionary = get_letter_forms(letter_id)
	entry["plain"] = str(entry.get("letter", ""))
	entry["letter"] = str(forms.get(form, entry["plain"]))
	entry["form"] = form
	entry["form_bn"] = str(FORM_NAMES_BN.get(form, ""))
	return entry


## What the level-start card shows the first time a level is played:
## {"title", "subtitle", "items": [letter entries]}; forms items also carry
## "forms" (isolated, initial, medial, final) and "focus_form". {} = no card.
func get_level_intro(stage: int, level: int) -> Dictionary:
	var info: Dictionary = get_stage_info(stage)
	if bool(info.get("review", false)):
		return {}
	var items: Array[Dictionary] = []
	if bool(info.get("forms", false)):
		var config: Dictionary = get_level_config_for(stage, level)
		var focus_form: String = str(config.get("form", FORM_INITIAL))
		var ids: Array = FORMS_INTRO_LETTERS[clampi(level, 1, LEVEL_COUNT) - 1]
		for letter_id in ids:
			var entry: Dictionary = get_letter(str(letter_id)).duplicate()
			var forms: Dictionary = get_letter_forms(str(letter_id))
			entry["forms"] = [forms[FORM_ISOLATED], forms[FORM_INITIAL], forms[FORM_MEDIAL], forms[FORM_FINAL]]
			entry["focus_form"] = focus_form
			items.append(entry)
		if items.is_empty():
			return {}
		var subtitle := "একই অক্ষর, শব্দের কোথায় আছে তাই দেখতে একটু আলাদা"
		match focus_form:
			FORM_INITIAL:
				subtitle = "শব্দের শুরুতে অক্ষরের একটা লেজ হয়, পরের অক্ষরকে ধরে"
			FORM_MEDIAL:
				subtitle = "শব্দের মাঝে অক্ষর দুই পাশের অক্ষরকেই ধরে"
			FORM_FINAL:
				subtitle = "শব্দের শেষে অক্ষর আগের অক্ষরকে ধরে"
		return {"title": str(config.get("name", "")), "subtitle": subtitle, "items": items, "forms": true}

	# Stages 1-4: level 1 meets the first 3 letters, level 2 two more,
	# level 3 the last two.
	var stage_letters: Array = info.get("letters", [])
	var ranges: Array = [[0, 3], [3, 5], [5, 7]]
	if level < 1 or level > ranges.size():
		return {}
	var from: int = int(ranges[level - 1][0])
	var to: int = mini(int(ranges[level - 1][1]), stage_letters.size())
	for i in range(from, to):
		items.append(get_letter(str(stage_letters[i])))
	if items.is_empty():
		return {}
	return {"title": "নতুন বন্ধু" if level > 1 else "নতুন অক্ষর", "subtitle": "ছুঁয়ে শোনো, তারপর খেলা শুরু", "items": items}


## The intro card shows only until the level is finished once.
func should_show_intro(stage: int, level: int) -> bool:
	return get_stage_level_stars(stage, level) == 0 and not get_level_intro(stage, level).is_empty()


## Kept for older callers: the config of `level` in the current stage.
func get_level_config(level: int) -> Dictionary:
	return get_level_config_for(GameManager.current_listen_stage, level)


func get_level_name(stage: int, level: int) -> String:
	return str(get_level_config_for(stage, level).get("name", ""))


## The level's own speed plus the adaptive step (how the child is playing).
## সহজ / মাঝারি / কঠিন add a little on top (and raise the top speed), and
## rain or a storm slows the run a little.
func get_level_speed() -> float:
	var base: float = float(get_level_config(GameManager.current_listen_level).get("speed", 9.0))
	var bonus: float = PlayDifficultyScript.speed_bonus()
	var speed := clampf(base + bonus, SPEED_MIN, SPEED_MAX + bonus)
	# The child's age (Learning setting) eases the letter calls a little.
	speed *= AgePresetScript.run_speed_factor()
	if _tutorial:
		speed *= TUTORIAL_SPEED_FACTOR
	return speed * WeatherChoiceScript.speed_factor(run_weather)


## Seconds before a gate when its letter is first called (more after a miss).
func get_announce_seconds() -> float:
	return ANNOUNCE_SECONDS + _listen_help + (READ_SECONDS if by_eye() else 0.0)


## The run by the eye (murakkab): its letters stand apart on a board, the gates bear murakkab, and nobody says a name before the child has chosen (mission_run "eye").
const READ_SECONDS := 4.0
func by_eye() -> bool:
	return bool(mission_run.get("eye", false))


## True during the very first letter run (the hand shows the way).
func is_tutorial() -> bool:
	return _tutorial


func get_gate_gap() -> float:
	return float(get_level_config(GameManager.current_listen_level).get("gate_gap", 60.0))


func get_correct_needed() -> int:
	return int(get_level_config_for(_stage, _level).get("correct_needed", 5))


func get_correct_needed_for(level: int) -> int:
	return int(get_level_config(level).get("correct_needed", 5))


func get_correct_count() -> int:
	return _correct_count


func get_letter(letter_id: String) -> Dictionary:
	var own := StageBookScript.of_item(letter_id)      # (a thing of a stage after the third)
	if own:
		return own.item(letter_id)
	if letter_id.contains(ITEM_SEP):
		return _form_item(letter_id)
	if MurakkabScript.is_item(letter_id):       # (joined letters of the Qaida's exercises, stage 3)
		return MurakkabScript.entry(letter_id)
	if letter_id.contains(MARK_SEP) or letter_id.begins_with("mq_") or letter_id.begins_with("wd_"):
		return _qaida_item(letter_id)
	return _letter_by_id.get(letter_id, {})


## (Tests that put a stage in or take it out again.)
func forget_sounds() -> void:
	_audio_cache.clear()


## The recording of a letter (null when there is none).
func letter_stream(letter_id: String) -> AudioStream:
	return _get_letter_stream(letter_id)


func has_letter_audio(letter_id: String) -> bool:
	return _get_letter_stream(letter_id) != null


# =============================================================================
# Worlds 3-7 items (Noorani Qaida lessons 3-7, see QaidaBook)
# =============================================================================
# "mq_05" is one of the 14 muqatta'at openings; "02_ba^fatha" is a letter
# with a mark (also a tanween "^fathatan" or a standing mark
# "^khari_fatha"); "wd_07" is one of lesson 6's words. Their sound is never a letter recording: each needs its own
# teacher recording (QaidaBook.audio_key), heard for children only once
# signed off; debug builds may preview an unsigned recording.

const MARK_SEP := "^"
var _qaida_cache: Dictionary = {}


func _qaida_item(item_id: String) -> Dictionary:
	if _qaida_cache.has(item_id):
		return _qaida_cache[item_id]
	var entry := {}
	if item_id.begins_with("mq_"):
		var mq := QaidaBookScript.muqattaat(item_id)
		if mq.is_empty():
			return {}
		var names: Array[String] = []
		for id in mq["letters"]:
			names.append(str(_letter_by_id.get(str(id), {}).get("bangla", "")))
		entry = {"id": item_id, "letter": str(mq["text"]), "bangla": " ".join(names),
			"letters": (mq["letters"] as Array).duplicate(), "kind": "muqattaat"}
	elif item_id.begins_with("wd_"):
		var w := QaidaBookScript.word(item_id)
		if w.is_empty():
			return {}
		# "letters": the marked letters the word is spelled with ([] when it
		# can only be read whole); "bangla": the spelling (হিজ্জে).
		entry = {"id": item_id, "letter": str(w["text"]), "bangla": QaidaBookScript.hijje_bn(str(w["text"])),
			"letters": QaidaBookScript.syllables_of(str(w["text"])), "kind": "word"}
	else:
		var base := base_id(item_id)
		var mark := mark_of(item_id)
		if not _letter_by_id.has(base) or not QaidaBookScript.MARKS.has(mark):
			return {}
		# Lesson 5 prints its hamza (ء) where lesson 4 had alif.
		var name := str(_letter_by_id[base]["bangla"])
		if base == "01_alif" and mark in QaidaBookScript.TANWEEN_ORDER:
			name = "হামযা"
		entry = {"id": item_id, "letter": QaidaBookScript.harakat_text(base, mark),
			"bangla": "%s %s" % [name, QaidaBookScript.MARK_NAMES_BN[mark]],
			"base": base, "mark": mark, "kind": "harakat"}
	_qaida_cache[item_id] = entry
	return entry


## The mark of a harakat item ("fatha"), "" for anything else.
func mark_of(item_id: String) -> String:
	var at := item_id.find(MARK_SEP)
	return "" if at < 0 else item_id.substr(at + 1)


## What an item sounds like: two answers may not sound the same. A shape
## sounds like its letter; a marked letter and a muqatta'at are their own.
func sound_id(item_id: String) -> String:
	var own := StageBookScript.of_item(item_id)
	if own:
		return own.sound_id(item_id)
	if item_id.begins_with("29_hamza^"):      # (an alif with a mark is a hamza, the Qaida says: one sound, one recording)
		return "01_alif^" + mark_of(item_id)
	return base_id(item_id) if item_id.contains(ITEM_SEP) else item_id


## "letter", "form", "harakat" (any mark), "muqattaat" or "word".
func item_kind(item_id: String) -> String:
	var own := StageBookScript.of_item(item_id)
	if own:
		return str(own.item(item_id).get("kind", own.world()))
	if item_id.begins_with("wd_"):
		return "word"
	if MurakkabScript.is_item(item_id):
		return str(MurakkabScript.entry(item_id).get("kind", "murakkab"))
	if item_id.contains(ITEM_SEP):
		return "form"
	if item_id.contains(MARK_SEP):
		return "harakat"
	if item_id.begins_with("mq_"):
		return "muqattaat"
	return "letter"


# =============================================================================
# World 2 items: a letter in one of its shapes ("02_ba@initial")
# =============================================================================
# A form item is shown in that shape (the font shapes it from the letter and
# kashidas, nothing is drawn by hand) and sounds like the letter itself:
# its name is the approved letter recording, nothing new is pronounced.

const ITEM_SEP := "@"
const ZWNJ := "\u200C"
var _form_cache: Dictionary = {}


## The letter id of an item ("02_ba@final", "02_ba^fatha" -> "02_ba"); a
## letter id (or a muqatta'at) as is.
func base_id(item_id: String) -> String:
	var at := item_id.find(ITEM_SEP)
	if at < 0:
		at = item_id.find(MARK_SEP)
	return item_id if at < 0 else item_id.substr(0, at)


## The shape of an item ("isolated" for a plain letter).
func form_of(item_id: String) -> String:
	var at := item_id.find(ITEM_SEP)
	return FORM_ISOLATED if at < 0 else item_id.substr(at + 1)


func form_item(letter_id: String, form: String) -> String:
	return letter_id if form == FORM_ISOLATED else "%s%s%s" % [letter_id, ITEM_SEP, form]


## True when the letter joins the letter after it (all but ا د ذ ر ز و).
func is_connector(letter_id: String) -> bool:
	return not NON_CONNECTORS.has(base_id(letter_id))


## The shapes a letter really has: a non-joining letter has no separate
## start or middle shape (they look like the plain letter or its end).
func real_forms(letter_id: String) -> Array[String]:
	if is_connector(letter_id):
		return [FORM_INITIAL, FORM_MEDIAL, FORM_FINAL]
	return [FORM_FINAL]


## Letters written together, as one joined group (logical order = reading
## order, right to left on screen). The font joins what may join; after
## ا د ذ ر ز و the next letter starts again on its own.
func joined_text(letter_ids: Array) -> String:
	var out := ""
	for id in letter_ids:
		out += str(get_letter(base_id(str(id))).get("letter", ""))
	return out


## Which shape each letter takes inside a joined group.
func forms_in_word(letter_ids: Array) -> Array[String]:
	var out: Array[String] = []
	for i in letter_ids.size():
		var joins_before := i > 0 and is_connector(str(letter_ids[i - 1]))
		var joins_after := i < letter_ids.size() - 1 and is_connector(str(letter_ids[i]))
		if joins_before and joins_after:
			out.append(FORM_MEDIAL)
		elif joins_before:
			out.append(FORM_FINAL)
		elif joins_after:
			out.append(FORM_INITIAL)
		else:
			out.append(FORM_ISOLATED)
	return out


func _form_item(item_id: String) -> Dictionary:
	if _form_cache.has(item_id):
		return _form_cache[item_id]
	var base := base_id(item_id)
	var form := form_of(item_id)
	if not _letter_by_id.has(base) or not (real_forms(base).has(form) or base == str(HAMZA["id"]) and HAMZA_FORMS.has(form)):
		return {}
	var entry := get_letter_in_form(base, form)
	entry["id"] = item_id
	entry["base"] = base
	_form_cache[item_id] = entry
	return entry


func get_missing_audio_ids() -> Array[String]:
	var missing: Array[String] = []
	for entry in LETTERS:
		if not has_letter_audio(entry["id"]):
			missing.append(entry["id"])
	return missing


# =============================================================================
# Public API: progress (what is open, stars)
# =============================================================================

## Highest stage the child may open (1..STAGE_COUNT).
func get_unlocked_stage() -> int:
	if is_all_unlocked():
		return STAGE_COUNT
	return clampi(int(_get_progress().get("stage_unlocked", 1)), 1, STAGE_COUNT)


## The stage the child has reached by playing (ignores the parent unlock).
func get_reached_stage() -> int:
	return clampi(int(_get_progress().get("stage_unlocked", 1)), 1, STAGE_COUNT)


func is_stage_unlocked(stage: int) -> bool:
	return stage >= 1 and stage <= get_unlocked_stage()


## The first open level of a stage without a star.
func default_level_for(stage: int) -> int:
	var open := get_unlocked_level_in(stage)
	for lv in range(1, open + 1):
		if get_stage_level_stars(stage, lv) == 0:
			return lv
	return maxi(1, open)


## Highest level the child may start inside a stage (0 when the stage is locked).
func get_unlocked_level_in(stage: int) -> int:
	if not is_stage_unlocked(stage):
		return 0
	if is_all_unlocked():
		return LEVEL_COUNT
	var stage_data: Dictionary = _get_stage_data(stage)
	return clampi(int(stage_data.get("unlocked", 1)), 1, LEVEL_COUNT)


func is_level_unlocked(stage: int, level: int) -> bool:
	return level >= 1 and level <= get_unlocked_level_in(stage)


## Stars earned on a level (0 = not finished yet).
func get_stage_level_stars(stage: int, level: int) -> int:
	var stars: Dictionary = _get_stage_data(stage).get("stars", {})
	return int(stars.get(str(level), 0))


## Stars of all 5 levels of a stage (0..15).
func get_stage_stars(stage: int) -> int:
	var total := 0
	for level in range(1, LEVEL_COUNT + 1):
		total += get_stage_level_stars(stage, level)
	return total


func is_stage_complete(stage: int) -> bool:
	return get_stage_level_stars(stage, LEVEL_COUNT) > 0


## Kept for the old Play screen: unlocked level of the current stage.
func get_unlocked_level() -> int:
	return maxi(1, get_unlocked_level_in(GameManager.current_listen_stage))


## Kept for the old Play screen: stars of a level in the current stage.
func get_level_stars(level: int) -> int:
	return get_stage_level_stars(GameManager.current_listen_stage, level)


## Parents can open every stage from Settings (after a small sum).
func is_all_unlocked() -> bool:
	return bool(_get_progress().get("all_unlocked", false))


func set_all_unlocked(enabled: bool) -> void:
	var progress: Dictionary = _get_progress().duplicate(true)
	progress["all_unlocked"] = enabled
	SaveManager.set_setting(PROGRESS_KEY, progress)
	SaveManager.save_now()


## Right and wrong counts per letter across all play (garden, grown-ups' report).
func get_letter_stats() -> Dictionary:
	var stats: Variant = _get_progress().get("letter_stats", {})
	return stats if stats is Dictionary else {}


## Adds right/wrong counts from a mini-game ({"02_ba": {"right": n, "wrong": n}})
## to the saved letter stats, so the garden and the grown-ups' report count them.
func record_letter_results(results: Dictionary) -> void:
	if results.is_empty():
		return
	var progress: Dictionary = _get_progress().duplicate(true)
	var stats: Dictionary = progress.get("letter_stats", {}) if progress.get("letter_stats", {}) is Dictionary else {}
	for letter_id in results.keys():
		var run_entry: Variant = results[letter_id]
		if not (run_entry is Dictionary) or not _letter_by_id.has(str(letter_id)):
			continue
		var saved: Dictionary = stats.get(letter_id, {}) if stats.get(letter_id, {}) is Dictionary else {}
		saved["right"] = int(saved.get("right", 0)) + int((run_entry as Dictionary).get("right", 0))
		saved["wrong"] = int(saved.get("wrong", 0)) + int((run_entry as Dictionary).get("wrong", 0))
		stats[str(letter_id)] = saved
	progress["letter_stats"] = stats
	SaveManager.set_setting(PROGRESS_KEY, progress)
	SaveManager.save_now()


## Letters of the stages the child has reached (at least stage 1), for the
## mini-games. Stages 5 and 6 add no new letters.
func get_reached_letter_ids() -> Array[String]:
	var result: Array[String] = []
	var last: int = clampi(get_reached_stage(), 1, 4)
	if is_all_unlocked():
		last = 4
	for stage in range(1, last + 1):
		for letter_id in get_stage_info(stage).get("letters", []):
			if not result.has(str(letter_id)):
				result.append(str(letter_id))
	return result




## Plays one letter's sound; returns false when the file is missing.
func play_letter_sound(letter_id: String, now: bool = false) -> bool:
	letter_id = sound_id(letter_id)
	if not has_letter_audio(letter_id):
		return false
	speech.letter(letter_id, now)              # (it waits until whoever speaks has ended; now: a finger touched it only to hear it)
	return true


## True while a letter's recording is heard (or waits for its turn).
func is_letter_playing() -> bool:
	return _voice_player != null and _voice_player.playing or speech != null and speech.letter_waits()


## Silence at once; a letter that was still waiting is forgotten too.
func hush_letter() -> void:
	speech.drop_letters()
	_stop_voice()


## Seconds until all that is said now, and all that waits, is over (plus a short breath), 0 when it is quiet.
func doel_voice_left() -> float:
	var left: float = speech.seconds_left()
	return left + 0.2 if left > 0.05 else 0.0


# =============================================================================
# Public API: during a run
# =============================================================================

## All 28 letters in alphabet order (for the letter garden).
func get_all_letters() -> Array[Dictionary]:
	return LETTERS


## Plays one letter's sound (the letter garden).
func play_letter(letter_id: String) -> void:
	_play_letter(letter_id)


## Plays the current gate's letter again (the HUD speaker button).
func replay_current_letter() -> void:
	if _current_question.is_empty():
		return
	_play_letter(str(_current_question.get("correct_id", "")))


## Moves the runner to a lane (the HUD letter cards).
func request_lane(lane: int) -> void:
	if not _active or not GameManager.is_playing():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("move_to_lane"):
		player.call("move_to_lane", lane)


## Called by the gate spawner when it builds a gate row. The spawner stores the
## result on the row as meta "listen_question".
## Shape: {"row_id", "letters": [3 dicts], "correct_lane", "correct_id"}.
## In 2-lane levels one of the three entries is a flower: {"flower": true, "letter": ""}.
func create_row_question() -> Dictionary:
	if _pool.is_empty():
		_build_pool(GameManager.current_listen_stage, GameManager.current_listen_level)

	var row_id: int = _next_row_id
	_next_row_id += 1
	var config: Dictionary = get_level_config_for(_stage, _level)
	var lanes: int = clampi(int(config.get("lanes", 3)), 2, GameManager.LANE_COUNT)

	var correct_id: String = _take_review_letter(row_id)
	if correct_id.is_empty():
		correct_id = _pick_correct_id(config)

	var choice_ids: Array[String] = [correct_id]
	var similar_chance: float = float(config.get("similar_chance", 0.0))
	if by_eye():                             # (as long as it, and near to it: no single letter gives the right one away)
		choice_ids.append_array(MkToolsScript.beside(correct_id, lanes - 1, mission_run.get("eye_pool", _pool)))
	elif randf() < similar_chance:
		var similar: Array[String] = _get_similar_ids(correct_id, config)
		similar.shuffle()
		for candidate in similar:
			if choice_ids.size() >= 2:
				break
			if _can_add_choice(candidate, choice_ids):
				choice_ids.append(candidate)

	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for candidate in others:
		if choice_ids.size() >= lanes:
			break
		if _can_add_choice(candidate, choice_ids):
			choice_ids.append(candidate)
	# Tiny pools: fill from all letters so a row never has an empty lane.
	for entry in LETTERS:
		if choice_ids.size() >= lanes:
			break
		if _can_add_choice(entry["id"], choice_ids):
			choice_ids.append(entry["id"])

	var row_form: String = _pick_row_form(config) if is_forms_stage(_stage) else ""
	var letters: Array = []
	for letter_id in choice_ids:
		if row_form.is_empty():
			letters.append(get_letter(letter_id))
		else:
			letters.append(get_letter_in_form(letter_id, row_form))
	while letters.size() < GameManager.LANE_COUNT:
		letters.append({"id": "", "letter": "", "bangla": "", "flower": true})
	letters.shuffle()
	# Keep a flower on a side lane so the two letters sit next to each other.
	if letters.size() == 3 and bool((letters[1] as Dictionary).get("flower", false)):
		var side := 0 if randf() < 0.5 else 2
		var tmp = letters[side]
		letters[side] = letters[1]
		letters[1] = tmp

	var correct_lane := 1
	for lane in letters.size():
		if str((letters[lane] as Dictionary).get("id", "")) == correct_id:
			correct_lane = lane
			break

	return {
		"row_id": row_id,
		"letters": letters,
		"correct_lane": correct_lane,
		"correct_id": correct_id,
		"form": row_form,
	}


# =============================================================================
# Game flow
# =============================================================================

func _on_game_started() -> void:
	stop_jingle()
	_stop_voice()
	_reset_runtime()
	if not GameManager.is_listen_mode():
		_active = false
		run_weather = "sun"
		return
	_active = true
	# Weather for this run (chosen before the first chunks are built, so the
	# bumps on the path match it: hay in sun, puddles in rain, branches in a storm).
	run_weather = "sun" if mission_run.get("bird", false) else WeatherChoiceScript.pick_for_run()   # (a bird flies in a clear sky)
	_tutorial = not bool(SaveManager.get_setting(TUTORIAL_KEY, false)) and FamilyPlayScript.mode == FamilyPlayScript.SOLO
	_tutorial_right = 0
	_build_pool(GameManager.current_listen_stage, GameManager.current_listen_level)
	progress_changed.emit(_correct_count, get_correct_needed())


func _on_game_over() -> void:
	_active = false
	last_run_results = _letter_results.duplicate(true)
	_stop_voice()


func _reset_runtime() -> void:
	_focus.clear()
	_earlier.clear()
	_pool.clear()
	_recent.clear()
	_review_due.clear()
	_letter_results.clear()
	_correct_count = 0
	_mistakes = 0
	_streak = 0
	_resolved_rows.clear()
	_next_row_id = 1
	_current_row = null
	_current_question = {}
	_announced_at_ms = -1
	_replayed = false
	_hold_announce_until_ms = 0


func _process(_delta: float) -> void:
	if not _active or not GameManager.is_listen_mode() or not GameManager.is_playing():
		return
	# The level's intro card holds the run paused: no letter call over it.
	if get_tree().paused:
		return

	# A row of a scene that is being swapped out (home, next level) has left
	# the tree but is not freed yet: drop it, or reading its position errors
	# and resolving it plays sounds on nodes that are gone too.
	if _current_row != null and is_instance_valid(_current_row) and not _current_row.is_inside_tree():
		_current_row = null
	if _current_row == null or not is_instance_valid(_current_row):
		_current_row = _find_next_row()
		_current_question = {}
		_announced_at_ms = -1
		_replayed = false
		if _current_row == null:
			return

	var row_z: float = _current_row.global_position.z
	var speed: float = maxf(GameManager.current_speed, 0.1)
	var seconds_left: float = -row_z / speed

	if _announced_at_ms < 0 and seconds_left <= get_announce_seconds() \
			and Time.get_ticks_msec() >= _hold_announce_until_ms \
			and (not VoiceLinesScript.is_playing() or seconds_left <= REPLAY_MIN_SECONDS_LEFT + 1.5):
		VoiceLinesScript.stop()                  # (Doel has ended, or the gate is too near to wait for her)
		_announce_current_row()

	if _announced_at_ms >= 0 and not _replayed:
		var since_announce: float = float(Time.get_ticks_msec() - _announced_at_ms) / 1000.0
		if since_announce >= REPLAY_AFTER_SECONDS and seconds_left >= REPLAY_MIN_SECONDS_LEFT and not VoiceLinesScript.is_playing():
			_replayed = true
			if prompt_voice_enabled and not by_eye():
				replay_current_letter()

	if row_z >= RESOLVE_Z:
		# Right lane: resolve now. Not yet: wait a short moment, a child who
		# moves just a little late still gets it right.
		var late_by: float = (row_z - RESOLVE_Z) / speed
		if _get_player_lane() == int(_current_row.get_meta("listen_question", {}).get("correct_lane", 1)) \
				or late_by >= maxf(LATE_GRACE_SECONDS, AgePresetScript.lane_grace()):
			_resolve_current_row()


func _find_next_row() -> Node3D:
	var best: Node3D = null
	var best_z: float = -INF
	for node in get_tree().get_nodes_in_group("listen_gate_rows"):
		if not (node is Node3D) or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var row := node as Node3D
		if _resolved_rows.has(row.get_instance_id()):
			continue
		var z: float = row.global_position.z
		if z >= RESOLVE_Z:
			continue
		if z > best_z:
			best_z = z
			best = row
	return best


func _announce_current_row() -> void:
	_announced_at_ms = Time.get_ticks_msec()
	_current_question = _current_row.get_meta("listen_question", {})
	if _current_question.is_empty():
		return
	var correct_id: String = str(_current_question.get("correct_id", ""))
	var payload := _current_question.duplicate()
	payload["has_audio"] = has_letter_audio(correct_id)
	payload["correct_letter"] = _question_correct_entry(_current_question)
	payload["level"] = _level
	payload["stage"] = _stage
	payload["eye"] = by_eye()
	question_changed.emit(payload)
	if prompt_voice_enabled and not by_eye():
		_play_letter(correct_id)


func _resolve_current_row() -> void:
	var row := _current_row
	_resolved_rows[row.get_instance_id()] = true
	_current_row = null

	var question: Dictionary = row.get_meta("listen_question", {})
	_current_question = {}
	_announced_at_ms = -1
	_replayed = false
	if question.is_empty():
		question_changed.emit({})
		return

	var correct_id: String = str(question.get("correct_id", ""))
	var correct_lane: int = int(question.get("correct_lane", 1))
	var chosen_lane: int = _get_player_lane()
	var is_correct: bool = chosen_lane == correct_lane

	if row.has_method("show_result"):
		row.call("show_result", correct_lane, chosen_lane)

	_count_letter_result(correct_id, is_correct)
	if record_letter_stats:
		var chosen_id := ""
		var row_letters: Array = question.get("letters", [])
		if chosen_lane >= 0 and chosen_lane < row_letters.size():
			chosen_id = str((row_letters[chosen_lane] as Dictionary).get("id", ""))
		MasteryScript.record(correct_id, MasteryScript.SKILL_AUDIO, is_correct, false, chosen_id, true, "run")
	if is_correct:
		_correct_count += 1
		_streak += 1
		if _streak >= STREAK_FOR_LESS_HELP:
			_streak = 0
			_change_listen_help(-LISTEN_HELP_EASE)
		if _tutorial:
			_tutorial_right += 1
			if _tutorial_right >= TUTORIAL_RIGHT_NEEDED:
				_tutorial = false
				SaveManager.set_setting(TUTORIAL_KEY, true)
		GameManager.reward_right_answer()
		if by_eye():
			_play_letter(correct_id)             # (now its names are heard)
		AudioManager.play_coin_sound()
	else:
		_mistakes += 1
		_streak = 0
		_change_listen_help(LISTEN_HELP_STEP)
		_hold_announce_until_ms = Time.get_ticks_msec() + AFTER_MISS_QUIET_MS
		_schedule_review(correct_id)
		# Let the child hear the right letter once more while its gate glows.
		_play_letter(correct_id)
		wrong_answer_letter.emit(_question_correct_entry(question))

	answer_result.emit(is_correct, chosen_lane, correct_lane)
	progress_changed.emit(_correct_count, get_correct_needed())
	question_changed.emit({})

	if _correct_count >= get_correct_needed():
		_active = false
		_complete_level_after_delay()


func _complete_level_after_delay() -> void:
	await get_tree().create_timer(1.1).timeout
	if not GameManager.is_listen_mode():
		return
	# Gentle stars: one slip still earns all three.
	var stars: int = 3
	if _mistakes > 3:
		stars = 1
	elif _mistakes > 1:
		stars = 2
	last_run_results = _letter_results.duplicate(true)
	if mission_run.is_empty():
		_save_level_result(_stage, _level, stars)
	else:
		mission_result = {"stars": stars, "mistakes": _mistakes, "correct": _correct_count,
			"results": _letter_results.duplicate(true)}
		record_letter_results(_letter_results)
	SaveManager.add_coins(GameManager.coins)
	SaveManager.save_now()
	GameManager.finish_listen_level()
	_play_jingle()
	level_completed.emit(_level, stars, _level >= LEVEL_COUNT)


func _get_player_lane() -> int:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var lane = player.get("current_lane")
		if lane != null:
			return int(lane)
	return 1


func _change_listen_help(step: float) -> void:
	_listen_help = clampf(_listen_help + step, 0.0, LISTEN_HELP_MAX)


# =============================================================================
# Question helpers
# =============================================================================

func _build_pool(stage: int, level: int) -> void:
	_stage = clampi(stage, 1, STAGE_COUNT)
	_level = clampi(level, 1, LEVEL_COUNT)
	_focus.clear()
	_earlier.clear()
	_pool.clear()
	_row_form_bag.clear()
	var config: Dictionary = get_level_config_for(_stage, _level)
	if is_forms_stage(_stage):
		var last_stage: int = clampi(int(config.get("letter_stages", 4)), 1, 4)
		var connectors_only: bool = bool(config.get("connectors_only", false))
		for letter_stage in range(1, last_stage + 1):
			for letter_id in get_stage_info(letter_stage).get("letters", []):
				var id_text := str(letter_id)
				if connectors_only and NON_CONNECTORS.has(id_text):
					continue
				if not _focus.has(id_text):
					_focus.append(id_text)
		_pool.append_array(_focus)
		return
	if not mission_run.is_empty():
		for letter_id in mission_run.get("focus", []):
			if not _focus.has(str(letter_id)):
				_focus.append(str(letter_id))
		for letter_id in mission_run.get("earlier", []):
			if not _focus.has(str(letter_id)) and not _earlier.has(str(letter_id)):
				_earlier.append(str(letter_id))
		_pool.append_array(_focus)
		_pool.append_array(_earlier)
		return
	var stage_letters: Array = get_stage_info(_stage).get("letters", [])
	var count: int = clampi(int(config.get("letter_count", stage_letters.size())), 1, stage_letters.size())

	if bool(config.get("all_letters", false)):
		for entry in LETTERS:
			_focus.append(str(entry["id"]))
	else:
		for i in count:
			_focus.append(str(stage_letters[i]))

	if bool(config.get("with_earlier", false)):
		for earlier_stage in range(1, _stage):
			for letter_id in get_stage_info(earlier_stage).get("letters", []):
				var id_text := str(letter_id)
				if not _focus.has(id_text) and not _earlier.has(id_text):
					_earlier.append(id_text)

	_pool.append_array(_focus)
	_pool.append_array(_earlier)


## A missed letter whose turn has come (or "" when none is due).
func _take_review_letter(row_id: int) -> String:
	for i in _review_due.size():
		var entry: Dictionary = _review_due[i]
		if int(entry.get("due", 0)) <= row_id:
			_review_due.remove_at(i)
			var letter_id: String = str(entry.get("id", ""))
			if _pool.has(letter_id):
				_remember_recent(letter_id, _pool.size())
				return letter_id
			return ""
	return ""


func _schedule_review(letter_id: String) -> void:
	if letter_id.is_empty():
		return
	# A new miss starts the spacing again for that letter.
	for i in range(_review_due.size() - 1, -1, -1):
		if str(_review_due[i].get("id", "")) == letter_id:
			_review_due.remove_at(i)
	for offset in REVIEW_OFFSETS:
		_review_due.append({"id": letter_id, "due": _next_row_id + offset})
	_review_due.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("due", 0)) < int(b.get("due", 0))
	)


func _pick_correct_id(config: Dictionary) -> String:
	var source: Array[String] = _focus
	# Festival run: about a third of the right answers come from earlier
	# stages, letters the child often missed first.
	if bool(config.get("review_earlier", false)) and not _earlier.is_empty() and randf() < 0.35:
		source = _weighted_earlier_choices()

	# Prefer letters with recorded audio when only some are recorded, so a
	# half-finished audio folder still plays as a listening game.
	var with_audio: Array[String] = []
	for letter_id in source:
		if has_letter_audio(letter_id):
			with_audio.append(letter_id)
	if with_audio.size() >= mini(3, source.size()) and not with_audio.is_empty():
		source = with_audio

	var candidates: Array[String] = []
	for letter_id in source:
		if not _recent.has(letter_id):
			candidates.append(letter_id)
	if candidates.is_empty():
		candidates = source.duplicate()
	var picked: String = candidates[randi() % candidates.size()]
	_remember_recent(picked, _focus.size())
	return picked


## Earlier-stage letters, the ones missed before listed more than once.
func _weighted_earlier_choices() -> Array[String]:
	var stats: Dictionary = get_letter_stats()
	var result: Array[String] = []
	for letter_id in _earlier:
		result.append(letter_id)
		var entry: Variant = stats.get(letter_id, {})
		if entry is Dictionary and int((entry as Dictionary).get("wrong", 0)) * 3 > int((entry as Dictionary).get("right", 0)):
			result.append(letter_id)
			result.append(letter_id)
	return result


func _remember_recent(letter_id: String, source_size: int) -> void:
	_recent.append(letter_id)
	while _recent.size() > clampi(source_size - 1, 0, 2):
		_recent.pop_front()


func _get_similar_ids(letter_id: String, config: Dictionary) -> Array[String]:
	var groups: Array = []
	if bool(config.get("look_alike", false)):
		groups = LOOK_ALIKE_GROUPS
	elif bool(config.get("sound_alike", false)):
		groups = SOUND_ALIKE_GROUPS
	else:
		groups = LOOK_ALIKE_GROUPS + SOUND_ALIKE_GROUPS
	var result: Array[String] = []
	for group in groups:
		if not (letter_id in group):
			continue
		for other in group:
			var other_id := str(other)
			if other_id != letter_id and _pool.has(other_id) and not result.has(other_id):
				result.append(other_id)
	return result


func _can_add_choice(candidate: String, chosen: Array[String]) -> bool:
	if candidate.is_empty() or chosen.has(candidate):
		return false
	# Without audio the HUD shows the Bangla name, so never put two letters
	# with the same name in one row.
	var name_a: String = _bangla_key(candidate)
	for existing in chosen:
		if _bangla_key(existing) == name_a:
			return false
	return true


func _bangla_key(letter_id: String) -> String:
	return str(get_letter(letter_id).get("bangla", letter_id))


## Forms stage: the shape every gate of the next row shows. Mixed levels go
## through start, middle and end in a shuffled cycle so each comes up often.
func _pick_row_form(config: Dictionary) -> String:
	var form: String = str(config.get("form", FORM_INITIAL))
	if form != "mixed" and form != "any":
		return form
	if _row_form_bag.is_empty():
		_row_form_bag = [FORM_INITIAL, FORM_MEDIAL, FORM_FINAL]
		if form == "any":
			_row_form_bag.append(FORM_ISOLATED)
		_row_form_bag.shuffle()
	return _row_form_bag.pop_back()


## The right answer's entry as the gate shows it (with its shape on the
## forms stage), falling back to the plain letter.
func _question_correct_entry(question: Dictionary) -> Dictionary:
	var letters: Array = question.get("letters", [])
	var lane: int = int(question.get("correct_lane", -1))
	if lane >= 0 and lane < letters.size() and letters[lane] is Dictionary:
		var entry: Dictionary = letters[lane]
		if str(entry.get("id", "")) == str(question.get("correct_id", "")):
			return entry
	return get_letter(str(question.get("correct_id", "")))


# =============================================================================
# Audio
# =============================================================================

func _get_letter_stream(letter_id: String) -> AudioStream:
	letter_id = sound_id(letter_id)
	if letter_id.is_empty():
		return null
	if _audio_cache.has(letter_id):
		return _audio_cache[letter_id]
	var own := StageBookScript.of_item(letter_id)
	if own:
		_audio_cache[letter_id] = own.sound(letter_id)
		return _audio_cache[letter_id]
	if MurakkabScript.is_item(letter_id):       # (its letters' names, one after the other)
		_audio_cache[letter_id] = MurakkabScript.sound(letter_id)
		return _audio_cache[letter_id]
	var stream: AudioStream = null
	var qaida_key := QaidaBookScript.audio_key(letter_id) if letter_id != HAMZA["id"] else HAMZA_KEY
	if not qaida_key.is_empty():
		# A teacher recording: for children only once signed off.
		var path := QaidaBookScript.audio_path(qaida_key)
		if not path.is_empty() and (QaidaBookScript.is_ready(qaida_key) or QaidaBookScript.preview_enabled()):
			stream = load(path) as AudioStream
		_audio_cache[letter_id] = stream
		return stream
	for ext in AUDIO_EXTENSIONS:
		var path := "%s%s.%s" % [AUDIO_DIR, letter_id, ext]
		if ResourceLoader.exists(path):
			stream = load(path) as AudioStream
			if stream:
				break
	_audio_cache[letter_id] = stream
	return stream


func _play_letter(letter_id: String) -> void:
	var stream := _get_letter_stream(letter_id)
	if stream == null:
		return
	_duck_music(true)
	AudioManager.set_voice_duck(true)
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.play()


func _stop_voice() -> void:
	if _voice_player:
		_voice_player.stop()
	_duck_music(false)
	AudioManager.set_voice_duck(false)


func _on_voice_finished() -> void:
	_duck_music(false)
	AudioManager.set_voice_duck(false)


func _play_jingle() -> void:
	AudioManager.duck_for_level_complete()
	if not AudioManager.is_sfx_enabled():
		return
	var stream: AudioStream = AudioManager.sfx_level_complete
	if stream == null:
		return
	_jingle_player.volume_db = 0.0
	_jingle_player.stream = stream
	_jingle_player.play()


## Stops the level-complete sound with a short fade. Called when the child
## picks next level, play again or menu, and whenever a new run starts.
func stop_jingle(fade_seconds: float = 0.25) -> void:
	if _jingle_player == null or not _jingle_player.playing:
		return
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_jingle_player, "volume_db", -40.0, fade_seconds)
	tween.tween_callback(_jingle_player.stop)


func _duck_music(enable: bool) -> void:
	var music_player := AudioManager.get("_music_player") as AudioStreamPlayer
	if music_player == null:
		return
	if enable and not _music_duck_active:
		_music_db_before_duck = music_player.volume_db
		music_player.volume_db = _music_db_before_duck - MUSIC_DUCK_DB
		_music_duck_active = true
	elif not enable and _music_duck_active:
		music_player.volume_db = _music_db_before_duck
		_music_duck_active = false


# =============================================================================
# Progress (saved in SaveManager settings)
# Shape: {"stage_unlocked": n, "all_unlocked": bool,
#         "stages": {"1": {"unlocked": n, "stars": {"1": 3, ...}}, ...},
#         "letter_stats": {"02_ba": {"right": n, "wrong": n}, ...}}
# =============================================================================

func _get_progress() -> Dictionary:
	var value: Variant = SaveManager.get_setting(PROGRESS_KEY, {})
	if value is Dictionary:
		return value
	return {}


func _get_stage_data(stage: int) -> Dictionary:
	var stages: Variant = _get_progress().get("stages", {})
	if stages is Dictionary:
		var data: Variant = (stages as Dictionary).get(str(stage), {})
		if data is Dictionary:
			return data
	return {}


func _count_letter_result(letter_id: String, is_correct: bool) -> void:
	if letter_id.is_empty() or not record_letter_stats:
		return
	var entry: Dictionary = _letter_results.get(letter_id, {"right": 0, "wrong": 0})
	var key := "right" if is_correct else "wrong"
	entry[key] = int(entry.get(key, 0)) + 1
	_letter_results[letter_id] = entry


func _save_level_result(stage: int, level: int, stars: int) -> void:
	var progress: Dictionary = _get_progress().duplicate(true)
	var stages: Dictionary = progress.get("stages", {}) if progress.get("stages", {}) is Dictionary else {}
	var key := str(stage)
	var stage_data: Dictionary = stages.get(key, {}) if stages.get(key, {}) is Dictionary else {}
	var all_stars: Dictionary = stage_data.get("stars", {}) if stage_data.get("stars", {}) is Dictionary else {}
	all_stars[str(level)] = maxi(int(all_stars.get(str(level), 0)), stars)
	stage_data["stars"] = all_stars
	stage_data["unlocked"] = clampi(maxi(int(stage_data.get("unlocked", 1)), level + 1), 1, LEVEL_COUNT)
	stages[key] = stage_data
	progress["stages"] = stages
	var stage_unlocked: int = int(progress.get("stage_unlocked", 1))
	if level >= LEVEL_COUNT:
		stage_unlocked = maxi(stage_unlocked, stage + 1)
	progress["stage_unlocked"] = clampi(stage_unlocked, 1, STAGE_COUNT)

	var stats: Dictionary = progress.get("letter_stats", {}) if progress.get("letter_stats", {}) is Dictionary else {}
	for letter_id in _letter_results.keys():
		var run_entry: Dictionary = _letter_results[letter_id]
		var saved: Dictionary = stats.get(letter_id, {}) if stats.get(letter_id, {}) is Dictionary else {}
		saved["right"] = int(saved.get("right", 0)) + int(run_entry.get("right", 0))
		saved["wrong"] = int(saved.get("wrong", 0)) + int(run_entry.get("wrong", 0))
		stats[letter_id] = saved
	progress["letter_stats"] = stats
	_letter_results.clear()

	SaveManager.set_setting(PROGRESS_KEY, progress)


## Moves progress from the old single 5-level stage into the new stages, once.
## Old level 1 taught ا ب م ل, level 2 finished stage 1's letters, level 3
## stage 2's, level 4 stage 3's and level 5 stage 4's.
func _migrate_old_progress() -> void:
	var current: Variant = SaveManager.get_setting(PROGRESS_KEY, null)
	if current is Dictionary:
		return
	var progress := {"stage_unlocked": 1, "all_unlocked": false, "stages": {}, "letter_stats": {}}
	var old: Variant = SaveManager.get_setting(OLD_PROGRESS_KEY, null)
	if old is Dictionary:
		var old_stars: Dictionary = (old as Dictionary).get("stars", {}) if (old as Dictionary).get("stars", {}) is Dictionary else {}
		var finished := 0
		for old_level in range(1, LEVEL_COUNT + 1):
			if int(old_stars.get(str(old_level), 0)) > 0:
				finished = old_level
		var stages: Dictionary = {}
		if finished >= 1:
			var first_star: int = clampi(int(old_stars.get("1", 1)), 1, 3)
			stages["1"] = {"unlocked": 2, "stars": {"1": first_star}}
		# Old level n (2..5) finished => new stage n-1 finished.
		for old_level in range(2, finished + 1):
			var star: int = clampi(int(old_stars.get(str(old_level), 1)), 1, 3)
			var stage_stars := {}
			for level in range(1, LEVEL_COUNT + 1):
				stage_stars[str(level)] = star
			stages[str(old_level - 1)] = {"unlocked": LEVEL_COUNT, "stars": stage_stars}
		progress["stages"] = stages
		progress["stage_unlocked"] = clampi(maxi(1, finished), 1, STAGE_COUNT)
		progress["migrated_from_old"] = finished
	SaveManager.set_setting(PROGRESS_KEY, progress)


## Stage 6 came after stage 5 shipped: earlier saves stopped "stage_unlocked"
## at 5 even when stage 5 was finished. Opens the stage after every finished one.
func _open_stages_after_finished_ones() -> void:
	var progress: Dictionary = _get_progress().duplicate(true)
	var unlocked: int = int(progress.get("stage_unlocked", 1))
	var target: int = unlocked
	for stage in range(1, STAGE_COUNT):
		if is_stage_complete(stage):
			target = maxi(target, stage + 1)
	target = clampi(target, 1, STAGE_COUNT)
	if target != unlocked:
		progress["stage_unlocked"] = target
		SaveManager.set_setting(PROGRESS_KEY, progress)
