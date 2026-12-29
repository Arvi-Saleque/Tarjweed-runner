extends Node
## A continuous tour of the premium prototype for the review video (not part
## of the game; left out of every export): the living village home, the
## World 1 storybook map, the first letter intro, the three mini-games
## played with real finger gestures (pushed in as mouse input), and the
## mission completion. Run in a window:
##   xvfb-run -a godot --rendering-method gl_compatibility --path . --resolution 1600x900 \
##     res://tests/premium_demo.tscn --write-movie demo.avi --fixed-fps 30
## Saves are put back afterwards.

const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")

var _root_of: Control


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_run.call_deferred()


func _seconds(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _to_screen(p: Vector2) -> Vector2:
	return _root_of.get_global_transform() * p if _root_of else p


func _push(event: InputEvent) -> void:
	get_tree().root.push_input(event, true)


func _button(board: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.position = _to_screen(board)
	event.global_position = event.position
	_push(event)


func _move(from: Vector2, to: Vector2, held: bool = true) -> void:
	var event := InputEventMouseMotion.new()
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	event.position = _to_screen(to)
	event.global_position = event.position
	event.relative = _to_screen(to) - _to_screen(from)
	_push(event)


func tap(board: Vector2) -> void:
	_move(board, board, false)
	await get_tree().process_frame
	_button(board, true)
	await get_tree().process_frame
	_button(board, false)
	await _seconds(0.2)


## A slow, finger-like drag (eased, about `time` seconds).
func drag(from: Vector2, to: Vector2, time: float = 1.0) -> void:
	_move(from, from, false)
	await get_tree().process_frame
	_button(from, true)
	await _seconds(0.12)
	var steps := int(time * 30.0)
	var last := from
	for k in range(1, steps + 1):
		var f := float(k) / float(steps)
		f = f * f * (3.0 - 2.0 * f)
		var p := from.lerp(to, f)
		_move(last, p)
		last = p
		await get_tree().process_frame
	await _seconds(0.15)
	_button(to, false)
	await _seconds(0.3)


func rub(area: Rect2, time: float = 2.0) -> void:
	var a := area.get_center() + Vector2(-area.size.x * 0.35, 0)
	var b := area.get_center() + Vector2(area.size.x * 0.35, 0)
	_button(a, true)
	var last := a
	var frames := int(time * 30.0)
	for k in frames:
		var f := 0.5 + 0.5 * sin(float(k) * 0.35)
		var p := a.lerp(b, f) + Vector2(0, 16.0 * sin(float(k) * 0.9))
		_move(last, p)
		last = p
		await get_tree().process_frame
		if not bool(_gesture().get("active")):
			break
	_button(last, false)
	await _seconds(0.3)


var _game: Node


func _gesture() -> Control:
	return _game.get("gesture") as Control if is_instance_valid(_game) else null


func _wait_kind(kinds: Array, limit: float = 6.0) -> bool:
	var waited := 0.0
	while waited < limit:
		var g := _gesture()
		if g and bool(g.get("active")) and str(g.get("kind")) in kinds:
			return true
		await _seconds(0.1)
		waited += 0.1
	return false


func _wait_unlocked(limit: float = 8.0) -> void:
	var waited := 0.0
	while waited < limit and is_instance_valid(_game):
		if not bool(_game.get("_round_locked")) and not (_game.get("_current") as Dictionary).is_empty():
			break
		await _seconds(0.1)
		waited += 0.1


func _correct() -> int:
	var current: Dictionary = _game.get("_current")
	return (_game.get("_item_ids") as Array).find(str(current.get("correct", "")))


func _bubble(index: int) -> Vector2:
	var item: Control = (_game.get("_items") as Array)[index]
	return item.position + item.size * 0.5


# =============================================================================

func _run() -> void:
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	SaveManager.set_setting("letters_tutorial_done", true)
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	# PREMIUM_HERO=<outfit>[:colour] tours with another hero (default: the girl).
	var hero := OS.get_environment("PREMIUM_HERO").split(":")
	if hero[0].is_empty():
		HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	else:
		HeroProfile.call("save_profile", hero[0], int(hero[1]) if hero.size() > 1 else 0, "আরিফ")
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.reload()
	for i in 3:
		Journey.complete(Curriculum.MISSIONS[i], 3 - (i % 2))
	MissionSession.clear()
	# 1 Home: the living village.
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _seconds(7.0)
	var hub := get_tree().root.find_child("HomeHub", true, false) as Control
	_root_of = hub.get("_root") as Control
	var village: Node = hub.get("_village")
	await tap(village.call("hero_screen"))
	await _seconds(2.2)
	await tap(village.call("pond_screen"))
	await _seconds(2.5)
	await tap(village.call("doel_screen"))
	await _seconds(3.0)
	var ride: Control = hub.get("_ride_button")
	await tap(ride.position + ride.size * 0.5)
	await _seconds(2.5)
	await tap(ride.position + ride.size * 0.5)
	await _seconds(1.5)
	# 2 The map, from the road's gate.
	var gate: Control = (hub.get("_badges") as Dictionary)["road"]
	await tap(gate.position + Vector2(59, 59))
	await _seconds(4.0)
	hub.get_node("Worlds").call("_on_go")
	await _seconds(5.0)
	var map := hub.get_node_or_null("JourneyMap") as Control
	if map:
		_root_of = map.get("_root") as Control
		var worlds := map.find_child("Worlds", true, false) as Control
		if worlds:
			await tap(worlds.position + worlds.size * 0.5)
			await _seconds(2.5)
			await tap(worlds.position + worlds.size * 0.5)
			await _seconds(1.0)
		map.queue_free()
	await _seconds(0.5)
	# 3 The first letters, in the maktab.
	_root_of = hub.get("_root") as Control
	MissionSession.clear()
	var screen: Control = hub.call("_open_mission", Curriculum.MISSIONS[0])
	await _seconds(16.0)
	screen.queue_free()
	MissionSession.clear()
	await _seconds(0.5)
	menu.queue_free()
	await _seconds(0.2)
	# 4 The three mini-games, played by finger.
	for id in ["fishing", "treasure", "train"]:
		await _play_game(id)
	# 5 Mission complete.
	MissionSession.clear()
	MissionSession.start(Curriculum.MISSIONS[3], [])
	MissionSession.results["check"] = {"rounds": 5, "mistakes": 0}
	MissionSession.step = "celebrate"
	var done := Control.new()
	done.set_script(MissionScreen)
	done.set("mission", Curriculum.MISSIONS[3])
	get_tree().root.add_child(done)
	await _seconds(11.0)
	MissionSession.clear()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	print("premium_demo: done")
	get_tree().quit()


func _play_game(id: String) -> void:
	var game := Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
	var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("rounds_total", 2)
	game.set("activity_id", id)
	game.set("intro_line", "act_%s" % id)
	var result := {}
	game.connect("finished", func(r: Dictionary) -> void: result = r)
	get_tree().root.add_child(game)
	_game = game
	_root_of = game.get("_root") as Control
	await _seconds(3.0)
	for round_index in 2:
		if not is_instance_valid(game) or not result.is_empty():
			break
		await _wait_unlocked()
		await _seconds(1.6)
		if round_index == 0:
			# One wrong try first (a gentle reaction, no punishment).
			await _choose(id, (_correct() + 1) % 3)
			await _seconds(2.4)
			await _wait_unlocked()
		await _choose(id, _correct())
		await _hands_on()
		var waited := 0.0
		while is_instance_valid(game) and int(game.get("_round")) <= round_index + 1 and result.is_empty() and waited < 12.0:
			if _gesture() and bool(_gesture().get("active")) and str(_gesture().get("kind")) in ["drag", "rub"]:
				await _hands_on()
			await _seconds(0.2)
			waited += 0.2
	var waited_end := 0.0
	while result.is_empty() and is_instance_valid(game) and waited_end < 10.0:
		if _gesture() and bool(_gesture().get("active")) and str(_gesture().get("kind")) in ["drag", "rub"]:
			await _hands_on()
		await _seconds(0.2)
		waited_end += 0.2
	await _seconds(1.0 if not is_instance_valid(game) else 2.5)
	if is_instance_valid(game):
		game.queue_free()
	await _seconds(0.4)


func _choose(id: String, index: int) -> void:
	match id:
		"fishing", "treasure":
			if await _wait_kind(["aim"]):
				await drag(_gesture().get("handle_pos"), _bubble(index) + Vector2(0, 60), 1.3)
		"train":
			var target: Rect2 = _game.get("drag_target")
			await drag(_bubble(index), target.get_center(), 1.4)


func _hands_on() -> void:
	for step in 3:
		if not await _wait_kind(["drag", "rub"], 4.0):
			return
		var g := _gesture()
		await _seconds(0.6)
		if str(g.get("kind")) == "rub":
			await rub(g.get("area"), 2.4)
		else:
			await drag(g.get("handle_pos"), (g.get("target") as Rect2).get_center(), 1.1)
		await _seconds(0.8)
