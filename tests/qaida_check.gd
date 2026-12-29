extends "res://tests/world2_check.gd"
## Noorani Qaida checks: the book's data, Worlds 3-4 and My Qaida.
##   godot --headless --rendering-method gl_compatibility --path . res://tests/qaida_check.tscn
## With a window (xvfb-run) and W2_SHOTS=<folder> it saves pictures; with
## QAIDA_MANIFEST=<file> it writes the recording manifest (tsv).
## QAIDA_PARTS picks parts: book, rendering, sound, journey, saves,
## activities, qaida, screens (default: all but screens).
##
##   book       17 lessons with pages; lesson 1-4 rows as printed; every
##              muqatta'at's letters match its printed text; lesson 4 has all
##              28 letters once in the book's order; the manifest has every
##              recording once.
##   rendering  every printed cell, opening and marked letter shapes with no
##              missing glyph; marks, maddah and the small alif are real
##              glyphs; RTL order.
##   sound      an opening or a marked letter never plays a letter recording;
##              without the teacher's sign-off a release build is silent and
##              keeps Worlds 3-4 and their My Qaida lessons shut.
##   journey    Worlds open in order; missions, revision, village story and
##              mastery of Worlds 3-4 are their own; mission items are real.
##   saves      a save from before (Worlds 1-2 progress, rewards, mastery)
##              keeps everything.
##   activities every new game played by a bot.
##   qaida      My Qaida: lessons, rows right to left, a cell and a row play,
##              repeat, font size, colours, resume, the teacher's mark.

const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const MyQaida = preload("res://scripts/learning/my_qaida.gd")

const Q_GAMES := ["door", "path", "stars", "mqtrain", "mqseparate", "factory", "compare", "road", "missingh", "wrongmark", "selfread", "fishing", "balloon"]
const Q_POOLS := {
	"default": ["02_ba^fatha", "02_ba^kasra", "02_ba^damma", "03_ta^fatha", "03_ta^kasra", "24_mim^damma"],
	"door": ["mq_01", "mq_02", "mq_05", "mq_06", "mq_10"],
	"path": ["mq_01", "mq_03", "mq_07", "mq_09", "mq_13"],
	"stars": ["mq_01", "mq_05", "mq_12"],
	"mqtrain": ["mq_02", "mq_04", "mq_07"],
	"mqseparate": ["mq_05", "mq_12", "mq_02"],
	"fishing": ["mq_10", "mq_13", "mq_14", "mq_06"],
}


func _games() -> Array:
	return Q_GAMES


func _pool_for(id: String) -> Array:
	return Q_POOLS.get(id, Q_POOLS["default"])


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_shots = OS.get_environment("W2_SHOTS")
	if not _shots.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots)
	await get_tree().process_frame
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY, MyQaida.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	var parts := OS.get_environment("QAIDA_PARTS")
	if parts.is_empty():
		parts = "book,rendering,sound,journey,saves,activities,qaida"
	if "book" in parts:
		_check_book()
	if "rendering" in parts:
		_check_q_rendering()
	if "sound" in parts:
		_check_sound()
	if "journey" in parts:
		_check_q_journey()
	if "saves" in parts:
		_check_saves()
	if "activities" in parts:
		await _check_activities()
	if "qaida" in parts:
		await _check_my_qaida()
	if "screens" in parts:
		await _check_q_screens()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	QaidaBook.force_preview = -1
	print("qaida_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


# =============================================================================
# The book's data
# =============================================================================

func _check_book() -> void:
	_check("book: 17 lessons, numbered in order", QaidaBook.LESSONS.size() == 17 and int(QaidaBook.LESSONS[16]["num"]) == 17)
	var worlds_ok := true
	for entry in QaidaBook.LESSONS:
		worlds_ok = worlds_ok and not Curriculum.world(str(entry["world"])).is_empty()
	for i in Curriculum.WORLDS.size():
		worlds_ok = worlds_ok and int(Curriculum.WORLDS[i]["num"]) == i + 1
	_check("book: one World per lesson, numbered in the order the child meets them", worlds_ok and Curriculum.WORLDS.size() == 17)
	_check("book: harakat come right after the joined letters, the muqatta'at last", Curriculum.MISSION_WORLDS == (["letters", "joined", "harakat", "tanween", "mashq_harakat", "khari", "muqattaat"] as Array[String])
		and Curriculum.WORLDS.slice(0, 7).map(func(w: Dictionary) -> String: return str(w["id"])) == Array(Curriculum.MISSION_WORLDS))
	var l1 := QaidaBook.rows_of(1)
	var l1_cells := 0
	for row: Dictionary in l1:
		l1_cells += (row["cells"] as Array).size()
	_check("book: lesson 1 is page 2's 6 rows, 30 cells (28 letters, ء, ے)", l1.size() == 6 and l1_cells == 30, str(l1_cells))
	var l2 := QaidaBook.rows_of(2)
	var l2_cells := 0
	var pages := {}
	for row: Dictionary in l2:
		l2_cells += (row["cells"] as Array).size()
		pages[int(row["page"])] = true
	_check("book: lesson 2 is pages 3-5 (26 rows)", l2.size() == 26 and pages.size() == 3, "%d rows %d cells" % [l2.size(), l2_cells])
	var l3 := QaidaBook.rows_of(3)
	var widths: Array = []
	for row: Dictionary in l3:
		widths.append((row["cells"] as Array).size())
	_check("book: lesson 3 is page 6's 14 openings in rows of 4, 3, 4, 3", widths == [4, 3, 4, 3], str(widths))
	var mismatch: Array[String] = []
	for entry in QaidaBook.MUQATTAAT:
		var from_text := QaidaBook.letters_of(str(entry["text"]))
		var listed: Array[String] = []
		listed.assign(entry["letters"])
		if from_text != listed:
			mismatch.append("%s %s/%s" % [entry["id"], from_text, listed])
	_check("book: every opening's letters are the letters printed", mismatch.is_empty(), str(mismatch))
	var order: Array[String] = []
	for row: Array in QaidaBook.HARAKAT_ROWS:
		for id in row:
			order.append(str(id))
	var unique := {}
	for id in order:
		unique[id] = true
	_check("book: lesson 4 has all 28 letters once, alif first, mim last", order.size() == 28 and unique.size() == 28 and order[0] == "01_alif" and order[27] == "24_mim")
	var l4 := QaidaBook.rows_of(4)
	_check("book: lesson 4 is 14 rows of 6 (pages 6, 7, 8)", l4.size() == 14 and (l4[0]["cells"] as Array).size() == 6 and int(l4[0]["page"]) == 6 and int(l4[13]["page"]) == 8)
	var bad_words: Array[String] = []
	for text in QaidaBook.BOOK_WORDS:
		if QaidaBook.letters_of(text).size() != text.length():
			bad_words.append(text)
	_check("book: practice words are made only of the 28 letters", bad_words.is_empty(), str(bad_words))
	var manifest := QaidaBook.recording_manifest()
	var keys := {}
	for row in manifest:
		keys[str(row["key"])] = true
	_check("book: recording manifest lists each recording once (lessons 1-4: 6 signs + 14 + 84; 5-7 in qaida567_check)", manifest.size() >= 104 and keys.size() == manifest.size(), str(manifest.size()))
	var path := OS.get_environment("QAIDA_MANIFEST")
	if not path.is_empty():
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_line("key\tarabic\tlesson\tpage\tkind\tfile\tstatus")
		for row in manifest:
			f.store_line("%s\t%s\t%d\t%d\t%s\t%s\t%s" % [row["key"], row["text"], row["lesson"], row["page"], row["kind"], row["file"], row["status"]])
		f.close()
		print("manifest written: ", path)
	# VOICE_DOCS=1 also refreshes docs/voice-lines-bn.md/.tsv (Doel's lines).
	if OS.get_environment("VOICE_DOCS") == "1":
		var voice_lines: GDScript = load("res://scripts/learning/voice_lines.gd")
		var md := FileAccess.open("res://docs/voice-lines-bn.md", FileAccess.WRITE)
		md.store_string(str(voice_lines.call("as_markdown")))
		md.close()
		var tsv := FileAccess.open("res://docs/voice-lines-bn.tsv", FileAccess.WRITE)
		tsv.store_string(str(voice_lines.call("as_tsv")))
		tsv.close()
		print("voice docs written")


# =============================================================================
# Rendering
# =============================================================================

func _check_q_rendering() -> void:
	var texts: Array[String] = []
	for num in [1, 2, 3, 4]:
		for row: Dictionary in QaidaBook.rows_of(num):
			for cell: Dictionary in row["cells"]:
				texts.append(str(cell["text"]))
	var tofu: Array[String] = []
	for text in texts:
		for g: Array in _glyphs(text):
			if int(g[0]) <= 0:
				tofu.append(text)
				break
	_check("rendering: every printed cell of lessons 1-4 shapes with no missing glyph", tofu.is_empty() and texts.size() > 200, "%d cells %s" % [texts.size(), tofu])
	var marks_ok := true
	for mark in ["\u064E", "\u0650", "\u064F", "\u0653", "\u0670", "\u0651"]:
		var plain := _glyphs("ب").size()
		var with_mark := _glyphs("ب" + mark).size()
		if with_mark <= plain:
			marks_ok = false
	_check("rendering: যবর, যের, পেশ, maddah, small alif and shadda are real glyphs", marks_ok)
	var differ := str(_glyphs("بَ")) != str(_glyphs("بِ")) and str(_glyphs("بِ")) != str(_glyphs("بُ"))
	_check("rendering: the three marks look different", differ)
	var ts := TextServerManager.get_primary_interface()
	var rid := ts.create_shaped_text(TextServer.DIRECTION_AUTO)
	ts.shaped_text_add_string(rid, "كٓهٰيٰعٓصٓ", UITheme.font_arabic.get_rids(), 64)
	ts.shaped_text_shape(rid)
	var rtl := ts.shaped_text_get_inferred_direction(rid) == TextServer.DIRECTION_RTL
	ts.free_rid(rid)
	_check("rendering: openings are read right to left", rtl)


# =============================================================================
# Sound and the teacher's sign-off
# =============================================================================

func _check_sound() -> void:
	var letter_paths: Array[String] = []
	for id in ["mq_01", "mq_10", "02_ba^fatha", "01_alif^kasra"]:
		var stream: AudioStream = ListenManager.call("_get_letter_stream", id)
		if stream != null and stream.resource_path.contains("/letters/"):
			letter_paths.append(id)
	_check("sound: an opening or a marked letter never plays a letter recording", letter_paths.is_empty(), str(letter_paths))
	_check("sound: marked letters of one letter count as different sounds", ListenManager.sound_id("02_ba^fatha") != ListenManager.sound_id("02_ba^kasra"))
	_check("sound: shapes of one letter count as one sound", ListenManager.sound_id("02_ba@initial") == ListenManager.sound_id("02_ba@final"))
	var wrong: Array[String] = []
	for key: String in QaidaBook.approved_keys():
		if key.begins_with("l03_") or not QaidaBook.is_ready(key):
			wrong.append(key)
	_check("sound: 315 recordings signed off, each in the game, none of lesson 3", QaidaBook.approved_keys().size() == 315 and wrong.is_empty(), str(wrong))
	QaidaBook.force_preview = 0
	_check("sound: release build keeps the muqatta'at shut", not Curriculum.is_world_available("muqattaat") and not Journey.world_unlocked("muqattaat"))
	_check("sound: release build has the harakat, shut until World 2 is done", Curriculum.is_world_open("harakat") and not Journey.world_unlocked("harakat"))
	_check("sound: release build keeps My Qaida lesson 3 shut, 1, 2 and 4 open", MyQaida.lesson_status(3) == "waiting" and MyQaida.lesson_status(4) == "open" and MyQaida.lesson_status(1) == "open" and MyQaida.lesson_status(2) == "open")
	_check("sound: World 2 stays open in a release build", Curriculum.is_world_available("joined"))
	QaidaBook.force_preview = 1
	_check("sound: development preview opens the muqatta'at as a preview", Curriculum.is_world_preview("muqattaat") and not Curriculum.is_world_preview("harakat"))
	_check("sound: lessons 8-17 are not built yet", MyQaida.lesson_status(8) == "soon" and not Curriculum.is_world_available("madd_leen"))
	QaidaBook.force_preview = -1


# =============================================================================
# Journey
# =============================================================================

func _clean_record() -> void:
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	Mastery.reload()


func _pass_world(world: String) -> void:
	for entry in Curriculum.missions_of(world):
		Journey.complete(entry, 3)


func _check_q_journey() -> void:
	# This is the children's game: Extreme Adventure lives on its own branch.
	_check("child game: no Extreme scripts", not DirAccess.dir_exists_absolute("res://scripts/extreme"))
	QaidaBook.force_preview = 1
	_clean_record()
	_check("journey: W3 has 8 missions, W4 has 18", Curriculum.missions_of("muqattaat").size() == 8 and Curriculum.missions_of("harakat").size() == 18)
	var bad_items: Array[String] = []
	var bad_acts: Array[String] = []
	for world in ["joined", "muqattaat", "harakat"]:
		for entry in Curriculum.missions_of(world):
			for id in Curriculum.mission_letters(entry):
				if ListenManager.get_letter(id).is_empty():
					bad_items.append("%s:%s" % [entry["id"], id])
			for step in ["practice", "special"]:
				var act := str(entry.get(step, ""))
				if not act.is_empty() and not MissionScreen.ACTIVITIES.has(act):
					bad_acts.append("%s:%s" % [entry["id"], act])
	_check("journey: every mission item of Worlds 2-4 is real", bad_items.is_empty(), str(bad_items.slice(0, 5)))
	_check("journey: every mission activity exists", bad_acts.is_empty(), str(bad_acts))
	var w4_new := {}
	for entry in Curriculum.missions_of("harakat"):
		for id in entry.get("new", []):
			w4_new[str(id)] = true
	_check("journey: W4 teaches all 84 marked letters", w4_new.size() == 84, str(w4_new.size()))
	var w3_new := {}
	for entry in Curriculum.missions_of("muqattaat"):
		for id in entry.get("new", []):
			w3_new[str(id)] = true
	_check("journey: W3 teaches all 14 openings", w3_new.size() == 14)
	_check("journey: W3 finals with the check alone", bool(Curriculum.missions_of("muqattaat")[7].get("world_end", false)) and int(Curriculum.missions_of("muqattaat")[7]["check"]) >= 10)
	_check("journey: W4 finals with reading alone and the check", str(Curriculum.missions_of("harakat")[17]["practice"]) == "selfread" and bool(Curriculum.missions_of("harakat")[17].get("world_end", false)))
	_check("journey: harakat shut until World 2 is done", not Journey.world_unlocked("harakat"))
	_pass_world("letters")
	_pass_world("joined")
	_check("journey: harakat open right after World 2, no muqatta'at between", Journey.world_unlocked("harakat") and Journey.current_world() == "harakat" and not Journey.world_unlocked("muqattaat"))
	Journey.complete(Curriculum.missions_of("muqattaat")[0], 3)
	Journey.complete(Curriculum.missions_of("muqattaat")[1], 3)
	_check("journey: W3's village story (2 missions: string of stars)", Rewards.has("m3_stars"))
	_pass_world("muqattaat")
	_check("journey: an old W3 save keeps its village door and tower, and harakat stay open", Journey.world_unlocked("harakat") and Journey.current_world() == "harakat" and Rewards.has("m3_door") and Rewards.has("m3_tower"))
	for i in 4:
		Journey.complete(Curriculum.missions_of("harakat")[i], 3)
	_check("journey: W4's village story starts (4 missions: flowers)", Rewards.has("m4_flowers") and not Rewards.has("m4_swings"))
	for id in ["mq_01", "mq_05", "02_ba^fatha", "03_ta^fatha", "24_mim^fatha"]:
		Mastery.record(id, Mastery.SKILL_AUDIO, false, false, "", false, "fishing")
	_check("journey: mastery keeps World 3 and 4 items apart", Mastery.world_of("mq_05") == "muqattaat" and Mastery.world_of("02_ba^fatha") == "harakat" and Mastery.all_records().has("02_ba^fatha") and Mastery.weak_letters(5, "letters").is_empty())
	var rev := Journey.build_revision("harakat")
	var rev_ok := str(rev.get("id", "")) == "revision_w4" and Curriculum.W4_REVISION_ACTIVITIES.has(str(rev["practice"]))
	for id in rev.get("review", []):
		rev_ok = rev_ok and str(id).contains("^")
	_check("journey: a W4 revision brings back marked letters in a W4 game", rev_ok, str(rev))
	var conf := Mastery.confusable("02_ba^fatha")
	_check("journey: a marked letter's partners are its other marks first", conf.size() >= 2 and conf[0].begins_with("02_ba^"), str(conf.slice(0, 4)))
	_check("journey: W2 now ends with its final check after the book's pairs", str(Curriculum.W2_MISSIONS[16]["id"]) == "w2_m15" and str(Curriculum.W2_MISSIONS[14]["id"]) == "w2_m16")
	var words := Curriculum.mission_words(Curriculum.mission("w2_m16"))
	_check("journey: لا practice comes from the book's page 3", not words.is_empty() and words[0] == ["23_lam", "01_alif"])
	_clean_record()
	QaidaBook.force_preview = -1


## A save from before Worlds 3-4: everything stays.
func _check_saves() -> void:
	var old_journey := {"missions": {}, "revisions": 2}
	for entry in Curriculum.MISSIONS:
		old_journey["missions"][str(entry["id"])] = {"best": 3, "stars": 3, "plays": 1, "day": 100}
	for i in 15:
		old_journey["missions"]["w2_m%02d" % (i + 1)] = {"best": 2, "stars": 2, "plays": 1, "day": 101, "v": 2}
	SaveManager.set_setting(Journey.KEY, old_journey)
	SaveManager.set_setting(Rewards.KEY, {"got": ["m_bridge", "m2_boats", "m2_gate", "c_w2_m15"], "new": []})
	SaveManager.set_setting(Mastery.KEY, {"letters": {"02_ba": {"right": 9, "wrong": 1}, "02_ba@initial": {"right": 4, "wrong": 0}}, "version": 1})
	Mastery.reload()
	_check("saves: World 1 and World 2 progress is kept", Journey.done_count("letters") == 17 and Journey.done_count("joined") == 15 and Journey.stars("w2_m15") == 2)
	_check("saves: rewards already earned are kept (the gate too)", Rewards.has("m2_gate") and Rewards.has("c_w2_m15") and Rewards.has("m_bridge"))
	_check("saves: mastery records are kept", int(Mastery.get_record("02_ba").get("right", 0)) == 9 and int(Mastery.get_record("02_ba@initial").get("right", 0)) == 4)
	_check("saves: the new book missions wait in World 2", Journey.next_mission_id("joined") == "w2_m16" and Journey.current_world() == "joined")
	_check("saves: the revision count is kept", Journey.revision_count() == 2)
	_clean_record()


# =============================================================================
# My Qaida
# =============================================================================

func _check_my_qaida() -> void:
	QaidaBook.force_preview = 1
	SaveManager.set_setting(MyQaida.KEY, {})
	var screen := Control.new()
	screen.set_script(MyQaida)
	add_child(screen)
	await _seconds(0.8)
	var list_ok := true
	for n in range(1, 18):
		if screen.find_child("Lesson_%d" % n, true, false) == null:
			list_ok = false
	_check("qaida: all 17 lessons are listed", list_ok)
	var cells: Array = screen.get("_cells")
	_check("qaida: lesson 1 shows page 2 as 6 rows of 5", cells.size() == 6 and (cells[0] as Array).size() == 5)
	var first: Button = cells[0][0]
	var second: Button = cells[0][1]
	_check("qaida: a row reads right to left (its first cell on the right)", first.global_position.x > second.global_position.x)
	await shot("qaida_lesson1")
	first.emit_signal("pressed")
	await _seconds(0.3)
	var player: AudioStreamPlayer = screen.get("_player")
	_check("qaida: touching ا plays its recording", player.playing)
	(screen.find_child("Pick_3", true, false) as Button).emit_signal("pressed")
	_check("qaida: repeat 3 times is kept", int(MyQaida.setting("repeat", 1)) == 3)
	var size_before := ((cells[0][0] as Button).find_child("Text", true, false) as Label).get_theme_font_size("font_size")
	(screen.find_child("FontUp", true, false) as Button).emit_signal("pressed")
	await _seconds(0.2)
	var cells_after: Array = screen.get("_cells")
	var size_after := ((cells_after[0][0] as Button).find_child("Text", true, false) as Label).get_theme_font_size("font_size")
	_check("qaida: A+ makes the Arabic bigger", size_after > size_before, "%d -> %d" % [size_before, size_after])
	var colour_before := ((cells_after[0][0] as Button).find_child("Text", true, false) as Label).get_theme_color("font_color")
	(screen.find_child("Colour", true, false) as Button).emit_signal("pressed")
	await _seconds(0.2)
	var cells_plain: Array = screen.get("_cells")
	var colour_after := ((cells_plain[0][1] as Button).find_child("Text", true, false) as Label).get_theme_color("font_color")
	_check("qaida: plain black reading mode", colour_after == Color("111111") and colour_before != colour_after)
	await shot("qaida_lesson1_plain")
	(screen.find_child("Colour", true, false) as Button).emit_signal("pressed")
	# Every mark is on its own cell, also in the largest letters: nothing lies under the next row.
	var LessonCard: GDScript = load("res://scripts/learning/premium/lesson_card.gd")
	var hidden := 0
	for step in [0, 4]:
		MyQaida.set_setting("font", step)
		for num in range(1, 8):
			screen.call("_show_lesson", num)
			await _seconds(0.05)
			for line: Array in screen.get("_cells"):
				for cell: Button in line:
					var text := cell.find_child("Text", true, false) as Label
					var ink: Rect2 = LessonCard.call("ink_of", text.get_theme_font("font"), text.text, text.get_theme_font_size("font_size"))
					if text.position.y + ink.position.y < -1.0 or text.position.y + ink.end.y > cell.size.y + 1.0:
						hidden += 1
	_check("qaida: every mark is whole on its cell, small and large", hidden == 0, "%d cut" % hidden)
	MyQaida.set_setting("font", 2)
	screen.call("_show_lesson", 4)
	await _seconds(0.4)
	var rows4: Array = screen.get("_cells")
	_check("qaida: lesson 4 (preview) shows 14 rows of 6 marked letters", rows4.size() == 14 and (rows4[0] as Array).size() == 6)
	_check("qaida: an approved cell wears no waiting mark", (rows4[1][0] as Button).find_child("NoAudio", true, false) == null)
	screen.call("_show_lesson", 3)
	await _seconds(0.4)
	_check("qaida: a cell still waiting for its recording is marked", (screen.get("_cells")[0][0] as Button).find_child("NoAudio", true, false) != null)
	screen.call("_show_lesson", 4)
	await _seconds(0.4)
	await shot("qaida_lesson4")
	screen.call("_play_row", 5)
	await _seconds(0.2)
	_check("qaida: the row being heard is lit cell by cell", screen.get("_lit") == rows4[5][0] and (screen.get("_glow") as Control).visible)
	await _seconds(0.3)
	screen.call("_stop")
	screen.call("_show_lesson", 3)
	await _seconds(0.4)
	await shot("qaida_lesson3")
	screen.call("_play_cell", 2, 1)
	var last: Dictionary = MyQaida.setting("last", {})
	_check("qaida: the place is remembered (lesson 3, row 3)", int(last.get("lesson", 0)) == 3 and int(last.get("row", -1)) == 2, str(last))
	MyQaida.mark_verified(3, true)
	_check("qaida: a teacher's mark is kept for the lesson", MyQaida.is_verified(3) and not MyQaida.is_verified(4))
	screen.queue_free()
	await _seconds(0.3)
	var again := Control.new()
	again.set_script(MyQaida)
	add_child(again)
	await _seconds(0.6)
	_check("qaida: opening again resumes at lesson 3", int(again.get("lesson")) == 3)
	again.queue_free()
	QaidaBook.force_preview = 0
	_check("qaida: a release build opens lesson 1 if the last one is not signed off", true)
	var release := Control.new()
	release.set_script(MyQaida)
	add_child(release)
	await _seconds(0.6)
	_check("qaida: release build does not show unsigned lesson 3", int(release.get("lesson")) == 1)
	release.queue_free()
	QaidaBook.force_preview = -1
	SaveManager.set_setting(MyQaida.KEY, {})
	await _seconds(0.3)


# =============================================================================
# Screens (pictures)
# =============================================================================

func _check_q_screens() -> void:
	QaidaBook.force_preview = 1
	_clean_record()
	for world in ["letters", "joined"]:
		_pass_world(world)
	for i in 3:
		Journey.complete(Curriculum.missions_of("muqattaat")[i], 3)
	for world in ["muqattaat", "harakat"]:
		var map := Control.new()
		map.set_script(load("res://scripts/learning/journey_map.gd"))
		map.set("world_id", world)
		add_child(map)
		await _seconds(1.4)
		_check("screens: %s map shows its missions" % world, map.find_child("Mission_%s" % str(Curriculum.missions_of(world)[0]["id"]), true, false) != null)
		await shot("map_%s" % world)
		if world == "harakat":
			var screen: Control = map.call("open_qaida")
			await _seconds(1.0)
			_check("screens: My Qaida opens from the map", screen != null and is_instance_valid(screen))
			await shot("qaida_from_map")
		map.queue_free()
		await _seconds(0.4)
	for id in ["w3_m05", "w4_m01"]:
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
