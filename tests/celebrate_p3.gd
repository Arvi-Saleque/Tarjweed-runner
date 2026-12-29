extends Node
## Pictures, films and checks of a mission's end (P3 scene 09).
##   PARTY_DIR=<folder> PARTY_WANT=places PARTY_ONLY=m_bridge,m_pond PARTY_LEVEL=low|medium|high PARTY_BOX=2400x1080
##   places: every new thing in the village, while it is built (1) and in the finished picture (2)
##   states: the six ways a mission can end; fit: on 16:9, 20:9 and 4:3; rules: what is given, what is shown, a tap skips;
##   rewards: every prize has a picture and a name that fits, every new thing its place and its words; cost: draw calls and time
##   film: PARTY_STATE=unlock PARTY_MISSION=w1_m01 with the game's own sound (--write-movie)
##   godot --path . --resolution 1600x900 res://tests/celebrate_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const Page = preload("res://scripts/learning/premium/celebration_page.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Place = preload("res://scripts/learning/premium/celebration_place.gd")

## The six ends: what was before (best stars, 0 never) and the stars now.
const ENDS := {"first": ["w2_m01", 0, 2], "unlock": ["w1_m01", 0, 3], "again": ["w1_m06", 3, 2], "better": ["w1_m06", 2, 3], "retry": ["w1_m03", 0, 1], "all": ["w1_m07", 3, 3]}

var _dir: String
var _screen: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_dir = OS.get_environment("PARTY_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("PARTY_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("PARTY_HERO", "bd_salwar"), 0, "আয়েশা")
	for want in OS.get_environment("PARTY_WANT").split(","):
		match want:
			"places":
				await _places()
			"states":
				await _states()
			"rules":
				await _rules()
			"rewards":
				_rewards()
			"fit":
				await _fit()
			"cost":
				await _cost()
			"film":
				await _film()
	if is_instance_valid(_screen):
		_screen.free()
		await _wait(0.3)
	print("celebrate_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("PARTY_TAG"), shot_name])


func _only() -> Array:
	var only := OS.get_environment("PARTY_ONLY")
	return Array(only.split(",")) if not only.is_empty() else Place.SCENES.keys()


func _places() -> void:
	for id: String in _only():
		var stage := Stage3DScript.new()
		stage.size = Vector2(1600, 900)
		add_child(stage)
		var place: Node3D = Place.build(stage, id)
		place.call("wake")
		place.call("_glide", 0.0)
		await _wait(1.6)
		if OS.get_environment("PARTY_CLOSE") != "0":
			await _shot("%s_1" % (id if id else "none"))
		place.call("_glide", 1.0)
		await _wait(0.3)
		await _shot("%s_2" % (id if id else "none"))
		print("PLACE %-16s draws %d tris %d" % [id, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		stage.free()


## A mission's end as the game itself opens it. before: the best stars so far (0: never played);
## all missions before it are passed, as in a real save.
func _end(id: String, before: int, stars: int) -> void:
	if is_instance_valid(_screen):
		_screen.free()
		await get_tree().process_frame
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	var world := Curriculum.world_of(Curriculum.mission(id))
	for name: String in Curriculum.MISSION_WORLDS:
		var done := false
		for one: Dictionary in Curriculum.missions_of(name):
			if str(one["id"]) == id:
				done = true
				break
			Journey.complete(one, 3)
		if done or name == world:
			break
	if before > 0:
		Journey.complete(Curriculum.mission(id), before)
	Rewards.mark_seen()
	_show(Curriculum.mission(id), stars)


func _show(mission: Dictionary, stars: int) -> void:
	if is_instance_valid(_screen):
		_screen.free()
	MissionSession.clear()
	MissionSession.start(mission, [] as Array[String])
	MissionSession.step = "celebrate"
	MissionSession.results = {"check": {"rounds": 10, "mistakes": {3: 0, 2: 3, 1: 6}[stars]}}
	_screen = MissionScreen.new()
	_screen.set("mission", mission)
	(_frame if _frame else get_tree().root).add_child(_screen)


func _page() -> Control:
	return _screen.find_child("Celebration", true, false) as Control


func _set_box(box: Vector2i) -> void:
	if _frame == null:
		_frame = SubViewport.new()
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	_frame.size = box


func _states() -> void:
	if OS.has_environment("PARTY_BOX"):
		_set_box(Vector2i(int(OS.get_environment("PARTY_BOX").get_slice("x", 0)), int(OS.get_environment("PARTY_BOX").get_slice("x", 1))))
	for state: String in (OS.get_environment("PARTY_STATES").split(",") if OS.has_environment("PARTY_STATES") else ENDS.keys()):
		await _end(ENDS[state][0], ENDS[state][1], ENDS[state][2])
		if state == "unlock":
			await _wait(2.4)
			await _shot(state + "_0built")
		while not bool(_page().get("over")):
			await get_tree().process_frame
		await _wait(0.9)
		await _shot(state)


func _on_screen(node: Control) -> Rect2:
	var way := node.get_global_transform()
	return Rect2(way * Vector2.ZERO, node.size * way.get_scale())


## Everything on the screen, nothing over anything, the hero and the new thing free.
func _fit() -> void:
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_set_box(box)
		var full := Rect2(Vector2.ZERO, Vector2(box))
		for state: String in ENDS:
			var tag := "%s %dx%d" % [state, box.x, box.y]
			await _end(ENDS[state][0], ENDS[state][1], ENDS[state][2])
			await _wait(0.2)
			_page().call("skip")
			await _wait(0.9)
			var page := _page()
			var places: Array[Rect2] = []
			var ribbon := -1
			for part: String in ["Panel", "Next", "Map", "Village", "Back", "Close", "Steps", "Ribbon"]:
				var node := _screen.find_child(part, true, false) as Control
				if part == "Ribbon":
					ribbon = places.size()
				if node:
					node.scale = Vector2.ONE
					places.append(_on_screen(node))
			var whole := true
			var apart := true
			for i in places.size():
				whole = whole and full.grow(1.0).encloses(places[i])
				for j in i:
					if places[i].grow(-4.0).intersects(places[j].grow(-4.0)) and i != ribbon:
						apart = false
						print("OVER ", tag, " ", i, " ", j)
			_check("%s: all of it is on the screen" % tag, whole)
			_check("%s: nothing lies over anything" % tag, apart)
			var line := page.find_child("Headline", true, false) as Label
			_check("%s: the headline fits its panel" % tag, line.get_minimum_size().x <= line.size.x + 1.0)
			var stage: Control = _screen.get("_classroom")
			var k: float = (_screen.get("_root") as Control).scale.x
			var head: Vector2 = stage.call("project", Place.HERO_AT + Vector3(0, 1.75, 0))
			var feet: Vector2 = stage.call("project", Place.HERO_AT)
			_check("%s: the hero stands free and large at the left" % tag, head.x > 60.0 * k and head.x + 80.0 * k < places[0].position.x and head.y > 120.0 * k and feet.y < full.end.y and feet.y - head.y > 250.0 * k)
			var bird: Vector2 = stage.call("project", Place.DOEL_AT)
			_check("%s: Doel is on the screen" % tag, bird.x > 30.0 * k)
			var words := _screen.get("_doel").get("_bubble") as Control
			_check("%s: Doel's words cover neither the hero nor the panel" % tag, not words.visible or full.encloses(_on_screen(words)) and not _on_screen(words).intersects(places[0]) and not _on_screen(words).has_point(head))


func _rules() -> void:
	# The bridge: it was not there, it is built, people cross it, the stars come one by one.
	await _end("w1_m01", 0, 3)
	var page := _page()
	var place: Node3D = page.get("place")
	_check("the first mission brings the bridge", str(page.get("state")) == "unlock" and str(page.get("focus")) == "m_bridge" and str(place.get("what")) == "m_bridge")
	_check("before that there is no bridge and nobody on it", not (place.get("fresh") as Array)[0].visible and float((place.get("_comers") as Array)[0]["grown"]) < 0.01)
	_check("the mission was saved before the show", Journey.is_done("w1_m01") and Rewards.has("m_bridge") and Rewards.has("c_w1_m01") and Rewards.has("flower_garden"))
	_check("the buttons wait: a tap hurries on", (page.get("next_button") as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE and page.mouse_filter == Control.MOUSE_FILTER_STOP)
	await _wait(2.6)
	_check("then it stands", (place.get("fresh") as Array)[0].visible and (place.get("fresh") as Array)[0].scale.is_equal_approx((place.get("_sizes") as Array)[0]))
	var stars := func() -> int: return range(3).filter(func(i: int) -> bool: return (page.get_node("Panel/Stars/Star%d" % i) as Control).visible).size()
	_check("no star yet", stars.call() == 0)
	var clock := 0.0
	var steps := {}
	while not bool(page.get("over")) and clock < 14.0:
		await _wait(0.1)
		clock += 0.1
		steps[stars.call()] = true
	_check("three stars, one after the other", steps.has(1) and steps.has(2) and steps.has(3))
	_check("the whole show takes less than twelve seconds", clock + 2.6 < 12.0)
	_check("both prizes were shown", (page.get("prizes") as Array) == ["flower_garden", "c_w1_m01"] and int(page.get("_at")) == 1)
	_check("the buttons are free", (page.get("next_button") as Control).mouse_filter == Control.MOUSE_FILTER_STOP and page.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	var walker: Dictionary = (place.get("_comers") as Array)[0]
	var from: Vector3 = walker["pos"]
	var high := 0.0
	for k in 30:
		await _wait(0.1)
		high = maxf(high, (walker["pos"] as Vector3).y)
	_check("people cross the bridge, over the water", from.distance_to(walker["pos"]) > 0.5 and high > 0.3)
	(page.find_child("Medal", true, false) as Button).pressed.emit()
	_check("a touched medal shows the next prize", int(page.get("_at")) == 0)
	# A tap skips.
	await _end("w1_m01", 0, 2)
	await _wait(0.3)
	page = _page()
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = Vector2(800, 500)
	page.call("_gui_input", tap)
	await get_tree().process_frame
	_check("a tap skips to the end: bridge, two stars, prize, buttons", bool(page.get("over")) and (page.get("place").get("fresh") as Array)[0].visible and page.get_node("Panel/Stars/Star1").visible and not page.get_node("Panel/Stars/Star2").visible and int(page.get("_at")) >= 0 and (page.get("next_button") as Control).mouse_filter == Control.MOUSE_FILTER_STOP)
	_check("and the picture is the hero's", page.get("place").get("stage").camera.position.is_equal_approx(Place.VIEW[0]))
	# Once more: nothing is given twice.
	var had: Array = Rewards.got().duplicate()
	_show(Curriculum.mission("w1_m01"), 2)
	await _wait(0.2)
	_check("played again: no prize twice, none called new", Rewards.got() == had and (_screen.call("get_new_rewards") as Array).is_empty())
	page = _page()
	_check("played again: its bridge still stands, no building show", str(page.get("state")) == "again" and str(page.get("place").get("what")) == "m_bridge" and (page.get("place").get("fresh") as Array)[0].visible)
	_check("played again: no village button without news", _screen.find_child("Village", true, false) == null)
	await _end("w1_m06", 2, 3)
	page = _page()
	_check("more stars than before: only the new one flies", str(page.get("state")) == "better" and page.get_node("Panel/Stars/Star1").visible and not page.get_node("Panel/Stars/Star2").visible and Journey.stars("w1_m06") == 3)
	await _end("w1_m07", 3, 2)
	_check("fewer stars than before: the best stays saved", str(_page().get("state")) == "again" and Journey.stars("w1_m07") == 3)
	await _end("w1_m03", 0, 1)
	page = _page()
	_check("not passed: again the same letters, nothing given, nothing taken", str(page.get("state")) == "retry" and not Rewards.has("c_w1_m03") and Rewards.has("m_nest") and (page.get("next_button").get("word") as Label).text == "আবার খেলি" and (page.get("prizes") as Array).is_empty())
	_check("not passed: Doel says so kindly", str(_screen.get("_doel").get("last_line")) == "practice_again")
	await _end("w1_m01", 0, 1)
	_check("not passed the first time: the canal without a bridge", str(_page().get("place").get("what")) == "" and (_page().get("place").get("fresh") as Array).is_empty())
	# The last mission of World 1 brings a lot at once.
	await _end("w1_m17", 0, 3)
	page = _page()
	_check("a whole World: the festival, and every other prize in the medal", str(page.get("focus")) == "m_festival" and (page.get("prizes") as Array).size() == (_screen.call("get_new_rewards") as Array).size() - 1 and (page.get("prizes") as Array).has("bamboo_bridge"))
	# Ways on.
	for way: Array in [["Next", "next_requested"], ["Village", "village_requested"], ["Map", "closed"]]:
		await _end("w1_m01", 0, 3)
		_page().call("skip")
		var said := []
		_screen.connect(way[1], func() -> void: said.append(1))
		(_screen.find_child(way[0], true, false) as Button).pressed.emit()
		await get_tree().process_frame
		_check("%s leads where it led" % way[0], said.size() == 1)
	for row: Array in [[false, false, 0, 1, [], "retry"], [true, false, 0, 2, ["c_w2_m01"], "first"], [true, false, 1, 2, ["m_bridge"], "unlock"], [true, true, 2, 3, [], "better"], [true, true, 3, 3, [], "all"], [true, true, 3, 2, [], "again"], [true, true, 2, 2, ["star_02_ba"], "again"]]:
		_check("state %s" % row[5], Page.state_of(row[0], row[1], row[2], row[3], row[4]) == row[5])


## Everything that can be won has a picture, a name that fits, a place and its words.
func _rewards() -> void:
	for id: String in Rewards.DEFS:
		var kind := Rewards.kind_of(id)
		if kind in ["collect", "cosmetic"]:
			_check("%s has its picture (%s)" % [id, Rewards.look_of(id)], CollectibleArt.has(Rewards.look_of(id)))
		else:
			_check("%s has its place" % id, Place.SCENES.has(id))
			var text := str(Page.NEWS.get(id, ""))
			_check("%s has its words, short enough to read" % id, not text.is_empty() and Kit.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x * 0.80 <= Page.WIDE - 44.0)
			if kind == "village":
				_check("%s has its picture" % id, CollectibleArt.has(id))
		_check("%s: its name fits the plate" % id, Kit.font().get_string_size(Rewards.name_of(id), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x <= 380.0)
	for id: String in Place.SCENES:
		_check("%s is something that can be won" % id, id.is_empty() or Rewards.DEFS.has(id))
	for name: String in Curriculum.MISSION_WORLDS:
		for step: Array in VillageStory.story_of(name):
			_check("%s: a step of the village story" % step[0], Place.SCENES.has(str(step[0])))


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for id: String in ["w1_m01", "w1_m09", "w1_m16", "w1_m17"]:
		var start := Time.get_ticks_usec()
		await _end(id, 0, 3)
		await RenderingServer.frame_post_draw
		var opening := (Time.get_ticks_usec() - start) / 1000.0
		var times: Array[float] = []
		var draws := 0
		var tris := 0
		var last := Time.get_ticks_usec()
		var until := last + 7000000
		while last < until:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		times.sort()
		print("COST %-7s draws max %3d tris max %6d median %.2f p95 %.2f p99 %.2f ms textures %3.0f MB open %4.0f ms" % [id, draws, tris, times[times.size() / 2], times[int(times.size() * 0.95)], times[int(times.size() * 0.99)], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, opening])


func _film() -> void:
	var state := _env("PARTY_STATE", "unlock")
	var end: Array = ENDS[state].duplicate()
	end[0] = _env("PARTY_MISSION", end[0])
	await _end(end[0], end[1], end[2])
	while not bool(_page().get("over")):
		await get_tree().process_frame
	await _wait(float(_env("PARTY_AFTER", "4.0")))
