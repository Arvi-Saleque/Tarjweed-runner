extends "res://tests/monkey_check.gd"
## After a miss the answers change places (docs/VOICE-AND-HELP.md, 5.5): every step of every level is opened, one wrong answer is given, and it is looked at what happens. Written down for each: were they mixed, how many,
## did they really stand elsewhere afterwards, is the right one still there and once only.      MI_PART=0/10  MI_ONLY=s1_l03:three_fish  MI_OUT=<csv>  MI_STAGE=1
## godot --headless --path . res://tests/mix_check.tscn      (a game that does not mix is no fault here: the list is read)

var told_rows: Array[String] = ["level,step,script,kind,missed,mixed,moved,right_still_there,note"]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	OS.set_environment("S1_MISS", "1")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	_guesser()
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	Engine.time_scale = 6.0
	AudioServer.playback_speed_scale = 6.0
	var part := OS.get_environment("MI_PART").split("/") if OS.has_environment("MI_PART") else PackedStringArray(["0", "1"])
	var only := OS.get_environment("MI_ONLY").split(",", false)
	var j := -1
	for id: String in preload("res://scripts/learning/stage_book.gd").ids():
		for entry: Dictionary in Curriculum.missions_of(id):
			if OS.has_environment("MI_STAGE") and str(entry["id"]).substr(1, 1) != OS.get_environment("MI_STAGE"):
				continue
			for step: String in entry["steps"]:
				var path := MissionScreen.path_of(step)
				if step in ["run", "celebrate", "check"] or not MissionScreen.scene_of(step).is_empty() or path == MissionScreen.ACTIVITIES["firefly"] and step != "firefly":
					continue
				j += 1
				var name_ := "%s:%s" % [entry["id"], step]
				if j % int(part[1]) != int(part[0]) or not only.is_empty() and not only.has(name_):
					continue
				seed(j)
				await _try(entry, step, path)
	if OS.has_environment("MI_OUT"):
		FileAccess.open(OS.get_environment("MI_OUT"), FileAccess.WRITE).store_string("\n".join(told_rows) + "\n")
	else:
		print("\n".join(told_rows))
	print("mix_check: %d passed, %d failed, %d games" % [_passed, _failed, told_rows.size() - 1])
	get_tree().quit(mini(1, _failed))


## A finger that knows nothing and only touches place 1, then 2, then 3: when nothing moves it is right after three touches at the latest, half of the time with the second. With the mixing it must do no better than chance.
func _guesser() -> void:
	seed(7)
	var second := 0
	var never := 0
	for k in 6000:
		var right := randi_range(1, 2)                 # (the first touch was wrong)
		for touch in [1, 2]:
			right = MiniGame.mix_order(3)[right]
			if right == touch:
				second += int(touch == 1)
				break
			never += int(touch == 2)
	print("a finger that only guesses: second touch right %.2f (0.50 without mixing), three touches not enough %.2f (0.00 without)" % [second / 6000.0, never / 6000.0])
	check(second / 6000.0 < 0.40 and never / 6000.0 > 0.3, "touching one place after the other brings nothing")


func _try(entry: Dictionary, step: String, path: String) -> void:
	Past.fresh()
	var game := await _open(entry, step)
	if game == null or not game is MiniGame:
		told_rows.append("%s,%s,%s,,,,,,not a game" % [entry["id"], step, path.get_file()])
		return
	var t := 0.0
	var missed := false
	var before := {}
	var faces := ""
	while t < 60.0 and is_instance_valid(game) and MissionSession.step == step and not missed:
		await _wait(0.3)
		t += 0.3
		if not is_instance_valid(game) or int(game.get("_round")) < 1 or game.get("_round_locked") == true or game.call("_waiting_for_sound"):
			if is_instance_valid(game) and int(game.get("_round")) < 1:
				hand.call("play", step, game)      # (letters are met first)
			continue
		before = _places(game)
		faces = _faces(game)
		var was := int(game.get("_round_misses"))
		if game.has_method("right_move"):
			_wrong_tile(game)
		else:
			hand.call("play", step, game)
		await _wait(0.1)
		missed = is_instance_valid(game) and int(game.get("_round_misses")) > was
	var many := 0
	var moved := false
	var there := true
	if missed:
		if OS.has_environment("MI_SHOTS"):
			await _picture("%s_%s_a" % [entry["id"], step])
		await _wait(4.2)                     # (a sail that was wrong swims back first)
		if OS.has_environment("MI_SHOTS") and is_instance_valid(game) and not (game.get("mix_book") as Array).is_empty():
			await _picture("%s_%s_b" % [entry["id"], step])
		if is_instance_valid(game):
			var list: Array = game.get("mix_book")
			many = list[-1] if not list.is_empty() else 0
			var after := _places(game)
			for key: Variant in before:
				moved = moved or after.has(key) and (after[key] as Vector2).distance_to(before[key]) > 25.0
			if many > 1:
				var those: Array = game.call("_answers_now") if game.has_method("right_move") else []
				moved = moved or _faces(game) != faces       # (only the letters went from one tile to the other)
				check(moved, "%s:%s says it mixed %d, and nothing stands elsewhere" % [entry["id"], step, many])
				there = not game.has_method("right_move") or not those.is_empty()
				check(there, "%s:%s: the right one is there after mixing" % [entry["id"], step])
	told_rows.append("%s,%s,%s,%s,%s,%d,%s,%s," % [entry["id"], step, path.get_file().get_basename(), game.call("kind_of_game") if is_instance_valid(game) else "", missed, many, moved, there])


func _picture(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("MI_SHOTS").path_join(file + ".jpg"), 0.85)


## Which letter lies on which tile.
func _faces(game: Node) -> String:
	var out: Array = []
	for one: Node in game.find_children("*", "Control", true, false):
		if one.has_method("middle") and one.get("item") is String and one.get("item") != "":
			out.append("%d=%s" % [one.get_instance_id(), one.get("item")])
	out.sort()
	return ",".join(out)


## Where everything that can be touched stands on the screen.
func _places(game: Node) -> Dictionary:
	var out := {}
	for one: Control in game.find_children("*", "Control", true, false):
		if one.has_signal("pressed") and one.is_visible_in_tree() and not str(one.name) in ["Back", "Close", "Again"]:
			out[one.get_instance_id()] = one.get_global_rect().get_center()
	for id: Variant in (game.get("_current") as Dictionary).get("choices", []):      # (a letter may go to another frame, whose button stays)
		var one: Control = game.call("_choice_control", str(id)) if id is String and game.has_method("_choice_control") else null
		if one:
			out[id] = one.get_global_rect().get_center()
	return out


func _wrong_tile(game: Node) -> void:
	var move: Array = game.call("right_move")
	if move.is_empty() or move[0] == "":
		return
	var best: Control
	for one: Control in game.find_children("*", "Control", true, false):
		if one.has_signal("pressed") and one.has_method("middle") and one.is_visible_in_tree() and one.get("still") != true and absf((one.call("middle") as Vector2).y - (move[1] as Vector2).y) < 30.0 \
				and (one.call("middle") as Vector2).distance_to(move[1]) > 40.0 and str(one.get("item")) != "":
			best = one
	if best == null:                               # (nothing wrong lies beside it: the right thing is done, perhaps the next question has more)
		hand.call("play", MissionSession.step, game)
		return
	var on: Transform2D = (game.get("board") as Control).get_global_transform()
	if move[0] == "drag":
		var from: Vector2 = best.call("middle")
		var way := on.basis_xform((move[2] as Vector2) - from)
		hand.call("_stroke", PackedVector2Array([Vector2.ZERO, way * 0.5, way]), on * from, 1.0)
	else:
		hand.call("_tap", on * (best.call("middle") as Vector2))
