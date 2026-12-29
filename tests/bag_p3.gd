extends Node
## Pictures, a film and checks of "আমার ঝুলি" and "আমার সংগ্রহ" (P3 scene 13A).
##   BAG_DIR=<folder> BAG_WANT=pages|rules|fit|cost|film BAG_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/bag_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const MyBag = preload("res://scripts/ui/my_bag.gd")
const Collection = preload("res://scripts/learning/collection_screen.gd")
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
	GraphicsSettings.set_level(_env("BAG_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	seed(131)
	for want in _env("BAG_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("bag_p3: %d passed, %d failed" % [_passed, _failed])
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
	if not OS.has_environment("BAG_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("BAG_DIR"), OS.get_environment("BAG_TAG"), shot_name])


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


## How much has been won: empty, part, full.
func _save(kind: String) -> void:
	for key in ProgressStore.keys():
		SaveManager.clear_setting(key)
	Mastery.reload()
	Mastery.day_offset = 0
	if kind == "empty":
		return
	for world in Curriculum.MISSION_WORLDS:
		var list := Curriculum.missions_of(world)
		for i in (list.size() if kind == "full" else (11 if world == "letters" else 0)):
			Journey.complete(list[i], 3)
			if kind == "part" and i == 9:
				Rewards.mark_seen("collect")
	var letters := ListenManager.get_all_letters()
	for i in letters.size():
		var id := str(letters[i]["id"])
		for n in (6 if kind == "full" else (6 if i < 8 else (2 if i < 14 else 0))):
			Mastery.day_offset = [-60, -58, -55, -48, -34, -2][n]
			Mastery.record(id, "audio", true, false, "", true, ["detective", "fishing", "balloon"][n % 3])
		if kind == "full" or i in [1, 2, 9]:
			Rewards.grant(Rewards.STAR_PREFIX + id)
	Mastery.day_offset = 0


# =============================================================================

## The card of what level n of the first World leaves.
func _thing(n: int) -> String:
	return "Thing_" + Rewards.keepsake(str(Curriculum.missions_of("letters")[n - 1]["id"]))


func _pages() -> void:
	for kind in ["part", "empty", "full"]:
		_save(kind)
		_show(MyBag.new())
		await _wait(1.6)
		await _shot("bag_" + kind)
		_show(Collection.new())
		await _wait(1.0)
		await _shot("things_" + kind)
		for tab in ["stars", "friends"]:
			_press("Tab_" + tab)
			await _wait(0.4)
			await _shot("%s_%s" % [tab, kind])
		if kind == "part":
			_press("Friend_02_ba")
			await _wait(0.4)
			await _shot("friends_heard")
			_press("Tab_things")
			_press(_thing(10))
			await _wait(0.8)
			await _shot("thing_won")
			_page.get_node("ThingPopup").call("close")
			await _wait(0.4)
			_press(_thing(13))
			await _wait(0.8)
			await _shot("thing_locked")


func _rules() -> void:
	# The bag: seven cards, the hero as it is dressed, what is new, and every card opens its page.
	_save("part")
	HeroProfile.save_profile("bd_frock", 2, "ফাতিমা")
	_show(MyBag.new())
	await _wait(0.8)
	_check("bag: seven cards", _page.find_children("Card_*", "Button", true, false).size() == 7)
	_check("bag: the hero's own name", (_find("Card_hero").find_child("Title", true, false) as Label).text == "ফাতিমা" and _find("Portrait") != null)
	for tile: Array in MyBag.TILES:
		var before: int = _page.get_child_count() + int((_page.get("_root") as Control).get_child_count())
		_press("Card_%s" % tile[0])
		await _wait(0.6)
		_check("bag: %s opens" % tile[0], _page.get_child_count() + _page.get("_root").get_child_count() == before + 1)
		if tile[0] == "hero":
			_page.get_child(-1).queue_free()
		else:
			_back_key()
		await _wait(0.5)
		_check("bag: %s closes, back in the bag" % tile[0], is_instance_valid(_page) and _page.get_child_count() + _page.get("_root").get_child_count() == before, _page.get_child_count())
	var said := []
	_page.connect("closed", func() -> void: said.append(1))
	_back_key()
	await _wait(0.3)
	_check("bag: Back closes it once", said.size() == 1 and not is_instance_valid(_page))
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")

	# Things: real rewards, eight a page, newest first seen.
	_save("part")
	var saved := JSON.stringify(SaveManager.get_setting(Rewards.KEY)["got"])
	_show(Collection.new())
	await _wait(0.4)
	var things: Array = _page.get("_things")
	_check("things: one for every mission", things.size() == Curriculum.all_mission_lists().reduce(func(n: int, list: Array) -> int: return n + list.size(), 0), things.size())
	_check("things: opens where the newest is", int(_page.get("page")) == 1 and _find("Thing_c_w1_m11").find_child("NewTag", true, false) != null, _page.get("page"))
	_check("things: seen after this", not Rewards.has_new("collect"))
	_check("things: eight on a page", _page.find_children("Thing_*", "Button", true, false).size() == 8)
	_check("things: the count is the save's", (_find("Foot") as Label).text.contains("%sটার মধ্যে %sটা" % [KidUI.bn(things.size()), KidUI.bn(11)]), (_find("Foot") as Label).text)
	var locked := _find("Thing_c_w1_m13")
	_check("things: a locked one says its mission", (locked.find_child("Title", true, false) as Label).text == "মিশন ১৩" and (locked.find_child("World", true, false) as Label).text == "হরফের রাজ্য")
	var got := _find("Thing_c_w1_m10")
	_check("things: a won one its own name", (got.find_child("Title", true, false) as Label).text == Rewards.name_of("c_w1_m10") and got.find_child("World", true, false) == null)
	# Every page, every thing once, with a picture of its own.
	var seen := {}
	_page.set("page", 0)
	_page.call("show_tab", "things")
	_check("things: no way back from the first page", not _find("Back").visible and _find("Next").visible)
	for n in int(_page.call("pages")):
		for card in _page.find_children("Thing_*", "Button", true, false):
			if not card.is_queued_for_deletion():
				seen[str(card.name)] = true
				var id := str(card.name).substr(6)
				if not load("res://scripts/learning/collectible_art.gd").has(Rewards.look_of(id)):
					_check("things: a picture for " + id, false)
				if card.find_child("Lock", true, false) == null and not Rewards.has(id) and (card.find_child("World", true, false) as Label).text.is_empty():
					_check("things: the world of " + id, false)
		_page.call("turn", 1)
	_check("things: every one stands on some page", seen.size() == things.size(), seen.size())
	_check("things: no way on from the last page", not _find("Next").visible and _find("Back").visible)
	# A finger across the shelves.
	var at: int = _page.get("page")
	await _swipe(Vector2(500, 500), Vector2(1100, 500))
	_check("things: a finger to the right goes a page back, and opens nothing", int(_page.get("page")) == at - 1 and not _page.has_node("ThingPopup"), _page.get("page"))
	await _swipe(Vector2(1100, 500), Vector2(500, 500))
	_check("things: to the left one on", int(_page.get("page")) == at)
	# From near.
	_page.set("page", 1)
	_page.call("show_tab", "things")
	_press("Thing_c_w1_m10")
	await _wait(0.4)
	var near := _page.get_node_or_null("ThingPopup")
	_check("near: the name and where it is from", near != null and (near.find_child("Name", true, false) as Label).text == Rewards.name_of("c_w1_m10") and (near.find_child("From", true, false) as Label).text.contains(str(Curriculum.mission("w1_m10")["title"])))
	_back_key()
	await _wait(0.4)
	_check("near: Back closes only that", not _page.has_node("ThingPopup") and is_instance_valid(_page))
	# Stars.
	_press("Tab_stars")
	await get_tree().process_frame
	var stars := _cells("Star_*")
	_check("stars: 28, three won", stars.size() == 28 and (_find("Foot") as Label).text.begins_with("৩টা"), (_find("Foot") as Label).text)
	_check("stars: won ones shine, the others wait", (_find("Star_02_ba").find_child("Picture", true, false) as Control).modulate == Color.WHITE and (_find("Star_01_alif").find_child("Picture", true, false) as Control).modulate.a < 0.4)
	# Friends: from right to left, leaves as Mastery says, one voice at a time.
	_press("Tab_friends")
	await get_tree().process_frame
	var friends := _cells("Friend_*")
	_check("friends: 28 letters", friends.size() == 28)
	_check("friends: alif at the right, ba beside it", _find("Friend_01_alif").position.x > _find("Friend_02_ba").position.x and _find("Friend_01_alif").position.y == _find("Friend_02_ba").position.y and _find("Friend_08_dal").position.y > _find("Friend_01_alif").position.y)
	var wrong := []
	for letter: Dictionary in ListenManager.get_all_letters():
		var id := str(letter["id"])
		var want := int(Collection.LEAVES[Mastery.state(id)])
		var shown := 0
		for k in 3:
			shown += 1 if (_find("Friend_" + id).find_child("Leaf_%d" % k, true, false) as Control).modulate == Color.WHITE else 0
		if shown != want:
			wrong.append([id, want, shown])
	_check("friends: the leaves are what the child knows", wrong.is_empty(), wrong)
	_press("Friend_01_alif")
	await _wait(0.1)
	_press("Friend_02_ba")
	await _wait(0.1)
	_check("friends: only the last one touched is lit and heard", _page.find_children("Light", "Panel", true, false).size() == 1 and _find("Friend_02_ba").find_child("Light", true, false) != null and ListenManager.is_letter_playing())
	var clock := 0.0
	while _page.get("_lit") != null and clock < 6.0:
		await _wait(0.1)
		clock += 0.1
	_check("friends: the light goes with the voice", _page.find_children("Light", "Panel", true, false).is_empty() and clock < 5.0, clock)
	_press("Friend_01_alif")
	await _wait(0.15)
	_press("Tab_things")
	_check("friends: another page is quiet", not ListenManager.is_letter_playing())
	_check("nothing won or lost by looking", JSON.stringify(SaveManager.get_setting(Rewards.KEY)["got"]) == saved)
	# Nothing yet; everything.
	_save("empty")
	_show(Collection.new())
	await _wait(0.3)
	_check("empty: the first page, all locked", int(_page.get("page")) == 0 and (_find("Foot") as Label).text.contains("০টা পেয়েছ"))
	_save("full")
	_show(Collection.new())
	await _wait(0.3)
	_check("full: all won", (_find("Foot") as Label).text.contains("%sটা পেয়েছ" % KidUI.bn(things.size())), (_find("Foot") as Label).text)


func _cells(pattern: String) -> Array:
	return _page.find_children(pattern, "Button", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())


func _swipe(from: Vector2, to: Vector2) -> void:
	var k := Vector2(get_tree().root.size) / get_tree().root.get_visible_rect().size
	for down: bool in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = down
		tap.position = (from if down else to) * k * get_tree().root.get_visible_rect().size / KidUI.BASE_SIZE
		tap.global_position = tap.position
		Input.parse_input_event(tap)
		await get_tree().process_frame
		await get_tree().process_frame
	await _wait(0.4)


func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for kind in ["part", "full"]:
		_save(kind)
		for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
			_frame.size = box
			_show(MyBag.new())
			await _wait(0.9)
			_look_over("%s %s bag" % [box, kind])
			await _shot("fit_bag_%dx%d" % [box.x, box.y])
			_show(Collection.new())
			await _wait(0.5)
			await _shot("fit_things_%dx%d" % [box.x, box.y])
			for n in int(_page.call("pages")):
				_look_over("%s %s things %d" % [box, kind, n])
				_page.call("turn", 1)
				await _wait(0.34)
			for tab in ["stars", "friends"]:
				_press("Tab_" + tab)
				await _wait(0.1)
				_look_over("%s %s %s" % [box, kind, tab])


func _look_over(where: String) -> void:
	var screen := Rect2(Vector2.ZERO, _frame.size).grow(1.0)
	var bad: Array[String] = []
	for label: Label in _page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.is_queued_for_deletion():
			continue
		if not screen.encloses(label.get_global_rect()) and label.name != "Letter":
			bad.append("off the screen: " + label.text)
		if label.name != "Letter" and label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > label.size.x + 2.0:
			bad.append("too wide: " + label.text)
	_check(where, bad.is_empty(), bad)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_save("part")
	for one: Array in [["bag", MyBag], ["things", Collection]]:
		var start := Time.get_ticks_msec()
		_show(one[1].new())
		await RenderingServer.frame_post_draw
		print("OPEN %s %d ms" % [one[0], Time.get_ticks_msec() - start])
		await _wait(1.6)
		await _row(one[0])
	_press("Tab_friends")
	await _wait(0.5)
	await _row("friends")


func _row(what: String) -> void:
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	while times.size() < 600:
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - last) / 1000.0)
		last = Time.get_ticks_usec()
	times.sort()
	print("COST %-8s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [what, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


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
	_save("part")
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_finger = Finger.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = Vector2(900, 800)
	layer.add_child(_finger)
	_show(MyBag.new())
	await _wait(2.6)
	await _touch("Card_nest", 1.6)
	_back_key()
	await _wait(0.6)
	await _touch("Card_garden", 1.6)
	_back_key()
	await _wait(1.0)
	_show(Collection.new())
	await _wait(2.0)
	await _touch(_thing(11), 2.6)
	await _touch("Close", 0.6, _page.get_node("ThingPopup"))
	await _touch(_thing(13), 2.2)
	await _touch("Close", 0.6, _page.get_node("ThingPopup"))
	await _touch("Back", 1.6)
	await _touch("Next", 1.2)
	await _touch("Next", 1.6)
	await _touch("Tab_stars", 1.6)
	await _touch("Star_02_ba", 1.8)
	await _touch("Tab_friends", 1.6)
	for id in ["01_alif", "02_ba", "03_ta", "12_sin"]:
		await _touch("Friend_" + id, 1.7)
	await _touch("Close", 0.6)
	layer.queue_free()
