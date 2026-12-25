extends Node
## Pictures, a film and checks of "শেখার জগৎ" (P3 scene 03).
##   WORLDS_DIR=<folder> WORLDS_WANT=pages,use,film,cost WORLDS_LEVEL=low|medium|high
##   WORLDS_BOX=2400x1080: the page on a canvas of just that size (a window never gets
##   larger than the PC's screen, whatever --resolution says)
##   godot --path . --resolution 1920x1080 res://tests/worlds_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const WorldSelect = preload("res://scripts/ui/world_select.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")

var _dir: String
var _page: Control
var _hub: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	_dir = OS.get_environment("WORLDS_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("WORLDS_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	for want in OS.get_environment("WORLDS_WANT").split(","):
		match want:
			"pages":
				await _pages()
			"use":
				await _use()
			"release":
				await _release()
			"film":
				await _film()
			"cost":
				await _cost()
	print("worlds_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _open() -> void:
	if is_instance_valid(_page):
		_page.free()
	_page = WorldSelect.new()
	_canvas().add_child(_page)
	await _wait(0.8)


## Where a page is drawn: the window, or a canvas of WORLDS_BOX pixels.
func _canvas() -> Node:
	var box := OS.get_environment("WORLDS_BOX")
	if box.is_empty():
		return self
	if _frame == null:
		_frame = SubViewport.new()
		_frame.size = Vector2i(int(box.get_slice("x", 0)), int(box.get_slice("x", 1)))
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	return _frame


func _finish(world: String, count: int = 99, stars: int = 3) -> void:
	var missions := Curriculum.missions_of(world)
	for i in mini(count, missions.size()):
		Journey.complete(missions[i], stars)


func _pages() -> void:
	_finish("letters", 5)
	await _open()
	await _shot("normal")
	_finish("letters")
	_finish("joined", 4, 2)
	await _open()
	await _shot("done")
	_page.call("_choose", 4)
	await _wait(2.2)
	await _shot("locked")
	ListenManager.set_all_unlocked(true)
	await _open()
	_page.call("_choose", 5)
	await _wait(2.2)
	await _shot("open")


func _menu() -> Control:
	HeroProfile.save_profile("bd_panjabi", 1, "আরিফ")
	var menu := Control.new()
	menu.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(menu)
	await _wait(0.7)
	_hub = menu.get_node("HomeHub")
	return menu


func _go_there() -> void:
	_hub.call("_open_place", "road")
	await _wait(1.3)
	_page = _hub.get_node_or_null("Worlds")


func _back_key() -> void:
	var event := InputEventAction.new()
	event.action = "ui_cancel"
	event.pressed = true
	Input.parse_input_event(event)


func _node(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


## A finger on the picture (not on a button), at a place of the board.
func _finger(at: Vector2) -> void:
	var taps := _node("Taps")
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at - taps.position
	taps.gui_input.emit(event)


func _on_board(i: int) -> Vector2:
	var root := _page.get("_root") as Control
	return ((_page.get("_isles").call("middle", i) as Vector2) - root.position) / root.scale.x


func _saved() -> String:
	return var_to_str([SaveManager.get_setting(Journey.KEY, {}), ListenManager.is_all_unlocked()])


## The whole way: Home, the islands, choosing, going in, coming back.
func _use() -> void:
	_finish("letters", 5)
	await _menu()
	var before := _saved()
	await _go_there()
	_check("Home's map picture opens the page", _page != null and not _hub.has_node("JourneyMap"))
	var names: Array[String] = []
	for id in Curriculum.MISSION_WORLDS:
		names.append(id)
	_check("seven numbers, one for each World", names.size() == 7 and names.all(func(id: String) -> bool: return _node("World_" + id) != null))
	_check("the child's own World is chosen", int(_page.get("_chosen")) == 0 and (_node("Name") as Label).text == "হরফের রাজ্য")
	_check("done / all missions", (_node("Count") as Label).text == "৫/১৭" and _node("Bar").visible and not _node("Hint").visible)
	await _wait(0.6)
	var full := 388.0 * 1.5
	_check("the bar is as long as the part that is done", absf((_page.get("_fill") as Control).size.x - full * 5.0 / 17.0) < 1.0)
	_check("five missions of three stars: 15 stars", (_node("World_letters").find_child("Stars", true, false).get_child(2) as Label).text == "১৫")
	_check("states: the first is current, the rest locked", range(7).map(func(i: int) -> String: return _page.call("state_of", i)) == ["current", "locked", "locked", "locked", "locked", "locked", "locked"])
	_check("the current island has the running rim", (_page.get("_isles").get("_glows")[0] as ShaderMaterial).get_shader_parameter("run") == 1.0)

	# Every island can be tapped on the picture itself; Doel follows.
	var isles := _page.get("_isles") as Node
	for i in [6, 5, 4, 3, 2, 1]:
		_finger(_on_board(i))
		await _wait(0.1)
		_check("island %d: a tap on it chooses it" % (i + 1), int(_page.get("_chosen")) == i and (_node("Name") as Label).text == str(Curriculum.world(names[i])["name"]))
	await _wait(1.9)
	_check("Doel sits on the chosen island's number", (isles.get("doel") as Node3D).position.distance_to(isles.call("perch", 1)) < 0.01)
	_check("only the chosen island is larger", (isles.get("_roots")[1] as Node3D).scale.x > 0.56 and (isles.get("_roots")[6] as Node3D).scale.x < 1.45)
	_check("locked: it says how it opens", _node("Hint").visible and (_node("Hint") as Label).text == "আগে “হরফের রাজ্য” শেষ করো" and not _node("Bar").visible)
	_check("locked: the button is grey", _node("tab_off").visible and not _node("tab_on").visible)
	(_node("Go") as Button).pressed.emit()
	await _wait(0.3)
	_check("locked: the button does not open it", is_instance_valid(_page) and not _hub.has_node("JourneyMap"))
	_finger(Vector2(800, 690))
	_check("a tap on the open water changes nothing", int(_page.get("_chosen")) == 1)
	(_node("World_letters") as Button).pressed.emit()
	await _wait(0.2)
	_check("a number chooses its island too", int(_page.get("_chosen")) == 0 and _node("tab_on").visible)

	# Leaving in every way: Home, and nothing is saved.
	for way in ["Back", "Close", "key"]:
		if way == "key":
			_back_key()
		else:
			(_node(way) as Button).pressed.emit()
		await _wait(1.3)
		_check("%s: back on Home" % way, not _hub.has_node("Worlds") and not _hub.has_node("JourneyMap") and not _hub.has_node("ExitPopup") and (_hub.get("_root") as Control).modulate.a > 0.99)
		await _go_there()
	_check("looking round saves nothing", _saved() == before)

	# Into the World: the mission map that was always there.
	(_node("Go") as Button).pressed.emit()
	await _wait(0.3)
	_check("the eye flies to the island first", is_instance_valid(_page) and not _hub.has_node("JourneyMap") and (_page.get("_root") as Control).modulate.a < 0.5)
	await _wait(1.9)
	var map := _hub.get_node_or_null("JourneyMap") as Control
	_check("চলো opens the mission map of that World", map != null and map.visible and map.get("world_id") == "letters" and not _hub.has_node("Worlds"))
	map.emit_signal("closed")
	map.queue_free()
	await _wait(1.0)

	# World 1 finished: the second is open and chosen by itself.
	_finish("letters")
	_finish("joined", 2, 2)
	await _go_there()
	_check("after World 1, World 2 is chosen by itself", int(_page.get("_chosen")) == 1 and (_node("Count") as Label).text == "২/১৭")
	_check("states: done, current, locked", [0, 1, 2].map(func(i: int) -> String: return _page.call("state_of", i)) == ["done", "current", "locked"])
	_check("a done World wears no lock, a locked one does", _node("World_letters").find_child("Badge", true, false).get_child_count() == 2 and _node("World_joined").find_child("Badge", true, false).get_child_count() == 0 and _node("World_muqattaat").find_child("Badge", true, false).get_child_count() == 2)
	(_node("World_letters") as Button).pressed.emit()
	(_node("Go") as Button).pressed.emit()
	await _wait(0.1)
	_page.call("_arrive")   # (as a tap does: no waiting for the flight)
	await _wait(1.0)
	map = _hub.get_node_or_null("JourneyMap")
	_check("a finished World can be opened again", map != null and map.get("world_id") == "letters")
	map.emit_signal("closed")
	map.queue_free()
	await _wait(1.0)

	# The parents' switch opens every World that is ready.
	ListenManager.set_all_unlocked(true)
	await _go_there()
	for i in 7:
		var id := names[i]
		_check("parents' switch: World %d as Journey says" % (i + 1), (_page.call("state_of", i) != "locked") == Journey.world_unlocked(id))
	(_node("World_khari") as Button).pressed.emit()
	(_node("Go") as Button).pressed.emit()
	await _wait(0.1)
	_page.call("_arrive")   # (as a tap does: no waiting for the flight)
	await _wait(1.0)
	map = _hub.get_node_or_null("JourneyMap")
	_check("parents' switch: the last World opens", map != null and map.get("world_id") == "khari")
	map.queue_free()
	ListenManager.set_all_unlocked(false)
	await _wait(0.6)

	# Every shape of screen: nothing of the page lies over something else.
	for box in [Vector2(1600, 900), Vector2(2000, 900), Vector2(1200, 900)]:
		var frame := SubViewport.new()
		frame.size = box
		add_child(frame)
		_page = WorldSelect.new()
		frame.add_child(_page)
		await _wait(0.4)
		var screen := Rect2(Vector2.ZERO, box)
		var ok := true
		var spots: Array[Rect2] = [_node("Panel").get_global_rect(), _node("Back").get_global_rect(), _node("Close").get_global_rect(), _node("Ribbon").get_global_rect()]
		for id in names:
			spots.append(_node("World_" + id).get_global_rect())
		for a in spots.size():
			ok = ok and screen.encloses(spots[a])
			for b in a:
				ok = ok and not spots[a].intersects(spots[b])
		_check("%d x %d: every button on the screen, none over another" % [box.x, box.y], ok)
		frame.queue_free()
		await _wait(0.1)


## What children get: the release rules for the Worlds whose recordings wait
## for the owner's word. Run it with the release engine (no debug features);
## WORLDS_FORCE=1 asks for the same rules in the editor's engine.
func _release() -> void:
	if OS.get_environment("WORLDS_FORCE") == "1":
		preload("res://scripts/learning/qaida_book.gd").force_preview = 0
	print("RELEASE debug engine: %s" % OS.is_debug_build())
	for id in ["letters", "joined"]:
		_finish(id)
	for all in [false, true]:
		ListenManager.set_all_unlocked(all)
		await _open()
		var states: Array = range(7).map(func(i: int) -> String: return _page.call("state_of", i))
		var rest := "open" if all else "locked"
		_check("release, all open %s: the harakat are next, the muqatta'at shut" % all, states == ["done", "done", "current", rest, rest, rest, "locked"])
		for i in [6]:
			_page.call("_choose", i)
			_check("release, all open %s: World %d says it is coming" % [all, i + 1], _node("Hint").visible and (_node("Hint") as Label).text == "এই জগৎ শিগগিরই আসছে" and _node("tab_off").visible)
			(_node("Go") as Button).pressed.emit()
			_check("release, all open %s: World %d does not open" % [all, i + 1], is_instance_valid(_page) and not bool(_page.get("_leaving")))
	ListenManager.set_all_unlocked(false)
	_page.call("_choose", 2)
	await _wait(2.0)
	await _shot("next_world")
	_page.call("_choose", 6)
	await _wait(2.0)
	await _shot("coming_soon")


func _tap(button: Control, after: float) -> void:
	await _touch(button.get_global_rect().get_center(), after, button)


func _touch(at: Vector2, after: float, button: Control = null) -> void:
	var ring := ColorRect.new()
	var code := Shader.new()
	code.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(1.0, 1.0, 1.0, 0.6 * smoothstep(0.5, 0.44, d)); }"
	var material := ShaderMaterial.new()
	material.shader = code
	ring.material = material
	ring.size = Vector2(90, 90)
	ring.position = at - ring.size * 0.5
	ring.pivot_offset = ring.size * 0.5
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.z_index = 100
	add_child(ring)
	ring.create_tween().tween_property(ring, "scale", Vector2.ONE * 0.6, 0.18)
	await _wait(0.2)
	if button:
		(button as Button).pressed.emit()
	else:
		var root := _page.get("_root") as Control
		_finger((at - root.position) / root.scale.x)
	ring.create_tween().tween_property(ring, "modulate:a", 0.0, 0.25).finished.connect(ring.queue_free)
	await _wait(after)


func _isle_at(i: int) -> Vector2:
	return _page.get("_isles").call("middle", i)


func _film() -> void:
	_finish("letters")
	_finish("joined", 6, 3)
	var menu := await _menu()
	await _wait(1.0)
	await _tap(_hub.find_child("Place_road", true, false), 1.6)
	_page = _hub.get_node("Worlds")
	await _wait(2.4)
	await _touch(_isle_at(0), 2.0)
	await _touch(_isle_at(2), 2.0)
	await _touch(_isle_at(3), 1.8)
	await _touch(_isle_at(4), 2.4)
	await _tap(_node("Go"), 1.2)
	await _touch(_isle_at(5), 2.0)
	await _touch(_isle_at(6), 2.8)
	await _touch(_isle_at(1), 2.4)
	await _tap(_node("Go"), 3.2)
	menu.queue_free()
	await _wait(0.3)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_finish("letters", 5)
	var info := func(what: RenderingServer.RenderingInfo) -> int: return RenderingServer.get_rendering_info(what)
	var texture_before: int = info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	var start := Time.get_ticks_usec()
	_page = WorldSelect.new()
	add_child(_page)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("COST opening %.0f ms" % ((Time.get_ticks_usec() - start) / 1000.0))
	await _wait(1.5)
	for part in ["still", "Doel flies"]:
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		for i in 600:
			if part != "still" and i % 150 == 0:
				_page.call("_choose", [6, 3, 4, 0][i / 150])
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append(float(now - last) / 1000.0)
			last = now
		times.sort()
		print("COST %s | draw %d | triangles %d | median %.2f | p95 %.2f" % [part, info.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), info.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570]])
	print("COST textures %.0f MB (before %.0f), buffers %.0f MB" % [info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, texture_before / 1048576.0, info.call(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0])
	_page.call("_leave")
	await _wait(1.0)
	start = Time.get_ticks_usec()
	_page = WorldSelect.new()
	add_child(_page)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("COST opening again %.0f ms" % ((Time.get_ticks_usec() - start) / 1000.0))
	_page.free()
	await _wait(0.5)
	print("COST closed | textures %.0f MB" % (info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("WORLDS_TAG"), shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAILED: ", what)
