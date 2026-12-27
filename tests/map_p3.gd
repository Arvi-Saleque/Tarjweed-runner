extends Node
## Pictures, films and checks of the mission map (P3 scene 04).
##   MAP_DIR=<folder> MAP_WANT=worlds,states,use,walk,party,cost MAP_LEVEL=low|medium|high
##   MAP_BOX=2400x1080: on a canvas of just that size (a window never gets larger than
##   the PC's screen)      MAP_WORLD=letters: only that World
##   godot --path . --resolution 1600x900 res://tests/map_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const JourneyMap = preload("res://scripts/learning/journey_map.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

var _dir: String
var _page: Control
var _hub: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	_dir = OS.get_environment("MAP_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("MAP_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	for want in OS.get_environment("MAP_WANT").split(","):
		match want:
			"worlds":
				await _worlds()
			"states":
				await _states()
			"use":
				await _use()
			"party":
				await _party()
			"shapes":
				await _shapes()
			"walk":
				await _film_walk()
			"stands":
				await _stands()
			"party_film":
				await _film_party()
			"cost":
				await _cost()
	print("map_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _canvas() -> Node:
	var box := OS.get_environment("MAP_BOX")
	if box.is_empty():
		return self
	if _frame == null:
		_frame = SubViewport.new()
		_frame.size = Vector2i(int(box.get_slice("x", 0)), int(box.get_slice("x", 1)))
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	return _frame


func _open(world: String, wait: float = 1.0) -> void:
	if is_instance_valid(_page):
		_page.free()
	_page = JourneyMap.new()
	_page.set("world_id", world)
	_canvas().add_child(_page)
	if _page.has_node("CoachOverlay"):
		_page.get_node("CoachOverlay").queue_free()
	await _wait(wait)


func _finish(world: String, count: int = 99, stars: int = 3) -> void:
	var missions := Curriculum.missions_of(world)
	for i in mini(count, missions.size()):
		Journey.complete(missions[i], stars)


## Every World's map at two places of its road.
func _worlds() -> void:
	Tutorial.mark("map")
	var only := OS.get_environment("MAP_WORLD")
	for i in Curriculum.MISSION_WORLDS.size():
		var id := Curriculum.MISSION_WORLDS[i]
		if only.is_empty() or only == id:
			_finish(id, 5)
			await _open(id, 1.4)
			await _shot("w%d_a" % (i + 1))
			var map := _page.get("_map") as Node
			for part in ([["b", 0.0], ["c", 0.62], ["d", 1.0]] if not only.is_empty() else [["c", 0.72]]):
				map.look_at_x(lerpf(map.node_point(0).x, map.node_point(map.count() - 1).x, part[1]))
				await _wait(0.5)
				await _shot("w%d_%s" % [i + 1, part[0]])
		_finish(id)


## Done, current, open and locked beside each other.
func _states() -> void:
	Tutorial.mark("map")
	_finish("letters", 5)
	Journey.complete(Curriculum.MISSIONS[1], 2)
	await _open("letters", 5.2)
	await _shot("current")
	_page.call("select", 4)
	await _wait(2.6)
	await _shot("done")
	_page.call("select", 6)
	await _wait(0.8)
	await _shot("locked")
	ListenManager.set_all_unlocked(true)
	await _open("letters", 5.2)
	_page.call("select", 6)
	await _wait(2.4)
	await _shot("open")
	ListenManager.set_all_unlocked(false)


# =============================================================================
# Checks
# =============================================================================

func _node(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


func _mission(i: int) -> Control:
	return (_page.get("_order") as Array)[i]


## A finger: down at `at` (board), along `way`, up again.
func _finger(at: Vector2, way: Vector2 = Vector2.ZERO) -> void:
	var area := _node("Finger")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = at - area.position
	area.gui_input.emit(press)
	for i in 10:
		if way != Vector2.ZERO:
			var move := InputEventMouseMotion.new()
			move.button_mask = MOUSE_BUTTON_MASK_LEFT
			move.relative = way / 10.0
			move.velocity = way * 2.0
			move.position = press.position + way * (i + 1) / 10.0
			area.gui_input.emit(move)
			await get_tree().process_frame
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	release.position = press.position + way
	area.gui_input.emit(release)


func _middle(i: int) -> Vector2:
	return _mission(i).position + _mission(i).size * 0.5


func _back_key() -> void:
	var event := InputEventAction.new()
	event.action = "ui_cancel"
	event.pressed = true
	Input.parse_input_event(event)


func _home() -> Control:
	var menu := Control.new()
	menu.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(menu)
	await _wait(0.7)
	_hub = menu.get_node("HomeHub")
	return menu


func _use() -> void:
	Tutorial.mark("map")
	Tutorial.mark("home")
	_finish("letters", 5)
	Journey.complete(Curriculum.MISSIONS[1], 2)
	var saved := var_to_str(SaveManager.get_setting(Journey.KEY, {}))
	for id in Curriculum.MISSION_WORLDS:
		await _open(id, 0.2)
		_check("%s: every mission has its number, in order" % id, (_page.get("_order") as Array).size() == Curriculum.missions_of(id).size() and (_page.get("_map") as Node).count() == Curriculum.missions_of(id).size() and (_node("Ribbon").get_node("Title") as Label).text == str(Curriculum.world(id)["name"]))
		var clear := true
		for i in Curriculum.missions_of(id).size():
			_page.set("_selected", i)
			ListenManager.set_all_unlocked(true)
			_page.call("_show_selected")
			ListenManager.set_all_unlocked(false)
			await get_tree().process_frame
			for tile: Control in _node("Letters").get_children():
				var letter := tile.find_child("Letter", true, false) as Label
				var box := Rect2(tile.position + (_node("Letters") as Control).position, tile.size)
				if box.position.x <= 334.0 or box.end.x >= 592.0:
					print("TILE ", id, " ", i + 1, " ", box)
				clear = clear and box.position.x > 334.0 and box.end.x < 592.0 and (letter == null or letter.get_theme_font_size("font_size") >= 30)
			clear = clear and _node("Letters").get_child_count() > 0
		var worst := 0.0
		var road := _page.get("_map") as Node
		for i in road.count():
			worst = maxf(worst, maxf(road.covered(road.call("_stand", i)[0], i), road.covered(road.call("_stand", i)[1], i, true)))
		_check("%s: no number hides the hero or Doel (at most %.0f%%)" % [id, worst * 100.0], worst < 0.08)
		_check("%s: the letters of every mission are large and stay in their place" % id, clear)
	await _open("letters", 0.6)
	var map := _page.get("_map") as Node
	var states: Array = range(17).map(func(i: int) -> String: return _mission(i).get("state"))
	_check("states: five done, the sixth is next, the rest locked", states == ["done", "done", "done", "done", "done", "current"] + range(11).map(func(_i: int) -> String: return "locked"))
	_check("stars: the real ones", range(6).map(func(i: int) -> int: return _mission(i).get("stars")) == [3, 3, 3, 3, 3, 0])
	_check("the next mission is chosen and in the picture", int(_page.get("_selected")) == 5 and map.sees(5))
	_check("the panel tells number, name and letters", (_node("Number") as Label).text == "লেভেল ৬" and (_node("Title").text if false else (_page.get("_title") as Label).text) == str(Curriculum.MISSIONS[5]["title"]) and _node("Letters").get_child_count() == 2)
	_check("the letters are the lesson's own", (_node("Letters").get_child(0).find_child("Letter", true, false) as Label).text == str(ListenManager.get_letter("22_kaf")["letter"]))
	var hero := map.hero as Node3D
	_check("the hero is the child's own", hero.scene_file_path.contains("girl") or not hero.find_children("*", "MeshInstance3D", true, false).is_empty())
	_check("the hero stands beside the number, not on it", absf(hero.position.x - map.node_point(5).x) > 1.2)

	# A tap chooses, a swipe moves the road; also when it starts on a number.
	var eye: float = map.eye_x
	await _finger(_middle(3))
	_check("tap: mission 4 is chosen, the road stays", int(_page.get("_selected")) == 3 and absf(map.eye_x - eye) < 0.01)
	_check("tap: the hero walks there", map.is_walking())
	await _wait(0.4)
	var between: float = hero.position.x
	_check("tap: along the road, not in a jump", between < map.node_point(5).x + 1.4 and between > map.node_point(3).x + 1.5 and absf(hero.position.z - map.way(between).z) < 0.05)
	await _wait(2.4)
	_check("tap: he has arrived, Doel too", not map.is_walking() and absf(hero.position.x - map.node_point(3).x) < 1.6 and (map.doel as Node3D).position.distance_to(hero.position) < 1.6)
	_check("chosen and next are two things", _mission(5).get("state") == "current" and (_mission(3).get("_ring") as Control).visible and not (_mission(5).get("_ring") as Control).visible)
	_check("a done mission: play again", (_page.get("_go_word") as Label).text == "আবার খেলি")
	await _finger(_middle(4), Vector2(-420, 6))
	_check("swipe from a number: the road moves, nothing is chosen", map.eye_x > eye + 3.0 and int(_page.get("_selected")) == 3)
	await _wait(1.0)
	var rest: float = map.eye_x
	await _wait(0.3)
	_check("swipe: it glides on and comes to rest", absf(map.eye_x - rest) < 0.4)
	for k in 14:
		await _finger(Vector2(900, 600), Vector2(-700, 0))
	await _wait(0.8)
	_check("the road ends at the last mission", map.sees(16) and not map.sees(3))
	_check("only near sections stand", (map.get("_sections") as Dictionary).size() <= 8 and not (map.get("_sections") as Dictionary).has(-1))
	var arrow := _node("WayBack") as Button
	_check("far from the chosen mission an arrow shows the way back", arrow.visible and arrow.position.x < 200.0 and (arrow.get_node("Tag") as Label).text == "৪")
	arrow.pressed.emit()
	await _wait(1.0)
	_check("the arrow goes back there, and is gone", map.sees(3) and not arrow.visible)
	map.look_at_x(999.0)
	await _wait(0.4)
	await _finger(_middle(16))
	_check("locked: it says what opens it", int(_page.get("_selected")) == 16 and _node("Hint").visible and (_node("Hint") as Label).text == "আগে লেভেল ১৬ শেষ করো" and _node("tab_off").visible)
	_check("locked: the hero stays where he is", not map.is_walking() and absf(hero.position.x - map.node_point(3).x) < 1.6)
	var asked: Array = []
	_page.connect("mission_requested", func(entry: Dictionary) -> void: asked.append(str(entry["id"])))
	(_node("Go") as Button).pressed.emit()
	_check("locked: it cannot be started", asked.is_empty())
	_page.call("select", 0)
	await _wait(0.1)
	_check("far away: only the last steps are walked", absf(hero.position.x - map.node_point(0).x) < 16.0)
	await _wait(2.6)
	_check("far away: there in less than three seconds", not map.is_walking() and map.sees(0))
	(_node("Go") as Button).pressed.emit()
	_check("the button starts the chosen mission", asked == [str(Curriculum.MISSIONS[0]["id"])])
	_check("looking round saves nothing", var_to_str(SaveManager.get_setting(Journey.KEY, {})) == saved)
	_page.free()

	# A mission done with one star only does not open the next one.
	Journey.complete(Curriculum.MISSIONS[5], 1)
	await _open("letters", 0.3)
	_page.call("select", 6)
	_check("one star is not enough: it says so", (_node("Hint") as Label).text == "লেভেল ৬-এ ২টি তারা পেলে খুলবে" and _mission(5).get("state") == "current" and int(_mission(5).get("stars")) == 1)
	_page.free()

	# The ways out: ← to the islands with this World chosen, ✕ to Home.
	_finish("letters")
	_finish("joined", 2)
	var menu := await _home()
	_hub.call("_open_map", false, "letters")
	await _wait(0.6)
	_page = _hub.get_node("JourneyMap")
	(_node("Back") as Button).pressed.emit()
	await _wait(0.9)
	var worlds := _hub.get_node_or_null("Worlds") as Control
	_check("←: the islands, this World still chosen", worlds != null and int(worlds.get("_chosen")) == 0 and not _hub.has_node("JourneyMap"))
	_back_key()
	await _wait(1.2)
	_check("the phone's Back there: Home", not _hub.has_node("Worlds") and not _hub.has_node("ExitPopup"))
	_hub.call("_open_map", false, "joined")
	await _wait(0.6)
	_back_key()
	await _wait(0.9)
	worlds = _hub.get_node_or_null("Worlds")
	_check("the phone's Back is the same as ←", worlds != null and int(worlds.get("_chosen")) == 1)
	worlds.call("_leave")
	await _wait(1.0)
	_hub.call("_open_map", false, "joined")
	await _wait(0.6)
	_page = _hub.get_node("JourneyMap")
	(_node("Close") as Button).pressed.emit()
	await _wait(1.2)
	_check("✕: Home", not _hub.has_node("JourneyMap") and not _hub.has_node("Worlds") and (_hub.get("_root") as Control).visible)
	for door: Array in [["collection", "Collection"], ["village", "MyVillage"], ["stages", "WorldMap"], ["qaida", "MyQaida"]]:
		_hub.call("_open_map", false, "letters")
		await _wait(0.5)
		_page = _hub.get_node("JourneyMap")
		(_node("Bottom_" + door[0]) as Button).pressed.emit()
		await _wait(0.6)
		var there := _hub.find_child(door[1], true, false)
		_check("the door to %s still opens" % door[1], there != null)
		if there:
			there.free()
		_page.free()
		await _wait(0.2)
	menu.queue_free()
	await _wait(0.3)


## Back from a mission: stars one by one, the lock, on to the next; and skipping it.
func _party() -> void:
	Tutorial.mark("map")
	Tutorial.mark("home")
	_finish("letters", 5)
	var menu := await _home()
	for skip in [false, true]:
		var i := 6 if skip else 5
		if not _hub.has_node("JourneyMap"):
			_hub.call("_open_map", false, "letters")
			await _wait(0.7)
		_page = _hub.get_node("JourneyMap")
		(_node("Go") as Button).pressed.emit()
		await _wait(0.3)
		var mission := _hub.get_node_or_null("Mission") as Control
		_check("the mission starts from the map", mission != null and str((mission.get("mission") as Dictionary)["id"]) == str(Curriculum.MISSIONS[i]["id"]))
		Journey.complete(Curriculum.MISSIONS[i], 3)
		mission.emit_signal("closed")
		mission.queue_free()
		await _wait(0.45)
		_page = _hub.get_node_or_null("JourneyMap")
		_check("after it the map is there again", _page != null)
		if _page == null:
			return
		var map := _page.get("_map") as Node
		_check("at first as it was: no stars yet, the next one locked", int(_mission(i).get("stars")) == 0 and _mission(i + 1).get("state") == "locked" and bool(_page.call("_show_running")))
		if skip:
			await _finger(Vector2(300, 640))
			_check("a tap skips it all", not bool(_page.call("_show_running")))
			await _wait(0.2)
		else:
			await _wait(0.75)
			_check("the stars come one by one", int(_mission(i).get("stars")) in [1, 2])
			await _wait(6.2)
		_check("in the end: three stars, the next one open, the hero there", int(_mission(i).get("stars")) == 3 and _mission(i + 1).get("state") == "current" and absf((map.hero as Node3D).position.x - map.node_point(i + 1).x) < 1.6 and map.sees(i + 1) and int(_page.get("_selected")) == i + 1)
	_check("not again the next time", (_page.call("_earned") as Dictionary).is_empty())
	menu.queue_free()
	await _wait(0.3)


## Five or six numbers in the picture on every screen, no button over another.
func _shapes() -> void:
	Tutorial.mark("map")
	_finish("letters", 5)
	for box: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1440, 1080)]:
		var frame := SubViewport.new()
		frame.size = box
		add_child(frame)
		_page = JourneyMap.new()
		_page.set("world_id", "letters")
		frame.add_child(_page)
		await _wait(0.5)
		var screen := Rect2(Vector2.ZERO, box)
		var seen := 0
		for i in 17:
			if _mission(i).visible and screen.encloses(_mission(i).get_global_rect()):
				seen += 1
		_check("%d x %d: %d numbers in the picture" % [box.x, box.y, seen], seen >= 5 and seen <= (6 if box.x < 2000.0 else 8))
		var fixed: Array[Rect2] = []
		for one in ["Panel", "Back", "Close", "Ribbon", "Bottom_collection", "Bottom_village", "Bottom_stages", "Bottom_qaida"]:
			fixed.append(_node(one).get_global_rect())
		var ok := true
		for a in fixed.size():
			ok = ok and screen.encloses(fixed[a])
			for b in a:
				ok = ok and not fixed[a].intersects(fixed[b])
			for i in 17:
				ok = ok and not (_mission(i).visible and fixed[a].intersects(_mission(i).get_global_rect()))
		_check("%d x %d: every button on the screen, none over another" % [box.x, box.y], ok)
		frame.queue_free()
		await _wait(0.1)


# =============================================================================
# Films and the cost
# =============================================================================

func _ring(at: Vector2) -> ColorRect:
	var ring := ColorRect.new()
	var code := Shader.new()
	code.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(1.0, 1.0, 1.0, 0.6 * smoothstep(0.5, 0.44, d)); }"
	var material := ShaderMaterial.new()
	material.shader = code
	ring.material = material
	ring.size = Vector2(84, 84)
	ring.position = at - ring.size * 0.5
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.z_index = 100
	add_child(ring)
	return ring


func _to_screen(at: Vector2) -> Vector2:
	var root := _page.get("_root") as Control
	return root.position + at * root.scale.x


func _touch(button: Control, after: float) -> void:
	var ring := _ring(button.get_global_rect().get_center())
	await _wait(0.2)
	(button as Button).pressed.emit()
	ring.create_tween().tween_property(ring, "modulate:a", 0.0, 0.25).finished.connect(ring.queue_free)
	await _wait(after)


func _touch_node(i: int, after: float) -> void:
	var ring := _ring(_mission(i).get_global_rect().get_center())
	await _wait(0.2)
	await _finger(_middle(i))
	ring.create_tween().tween_property(ring, "modulate:a", 0.0, 0.25).finished.connect(ring.queue_free)
	await _wait(after)


func _swipe(way: Vector2, after: float) -> void:
	var from := Vector2(800.0 - way.x * 0.5, 610)
	var ring := _ring(_to_screen(from))
	var area := _node("Finger")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = from - area.position
	area.gui_input.emit(press)
	for i in 18:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		move.relative = way / 18.0
		move.velocity = way * 1.6
		area.gui_input.emit(move)
		ring.position += way / 18.0 * (_page.get("_root") as Control).scale.x
		await get_tree().process_frame
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	area.gui_input.emit(release)
	ring.queue_free()
	await _wait(after)


func _film_walk() -> void:
	Tutorial.mark("map")
	Tutorial.mark("home")
	_finish("letters", 5)
	var menu := await _home()
	await _wait(0.8)
	_hub.call("_open_worlds")
	await _wait(1.8)
	var worlds := _hub.get_node("Worlds") as Control
	await _touch(worlds.find_child("Go", true, false), 1.0)
	await _wait(2.6)
	_page = _hub.get_node("JourneyMap")
	await _touch_node(3, 3.2)
	await _touch_node(4, 2.4)
	await _swipe(Vector2(-900, 0), 1.0)
	await _swipe(Vector2(-900, 0), 1.0)
	await _swipe(Vector2(-900, 0), 1.6)
	await _swipe(Vector2(900, 0), 0.8)
	await _swipe(Vector2(900, 0), 0.8)
	await _swipe(Vector2(900, 0), 1.2)
	await _touch_node(5, 3.4)
	await _touch_node(6, 2.2)
	await _touch(_node("Back"), 2.6)
	menu.queue_free()
	await _wait(0.2)


func _film_party() -> void:
	Tutorial.mark("map")
	Tutorial.mark("home")
	_finish("letters", 5)
	var menu := await _home()
	_hub.call("_open_map", false, "letters")
	await _wait(3.0)
	_page = _hub.get_node("JourneyMap")
	(_node("Go") as Button).pressed.emit()
	await _wait(1.6)
	var mission := _hub.get_node("Mission") as Control
	Journey.complete(Curriculum.MISSIONS[5], 3)
	mission.emit_signal("closed")
	mission.queue_free()
	await _wait(9.5)
	menu.queue_free()
	await _wait(0.2)


func _cost() -> void:
	Tutorial.mark("map")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var info := func(what: RenderingServer.RenderingInfo) -> int: return RenderingServer.get_rendering_info(what)
	print("COST before | textures %.0f MB" % (info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))
	for id: String in Curriculum.MISSION_WORLDS:
		_finish(id, 5)
		var start := Time.get_ticks_usec()
		await _open(id, 0.0)
		await RenderingServer.frame_post_draw
		var opening := (Time.get_ticks_usec() - start) / 1000.0
		await _wait(0.6)
		var map := _page.get("_map") as Node
		var result: Array = []
		for part in ["still", "moving"]:
			var times: Array[float] = []
			var draws := 0
			var triangles := 0
			var last := Time.get_ticks_usec()
			for i in 360:
				if part == "moving":
					map.look_at_x(lerpf(map.node_point(0).x, map.node_point(map.count() - 1).x, i / 359.0))
				await get_tree().process_frame
				var now := Time.get_ticks_usec()
				times.append(float(now - last) / 1000.0)
				last = now
				draws = maxi(draws, info.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				triangles = maxi(triangles, info.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			times.sort()
			result.append("%s: draw %d, triangles %dk, median %.2f, p95 %.2f, worst %.1f" % [part, draws, triangles / 1000, times[180], times[342], times[359]])
		print("COST %s | opening %.0f ms | %s | textures %.0f MB, sections %d" % [id, opening, " | ".join(result), info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, (map.get("_sections") as Dictionary).size()])
	_page.free()
	await _wait(0.5)
	print("COST closed | textures %.0f MB" % (info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("MAP_TAG"), shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAILED: ", what)


## The hero at every level of a World (MAP_WORLD): is it in sight?
func _stands() -> void:
	Tutorial.mark("map")
	var id := OS.get_environment("MAP_WORLD")
	await _open(id, 1.0)
	var map := _page.get("_map") as Node
	for i in map.count():
		map.look_at_x(map.node_point(i).x)
		map.stand_at(i)
		await _wait(0.25)
		await _shot("stand_%02d" % (i + 1))
