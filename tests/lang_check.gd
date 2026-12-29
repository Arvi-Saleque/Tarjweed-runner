extends "res://tests/audit_questions.gd"
## Batch 08: is everything a player sees in English when English is chosen, and does it fit? Every step of the 78 levels and every page of Home, the corner, the maps ... is opened in the language LN_LANG (en). A label that still
## shows a Bangla letter fails, and so does a text that is wider than its place; what had no English at all is listed.
##   LN_PART=0/20  LN_LANG=en|bn  LN_WHAT=levels|pages  LN_SHOTS=<folder>  LN_OUT=<file .txt>      godot --headless --path . res://tests/lang_check.tscn

var _left := {}                             # text -> where it was seen
var _wide := {}
var _bangla := RegEx.create_from_string("[\\x{0980}-\\x{09FF}]")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "Aisha")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	Lang.choose(OS.get_environment("LN_LANG") if OS.has_environment("LN_LANG") else "en")
	var part := OS.get_environment("LN_PART").split("/") if OS.has_environment("LN_PART") else PackedStringArray(["0", "1"])
	if OS.get_environment("LN_WHAT") == "pages":
		await _pages()
	else:
		var j := -1
		for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
			for step: String in entry["steps"]:
				if step == "run":
					continue
				j += 1
				var name_ := "%s:%s" % [entry["id"], step]
				if j % int(part[1]) != int(part[0]) or OS.has_environment("LN_ONLY") and name_ != OS.get_environment("LN_ONLY"):
					continue
				seed(j)
				await _one(entry, step, name_)
	for text: String in _left:
		check(false, "still Bangla: \"%s\" (%s)" % [text.replace("\n", " / ").left(120), _left[text]])
	for text: String in _wide:
		check(false, "too wide: \"%s\" (%s)" % [text.replace("\n", " / ").left(90), _wide[text]])
	for text: String in Lang.missing:
		check(false, "no English: \"%s\"" % text.replace("\n", " / ").left(140))
	check(Lang.is_en() or OS.get_environment("LN_LANG") == "bn", "English to the end")
	print("lang_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _one(entry: Dictionary, step: String, name_: String) -> void:
	Past.fresh()
	MissionSession.clear()
	if is_instance_valid(screen):
		screen.free()
	Journey.keep_place(str(entry["id"]), step, {"check": {"rounds": 6, "mistakes": 1, "stars": 2}})
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	screen.set("show_level", true)
	add_child(screen)
	Engine.time_scale = 4.0
	for k in 6:
		await get_tree().create_timer(1.6).timeout
		_read(screen, name_)
	Engine.time_scale = 1.0
	await _shot(name_.replace(":", "_"))


func _shot(file: String) -> void:
	if OS.has_environment("LN_SHOTS"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("LN_SHOTS").path_join("%s_%s.jpg" % [file, Lang.code()]), 0.88)


func _read(root: Node, where: String) -> void:
	for node in root.find_children("*", "", true, false):
		var text := ""
		if node is Label or node is Button or node is RichTextLabel or node is Label3D or node is LineEdit:
			text = str(node.get("placeholder_text") if node is LineEdit else node.get("text"))
		if text.is_empty() or node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
			continue
		var shown := str(node.tr(text)) if node.can_auto_translate() else text
		if Lang.is_en() and _bangla.search(shown) and not node.is_in_group("own_language") and node.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
			_left[shown] = where + " " + str(node.get_path()).get_file() if not _left.has(shown) else _left[shown]
		if node is Label and node.has_meta("fit") and float(node.get_meta("fit")[1]) < 0.7 * float(node.get_meta("fit")[0]):
			_wide[shown] = "%s, letters %d instead of %d" % [where, node.get_meta("fit")[1], node.get_meta("fit")[0]]
		if node is Label and (node as Label).autowrap_mode == TextServer.AUTOWRAP_OFF and (node as Label).size.x > 40.0:
			var label := node as Label
			var wide: float = label.get_theme_font("font").get_multiline_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
			if wide > label.size.x * 1.03 + 4.0:
				_wide[shown] = "%s, %d of %d" % [where, wide, label.size.x]
		elif node is Label and (node as Label).autowrap_mode != TextServer.AUTOWRAP_OFF and (node as Label).size.x > 40.0:
			var label := node as Label
			if label.get_line_count() * label.get_line_height() + (label.get_line_count() - 1) * label.get_theme_constant("line_spacing") > maxf(label.custom_minimum_size.y, label.size.y) * 1.02 + 6.0:
				_wide[shown] = "%s, too high" % where


func _pages() -> void:
	Past.fresh()
	Past.give([22, 24, 32], 0.72, [40, 9, 3, 1])
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(home)
	await get_tree().create_timer(3.0).timeout
	_read(home, "home")
	await _shot("home")
	var hub := home.find_child("HomeHub", true, false)
	for one: Array in [["_open_map", [false, "letters"], "JourneyMap"], ["_open_map", [false, "joined"], "JourneyMap"], ["_open_map", [false, "murakkab"], "JourneyMap"], ["_open_worlds", [], "Worlds"], ["_open_village", [], "MyVillage"], ["_open_garage", [], "Garage"],
			["_open_collection", [], "Collection"], ["_open_qaida", [], "MyQaida"], ["_open_play_corner", [], "PlayCorner"], ["_open_settings", [], "SettingsPopup"], ["_open_help", [], "HelpPopup"], ["_open_rewards", [], "RewardsPopup"], ["_ask_exit", [], "ExitPopup"], ["_open_hero_creator", [], "HeroCreator"],
			["_toggle_rides", [], "RidePopup"], ["_open_bag", [], "MyBag"]]:
		if not hub.has_method(one[0]):
			print("no ", one[0])
			continue
		hub.callv(one[0], one[1])
		await get_tree().create_timer(2.0).timeout
		_read(hub, one[2])
		await _shot("page_%s%s" % [one[2], str(one[1][1]) if (one[1] as Array).size() > 1 else ""])
		preload("res://scripts/learning/journey_map.gd").return_to = ""
		var page := hub.get_node_or_null(str(one[2]))
		if page:
			if one[2] == "MyQaida" and page.has_method("show_lesson"):
				for k in 6:
					page.call("show_lesson", k + 1)
					await get_tree().process_frame
					_read(page, "MyQaida %d" % (k + 1))
			hub.remove_child(page)
			page.queue_free()
		await get_tree().process_frame
	hub.call("_open_corner")
	await get_tree().create_timer(1.5).timeout
	var corner := hub.get_node("GrownUpCorner")
	_read(corner, "corner")
	await _shot("corner")
	for open: String in ["_open_path", "_open_care", "_open_history", "_open_lessons", "_open_trouble", "_open_tools", "_open_time", "_open_speed", "_open_learning_settings", "_open_settings", "_open_family", "_open_game_journey", "_ask_wipe"]:
		var many := corner.get_child_count()
		corner.call(open)
		await get_tree().create_timer(1.0).timeout
		_read(corner, "corner " + open)
		await _shot("corner" + open)
		if open == "_open_path":
			for world: String in ["letters", "joined"]:
				corner.get_child(-1).call("show_stage", world)
				await get_tree().create_timer(0.4).timeout
				_read(corner, "corner path " + world)
				await _shot("corner_path_" + world)
		while corner.get_child_count() > many:
			corner.get_child(-1).free()
	(corner.find_child("Start", true, false) as Button).pressed.emit()
	await get_tree().create_timer(1.5).timeout
	_read(corner, "together")
	await _shot("corner_together")
	corner.queue_free()
	await get_tree().process_frame
	for card: Array in [[load("res://scripts/ui/goodbye_card.gd").new(), "goodbye"], [load("res://scripts/ui/time_note.gd").new(), "time_note"], [load("res://scripts/ui/parents/wipe_popup.gd").new(), "wipe"], [load("res://scripts/ui/about_popup.gd").new(), "about"]]:
		get_tree().root.add_child(card[0])
		await get_tree().create_timer(1.2).timeout
		_read(card[0], card[1])
		await _shot(str(card[1]))
		card[0].queue_free()
		await get_tree().process_frame
	for stage in [1, 2, 3, 4, 5]:
		var paper: Control = load("res://scripts/ui/certificate_card.gd").new()
		paper.set("stage", stage)
		get_tree().root.add_child(paper)
		await get_tree().create_timer(0.8).timeout
		_read(paper, "certificate %d" % stage)
		await _shot("certificate_%d" % stage)
		paper.queue_free()
		await get_tree().process_frame
