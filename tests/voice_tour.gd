extends "res://tests/premium_demo.gd"
## The owner's check of every recorded Bangla line (not part of the game;
## left out of every export): each of Doel's lines plays on the screen where
## the game uses it, with a caption that gives its number, ID and when it
## plays. TOUR_PART picks one video: 1 the map, intros, letters, steps,
## celebration and the other screens; 2 the games' lines; 3-5 every
## mission's start and end line (World 1-2, 3-4, 5-7). Run in a window:
##   TOUR_PART=1 xvfb-run -a godot --rendering-method gl_compatibility --path . \
##     --resolution 1280x720 res://tests/voice_tour.tscn --write-movie part1.avi --fixed-fps 30
## With TOUR_SHOTS=<dir> it saves one still per line instead (the screen with
## Doel's bubble), for a video made of the stills and the recordings.
## Prints "TOUR <part> <seconds> <id>" for each line. Saves are put back.

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _caption: Label
var _rows: Dictionary = {}       # id -> [id, text, where]
var _order: Array[String] = []   # every line, in the voice list's order
var _said: Dictionary = {}
var _part: int = 1
var _start_frame: int = 0
var _fps: float = 20.0
var _shots: String = ""


func _run() -> void:
	_fps = float(OS.get_environment("TOUR_FPS")) if not OS.get_environment("TOUR_FPS").is_empty() else 20.0
	_shots = OS.get_environment("TOUR_SHOTS")
	_part = int(OS.get_environment("TOUR_PART")) if not OS.get_environment("TOUR_PART").is_empty() else 1
	for row: Array in VoiceLines.all_lines():
		_rows[str(row[0])] = row
		_order.append(str(row[0]))
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	SaveManager.set_setting("letters_tutorial_done", true)
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	_fresh_saves()
	_make_caption()
	_start_frame = Engine.get_process_frames()
	match _part:
		1:
			await _part_general()
		2:
			await _part_games()
		3:
			await _part_missions(["w1", "w2", "revision"])
		4:
			await _part_missions(["w3", "w4"])
		5:
			await _part_missions(["w5", "w6", "w7"])
	VoiceLines.stop()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	print("voice_tour: part %d done, %d lines" % [_part, _said.size()])
	get_tree().quit()


func _fresh_saves() -> void:
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.reload()
	MissionSession.clear()


func _make_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 120
	get_tree().root.add_child.call_deferred(layer)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.08, 0.1, 0.16, 0.86), Color("F2C14E"), 3, 16, 10))
	panel.position = Vector2(16, 1004)
	layer.add_child(panel)
	_caption = KidUI.make_label("", 30, Color.WHITE)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.custom_minimum_size = Vector2(1860, 0)
	panel.add_child(_caption)
	await get_tree().process_frame


func _now() -> float:
	return float(Engine.get_process_frames() - _start_frame) / float(_fps)


## One line on the screen in view: Doel says it (with its recording), the
## caption says which line it is; waits for the recording to end.
func _line(doel: Node, id: String, letter_id: String = "") -> void:
	if not _rows.has(id):
		push_warning("voice_tour: no line " + id)
		return
	var number := _order.find(id) + 1
	_caption.text = "%d/%d  ·  %s  ·  %s" % [number, _order.size(), id, str(_rows[id][2])]
	print("TOUR %d %.1f %s" % [_part, _now(), id])
	_said[id] = true
	await _seconds(0.25)
	var length := 0.0
	if doel and is_instance_valid(doel):
		doel.call("say", id, letter_id, 1.0)
		length = _length(id)
	else:
		length = VoiceLines.play(id)
	if not _shots.is_empty():
		# Stills for the video: the screen as the line starts, saved with its
		# number; the recording is laid under it afterwards.
		await _seconds(0.7)
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.save_png("%s/%03d_%s.png" % [_shots, number, id])
		return
	await _seconds(maxf(length, 2.0) + 0.6)


func _length(id: String) -> float:
	var path := VoiceLines.DIR + id + ".ogg"
	if not ResourceLoader.exists(path):
		return 0.0
	return (load(path) as AudioStream).get_length()


func _mission_screen(m: Dictionary, step: String, results: Dictionary = {}) -> Control:
	MissionSession.clear()
	MissionSession.start(m, [])
	for key in results.keys():
		MissionSession.results[key] = results[key]
	MissionSession.step = step
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", m)
	get_tree().root.add_child(screen)
	await _seconds(0.5)
	# The tour speaks now: the screen's own lines and timers stand still.
	MissionSession.step = "tour"
	VoiceLines.stop()
	return screen


func _close(node: Node) -> void:
	VoiceLines.stop()
	if node and is_instance_valid(node):
		node.queue_free()
	MissionSession.clear()
	await _seconds(0.4)


# -----------------------------------------------------------------------------
# Part 1: the map, intros, letters, the mission's steps, the celebration,
# the games' answers, My Qaida and the goodbye.
# -----------------------------------------------------------------------------

func _part_general() -> void:
	# The map, from the home's road gate.
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _seconds(2.0)
	var hub := get_tree().root.find_child("HomeHub", true, false) as Control
	_root_of = hub.get("_root") as Control
	var gate: Control = (hub.get("_badges") as Dictionary)["road"]
	await tap(gate.position + Vector2(59, 59))
	await _seconds(2.0)
	hub.get_node("Worlds").call("_on_go")
	await _seconds(1.2)
	VoiceLines.stop()
	var map := hub.get_node_or_null("JourneyMap") as Control
	var map_doel: Node = map.get("_doel") if map else null
	for id in ["journey_hello", "journey_next", "journey_revision", "w2_hello", "w3_hello",
			"w4_hello", "w5_hello", "w6_hello", "w7_hello",
			"surprise_rainbow", "surprise_butterflies", "surprise_flowers", "surprise_fireflies", "surprise_kites"]:
		await _line(map_doel, id)
	await _close(map)
	await _close(menu)
	# World 1's first mission: the letters' intro and every letter's name.
	var w1 := await _mission_screen(Curriculum.MISSIONS[0], "intro")
	var doel: Node = w1.get("_doel")
	for id in ["intro_new_letters", "intro_tap_letter", "intro_review"]:
		await _line(doel, id)
	for letter: Dictionary in ListenManager.get_all_letters():
		await _line(doel, "letter_%s" % letter["id"])
	# The mission's steps: practice, the ride, the special game, the check.
	for id in ["practice_start", "run_start", "special_start", "check_start"]:
		await _line(doel, id)
	for id in ["run_bridge", "run_delivery", "run_treasure", "run_fireflies", "run_plane", "run_festival"]:
		await _line(doel, id)
	await _close(w1)
	# World 2: the letters' forms.
	var w2 := await _mission_screen(Curriculum.mission("w2_m01"), "intro")
	doel = w2.get("_doel")
	for id in ["intro_forms", "form_initial", "form_medial", "form_final"]:
		await _line(doel, id)
	await _close(w2)
	# World 3: the muqatta'at.
	var w3 := await _mission_screen(Curriculum.mission("w3_m01"), "intro")
	doel = w3.get("_doel")
	for id in ["intro_mq", "intro_mq_tap"]:
		await _line(doel, id)
	await _close(w3)
	# World 4, 5, 7: the harakat marks; World 6: the words.
	for pair in [["w4_m01", ["mark_fatha", "mark_kasra", "mark_damma"]],
			["w5_m01", ["mark_fathatan", "mark_kasratan", "mark_dammatan"]],
			["w6_m01", ["intro_word_tap"]],
			["w7_m01", ["mark_khari_fatha", "mark_khari_kasra", "mark_ulta_pesh"]]]:
		var screen := await _mission_screen(Curriculum.mission(str(pair[0])), "intro")
		for id: String in pair[1]:
			await _line(screen.get("_doel"), id)
		await _close(screen)
	# The celebration and what comes with it.
	var done := await _mission_screen(Curriculum.MISSIONS[0], "celebrate", {"check": {"rounds": 5, "mistakes": 0}})
	doel = done.get("_doel")
	for id in ["check_done", "celebrate", "reward_village", "reward_collection", "village_new_area"]:
		await _line(doel, id)
	await _line(doel, "weak_improved", "02_ba")
	for id in ["chapter_done", "world_done", "revision_done", "practice_again"]:
		await _line(doel, id)
	await _close(done)
	# A game's answers and Doel's help.
	var game := await _open_game("fishing")
	doel = game.get("_doel")
	for id in ["right_1", "right_2", "right_3", "try_again_1", "try_again_2", "hint_offer", "hint_point"]:
		await _line(doel, id)
	await _close(game)
	# The teacher's card game.
	game = await _open_game("teacher")
	for id in ["teacher_right", "teacher_fix", "teacher_try"]:
		await _line(game.get("_doel"), id)
	await _close(game)
	# My Qaida and the goodbye card (no Doel on these: the recording plays).
	var qaida := Control.new()
	qaida.set_script(load("res://scripts/learning/my_qaida.gd"))
	get_tree().root.add_child(qaida)
	await _seconds(0.2)
	VoiceLines.stop()
	await _seconds(0.5)
	await _line(null, "qaida_hello")
	await _line(null, "qaida_no_audio")
	await _close(qaida)
	var bye := Control.new()
	bye.set_script(load("res://scripts/ui/goodbye_card.gd"))
	get_tree().root.add_child(bye)
	await _seconds(0.2)
	VoiceLines.stop()
	await _line(null, "goodbye")
	await _close(bye)


## A mini-game with five World 1 letters (its own start line is cut: the
## tour says the line it shows).
func _open_game(id: String) -> Control:
	var game := Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
	var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("rounds_total", 2)
	game.set("activity_id", id)
	game.set("intro_line", "act_%s" % id)
	get_tree().root.add_child(game)
	_game = game
	await _seconds(0.6)
	VoiceLines.stop()
	return game


# -----------------------------------------------------------------------------
# Part 2: every game's start line, in that game, opened from a mission that
# uses it (the World's own line where it has one).
# -----------------------------------------------------------------------------

func _part_games() -> void:
	var places := _game_places()
	for id in _order:
		if not id.begins_with("act_"):
			continue
		if places.has(id):
			var place: Array = places[id]
			var m: Dictionary = place[0]
			var screen := await _mission_screen(m, "intro")
			screen.call("_launch_activity", str(place[1]), str(place[2]))
			await _seconds(0.7)
			var game: Node = screen.get("_activity")
			VoiceLines.stop()
			await _line(game.get("_doel") if game else screen.get("_doel"), id)
			# The next line in a game: join and self-reading.
			if id == "act_join" and game:
				for extra in ["order_rtl", "join_done", "nojoin"]:
					await _line(game.get("_doel"), extra)
			if id == "act_selfread" and game:
				await _line(game.get("_doel"), "selfread_first")
			await _close(screen)
		else:
			# A game no mission opens yet: shown with World 1 letters.
			var base := id.substr(4)
			if MissionScreen.ACTIVITIES.has(base):
				var game := await _open_game(base)
				await _line(game.get("_doel"), id)
				await _close(game)
			else:
				var screen := await _mission_screen(Curriculum.MISSIONS[0], "intro")
				await _line(screen.get("_doel"), id)
				await _close(screen)
	# Lines of these games the tour has not said yet (no game opened them).
	for extra in ["order_rtl", "join_done", "nojoin", "selfread_first"]:
		if not _said.has(extra):
			var screen := await _mission_screen(Curriculum.mission("w2_m01"), "intro")
			await _line(screen.get("_doel"), extra)
			await _close(screen)


## act line -> [mission, step, activity]: the first mission whose practice
## or special game says that line.
func _game_places() -> Dictionary:
	var out := {}
	for id in _order:
		if not id.ends_with("_intro") or not id.begins_with("w"):
			continue
		var m := Curriculum.mission(id.trim_suffix("_intro"))
		if m.is_empty():
			continue
		for step in ["practice", "special"]:
			var activity := str(m.get(step, ""))
			if activity.is_empty() or not MissionScreen.ACTIVITIES.has(activity):
				continue
			var own := "act_%s_%s" % [activity, Curriculum.world_of(m)]
			var line := own if _rows.has(own) else "act_%s" % activity
			if not out.has(line):
				out[line] = [m, step, activity]
	return out


# -----------------------------------------------------------------------------
# Parts 3-5: each mission's start line on its own intro, its end line on its
# own celebration.
# -----------------------------------------------------------------------------

func _part_missions(prefixes: Array) -> void:
	for id in _order:
		if not id.ends_with("_intro"):
			continue
		var mission_id := id.trim_suffix("_intro")
		var wanted := false
		for p: String in prefixes:
			if mission_id == p or mission_id.begins_with(p + "_"):
				wanted = true
		if not wanted:
			continue
		var m := Curriculum.mission(mission_id)
		if m.is_empty():
			continue
		var screen := await _mission_screen(m, "intro")
		await _line(screen.get("_doel"), id)
		await _close(screen)
		var done := await _mission_screen(m, "celebrate", {"check": {"rounds": 5, "mistakes": 0}})
		await _line(done.get("_doel"), "%s_done" % mission_id)
		await _close(done)
		_fresh_saves()
