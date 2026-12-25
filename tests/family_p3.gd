extends Node
## Pictures, a film and checks of "পরিবারের সাথে" and "গেমের যাত্রা" (P3 scene 13B).
##   FAM_DIR=<folder> FAM_WANT=pages|rules|fit|cost|film FAM_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/family_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Corner = preload("res://scripts/ui/family_corner.gd")
const GameJourney = preload("res://scripts/ui/game_journey_screen.gd")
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
	GraphicsSettings.set_level(_env("FAM_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("FAM_HERO", "bd_salwar"), 0, "আয়েশা")
	for want in _env("FAM_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("family_p3: %d passed, %d failed" % [_passed, _failed])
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
	if not OS.has_environment("FAM_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("FAM_DIR"), OS.get_environment("FAM_TAG"), shot_name])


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


func _save(missions: int, world2: int = 0) -> void:
	SaveManager.set_setting(Journey.KEY, {})
	for i in missions:
		Journey.complete(Curriculum.missions_of("letters")[i], 3)
	for i in world2:
		Journey.complete(Curriculum.missions_of("joined")[i], 3)


func _pages() -> void:
	_save(6)
	_show(Corner.new())
	await _wait(1.6)
	await _shot("family")
	_press("Card_together")
	await _wait(0.8)
	await _shot("mode_solo")
	_press("Partner_4")
	await _wait(0.4)
	await _shot("mode_turns")
	_press("Mode_grownup_says")
	await _wait(0.4)
	await _shot("mode_says")
	_show(GameJourney.new())
	await _wait(1.2)
	await _shot("path")
	_press("World_letters")
	await _wait(0.8)
	await _shot("world_letters")
	_page.get_node("WorldPopup").free()
	_press("World_shaddah")
	await _wait(0.8)
	await _shot("world_shaddah")
	_page.get_node("WorldPopup").free()
	for tab in ["steps", "tips"]:
		_press("Tab_" + tab)
		await _wait(0.4)
		await _shot(tab)
	_press("ShowToursAgain")
	await _wait(0.5)
	await _shot("again")
	_save(17, 5)
	_show(GameJourney.new())
	await _wait(0.8)
	await _shot("path_world2")


func _rules() -> void:
	FamilyPlay.set_mode(FamilyPlay.SOLO)
	_save(3)
	_show(Corner.new())
	await _wait(0.6)
	_check("family: four cards", _page.find_children("Card_*", "Button", true, false).size() == 4)
	_check("family: the pictures are the child's own hero", _page.find_children("Scene*", "Control", true, false).size() == 3)
	for one: Array in [["together", "ModePopup"], ["teacher", ""], ["hunt", ""], ["certificate", ""]]:
		var before: int = _page.get_child_count() + int((_page.get("_root") as Control).get_child_count())
		_press("Card_%s" % one[0])
		await _wait(0.5)
		_check("family: %s opens" % one[0], _page.get_child_count() + int((_page.get("_root") as Control).get_child_count()) == before + 1)
		_back_key()
		await _wait(0.5)
		_check("family: Back closes %s only" % one[0], is_instance_valid(_page) and _page.get_child_count() + int((_page.get("_root") as Control).get_child_count()) == before)
	# Every way of playing counts as before; nothing is chosen until "ঠিক আছে".
	var told := []
	_page.connect("mode_changed", func() -> void: told.append(FamilyPlay.mode))
	_press("Card_together")
	await _wait(0.3)
	_press("Partner_2")
	_check("modes: a face chooses playing in turns with it", _page.get_node("ModePopup").mode == FamilyPlay.TURNS and _page.get_node("ModePopup").partner == "ভাইয়া")
	_check("modes: nothing counts yet", FamilyPlay.mode == FamilyPlay.SOLO and told.is_empty())
	_back_key()
	await _wait(0.4)
	_check("modes: Back changes nothing", FamilyPlay.mode == FamilyPlay.SOLO and told.is_empty())
	for one: Array in [[FamilyPlay.TURNS, "Partner_3", "আপু"], [FamilyPlay.GROWNUP_SAYS, "Mode_grownup_says", ""], [FamilyPlay.SOLO, "Mode_solo", ""]]:
		_show(Corner.new())
		await _wait(0.3)
		_press("Card_together")
		await _wait(0.3)
		_press(one[1])
		_press("Ok")
		await _wait(0.2)
		_check("modes: %s is set" % one[0], FamilyPlay.mode == one[0] and (str(one[2]).is_empty() or FamilyPlay.partner == one[2]), [FamilyPlay.mode, FamilyPlay.partner])
	_check("modes: kept only until the app is closed", SaveManager.get_setting("family_mode", null) == null and SaveManager.get_setting("family_partner", null) == null)

	# The journey: the real save, the real curriculum, nothing opened from here.
	var saved := JSON.stringify(SaveManager.get_setting(Journey.KEY))
	var open := Curriculum.MISSION_WORLDS.map(func(w: String) -> bool: return Journey.world_unlocked(w))
	_show(GameJourney.new())
	await _wait(0.5)
	var rows := _page.find_children("World_*", "Button", true, false)
	_check("journey: 17 Worlds in the Qaida's order", rows.size() == 17 and rows.map(func(n: Node) -> String: return str(n.name).substr(6)) == Curriculum.WORLDS.map(func(w: Dictionary) -> String: return str(w["id"])))
	_check("journey: where the child is", _text(_find("Now")).contains("৩ / ১৭") and _text(_find("Now")).contains("হরফের রাজ্য"))
	for info: Dictionary in Curriculum.WORLDS:
		var id := str(info["id"])
		_press("World_" + id)
		await _wait(0.12)
		var page := _page.get_node_or_null("WorldPopup")
		var text := _text(page) if page else ""
		_check("journey: %s tells its topic and lesson" % id, page != null and text.contains(str(info["topic"])) and text.contains("সবক %s" % KidUI.bn(int(preload("res://scripts/learning/qaida_book.gd").LESSONS.filter(func(l: Dictionary) -> bool: return str(l["world"]) == id)[0]["num"]))), text)
		if Curriculum.MISSION_WORLDS.has(id):   # (the others have none yet)
			_check("journey: %s: its missions" % id, text.contains("%sটার মধ্যে" % KidUI.bn(Curriculum.missions_of(id).size())))
		else:
			_check("journey: %s: said to be in the making" % id, text.contains("তৈরি হচ্ছে") and not text.contains("অভিযান"))
		page.free()
	_check("journey: looking opens nothing", JSON.stringify(SaveManager.get_setting(Journey.KEY)) == saved and Curriculum.MISSION_WORLDS.map(func(w: String) -> bool: return Journey.world_unlocked(w)) == open)
	_press("Tab_steps")
	await _wait(0.1)
	_check("journey: six steps", _page.find_children("Step_*", "Control", true, false).size() == 6)
	_press("Tab_tips")
	await _wait(0.1)
	for i in 6:
		if i != int(_page.get("_open_tip")):
			_press("Tip_%d" % i)
			await _wait(0.1)
		var body := _text(_find("Body"))
		_check("journey: tip %d opens, alone" % i, int(_page.get("_open_tip")) == i and body.contains(str(GameJourney.TIPS[i][2][0]).left(20)) and not body.contains(str(GameJourney.TIPS[(i + 1) % 6][2][0]).left(20)))
	Tutorial.mark("home")
	_press("ShowToursAgain")
	_check("journey: Doel shows everything once more, and nothing learnt is lost", Tutorial.seen_count() == 0 and JSON.stringify(SaveManager.get_setting(Journey.KEY)) == saved)
	# Done and next.
	_save(17, 2)
	_show(GameJourney.new())
	await _wait(0.4)
	_check("journey: the second World is the one now", _text(_find("Now")).contains("২ / ১৭") and _text(_find("Now")).contains("হরফের বন্ধুত্ব"))
	_check("journey: the first says all done", (_find("World_letters").find_child("Status", true, false) as Label).text.contains("১৭/১৭"))
	_back_key()
	await _wait(0.3)
	_check("journey: Back closes it", not is_instance_valid(_page))


func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			out += label.text + "\n"
	return out


func _fit() -> void:
	_save(17, 5)
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		_show(Corner.new())
		await _wait(1.0)
		_look_over("%s family" % box)
		await _shot("fit_family_%dx%d" % [box.x, box.y])
		_press("Card_together")
		await _wait(0.4)
		_look_over("%s modes" % box)
		_show(GameJourney.new())
		await _wait(0.6)
		_look_over("%s path" % box)
		await _shot("fit_path_%dx%d" % [box.x, box.y])
		for info: Dictionary in Curriculum.WORLDS:
			_press("World_%s" % info["id"])
			await _wait(0.36)
			_look_over("%s %s" % [box, info["id"]])
			_page.get_node("WorldPopup").free()
		_press("Tab_steps")
		await _wait(0.1)
		_look_over("%s steps" % box)
		for i in 6:
			_page.set("_open_tip", i)
			_page.call("show_tab", "tips")
			await _wait(0.1)
			_look_over("%s tip %d" % [box, i])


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
	_save(6)
	for one: Array in [["family", Corner], ["journey", GameJourney]]:
		var start := Time.get_ticks_msec()
		_show(one[1].new())
		await RenderingServer.frame_post_draw
		print("OPEN %s %d ms" % [one[0], Time.get_ticks_msec() - start])
		await _wait(1.8)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 600:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-8s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [one[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


# =============================================================================
# The film
# =============================================================================

var _finger: Control


class Finger extends Control:
	var down: float = 0.0
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 34.0 - 8.0 * down, Color(1, 1, 1, 0.55), true, -1.0, true)
		draw_arc(Vector2.ZERO, 34.0 - 8.0 * down, 0.0, TAU, 32, Color(0.05, 0.3, 0.2, 0.9), 4.0, true)


func _touch(node_name: String, wait: float, root: Node = null) -> void:
	var button := (root if root else _page).find_child(node_name, true, false) as Button
	if button == null:
		print("CHECK FAIL: film: no ", node_name)
		return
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


func _film() -> void:
	AudioManager.start_menu_music(0.5)
	_save(17, 5)
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_finger = Finger.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = Vector2(900, 800)
	layer.add_child(_finger)
	_show(Corner.new())
	await _wait(3.4)
	await _touch("Card_together", 1.4)
	for one in ["Partner_0", "Partner_4", "Mode_grownup_says", "Mode_solo", "Partner_1"]:
		await _touch(one, 1.0)
	await _touch("Ok", 0.6)
	_show(GameJourney.new())
	await _wait(2.6)
	await _touch("World_joined", 3.0)
	await _touch("Close", 0.6, _page.get_node("WorldPopup"))
	var scroll := _find("Scroll") as ScrollContainer
	var down := create_tween()
	down.tween_property(scroll, "scroll_vertical", 900, 2.2).set_trans(Tween.TRANS_SINE)
	await down.finished
	await _wait(0.6)
	await _touch("World_shaddah", 2.6)
	await _touch("Close", 0.6, _page.get_node("WorldPopup"))
	await _touch("Tab_steps", 3.4)
	await _touch("Tab_tips", 2.0)
	for i in [1, 3, 5]:
		await _touch("Tip_%d" % i, 2.4)
	await _touch("ShowToursAgain", 3.0)
	layer.queue_free()
