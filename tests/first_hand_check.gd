extends "res://tests/look_check.gd"
## Batch 08.7: the hand of the first time. In every game that has it: it stands there, it has somewhere to go, it does not go when the child touches an empty place, and it goes for good at the first touch of a thing
## (or the first stroke, where one rubs or pulls). Real touches on the real screen.
##   FH_PART=0/5      godot --headless --path . --resolution 1600x900 res://tests/first_hand_check.tscn


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	Tutorial.force_on = true
	await get_tree().process_frame
	var part := OS.get_environment("FH_PART").split("/") if OS.has_environment("FH_PART") else PackedStringArray(["0", "1"])
	var j := -1
	var seen := {}
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		for step: String in entry["steps"]:
			if not MissionScreen.ACTIVITIES.has(step) or seen.has(step):
				continue
			seen[step] = true
			j += 1
			if j % int(part[1]) != int(part[0]):
				continue
			seed(j)
			Past.fresh()
			Tutorial.reset_all()
			for tour in ["home", "mission", "run", "map"]:
				Tutorial.mark(tour)
			var game := await _open(entry, step)
			if game == null or not is_instance_valid(game.get("_first_hand")):
				continue
			await _touch_it("%s:%s" % [entry["id"], step], game)
	print("first_hand_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _touch_it(name_: String, game: Control) -> void:
	Engine.time_scale = 4.0
	var places: Array = []
	var stroke := PackedVector2Array()
	for k in 60:
		await get_tree().create_timer(0.25).timeout
		if not is_instance_valid(game):
			break
		places = game.call("_first_places")
		stroke = game.call("_first_stroke")
		if k > 12 and (not places.is_empty() or stroke.size() > 1):
			break
	Engine.time_scale = 1.0
	if not is_instance_valid(game) or not is_instance_valid(game.get("_first_hand")):
		check(false, "%s: the hand went by itself" % name_)
		return
	var moving: Variant = game.get("gesture")
	if places.is_empty() and stroke.is_empty():
		var shows: bool = str(game.get_script().resource_path).get_file() in ["mk_meet.gd", "mk_hands.gd", "mk_groups.gd"]      # (a letter comes together by itself: nothing to touch yet)
		check(shows or moving is Control, "%s: the hand has nowhere to go" % name_)
		return
	_mouse(game, Vector2(800, 60), true)
	_mouse(game, Vector2(800, 60), false)
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_instance_valid(game) and is_instance_valid(game.get("_first_hand")), "%s: an empty touch sends the hand away" % name_)
	if stroke.size() > 1:
		_mouse(game, stroke[0], true)
		for k in 6:
			_mouse(game, stroke[0].lerp(stroke[1], (k + 1) / 6.0), true, true)
			await get_tree().process_frame
		_mouse(game, stroke[1], false)
	else:
		var at: Vector2 = (places[0] as Rect2).get_center()
		_mouse(game, at, true)
		await get_tree().process_frame
		_mouse(game, at, false)
	for k in 4:
		await get_tree().process_frame
	check(not is_instance_valid(game) or not is_instance_valid(game.get("_first_hand")), "%s: the hand stays though the child has done it" % name_)
	# Tapping about where nothing is: Doel offers her help at once.
	if not is_instance_valid(game) or bool(game.get("assessment")) or bool(game.get("_round_locked")) or game.get("_help_offered") == true or stroke.size() > 1:
		return
	for k in 4:
		_mouse(game, Vector2(800, 60), true)
		_mouse(game, Vector2(800, 60), false)
	await get_tree().process_frame
	check(not is_instance_valid(game) or game.get("_help_offered") == true, "%s: four empty taps and no help" % name_)


func _mouse(game: Control, at: Vector2, down: bool, moves: bool = false) -> void:
	if not is_instance_valid(game):
		return
	var event: InputEventMouse = InputEventMouseMotion.new() if moves else InputEventMouseButton.new()
	if event is InputEventMouseButton:
		(event as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
		(event as InputEventMouseButton).pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.position = (game.get("_root") as Control).get_global_transform() * at
	event.global_position = event.position
	get_viewport().push_input(event, true)
