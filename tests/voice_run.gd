extends Node
## The voices in the real run (docs/VOICE-AND-HELP.md): the ear of voice_check listens while a child runs for the very first time (the hand shows how to steer, Doel speaks, letters are called). In the third gate it is
## wrong. Before the gate the letter must have been heard. godot --path . res://tests/voice_run.tscn (needs a window)   VR_PAUSE=1: stopped three times in the middle of a voice   VR_LANES=3: with three paths the hand comes that shows how to steer

const Ear = preload("res://tests/voice_ear.gd")
var _clock := 0.0
var _asked := {}
var _results: Array = []
var _bad: Array = []


func _ready() -> void:
	_go.call_deferred()


func _process(delta: float) -> void:
	_clock += delta


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _go() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for one in ["home", "mission", "map"]:
		preload("res://scripts/learning/tutorial.gd").mark(one)
	SaveManager.set_setting("letters_tutorial_done", false)
	preload("res://scripts/learning/tutorial.gd").force_on = true      # (in a test nothing is shown for the first time unless it is asked for)
	var ear := Ear.new()
	root.add_child(ear)
	ear.set("level", "run")
	ear.set("step", "run")
	var said: Array = []
	ListenManager.question_changed.connect(func(q: Dictionary) -> void:
		if not q.is_empty():
			_asked = q)
	ListenManager.answer_result.connect(func(ok: bool, _a: int, _b: int) -> void: _results.append(ok))
	ListenManager.mission_run = {"id": "s1_l01", "title": "", "kind": "bridge", "focus": ["01_alif", "02_ba"], "earlier": [], "config": {"lanes": int(OS.get_environment("VR_LANES")) if OS.has_environment("VR_LANES") else 2, "correct_needed": 5, "speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.3}}
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 1
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.apply_menu_setup("", GameManager.current_difficulty_id, GameManager.current_player_variant)
	preload("res://scripts/adventure/adventure_mode.gd").set_mode("runner")
	SceneManager.change_scene("res://scenes/game.tscn")
	var last := {}
	var begin := _clock
	var n := 0
	while _results.size() < 5 and _clock - begin < 75.0:
		await get_tree().process_frame
		if get_tree().paused or not GameManager.is_playing():
			for one in root.find_children("*", "Button", true, false):
				if one.name in ["Go", "Start"] and one.is_visible_in_tree():
					one.pressed.emit()
		if _asked.is_empty() or _asked == last or not GameManager.is_playing():
			continue
		last = _asked
		n += 1
		if OS.has_environment("VR_PAUSE") and n in [1, 2, 4]:      # (stopped in the middle of the letter, or of Doel's words, and on again)
			await _wait(1.9 if n == 1 else 0.35)
			var on: bool = ListenManager.speech.is_on()
			GameManager.pause_game()
			await get_tree().create_timer(2.5, true).timeout
			print("PAUSED at gate %d: a voice was on: %s, goes on behind the pause: %s" % [n, on, ListenManager.speech.is_on()])
			GameManager.resume_game()
		await _wait(6.5 if n == 1 else 2.0)          # (at the first gate it does not know how to steer: the hand comes)
		var lane := int(_asked["correct_lane"])
		if n == 3:
			lane = 0 if lane != 0 else 1
		get_tree().get_first_node_in_group("player").call("move_to_lane", lane)
	for row: Array in ear.get("rows"):
		if Ear.FAULTS.has(str(row[4])) and not (OS.has_environment("VR_PAUSE") and str(row[4]) == "cut"):      # (who stops the game stops the letter: it is said anew afterwards)
			_bad.append(row)
			print("FAULT ", row)
	for row: Array in ear.get("rows"):
		print("  ", row)
	print("voice_run: %d passed, %d failed (%d gates)" % [int(_results.size() >= 4) + int(_bad.is_empty()), int(_results.size() < 4) + int(not _bad.is_empty()), _results.size()])
	get_tree().quit(int(not _bad.is_empty() or _results.size() < 4))
