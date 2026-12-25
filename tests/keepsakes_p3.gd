extends Node
## Pictures, a film and checks of ছবির অ্যালবাম, অক্ষরের বাগান and দোয়েলের বাসা (P3 scene 13D).
##   KS_DIR=<folder> KS_WANT=pages|rules|fit|cost|film KS_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/keepsakes_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Album = preload("res://scripts/ui/letter_album.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const Garden = preload("res://scripts/ui/letter_garden.gd")
const Plants = preload("res://scripts/ui/garden_plants.gd")
const NestPage = preload("res://scripts/ui/doel_nest_screen.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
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
	GraphicsSettings.set_level(_env("KS_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("KS_HERO", "bd_salwar"), 0, "আয়েশা")
	for want in _env("KS_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("keepsakes_p3: %d passed, %d failed" % [_passed, _failed])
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
	if not OS.has_environment("KS_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("KS_DIR"), OS.get_environment("KS_TAG"), shot_name])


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


## The child has picked the first letters right so many times each.
func _right(times: Array) -> void:
	var stats := {}
	var i := 0
	for id: String in LetterPictures.PICTURES:
		if i < times.size() and int(times[i]) > 0:
			stats[id] = {"right": int(times[i]), "wrong": 0}
		i += 1
	var progress: Dictionary = (ListenManager.call("_get_progress") as Dictionary).duplicate(true)
	progress["letter_stats"] = stats
	SaveManager.set_setting(ListenManager.PROGRESS_KEY, progress)


func _album() -> void:
	SaveManager.set_setting("album_seen", LetterPictures.PICTURES.keys())
	_right([3, 2, 1, 1])
	_show(Album.new())
	await _wait(1.0)
	await _shot("album")
	_right(range(28).map(func(_i: int) -> int: return 9))
	for p in range(1, 5):
		var album := Album.new()
		_show(album)
		album.page = p
		album.call("_lay_page")
		await _wait(0.6)
		await _shot("album_%d" % p)
	_press("Photo_22_kaf")
	await _wait(0.7)
	await _shot("photo")


func _garden() -> void:
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_right([1, 3, 5, 9, 0, 6, 7])
	_show(Garden.new())
	await _wait(1.3)
	await _shot("garden")
	_right(range(28).map(func(_i: int) -> int: return 9))
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_show(Garden.new())
	for c in 4:
		await _wait(1.6)
		await _shot("garden_%d" % (c + 1))
		_page.call("turn", 1)


## So many levels finished, so many of their things in the nest already.
func _levels(done: int, placed: int) -> void:
	var progress: Dictionary = (ListenManager.call("_get_progress") as Dictionary).duplicate(true)
	var stages := {}
	for i in done:
		var stage := str(i / ListenManager.get_level_count() + 1)
		if not stages.has(stage):
			stages[stage] = {"stars": {}}
		stages[stage]["stars"][str(i % ListenManager.get_level_count() + 1)] = 3
	progress["stages"] = stages
	SaveManager.set_setting(ListenManager.PROGRESS_KEY, progress)
	SaveManager.set_setting(DoelNest.KEY, {})
	seed(5)
	for i in placed:
		DoelNest.place_next(Vector2(randf_range(-190.0, 190.0), randf_range(-56.0, 20.0)), randf_range(-0.7, 0.7))


func _nest() -> void:
	var all := ListenManager.get_stage_count() * ListenManager.get_level_count()
	for one: Array in [["nest_new", 0, 0], ["nest_few", 4, 2], ["nest_half", all / 2 + 1, all / 2 - 2], ["nest_full", all, all]]:
		_levels(one[1], one[2])
		_show(NestPage.new())
		await _wait(1.2)
		await _shot(one[0])


# =============================================================================
# Checks
# =============================================================================

func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			out += label.text + "\n"
	return out


func _drag(by: float) -> void:
	for down in [true, false]:
		var touch := InputEventMouseButton.new()
		touch.button_index = MOUSE_BUTTON_LEFT
		touch.pressed = down
		touch.position = Vector2(800.0 if down else 800.0 + by, 740.0)
		get_viewport().push_input(touch)
		await get_tree().process_frame


func _letters_state() -> String:
	return JSON.stringify([ListenManager.get_letter_stats(), SaveManager.get_setting("learning_journey", {}), SaveManager.get_setting("learning_mastery", {})])


func _rules() -> void:
	await _album_rules()
	await _garden_rules()
	await _nest_rules()


func _album_rules() -> void:
	var ids: Array = LetterPictures.PICTURES.keys()
	var all: Array = ListenManager.get_all_letters().map(func(e: Dictionary) -> String: return str(e["id"]))
	_check("album: 28 letters in their order", ids == all, ids)
	var looks := {}
	for id: String in ids:
		var texture := LetterPictures.texture(id)
		_check("album: a photograph for %s" % id, texture != null and texture.get_size() == Vector2(LetterPictures.PICTURE) and not LetterPictures.get_caption(id).is_empty())
		looks[texture.get_image().get_data().hex_encode().md5_text()] = true
	_check("album: 28 different photographs", looks.size() == 28, looks.size())
	# Nothing learnt yet: 28 hidden ones.
	_right([])
	SaveManager.set_setting("album_seen", [])
	_show(Album.new())
	await _wait(0.5)
	var photos := func() -> Array: return _page.find_children("Photo_*", "Button", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	_check("album: seven on an opening, all hidden", photos.call().size() == 7 and photos.call().all(func(n: Node) -> bool: return n.get("state") == 0 and n.find_child("Ask", true, false) != null))
	_press("Photo_01_alif")
	await _wait(0.1)
	_check("album: a hidden one opens nothing", _page.get_node_or_null("PhotoPopup") == null)
	# One right answer: a pencil drawing. Two: in colour, and new.
	_right([2, 1, 0, 5])
	var before := _letters_state()
	_show(Album.new())
	await _wait(0.4)
	var state := func(id: String) -> int: return int(_find("Photo_" + id).get("state"))
	_check("album: once right is a drawing, twice comes in colour", state.call("01_alif") == 1 and state.call("02_ba") == 1 and state.call("03_ta") == 0)
	await _wait(3.4)
	_check("album: the new ones have their colours now", state.call("01_alif") == 2 and state.call("04_tha") == 2 and state.call("02_ba") == 1 and (_find("Photo_01_alif").get("picture") as TextureRect).material == null)
	_check("album: they are new only once", LetterPictures.get_new_unlocked().is_empty())
	_check("album: from right to left", _find("Photo_01_alif").global_position.x > _find("Photo_02_ba").global_position.x and _find("Photo_02_ba").global_position.x > _find("Photo_05_jim").global_position.x and _find("Photo_06_hha").global_position.x > _find("Photo_07_kha").global_position.x)
	_press("Photo_04_tha")
	await _wait(0.5)
	var popup := _page.get_node_or_null("PhotoPopup")
	_check("album: touched, it is shown large with its letter and name", popup != null and _text(popup).contains("ث") and _text(popup).contains(LetterPictures.get_caption("04_tha")))
	_check("album: and says its letter", ListenManager.is_letter_playing())
	_back_key()
	await _wait(0.4)
	_check("album: Back closes the picture first", is_instance_valid(_page) and _page.get_node_or_null("PhotoPopup") == null)
	# The leaves: arrows and a finger, never past the ends.
	_press("Prev")
	_check("album: nothing before the first opening", int(_page.get("page")) == 1)
	var seen: Array = []
	for p in range(1, 5):
		for node: Node in photos.call():
			seen.append(str(node.get("letter_id")))
		if p == 2:
			await _drag(300.0)
		elif p < 4:
			_press("Next")
			_press("Next")   # (twice, quickly)
		await _wait(0.8)
	seen.sort()
	var sorted_ids := ids.duplicate()
	sorted_ids.sort()
	_check("album: every letter once in four openings", seen == sorted_ids and int(_page.get("page")) == 4, seen)
	await _drag(-300.0)
	await _wait(0.8)
	_check("album: a finger the other way goes back", int(_page.get("page")) == 3 and photos.call().size() == 7)
	_check("album: looking changes nothing that was learnt", _letters_state() == before)
	_back_key()
	await _wait(0.4)
	_check("album: Back closes it", not is_instance_valid(_page))


func _garden_rules() -> void:
	_check("garden: grows with right answers, the flower at 6 as ever", range(9).map(func(n: int) -> int: return Plants.growth_of(n)) == [0, 1, 1, 2, 2, 3, 4, 4, 4])
	var kinds := {}
	for i in 28:
		kinds["%s %s" % [Plants.kind_of(i), Plants.colour_of(i).to_html()]] = true
	_check("garden: 28 different flowers", kinds.size() == 28, kinds.size())
	# Somebody who played before this garden was made: everything stands as it is, at once.
	_right([1, 3, 5, 6, 0, 2, 9, 7])
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	var before := _letters_state()
	_show(Garden.new())
	await _wait(0.4)
	var grown := func() -> Array: return (_page.get("_spots") as Array).map(func(one: Dictionary) -> int: return int(one["grown"]))
	_check("garden: an old save stands as it is", grown.call() == [1, 2, 3, 4, 0, 1, 4], grown.call())
	_check("garden: from right to left", _find("Bed_01_alif").global_position.x > _find("Bed_02_ba").global_position.x and _find("Bed_05_jim").global_position.x > _find("Bed_06_hha").global_position.x)
	_check("garden: every board has its letter", (_page.get("_spots") as Array).all(func(one: Dictionary) -> bool: return (one["sign"] as Label).text == str(ListenManager.get_letter(str(one["id"]))["letter"])))
	var doel := _page.get("_doel") as Node3D
	var home := doel.position
	_press("Bed_03_ta")
	await _wait(0.1)
	var said := ListenManager.is_letter_playing()
	await _wait(0.9)
	_check("garden: touched, the letter sounds and Doel comes", said and doel.position.distance_to(home) > 1.0)
	_check("garden: says how many more", (_find("Hint") as Label).text.contains("আর ১ বার"), (_find("Hint") as Label).text)
	# Three more letters learnt: they grow in front of the child, and only once.
	_right([1, 4, 6, 6, 1, 2, 9, 7, 0, 0, 0, 0, 0, 0, 0, 3])
	_show(Garden.new())
	await _wait(0.4)
	_check("garden: at first as it was seen last", grown.call() == [1, 2, 3, 4, 0, 1, 4], grown.call())
	await _wait(3.2)
	_check("garden: then it has grown", grown.call() == [1, 2, 4, 4, 1, 1, 4], grown.call())
	_page.call("turn", 1)
	await _wait(0.8)
	_page.call("turn", 1)
	await _wait(3.2)
	_check("garden: the other corners too, when they are visited", int(_page.get("corner")) == 2 and grown.call() == [0, 2, 0, 0, 0, 0, 0], grown.call())
	_show(Garden.new())
	await _wait(0.4)
	_check("garden: the next time it stands so from the start", grown.call() == [1, 2, 4, 4, 1, 1, 4] and int(_page.get("corner")) == 0)
	var ids: Array = []
	for c in 4:
		ids += (_page.get("_spots") as Array).map(func(one: Dictionary) -> String: return str(one["id"]))
		if c == 1:
			await _drag(300.0)
		else:
			_press("Next")
		await _wait(0.8)
	_check("garden: 28 letters in four corners", ids == ListenManager.get_all_letters().map(func(e: Dictionary) -> String: return str(e["id"])) and int(_page.get("corner")) == 3)
	_right([1, 4, 6, 6, 1, 2, 9, 7, 0, 0, 0, 0, 0, 0, 0, 3])
	# The last flower: a feast.
	var almost := range(28).map(func(i: int) -> int: return 5 if i == 0 else 8)
	_right(almost)
	_show(Garden.new())
	await _wait(0.3)
	Plants.mark_seen()
	almost[0] = 6
	_right(almost)
	_show(Garden.new())
	await _wait(2.6)
	_check("garden: all 28 in flower is a feast", (_find("Hint") as Label).text.contains("সব ফুল ফুটেছে") and (_find("Count") as Label).text.contains("২৮ / ২৮"))
	_back_key()
	await _wait(0.4)
	_check("garden: Back closes it", not is_instance_valid(_page))
	_right([1, 3, 5, 6, 0, 2, 9, 7])
	_check("garden: looking changes nothing that was learnt", _letters_state() == before)


func _nest_rules() -> void:
	var all := ListenManager.get_stage_count() * ListenManager.get_level_count()
	_levels(0, 0)
	_show(NestPage.new())
	await _wait(0.5)
	_page.call("_put", Vector2.ZERO)
	_check("nest: nothing earned, nothing to put in", DoelNest.get_placed().is_empty() and _page.find_children("Thing_*", "Button", true, false).is_empty() and _page.find_children("Locked_*", "Control", true, false).size() == 5)
	_levels(3, 1)
	_show(NestPage.new())
	await _wait(0.5)
	_check("nest: two things wait on the tray", _page.find_children("Thing_*", "Button", true, false).size() == 2)
	# A touch beside the nest does nothing; one on Doel lets her sing.
	var touch := func(at: Vector3) -> void:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
		event.position = (_page.call("_on_board", at) as Vector2) - Vector2(-800, 120)
		_page.call("_on_field", event)
	touch.call(NestPage.NEST + Vector3(-2.9, 0.4, 0.0))
	touch.call((_page.get("_perch") as Vector3) + Vector3(0.0, 0.42, 0.0))
	await _wait(0.2)
	_check("nest: a touch elsewhere puts nothing in", DoelNest.get_placed().size() == 1)
	touch.call(NestPage.NEST + Vector3(-0.4, 0.45, 0.0))
	touch.call(NestPage.NEST + Vector3(0.4, 0.45, 0.0))   # (a second finger while it flies)
	_check("nest: one thing at a time, saved at once", DoelNest.get_placed().size() == 2)
	var last: Array = DoelNest.get_placed()[1]
	_check("nest: where the finger was, as it was always saved", str(last[0]) == "feather" and last.size() == 4 and float(last[1]) < -60.0 and float(last[1]) >= -210.0 and float(last[2]) >= -60.0 and float(last[2]) <= 24.0, last)
	await _wait(1.0)
	(_page.find_children("Thing_*", "Button", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())[0] as Button).pressed.emit()
	await _wait(1.0)
	_check("nest: from the tray too", DoelNest.get_placed().size() == 3 and DoelNest.get_pending_count() == 0 and (_page.get("_things") as Array).size() == 3)
	(_page.find_child("Sing", true, false) as Button).pressed.emit()
	_check("nest: Doel sings and nothing is lost", DoelNest.get_placed().size() == 3)
	var saved := JSON.stringify(DoelNest.get_placed())
	_show(NestPage.new())
	await _wait(0.4)
	_check("nest: the same things the next time", JSON.stringify(DoelNest.get_placed()) == saved and (_page.get("_things") as Array).size() == 3)
	var sizes := range(all + 1).map(func(n: int) -> int: return NestPage.size_for(n))
	var climbing := true
	for i in range(1, sizes.size()):
		climbing = climbing and sizes[i] >= sizes[i - 1]
	_check("nest: it only grows, from twigs to a full bowl", climbing and sizes[0] == 0 and sizes[1] == 1 and sizes[-1] == 3, sizes)
	for kind in DoelNest.KINDS:
		_check("nest: %s has a model and a picture" % kind, PremiumMeshes.get_mesh(DoelNest.MODELS[kind]) != null and DoelNest.icon(kind).get_size() == Vector2.ONE * DoelNest.ICON)
	_levels(all, all)
	_show(NestPage.new())
	await _wait(0.5)
	_check("nest: full", (_find("Hint") as Label).text.contains("পুরো তৈরি") and DoelNest.get_pending_count() == 0)
	_back_key()
	await _wait(0.4)
	_check("nest: Back closes it", not is_instance_valid(_page))


func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	SaveManager.set_setting("album_seen", LetterPictures.PICTURES.keys())
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_right(range(28).map(func(i: int) -> int: return [9, 6, 5, 3, 1, 0, 2][i % 7]))
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		_show(Album.new())
		await _wait(1.0)
		await _shot("fit_album_%dx%d" % [box.x, box.y])
		for p in 4:
			_look_over("%s album %d" % [box, p + 1])
			_page.call("turn", 1)
			await _wait(0.7)
		for id: String in LetterPictures.PICTURES:
			var popup: Control = Album.PhotoPopup.new().setup(id)
			_page.add_child(popup)
			await _wait(0.03)
			if id in ["09_dhal", "17_zaa", "21_qaf", "13_shin"]:
				await _wait(0.4)
				_look_over("%s photo %s" % [box, id])
			popup.free()
		_show(Garden.new())
		await _wait(1.0)
		await _shot("fit_garden_%dx%d" % [box.x, box.y])
		for c in 4:
			for one: Dictionary in _page.get("_spots"):
				_press("Bed_%s" % one["id"])
				_look_over("%s garden %s" % [box, one["id"]])
			_page.call("turn", 1)
			await _wait(0.8)
		for one: Array in [[0, 0], [8, 3], [20, 20]]:
			_levels(one[0], one[1])
			_show(NestPage.new())
			await _wait(0.8)
			_look_over("%s nest %s" % [box, one])
			await _shot("fit_nest%d_%dx%d" % [one[0], box.x, box.y])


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
	_levels(12, 11)
	SaveManager.set_setting("album_seen", LetterPictures.PICTURES.keys())
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_right(range(28).map(func(_i: int) -> int: return 9))
	for one: Array in [["album", Album], ["garden", Garden], ["nest", NestPage]]:
		var start := Time.get_ticks_msec()
		_show(one[1].new())
		await RenderingServer.frame_post_draw
		print("OPEN %s %d ms" % [one[0], Time.get_ticks_msec() - start])
		await _wait(2.2)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 600:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-8s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [one[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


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


## The album: what is hidden, a drawing, new colours, the leaves, a large picture.
func _film() -> void:
	AudioManager.start_menu_music(0.5)
	SaveManager.set_setting("album_seen", ["01_alif"])
	_right([4, 2, 1, 3, 0, 1, 2, 4, 5, 6, 2, 4, 3, 8, 9, 5, 6, 7, 3, 4, 5, 2, 3, 4, 5, 6, 7, 1])
	var layer := _begin_film(Vector2(900, 800))
	_show(Album.new())
	await _wait(5.2)
	for id in ["05_jim", "03_ta"]:
		await _touch("Photo_" + id, 2.2)
	await _touch("Photo_02_ba", 3.6)
	await _tap(_page.get_node("PhotoPopup").find_child("Close", true, false), 0.8)
	for step in 3:
		await _touch("Next", 3.4)
	await _touch("Photo_26_waw", 3.2)
	await _tap(_page.get_node("PhotoPopup").find_child("Close", true, false), 0.8)
	await _touch("Prev", 1.8)
	layer.queue_free()


## The garden: plants grow, touched ones say their letter, the other corners, the feast.
func _film2() -> void:
	AudioManager.start_menu_music(0.5)
	_right([0, 1, 3, 5, 0, 1, 6])
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_show(Garden.new())
	await _wait(0.2)
	_right([1, 3, 5, 6, 1, 3, 9])
	var layer := _begin_film(Vector2(900, 800))
	_show(Garden.new())
	await _wait(6.6)
	for id in ["04_tha", "03_ta", "07_kha", "01_alif"]:
		await _touch("Bed_" + id, 2.2)
	_right(range(28).map(func(i: int) -> int: return 5 if i == 0 else 9))
	SaveManager.set_setting(Plants.SEEN_KEY, null)
	_show(Garden.new())
	await _wait(0.2)
	_right(range(28).map(func(_i: int) -> int: return 9))
	_show(Garden.new())
	await _wait(4.4)
	for id in ["14_sad", "18_ain", "24_mim"]:
		await _touch("Next", 1.6)
		await _touch("Bed_" + id, 2.2)
	layer.queue_free()


## The nest: from a few twigs, thing by thing, to a full one.
func _film3() -> void:
	AudioManager.start_menu_music(0.5)
	_levels(3, 0)
	var layer := _begin_film(Vector2(900, 800))
	_show(NestPage.new())
	await _wait(3.0)
	for at: Vector2 in [Vector2(-90, 0), Vector2(60, -20), Vector2(0, 10)]:
		var go := create_tween()
		var spot: Vector2 = (_page.call("_on_board", NestPage.NEST + Vector3(at.x / 250.0, 0.4, 0.0)) as Vector2) * (_page.get("_root") as Control).scale.x + (_page.get("_root") as Control).position
		go.tween_property(_finger, "position", spot, 0.5).set_trans(Tween.TRANS_SINE)
		await go.finished
		_page.call("_put", at)
		await _wait(2.6)
	await _touch("Sing", 3.0)
	for n: int in [9, 14, 19]:
		_levels(n + 1, n)
		_show(NestPage.new())
		await _wait(1.2)
		await _touch("Thing_0", 3.2)
	layer.queue_free()
