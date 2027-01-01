extends "res://tests/audit_questions.gd"
## Batch 06: a child that touches everything. In every step of all 78 levels, in the real screen: wild taps, double taps, strokes that are broken off, the app put away and taken out again, the level left and opened again at
## the same step. Afterwards an ordinary hand plays on: the step has to come to its end (no standing still), and no script may stumble (look for SCRIPT ERROR in the log).
##   MC_PART=0/30  MC_SEED=1  MC_ONLY=s1_l05:check  MC_WILD=8 (seconds of the game)      godot --headless --path . res://tests/monkey_check.tscn

const Bot = preload("res://tests/stage1_bot.gd")
var hand: Node
var _left := 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	var part := OS.get_environment("MC_PART").split("/") if OS.has_environment("MC_PART") else PackedStringArray(["0", "1"])
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	Engine.time_scale = 8.0
	var j := -1
	var later: Array = []                        # (a stage of LATER, when it is switched on: its switch=1)
	for id: String in preload("res://scripts/learning/stage_book.gd").ids().slice(3):
		later.append_array(Curriculum.missions_of(id))
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3 + later:
		for step: String in entry["steps"]:
			if not (MissionScreen.ACTIVITIES.has(step) or step == "check" or later.has(entry) and step != "celebrate" and step != "run" and MissionScreen.scene_of(step).is_empty()):
				continue
			j += 1
			var name_ := "%s:%s" % [entry["id"], step]
			if j % int(part[1]) != int(part[0]) or OS.has_environment("MC_ONLY") and not OS.get_environment("MC_ONLY").split(",").has(name_):
				continue
			seed((int(OS.get_environment("MC_SEED")) if OS.has_environment("MC_SEED") else 1) * 1000 + j)
			await _wild(entry, step, name_)
	print("monkey_check: %d passed, %d failed (left by the wild hand itself: %d)" % [_passed, _failed, _left])
	get_tree().quit(mini(1, _failed))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _mouse(at: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = at
	event.global_position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	get_viewport().push_input(event, true)


func _move(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


## Anywhere but the way out and the cross.
func _spot() -> Vector2:
	var size := get_viewport().get_visible_rect().size
	return Vector2(randf_range(0.02, 0.98) * size.x, randf_range(0.17, 0.98) * size.y)


func _go_wild(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0 / Engine.time_scale)
	var taps := 0
	while (Time.get_ticks_msec() < until or taps < 40) and is_instance_valid(screen):
		taps += 1
		match randi() % 6:
			0, 1, 2:
				var at := _spot()
				_mouse(at, true)
				_mouse(at, false)
				if randf() < 0.4:              # twice on the same place
					_mouse(at, true)
					_mouse(at, false)
			3:                                 # a stroke
				var at := _spot()
				_mouse(at, true)
				for _i in 4:
					at = at.lerp(_spot(), 0.4)
					_move(at)
					await get_tree().process_frame
				_mouse(at, false)
			4:                                 # begun, and the app is put away under the finger
				_mouse(_spot(), true)
				_move(_spot())
				if is_instance_valid(screen):
					screen.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
					screen.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
				_mouse(_spot(), false)
			5:                                 # on the things of the game itself, again and again
				var game: Variant = screen.get("_activity")
				if is_instance_valid(game) and (game as Node).has_method("right_move") and game is MiniGame and int(game.get("_round")) > 0:
					var things := (game as Node).find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c.has_signal("pressed") and (c as Control).is_visible_in_tree() and not str(c.name) in ["Back", "Close"])
					if not things.is_empty():
						var one: Control = things.pick_random()
						var at := one.get_global_rect().get_center()
						for _k in 3:
							_mouse(at, true)
							_mouse(at, false)
		await get_tree().process_frame


func _wild(entry: Dictionary, step: String, name_: String) -> void:
	Past.fresh()
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3]:
		for one: Dictionary in stage:
			if one["id"] == entry["id"]:
				break
			Journey.complete(one, 3)
		if stage.has(entry):
			break
	print("AT ", name_)
	var game := await _open(entry, step)
	if game == null:
		check(false, "%s: nothing opens" % name_)
		return
	var wild := float(OS.get_environment("MC_WILD")) if OS.has_environment("MC_WILD") else 8.0
	if wild > 0.0:
		await _go_wild(wild)
	if MissionSession.step == step:            # left, and opened again at the same place
		game = await _open(entry, step)
		check(game != null, "%s: opens again after it was left" % name_)
		if wild > 0.0:
			await _go_wild(wild * 0.5)
	var t := 0.0
	while t < 260.0 and is_instance_valid(screen) and MissionSession.step == step:
		await _wait(0.4)
		t += 0.4
		var now: Variant = screen.get("_activity") if is_instance_valid(screen) else null
		if is_instance_valid(now) and (now as Node).is_inside_tree() and not (now as Node).is_queued_for_deletion():
			hand.call("play", step, now)
		elif is_instance_valid(screen):
			var go := screen.find_child("Go", true, false) as Button
			if go and go.is_visible_in_tree():
				go.pressed.emit()
	if not is_instance_valid(screen) or not MissionSession.is_active():
		_left += 1
	else:
		check(MissionSession.step != step, "%s: stands still after wild touching" % name_)
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
