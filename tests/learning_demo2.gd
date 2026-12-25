extends "res://tests/learning_world_check.gd"
## A short tour of the upgraded Learning games and the 3D village, for the
## demo video and screenshots (not part of the game; left out of every
## export). Uses the check's bots. Run in a window:
##   LEARN_SHOTS=<dir> godot --rendering-method gl_compatibility --path . \
##     --resolution 1280x720 res://tests/learning_demo2.tscn [--write-movie x.avi --fixed-fps 30]

const POOL: Array[String] = ["02_ba", "03_ta", "04_tha", "05_jim", "07_kha", "24_mim", "23_lam"]


func _run() -> void:
	_shots_dir = OS.get_environment("LEARN_SHOTS")
	if not _shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots_dir)
	SaveManager.set_setting("letters_tutorial_done", true)
	PlayTime.set_limit_minutes(0)
	AgePreset.set_age("6-7")
	if not HeroProfile.is_created():
		HeroProfile.save_profile("", 0, "আয়েশা")
	await _game("fishing", 3, true, 1.0)
	await _game("treasure", 3, false, 0.6)
	await _village()
	await _dots_drag()
	await _game("detective", 2, false, 0.4)
	await _game("train", 3, false, 0.6)
	await _game("rainbow", 3, false, 0.5)
	await _game("balloon", 2, false, 0.4)
	await _game("nest", 2, false, 0.4)
	await _game("cloud", 2, false, 0.4)
	await _game("teacher", 2, false, 0.4)
	await _parents()
	get_tree().quit()


func _make(id: String, rounds: int) -> Node:
	var ms := load("res://scripts/learning/mission_screen.gd")
	var game := Control.new()
	game.set_script(load(str(ms.ACTIVITIES[id])))
	game.set("pool_override", POOL)
	game.set("mission_mode", true)
	game.set("rounds_total", rounds)
	game.set("intro_line", "act_%s" % id)
	game.set("activity_id", id)
	add_child(game)
	return game


func _game(id: String, rounds: int, misses: bool, linger: float) -> void:
	var done: Array = []
	var game := _make(id, rounds)
	game.connect("finished", func(r: Dictionary) -> void: done.append(r))
	await _seconds(1.6)
	await shot("game_%s" % id)
	await _bot_play(game, id, misses)
	var w := 0.0
	while done.is_empty() and w < 20.0:
		await _seconds(0.2)
		w += 0.2
	await _seconds(linger)


func _village() -> void:
	var Rewards2 = load("res://scripts/learning/rewards.gd")
	for id in ["m_garden", "m_pond", "m_house", "m_orchard", "m_ghat", "m_playground", "lantern_post", "firefly_jar", "bird_house", "swing"]:
		Rewards2.grant(id)
	SaveManager.set_setting("my_village", {"pieces": [["mango_tree", 980.0, 330.0], ["hut", 1150.0, 380.0], ["hero", 860.0, 450.0],
		["hen", 700.0, 470.0], ["duck", 560.0, 500.0], ["haystack", 1300.0, 300.0], ["letter:02_ba", 760.0, 380.0],
		["lantern_post", 640.0, 330.0], ["cow", 300.0, 300.0], ["fence", 1050.0, 520.0], ["firefly_jar", 900.0, 520.0]]})
	var village := Control.new()
	village.set_script(load("res://scripts/ui/my_village.gd"))
	add_child(village)
	await _seconds(2.0)
	var view: Node = village.find_child("VillageView", true, false)
	view.call("set_time", "morning")
	await _seconds(2.5)
	await shot("village_morning")
	view.call("set_time", "day")
	await _seconds(2.5)
	await shot("village_day")
	# The hero walks where the child taps.
	var stage: Control = view.get("stage")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = stage.call("project", Vector3(4.0, 0, 3.0))
	view.call("_gui_input", tap)
	tap = tap.duplicate()
	tap.pressed = false
	view.call("_gui_input", tap)
	await _seconds(3.0)
	# Drag the haystack somewhere else.
	var nodes: Array = view.get("_nodes")
	var hay: Node3D = nodes[5]
	view.call("arrange", true)
	await _seconds(1.5)
	var from: Vector2 = stage.call("project", hay.global_position + Vector3(0, 0.8, 0))
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = from
	view.call("_gui_input", press)
	for k in 30:
		var move := InputEventMouseMotion.new()
		move.position = from.lerp(from + Vector2(-420, 120), float(k + 1) / 30.0)
		view.call("_gui_input", move)
		await _seconds(0.04)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = from + Vector2(-420, 120)
	view.call("_gui_input", up)
	await _seconds(1.5)
	view.call("set_time", "evening")
	await _seconds(2.5)
	await shot("village_evening")
	view.call("set_time", "night")
	await _seconds(3.0)
	await shot("village_night")
	view.call("set_time", "rain")
	await _seconds(3.0)
	await shot("village_rain")
	village.queue_free()
	await _seconds(0.3)


## The dot builder, played by dragging the card onto the slate.
func _dots_drag() -> void:
	var done: Array = []
	var game := _make("dots", 2)
	game.connect("finished", func(r: Dictionary) -> void: done.append(r))
	await _seconds(1.6)
	await shot("game_dots")
	for r in 2:
		await _seconds(0.6)
		var current: Dictionary = game.get("_current")
		var ids: Array = game.get("_item_ids")
		var index := ids.find(str(current.get("correct", "")))
		var item: Control = (game.get("_items") as Array)[index]
		game.set("_drag_index", index)
		game.set("_drag_from", item.position)
		game.set("_drag_moved", true)
		var target: Rect2 = game.get("drag_target")
		var start := item.position
		for k in 24:
			item.position = start.lerp(target.get_center() - item.size * 0.5 + Vector2(60, 40), float(k + 1) / 24.0)
			await _seconds(0.03)
		game.set("_drag_index", -1)
		game.call("_drop", index)
		await _seconds(2.4)
	var w := 0.0
	while done.is_empty() and w < 10.0:
		await _seconds(0.2)
		w += 0.2


func _parents() -> void:
	var report := Control.new()
	report.set_script(load("res://scripts/ui/parent_report.gd"))
	add_child(report)
	await _seconds(0.6)
	if report.has_method("_on_gate_choice"):
		report.call("_on_gate_choice", true)
	await _seconds(2.0)
	await shot("parents_summary")
	await _seconds(2.0)
