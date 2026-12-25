extends Node
## Pictures, films and checks of "আমার গ্যারেজ" (P3 scene 11).
##   GAR_DIR=<folder> GAR_WANT=pages|rules|fit|cost|film|showcase|faces GAR_LEVEL=low|medium|high GAR_BOX=2400x1080 GAR_STARS=0..99
##   godot --path . --resolution 1600x900 res://tests/garage_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")
const Garage = preload("res://scripts/ui/garage_screen.gd")

var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level(_env("GAR_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("GAR_HERO", "bd_salwar"), 0, "আয়েশা")
	_stars(int(_env("GAR_STARS", "12")))
	if OS.has_environment("GAR_BOX"):
		_set_box(Vector2i(int(OS.get_environment("GAR_BOX").get_slice("x", 0)), int(OS.get_environment("GAR_BOX").get_slice("x", 1))))
	for want in _env("GAR_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
		await _wait(0.3)
	print("garage_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, more: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _set_box(box: Vector2i) -> void:
	if _frame == null:
		_frame = SubViewport.new()
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	_frame.size = box


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("GAR_DIR"), OS.get_environment("GAR_TAG"), shot_name])


## A save with about so many stars, all of them from missions.
func _stars(many: int) -> void:
	SaveManager.set_setting(Journey.KEY, {})
	for one: Dictionary in Curriculum.missions_of(Curriculum.MISSION_WORLDS[0]):
		if VehicleCatalog.total_stars() < many:
			Journey.complete(one, mini(3, many - VehicleCatalog.total_stars()))


func _open(mode: String) -> void:
	if is_instance_valid(_page):
		_page.free()
		await get_tree().process_frame
	var start := Time.get_ticks_msec()
	_page = Garage.new()
	_page.start_mode = mode
	(_frame if _frame else get_tree().root).add_child(_page)
	await RenderingServer.frame_post_draw
	print("OPEN %s %d ms" % [mode, Time.get_ticks_msec() - start])


func _press(button_name: String) -> void:
	(_page.find_child(button_name, true, false) as Button).pressed.emit()


func _pages() -> void:
	for one: Array in [["car", "mini"], ["car", "sports"], ["bike", "rickshaw"], ["boat", "painted"], ["plane", "small"], ["car", "pickup"], ["bike", "scooter"], ["boat", "sail"]]:
		if OS.has_environment("GAR_ONLY") and not OS.get_environment("GAR_ONLY").split(",").has(one[1]):
			continue
		await _open(one[0])
		_page.call("_on_ride", one[1])
		await _wait(1.6)
		await _shot("%s_%s" % one)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for mode: String in Garage.TABS:
		await _open(mode)
		await _wait(1.6)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		while times.size() < 700:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		times.sort()
		print("COST %-6s draws %3d tris %6d median %.2f p95 %.2f p99 %.2f ms textures %3.0f MB" % [mode, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[350], times[665], times[693], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


func _rules() -> void:
	var before := VehicleCatalog.total_stars()
	AdventureMode.set_mode(AdventureMode.RUNNER)
	await _open("car")
	_check("the chosen ride is on the floor", str(_page.get("_shown")) == "jeep" and (_page.get("_room") as Control).ride != null)
	_press("Ride_cng")
	_check("a tap only shows it", str(_page.get("_shown")) == "cng" and VehicleCatalog.get_selected("car") == "jeep")
	_press("Ok")
	await get_tree().process_frame
	_check("the button keeps it, and the way to travel", VehicleCatalog.get_selected("car") == "cng" and AdventureMode.get_mode() == "car")
	_check("then the button starts the game", (_page.get("_ok").get("word") as Label).text == "চলো খেলি")
	# One that is not open.
	await _wait(0.7)
	_press("Ride_sports")
	await get_tree().process_frame
	_check("a closed one can be looked at and says what it needs", str(_page.get("_shown")) == "sports" and (_page.find_child("Note", true, false) as Label).text.contains(str(load("res://scripts/ui/kid_ui.gd").bn(18 - before))), (_page.find_child("Note", true, false) as Label).text)
	_press("Ok")
	_page.call("_on_color", 1, true)
	_check("but not kept, nor painted", VehicleCatalog.get_selected("car") == "cng" and int(VehicleCatalog.get_look("car", "sports")["color_index"]) == 0)
	# Looks are kept for each ride.
	_press("Ride_mini")
	_press("Color_1")
	_press("Trim")
	_press("Sticker")
	var look := VehicleCatalog.get_look("car", "mini")
	_check("colour, wheels and sticker are kept", int(look["color_index"]) == 1 and int(look["trim"]) == 1 and str(look["sticker"]) == "star", str(look))
	_press("Color_6")
	_check("gold only when it is won", int(VehicleCatalog.get_look("car", "mini")["color_index"]) == 1)
	var place := AdventureMode.get_place("car")
	_press("Way")
	_check("the way changes", AdventureMode.get_place("car") != place)
	# Every page: every ride can be put on the floor.
	for mode: String in Garage.TABS:
		_press("Tab_" + mode)
		await _wait(0.35)
		_check("%s: its own place" % mode, _page.get("_room").mode == mode and _page.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n.get_script() == load("res://scripts/ui/garage_room.gd") and not n.is_queued_for_deletion()).size() == 1)
		for info: Dictionary in _page.call("_rides"):
			_page.call("_on_ride", str(info["id"]))
			await get_tree().process_frame
			_check("%s stands there" % info["id"], is_instance_valid(_page.get("_room").ride) and _page.get("_room").ride.find_children("*", "MeshInstance3D", true, false).size() >= 2)
	_press("Tab_plane")
	await get_tree().process_frame
	_press("Color_2")
	_press("Ok")
	_check("the plane: its paint and the way to travel are kept", PlaneRig.get_paint() == "forest" and AdventureMode.get_mode() == "plane")
	_check("nothing here gives or takes stars", VehicleCatalog.total_stars() == before)
	var turner := _page.get("_room").get("_turner") as Node3D
	var from := turner.rotation.y
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(200, 0)
	_page.call("_on_spin_input", drag)
	await _wait(0.5)
	_check("a finger turns it", absf(turner.rotation.y - from) > 1.5, str(turner.rotation.y - from))
	var said := []
	_page.closed.connect(func() -> void: said.append("closed"))
	_page.play_requested.connect(func() -> void: said.append("play"))
	await _wait(0.4)
	_press("Ok")
	_check("off it goes", said == ["play", "closed"], str(said))
	await get_tree().process_frame
	await _open("boat")
	_page.closed.connect(func() -> void: said.append("back"))
	_press("Back")
	_press("Back")
	await _wait(0.6)
	_check("back, once", said.count("back") == 1)


func _on_screen(node: Control) -> Rect2:
	var way := node.get_global_transform()
	return Rect2(way * Vector2.ZERO, node.size * way.get_scale())


func _fit() -> void:
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_set_box(box)
		for mode: String in Garage.TABS:
			await _open(mode)
			await _wait(0.4)
			var full := Rect2(Vector2.ZERO, Vector2(box)).grow(1.0)
			var tag := "%s %dx%d" % [mode, box.x, box.y]
			var ok := true
			for part: String in ["Back", "Stars", "NamePlate", "Panel", "Ok"]:
				ok = ok and full.encloses(_on_screen(_page.find_child(part, true, false)))
			_check("%s: all on the screen" % tag, ok)
			var room: Control = _page.get("_room")
			var ride: Vector2 = room.spot(0.0, 0.6)
			var panel := _on_screen(_page.find_child("Panel", true, false))
			_check("%s: ride and child are beside the page" % tag, room.spot(1.45, 0.3).x < panel.position.x + 30.0 and room.spot(-2.5, 0.3).x > -20.0 and ride.y > box.y * 0.3, "%s %s" % [room.spot(-2.5, 0.3), room.spot(1.45, 0.3)])
			for label: Label in _page.find_children("*", "Label", true, false):
				if label.is_visible_in_tree() and not label.text.is_empty():
					var wide := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
					_check("%s: '%s' fits" % [tag, label.text], wide <= label.size.x + 1.0, "%.0f in %.0f" % [wide, label.size.x])
			if mode == "car":
				await _shot("fit_%dx%d" % [box.x, box.y])


# -- Films: only a finger on the screen ---------------------------------------------------

class Finger extends Control:
	var down := false
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 30.0 if down else 22.0, Color(1, 1, 1, 0.55 if down else 0.28))
		draw_arc(Vector2.ZERO, 30.0 if down else 22.0, 0, TAU, 32, Color(0.1, 0.3, 0.25, 0.7 if down else 0.3), 3.0, true)


var _finger: Finger


func _click(at: Vector2, down: bool) -> void:
	_finger.down = down
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = at
	event.global_position = at
	get_viewport().push_input(event, true)


func _slide(to: Vector2, seconds: float) -> void:
	var from := _finger.position
	var last := from
	var gone := 0.0
	while gone < seconds:
		await get_tree().process_frame
		gone += get_process_delta_time()
		_finger.position = from.lerp(to, smoothstep(0.0, 1.0, minf(1.0, gone / seconds)))
		if _finger.down:
			var event := InputEventMouseMotion.new()
			event.position = _finger.position
			event.global_position = event.position
			event.relative = event.position - last
			event.button_mask = MOUSE_BUTTON_MASK_LEFT
			get_viewport().push_input(event, true)
		last = _finger.position


func _touch(button_name: String, after: float = 1.0) -> void:
	await _slide(_on_screen(_page.find_child(button_name, true, false)).get_center(), 0.45)
	_click(_finger.position, true)
	await _wait(0.12)
	_click(_finger.position, false)
	await _wait(after)


func _drag(from: Vector2, to: Vector2, seconds: float) -> void:
	await _slide(from, 0.4)
	_click(from, true)
	await _slide(to, seconds)
	_click(to, false)
	await _wait(0.5)


func _film() -> void:
	_finger = Finger.new()
	_finger.z_index = 100
	_finger.top_level = true
	_finger.position = Vector2(900, 700)
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_finger)
	await _open("car")
	await _wait(1.4)
	for one: Array in [["Ride_mini", 1.6], ["Color_3", 0.9], ["Color_0", 0.7], ["Trim", 0.9], ["Sticker", 0.9]]:
		await _touch(one[0], one[1])
	await _drag(Vector2(330, 520), Vector2(760, 520), 1.2)
	for one: Array in [["Ride_cng", 1.8], ["Ride_sports", 2.2], ["Ok", 1.0], ["Ride_mini", 1.0], ["Ok", 2.4], ["Tab_bike", 1.6], ["Ride_rickshaw", 1.8], ["Ride_motorbike", 1.6], ["Ride_scooter", 1.4], ["Tab_boat", 1.8], ["Ride_painted", 1.8], ["Ride_sail", 1.4], ["Trim", 1.0], ["Trim", 1.2], ["Ride_fishing", 1.6], ["Tab_plane", 1.8], ["Color_1", 1.0], ["Color_4", 1.0]]:
		await _touch(one[0], one[1])
	await _drag(Vector2(760, 520), Vector2(300, 520), 1.4)
	await _touch("Ok", 2.6)
	_finger.queue_free()


## The two children alone on the stand, going through what they can do; Doel answers.
func _showcase() -> void:
	AudioManager.start_menu_music(0.5)
	var Room := load("res://scripts/ui/hero_room.gd")
	var Kit := load("res://scripts/ui/kit/kit.gd")
	var Stage3D := load("res://scripts/learning/stage/stage3d.gd")
	for wear: String in ["bd_salwar", "bd_panjabi"]:
		var room: Control = Room.new()
		add_child(room)
		var box := get_viewport().get_visible_rect().size
		var k := box.y / 900.0
		room.setup(box, 0.36)
		room.wear(wear, 0)
		room.set("_calm", 999.0)
		var pill: Control = Kit.patch("pill_cream", Vector2(560, 104) * k, Vector2(940, 400) * k)
		room.add_child(pill)
		var word: Label = Kit.label("", int(52 * k))
		word.position = Vector2(940, 398) * k
		word.size = Vector2(560, 90) * k
		room.add_child(word)
		await _wait(0.6)
		for one: Array in [["Idle", 3.4, "দাঁড়িয়ে থাকা", ""], ["Wave", 2.4, "হাত নাড়া", "HeadTilt"], ["Victory", 2.4, "আনন্দে হাত তোলা", "WingCelebrate"], ["Clap", 2.2, "হাততালি", "HappyJump"], ["Happy", 1.4, "লাফিয়ে ওঠা", "HappyJump"], ["LookAround", 2.4, "চারপাশ দেখা", "HeadTilt"], ["Walk", 2.6, "হাঁটা", ""], ["Run", 2.4, "দৌড়", "Fly"], ["Celebrate", 2.6, "উৎসব", "WingCelebrate"]]:
			word.text = one[2]
			room.call("turn", 0.9 if one[0] in ["Walk", "Run"] else (-0.9 if one[0] == "Celebrate" else 0.0))
			Stage3D.act(room.get("hero"), one[0], one[1], "Idle")
			if not str(one[3]).is_empty():
				Stage3D.act(room.get("doel"), one[3], minf(one[1], 1.6), "Idle")
			await _wait(float(one[1]) + 0.35)
		room.queue_free()


## Close to the faces, with every look they can have.
func _faces() -> void:
	var Kit := load("res://scripts/ui/kit/kit.gd")
	var k := 0
	for wear: String in ["bd_salwar", "bd_panjabi"]:
		for face: String in ["calm", "smile", "happy", "talk", "surprised", "think"]:
			var view: Control = Kit.Portrait.new().setup(Vector2(320, 450), false, true)
			view.position = Vector2(260 * (k % 6) + 10, 450 * (k / 6))
			add_child(view)
			var hero: Node3D = view.hero(["Idle"] as Array[String], 0.15, wear)
			hero.call("set_face", face)
			view.stage.call("look", Vector3(0.0, 1.38, 4.0), Vector3(0.0, 1.32, 0.0), 16.0)
			k += 1
	await _wait(1.0)
	await _shot("faces")
