extends Node
## Pictures, films and checks of "আমার গ্রাম" (P3 scene 10).
##   VIL_DIR=<folder> VIL_WANT=views VIL_STATE=fresh|half|full VIL_LEVEL=low|medium|high VIL_BOX=2400x1080 VIL_TIME=day
##   views: from the start and from every place; spots: each thing that was won, close by; times: day, night, rain ...
##   rules: progress, saves, arranging, touch; walk: hundreds of ways, never through water or a wall; poke: every
##   thing answers and is itself again; fit: three screens; cost: a run through the village; sight: is the hero ever
##   hidden; film: VIL_FILM=walk|new|arrange|hours, a child's finger and the game's own sound (--write-movie)
##   godot --path . --resolution 1600x900 res://tests/village_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Map = preload("res://scripts/learning/village/village_map.gd")
const MyVillage = preload("res://scripts/ui/my_village.gd")

var _dir: String
var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	_dir = OS.get_environment("VIL_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("VIL_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("VIL_HERO", "bd_salwar"), 0, "আয়েশা")
	if OS.has_environment("VIL_LIBRARY"):   # (the reading room built in level 1.19)
		SaveManager.set_setting("my_library", [1, 1, 0])
	if OS.has_environment("VIL_KITE"):   # (the kite made in level 1.12)
		SaveManager.set_setting("my_kite", [1, 1])
	if OS.has_environment("VIL_BOX"):
		_set_box(Vector2i(int(OS.get_environment("VIL_BOX").get_slice("x", 0)), int(OS.get_environment("VIL_BOX").get_slice("x", 1))))
	for want in OS.get_environment("VIL_WANT").split(","):
		match want:
			"views":
				await _views()
			"spots":
				await _spots()
			"cost":
				await _cost()
			"rules":
				await _rules()
			"walk":
				await _walks()
			"poke":
				await _pokes()
			"fit":
				await _fit()
			"times":
				await _times()
			"touch":
				await _fingers()
			"arrange":
				await _arranging()
			"film":
				await _film()
			"sight":
				await _sight()
	if is_instance_valid(_page):
		_page.free()
		await _wait(0.3)
	print("village_p3: %d passed, %d failed" % [_passed, _failed])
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
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("VIL_TAG"), shot_name])


## A real save: "fresh" nothing yet, "half" 8 missions, "full" every World.
func _state(kind: String) -> void:
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	var left: int = {"fresh": 0, "one": 1, "half": 8, "full": 999}[kind]
	for world: String in Curriculum.MISSION_WORLDS:
		for one: Dictionary in Curriculum.missions_of(world):
			if left > 0:
				Journey.complete(one, 3)
				left -= 1


func _open(kind: String, seen: bool = true, pieces: Variant = null) -> void:
	if is_instance_valid(_page):
		_page.free()
		await get_tree().process_frame
	_state(kind)
	if seen:
		Rewards.mark_seen()
	SaveManager.set_setting("my_village", pieces)
	await _reopen()


func _reopen() -> void:
	if is_instance_valid(_page):
		_page.free()
		await get_tree().process_frame
	var start := Time.get_ticks_msec()
	_page = MyVillage.new()
	(_frame if _frame else get_tree().root).add_child(_page)
	_page.get("_view").call("set_time", _env("VIL_TIME", "day"))
	await RenderingServer.frame_post_draw
	print("OPEN %d ms" % (Time.get_ticks_msec() - start))


func _view() -> Control:
	return _page.get("_view")


func _world() -> Node:
	return _view().get("world")


func _count() -> String:
	return "draws %d tris %d awake %d squares %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), _world().call("awake"), _world().chunks.call("built")]


func _stand(at: Vector3, turn: float = -0.30) -> void:
	_world().hero.call("stand", at)
	_view().set("turn", turn)
	_view().call("_follow", 1.0, true)
	_world().chunks.call("follow", at, 1.0, 0.0)
	_world().call("_watch")


func _views() -> void:
	var state := _env("VIL_STATE", "full")
	await _open(state)
	await _wait(1.2)
	await _shot(state + "_0start")
	print("VIEW start ", _count())
	if OS.has_environment("VIL_LIBRARY"):
		_stand(Vector3(14.6, 0, 19.0), -0.2)
		await _wait(0.8)
		await _shot(state + "_library")
		print("VIEW library ", _count())
		_page.call("_on_area_tapped", "library")
		await _wait(3.0)
		await _shot(state + "_library_qaida")
		return
	for one: Array in [["1meadow", Vector3(2, 0, 7), 0.0], ["2west", Vector3(-18, 0, -2), 0.5], ["3bridge", Vector3(14.6, 0, -9.6), -0.5], ["4market", Vector3(27, 0, -24), -0.9], ["5north", Vector3(8, 0, -31), 0.2], ["6station", Vector3(24.4, 0, -39), 0.0], ["7south", Vector3(-6, 0, 17), 0.3], ["8bank", Vector3(18, 0, -2), -0.9]]:
		_stand(one[1], one[2])
		await _wait(0.6)
		await _shot("%s_%s" % [state, one[0]])
		print("VIEW ", one[0], " ", _count())


func _spots() -> void:
	await _open("full")
	var only := OS.get_environment("VIL_ONLY")
	for id: String in (Array(only.split(",")) if not only.is_empty() else Map.SPOTS.keys()):
		var middle: Vector3 = Map.SPOTS[id][0]
		var free: Vector3 = _world().walk.call("nearest_free", middle + Vector3(-1.5, 0, 5.0), 14.0)
		_stand(free, 0.0)
		await _wait(0.4)
		_world().call("poke", id)
		await _wait(0.7)
		await _shot("spot_" + id)


## Wherever the hero stands and however the view is turned: can it be seen past the real leaves and roofs?
func _sight() -> void:
	await _open("full")
	_view().set_process(false)
	_world().hero.set_process(false)
	var shapes: Dictionary = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var seen := 0
	var lost: Array[String] = []
	var tally := [0, 0, 0, 0, 0]
	var tested := 0
	while seen < 300:
		var at: Vector3 = _world().walk.call("nearest_free", Vector3(rng.randf_range(-34.0, 44.0), 0.0, rng.randf_range(-46.0, 22.0)))
		if at == Vector3.INF:
			continue
		seen += 1
		_stand(at, rng.randf_range(-PI, PI))
		for spot: Node3D in _world().spots.values():
			if spot.global_position.distance_to(at) < 20.0:
				spot.call("rest_deep", 0)
		var eye: Vector3 = _view().get("_eye")
		var by := ""
		var blocked := 0
		for part: Vector2 in [Vector2(0, 0.75), Vector2(0, 1.45), Vector2(-0.3, 1.1), Vector2(0.3, 1.1)]:
			var target := at + Vector3(0, part.y, 0) + (eye - at).cross(Vector3.UP).normalized() * part.x
			for node: MeshInstance3D in _view().find_children("*", "MeshInstance3D", true, false):
				if node.mesh == null or node.skin or node.get_parent().name in ["Far", "Small"] or not node.is_visible_in_tree() or _world().hero.is_ancestor_of(node):
					continue
				var box: AABB = node.global_transform * node.get_aabb()
				if not box.intersects_segment(eye, target):
					continue
				tested += 1
				if not shapes.has(node.mesh):
					shapes[node.mesh] = node.mesh.generate_triangle_mesh()
				var back := node.global_transform.affine_inverse()
				if shapes[node.mesh] and not (shapes[node.mesh] as TriangleMesh).intersect_segment(back * eye, back * target).is_empty():
					blocked += 1
					by = str(_view().get_path_to(node))
					break
		tally[blocked] += 1
		tested += 0
		if blocked == 4:
			lost.append("%s turn %.2f way %s covered %.2f by %s" % [at.snapped(Vector3.ONE * 0.1), _view().get("turn"), _view().get("_round"), _view().call("_covered", at + Vector3(0, 1.15, 0), eye), by])
		if seen % 20 == 0:
			await get_tree().process_frame
	print("VIEW parts of the hero hidden (0 to 4): ", tally, ", meshes looked at ", tested)
	_check("the check looks at real meshes", tested > 500, str(tested))
	for one in lost:
		print("LOST ", one)
	_check("the hero is in sight from %d places" % seen, lost.size() <= 3, "%d hidden" % lost.size())


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _open(_env("VIL_STATE", "full"))
	await _wait(1.0)
	# A walk through the whole village, running.
	for goal: Vector3 in [Vector3(14.4, 0, -10.0), Vector3(20.5, 0, -21.0), Vector3(30, 0, -21), Vector3(13, 0, -29)]:
		_world().hero.call("go_to", goal)
		var times: Array[float] = []
		var draws := 0
		var tris := 0
		var last := Time.get_ticks_usec()
		var until := last + 5000000
		while last < until:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		times.sort()
		print("COST %s draws max %3d tris max %6d median %.2f p95 %.2f p99 %.2f worst %.1f ms textures %3.0f MB awake %d" % [goal, draws, tris, times[times.size() / 2], times[int(times.size() * 0.95)], times[int(times.size() * 0.99)], times[-1], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, _world().call("awake")])


func _walks() -> void:
	# Without the bridge the other side of the river cannot be reached, with it the hero walks over it.
	await _open("fresh")
	var world := _world()
	var hero: Node3D = world.hero
	_check("nothing won: no way over the river", (world.walk.call("way", Map.START, Vector3(20.5, 0, -21)) as PackedVector3Array).is_empty())
	hero.set_process(false)
	hero.call("go_to", Vector3(20.5, 0, -21))
	while hero.call("is_walking"):
		hero.call("_walk", 0.05)
	_check("a place over the river: the hero goes as far as the bank", world.walk.call("is_land", hero.position) and hero.position.distance_to(Map.SPOTS["m_bridge"][0]) < 6.0, str(hero.position))
	await _open("full")
	world = _world()
	hero = world.hero
	hero.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var wet := 0
	var stuck := 0
	var ways := 0
	var far := 0.0
	var over := 0.0
	for k in 160:
		var goal := Vector3(rng.randf_range(-36.0, 46.0), 0.0, rng.randf_range(-48.0, 24.0))
		if k % 10 == 0:
			goal = Vector3(20.5, 0, -21) if k % 20 == 0 else Vector3(13.8, 0, -9.0)
		if world.walk.call("nearest_free", goal) == Vector3.INF:
			continue
		if not hero.call("go_to", goal):
			stuck += 1
			continue
		ways += 1
		var last := hero.position
		var steps := 0
		while hero.call("is_walking") and steps < 4000:
			steps += 1
			hero.call("_walk", 0.05)
			far += last.distance_to(hero.position)
			last = hero.position
			if not world.walk.call("is_land", hero.position) or world.walk.call("nearest_free", hero.position, 0.45) == Vector3.INF:
				wet += 1
			over = maxf(over, hero.position.y)
		if steps >= 4000:
			stuck += 1
	_check("%d ways, %.0f m: never in the water, in a wall or in a tree" % [ways, far], wet == 0, "%d steps" % wet)
	_check("every place of the village can be reached", stuck == 0, str(stuck))
	_check("over the bridge one goes up and down", over > 0.95 and over < 1.2, str(over))
	for id: String in Map.SPOTS:
		_check("%s can be visited on foot" % id, not (world.walk.call("way", Map.START, Map.SPOTS[id][0]) as PackedVector3Array).is_empty())
	# Near it walks, far it runs; it turns with its way.
	hero.set_process(true)
	hero.call("stand", Vector3(0, 0, 7.8))
	hero.call("go_to", Vector3(-3.0, 0, 7.8))
	await _wait(0.8)
	_check("near: it walks", str(hero.get("_clip")) == "Walk" and float(hero.speed) < 2.4)
	hero.call("go_to", Vector3(-17.6, 0, 3.0))
	await _wait(1.0)
	_check("far: it runs, Doel flies after it", str(hero.get("_clip")) == "Run" and float(hero.speed) > 4.0 and hero.doel.position.y > 0.4)
	_check("it looks where it goes", absf(angle_difference(hero.model.rotation.y, -PI * 0.5)) < 0.7)
	await _wait(6.5)
	_check("there it stands still, Doel beside it on the ground", not hero.call("is_walking") and hero.speed < 0.1 and str(hero.get("_clip")) not in ["Walk", "Run"] and hero.doel.position.distance_to(hero.position) < 2.6 and hero.doel.position.y < 0.5)


func _event(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = pos
	_view().call("_gui_input", event)


func _move(pos: Vector2, by: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = pos
	event.relative = by
	_view().call("_gui_input", event)


func _on_view(at: Vector3) -> Vector2:
	return _view().stage.call("project", at)


func _rules() -> void:
	# Every step of the story and nothing else.
	var steps: Array = []
	for world: String in Curriculum.MISSION_WORLDS:
		for step: Array in VillageStory.story_of(world):
			steps.append(str(step[0]))
	_check("all %d steps of the story have their place" % steps.size(), steps.size() == 39 and steps.all(func(id: String) -> bool: return Map.SPOTS.has(id)) and Map.SPOTS.size() == 39)
	for state: Array in [["fresh", 0], ["one", 1], ["half", 8], ["full", 39]]:
		await _open(state[0])
		await _wait(0.9)
		var built: Array = _world().spots.keys()
		_check("%s: just what was won stands there" % state[0], built.size() == int(state[1]) and built.all(func(id: String) -> bool: return Rewards.has(id)), str(built.size()))
	for id: String in ["flower_garden", "jackfruit_tree", "lotus_pond", "swing", "palm_tree", "bamboo_bridge", "village_house"]:
		_check("%s can be put down" % id, (_page.get("_palette") as Array).has(id) and load("res://scripts/story/village_pieces.gd").call("is_open", id))
	# What is far or behind sleeps.
	_check("only what is near is alive", int(_world().call("awake")) < 30, str(_world().call("awake")))
	# An old save: every piece at its old place, and saved again as it was.
	var old := [["hut", 1150.0, 380.0], ["hero", 300.0, 500.0], ["duck", 300.0, 400.0], ["letter:02_ba", 700.0, 300.0], ["cow", 1400.0, 548.0]]
	await _open("half", true, {"pieces": old.duplicate(true)})
	await _wait(0.4)
	_check("an old save keeps its pieces and their places", str(_view().pieces) == str(old) and _view()._nodes[0].position.is_equal_approx(Vector3(6.6486, 0, -1.3481)), str(_view()._nodes[0].position))
	_check("the hero starts where the child has put it, and only once", _world().hero.position.distance_to(_view()._nodes[1].position) < 1.6 and not _view()._nodes[1].visible)
	_page.call("_save")
	_check("saved again as it was", str((SaveManager.get_setting("my_village", {}) as Dictionary)["pieces"]) == str(old))
	# Touch: a tap walks, a drag looks round, two fingers go nearer.
	var hero: Node3D = _world().hero
	hero.call("stand", Vector3(1.0, 0, 7.6))
	_view().call("_follow", 1.0, true)
	var goal := Vector3(-2.0, 0, 4.0)
	_event(_on_view(goal), true)
	_event(_on_view(goal), false)
	_check("a tap on the ground: the hero goes", hero.call("is_walking"))
	await _wait(3.4)
	_check("and comes there", hero.position.distance_to(goal) < 0.7, str(hero.position))
	var turn: float = _view().turn
	_event(Vector2(800, 400), true)
	_move(Vector2(900, 400), Vector2(100, 0))
	_move(Vector2(1000, 420), Vector2(100, 20))
	_event(Vector2(1000, 420), false)
	_check("a drag looks round and sends nobody anywhere", absf(_view().turn - turn) > 0.3 and not hero.call("is_walking"))
	_view().call("zoom", 0.2)
	_check("no nearer than this", is_equal_approx(_view().away, 5.6))
	_view().call("zoom", 9.0)
	_check("no further than that", is_equal_approx(_view().away, 17.0))
	await get_tree().process_frame
	await get_tree().process_frame
	var back := _page.find_child("ResetView", true, false) as Button
	_check("then a button puts the view back", back.visible)
	back.pressed.emit()
	await _wait(0.8)
	_check("and goes", not back.visible and is_equal_approx(_view().away, 9.6))
	# Two fingers.
	var wide: float = _view().away
	for one: Array in [[0, Vector2(700, 400)], [1, Vector2(900, 400)]]:
		var touch := InputEventScreenTouch.new()
		touch.index = one[0]
		touch.position = one[1]
		touch.pressed = true
		_view().call("_gui_input", touch)
	for far in [860.0, 1000.0, 1100.0]:
		var pull := InputEventScreenDrag.new()
		pull.index = 1
		pull.position = Vector2(far, 400)
		_view().call("_gui_input", pull)
	for index in 2:
		var lift := InputEventScreenTouch.new()
		lift.index = index
		_view().call("_gui_input", lift)
	_check("two fingers apart: nearer", _view().away < wide - 1.0)
	_view().call("reset_view")
	# Something new is visited once.
	await _open("one", false)
	await _wait(0.4)
	_check("something new: the camera goes there", _view().call("is_visiting"))
	_event(Vector2(800, 450), true)
	_event(Vector2(800, 450), false)
	await get_tree().process_frame
	_check("a tap ends the visit; Doel leads the way", not _view().call("is_visiting") and str(_world().hero.call("guiding")) == "m_bridge")
	_world().hero.call("go_to", Map.SPOTS["m_bridge"][0])
	await _wait(8.0)
	_check("there the way ends", str(_world().hero.call("guiding")) == "", str(_world().hero.position))
	var got: Array = Rewards.got().duplicate()
	await _reopen()
	await _wait(0.4)
	_check("only the first time, and nothing is given twice", not _view().call("is_visiting") and Rewards.got() == got)
	_check("no reward here: opening the village gives nothing", Rewards.got().size() == got.size())
	# The hour.
	for kind in ["night", "rain", "cloudy", "morning", "evening", "day"]:
		(_page.find_child("Time_" + kind, true, false) as Button).pressed.emit()
		await get_tree().process_frame
		_check("%s" % kind, str(_world().time_of_day) == kind and _world()._rain.emitting == (kind == "rain") and _world()._fireflies.visible == (kind in ["night", "evening"]) and not (_page.find_child("TimeChips", true, false) as Control).visible)
	# The ways out.
	var said := []
	_page.connect("closed", func() -> void: said.append("closed"))
	_page.call("_open_collection")
	await get_tree().process_frame
	await get_tree().process_frame
	_check("the collection covers the village: it is not drawn", not _view().visible)
	_page.get_node("Collection").queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("and comes back", _view().visible)
	(_page.find_child("Back", true, false) as Button).pressed.emit()
	_check("back", said == ["closed"])
	await get_tree().process_frame


## Turns the pages until the thing is there, and touches it.
func _tile(id: String) -> void:
	_page.set("_page", (_page.get("_palette") as Array).find(id) / 8)
	_page.call("_show_page")
	await get_tree().process_frame
	(_page.find_child("Tile_" + id, true, false) as Button).pressed.emit()
	await get_tree().process_frame


func _arranging() -> void:
	await _open("half", true, {"pieces": [["hut", 1150.0, 380.0], ["hero", 860.0, 450.0]]})
	(_page.find_child("Arrange", true, false) as Button).pressed.emit()
	await _wait(1.6)
	_check("arranging: the tray is there, the hero stands at its piece", (_page.find_child("Tray", true, false) as Control).visible and _view()._nodes[1].visible and not _world().hero.visible)
	await _shot("arrange_1")
	await _tile("mango_tree")
	var at := _on_view(Vector3(-2.0, 0, 0.5))
	_event(at, true)
	_event(at, false)
	await _wait(0.8)
	_check("a thing is put down where the finger was", _view().pieces.size() == 3 and str(_view().pieces[2][0]) == "mango_tree" and _view()._nodes[2].position.distance_to(Vector3(-2.0, 0, 0.5)) < 0.3, str(_view().pieces))
	await _tile("mango_tree")
	# Dragged.
	var from := _on_view(_view()._nodes[2].position + Vector3(0, 1.0, 0))
	var to := from + Vector2(-160, 60)
	_event(from, true)
	for k in 6:
		_move(from.lerp(to, float(k + 1) / 6.0), (to - from) / 6.0)
	_event(to, false)
	await _wait(0.6)
	_check("a dragged thing moves and is saved", float(_view().pieces[2][1]) < 580.0 and str((SaveManager.get_setting("my_village", {}) as Dictionary)["pieces"]) == str(_view().pieces), str(_view().pieces))
	await _shot("arrange_2")
	var moved: Array = _view().pieces.duplicate(true)
	await _reopen()
	await _wait(0.3)
	_check("after a reload it is still there", str(_view().pieces) == str(moved))
	_check("nobody walks through it", not _world().walk.call("is_free", _view()._nodes[2].position))
	(_page.find_child("Arrange", true, false) as Button).pressed.emit()
	await _wait(1.6)
	# Into the basket.
	from = _on_view(_view()._nodes[2].position + Vector3(0, 1.0, 0))
	to = _view().get_global_transform().affine_inverse() * (_page.find_child("Basket", true, false) as Control).get_global_rect().get_center()
	_event(from, true)
	for k in 10:
		_move(from.lerp(to, float(k + 1) / 10.0), (to - from) / 10.0)
	_event(to, false)
	await _wait(0.5)
	_check("into the basket: it is gone, also from the save", _view().pieces.size() == 2 and (SaveManager.get_setting("my_village", {}) as Dictionary)["pieces"].size() == 2)
	(_page.find_child("Done", true, false) as Button).pressed.emit()
	await _wait(0.3)
	_check("done: walking about again", not _view().arranging and _world().hero.visible and not _view()._nodes[1].visible and not (_page.find_child("Tray", true, false) as Control).visible)


func _pokes() -> void:
	await _open("full")
	await _wait(1.2)
	var world := _world()
	var before := {}
	for id: String in Map.SPOTS:
		var spot: Node3D = world.call("spot", id)
		spot.call("rest_deep", 0)
		for node in spot.get("fresh"):
			before[node] = [(node as Node3D).position, (node as Node3D).scale]
	world.set_process(false)
	for round_n in 2:
		for id: String in Map.SPOTS:
			world.call("poke", id)
		await _wait(1.3)
	await _wait(5.0)
	var bad := 0
	for node: Node3D in before:
		if node.position.distance_to(before[node][0]) > 0.25 or node.scale.distance_to(before[node][1]) > 0.03:
			bad += 1
			print("NOT ITSELF ", node, before[node], node.position)
	_check("every thing answers twice and is itself again (%d moving parts)" % before.size(), bad == 0, str(bad))
	# (The world does not send anything to sleep meanwhile.)
	var station: Node3D = world.call("spot", "m_station")
	station.call("rest_deep", 0)
	world.call("poke", "m_station")
	await _wait(1.0)
	var train := (station.get("_train") as Node3D).position.x
	await _wait(1.0)
	_check("the train is on its way when the station is touched", (station.get("_train") as Node3D).position.x > train + 0.1 or absf(train - 7.2) < 0.3, str(train))
	world.set_process(true)
	# People, animals, trees, water, Doel.
	for kind: Array in [["hen", "yard"], ["cow", "west"], ["goat", "pasture"], ["imam", "mosque"]]:
		var corner: Node3D = world.folk[kind[1]]
		corner.call("rest_deep", 0)
		for one: Dictionary in corner.life.list:
			if one["kind"] == kind[0]:
				world.call("answer", {"kind": "creature", "spot": corner, "one": one, "at": one["pos"]})
				_check("the %s answers" % kind[0], str(one["clip"]) in ["flap", "look", "jump", "salam"], str(one["clip"]))
				break
	var trees := (world.get("_trees") as Array).size()
	world.call("answer", {"kind": "tree", "id": "mango", "foot": Vector3(3.8, 0, 15.6), "at": Vector3(3.8, 3, 15.6)})
	world.call("answer", {"kind": "water", "at": Vector3(16, 0, -17)})
	await _wait(0.2)
	_check("a fruit falls from the mango tree (%d trees), a fish leaps" % trees, trees > 15 and get_tree().get_nodes_in_group("village_fish").size() == 1)
	await _wait(1.4)
	_check("the fish is gone again", get_tree().get_nodes_in_group("village_fish").is_empty())


## With a finger, as a child does it: what lies under it answers, and nothing else is taken for it.
func _fingers() -> void:
	await _open("full")
	await _wait(1.2)
	var world := _world()
	var hero: Node3D = world.hero
	var told: Array = []
	_view().tapped_area.connect(func(id: String) -> void: told.append(id))
	var kind := func(at: Vector2) -> String: return str((world.call("touched", at) as Dictionary).get("kind", ""))
	_check("a finger on Doel is on Doel", kind.call(_on_view(hero.doel.global_position + Vector3(0, 0.3, 0))) == "doel")
	_check("a finger on the hero is on the hero", kind.call(_on_view(hero.position + Vector3(0, 0.8, 0))) == "hero")
	_check("a finger on the grass is on the ground", kind.call(_on_view(hero.position + Vector3(2.6, 0, 1.2))) == "ground")
	_event(_on_view(hero.doel.global_position + Vector3(0, 0.3, 0)), true)
	_event(_on_view(hero.doel.global_position + Vector3(0, 0.3, 0)), false)
	await get_tree().process_frame
	_check("Doel dances, the hero does not walk off", float(hero.get("_dance")) > 1.5 and not hero.call("is_walking"))
	var own := 0
	var other: Array[String] = []
	for id: String in Map.SPOTS:
		if id == "m_lamps":
			continue
		hero.call("stand", (Map.SPOTS[id][0] as Vector3) + Vector3(0, 0, 3.4))
		_view().call("reset_view")
		await _wait(0.9)
		var at := _on_view((world.call("spot", id).call("centre") as Vector3) + Vector3(0, 1.3 if id != "m_festival" else 2.6, 0))
		if not Rect2(Vector2.ZERO, _view().size).grow(-20.0).has_point(at) or not world.call("spot", id).awake:
			continue
		var found := world.call("touched", at) as Dictionary
		var got := str(found.get("kind", ""))
		if got == "spot" and found["id"] == id:
			own += 1
		else:
			other.append("%s: %s %s" % [id, got, found.get("id", "")])
		_event(at, true)
		_event(at, false)
	_check("a finger on a thing of the story finds it (%d), or somebody who stands there" % own, own >= 20 and other.all(func(o: String) -> bool: return not o.ends_with("ground ") and not o.ends_with("water ")), str(other))
	_check("and it says what it is", told.size() >= own, "%d of %d" % [told.size(), own])
	# A tree lets something fall.
	var trees: Array = world.get("_trees")
	var tried := false
	for tree: Array in trees:
		if str(tree[1]) == "mango":
			hero.call("stand", (tree[0] as Vector3) + Vector3(0, 0, 5.0))
			await _wait(0.9)
			var got := world.call("touched", _on_view((tree[0] as Vector3) + Vector3(0, 3.2, 0))) as Dictionary
			if str(got.get("kind", "")) == "tree":
				tried = true
				break
	_check("a finger on a tree is on the tree", tried)


func _on_screen(node: Control) -> Rect2:
	var way := node.get_global_transform()
	return Rect2(way * Vector2.ZERO, node.size * way.get_scale())


func _fit() -> void:
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_set_box(box)
		await _open("half")
		await _wait(0.5)
		var full := Rect2(Vector2.ZERO, Vector2(box))
		var tag := "%dx%d" % [box.x, box.y]
		await _shot("fit_" + tag)
		var stage: Control = _view().stage
		_check("%s: the village fills the screen" % tag, _on_screen(stage).grow(1.0).encloses(full))
		var k: float = (_page.get("_root") as Control).scale.x
		var places: Array[Rect2] = []
		var free := true
		for part: String in ["Back", "Weather", "Ribbon", "Collection", "Arrange", "Map"]:
			var rect := _on_screen(_page.find_child(part, true, false))
			free = free and full.grow(1.0).encloses(rect)
			for other in places:
				free = free and not other.grow(-3.0).intersects(rect)
			places.append(rect)
		_check("%s: the few buttons are on the screen, at its edges, and apart" % tag, free and places[0].position.x < 40.0 * k and places[1].end.x > full.end.x - 40.0 * k and places[5].end.y > full.end.y - 40.0 * k)
		var covered := 0.0
		for rect in places:
			covered += rect.get_area()
		_check("%s: they cover less than a tenth of the picture" % tag, covered < full.get_area() * 0.10, "%.3f" % (covered / full.get_area()))
		var hero := _on_view(_world().hero.position + Vector3(0, 0.8, 0))
		_check("%s: the hero stands in the middle, free" % tag, absf(hero.x - full.end.x * 0.5) < full.end.x * 0.14 and hero.y > full.end.y * 0.4 and hero.y < full.end.y * 0.86, str(hero))
		(_page.find_child("Weather", true, false) as Button).pressed.emit()
		await _wait(0.5)
		_check("%s: the hours are on the screen" % tag, full.grow(1.0).encloses(_on_screen(_page.find_child("TimeChips", true, false))))
		_page.call("_set_arranging", true)
		await _wait(1.8)
		var tray := _on_screen(_page.find_child("Tray", true, false).get_child(0))
		var seen := true
		for corner: Vector3 in [Vector3(-12, 0, -6.5), Vector3(12, 0, -6.5), Vector3(-12, 0, 4.5), Vector3(12, 0, 4.5)]:
			var at := _on_view(corner)
			seen = seen and full.has_point(at) and at.y > 60.0 * k and at.y < full.end.y - 224.0 * k
		_check("%s: arranging, the whole meadow is free to put things on" % tag, seen, "%s %s %s" % [_on_view(Vector3(-12, 0, -6.5)), _on_view(Vector3(12, 0, 4.5)), tray])


func _times() -> void:
	await _open(_env("VIL_STATE", "full"))
	for one: Array in [["morning", Vector3(10.4, 0, 9.8), -0.3], ["evening", Vector3(27, 0, -24), -0.7], ["night", Vector3(12.8, 0, 7.4), -0.2], ["rain", Vector3(18, 0, -2), -0.7], ["cloudy", Vector3(-6, 0, 17), 0.3]]:
		_view().call("set_time", one[0])
		_stand(one[1], one[2])
		await _wait(1.0)
		await _shot("time_" + one[0])


# -- Films: only a finger on the screen, as a child has it -------------------------------

class Finger extends Control:
	var down := false
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 30.0 if down else 22.0, Color(1, 1, 1, 0.55 if down else 0.28))
		draw_arc(Vector2.ZERO, 30.0 if down else 22.0, 0, TAU, 32, Color(0.1, 0.3, 0.25, 0.7 if down else 0.3), 3.0, true)


var _finger: Finger


func _press(at: Vector2, down: bool) -> void:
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


func _touch(at: Vector2) -> void:
	await _slide(at, 0.4)
	_press(at, true)
	await _wait(0.12)
	_press(at, false)


func _button(button_name: String) -> void:
	await _touch(_on_screen(_page.find_child(button_name, true, false)).get_center())


func _at(place: Vector3) -> Vector2:
	return _view().get_global_transform() * _on_view(place)


func _in_sight(at: Vector2) -> bool:
	return Rect2(210, 190, 1080, 560).has_point(at)


## A finger across the screen until the view looks that way.
func _look_to(place: Vector3) -> void:
	var way: Vector3 = place - _world().hero.position
	var turn := clampf(atan2(-way.x, -way.z), -1.4, 1.4)
	var by: float = (_view().turn - turn) / 0.0034
	if absf(by) < 60.0:
		return
	by = clampf(by, -900.0, 900.0)
	await _slide(Vector2(800 - by * 0.5, 430), 0.3)
	_press(_finger.position, true)
	await _slide(Vector2(800 + by * 0.5, 430), 0.35 + absf(by) / 900.0)
	_press(_finger.position, false)
	await _wait(0.35)


## To a place, a tap at a time; stop: how near is near enough.
func _go(place: Vector3, stop: float = 2.0) -> void:
	var hero: Node3D = _world().hero
	for hop in 12:
		if hero.position.distance_to(place) < stop:
			return
		var way: PackedVector3Array = _world().walk.call("way", hero.position, place)
		if way.is_empty():
			print("CHECK FAIL: no way to ", place)
			return
		# Places every half metre along the way; the furthest one that can be seen, on open ground.
		var line: Array[Vector3] = []
		var last := hero.position
		for next in way:
			var steps := ceili(last.distance_to(next) * 2.0)
			for k in steps:
				line.append(last.lerp(next, float(k + 1) / float(steps)))
			last = next
		await _look_to(line[mini(line.size() - 1, 14)])
		var goal := Vector3.INF
		for k in range(mini(line.size() - 1, 30), 1, -1):
			var at := _at(line[k])
			if _in_sight(at) and int(_view().call("_hit", at)) < 0 and str((_world().call("touched", at) as Dictionary).get("kind", "")) == "ground":
				goal = line[k]
				break
		if goal == Vector3.INF:
			hero.call("go_to", line[mini(line.size() - 1, 8)])
			await _wait(0.8)
			continue
		await _touch(_at(goal))
		var waited := 0.0
		while hero.call("is_walking") and hero.position.distance_to(goal) > 2.2 and waited < 9.0:
			await get_tree().process_frame
			waited += get_process_delta_time()


## Touches one of the things that were won and looks on for a while.
func _play(id: String, high: float, seconds: float) -> void:
	await _look_to(Map.SPOTS[id][0])
	await _touch(_at((_world().call("spot", id).call("centre") as Vector3) + Vector3(0, high, 0)))
	await _wait(seconds)


func _film() -> void:
	var kind := _env("VIL_FILM", "walk")
	_finger = Finger.new()
	_finger.z_index = 100
	_finger.position = Vector2(1000, 620)
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_finger)
	_finger.top_level = true
	var hero: Node3D
	match kind:
		"walk":
			await _open("full")
			hero = _world().hero
			await _wait(1.8)
			await _go(Vector3(5.2, 0, 11.6))
			await _play("m_nest", 1.4, 2.6)
			await _go(Vector3(-2.4, 0, 6.4))
			await _look_to(Map.SPOTS["m_pond"][0])
			await _touch(_at(Vector3(-7.4, -0.2, 1.6)))
			await _wait(2.0)
			await _play("m_playground", 1.2, 2.4)
			await _go(Vector3(9.6, 0, -7.6))
			await _go(Vector3(14.2, 0, -12.4), 1.4)
			await _go(Vector3(19.6, 0, -19.4), 1.6)
			await _go(Vector3(28.4, 0, -13.6))
			await _play("m_shop", 1.3, 2.2)
			await _look_to(Map.SPOTS["m_ghat"][0])
			await _wait(0.5)
			await _go(Vector3(30.4, 0, -24.6))
			await _play("m_festival", 2.6, 4.0)
			await _go(Vector3(24.0, 0, -40.6), 1.6)
			await _play("m_station", 1.3, 12.0)
			await _go(Vector3(-5.0, 0, -37.6))
			await _look_to(Vector3(-10.4, 0, -44.0))
			await _wait(1.6)
		"new":
			# What the last mission brought: the camera goes there, Doel shows the way, the child follows.
			await _open(_env("VIL_STATE", "one"), false)
			hero = _world().hero
			await _wait(7.4)
			await _go(Vector3(13.8, 0, -12.0), 1.4)
			await _wait(1.0)
			await _go(Vector3(20.4, 0, -20.6), 1.6)
			await _wait(2.0)
		"arrange":
			await _open("half", true, {"pieces": [["hut", 1150.0, 380.0], ["hero", 860.0, 450.0]]})
			await _wait(1.2)
			await _button("Arrange")
			await _wait(1.8)
			for one: Array in [["Tile_mango_tree", Vector3(-4.6, 0, -1.6)], ["Tile_flower_garden", Vector3(1.6, 0, -2.4)], ["Tile_hen", Vector3(2.6, 0, 2.6)]]:
				await _button(one[0])
				await _wait(0.4)
				await _touch(_at(one[1]))
				await _wait(1.0)
			var from := _at(_view()._nodes[2].position + Vector3(0, 1.2, 0))
			await _slide(from, 0.5)
			_press(from, true)
			await _slide(_at(Vector3(-9.0, 1.2, -3.4)), 1.2)
			_press(_finger.position, false)
			await _wait(0.8)
			await _button("Done")
			await _wait(1.6)
			await _touch(_at(_view()._nodes[4].position + Vector3(0, 0.4, 0)))
			await _wait(2.8)
		"hours":
			await _open("full")
			hero = _world().hero
			hero.call("stand", Vector3(27.0, 0, -23.6))
			await _wait(1.2)
			for hour: String in ["evening", "night", "rain", "cloudy", "morning"]:
				await _button("Weather")
				await _wait(0.7)
				await _button("Time_" + hour)
				await _wait(1.0)
				await _go({"evening": Vector3(30.4, 0, -24.6), "night": Vector3(19.8, 0, -20.0), "rain": Vector3(14.0, 0, -11.6), "cloudy": Vector3(8.4, 0, -8.0), "morning": Vector3(3.0, 0, 3.0)}[hour], 1.6)
				await _wait(1.6)
	await _wait(1.5)
