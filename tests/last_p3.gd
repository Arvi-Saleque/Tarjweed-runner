extends Node
## Pictures, a film and checks of the last screens: গ্রামের পথ, its cards, সাঁকো বানাও, নতুন অক্ষর, the goodbye and দৌড়ের ফল (P3 scene 13F).
##   LS_DIR=<folder> LS_WANT=pages|rules|fit|cost|film LS_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/last_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const WorldMap = preload("res://scripts/ui/world_map.gd")
const Sheet = preload("res://scripts/ui/stage_sheet.gd")
const Bridge = preload("res://scripts/ui/bridge_finale.gd")
const Intro = preload("res://scripts/ui/level_intro.gd")
const Goodbye = preload("res://scripts/ui/goodbye_card.gd")
const RunResult = preload("res://scripts/ui/run_result.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level(_env("LS_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("LS_HERO", "bd_salwar"), 0, "আয়েশা")
	for want in _env("LS_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("last_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, more: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	if not OS.has_environment("LS_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("LS_DIR"), OS.get_environment("LS_TAG"), shot_name])


func _show(node: Control) -> Control:
	if is_instance_valid(_page):
		_page.free()
	_page = node
	(_frame if _frame else get_tree().root).add_child(node)
	return node


func _find(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


func _press(node_name: String) -> void:
	(_find(node_name) as Button).pressed.emit()


func _back_key() -> void:
	var key := InputEventAction.new()
	key.action = "ui_cancel"
	key.pressed = true
	get_viewport().push_input(key)


## So many stages finished.
func _stages(done: int) -> void:
	var progress: Dictionary = (ListenManager.call("_get_progress") as Dictionary).duplicate(true)
	var stages := {}
	for i in ListenManager.get_stage_count():
		stages[str(i + 1)] = {"unlocked": ListenManager.get_level_count() if i < done else (1 if i == done else 0), "stars": {}}
		if i < done:
			for level in ListenManager.get_level_count():
				stages[str(i + 1)]["stars"][str(level + 1)] = 3
	progress["stages"] = stages
	progress["stage_unlocked"] = mini(done + 1, ListenManager.get_stage_count())
	SaveManager.set_setting(ListenManager.PROGRESS_KEY, progress)
	SaveManager.set_setting(Certificates.KEY, {"1": "2026-12-13", "2": "2026-12-19", "3": "2026-12-21", "4": "2026-12-25", "5": "2027-01-03", "6": "2027-01-12"})


## The child is in the middle of stage `done` + 1, `levels` of its levels finished.
func _way(done: int, levels: int) -> void:
	_stages(done)
	var progress: Dictionary = (ListenManager.call("_get_progress") as Dictionary).duplicate(true)
	var one: Dictionary = progress["stages"][str(done + 1)]
	one["unlocked"] = levels + 1
	for i in levels:
		one["stars"][str(i + 1)] = [3, 2, 1, 3][i % 4]
	SaveManager.set_setting(ListenManager.PROGRESS_KEY, progress)


func _with(node: Control, values: Dictionary) -> Control:
	for key: String in values:
		node.set(key, values[key])
	return _show(node)


func _result(more: Dictionary) -> Control:
	var info := {"title": "লেভেল ২ শেষ!", "stars": 2, "praise": "সাবাশ, আয়েশা!", "chips": [["জোনাকি ধরেছ: ৭ · প্রজাপতি ২", Color("E3A41E")], ["অ্যালবামে ২টা নতুন ছবি!", Color("2F5D8A")], ["বাসার জন্য কাশফুল! ঝুলিতে আছে", Color("8A5A2B")]],
		"revise": ["02_ba", "24_mim"], "learned": 3, "again": _nothing, "home": _nothing, "main": ["পরের লেভেল", _nothing]}
	info.merge(more, true)
	return _show(RunResult.new().setup(info))


func _nothing() -> void:
	pass


func _pages() -> void:
	SaveManager.set_setting(WorldMap.SEEN_KEY, null)
	_way(2, 2)
	_show(WorldMap.new())
	await _wait(1.6)
	await _shot("map")
	for stage in range(1, 7):
		_way(stage - 1, 2) if stage < 6 else _stages(6)
		_with(Sheet.new(), {"stage": stage, "level": 2})
		await _wait(1.6)
		await _shot("sheet_%d" % stage)
	for stage in [1, 2]:
		_with(Bridge.new(), {"stage": stage})
		await _wait(1.5)
		await _shot("bridge_%d" % stage)
		for i in 3:
			_page.call("_on_pick", _page.get("_round_ids")[_page.get("_round")], _page.get("_choice_row").get_child(0))
			await _wait(1.5)
		await _shot("bridge_%d_half" % stage)
	for i in 2:
		_page.call("_on_pick", _page.get("_round_ids")[_page.get("_round")], _page.get("_choice_row").get_child(0))
		await _wait(1.5)
	await _wait(4.2)
	await _shot("bridge_cross")
	await _wait(3.2)
	await _shot("bridge_done")
	for one: Array in [[1, 1], [1, 2], [6, 2]]:
		_with(Intro.new(), {"intro": ListenManager.get_level_intro(one[0], one[1])})
		await _wait(1.9)
		await _shot("intro_%d_%d" % one)
	for night in [false, true]:
		_with(Goodbye.new(), {"night": night})
		await _wait(1.8)
		await _shot("goodbye_night" if night else "goodbye_day")
	_result({})
	await _wait(2.4)
	await _shot("result")
	_result({"title": "অভিনন্দন! স্টেজ ১ শেষ!", "stars": 3, "praise": "আজকের মতো দারুণ খেলেছ!", "revise": [], "learned": 7, "main": ["পরের জায়গা", _nothing], "write": {"text": "খাতায় লেখো: এই অক্ষরগুলো লিখে বড়দের দেখাও", "letters": "   ".join(ListenManager.get_stage_letters(1).map(func(l: Dictionary) -> String: return str(l["letter"])))}})
	await _wait(2.4)
	await _shot("result_stage")
	_result({"title": "দারুণ চেষ্টা!", "glad": false, "praise": "আরেকবার দৌড়ালেই পারবে!", "score": {"value": 640, "best": 980, "new": false}, "chips": [["মুদ্রা: ২৪", Color("D99A1E")], ["পথ: ৩১২ মিটার", Color("3F7FA8")]], "main": ["আবার খেলি", _nothing]})
	await _wait(2.8)
	await _shot("result_try")


# =============================================================================
# Checks
# =============================================================================

func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			out += label.text + "\n"
	return out


func _saved() -> String:
	return JSON.stringify([ListenManager.call("_get_progress"), SaveManager.get_setting("learning_journey", {}), SaveManager.get_setting("learning_mastery", {})])


func _rules() -> void:
	await _map_rules()
	await _bridge_rules()
	await _intro_rules()
	await _goodbye_rules()
	await _result_rules()
	await _small_rules()
	_page.queue_free()
	await _wait(0.2)
	_check("nothing left switched off", not get_tree().root.disable_3d)


func _map_rules() -> void:
	SaveManager.set_setting(WorldMap.SEEN_KEY, null)
	_way(2, 2)
	var before := _saved()
	var asked := {"stage": 0, "level": 0}
	var map := WorldMap.new()
	map.start_requested.connect(func(s: int, l: int) -> void: asked.merge({"stage": s, "level": l}, true))
	_show(map)
	await _wait(0.5)
	var face := func(stage: int, part: String) -> Control: return (_find("Stop%d" % stage) as Button).get("face").get_node(part) as Control
	_check("map: six places, three open", range(1, 7).map(func(i: int) -> bool: return face.call(i, "Lock").visible) == [false, false, false, true, true, true])
	_check("map: golden when finished, glowing where the child plays", face.call(1, "Disc_gold").visible and face.call(2, "Disc_gold").visible and face.call(3, "Disc_green").visible and range(1, 7).filter(func(i: int) -> bool: return face.call(i, "Glow").visible) == [3])
	_check("map: a star for every level that has one", range(1, 6).map(func(lv: int) -> bool: return face.call(3, "Star_%d" % lv).modulate == Color.WHITE) == [true, true, false, false, false])
	_press("Stop4")
	await _wait(0.3)
	_check("map: a locked one tells how it opens", _page.get_node_or_null("StageSheet") == null and (_find("Toast") as Label).text.contains("আগের জায়গাটা"))
	_press("Stop3")
	await _wait(0.5)
	var sheet := _page.get_node_or_null("StageSheet") as Control
	_check("card: opens at the level to play next", sheet != null and int(sheet.get("level")) == 3)
	var letters: Array = ListenManager.get_stage_letters(3).map(func(l: Dictionary) -> String: return str(l["letter"]))
	var tiles := sheet.find_children("Tile_*", "Control", true, false)
	_check("card: its letters from right to left", tiles.map(func(t: Node) -> String: return (t.get_node("Letter") as Label).text) == letters and (tiles[0] as Control).position.x > (tiles[1] as Control).position.x)
	(sheet.find_child("Level_5", true, false) as Button).pressed.emit()
	_check("card: a locked level can not be chosen", int(sheet.get("level")) == 3)
	(sheet.find_child("Level_1", true, false) as Button).pressed.emit()
	(sheet.find_child("Play", true, false) as Button).pressed.emit()
	_check("card: খেলি starts just that level", asked["stage"] == 3 and asked["level"] == 1, asked)
	(sheet.find_child("Story", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("card: the place's story", sheet.get_node_or_null("Story") != null and sheet.get_node("Story").get("pages").size() == 2)
	_back_key()
	await _wait(0.2)
	_check("card: Back: from the story to the card", sheet.get_node_or_null("Story") == null and is_instance_valid(sheet))
	_back_key()
	await _wait(0.4)
	_check("card: Back: from the card to the map", _page.get_node_or_null("StageSheet") == null and is_instance_valid(_page))
	_check("map: looking changes nothing", _saved() == before)
	_back_key()
	await _wait(0.4)
	_check("map: Back goes home", not is_instance_valid(_page))
	# A new place has opened since: the hero runs to it, once.
	_way(3, 0)
	_show(WorldMap.new())
	await _wait(0.4)
	var hero := _page.get("_land").get("hero") as Node3D
	var from := hero.position
	await _wait(3.0)
	_check("map: a new place: the hero runs over to it", hero.position.distance_to(from) > 4.0 and (_find("Toast") as Label).text.contains(str(ListenManager.get_stage_info(4)["place"])))
	_show(WorldMap.new())
	await _wait(0.4)
	from = (_page.get("_land").get("hero") as Node3D).position
	await _wait(1.6)
	_check("map: the next time it is there already", (_page.get("_land").get("hero") as Node3D).position.distance_to(from) < 0.01)
	for stage in range(1, 7):
		_stages(6)
		_with(Sheet.new(), {"stage": stage, "level": 5})
		await _wait(0.1)
		_check("card %d: five levels, letters, a story" % stage, _page.find_children("Level_*", "Button", true, false).size() == 5 and not _page.find_children("Tile_*", "Control", true, false).is_empty() and _find("Story") != null and int(_page.get("level")) == 5)


## The small things of a run and of a feast day.
func _small() -> void:
	var page := Control.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sky := ColorRect.new()
	sky.color = Color("8CC4E8")
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_child(sky)
	_show(page)
	var kinds := ["bridge", "delivery", "treasure", "festival", "fireflies", "plane"]
	for i in kinds.size():
		var tracker := Control.new()
		tracker.set_script(load("res://scripts/learning/mission_tracker.gd"))
		tracker.set("kind", kinds[i])
		page.add_child(tracker)
		tracker.position = Vector2(20 + 350 * (i % 3), 420 + 170 * (i / 3))
		ListenManager.progress_changed.emit(4, 6)
	for i in 4:
		var badge := Control.new()
		badge.set_script(load("res://scripts/ui/festival_badge.gd"))
		badge.size = Vector2(360, 76)
		badge.set("kind", ["ramadan", "boishakh", "bijoy", ""][i])
		badge.set("lanterns", i == 3)
		page.add_child(badge)
		badge.position = Vector2(20 + 390 * i, 10)
		badge.call("refresh")
	var magic := Control.new()
	magic.set_script(load("res://scripts/ui/letter_magic.gd"))
	page.add_child(magic)
	for at: Array in [["01_alif", 0.5, "a"], ["02_ba", 1.7, "b"]]:
		magic.call("play", at[0])
		await _wait(at[1])
		await _shot("small_" + at[2])


func _small_rules() -> void:
	var Mission := load("res://scripts/learning/mission_screen.gd")
	var sheet: Texture2D = load(Mission.GAME_CARDS)
	_check("lesson: a picture for every game", sheet.get_width() == Mission.GAME_CARD.x * Mission.GAME_CARDS_WIDE and sheet.get_height() * Mission.GAME_CARDS_WIDE / Mission.GAME_CARD.y >= Mission.ACTIVITIES.size())
	var Tracker := load("res://scripts/learning/mission_tracker.gd")
	for kind: String in load("res://scripts/learning/curriculum.gd").KIND_NAMES:
		var tracker: Control = Tracker.new()
		tracker.kind = kind
		_show(tracker)
		ListenManager.progress_changed.emit(4, 7)
		_check("run: %s: four of seven pieces" % kind, Tracker.OF_KIND.has(kind) and tracker._pictures.size() == 7 and tracker._pictures.filter(func(p: Control) -> bool: return p.modulate == Color.WHITE).size() == 4)
	var magic: Control = load("res://scripts/ui/letter_magic.gd").new()
	_show(magic)
	magic.call("play", "02_ba")
	await _wait(1.4)
	_check("run: the letter's magic holds its picture while it shows", load("res://scripts/story/letter_pictures.gd")._kept.has("02_ba"))


func _feast() -> void:
	_show(load("res://scripts/ui/home_hub.gd").new())
	await _wait(2.0)
	_page.call("start_home_tour", true)
	await _wait(2.6)
	await _shot("tour")
	for tour: Node in get_tree().root.find_children("CoachOverlay*", "", true, false):
		tour.queue_free()
	await _wait(0.3)
	var badge := _page.get("_festival_badge") as Control
	for one: Array in [["ramadan", true, false], ["boishakh", true, true]]:
		badge.set("kind", one[0])
		badge.set("lanterns", one[1])
		badge.set("flags", one[2])
		badge.call("refresh")
		await _wait(0.6)
		await _shot("feast_" + str(one[0]))


func _bridge_rules() -> void:
	_stages(1)
	var told := {"n": 0}
	for stage in [1, 2, 5]:
		var bridge := Bridge.new()
		bridge.stage = stage
		bridge.finished.connect(func() -> void: told["n"] += 1)
		_show(bridge)
		get_tree().paused = true
		await get_tree().create_timer(0.4, true).timeout
		_check("bridge %d: five questions of three letters" % stage, bridge._round_ids.size() == 5 and bridge._choice_row.get_child_count() == 3)
		var stats := JSON.stringify(ListenManager.get_letter_stats())
		var wrong := ""
		for card: Node in bridge._choice_row.get_children():
			if card.name != "Pick_" + bridge._round_ids[0]:
				wrong = str(card.name).trim_prefix("Pick_")
				(card as Button).pressed.emit()
				break
		_check("bridge %d: a wrong pick loses nothing and takes no card away" % stage, bridge._round == 0 and bridge._planks == 0 and bridge._choice_row.get_child_count() == 3 and not wrong.is_empty())
		for i in 5:
			for card: Node in bridge._choice_row.get_children():
				if card.name == "Pick_" + bridge._round_ids[bridge._round]:
					(card as Button).pressed.emit()
					(card as Button).pressed.emit()   # (twice, quickly)
			_check("bridge %d: piece %d" % [stage, i + 1], bridge._planks == i + 1)
			await get_tree().create_timer(1.45, true).timeout
		await get_tree().create_timer(1.0, true).timeout
		var saved: Dictionary = ListenManager.get_letter_stats()
		_check("bridge %d: what was answered counts, right and wrong" % stage, JSON.stringify(saved) != stats and int((saved.get(bridge._round_ids[0], {}) as Dictionary).get("wrong", 0)) >= 1)
		if stage == 1:
			await get_tree().create_timer(5.6, true).timeout
			_check("bridge: both are over, everybody is glad", bridge._done_button.visible and bridge._friend.position.x > 3.5 and bridge._hero.position.x > 4.0)
			bridge._done_button.pressed.emit()
			bridge._done_button.pressed.emit()
		else:
			(bridge.find_child("Close", true, false) as Button).pressed.emit()
		get_tree().paused = false
		await _wait(0.2)
	_check("bridge: says once each time that it is over", told["n"] == 3, told)


func _intro_rules() -> void:
	for one: Array in [[1, 1, 3], [1, 2, 2], [4, 3, 2]]:
		var intro: Dictionary = ListenManager.get_level_intro(one[0], one[1])
		_with(Intro.new(), {"intro": intro})
		await _wait(0.2)
		var cards := _page.find_children("Letter_*", "Button", true, false)
		var ids: Array = (intro["items"] as Array).map(func(item: Dictionary) -> String: return str(item["id"]))
		_check("new letters %d.%d: %d cards from right to left" % one, cards.size() == one[2] and cards.map(func(c: Node) -> String: return str(c.get("item_id"))) == ids and (cards[0] as Control).position.x > (cards[1] as Control).position.x)
	await _wait(1.0)
	_check("new letters: each says itself and glows", ListenManager.is_letter_playing() or bool(_page.find_children("Letter_*", "Button", true, false)[0].call("is_lit")))
	_page.find_children("Letter_*", "Button", true, false)[1].emit_signal("asked")
	await _wait(0.2)
	_check("new letters: touched, only that one glows", _page.find_children("Letter_*", "Button", true, false).filter(func(c: Node) -> bool: return bool(c.call("is_lit"))).size() == 1 and bool(_page.find_children("Letter_*", "Button", true, false)[1].call("is_lit")))
	var told := {"n": 0}
	_page.connect("finished", func() -> void: told["n"] += 1)
	_press("Go")
	_press("Go")
	await _wait(0.2)
	_check("new letters: চলো খেলি, once", told["n"] == 1 and not is_instance_valid(_page))
	for level in range(1, 6):
		var intro: Dictionary = ListenManager.get_level_intro(6, level)
		if intro.is_empty():
			continue
		_with(Intro.new(), {"intro": intro})
		await _wait(0.1)
		var rows := _page.find_children("Forms_*", "Button", true, false)
		var good := rows.size() == (intro["items"] as Array).size()
		for i in rows.size():
			for k in 4:
				var label := rows[i].find_child("Form_%s" % Intro.FORM_KEYS[k], true, false) as Label
				good = good and label != null and label.text == str(intro["items"][i]["forms"][k])
			good = good and (rows[i].find_child("Form_isolated", true, false) as Control).position.x > (rows[i].find_child("Form_final", true, false) as Control).position.x and (rows[i].find_child("Focus", true, false) != null) == (str(intro["items"][i]["focus_form"]) in Intro.FORM_KEYS)
		_check("letter shapes, level %d: the four shapes from right to left, the asked one golden" % level, good)


func _goodbye_rules() -> void:
	var told := {"n": 0, "more": false}
	for night in [false, true]:
		var bye := Goodbye.new()
		bye.night = night
		bye.closed.connect(func(more: bool) -> void:
			told["n"] += 1
			told["more"] = more)
		_show(bye)
		await _wait(0.4)
		_check("goodbye: with the child's name", _text(bye).contains("আয়েশা") and (bye.find_child("Fireflies", true, false) != null) == night)
		if night:
			_back_key()
		else:
			_press("Ok")
		await _wait(0.2)
	_check("goodbye: ঠিক আছে and Back end the day", told["n"] == 2 and not told["more"])
	var late := Goodbye.new()
	late.closed.connect(func(more: bool) -> void: told["more"] = more)
	_show(late)
	await _wait(0.2)
	_press("More")
	await _wait(0.2)
	_check("goodbye: more time asks the grown-ups' sum", late.get_node_or_null("Gate") != null and is_instance_valid(late))
	late.get_node("Gate").emit_signal("passed")
	await _wait(0.2)
	_check("goodbye: then five minutes more", told["more"] and not is_instance_valid(late))
	for word in ["streak", "হারাবে", "মিস"]:
		_check("goodbye: nothing about losing (%s)" % word, not FileAccess.get_file_as_string("res://scripts/ui/goodbye_card.gd").replace("nothing about\n## streaks", "").contains("\"%s" % word))


func _result_rules() -> void:
	var done := {"n": 0}
	var once := func() -> void: done["n"] += 1
	_result({"main": ["পরের লেভেল", once], "again": once, "home": once})
	await _wait(1.8)
	_check("result: two stars of three", [1, 2, 3].map(func(i: int) -> bool: return (_find("Star_%d" % i) as Control).modulate == Color.WHITE) == [true, true, false] and (_find("Star_2") as Control).scale == Vector2.ONE)
	_check("result: the missed letters to hear again", _page.find_children("Revise_*", "Button", true, false).size() == 2)
	_press("Revise_02_ba")
	await _wait(0.1)
	_check("result: touched, it says itself", ListenManager.is_letter_playing())
	_press("Main")
	_check("result: one press locks every button", done["n"] == 1 and (_find("Again") as Button).disabled and (_find("Home") as Button).disabled)
	_result({"revise": [], "learned": 7})
	await _wait(0.2)
	_check("result: nothing missed", _text(_page).contains("সব হরফ শুনে ঠিক ধরেছ") and _page.find_children("Revise_*", "Button", true, false).is_empty())
	_result({"score": {"value": 640, "best": 640, "new": true}, "revise": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal"]})
	await _wait(3.0)
	_check("result: points that count up, a new record, six letters at most", (_find("Score") as Label).text == "৬৪০" and _find("NewTag") != null and _page.find_children("Revise_*", "Button", true, false).size() == 6)


func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	var long_name := "মুহাম্মাদ আব্দুল্লাহ আল মাহমুদ"
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		HeroProfile.save_profile("bd_salwar", 0, long_name)
		_way(2, 2)
		_show(WorldMap.new())
		await _wait(0.9)
		_look_over("%s map" % box)
		var discs: Array = range(1, 7).map(func(i: int) -> Rect2: return Rect2((_find("Stop%d" % i) as Control).position + Vector2(57, 0), Vector2(116, 200)))
		var apart := true
		for a in 6:
			for b in range(a + 1, 6):
				apart = apart and not (discs[a] as Rect2).intersects(discs[b])
		_check("%s map: no number lies on another" % box, apart, discs)
		await _shot("fit_map_%dx%d" % [box.x, box.y])
		_stages(6)
		for stage in range(1, 7):
			_with(Sheet.new(), {"stage": stage, "level": 1})
			await _wait(0.4)
			_look_over("%s card %d" % [box, stage])
		await _shot("fit_card_%dx%d" % [box.x, box.y])
		for one: Array in [[1, 1], [1, 2], [6, 1], [6, 2], [6, 3]]:
			_with(Intro.new(), {"intro": ListenManager.get_level_intro(one[0], one[1])})
			await _wait(0.4)
			_look_over("%s new letters %s" % [box, one])
		await _shot("fit_intro_%dx%d" % [box.x, box.y])
		for night in [false, true]:
			_with(Goodbye.new(), {"night": night})
			await _wait(0.4)
			_look_over("%s goodbye" % box)
		_with(Bridge.new(), {"stage": 1})
		await _wait(1.0)
		_look_over("%s bridge" % box)
		await _shot("fit_bridge_%dx%d" % [box.x, box.y])
		_page.set("_round", 5)
		_page.call("_next_round")
		_look_over("%s bridge done" % box)
		var hunts: Array = preload("res://scripts/family/home_hunt.gd").SHAPE_HUNTS.values()
		hunts.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
		for more: Dictionary in [{}, {"note": "ঘরে খুঁজে দেখো: " + str(hunts[0])}, {"note": "ঘরে খুঁজে দেখো: " + str(hunts[0]), "revise": []}, {"title": "অভিনন্দন! সব স্টেজ শেষ!", "revise": [], "write": {"text": "খাতায় লেখো: এই অক্ষরগুলো লিখে বড়দের দেখাও", "letters": "   ".join(ListenManager.get_stage_letters(5).map(func(l: Dictionary) -> String: return str(l["letter"])))}},
				{"glad": false, "title": "দারুণ চেষ্টা!", "score": {"value": 123456, "best": 1234567, "new": true}, "praise": "আরেকবার দৌড়ালেই পারবে!"}]:
			_result(more.merged({"praise": "সাবাশ, %s!" % long_name}))
			await _wait(0.4)
			_look_over("%s result %s" % [box, more.keys()])
		await _shot("fit_result_%dx%d" % [box.x, box.y])
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")


func _look_over(where: String) -> void:
	var screen := Rect2(Vector2.ZERO, _frame.size).grow(1.0)
	var bad: Array[String] = []
	for label: Label in _page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.is_queued_for_deletion():
			continue
		var scrolled := false
		var up: Node = label
		while up and up != _page:
			scrolled = scrolled or up is ScrollContainer
			up = up.get_parent()
		if not scrolled and not screen.encloses(label.get_global_rect()):
			bad.append("off the screen: " + label.text)
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			if label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > label.size.x + 2.0:
				bad.append("too wide: " + label.text)
		elif label.get_minimum_size().y > maxf(label.custom_minimum_size.y, label.size.y) + 14.0 or label.get_line_count() * label.get_theme_font_size("font_size") * 1.25 > maxf(label.custom_minimum_size.y, label.size.y) + 14.0:
			bad.append("too tall: " + label.text)
	_check(where, bad.is_empty(), bad)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_way(2, 2)
	var only := _env("LS_ONLY", "")
	var list: Array = [["map", func() -> void: _show(WorldMap.new())], ["card", func() -> void: _with(Sheet.new(), {"stage": 1})], ["bridge", func() -> void: _with(Bridge.new(), {"stage": 1})],
		["new letters", func() -> void: _with(Intro.new(), {"intro": ListenManager.get_level_intro(1, 1)})], ["goodbye", func() -> void: _with(Goodbye.new(), {"night": true})], ["result", func() -> void: _result({})]]
	for one: Array in list.filter(func(l: Array) -> bool: return only.is_empty() or l[0] == only):
		var start := Time.get_ticks_msec()
		(one[1] as Callable).call()
		await RenderingServer.frame_post_draw
		var opened := Time.get_ticks_msec() - start
		await _wait(10.2 if _env("LS_LEVEL", "high") == "low" else 4.0)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 400:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-12s open %3d ms draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [one[0], opened, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[200], times[380], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


# =============================================================================
# The films
# =============================================================================

var _finger: Control


class Finger extends Control:
	var down: float = 0.0
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 34.0 - 8.0 * down, Color(1, 1, 1, 0.55), true, -1.0, true)
		draw_arc(Vector2.ZERO, 34.0 - 8.0 * down, 0.0, TAU, 32, Color(0.05, 0.3, 0.2, 0.9), 4.0, true)


func _touch(node_name: String, wait: float) -> void:
	var button := _find(node_name)
	if button == null:
		print("CHECK FAIL: film: no ", node_name)
		return
	await _tap(button, wait)


func _tap(button: Button, wait: float) -> void:
	var go := create_tween()
	go.tween_property(_finger, "position", button.get_global_rect().get_center(), 0.5).set_trans(Tween.TRANS_SINE)
	await go.finished
	_finger.set("down", 1.0)
	button.button_down.emit()
	await _wait(0.1)
	button.button_up.emit()
	button.pressed.emit()
	_finger.set("down", 0.0)
	await _wait(wait)


func _begin_film(at: Vector2) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_finger = Finger.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = at
	layer.add_child(_finger)
	return layer


## The way through the village: a new place opens, a locked one, two cards.
func _film() -> void:
	AudioManager.start_menu_music(0.5)
	_way(2, 0)
	SaveManager.set_setting(WorldMap.SEEN_KEY, 2)
	var layer := _begin_film(Vector2(900, 800))
	_show(WorldMap.new())
	await _wait(6.0)
	await _touch("Stop5", 2.6)
	await _touch("Stop3", 3.4)
	await _tap(_page.get_node("StageSheet").find_child("Close", true, false), 1.4)
	await _touch("Stop1", 3.0)
	await _tap(_page.get_node("StageSheet").find_child("Level_4", true, false), 1.4)
	layer.queue_free()


## The whole bridge, one slip in it.
func _film2() -> void:
	AudioManager.start_menu_music(0.5)
	_stages(1)
	var layer := _begin_film(Vector2(900, 860))
	_with(Bridge.new(), {"stage": 1})
	await _wait(3.4)
	for i in 5:
		var answer: String = _page.get("_round_ids")[i]
		if i == 1:
			for card: Node in _page.get("_choice_row").get_children():
				if card.name != "Pick_" + answer:
					await _tap(card as Button, 2.4)
					break
		await _touch("Pick_" + answer, 3.2)
	await _wait(6.4)
	await _touch("Done", 0.2)
	layer.queue_free()


## The new letters of a level, and the letter shapes.
func _film3() -> void:
	_stages(0)
	var layer := _begin_film(Vector2(900, 860))
	_with(Intro.new(), {"intro": ListenManager.get_level_intro(1, 1)})
	await _wait(6.8)
	await _tap(_page.find_children("Letter_*", "Button", true, false)[1] as Button, 0.1)
	_page.call("_on_tile_pressed", 1)
	await _wait(1.8)
	_with(Intro.new(), {"intro": ListenManager.get_level_intro(6, 2)})
	await _wait(6.4)
	layer.queue_free()


## How runs end, and the goodbyes.
func _film4() -> void:
	var layer := _begin_film(Vector2(900, 860))
	_result({})
	await _wait(3.6)
	await _touch("Revise_02_ba", 1.8)
	await _touch("Revise_24_mim", 1.8)
	_result({"title": "দারুণ চেষ্টা!", "glad": false, "praise": "আরেকবার দৌড়ালেই পারবে!", "score": {"value": 640, "best": 980, "new": false}, "chips": [["মুদ্রা: ২৪", Color("D99A1E")], ["পথ: ৩১২ মিটার", Color("3F7FA8")]], "revise": ["03_ta"], "main": ["আবার খেলি", _nothing]})
	await _wait(5.0)
	for night in [false, true]:
		_with(Goodbye.new(), {"night": night})
		await _wait(6.4)
	layer.queue_free()
