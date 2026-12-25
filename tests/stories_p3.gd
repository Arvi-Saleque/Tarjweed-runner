extends Node
## Pictures, a film and checks of গল্পের বই, হাতেখড়ি সনদ, আজ তুমি শিক্ষক and ঘরে খুঁজে দেখো (P3 scene 13E).
##   ST_DIR=<folder> ST_WANT=pages|rules|fit|cost|film ST_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/stories_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const StoryScene = preload("res://scripts/ui/story_scene.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
const Card = preload("res://scripts/ui/certificate_card.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const ShelfPage = preload("res://scripts/ui/shelf_page.gd")
const Teacher = preload("res://scripts/ui/teacher_mode.gd")
const Hunt = preload("res://scripts/ui/home_hunt_card.gd")
const Festival = preload("res://scripts/family/festival.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")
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
	GraphicsSettings.set_level(_env("ST_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("ST_HERO", "bd_salwar"), 0, "আয়েশা")
	for want in _env("ST_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("stories_p3: %d passed, %d failed" % [_passed, _failed])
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
	if not OS.has_environment("ST_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("ST_DIR"), OS.get_environment("ST_TAG"), shot_name])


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


func _scenes() -> void:
	for kind in _env("ST_KIND", ",".join(StoryStage.SCENES.keys())).split(","):
		_show(StoryStage.new().setup(kind, 1))
		await _wait(float(_env("ST_AT", "2.0")))
		await _shot("scene_" + kind)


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


func _story(pages: Array, number: int) -> Control:
	var story := StoryScene.new()
	story.pages = pages
	story.number = number
	return _show(story)


func _pages() -> void:
	_stages(6)
	_story(StoryData.get_pages(1, "start"), 1)
	await _wait(2.2)
	await _shot("story")
	for i in 3:
		_press("Next")
		await _wait(1.9)
		await _shot("story_%d" % (i + 2))
	SaveManager.set_setting(Certificates.SHOWN_KEY, [1, 5, 6])
	for stage in [1, 5, 6]:
		var card := Card.new()
		card.stage = stage
		_show(card)
		await _wait(1.4)
		await _shot("certificate_%d" % stage)
	_stages(3)
	_show(ShelfPage.stories())
	await _wait(1.2)
	await _shot("shelf_stories")
	_show(ShelfPage.certificates())
	await _wait(1.2)
	await _shot("shelf_certificates")
	_stages(0)
	_show(ShelfPage.certificates())
	await _wait(1.2)
	await _shot("shelf_empty")
	_stages(2)
	_show(Teacher.new())
	await _wait(1.6)
	await _shot("teacher")
	_press("Hear")
	await _wait(1.0)
	await _shot("teacher_hear")
	_press("Right")
	await _wait(0.9)
	await _shot("teacher_right")
	for i in 7:
		_press("Next")
		await _wait(0.1)
	await _wait(1.0)
	await _shot("teacher_thanks")
	_show(Hunt.new())
	await _wait(1.6)
	await _shot("hunt")
	_press("Found")
	await _wait(1.0)
	await _shot("hunt_found")


# =============================================================================
# Checks
# =============================================================================

func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			out += label.text + "\n"
	return out


func _all_pages() -> Array:
	var out: Array = []
	for stage: int in StoryData.STORIES:
		for part in ["start", "end"]:
			out += StoryData.get_pages(stage, part)
	for one in ["ramadan", "eid_fitr", "eid_adha", "boishakh", "bijoy"]:
		out += Festival.get_pages(one)
	return out


func _rules() -> void:
	await _story_rules()
	await _certificate_rules()
	await _teacher_rules()
	await _hunt_rules()


func _story_rules() -> void:
	var missing: Array = _all_pages().filter(func(page: Array) -> bool: return not StoryStage.SCENES.has(str(page[0])))
	_check("story: a place for every page of every story and festival", _all_pages().size() >= 34 and missing.is_empty(), [_all_pages().size(), missing])
	_stages(0)
	var seen: Variant = SaveManager.get_setting(StoryData.SEEN_KEY, [])
	_show(ShelfPage.stories())
	await _wait(0.4)
	var cards := func() -> Array: return _page.find_children("Card_*", "Button", true, false)
	_check("shelf: six stories, only the first one open", cards.call().size() == 6 and _page.find_children("Card_*", "Button", true, false).filter(func(n: Node) -> bool: return _text(n).contains("এখনো বন্ধ")).size() == 5)
	_press("Card_3")
	_check("shelf: a closed one stays closed", _page.get_node_or_null("Story") == null)
	_press("Card_1")
	await _wait(0.6)
	var story := _page.get_node_or_null("Story") as Control
	_check("story: opens at its first page", story != null and int(story.get("_index")) == 0 and _text(story).contains(str(StoryData.get_pages(1, "start")[0][1]).left(20)))
	_check("story: the end only when the stage is finished", (story.get("pages") as Array).size() == 4)
	_check("story: what lies under it is not drawn", get_tree().root.disable_3d)
	story.call("turn", -1)
	_check("story: nothing before the first page", int(story.get("_index")) == 0)
	for i in 4:
		(story.find_child("Next", true, false) as Button).pressed.emit()
		(story.find_child("Next", true, false) as Button).pressed.emit()   # (twice, quickly)
		await _wait(0.7)
	_check("story: page by page to the last one", int(story.get("_index")) == 3 and (story.find_child("End", true, false) as Control).visible and not (story.find_child("Next", true, false) as Control).visible)
	_check("story: with the child's own name", _text(story).contains("ধানক্ষেতের পথে"))
	(story.find_child("Prev", true, false) as Button).pressed.emit()
	await _wait(0.7)
	_check("story: and back, with the name in it", int(story.get("_index")) == 2 and _text(story).contains("আয়েশা"))
	_back_key()
	await _wait(0.2)
	_check("story: Back ends it, the shelf is there, the village is drawn again", _page.get_node_or_null("Story") == null and is_instance_valid(_page) and not get_tree().root.disable_3d)
	_check("story: looking changes no save", str(SaveManager.get_setting(StoryData.SEEN_KEY, [])) == str(seen))
	_stages(6)
	_show(ShelfPage.stories())
	await _wait(0.3)
	_check("shelf: all six open at the end, with their closing pages", _page.find_children("Card_*", "Button", true, false).filter(func(n: Node) -> bool: return _text(n).contains("এখনো বন্ধ")).is_empty() and ShelfPage.story_pages(1).size() == 6)
	# In a run: over the paused game, and it says when it is over.
	var told := {"n": 0}
	var over := StoryScene.new()
	over.pages = StoryData.get_pages(2, "start")
	over.number = 2
	over.finished.connect(func() -> void: told["n"] += 1)
	_show(over)
	get_tree().paused = true
	await get_tree().create_timer(0.7, true).timeout
	over.turn(1)
	await get_tree().create_timer(0.8, true).timeout
	_check("story: goes on while the game is paused", over._index == 1 and not over._turning)
	(over.find_child("End", true, false) as Button).pressed.emit()
	(over.find_child("Close", true, false) as Button).pressed.emit()
	get_tree().paused = false
	await _wait(0.2)
	_check("story: says once that it is over", told["n"] == 1)
	var none := StoryScene.new()
	none.finished.connect(func() -> void: told["n"] += 1)
	add_child(none)
	await _wait(0.2)
	_check("story: without pages it is over at once", told["n"] == 2 and not is_instance_valid(none))


func _certificate_rules() -> void:
	_stages(0)
	SaveManager.set_setting(Certificates.SHOWN_KEY, [])
	_show(ShelfPage.certificates())
	await _wait(0.3)
	_check("certificates: a friendly empty page", _find("Empty") != null and _text(_page).contains("প্রথম সনদ আসবে"))
	_stages(5)
	var dates := str(SaveManager.get_setting(Certificates.KEY, {}))
	_show(ShelfPage.certificates())
	await _wait(0.3)
	_check("certificates: one for every finished stage, all new", _page.find_children("Card_*", "Button", true, false).size() == 5 and _page.find_children("NewTag", "Control", true, false).size() == 5)
	_press("Card_1")
	await _wait(0.3)
	var card := _page.get_node_or_null("Certificate") as Control
	_check("certificate: the first time the letters come one by one", card != null and (card.find_child("Letter_6", true, false) as Control).scale.x < 0.5 and (card.find_child("Seal", true, false) as Control).modulate.a < 0.1)
	await _wait(2.6)
	_check("certificate: then everything is on it", (card.find_child("Letter_6", true, false) as Control).scale == Vector2.ONE and (card.find_child("Seal", true, false) as Control).modulate.a > 0.99)
	var text := _text(card)
	_check("certificate: name, stage and the day it was finished, from what is saved", text.contains("আয়েশা") and text.contains(ListenManager.get_stage_name(1)) and text.contains("১৩ ডিসেম্বর ২০২৬"), text)
	var letters: Array = ListenManager.get_stage_letters(1).map(func(l: Dictionary) -> String: return str(l["letter"]))
	var tiles: Array = card.get("_tiles")
	_check("certificate: its letters, from right to left", tiles.map(func(t: Control) -> String: return (t.get_node("Text") as Label).text) == letters and tiles[0].position.x > tiles[1].position.x)
	(card.find_child("Paper", true, false) as Control).gui_input.emit(_click())
	_check("certificate: a touch takes the buttons away for a clean picture", not (card.find_child("Buttons", true, false) as Control).visible)
	(card.find_child("Paper", true, false) as Control).gui_input.emit(_click())
	_check("certificate: another brings them back", (card.find_child("Buttons", true, false) as Control).visible)
	_back_key()
	await _wait(0.4)
	_check("certificate: Back goes to the others", _page.get_node_or_null("Certificate") == null and is_instance_valid(_page))
	_press("Card_1")
	await _wait(0.1)
	_check("certificate: the next time it is there at once", (_page.get_node("Certificate").find_child("Letter_6", true, false) as Control).scale == Vector2.ONE)
	_check("certificates: looking changes no date", str(SaveManager.get_setting(Certificates.KEY, {})) == dates and Certificates.was_shown(1) and not Certificates.was_shown(2))
	HeroProfile.save_profile("bd_salwar", 0, "")
	var plain := Card.new()
	plain.stage = 2
	_show(plain)
	await _wait(0.1)
	_check("certificate: without a name it is for ছোট্ট বন্ধু", _text(plain).contains("ছোট্ট বন্ধু"))
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")


func _click() -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	return event


func _teacher_rules() -> void:
	_stages(1)
	SaveManager.set_setting(Certificates.TEACHER_KEY, {"sessions": 2, "letters": 9})
	_show(Teacher.new())
	await _wait(0.5)
	var met := ListenManager.get_reached_letter_ids()
	_check("teacher: only letters the child has met", (_page.get("_letters") as Array).size() == mini(7, met.size()) and (_page.get("_letters") as Array).all(func(l: Dictionary) -> bool: return met.has(str(l["id"]))))
	_check("teacher: the name is told to the grown-up only", (_find("LetterName") as Label).text.is_empty() and (_find("ForGrownUps") as Label).text.contains(str(_page.get("_letters")[0]["bangla"])))
	_press("Hear")
	await _wait(0.1)
	_check("teacher: শুনে নিই says it and shows the name", ListenManager.is_letter_playing() and (_find("LetterName") as Label).text == str(_page.get("_letters")[0]["bangla"]))
	_press("Right")
	_press("Right")   # (twice, quickly: counted once)
	_check("teacher: right is counted once", int(_page.get("_taught")) == 1)
	await _wait(1.8)
	_check("teacher: and goes on by itself", int(_page.get("_index")) == 1)
	_press("Right")
	await _wait(0.2)
	_press("Next")
	await _wait(1.8)
	_check("teacher: পরেরটা in the meantime does not skip one", int(_page.get("_index")) == 2, _page.get("_index"))
	while int(_page.get("_index")) < (_page.get("_letters") as Array).size():
		_press("Next")
		await _wait(0.05)
	await _wait(0.3)
	var stats := Certificates.get_teacher_stats()
	_check("teacher: thanks at the end, counted for the grown-ups' page", _text(_page).contains("২টা অক্ষর শেখালে") and int(stats["sessions"]) == 3 and int(stats["letters"]) == 11, stats)
	_press("Ok")
	await _wait(0.4)
	_check("teacher: closes", not is_instance_valid(_page))
	for i in FamilyPlay.PARTNERS.size():
		FamilyPlay.set_mode(FamilyPlay.TURNS, FamilyPlay.PARTNERS[i])
		_show(Teacher.new())
		await _wait(0.1)
		_check("teacher: %s listens" % FamilyPlay.PARTNERS[i], str((_page.get("_room").get("_grown") as Dictionary)["kind"]) == str(Teacher.FamilyRoom.FamilyPictures.FACES[FamilyPlay.PARTNERS[i]]))
	FamilyPlay.set_mode(FamilyPlay.SOLO)


func _hunt_rules() -> void:
	var before := HomeHunt.get_found_count()
	_show(Hunt.new())
	await _wait(0.4)
	var first := str((_page.get("_hunt") as Dictionary)["text"])
	_check("hunt: a letter and what to look for", (_find("Letter") as Label).text == str((_page.get("_hunt") as Dictionary)["letter"]) and (_find("Words") as Label).text == first)
	_press("Found")
	_press("Found")
	_check("hunt: found is counted once", HomeHunt.get_found_count() == before + 1 and (_find("Words") as Label).text.contains("খুঁজে পেয়েছ"))
	_press("Other")
	await _wait(0.1)
	_check("hunt: another one", str((_page.get("_hunt") as Dictionary)["text"]) != first and not (_find("Found") as Button).disabled)
	_back_key()
	await _wait(0.4)
	_check("hunt: Back closes it", not is_instance_valid(_page))
	for file in ["res://scripts/ui/home_hunt_card.gd", "res://scripts/ui/teacher_mode.gd", "res://scripts/ui/family_room.gd"]:
		var code := FileAccess.get_file_as_string(file)
		_check("no camera and no microphone: " + file.get_file(), not code.contains("CameraFeed") and not code.contains("CameraServer") and not code.contains("AudioStreamMicrophone") and not code.contains("AudioEffectCapture"))


func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	var long_name := "মুহাম্মাদ আব্দুল্লাহ আল মাহমুদ"
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		_stages(6)
		SaveManager.set_setting(Certificates.SHOWN_KEY, [1, 2, 3, 4, 5, 6])
		for name_now in ["আয়েশা", long_name]:
			HeroProfile.save_profile("bd_salwar", 0, name_now)
			var pages := _all_pages()
			for i in range(0, pages.size(), 1 if box.x == 1600 else 5):
				_story([pages[i]], 1)
				await _wait(0.05)
				_look_over("%s story %d" % [box, i])
			for stage in range(1, 7):
				var card := Card.new()
				card.stage = stage
				_show(card)
				await _wait(0.4)
				_look_over("%s certificate %d" % [box, stage])
			await _shot("fit_certificate_%s_%dx%d" % ["long" if name_now == long_name else "name", box.x, box.y])
			_show(Teacher.new())
			await _wait(0.5)
			_press("Right")
			_look_over("%s teacher" % box)
			await _shot("fit_teacher_%dx%d" % [box.x, box.y])
			_page.set("_index", 99)
			_page.call("_show_letter")
			_look_over("%s teacher thanks" % box)
			_show(Hunt.new())
			await _wait(0.5)
			for hunt in HomeHunt.SHAPE_HUNTS.values() + HomeHunt.ANY_LETTER_HUNTS.map(func(t: String) -> String: return t % "ب"):
				_page.call("_say", hunt, Color.BLACK)
				_look_over("%s hunt" % box)
			_press("Found")
			_look_over("%s hunt found" % box)
			await _shot("fit_hunt_%dx%d" % [box.x, box.y])
		for shelf in [ShelfPage.stories(), ShelfPage.certificates()]:
			_show(shelf)
			await _wait(0.6)
			_look_over("%s shelf" % box)
		_story(StoryData.get_pages(1, "start"), 1)
		await _wait(2.0)
		await _shot("fit_story_%dx%d" % [box.x, box.y])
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
	_stages(6)
	SaveManager.set_setting(Certificates.SHOWN_KEY, [1])
	var list: Array = [["shelf", func() -> void: _show(ShelfPage.stories())], ["certificate", func() -> void: _show(Card.new())], ["teacher", func() -> void: _show(Teacher.new())], ["hunt", func() -> void: _show(Hunt.new())]]
	for kind: String in ["village_calm", "ghat", "fair", "forest", "iftar", "letters_home"]:
		list.append(["story " + kind, func() -> void: _story([[kind, "পরীক্ষা"]], 1)])
	for one: Array in list:
		var start := Time.get_ticks_msec()
		(one[1] as Callable).call()
		await RenderingServer.frame_post_draw
		var opened := Time.get_ticks_msec() - start
		await _wait(9.8 if str(one[0]).begins_with("story") and _env("ST_LEVEL", "high") == "low" else 3.6)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 400:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-18s open %3d ms draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [one[0], opened, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[200], times[380], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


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


## The storybook: the shelf, the first story to its end, a festival.
func _film() -> void:
	AudioManager.start_menu_music(0.5)
	_stages(1)
	var layer := _begin_film(Vector2(900, 800))
	_show(ShelfPage.stories())
	await _wait(2.4)
	await _touch("Card_1", 4.6)
	for i in 5:
		await _tap(_page.get_node("Story").find_child("Next", true, false), 4.4)
	await _tap(_page.get_node("Story").find_child("End", true, false), 1.4)
	for kind in ["ramadan_moon", "eid_morning", "boishakh_mela", "bijoy_flag"]:
		for page: Array in _all_pages():
			if page[0] == kind:
				_story([page], 1)
				break
		await _wait(4.2)
	layer.queue_free()


## The certificate given for the first time, the clean picture, the others.
func _film2() -> void:
	AudioManager.start_menu_music(0.5)
	_stages(4)
	SaveManager.set_setting(Certificates.SHOWN_KEY, [1, 2, 3])
	var layer := _begin_film(Vector2(900, 800))
	_show(ShelfPage.certificates())
	await _wait(2.4)
	await _touch("Card_4", 5.0)
	(_page.get_node("Certificate").find_child("Paper", true, false) as Control).gui_input.emit(_click())
	await _wait(2.4)
	(_page.get_node("Certificate").find_child("Paper", true, false) as Control).gui_input.emit(_click())
	await _wait(0.8)
	await _tap(_page.get_node("Certificate").find_child("Close", true, false), 1.2)
	await _touch("Card_1", 2.6)
	layer.queue_free()


## আজ তুমি শিক্ষক and ঘরে খুঁজে দেখো.
func _film3() -> void:
	AudioManager.start_menu_music(0.5)
	_stages(1)
	var layer := _begin_film(Vector2(900, 800))
	_show(Teacher.new())
	await _wait(3.0)
	for i in 3:
		await _touch("Hear", 2.0)
		await _touch("Right", 2.6)
	while int(_page.get("_index")) < (_page.get("_letters") as Array).size():
		_press("Next")
		await _wait(0.12)
	await _wait(3.4)
	_show(Hunt.new())
	await _wait(3.6)
	await _touch("Found", 3.4)
	await _touch("Other", 3.0)
	await _touch("Other", 3.0)
	await _touch("Found", 3.0)
	layer.queue_free()
