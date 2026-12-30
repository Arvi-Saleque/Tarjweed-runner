extends "res://tests/look_check.gd"
## Batch 08.7: every activity of the 78 levels as a child meets it that has never played and does nothing. Tours and "the hand of the first time" are on. Two pictures (after 3 and after 12 seconds of the game), and what
## was there to be seen, heard and touched. The pictures are looked at by a person or by Claude; the numbers only point to where to look first.
##   FL_PART=0/10 FL_OUT=<folder> FL_ONLY=s3_l05:mk_leaves      godot --path . --resolution 1280x720 res://tests/first_look.tscn
##   list: name, script, task in the pill, last words of Doel, things to touch, the smallest, a hand at 3 s, a hand at 12 s, help offered at 12 s, how it is played (read from the script), places the hand of the first time goes to ("-": no such hand here), what the help or the words lie on


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	preload("res://scripts/settings/graphics_settings.gd").set_level("medium")
	Tutorial.force_on = true
	await get_tree().process_frame
	var part := OS.get_environment("FL_PART").split("/") if OS.has_environment("FL_PART") else PackedStringArray(["0", "1"])
	var out := OS.get_environment("FL_OUT")
	var only := OS.get_environment("FL_ONLY").split(",", false)
	var rows: Array[String] = []
	var j := -1
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		for step: String in entry["steps"]:
			if step in ["run", "celebrate"]:
				continue
			j += 1
			var name_ := "%s:%s" % [entry["id"], step]
			if not only.is_empty() and not only.has(name_) or only.is_empty() and j % int(part[1]) != int(part[0]):
				continue
			seed(j)
			Past.fresh()
			Tutorial.reset_all()
			for tour in ["home", "mission", "run", "map"]:
				Tutorial.mark(tour)
			var game: Variant = await _open(entry, step)
			if not is_instance_valid(game):
				game = null
			Engine.time_scale = 2.5
			await get_tree().create_timer(3.0).timeout
			var early := _hand(game)
			await _picture(out, j, entry, step, "a")
			await get_tree().create_timer(9.0).timeout
			Engine.time_scale = 1.0
			await _picture(out, j, entry, step, "b")
			var late := _hand(game)
			var doel: Variant = game.get("_doel") if is_instance_valid(game) else null
			var pill: Variant = game.get("_again") if is_instance_valid(game) else null
			var words := ""
			if is_instance_valid(pill):
				for label: Label in (pill as Node).find_children("*", "Label", true, false):
					words += label.text + " "
			var things := _things()
			var least := 9999.0
			for c: Control in things:
				least = minf(least, minf(c.get_global_rect().size.x, c.get_global_rect().size.y) / (get_viewport().get_visible_rect().size.y / 900.0))
			var path: String = (game.get_script() as Script).resource_path if is_instance_valid(game) else ""
			rows.append("|".join([name_, path.get_file(), words.strip_edges(), str(doel.get("last_line")) if is_instance_valid(doel) else "", str(things.size()), "%.0f" % (least if things.size() > 0 else 0.0), early, late,
				str(game.get("_help_offered") == true) if is_instance_valid(game) else "", _played_by(path), _hand_sees(game), _lies_on(game)]))
	FileAccess.open(out.path_join("list_%s.txt" % part[0]), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	print("first_look: %d looked at" % rows.size())
	get_tree().quit()


func _picture(out: String, j: int, entry: Dictionary, step: String, which: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	picture.resize(640, 360)
	picture.save_jpg(out.path_join("%03d_%s_%s_%s.jpg" % [j, entry["id"], step, which]), 0.8)


func _hand_sees(game: Variant) -> String:
	if not is_instance_valid(game) or not is_instance_valid(game.get("_first_hand")):
		return "-"
	return "stroke" if (game.call("_first_stroke") as PackedVector2Array).size() > 1 else str((game.call("_first_places") as Array).size())


## Doel's words and "দেখিয়ে দাও?" may lie on nothing that is played with.
func _lies_on(game: Variant) -> String:
	if not is_instance_valid(game) or not is_instance_valid(game.get("_doel")) or not game.has_method("_word_rects"):
		return ""
	var out: Array[String] = []
	for name_: String in ["_help", "_bubble"]:
		var one: Control = game.get("_doel").get(name_)
		if one == null or not one.visible:
			continue
		var at: Rect2 = game.call("_on_board", one)
		for zone: Rect2 in game.call("_word_rects"):
			if at.intersection(zone).get_area() > 400.0:
				out.append("%s %.0f%%" % [name_, 100.0 * at.intersection(zone).get_area() / at.get_area()])
	return " ".join(out)


func _hand(game: Variant) -> String:
	if not is_instance_valid(game):
		return ""
	for name_: String in ["_first_hand", "_hand"]:
		var hand: Variant = game.get(name_)
		if hand is Control and is_instance_valid(hand) and (hand as Control).is_visible_in_tree() and (hand as Control).modulate.a > 0.1:
			return name_
	for node in (game as Node).find_children("*", "Control", true, false):
		if (node as Control).is_visible_in_tree() and node.get_script() and (node.get_script() as Script).resource_path.get_file() in ["first_time.gd", "gesture_layer.gd", "coach_overlay.gd"]:
			return (node.get_script() as Script).resource_path.get_file()
	return ""


func _things() -> Array:
	return screen.find_children("*", "Control", true, false).filter(func(c: Control) -> bool:
		return c.is_visible_in_tree() and not c.is_queued_for_deletion() and c.modulate.a >= 0.1 and c.has_signal("pressed") and not c.get_signal_connection_list("pressed").is_empty() and c.get("still") != true and c.mouse_filter != Control.MOUSE_FILTER_IGNORE and not (c is BaseButton and (c as BaseButton).disabled))


static var _ways := {}


## Read from the script and those it stands on.
func _played_by(path: String) -> String:
	if path.is_empty():
		return ""
	if not _ways.has(path):
		var text := ""
		var at := path
		while at.begins_with("res://") and not at.ends_with("mini_game.gd") and not at.ends_with("stages/scene.gd"):
			var source := FileAccess.get_file_as_string(at)
			text += source
			var ext := source.get_slice("\n", 0)
			at = ext.get_slice("\"", 1) if ext.begins_with("extends \"") else ""
		var out: Array[String] = []
		if "InputEventMouseMotion" in text or "MouseMotion" in text:
			out.append("drag")
		if ".pressed.connect" in text or "_tile(" in text or "InputEventMouseButton" in text:
			out.append("tap")
		if "letter_trace" in text or "STROKES" in text or "shape_ways" in text:
			out.append("write")
		if "GestureLayer" in text:
			out.append("gesture")
		_ways[path] = "+".join(out)
	return _ways[path]
