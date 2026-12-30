extends "res://tests/audit_questions.gd"
## Batch 08: is everything a player sees in English when English is chosen, and does it fit? Every step of the 78 levels and every page of Home, the corner, the maps ... is opened in the language LN_LANG (en). A label that still
## shows a Bangla letter fails, and so does a text that is wider than its place; what had no English at all is listed.
##   LN_PART=0/20  LN_LANG=en|bn  LN_WHAT=levels|pages|switch  LN_ONLY=s1_l01:signs,...  LN_SHOTS=<folder>  LN_OUT=<file .txt>      godot --headless --path . res://tests/lang_check.tscn

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
var _left := {}                             # text -> where it was seen
var _wide := {}
var _doubt: Array = []
var _bangla := RegEx.create_from_string("[\\x{0980}-\\x{09FF}]")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "Aisha")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	Lang.choose(OS.get_environment("LN_LANG") if OS.has_environment("LN_LANG") else "en")
	var part := OS.get_environment("LN_PART").split("/") if OS.has_environment("LN_PART") else PackedStringArray(["0", "1"])
	if OS.get_environment("LN_WHAT") == "switch":
		await _switch()
	elif OS.get_environment("LN_WHAT") == "pages":
		await _pages()
	else:
		var j := -1
		for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
			for step: String in entry["steps"]:
				if step == "run":
					continue
				j += 1
				var name_ := "%s:%s" % [entry["id"], step]
				if j % int(part[1]) != int(part[0]) or OS.has_environment("LN_ONLY") and not name_ in OS.get_environment("LN_ONLY").split(","):
					continue
				seed(j)
				await _one(entry, step, name_)
	for text: String in _left:
		check(false, "still Bangla: \"%s\" (%s)" % [text.replace("\n", " / ").left(120), _left[text]])
	for text: String in _wide:
		check(false, "too wide: \"%s\" (%s)" % [text.replace("\n", " / ").left(90), _wide[text]])
	Lang.missing.erase("ভাষা · Language")       # (both on purpose)
	for text: String in Lang.missing:
		check(false, "no English: \"%s\"" % text.replace("\n", " / ").left(140))
	check(OS.get_environment("LN_WHAT") == "switch" or Lang.is_en() or OS.get_environment("LN_LANG") == "bn", "English to the end")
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
		await _settle()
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
		if Lang.is_en() and _bangla.search(shown) and shown != "ভাষা · Language" and not node.is_in_group("own_language") and node.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
			_left[shown] = where + " " + str(node.get_path()).get_file() if not _left.has(shown) else _left[shown]
		if node is Label and not _too_big(node, shown).is_empty():
			_doubt.append([node, shown, where])


## What did not fit is looked at once more a moment later: a bubble is measured by the first drawing of it.
func _settle() -> void:
	if _doubt.is_empty():
		return
	await get_tree().create_timer(0.5).timeout
	for one: Array in _doubt:
		if is_instance_valid(one[0]) and (one[0] as Label).is_inside_tree() and (one[0] as Label).is_visible_in_tree():
			var label := one[0] as Label
			var shown := str(label.tr(label.text)) if label.can_auto_translate() else label.text
			var how := _too_big(label, shown)
			if shown == one[1] and not how.is_empty():
				_wide[shown] = "%s, %s" % [one[2], how]
	_doubt.clear()


func _too_big(label: Label, shown: String) -> String:
	if label.has_meta("fit") and float(label.get_meta("fit")[1]) < 0.7 * float(label.get_meta("fit")[0]):
		return "letters %d instead of %d" % [label.get_meta("fit")[1], label.get_meta("fit")[0]]
	if label.size.x <= 40.0:
		return ""
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		var wide: float = label.get_theme_font("font").get_multiline_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
		return "%d of %d" % [wide, label.size.x] if wide > label.size.x * 1.03 + 4.0 else ""
	return "too high" if label.get_line_count() * label.get_line_height() + (label.get_line_count() - 1) * label.get_theme_constant("line_spacing") > maxf(label.custom_minimum_size.y, label.size.y) * 1.02 + 6.0 else ""


func _pages() -> void:
	Past.fresh()
	Past.give([22, 24, 32], 0.72, [40, 9, 3, 1])
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(home)
	await get_tree().create_timer(3.0).timeout
	_read(home, "home")
	await _settle()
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
		await _settle()
		await _shot("page_%s%s" % [one[2], str(one[1][1]) if (one[1] as Array).size() > 1 else ""])
		preload("res://scripts/learning/journey_map.gd").return_to = ""
		var page := hub.get_node_or_null(str(one[2]))
		if page:
			if one[2] == "MyQaida" and page.has_method("show_lesson"):
				for k in 6:
					page.call("show_lesson", k + 1)
					await get_tree().process_frame
					_read(page, "MyQaida %d" % (k + 1))
					await _settle()
			hub.remove_child(page)
			page.queue_free()
		await get_tree().process_frame
	hub.call("_open_corner")
	await get_tree().create_timer(1.5).timeout
	var corner := hub.get_node("GrownUpCorner")
	_read(corner, "corner")
	await _settle()
	await _shot("corner")
	for open: String in ["_open_path", "_open_care", "_open_history", "_open_lessons", "_open_trouble", "_open_tools", "_open_time", "_open_speed", "_open_learning_settings", "_open_settings", "_open_family", "_open_game_journey", "_ask_wipe"]:
		var many := corner.get_child_count()
		corner.call(open)
		await get_tree().create_timer(1.0).timeout
		_read(corner, "corner " + open)
		await _settle()
		await _shot("corner" + open)
		if open == "_open_path":
			for world: String in ["letters", "joined"]:
				corner.get_child(-1).call("show_stage", world)
				await get_tree().create_timer(0.4).timeout
				_read(corner, "corner path " + world)
				await _settle()
				await _shot("corner_path_" + world)
		while corner.get_child_count() > many:
			corner.get_child(-1).free()
	(corner.find_child("Start", true, false) as Button).pressed.emit()
	await get_tree().create_timer(1.5).timeout
	_read(corner, "together")
	await _settle()
	await _shot("corner_together")
	corner.queue_free()
	await get_tree().process_frame
	for card: Array in [[load("res://scripts/ui/goodbye_card.gd").new(), "goodbye"], [load("res://scripts/ui/time_note.gd").new(), "time_note"], [load("res://scripts/ui/parents/wipe_popup.gd").new(), "wipe"], [load("res://scripts/ui/about_popup.gd").new(), "about"], [load("res://scripts/ui/language_popup.gd").new(), "language"]]:
		get_tree().root.add_child(card[0])
		await get_tree().create_timer(1.2).timeout
		_read(card[0], card[1])
		await _settle()
		await _shot(str(card[1]))
		card[0].queue_free()
		await get_tree().process_frame
	for stage in [1, 2, 3, 4, 5]:
		var paper: Control = load("res://scripts/ui/certificate_card.gd").new()
		paper.set("stage", stage)
		get_tree().root.add_child(paper)
		await get_tree().create_timer(0.8).timeout
		_read(paper, "certificate %d" % stage)
		await _settle()
		await _shot("certificate_%d" % stage)
		paper.queue_free()
		await get_tree().process_frame


## All that is kept, but the language itself.
func _kept() -> String:
	var all: Dictionary = (SaveManager.get("_data") as Dictionary).duplicate(true)
	(all.get("settings", {}) as Dictionary).erase("language")
	for key in ["play_today", "play_log"]:      # (the clock goes on)
		(all.get("settings", {}) as Dictionary).erase(key)
	return JSON.stringify(JSON.parse_string(JSON.stringify(all)), "", true)      # (1 and 1.0 are the same)


func _words_of(root: Node) -> String:
	var out := ""
	for node in root.find_children("*", "Label", true, false):
		if (node as Label).is_visible_in_tree():
			out += str(node.tr((node as Label).text) if node.can_auto_translate() else (node as Label).text) + "|"
	return out


## Bangla - English - Bangla at every kind of point: the way a player does it (settings, the round button, a card), and nothing but the language changes.
func _switch() -> void:
	get_tree().current_scene = null            # (this test stays when the game opens Home anew)
	var points := {
		"a new hero, nothing played": [[0, 0, 0], {}],
		"in the middle of a level of stage 1": [[4, 0, 0], {"s1_l05": "check"}],
		"before a check of stage 1": [[9, 0, 0], {"s1_l10": "check"}],
		"stage 1 done": [[22, 0, 0], {}],
		"in the middle of a level of stage 2": [[22, 10, 0], {"s2_l11": "shape_check"}],
		"stage 2 done": [[22, 24, 0], {}],
		"in the middle of a level of stage 3": [[22, 24, 13], {"s3_l14": "mk_check"}],
		"in the great finale": [[22, 24, 31], {"s3_l32": "isle_open"}],
		"all done, a revision waits": [[22, 24, 32], {}],
		"with a time limit": [[22, 5, 0], {}],
		"with sounds turned down and pictures on low": [[22, 5, 0], {}],
		"after a new beginning": [[0, 0, 0], {}],
	}
	Lang.choose("bn")
	for point: String in points:
		Past.fresh()
		Past.give(points[point][0], 0.85, [5])
		for id: String in points[point][1]:
			Journey.keep_place(id, points[point][1][id], {"check": {"rounds": 6, "mistakes": 1, "stars": 2}})
		preload("res://scripts/story/play_time.gd").set_limit_minutes(20 if point.contains("limit") else 0)
		if point.contains("low"):
			SaveManager.set_setting("graphics_quality", "low")
			AudioManager.set_voice_volume(0.4)
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		await get_tree().create_timer(1.2).timeout
		var before := _kept()
		var first := _words_of(get_tree().current_scene)
		for code: String in ["en", "bn"]:
			var hub := get_tree().current_scene.find_child("HomeHub", true, false)
			hub.call("_open_settings")
			await get_tree().create_timer(0.5).timeout
			(hub.find_child("Language", true, false) as BaseButton).pressed.emit()
			await get_tree().create_timer(0.4).timeout
			(hub.find_child("Lang_" + code, true, false) as BaseButton).pressed.emit()
			await get_tree().create_timer(1.4).timeout
			check(Lang.code() == code and str(SaveManager.get_setting("language")) == code, "%s: %s is chosen and kept" % [point, code])
			var now_kept := _kept()
			var at := 0
			while at < mini(now_kept.length(), before.length()) and now_kept[at] == before[at]:
				at += 1
			check(now_kept == before, "%s: nothing else changes with %s" % [point, code], "" if now_kept == before else "%s | %s" % [before.substr(maxi(0, at - 60), 140), now_kept.substr(maxi(0, at - 60), 140)])
			var now := _words_of(get_tree().current_scene)
			check((_bangla.search(now) == null) == (code == "en"), "%s: Home speaks %s" % [point, code], now.left(80))
			get_tree().current_scene.queue_free()
			get_tree().current_scene = null
			SaveManager.save_now()
			SaveManager.call("_load_from_disk")        # (closed and opened again)
			Lang.start()
			check(Lang.code() == code, "%s: %s also after opening the game again" % [point, code])
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
			await get_tree().create_timer(1.0).timeout
	check(VoiceLines.text("right_1") == "দারুণ!", "Bangla is as it was", VoiceLines.text("right_1"))
	# the first start: a new player is asked, a player from before is not
	for old: bool in [false, true]:
		Past.fresh()
		SaveManager.get("_data")["settings"].erase("language")
		if old:
			preload("res://scripts/story/hero_profile.gd").save_profile("bd_panjabi", 0, "")
		else:
			SaveManager.set_setting("hero_profile", {})
		Lang.start()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		await get_tree().create_timer(1.2).timeout
		var asked := get_tree().current_scene.find_child("LanguagePopup", true, false)
		check((asked == null) == old and Lang.code() == "bn", "who played before stays in Bangla and is not asked" if old else "a new player is asked for the language first")
		if asked:
			(asked.find_child("Lang_en", true, false) as BaseButton).pressed.emit()
			await get_tree().create_timer(1.0).timeout
			var maker := get_tree().current_scene.find_child("HeroCreator", true, false)
			check(maker != null and Lang.is_en() and _bangla.search(_words_of(maker)) == null, "then the hero is made, in English")
			Lang.choose("bn")
	# no Bangla voice in English, the Arabic letters in both
	Lang.choose("en")
	check(VoiceLines.play("right_1") > 1.0 and not (get_tree().root.has_node("DoelVoice") and get_tree().root.get_node("DoelVoice").get("playing")) and VoiceLines.is_playing(), "English without a recording: the words stand there, no Bangla is heard")
	VoiceLines.stop()
	check(not VoiceLines.is_playing(), "and can be broken off")
	check(ListenManager.play_letter_sound("01_alif"), "the Arabic letters are heard in English too")
	Lang.choose("bn")
	for line: Array in VoiceLines.all_lines():
		if str(line[0]).begins_with("letter_") and ListenManager.get_letter(str(line[0]).trim_prefix("letter_")).is_empty():
			check(VoiceLines._path(str(line[0])).contains(str(line[0]) + "."), "%s has its own voice" % line[0])
