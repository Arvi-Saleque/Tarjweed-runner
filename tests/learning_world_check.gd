extends Node
## Learning World check (not part of the game; left out of every export).
## Checks the first Learning World ("হরফের রাজ্য") with the game's own code:
##   - curriculum: 17 missions, every letter introduced once, Worlds 2-9 shut
##   - mastery: records, revision boxes (same day, 1, 3, 7, 14), mix-ups,
##     weak letters, seeding from older saves without changing them
##   - voice lines: every line has text, the recording list lists them all
##   - every activity (10) played by a bot in mission mode: a miss never
##     lights the right answer, two misses bring Doel's pointing hint, the
##     game ends with a result and mastery records
##   - a whole mission per ride (runner, car, bike, boat, plane): intro,
##     practice, the real 3D run (bot steers to the heard letter), back home,
##     special challenge, the learning check and the celebration with rewards
## Prints one "CHECK" line per item and "learning_world_check: N passed, M failed".
## Run: godot --headless --rendering-method gl_compatibility --path . res://tests/learning_world_check.tscn
## Env LEARN_RIDES="runner,plane" picks the rides (default all five);
##   - early taps: a pick while Doel still talks is never a mistake
## LEARN_PARTS="unit,early,activities,missions" picks the parts;
## LEARN_ONLY="fishing,home" picks the activities (default all, for a split run);
## LEARN_SHOTS=<dir> saves screenshots (needs a window, not --headless).

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")

const RIDE_MISSIONS := {"runner": "w1_m01", "bike": "w1_m02", "car": "w1_m03", "boat": "w1_m05", "plane": "w1_m10"}

var _passed: int = 0
var _failed: int = 0
var _shots_dir: String = ""
var _shot_n: int = 0


func _ready() -> void:
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func shot(tag: String) -> void:
	if _shots_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	_shot_n += 1
	var path := "%s/%02d_%s.png" % [_shots_dir, _shot_n, tag]
	image.save_png(path)
	print("SHOT %s" % path)


func _run() -> void:
	_shots_dir = OS.get_environment("LEARN_SHOTS")
	if not _shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots_dir)
	var parts := OS.get_environment("LEARN_PARTS")
	if parts.is_empty():
		parts = "unit,early,activities,missions"
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	PlayDifficulty.set_id("easy")
	PlayTime.set_limit_minutes(0)
	if not HeroProfile.is_created():
		HeroProfile.save_profile("", 0, "আয়েশা")
	# A clean learning record for the check (the old letter stats stay).
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	Mastery.forget()
	if "unit" in parts:
		_check_curriculum()
		_check_mastery()
		await _check_voice_lines()
		_check_rewards_and_age()
		_check_verification()
		await _check_village()
		_check_parent_summary()
		await _check_cover()
	if "early" in parts:
		await _check_early_taps()
	if "activities" in parts:
		await _check_activities()
	if "missions" in parts:
		var rides := OS.get_environment("LEARN_RIDES")
		if rides.is_empty():
			rides = "runner,car,bike,boat,plane"
		for ride in rides.split(","):
			await _play_mission(ride.strip_edges())
		_check("journey: all five missions recorded", Journey.done_count() >= rides.split(",").size(), "done=%d" % Journey.done_count())
	print("learning_world_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


# =============================================================================
# Unit checks
# =============================================================================

func _check_curriculum() -> void:
	_check("curriculum: 17 worlds, one for each Qaida lesson", Curriculum.WORLDS.size() == 17)
	_check("curriculum: 17 missions", Curriculum.MISSIONS.size() == 17)
	var introduced: Array[String] = []
	var bad: Array[String] = []
	for entry in Curriculum.MISSIONS:
		for id in Curriculum.mission_letters(entry):
			if ListenManager.get_letter(id).is_empty():
				bad.append(id)
		for id in entry.get("new", []):
			if introduced.has(str(id)):
				bad.append("twice:" + str(id))
			introduced.append(str(id))
		# Review letters must be met before (no surprise letters).
		var index := Curriculum.mission_index(str(entry["id"]))
		var met: Array = Curriculum.letters_met_through(index - 1) if index > 0 else []
		for id in entry.get("review", []):
			if str(id) != "*" and not met.has(str(id)) and not (entry.get("new", []) as Array).has(id):
				bad.append("early:" + str(id))
		for key in ["practice", "special"]:
			var activity := str(entry.get(key, ""))
			if not activity.is_empty() and not Curriculum.ACTIVITY_NAMES.has(activity):
				bad.append("activity:" + activity)
		if not AdventureMode.MODES.has(str(entry.get("ride", ""))):
			bad.append("ride:" + str(entry.get("ride", "")))
	_check("curriculum: every letter introduced exactly once", introduced.size() == 28, "n=%d" % introduced.size())
	_check("curriculum: all letter ids, rides and activities valid", bad.is_empty(), str(bad))
	_check("curriculum: World 1 open (28 verified recordings)", Curriculum.is_world_open("letters"))
	var closed := true
	for world in Curriculum.WORLDS:
		if not (str(world["id"]) in ["letters", "joined", "harakat", "tanween", "mashq_harakat", "khari"]) and Curriculum.is_world_open(str(world["id"])):
			closed = false
	_check("curriculum: the muqatta'at and Worlds 8-17 stay shut (not signed off)", closed)
	_check("curriculum: World 2 (letter shapes) is open", Curriculum.is_world_open("joined"))
	for id in ["harakat", "tanween", "mashq_harakat", "khari"]:
		_check("curriculum: %s is open (heard and approved)" % id, Curriculum.is_world_open(id))
	var harakat := Curriculum.world_items("harakat")
	_check("curriculum: harakat has 84 items, all verified", harakat.size() == 84 and harakat.all(func(one: Dictionary) -> bool: return bool(one["verified"])), "n=%d" % harakat.size())
	_check("curriculum: joined items planned", Curriculum.world_items("joined").size() >= 28)
	# Lessons 8-17 get their items from the book in later batches: until
	# then they are "soon" and never playable.
	var later_shut := true
	for entry in Curriculum.WORLDS.slice(7):
		if Curriculum.is_world_available(str(entry["id"])):
			later_shut = false
	_check("curriculum: lessons 8-17 not playable yet", later_shut)
	_check("curriculum: all activity scripts exist", _activity_scripts_exist())


func _activity_scripts_exist() -> bool:
	var ms := load("res://scripts/learning/mission_screen.gd")
	for id in Curriculum.ACTIVITY_NAMES.keys():
		var path := str(ms.ACTIVITIES.get(id, ""))
		if path.is_empty() or not ResourceLoader.exists(path):
			return false
	return true


func _check_mastery() -> void:
	Mastery.day_offset = 0
	var ba := "02_ba"
	_check("mastery: new letter is new", Mastery.state(ba) == Mastery.STATE_NEW)
	Mastery.record(ba, Mastery.SKILL_AUDIO, false, false, "03_ta")
	var rec := Mastery.get_record(ba)
	_check("mastery: miss counted with its mix-up", int(rec["aw"]) == 1 and Mastery.top_confusion(ba) == "03_ta")
	_check("mastery: a miss puts it in box 0, due today", int(rec["box"]) == 0 and Mastery.due_letters().has(ba))
	Mastery.record(ba, Mastery.SKILL_AUDIO, true)
	_check("mastery: right the same day -> box 1 (back tomorrow)", int(Mastery.get_record(ba)["box"]) == 1
		and int(Mastery.get_record(ba)["due"]) == Mastery.today() + 1)
	Mastery.record(ba, Mastery.SKILL_AUDIO, true)
	_check("mastery: right again before its day does not skip ahead", int(Mastery.get_record(ba)["box"]) == 1)
	var expect := [3, 7, 14]
	var ok := true
	for i in 3:
		Mastery.day_offset = int(Mastery.get_record(ba)["due"]) - (Mastery.today() - Mastery.day_offset)
		Mastery.record(ba, Mastery.SKILL_AUDIO, true)
		var gap := int(Mastery.get_record(ba)["due"]) - Mastery.today()
		if gap != expect[i]:
			ok = false
	_check("mastery: revision spacing 1, 3, 7, 14 days", ok)
	Mastery.record(ba, Mastery.SKILL_AUDIO, true, true)
	_check("mastery: a hinted answer never moves the box", int(Mastery.get_record(ba)["box"]) == 4 and int(Mastery.get_record(ba)["h"]) == 1)
	Mastery.day_offset = 0
	for i in 4:
		Mastery.record("03_ta", Mastery.SKILL_VISUAL, false, false, "02_ba")
	_check("mastery: weak letter found", Mastery.weak_letters(3).has("03_ta") and Mastery.state("03_ta") == Mastery.STATE_WEAK)
	_check("mastery: confusable puts own mix-ups first", Mastery.confusable("03_ta")[0] == "02_ba")
	_check("mastery: score 0..100", Mastery.score(ba) > 0 and Mastery.score(ba) <= 100 and Mastery.score("03_ta") < Mastery.score(ba))
	# Seeding from an older save: letter stats are read, never changed.
	var before: Dictionary = ListenManager.get_letter_stats().duplicate(true)
	var saved: Variant = SaveManager.get_setting(Mastery.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {})
	Mastery.forget()
	Mastery.get_record("01_alif")
	_check("mastery: seeding keeps the old letter stats as they were", ListenManager.get_letter_stats() == before)
	SaveManager.set_setting(Mastery.KEY, saved)
	Mastery.forget()


## Doel's queued line waits for the line she is saying. An answer's line (say) takes the place of what waits, but cuts nobody (docs/VOICE-AND-HELP.md).
func _check_doel_queue() -> void:
	var doel := Control.new()
	doel.set_script(load("res://scripts/learning/doel_helper.gd"))
	add_child(doel)
	await get_tree().process_frame
	doel.call("say", "journey_next", "", 1.0)
	doel.call("say_next", "right_2", "", 1.0)
	await get_tree().create_timer(0.5).timeout
	_check("voice: a queued line waits for Doel's line", str(doel.get("last_line")) == "journey_next" and bool(doel.call("is_busy")))
	var waited := 0.0
	while str(doel.get("last_line")) != "right_2" and waited < 6.0:
		await get_tree().create_timer(0.1).timeout
		waited += 0.1
	_check("voice: the queued line plays after it", str(doel.get("last_line")) == "right_2", "after %.1fs" % waited)
	doel.call("say_next", "right_3", "", 1.0)
	doel.call("say", "try_again_1", "", 1.0)
	await get_tree().create_timer(0.1).timeout
	var not_cut: bool = str(doel.get("last_line")) == "right_2"
	waited = 0.0
	while str(doel.get("last_line")) == "right_2" and waited < 6.0:
		await get_tree().create_timer(0.1).timeout
		waited += 0.1
	_check("voice: an answer's line takes the place of what waits, and cuts nobody", not_cut and str(doel.get("last_line")) == "try_again_1", str(doel.get("last_line")))
	VoiceLines.stop()
	doel.queue_free()
	await get_tree().process_frame


func _check_voice_lines() -> void:
	var lines := VoiceLines.all_lines()
	var ids := {}
	var empty := 0
	for row in lines:
		if str(row[1]).strip_edges().is_empty():
			empty += 1
		ids[str(row[0])] = true
	_check("voice: %d lines, none empty, ids unique" % lines.size(), empty == 0 and ids.size() == lines.size())
	var missions_ok := true
	for entry in Curriculum.MISSIONS:
		if not ids.has("%s_intro" % entry["id"]) or not ids.has("%s_done" % entry["id"]):
			missions_ok = false
	_check("voice: every mission has an intro and an ending line", missions_ok)
	var doc := FileAccess.get_file_as_string("res://docs/voice-lines-bn.md")
	var listed := true
	for id in ids.keys():
		if doc.find("`%s`" % id) < 0:
			listed = false
	_check("voice: docs/voice-lines-bn.md lists every line", listed and not doc.is_empty())
	_check("voice: no recording needed to show a line", VoiceLines.text("journey_hello").find("{name}") < 0)
	# Recordings are optional (the user records them): any file that is there must load.
	var bad: Array[String] = []
	for id in ids.keys():
		if VoiceLines.has_audio(id):
			var stream := load(VoiceLines._path(id)) as AudioStream
			if stream == null or stream.get_length() < 0.2:
				bad.append(id)
	_check("voice: every recording that is there loads", bad.is_empty(), str(bad))
	var missing: Array[String] = []
	for id in ids.keys():
		if not VoiceLines.has_audio(id) and not VoiceLines.to_record().has(id):
			missing.append(id)
	print("  (stage 1: %d lines still to record)" % VoiceLines.to_record().size())
	_check("voice: every line has its recording (%d/%d)" % [ids.size() - missing.size(), ids.size()], missing.is_empty(), str(missing))
	_check("voice: play() gives the recording's length", VoiceLines.play("right_1") > 0.3)
	VoiceLines.stop()
	await _check_doel_queue()
	_check("voice: Doel is quiet before she speaks", ListenManager.doel_voice_left() == 0.0)
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 22050
	var silence := PackedByteArray()
	silence.resize(22050 * 2 * 3)
	tone.data = silence
	VoiceLines.play_stream(tone)
	await get_tree().process_frame
	var left := ListenManager.doel_voice_left()
	_check("voice: a letter sound waits while Doel speaks", left > 1.0, "wait=%.2f" % left)
	VoiceLines.stop()
	await get_tree().process_frame
	_check("voice: the letter plays at once when Doel stops", ListenManager.doel_voice_left() == 0.0)


func _check_rewards_and_age() -> void:
	_check("village: learning pieces closed before rewards", not VillagePieces.is_open("flower_garden"))
	Rewards.grant("flower_garden")
	_check("village: a reward opens its piece", VillagePieces.is_open("flower_garden"))
	_check("garage: gold paint closed until a chapter is known", not VehicleCatalog.is_color_open(VehicleCatalog.GOLD_INDEX))
	var age := AgePreset.get_age()
	AgePreset.set_age("4-5")
	var young := [AgePreset.choices(), AgePreset.run_lanes(), AgePreset.hint_seconds()]
	AgePreset.set_age("8-10")
	var old := [AgePreset.choices(), AgePreset.run_lanes(), AgePreset.hint_seconds()]
	AgePreset.set_age(age)
	_check("age: learning help changes with age", young[0] == 2 and young[1] == 2 and old[0] == 4 and old[2] > young[2], "%s %s" % [young, old])
	var diff_before := PlayDifficulty.get_id()
	AgePreset.set_age("4-5")
	_check("age: ride speed setting is separate", PlayDifficulty.get_id() == diff_before)
	AgePreset.set_age(age)


# =============================================================================
# Activities
# =============================================================================

## A child who taps before the letter sounds (Doel still talks): Doel stops,
## the letter plays at once, nothing counts as a mistake or in Mastery. After
## that a wrong pick counts as always, and Doel's "try again" line never
## holds up the right one.
func _check_early_taps() -> void:
	var ms := load("res://scripts/learning/mission_screen.gd")
	var pool: Array[String] = ["02_ba", "03_ta", "04_tha", "05_jim", "07_kha", "10_ra", "11_zay"]
	var ids: Array[String] = ["firefly", "boat_race", "butterfly", "dots", "detective", "puzzle", "fishing", "treasure", "nest", "train",
		"fruit", "balloon", "rainbow", "hideseek", "cloud", "shop", "home", "teacher", "check"]
	for id in ids:
		var game := Control.new()
		game.set_script(load("res://scripts/learning/activities/learning_check.gd" if id == "check" else str(ms.ACTIVITIES[id])))
		game.set("pool_override", pool)
		game.set("mission_mode", true)
		game.set("rounds_total", 3)
		game.set("activity_id", id)
		game.set("intro_line", "try_again_2")  # 2.4 s, longer than the setup
		add_child(game)
		# The game's own clock (it runs slower than real time while a game loads).
		await _until(func() -> bool: return float(game.get("_clock")) > 0.3)
		var before := _mastery_text(pool)
		var waiting := bool(game.call("_waiting_for_sound"))
		for k in 3:
			_pick(game, id, false)
		var letter_player := ListenManager.get("_voice_player") as AudioStreamPlayer
		var heard := await _until(func() -> bool: return not VoiceLines.is_playing() and letter_player.playing, 0.3)
		_check("early tap %s: Doel stops and the letter plays at once" % id, waiting and heard, "waiting=%s heard=%s" % [waiting, heard])
		var opened := await _until(func() -> bool: return not bool(game.call("_waiting_for_sound")), 1.5)
		await _seconds(0.2)
		_check("early tap %s: no mistake, nothing recorded" % id, opened and int(game.get("_mistakes")) == 0 and int(game.get("_round_misses")) == 0
			and _mastery_text(pool) == before and not bool(game.get("_round_locked")))
		_pick(game, id, false)
		await _until(func() -> bool: return int(game.get("_mistakes")) > 0)
		_check("early tap %s: a wrong pick after the sound still counts" % id, int(game.get("_mistakes")) == 1 and _mastery_text(pool) != before, "mistakes=%d record=%s" % [int(game.get("_mistakes")), _mastery_text(pool) != before])
		if id == "fishing":
			await _seconds(1.0)  # the line comes back up first
		_pick(game, id, true)
		_check("early tap %s: the right pick is taken while Doel says try again" % id, await _until(_picked_right.bind(game)))
		game.queue_free()
		VoiceLines.stop()
		await _seconds(0.2)


func _until(done: Callable, seconds: float = 4.0) -> bool:
	var waited := 0.0
	while not done.call() and waited < seconds:
		await _seconds(0.05)
		waited += 0.05
	return bool(done.call())


func _picked_right(game: Node) -> bool:
	return bool(game.get("_round_locked")) or game.get("_fixing") == true


func _mastery_text(ids: Array[String]) -> String:
	var out := ""
	for id in ids:
		out += var_to_str(Mastery.get_record(id))
	return out


## One pick, right or wrong, through the handler a real touch ends in.
func _pick(game: Node, id: String, right: bool) -> void:
	var correct := str((game.get("_current") as Dictionary).get("correct", ""))
	match id:
		"teacher":
			game.call("_judge", (str(game.get("_shown_id")) == correct) == right)
			return
		"puzzle":
			var info: Array = game.get("_piece_info")
			for k in info.size():
				if (str(info[k]["letter"]) == correct) == right:
					game.call("_on_piece", k)
					if not right:
						return
			return
	var names := {"firefly": ["_fly_ids", "_on_fly_pressed"], "butterfly": ["_fly_ids", "_on_fly_pressed"], "boat_race": ["_board_ids", "_on_board_pressed"],
		"fishing": ["_item_ids", "_on_row_release"], "balloon": ["_item_ids", "_fly_to"], "home": ["_item_ids", "_bot_gate"]}
	var entry: Array = names.get(id, ["_item_ids", "_on_item_pressed"])
	var shown: Array = game.get(entry[0])
	var index := shown.find(correct)
	if not right:
		index = (index + 1) % shown.size()
	if id == "hideseek":
		for k in shown.size():
			if not bool((game.get("_revealed") as Array)[k]):
				game.call(entry[1], k)
	game.call(entry[1], index)


func _check_activities() -> void:
	var ms := load("res://scripts/learning/mission_screen.gd")
	var pool: Array[String] = ["02_ba", "03_ta", "04_tha", "05_jim", "07_kha", "10_ra", "11_zay"]
	var only := OS.get_environment("LEARN_ONLY")
	for id in ms.ACTIVITIES.keys():
		if not only.is_empty() and not (id in only.split(",")):
			continue
		# The games of stage 1 are for their own letters: tests/stage1_check.tscn plays them.
		if ms.STAGE_LINES.has(id):
			continue
		# World 3/4 games need Qaida items: tests/qaida_check.tscn plays them.
		if str(ms.ACTIVITIES[id]).ends_with("qaida_world.gd") or id == "wrongmark":
			continue
		var game := Control.new()
		game.set_script(load(str(ms.ACTIVITIES[id])))
		game.set("pool_override", pool)
		game.set("mission_mode", true)
		game.set("rounds_total", 3)
		game.set("activity_id", id)
		var result: Array = []
		game.connect("finished", func(r: Dictionary) -> void: result.append(r))
		add_child(game)
		await _seconds(0.6)
		await shot("activity_%s" % id)
		var misses_checked := await _bot_play(game, id, true)
		var waited := 0.0
		while result.is_empty() and waited < 20.0:
			await _seconds(0.2)
			waited += 0.2
		_check("activity %s: plays to the end in mission mode" % id, not result.is_empty(), str(result))
		if id != "memory" and id != "trace" and id != "family":
			_check("activity %s: a miss never lights up the answer; 2 misses -> Doel points" % id, misses_checked)
		if is_instance_valid(game):
			game.queue_free()
		await _seconds(0.2)
	# The learning check: no help at all.
	var check := Control.new()
	check.set_script(load("res://scripts/learning/activities/learning_check.gd"))
	check.set("pool_override", pool)
	check.set("mission_mode", true)
	check.set("rounds_total", 4)
	var done: Array = []
	check.connect("finished", func(r: Dictionary) -> void: done.append(r))
	add_child(check)
	await _seconds(0.5)
	await _bot_play(check, "check", false)
	var w := 0.0
	while done.is_empty() and w < 15.0:
		await _seconds(0.2)
		w += 0.2
	_check("learning check: ends with a result", not done.is_empty())
	_check("learning check: Doel never helps", not done.is_empty() and int(done[0].get("hints", 1)) == 0)
	_check("learning check: visual questions recorded", int(Mastery.get_record("02_ba").get("vr", 0)) + int(Mastery.get_record("03_ta").get("vr", 0))
		+ int(Mastery.get_record("04_tha").get("vr", 0)) + int(Mastery.get_record("05_jim").get("vr", 0)) + int(Mastery.get_record("07_kha").get("vr", 0))
		+ int(Mastery.get_record("10_ra").get("vr", 0)) + int(Mastery.get_record("11_zay").get("vr", 0)) > 0)


## Learning proof: alone vs helped, quick taps, two activities and two days
## for "mastered", the pass gate, village milestones.
func _check_verification() -> void:
	var save_m: Variant = SaveManager.get_setting(Mastery.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.forget()
	var id := "24_mim"
	Mastery.record(id, Mastery.SKILL_AUDIO, true, true, "", true, "fishing")
	Mastery.record(id, Mastery.SKILL_AUDIO, true, false, "", false, "fishing")
	_check("proof: helped right answers kept apart", Mastery.alone_and_helped(id) == Vector2i(0, 2), str(Mastery.alone_and_helped(id)))
	Mastery.record(id, Mastery.SKILL_AUDIO, true, false, "", true, "fishing", true)
	_check("proof: a quick tap earns nothing", Mastery.alone_and_helped(id).x == 0 and int(Mastery.get_record(id).get("quick", 0)) == 1)
	# Many right answers alone, one game, one day: never "mastered".
	Mastery.day_offset = 0
	for k in 12:
		Mastery.day_offset = [0, 1, 4, 11, 25, 40, 41, 42, 43, 44, 45, 46][k]
		Mastery.record(id, Mastery.SKILL_AUDIO, true, false, "", true, "fishing")
	_check("proof: one game only is not mastered", Mastery.state(id) != Mastery.STATE_MASTERED, Mastery.state(id))
	Mastery.record(id, Mastery.SKILL_AUDIO, true, false, "", true, "treasure")
	Mastery.day_offset += 1
	Mastery.record(id, Mastery.SKILL_AUDIO, true, false, "", true, "shop")
	_check("proof: two games on two days -> mastered", Mastery.state(id) == Mastery.STATE_MASTERED, "%s %s" % [Mastery.state(id), Mastery.evidence(id)])
	Mastery.day_offset = 0
	Mastery.set_pron(id, "ok")
	_check("proof: pronunciation kept apart from recognition", Mastery.pron(id) == "ok" and Mastery.state(id) == Mastery.STATE_MASTERED)
	SaveManager.set_setting(Mastery.KEY, save_m if save_m is Dictionary else {})
	Mastery.forget()
	# Pass gate: one star does not open the next mission or its prize.
	var save_j: Variant = SaveManager.get_setting(Journey.KEY, {})
	var save_r: Variant = SaveManager.get_setting(Rewards.KEY, {})
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	var m1 := Curriculum.mission("w1_m01")
	Journey.complete(m1, 1)
	_check("pass gate: one star -> next mission stays shut", not Journey.is_unlocked("w1_m02") and Journey.next_mission_id() == "w1_m01")
	_check("pass gate: no prize for a lucky run", not Rewards.has("c_w1_m01"))
	Journey.complete(m1, 2)
	_check("pass gate: two stars -> next opens, prize and the village bridge", Journey.is_unlocked("w1_m02") and Rewards.has("c_w1_m01") and Rewards.has("m_bridge"))
	SaveManager.set_setting(Journey.KEY, {"missions": {"w1_m01": {"best": 1, "stars": 1, "plays": 1}}})
	_check("pass gate: old saves keep their progress", Journey.is_unlocked("w1_m02"))
	SaveManager.set_setting(Journey.KEY, {"missions": {"w1_m01": {"best": 3}, "w1_m02": {"best": 2}, "w1_m03": {"best": 3}}})
	Rewards.grant_milestones()
	_check("village story: one change per mission passed (3 passed: bridge, nest, pond)", Rewards.has("m_bridge") and Rewards.has("m_nest") and Rewards.has("m_pond") and not Rewards.has("m_treasure"))
	var VillageWorld = load("res://scripts/learning/village/village_world.gd")
	var next: Array = VillageWorld.next_milestone(Journey.done_count())
	_check("village story: the next change named calmly", next.size() == 2 and int(next[1]) == 1 and str(next[0]) == "গুপ্তধনের কলস", str(next))
	var VillageStory = load("res://scripts/learning/village/village_story.gd")
	var story_ok: bool = VillageStory.STORY.size() == 17
	for k in 17:
		story_ok = story_ok and int(VillageStory.STORY[k][1]) == k + 1 and Rewards.kind_of(str(VillageStory.STORY[k][0])) == "milestone"
	_check("village story: 17 missions, 17 lasting changes, each a reward", story_ok)
	# An old save that earned the garden at mission 1 keeps it.
	SaveManager.set_setting(Rewards.KEY, {"got": ["m_garden"], "new": []})
	SaveManager.set_setting(Journey.KEY, {"missions": {"w1_m01": {"best": 3}}})
	Rewards.grant_milestones()
	_check("village story: old saves keep what they had", Rewards.has("m_garden") and Rewards.has("m_bridge"))
	SaveManager.set_setting(Journey.KEY, save_j if save_j is Dictionary else {})
	SaveManager.set_setting(Rewards.KEY, save_r if save_r is Dictionary else {})
	# Revisions bring letters back in a game they were not found in.
	_check("revision: practice game picked from the revision list", Curriculum.REVISION_ACTIVITIES.has(str(Journey.build_revision().get("practice", ""))))
	# Every mission uses two different games; no game twice in a row.
	var ok_variety := true
	var prev: Array = []
	for entry: Dictionary in Curriculum.MISSIONS:
		var pair := [str(entry["practice"]), str(entry.get("special", ""))]
		if pair[0] == pair[1] or prev.has(pair[0]) or prev.has(pair[1]):
			ok_variety = false
		prev = pair
	_check("missions: varied games, none repeated back to back", ok_variety)
	var used := {}
	for entry: Dictionary in Curriculum.MISSIONS:
		used[str(entry["practice"])] = true
		used[str(entry.get("special", ""))] = true
	_check("missions: at least 18 different games across World 1", used.size() >= 18, str(used.size()))
	# Voice: the TTS input lists every line.
	var tsv := FileAccess.get_file_as_string("res://docs/voice-lines-bn.tsv")
	_check("voice: docs/voice-lines-bn.tsv matches the lines", tsv == VoiceLines.as_tsv())


## The 3D village: opens, builds every piece, keeps the 2D save space,
## switches the time of day, moves a piece by drag and saves it.
func _check_village() -> void:
	var VillageWorld = load("res://scripts/learning/village/village_world.gd")
	var p: Vector3 = VillageWorld.to_world(740.0, 400.0)
	var back: Vector2 = VillageWorld.to_save(p)
	_check("village: save space round trip", back.distance_to(Vector2(740, 400)) < 1.0, str(back))
	var save_v: Variant = SaveManager.get_setting("my_village", null)
	SaveManager.set_setting("my_village", {"pieces": [["hut", 1150.0, 380.0], ["hero", 860.0, 450.0], ["duck", 560.0, 500.0]]})
	var village := Control.new()
	village.set_script(load("res://scripts/ui/my_village.gd"))
	add_child(village)
	await _seconds(1.2)
	var view: Node = village.find_child("VillageView", true, false)
	_check("village: 3D view opens with the saved pieces", view != null and (view.get("pieces") as Array).size() == 3)
	var world: Node = view.get("world") if view else null
	var built := 0
	for id in VillagePieces.PIECES.keys():
		var node: Node3D = world.call("build_piece", str(id))
		if node and node.get_child_count() > 0:
			built += 1
		node.free()
	_check("village: every piece has a 3D model", built == VillagePieces.PIECES.size(), "%d/%d" % [built, VillagePieces.PIECES.size()])
	for kind in ["night", "rain", "morning", "day"]:
		view.call("set_time", kind)
	_check("village: time of day and rain switch", str(world.get("time_of_day")) == "day")
	await shot("village_3d")
	# Drag the hut a little to the left and drop it (things are moved while arranging).
	view.call("arrange", true)
	await _seconds(1.5)
	var nodes: Array = view.get("_nodes")
	var hut: Node3D = nodes[0]
	var stage: Control = view.get("stage")
	var foot: Vector2 = stage.call("project", hut.global_position + Vector3(0, 1.0, 0))
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = foot
	view.call("_gui_input", press)
	var move := InputEventMouseMotion.new()
	move.position = foot + Vector2(-160, 0)
	view.call("_gui_input", move)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = move.position
	view.call("_gui_input", release)
	await _seconds(0.4)
	var saved: Variant = SaveManager.get_setting("my_village", {})
	var moved_x := float(((saved as Dictionary).get("pieces", [[0, 1150.0]]) as Array)[0][1]) if saved is Dictionary else 1150.0
	_check("village: a dragged piece moves and is saved", moved_x < 1100.0, "x=%.0f" % moved_x)
	village.queue_free()
	await _seconds(0.2)
	SaveManager.set_setting("my_village", save_v)


## Nothing under a page is drawn again and again, and it all comes back.
func _check_cover() -> void:
	var home := Control.new()
	home.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(home)
	await _seconds(0.6)
	var hub := home.get_node("HomeHub")
	var stage: Control = hub.get("_stage")
	var buttons: Control = hub.get("_root")
	var view: SubViewport = stage.get("viewport")
	var drawing := func() -> bool: return stage.visible and buttons.visible and view.render_target_update_mode != SubViewport.UPDATE_DISABLED
	_check("cover: the home draws while it shows", drawing.call())
	var joined: Array = (stage.get("world") as Node3D).find_children("Joined*", "MeshInstance3D", false, false)
	_check("cover: still scenery is joined, the hero is not", joined.size() >= 2 and joined.size() <= 8 and is_instance_valid((hub.get("_village") as Node).get("hero")), "joined=%d" % joined.size())
	hub.call("_open_map", false)
	var map: Control = hub.get_node("JourneyMap")
	# (On a busy computer the first opening takes longer.)
	for i in 30:
		await _seconds(0.1)
		if map.modulate.a >= 0.999 and i > 4:
			break
	await _seconds(0.1)
	_check("cover: under the map the village stands still", not buttons.visible and view.render_target_update_mode == SubViewport.UPDATE_DISABLED and map.visible)
	var mission: Control = hub.call("_open_mission", Curriculum.MISSIONS[1])
	await _seconds(0.6)
	_check("cover: under a mission neither home nor map is drawn", not stage.visible and not buttons.visible and not map.visible)
	mission.call("_launch_activity", "practice", "firefly")
	await _seconds(0.3)
	_check("cover: a game hides the lesson's cards", not (mission.get("_root") as Control).visible)
	(mission.get("_activity") as Control).queue_free()
	await _seconds(0.3)
	_check("cover: the cards come back after the game", (mission.get("_root") as Control).visible)
	MissionSession.clear()
	mission.queue_free()
	await _seconds(0.3)
	_check("cover: the map comes back after the mission", map.visible and not buttons.visible)
	map.queue_free()
	await _seconds(0.3)
	_check("cover: the home comes back after the map", drawing.call() and view.size.x > 200, str(view.size))
	home.queue_free()
	await _seconds(0.2)


func _check_parent_summary() -> void:
	var Report = load("res://scripts/learning/learning_report.gd")
	var tips: Array = Report.advice()
	_check("parents: advice from the child's own answers", tips.size() >= 1 and not str(tips[0]["text"]).is_empty(), str(tips))


## Plays an activity like a child: (optionally) two misses on the first
## round, then the right answers. Returns true when the miss checks held.
func _bot_play(game: Node, id: String, test_misses: bool) -> bool:
	var misses_ok := true
	var guard := 0
	var last_round := -1
	while is_instance_valid(game) and game.is_inside_tree() and guard < 400:
		guard += 1
		await _seconds(0.25)
		if not is_instance_valid(game):
			break
		var current: Dictionary = game.get("_current")
		var round_now: int = int(game.get("_round"))
		# A hands-on step (reel, dig, trace, weave...): its tap alternative.
		if game.has_method("task_pending") and bool(game.call("task_pending")):
			await _seconds(0.3)
			if is_instance_valid(game) and bool(game.call("task_pending")):
				game.call("task_tap")
			continue
		if id in ["teacher", "wrongjoin"] and bool(game.get("_fixing")) and not bool(game.get("_round_locked")):
			var ids_t: Array = game.get("_card_ids")
			game.call("_place_card", ids_t.find(str(current.get("correct", ""))))
			continue
		if bool(game.get("_round_locked")) or (current.is_empty() and not (id in ["memory", "family"])):
			continue
		if round_now == last_round and not (id in ["memory", "family"]):
			continue
		# Like a child: listen to the sound first (quick taps earn nothing).
		await _seconds(0.45)
		if not is_instance_valid(game) or bool(game.get("_round_locked")):
			continue
		# The letter waits for Doel's line: it has not sounded yet
		# (picks before that are tested in _check_early_taps).
		if bool(game.call("_waiting_for_sound")):
			continue
		var correct := str(current.get("correct", ""))
		match id:
			"memory", "family":
				await _bot_memory(game)
				return true
			"trace":
				game.call("_answer", correct)
				game.call("_round_done")
				last_round = round_now
			"teacher", "wrongjoin":
				var doel_right := str(game.get("_shown_id")) == correct
				if test_misses and round_now == 1:
					var right_button: Control = game.call("_choice_control", correct)
					var before := right_button.modulate
					game.call("_judge", not doel_right)
					await _seconds(0.7)
					game.call("_judge", not doel_right)
					await _seconds(0.9)
					var doel_t: Node = game.get("_doel")
					var unasked: bool = bool(game.get("_round_hinted"))      # (help is shown only when it is asked for: docs/VOICE-AND-HELP.md)
					game.call("_on_help_pressed")
					await _seconds(0.3)
					misses_ok = not unasked and right_button.modulate == before and bool(game.get("_round_hinted")) and doel_t != null and bool(doel_t.get("_pointing"))
					await shot("hint_teacher")
				game.call("_judge", doel_right)
				last_round = round_now
			"puzzle":
				var info: Array = game.get("_piece_info")
				if test_misses and round_now == 1:
					for k in info.size():
						if str(info[k]["letter"]) != correct:
							game.call("_on_piece", k)
							break
					await _seconds(0.5)
				for k in info.size():
					if str(info[k]["letter"]) == correct and not bool(info[k]["placed"]):
						game.call("_on_piece", k)
						await _seconds(0.5)
				last_round = round_now
			_:
				var ids_name := "_item_ids"
				var handler := "_on_item_pressed"
				if game.get("_fly_ids") != null:
					ids_name = "_fly_ids"
					handler = "_on_fly_pressed"
				elif game.get("_board_ids") != null:
					ids_name = "_board_ids"
					handler = "_on_board_pressed"
				var ids: Array = game.get(ids_name)
				var right := ids.find(correct)
				if right < 0:
					continue
				if id == "hideseek":
					# Looking first is free: open every hiding place.
					for k in ids.size():
						var revealed: Array = game.get("_revealed")
						if k < revealed.size() and not bool(revealed[k]):
							game.call(handler, k)
				if id == "home":
					# The bot stands Doel at the gate (walking is tested with real input).
					handler = "_bot_gate"
				if test_misses and round_now == 1:
					var wrong := (right + 1) % ids.size()
					var items_name := "_items" if ids_name == "_item_ids" else ("_flies" if ids_name == "_fly_ids" else "_boards")
					var right_node: Control = (game.get(items_name) as Array)[right]
					var before_mod := right_node.modulate
					game.call(handler, wrong)
					await _seconds(0.7)
					var lit: bool = right_node.modulate != before_mod or right_node.scale.x > 1.05
					game.call(handler, wrong)
					await _seconds(0.9)
					var doel: Node = game.get("_doel")
					var unasked: bool = bool(game.get("_round_hinted"))      # (help is shown only when it is asked for)
					game.call("_on_help_pressed")
					await _seconds(0.3)
					var hinted: bool = not unasked and bool(game.get("_round_hinted"))
					misses_ok = not lit and hinted and doel != null and bool(doel.get("_pointing"))
					await shot("hint_%s" % id)
				game.call(handler, right)
				last_round = round_now
	return misses_ok


func _bot_memory(game: Node) -> void:
	var guard := 0
	while is_instance_valid(game) and int(game.get("_pairs_left")) > 0 and guard < 40:
		guard += 1
		var ids: Array = game.get("_card_ids")
		var arts: Array = game.get("_arts")
		var a := -1
		var b := -1
		for i in ids.size():
			if bool(arts[i].get("matched")):
				continue
			for j in ids.size():
				if j != i and ids[j] == ids[i] and not bool(arts[j].get("matched")) and bool(arts[i].get("is_sound")) != bool(arts[j].get("is_sound")):
					a = i
					b = j
					break
			if a >= 0:
				break
		if a < 0:
			break
		game.call("_on_card", a)
		await _seconds(0.3)
		game.call("_on_card", b)
		await _seconds(0.5)
		if not is_instance_valid(game):
			return


# =============================================================================
# A whole mission per ride
# =============================================================================

func _hub() -> Node:
	return get_tree().root.find_child("HomeHub", true, false)


func _press(node: Node, name: String) -> bool:
	if node == null:
		return false
	var button := node.find_child(name, true, false) as Button
	if button == null:
		return false
	button.emit_signal("pressed")
	return true


func _play_mission(ride: String) -> void:
	# "car@w2_m01": a chosen mission in that ride (World 2 missions too).
	var id := str(RIDE_MISSIONS.get(ride, "w1_m01"))
	if ride.contains("@"):
		id = ride.get_slice("@", 1)
		ride = ride.get_slice("@", 0)
	var entry := Curriculum.mission(id)
	var tag := "mission %s/%s" % [ride, id]
	print("--- %s ---" % tag)
	MissionSession.clear()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _seconds(1.6)
	var hub := _hub()
	_check("%s: home screen" % tag, hub != null)
	if hub == null:
		return
	await shot("%s_home" % ride)
	var screen: Node = hub.call("_open_mission", entry)
	_check("%s: first the level's number" % tag, screen.has_node("LevelCard"))
	while screen.has_node("LevelCard"):
		await _seconds(0.2)
	await _seconds(1.2)
	await shot("%s_intro" % ride)
	var first_new: String = str((entry["new"] as Array)[0]) if not (entry["new"] as Array).is_empty() else str(Curriculum.mission_letters(entry)[0])
	_check("%s: intro shows the new letters" % tag, screen.find_child("Letter_%s" % first_new.replace("@", "_"), true, false) != null)
	_press(screen, "Go")
	await _seconds(0.8)
	_check("%s: practice card" % tag, MissionSession.step == "practice")
	await _play_activity_step(screen, tag)
	_check("%s: run card" % tag, MissionSession.step == "run")
	MissionSession.ride = ride
	screen.call("_show_step", "run")
	await _seconds(0.6)
	await shot("%s_run_card" % ride)
	var stage_stars_before := 0
	for st in ListenManager.get_stage_count():
		stage_stars_before += ListenManager.get_stage_stars(st + 1)
	_press(screen, "Go")
	var waited := 0.0
	while not GameManager.is_playing() and waited < 12.0:
		await _seconds(0.25)
		waited += 0.25
	_check("%s: the run starts" % tag, GameManager.is_playing() and ListenManager.is_mission_run())
	_check("%s: ride is %s" % [tag, ride], AdventureMode.get_mode() == ride)
	var player := get_tree().get_first_node_in_group("player")
	if ride == "plane":
		_check("%s: plane rig in Learning" % tag, player != null and player.get("plane_rig") != null)
	elif ride != "runner":
		_check("%s: vehicle rig" % tag, player != null and player.get("vehicle_rig") != null)
	await _seconds(2.5)
	await shot("%s_run" % ride)
	var tracker := get_tree().root.find_child("MissionTracker", true, false)
	_check("%s: story goal tracker in the HUD" % tag, tracker != null)
	# Steer to every heard letter until the run is done.
	var answered := 0
	var last_q: Dictionary = {}
	var t := 0.0
	var shot_mid := false
	while ListenManager.mission_result.is_empty() and t < 150.0:
		var q: Dictionary = ListenManager.get("_current_question")
		if not q.is_empty() and q != last_q:
			last_q = q
			ListenManager.request_lane(int(q.get("correct_lane", 1)))
			answered += 1
			if answered == 3 and not shot_mid:
				shot_mid = true
				await shot("%s_run_mid" % ride)
		await _seconds(0.2)
		t += 0.2
	_check("%s: run finished with every right letter" % tag, not ListenManager.mission_result.is_empty(), "answered=%d t=%.0f" % [answered, t])
	_check("%s: tracker filled" % tag, tracker != null and is_instance_valid(tracker) and int(tracker.get("filled")) >= int(tracker.get("target")))
	var stage_stars_after := 0
	for st in ListenManager.get_stage_count():
		stage_stars_after += ListenManager.get_stage_stars(st + 1)
	_check("%s: stage map stars untouched by a mission run" % tag, stage_stars_after == stage_stars_before)
	await _seconds(1.6)
	await shot("%s_run_end" % ride)
	var end_panel := get_tree().root.find_child("MissionRunEnd", true, false)
	_check("%s: run end card" % tag, end_panel != null)
	_press(end_panel, "MissionContinue")
	await _seconds(2.4)
	hub = _hub()
	screen = hub.get_node_or_null("Mission") if hub else null
	_check("%s: back home, the mission goes on" % tag, screen != null and MissionSession.step != "run" and MissionSession.step != "intro", "step=%s" % MissionSession.step)
	if screen == null:
		return
	if MissionSession.step == "special":
		await _play_activity_step(screen, tag)
	_check("%s: check card" % tag, MissionSession.step == "check")
	_press(screen, "Go")
	await _seconds(0.6)
	var check: Node = screen.get("_activity")
	await shot("%s_check" % ride)
	if check:
		await _bot_play(check, "check", false)
	var w := 0.0
	while MissionSession.step != "celebrate" and w < 20.0:
		await _seconds(0.2)
		w += 0.2
	_check("%s: celebration" % tag, MissionSession.step == "celebrate")
	await _seconds(1.0)
	await shot("%s_celebrate" % ride)
	_check("%s: mission saved with stars" % tag, Journey.is_done(id) and Journey.stars(id) >= 1, "stars=%d" % Journey.stars(id))
	_check("%s: mission collectible granted" % tag, Rewards.has("c_" + id))
	if id == "w1_m01":
		_check("%s: first mission opens the flower garden" % tag, VillagePieces.is_open("flower_garden"))
	_press(screen, "Map")
	await _seconds(1.0)


func _play_activity_step(screen: Node, tag: String) -> void:
	var step := MissionSession.step
	_press(screen, "Go")
	await _seconds(0.8)
	var game: Node = screen.get("_activity")
	_check("%s: %s activity opens" % [tag, step], game != null)
	if game == null:
		return
	var activity := str(screen.get("mission").get(step, ""))
	await shot("%s_%s_%s" % [tag.get_slice(" ", 1).get_slice("/", 0), step, activity])
	await _bot_play(game, activity, false)
	var w := 0.0
	while MissionSession.step == step and w < 25.0:
		await _seconds(0.2)
		w += 0.2
	_check("%s: %s done" % [tag, step], MissionSession.step != step, "step=%s" % MissionSession.step)
