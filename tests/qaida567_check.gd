extends "res://tests/qaida_check.gd"
## Worlds 5-7 (Noorani Qaida lessons 5-7) checks.
##   godot --headless --rendering-method gl_compatibility --path . res://tests/qaida567_check.tscn
## With a window (xvfb-run) and W2_SHOTS=<folder> it saves pictures.
## Q567_PARTS picks parts: book, rendering, sound, journey, activities,
## qaida (default: all).
##
##   book       lesson 5's 14 rows are lesson 4's pairs reversed, every
##              letter once, printed as the book prints them; lesson 6's 54
##              words in 11 rows; lesson 7's 33 cells; the spelling (হিজ্জে)
##              and spelling pieces read off the printed word; the manifest.
##   rendering  every new cell and word shapes with no missing glyph; the
##              tanween and standing marks are real glyphs and look different.
##   sound      never a letter recording; release builds keep Worlds 5-7 and
##              My Qaida lessons 5-7 shut until the teacher signs off.
##   journey    Worlds 5-7 open in order after World 4; every mission item is
##              real; each World teaches all its items; village story,
##              mastery, revision and partners are their own.
##   activities every game of Worlds 5-7 played by a bot with real pools.
##   qaida      My Qaida lessons 5-7: rows, cells, a lesson 7 cell plays its
##              three marks, the book's note.
##   screens    (asked for by name) the World 5-7 maps and mission intros.

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")

const W567_RUNS := [
	["factory", "w5", ["02_ba^fathatan", "02_ba^kasratan", "02_ba^dammatan", "24_mim^fathatan", "24_mim^kasratan", "03_ta^fathatan"]],
	["compare", "w5", ["10_ra^fathatan", "10_ra^kasratan", "10_ra^dammatan", "08_dal^fathatan", "08_dal^kasratan", "08_dal^dammatan"]],
	["pair", "w5", ["02_ba^fathatan", "02_ba^fatha", "24_mim^kasratan", "24_mim^kasra", "26_waw^dammatan", "26_waw^damma"]],
	["missingh", "w5", ["12_sin^fathatan", "12_sin^kasratan", "12_sin^dammatan", "14_sad^fathatan", "14_sad^kasratan", "01_alif^dammatan"]],
	["road", "w5", ["01_alif^fathatan", "01_alif^kasratan", "27_ha^fathatan", "18_ain^dammatan", "09_dhal^fathatan"]],
	["wrongmark", "w5", ["25_nun^fathatan", "25_nun^kasratan", "25_nun^dammatan", "23_lam^fathatan", "23_lam^kasratan"]],
	["selfread", "w5", ["03_ta^fathatan", "08_dal^fathatan", "21_qaf^dammatan"]],
	["balloon", "w5", ["15_dad^fathatan", "28_ya^kasratan", "13_shin^dammatan", "05_jim^fathatan"]],
	["door", "w6", ["wd_01", "wd_02", "wd_03", "wd_04", "wd_05"]],
	["path", "w6", ["wd_06", "wd_07", "wd_08", "wd_09", "wd_10"]],
	["mqtrain", "w6", ["wd_02", "wd_03", "wd_04", "wd_05"]],
	["stars", "w6", ["wd_11", "wd_12", "wd_14", "wd_15"]],
	["mqseparate", "w6", ["wd_16", "wd_17", "wd_19"]],
	["road", "w6", ["wd_26", "wd_27", "wd_28", "wd_29", "wd_30"]],
	["selfread", "w6", ["wd_21", "wd_25", "wd_36"]],
	["fishing", "w6", ["wd_31", "wd_32", "wd_34", "wd_35"]],
	["factory", "w7", ["02_ba^khari_fatha", "02_ba^khari_kasra", "02_ba^ulta_pesh", "28_ya^khari_fatha", "28_ya^khari_kasra"]],
	["compare", "w7", ["10_ra^khari_fatha", "10_ra^khari_kasra", "10_ra^ulta_pesh", "24_mim^khari_fatha", "24_mim^ulta_pesh"]],
	["pair", "w7", ["02_ba^khari_fatha", "02_ba^fatha", "23_lam^khari_kasra", "23_lam^kasra", "26_waw^ulta_pesh", "26_waw^damma"]],
	["missingh", "w7", ["25_nun^khari_fatha", "25_nun^khari_kasra", "25_nun^ulta_pesh", "27_ha^khari_fatha", "27_ha^ulta_pesh", "01_alif^khari_kasra"]],
	["wrongmark", "w7", ["18_ain^khari_fatha", "18_ain^khari_kasra", "18_ain^ulta_pesh", "19_ghain^khari_fatha"]],
	["selfread", "w7", ["01_alif^khari_fatha", "22_kaf^ulta_pesh", "17_zaa^khari_kasra"]],
]

var _cur_pool: Array = []
var _tag: String = ""


func _games() -> Array:
	return []


func _pool_for(_id: String) -> Array:
	return _cur_pool


func shot(name: String) -> void:
	await super.shot("%s_%s" % [_tag, name] if not _tag.is_empty() else name)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_shots = OS.get_environment("W2_SHOTS")
	if not _shots.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots)
	await get_tree().process_frame
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY, MyQaida.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	var parts := OS.get_environment("Q567_PARTS")
	if parts.is_empty():
		parts = "book,rendering,sound,journey,activities,qaida"
	if "book" in parts:
		_check_567_book()
	if "rendering" in parts:
		_check_567_rendering()
	if "sound" in parts:
		_check_567_sound()
	if "journey" in parts:
		_check_567_journey()
	if "activities" in parts:
		var only := OS.get_environment("W2_ONLY")
		QaidaBook.force_preview = 1
		for run: Array in W567_RUNS:
			if not only.is_empty() and not ("%s@%s" % [run[0], run[1]] in only.split(",")):
				continue
			_cur_pool = run[2]
			_tag = str(run[1])
			await _play_game(str(run[0]))
		_tag = ""
		QaidaBook.force_preview = -1
	if "qaida" in parts:
		await _check_567_qaida()
	if "screens" in parts:
		await _check_567_screens()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	QaidaBook.force_preview = -1
	print("qaida567_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


# =============================================================================
# The book's data
# =============================================================================

func _check_567_book() -> void:
	var l4: Array[String] = []
	for row: Array in QaidaBook.HARAKAT_ROWS:
		for id in row:
			l4.append(str(id))
	var l5: Array[String] = []
	for row: Array in QaidaBook.TANWEEN_ROWS:
		for id in row:
			l5.append(str(id))
	var reversed := l4.duplicate()
	reversed.reverse()
	_check("book: lesson 5 is lesson 4's letters in reverse (14 pairs, 28 letters)", l5 == reversed and l5.size() == 28)
	var l5_rows := QaidaBook.rows_of(5)
	var pages5: Array = []
	for row: Dictionary in l5_rows:
		pages5.append(int(row["page"]))
	_check("book: lesson 5 is 4 rows on page 8, 10 on page 9, 6 cells each", l5_rows.size() == 14 and pages5.count(8) == 4 and pages5.count(9) == 10 and (l5_rows[0]["cells"] as Array).size() == 6)
	var first := l5_rows[0]["cells"] as Array
	var last := l5_rows[13]["cells"] as Array
	_check("book: lesson 5 starts مًا مٍ مٌ and ends with hamza ءً ءٍ ءٌ",
		str(first[0]["text"]) == "مًا" and str(first[1]["text"]) == "مٍ" and str(first[2]["text"]) == "مٌ"
		and str(last[3]["text"]) == "ءً" and str(last[4]["text"]) == "ءٍ" and str(last[5]["text"]) == "ءٌ")
	_check("book: two zabars printed as on the page (ةً, دًى, ذًى, لًا, an alif elsewhere)",
		QaidaBook.harakat_text("03_ta", "fathatan") == "ةً" and QaidaBook.harakat_text("08_dal", "fathatan") == "دًى"
		and QaidaBook.harakat_text("09_dhal", "fathatan") == "ذًى" and QaidaBook.harakat_text("23_lam", "fathatan") == "لًا"
		and QaidaBook.harakat_text("02_ba", "fathatan") == "بًا")
	var words := QaidaBook.word_items()
	_check("book: lesson 6 has 54 words in 11 rows (30 on page 10, 24 on page 11)", words.size() == 54 and QaidaBook.WORDS.size() == 11
		and QaidaBook.word("wd_30")["page"] == 10 and QaidaBook.word("wd_31")["page"] == 11)
	_check("book: lesson 6 first and last words as printed", str(QaidaBook.word("wd_01")["text"]) == "اَبَدًا" and str(QaidaBook.word("wd_54")["text"]) == "هُدًى")
	var bare: Array[String] = []
	for id in words:
		for c: Dictionary in QaidaBook.clusters_of(str(QaidaBook.word(id)["text"])):
			if str(c["base"]).is_empty():
				bare.append("%s:%s" % [id, c["text"]])
	_check("book: every letter of every word is one of the 28 or a book sign", bare.is_empty(), str(bare))
	_check("book: spelling read off the word (اَبَدًا: আলিফ যবর, বা যবর, দাল দুই যবর)", QaidaBook.hijje_bn("اَبَدًا") == "আলিফ যবর, বা যবর, দাল দুই যবর", QaidaBook.hijje_bn("اَبَدًا"))
	_check("book: the alif after two zabars and the ى after tanween are not spelled", QaidaBook.hijje_bn("هُدًى") == "হা পেশ, দাল দুই যবর" or QaidaBook.hijje_bn("هُدًى").count(",") == 1, QaidaBook.hijje_bn("هُدًى"))
	var pieces_ok := true
	var buildable := 0
	for id in words:
		var parts := QaidaBook.syllables_of(str(QaidaBook.word(id)["text"]))
		if parts.is_empty():
			continue
		buildable += 1
		var joined := ""
		for p in parts:
			joined += str(ListenManager.get_letter(p).get("letter", ""))
		if joined != str(QaidaBook.word(id)["text"]):
			pieces_ok = false
	_check("book: a word's spelling pieces, put together, are the printed word", pieces_ok and buildable >= 35, "%d buildable" % buildable)
	_check("book: a word with a book sign or a page-only shape is read whole", QaidaBook.syllables_of("بَرَرَةٍ").is_empty() and QaidaBook.syllables_of("اَبَدًا").is_empty() and QaidaBook.syllables_of("اَنَا").is_empty())
	var cells7 := 0
	for row: Dictionary in QaidaBook.rows_of(7):
		cells7 += (row["cells"] as Array).size()
	_check("book: lesson 7 is 33 cells (pages 11-12), 28 game letters", cells7 == 33 and QaidaBook.khari_letters().size() == 28 and QaidaBook.khari_letters()[0] == "02_ba")
	var cell := (QaidaBook.rows_of(7)[0]["cells"] as Array)[0] as Dictionary
	_check("book: a lesson 7 cell carries all three standing marks and three recordings", str(cell["text"]) == "بٰٖٗ" and (cell["sounds"] as Array).size() == 3)
	var manifest := QaidaBook.recording_manifest()
	var keys := {}
	for row in manifest:
		keys[str(row["key"])] = true
	_check("book: manifest lists each recording once (104 + 84 tanween + 54 words + 87 standing)", manifest.size() == 329 and keys.size() == 329, str(manifest.size()))
	_check("book: the book's own notes for lessons 5-7", QaidaBook.BOOK_NOTES.size() == 3 and str(QaidaBook.BOOK_NOTES[6]).contains("ء ه ع ح غ خ ل ر"))


func _check_567_rendering() -> void:
	var texts: Array[String] = []
	for num in [5, 6, 7]:
		for row: Dictionary in QaidaBook.rows_of(num):
			for c: Dictionary in row["cells"]:
				texts.append(str(c["text"]))
	var tofu: Array[String] = []
	for text in texts:
		for g: Array in _glyphs(text):
			if int(g[0]) <= 0:
				tofu.append(text)
				break
	_check("rendering: every cell and word of lessons 5-7 shapes with no missing glyph", tofu.is_empty() and texts.size() == 84 + 54 + 33, "%d %s" % [texts.size(), tofu.slice(0, 5)])
	var marks_ok := true
	for mark in [QaidaBook.FATHATAN, QaidaBook.KASRATAN, QaidaBook.DAMMATAN, QaidaBook.KHARI_FATHA, QaidaBook.KHARI_KASRA, QaidaBook.ULTA_PESH]:
		if _glyphs("ب" + mark).size() <= _glyphs("ب").size():
			marks_ok = false
	_check("rendering: tanween and the standing marks are real glyphs", marks_ok)
	var looks := {}
	for t in ["بَ", "بًا", "بٰ", "بِ", "بٍ", "بٖ", "بُ", "بٌ", "بٗ"]:
		looks[str(_glyphs(t))] = true
	_check("rendering: all nine marks on ب look different", looks.size() == 9)


func _check_567_sound() -> void:
	var letter_paths: Array[String] = []
	for id in ["02_ba^fathatan", "02_ba^khari_fatha", "wd_01", "01_alif^dammatan"]:
		var stream: AudioStream = ListenManager.call("_get_letter_stream", id)
		if stream != null and stream.resource_path.contains("/letters/"):
			letter_paths.append(id)
	_check("sound: a tanween, a standing mark or a word never plays a letter recording", letter_paths.is_empty(), str(letter_paths))
	_check("sound: بَ, بًا and بٰ are three different sounds", ListenManager.sound_id("02_ba^fatha") != ListenManager.sound_id("02_ba^fathatan") and ListenManager.sound_id("02_ba^fatha") != ListenManager.sound_id("02_ba^khari_fatha"))
	_check("sound: recording keys name their lesson", QaidaBook.audio_key("02_ba^fathatan") == "l05_02_ba_fathatan" and QaidaBook.audio_key("wd_07") == "l06_w07" and QaidaBook.audio_key("02_ba^ulta_pesh") == "l07_02_ba_ulta_pesh" and QaidaBook.audio_key("02_ba^fatha") == "l04_02_ba_fatha")
	QaidaBook.force_preview = 0
	var open := true
	for w in ["tanween", "mashq_harakat", "khari"]:
		open = open and Curriculum.is_world_open(w) and not Journey.world_unlocked(w)
	_check("sound: release build has lessons 5-7's Worlds, each shut until its turn", open)
	_check("sound: release build opens My Qaida lessons 5-7", MyQaida.lesson_status(5) == "open" and MyQaida.lesson_status(6) == "open" and MyQaida.lesson_status(7) == "open")
	# A child's whole way in a release build: World after World, never stuck.
	_clean_record()
	var way: Array[String] = []
	for w in Curriculum.MISSION_WORLDS.slice(0, 6):
		if Journey.world_unlocked(w) and Journey.current_world() == w:
			way.append(w)
		_pass_world(w)
	_check("journey: in a release build six Worlds open one after another, the muqatta'at stay shut", way.size() == 6 and not Journey.world_unlocked("muqattaat") and Journey.current_world() == "khari", str(way))
	_clean_record()
	QaidaBook.force_preview = 1
	_check("sound: lessons 8-17 are not built yet", MyQaida.lesson_status(8) == "soon" and not Curriculum.is_world_available("madd_leen"))
	QaidaBook.force_preview = -1


func _check_567_journey() -> void:
	QaidaBook.force_preview = 1
	_clean_record()
	_check("journey: W5 has 16 missions, W6 12, W7 16", Curriculum.missions_of("tanween").size() == 16 and Curriculum.missions_of("mashq_harakat").size() == 12 and Curriculum.missions_of("khari").size() == 16)
	var bad_items: Array[String] = []
	var bad_acts: Array[String] = []
	var train_short: Array[String] = []
	var ids := {}
	for world in ["tanween", "mashq_harakat", "khari"]:
		for entry in Curriculum.missions_of(world):
			ids[str(entry["id"])] = true
			var pool := Curriculum.mission_letters(entry)
			for id in pool:
				if ListenManager.get_letter(id).is_empty():
					bad_items.append("%s:%s" % [entry["id"], id])
			for step in ["practice", "special"]:
				var act := str(entry.get(step, ""))
				if not act.is_empty() and not MissionScreen.ACTIVITIES.has(act):
					bad_acts.append("%s:%s" % [entry["id"], act])
				if act in ["mqtrain", "stars", "mqseparate"]:
					var buildable := 0
					for id in pool:
						if (ListenManager.get_letter(id).get("letters", []) as Array).size() >= 2:
							buildable += 1
					if buildable < 2:
						train_short.append(str(entry["id"]))
			if Curriculum.world_of_id(str(entry["id"])) != world or Curriculum.mission_index(str(entry["id"])) < 0:
				bad_items.append("%s: world" % entry["id"])
	_check("journey: every mission item of Worlds 5-7 is real and in its World", bad_items.is_empty(), str(bad_items.slice(0, 5)))
	_check("journey: every mission activity exists", bad_acts.is_empty(), str(bad_acts))
	_check("journey: every spelling game has at least two words to build", train_short.is_empty(), str(train_short))
	_check("journey: mission ids are unique (44)", ids.size() == 44)
	for pair: Array in [["tanween", 84], ["mashq_harakat", 54], ["khari", 84]]:
		var taught := {}
		for entry in Curriculum.missions_of(str(pair[0])):
			for id in entry.get("new", []):
				taught[str(id)] = true
		_check("journey: %s teaches all %d items" % [pair[0], pair[1]], taught.size() == int(pair[1]), str(taught.size()))
		var last: Dictionary = Curriculum.missions_of(str(pair[0])).back()
		_check("journey: %s ends with reading alone and the check" % pair[0], str(last["practice"]) == "selfread" and bool(last.get("world_end", false)) and int(last["check"]) >= 12)
	var pair_m := Curriculum.mission("w7_m13")
	var has_short := false
	for id in Curriculum.mission_letters(pair_m):
		if str(id).ends_with("^fatha"):
			has_short = true
	_check("journey: W7 compares standing marks with lesson 4's, as the book asks", str(pair_m["practice"]) == "pair" and has_short)
	_pass_world("letters")
	_pass_world("joined")
	_check("journey: W5 shut until W4 is done", not Journey.world_unlocked("tanween"))
	_pass_world("harakat")
	_check("journey: W5 opens after W4", Journey.world_unlocked("tanween") and Journey.current_world() == "tanween")
	for i in 4:
		Journey.complete(Curriculum.missions_of("tanween")[i], 3)
	_check("journey: W5's village story starts (4 missions: two flags)", Rewards.has("m5_flags") and not Rewards.has("m5_drums") and Rewards.has("c_w5_m04"))
	_check("journey: W6 shut until W5 is done", not Journey.world_unlocked("mashq_harakat"))
	_pass_world("tanween")
	_check("journey: W6 opens after W5; the village hill stands", Journey.world_unlocked("mashq_harakat") and Rewards.has("m5_hill"))
	_pass_world("mashq_harakat")
	_check("journey: W7 opens after W6; the book stall and the word field", Journey.world_unlocked("khari") and Rewards.has("m6_stall") and Rewards.has("m6_field"))
	_pass_world("khari")
	_check("journey: W7 done: the minaret stands", Rewards.has("m7_minaret") and Journey.world_done("khari"))
	for id in ["02_ba^fathatan", "wd_03", "02_ba^khari_fatha"]:
		Mastery.record(id, Mastery.SKILL_AUDIO, false, false, "", false, "fishing")
	_check("journey: mastery keeps Worlds 5-7 items apart", Mastery.world_of("02_ba^fathatan") == "tanween" and Mastery.world_of("wd_03") == "mashq_harakat" and Mastery.world_of("02_ba^khari_fatha") == "khari" and Mastery.world_of("02_ba^fatha") == "harakat")
	for w in ["tanween", "mashq_harakat", "khari"]:
		var rev := Journey.build_revision(w)
		var rev_ok: bool = Curriculum.revision_activities(w).has(str(rev.get("practice", ""))) and Curriculum.world_of_id(str(rev.get("id", ""))) == w
		_check("journey: a %s revision is its own" % w, rev_ok, str(rev.get("id", "")))
	var conf := Mastery.confusable("02_ba^fathatan")
	_check("journey: a tanween's partners: its other tanween, then its যবর", conf.size() >= 3 and conf[0].begins_with("02_ba^") and conf.has("02_ba^fatha"), str(conf.slice(0, 4)))
	var wconf := Mastery.confusable("wd_09")
	_check("journey: a word's partners are words that look like it", not wconf.is_empty() and wconf[0].begins_with("wd_"), str(wconf.slice(0, 3)))
	_check("journey: every new line of Doel has its text", not VoiceLines.text("w5_hello").is_empty() and not VoiceLines.text("mark_ulta_pesh").is_empty()
		and not VoiceLines.text("w6_m12_done").is_empty() and not VoiceLines.text("act_pair").is_empty() and not VoiceLines.text("act_mqtrain_mashq_harakat").is_empty())
	var missing_story: Array[String] = []
	for w in ["tanween", "mashq_harakat", "khari"]:
		for entry in Curriculum.missions_of(w):
			if VoiceLines.text("%s_intro" % entry["id"]).is_empty() or not Rewards.DEFS.has("c_%s" % entry["id"]):
				missing_story.append(str(entry["id"]))
	_check("journey: every mission has its story lines and its collectible", missing_story.is_empty(), str(missing_story))
	_clean_record()
	QaidaBook.force_preview = -1


# =============================================================================
# My Qaida lessons 5-7
# =============================================================================

func _check_567_qaida() -> void:
	QaidaBook.force_preview = 1
	SaveManager.set_setting(MyQaida.KEY, {})
	var screen := Control.new()
	screen.set_script(MyQaida)
	add_child(screen)
	await _seconds(0.6)
	for pair: Array in [[5, 14, 6], [6, 11, 5], [7, 6, 6]]:
		screen.call("_show_lesson", int(pair[0]))
		await _seconds(0.4)
		var rows: Array = screen.get("_cells")
		_check("qaida: lesson %d shows %d rows of %d" % pair, rows.size() == int(pair[1]) and (rows[0] as Array).size() == int(pair[2]), "%d" % rows.size())
		screen.call("_open_guide")
		_check("qaida: the teacher's guide shows the book's note of lesson %d" % pair[0], screen.find_child("BookNote", true, false) != null)
		screen.get_node("QaidaGuide").free()
		if rows.size() >= 1 and (rows[0] as Array).size() >= 2:
			_check("qaida: lesson %d reads right to left" % pair[0], (rows[0][0] as Button).global_position.x > (rows[0][1] as Button).global_position.x)
		await shot("qaida_lesson%d" % pair[0])
	var sounds: Array = screen.get("_row_sounds")
	_check("qaida: a lesson 7 cell plays its three marks in order", (sounds[0][0] as Array).size() == 3 and str(sounds[0][0][0]).ends_with("khari_fatha") and str(sounds[0][0][2]).ends_with("ulta_pesh"), str(sounds[0][0]))
	screen.call("_play_cell", 3, 2)
	var last: Dictionary = MyQaida.setting("last", {})
	_check("qaida: the place in lesson 7 is remembered", int(last.get("lesson", 0)) == 7 and int(last.get("row", -1)) == 3, str(last))
	screen.call("_scroll_to_row", 4)
	screen.queue_free()
	SaveManager.set_setting(MyQaida.KEY, {})
	QaidaBook.force_preview = -1
	await _seconds(0.3)


func _check_567_screens() -> void:
	QaidaBook.force_preview = 1
	_clean_record()
	for world in ["letters", "joined", "muqattaat", "harakat"]:
		_pass_world(world)
	for i in 2:
		Journey.complete(Curriculum.missions_of("tanween")[i], 3)
	for world in ["tanween", "mashq_harakat", "khari"]:
		if world != "tanween":
			_pass_world("tanween" if world == "mashq_harakat" else "mashq_harakat")
		var map := Control.new()
		map.set_script(load("res://scripts/learning/journey_map.gd"))
		map.set("world_id", world)
		add_child(map)
		await _seconds(1.4)
		_check("screens: %s map shows its missions" % world, map.find_child("Mission_%s" % str(Curriculum.missions_of(world)[0]["id"]), true, false) != null)
		await shot("map_%s" % world)
		map.queue_free()
		await _seconds(0.4)
	for id in ["w5_m01", "w6_m01", "w6_m10", "w7_m01"]:
		var ms := Control.new()
		ms.set_script(MissionScreen)
		ms.set("mission", Curriculum.mission(id))
		add_child(ms)
		await _seconds(2.5)
		_check("screens: %s intro shows its new items" % id, ms.find_child("Letter_%s" % str(Curriculum.mission(id)["new"][0]), true, false) != null)
		await shot("intro_%s" % id)
		ms.queue_free()
		await _seconds(0.4)
	_clean_record()
	QaidaBook.force_preview = -1
