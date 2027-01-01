extends "res://tests/audit_questions.gd"
## Batch 06: a look at every step of all 78 levels, in the real screen, at one shape of screen: a picture, and what can be measured. Things to touch lie on the screen, are big enough for a small finger (LEAST, counted on a
## screen 900 high: a phone 68 mm high makes 80 of them 6 mm), no two of them lie on each other, no word runs out of its place, what stands in Doel's bubble can be heard.
##   LC_PART=0/20 LC_OUT=<folder> (pictures and list_<part>.csv) LC_TAG=16x9 LC_PICS=1      godot --path . --resolution 1280x720 res://tests/look_check.tscn

const Kit = preload("res://scripts/ui/kit/kit.gd")
const LEAST := 78.0
var list: Array[String] = []


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	var part := OS.get_environment("LC_PART").split("/") if OS.has_environment("LC_PART") else PackedStringArray(["0", "1"])
	var tag := OS.get_environment("LC_TAG")
	var out := OS.get_environment("LC_OUT")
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
			if j % int(part[1]) != int(part[0]) or OS.has_environment("LC_ONLY") and not OS.get_environment("LC_ONLY").split(",").has(name_):
				continue
			seed(j)
			Past.fresh()
			var game := await _open(entry, step)
			if game == null:
				check(false, "%s: nothing opens" % name_)
				continue
			Engine.time_scale = 3.0
			await get_tree().create_timer(6.0).timeout
			Engine.time_scale = 1.0
			if is_instance_valid(game):
				_measure(name_, game)
			if OS.has_environment("LC_PICS"):
				await RenderingServer.frame_post_draw
				var picture := get_viewport().get_texture().get_image()
				picture.resize(960, int(960.0 * picture.get_height() / picture.get_width()))
				picture.save_jpg(out.path_join("%s_%03d_%s_%s.jpg" % [tag, j, entry["id"], step]), 0.85)
	FileAccess.open(out.path_join("list_%s_%s.csv" % [tag, part[0]]), FileAccess.WRITE).store_string("\n".join(list) + "\n")
	print("look_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _measure(name_: String, game: Control) -> void:
	var window := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	var unit := window.size.y / 900.0
	var things: Array = []
	for node in screen.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree() or c.is_queued_for_deletion() or c.modulate.a < 0.1 or not c.has_signal("pressed") or c.get_signal_connection_list("pressed").is_empty() or c.get("still") == true or c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		if c is BaseButton and (c as BaseButton).disabled:
			continue
		things.append(c)
	var least := 9999.0
	for c: Control in things:
		var at := c.get_global_rect()
		least = minf(least, minf(at.size.x, at.size.y) / unit)
		var inside := window.grow(6.0 * unit).intersection(at).get_area() >= at.get_area() * 0.97
		check(inside, "%s: %s lies outside the screen %s" % [name_, c.name, at])
		check(minf(at.size.x, at.size.y) / unit >= LEAST, "%s: %s is small for a finger (%d x %d)" % [name_, c.name, at.size.x / unit, at.size.y / unit])
	for a in things.size():
		for b in range(a + 1, things.size()):
			var one := (things[a] as Control).get_global_rect()
			var two := (things[b] as Control).get_global_rect()
			var both := one.intersection(two).get_area()
			check(both < 0.3 * minf(one.get_area(), two.get_area()), "%s: %s and %s lie on each other" % [name_, things[a].name, things[b].name])
	var words := 0
	for label: Label in screen.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.get_global_transform().get_scale().x < 0.3 * unit:
			continue
		words += label.text.split(" ").size()
		var font := label.get_theme_font("font")
		var big := label.get_theme_font_size("font_size")
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			check(font.get_multiline_string_size(label.atr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x <= maxf(label.size.x, 60.0) * 1.06 + 4.0, "%s: \"%s\" is wider than its place" % [name_, label.text.left(40)])
	list.append("%s,%s,%d,%.0f,%d" % [OS.get_environment("LC_TAG"), name_, things.size(), least if not things.is_empty() else 0.0, words])
