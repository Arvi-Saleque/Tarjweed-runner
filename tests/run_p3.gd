extends Node
## Pictures, films and checks of the run with its five rides (P3 scene 07).
##   RUN_WANT=pages|film|road|bumps|moves|rules|cost   RUN_RIDES=runner,car@village_road,bike,boat@haor,plane,runner:sundarbans
##   RUN_LEVEL=low|medium|high  RUN_DIFF=easy|medium|hard  RUN_WEATHER=sun|rain|storm   (20:9: --resolution 1900x855, 4:3: 1400x1050)
##   RUN_DIR, RUN_TAG: where pictures go. film: RUN_ANSWERS=right,wrong,right plays the gates like that,
##   jumps the bumps and slides once between two gates; RUN_EVERY=0.4 also saves pictures.
##   godot --path . --resolution 1600x900 res://tests/run_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const STAGE_OF := {"village": 1, "ghat": 2, "tea": 3, "sundarbans": 4, "fair": 5, "beach": 6}

var _dir: String
var _passed: int = 0
var _failed: int = 0
var _asked: Dictionary = {}
var _results: Array = []


func _ready() -> void:
	_go.call_deferred()


func _go() -> void:
	# Stay over the scene changes.
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_dir = OS.get_environment("RUN_DIR")
	var level := OS.get_environment("RUN_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(root)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	SaveManager.set_setting("letters_tutorial_done", not OS.has_environment("RUN_FIRST"))
	SaveManager.set_setting("weather_choice", _env("RUN_WEATHER", "sun"))
	PlayDifficulty.set_id(_env("RUN_DIFF", "easy"))
	ListenManager.question_changed.connect(func(q: Dictionary) -> void: _asked = q)
	ListenManager.answer_result.connect(func(ok: bool, _a: int, _b: int) -> void: _results.append(ok))
	for ride: String in _env("RUN_RIDES", "runner,car,bike,boat,plane").split(","):
		for want: String in _env("RUN_WANT", "pages").split(","):
			await _start(ride)
			match want:
				"pages":
					await _pages(ride)
				"film":
					await _film(ride)
				"cost":
					await _cost(ride)
				"road":
					await _road(ride)
				"moves":
					await _moves(ride)
				"bumps":
					await _bumps(ride)
				"rules":
					await _rules(ride)
	print("run_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _env(key: String, other: String) -> String:
	var value := OS.get_environment(key)
	return value if not value.is_empty() else other


func _check(what: String, ok: bool, more: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _hud() -> Control:
	return get_tree().current_scene.get_node("ListenHUD/ListenHUDControl")


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("player")


## "car@village_road": that ride at that place; "runner:ghat": the runner in that stage's place.
func _start(ride: String) -> void:
	var mode := ride.get_slice("@", 0).get_slice(":", 0)
	AdventureMode.override_mode = mode
	AdventureMode.override_place = ride.get_slice("@", 1) if "@" in ride else ""
	GameManager.current_mode = "listen"
	if _env("RUN_CARGO", "") == "my_pot":
		SaveManager.set_setting("my_pot", {"tall": 0.4, "wide": 0.8, "neck": 0.7, "glaze": 0, "pattern": 2, "medals": [["16_taa@initial", 1], ["17_zaa@medial", 4]]})
	AdventureMode.override_cargo = _env("RUN_CARGO", "")
	AdventureMode.override_town = _env("RUN_TOWN", "")   # a quarter of the town of books
	GameManager.current_visual_theme = "nature"
	GameManager.current_listen_stage = int(STAGE_OF.get(ride.get_slice(":", 1) if ":" in ride else "village", 1))
	GameManager.current_listen_level = int(_env("RUN_STEP", "3"))
	SaveManager.set_setting("scene_place", "stage")
	_asked = {}
	_results = []
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await get_tree().scene_changed
	for k in 14:
		await _wait(0.1)
		for found in get_tree().current_scene.find_children("*", "Control", true, false):
			if is_instance_valid(found) and found.has_signal("finished"):
				found.emit_signal("finished")
				if is_instance_valid(found):
					found.queue_free()
	get_tree().paused = false


func _shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("RUN_TAG"), what.replace("@", "_").replace(":", "_")])


## Metres to the next gate (a large number when there is none).
func _to_gate() -> float:
	var best := 999.0
	for row in get_tree().get_nodes_in_group("listen_gate_rows"):
		var z := -(row as Node3D).global_position.z
		if z > 0.0:
			best = minf(best, z)
	return best


func _until_gate(metres: float) -> void:
	var clock := 0.0
	while (_to_gate() > metres or _asked.is_empty()) and clock < 30.0:
		await get_tree().process_frame
		clock += get_process_delta_time()


## Four pictures: the letter is called, half way, just before the gate, the answer.
func _pages(ride: String) -> void:
	for far: Array in [["1far", 30.0], ["2mid", 15.0], ["3near", 5.5]]:
		await _until_gate(far[1])
		await _shot(ride + "_" + far[0])
	ListenManager.request_lane(int(_asked.get("correct_lane", 1)))
	while _results.is_empty():
		await get_tree().process_frame
	await _wait(0.3)
	await _shot(ride + "_4right")
	await _until_gate(9.0)
	ListenManager.request_lane((int(_asked.get("correct_lane", 1)) + 1) % 3)
	while _results.size() < 2:
		await get_tree().process_frame
	await _wait(0.6)
	await _shot(ride + "_5wrong")


func _film(ride: String) -> void:
	var plan := _env("RUN_ANSWERS", "right,wrong,right").split(",")
	if OS.has_environment("RUN_EVERY"):
		_keep_shooting(ride)
	var slid := false
	for k in plan.size():
		while _results.size() == k:
			await get_tree().process_frame
			var player := _player()
			if player == null:
				return
			if not _asked.is_empty() and _to_gate() < 16.0:
				var right := int(_asked.get("correct_lane", 1))
				var lane := right
				if plan[k] == "wrong":
					for other in [(right + 1) % 3, (right + 2) % 3]:
						if not bool((_asked["letters"][other] as Dictionary).get("flower", false)):
							lane = other
				if int(player.get("current_lane")) != lane:
					ListenManager.request_lane(lane)
					await _wait(0.5)
			elif k == plan.size() - 1 and not slid and AdventureMode.get_mode() == "runner" and _to_gate() < 32.0 and _to_gate() > 20.0:
				slid = true
				player.call("_start_slide")
			else:
				for bump in get_tree().get_nodes_in_group("listen_bumps"):
					var at := (bump as Node3D).global_position
					if at.z < -2.0 and at.z > -4.4 and absf(at.x - player.global_position.x) < 1.0:
						if AdventureMode.can_jump():
							player.call("listen_jump")
						else:
							ListenManager.request_lane((int(player.get("current_lane")) + 1) % 3)
						await _wait(0.9)
	await _wait(2.2)
	_filming = false


var _filming: bool = true

func _keep_shooting(ride: String) -> void:
	_filming = true
	var n := 0
	while _filming and is_inside_tree():
		await _shot("%s_%03d" % [ride, n])
		n += 1
		await _wait(float(OS.get_environment("RUN_EVERY")))


func _cost(ride: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _until_gate(26.0)
	var info := func(what: RenderingServer.RenderingInfo) -> int: return RenderingServer.get_rendering_info(what)
	var times: Array[float] = []
	var draws := 0
	var tris := 0
	var last := Time.get_ticks_usec()
	var until := last + 8000000
	while last < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draws = maxi(draws, info.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		tris = maxi(tris, info.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	times.sort()
	print("COST %-22s draws max %3d tris max %6d median %.2f p95 %.2f p99 %.2f ms textures %3.0f MB" % [ride, draws, tris, times[times.size() / 2], times[int(times.size() * 0.95)], times[int(times.size() * 0.99)],
		info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


## One picture a second along the road, nothing answered: what stands beside it.
func _road(ride: String) -> void:
	for k in int(_env("RUN_SHOTS", "12")):
		if OS.has_environment("RUN_FIRST") and not _asked.is_empty() and int(_player().get("current_lane")) == int(_asked["correct_lane"]):
			ListenManager.request_lane((int(_asked["correct_lane"]) + 1) % 3)   # so that the first run's hand shows
		await _shot("%s_r%02d" % [ride, k])
		await _wait(float(_env("RUN_EVERY", "1.0")))


## A jump and a slide in the middle lane while the letters hang there: the hero's head never comes
## before a letter, and a slide is low. RUN_EVERY saves pictures that often.
func _moves(ride: String) -> void:
	await _until_gate(34.0)
	ListenManager.request_lane(1)
	await _wait(0.5)
	var player := _player()
	var skeleton := player.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var head := skeleton.find_bone("Head")
	var every := float(_env("RUN_EVERY", "0"))
	for move: String in ["jump", "slide"]:
		var stood := (skeleton.global_transform * skeleton.get_bone_global_pose(head)).origin.y - player.global_position.y
		player.call("_jump" if move == "jump" else "_start_slide")
		var clock := 0.0
		var clear := true
		var low := 9.0
		var high := 0.0
		var next := 0.0
		var n := 0
		while clock < 1.0:
			await get_tree().process_frame
			clock += get_process_delta_time()
			var at := (skeleton.global_transform * skeleton.get_bone_global_pose(head)).origin
			high = maxf(high, player.global_position.y)
			low = minf(low, at.y - player.global_position.y)
			# (The crown of the hood is about 0.35 m over the joint.)
			var crown := get_viewport().get_camera_3d().unproject_position(at + Vector3(0.0, 0.35, 0.0))
			for card: Control in _hud().get("_cards"):
				if card.is_visible_in_tree():
					var way := card.get_global_transform_with_canvas()
					clear = clear and not Rect2(way * Vector2.ZERO, card.size * way.get_scale()).grow(-6.0).has_point(crown)
			if every > 0.0 and clock >= next:
				next += every
				await _shot("%s_%s_%02d" % [ride, move, n])
				n += 1
		print("MOVE %s: up %.2f m, head %.2f -> %.2f m over the feet" % [move, high, stood, low])
		_check("%s: the head stays clear of the letters in a %s" % [ride, move], clear)
		if move == "slide":
			_check("%s: a slide lies low" % ride, low < stood * 0.62, "%.2f of %.2f" % [low, stood])


## The soft bumps side by side on the road, then jumped over or run into.
func _bumps(ride: String) -> void:
	var Bump: Script = load("res://scripts/world/path_bump.gd")
	var kinds: Array = Bump.WATER_KINDS if AdventureMode.get_mode() == "boat" else ["hay", "pots", "basket", "branch", "puddle"]
	for k in kinds.size():
		var bump := Node3D.new()
		bump.set_script(Bump)
		bump.set("kind", kinds[k])
		get_tree().get_first_node_in_group("world_generator").get("_chunk_container").add_child(bump)
		bump.global_position = Vector3([-2.0, 0.0, 2.0][k % 3], 0.0, -9.0 - 5.0 * float(k / 3))
	await _wait(0.45)
	await _shot(ride + "_bumps")


func _letters_on_screen() -> Array:
	var out := []
	for card: Control in _hud().get("_cards"):
		if card.visible and (_hud().get("_cards_row") as Control).modulate.a > 0.5:
			var wide := card.size.x * card.scale.x
			out.append(Rect2(card.position + card.size * 0.5 - Vector2.ONE * wide * 0.47, Vector2.ONE * wide * 0.94))
	return out


## The letters are large, apart and on the screen all the way; none is marked before the answer;
## a touch on a letter goes to its lane; a right answer brings one star, a wrong one takes nothing.
func _rules(ride: String) -> void:
	var hud := _hud()
	var screen := Rect2(Vector2.ZERO, hud.size)
	var pill := (hud.get("_speaker_btn") as Control).get_global_rect()
	await _until_gate(32.0)
	await _wait(0.4)
	var small := 9999.0
	var apart := true
	var inside := true
	var same := true
	var looks := 0
	while _to_gate() > 2.0 and _results.is_empty() and looks < 900:
		await get_tree().process_frame
		var rects := _letters_on_screen()
		if rects.size() < 2:
			continue
		looks += 1
		for i in rects.size():
			small = minf(small, rects[i].size.x)
			inside = inside and (_to_gate() < 5.0 or screen.encloses(rects[i])) and not pill.grow(-4.0).intersects(rects[i])
			for j in range(i + 1, rects.size()):
				apart = apart and (rects[i] as Rect2).get_center().distance_to((rects[j] as Rect2).get_center()) > (rects[i].size.x + rects[j].size.x) * 0.5 * 0.96
		var lane := int(_player().get("current_lane"))
		for k in 3:
			var card: Control = (hud.get("_cards") as Array)[k]
			# Only the lane the child is in is a little larger, whichever letter is right.
			same = same and card.modulate == Color.WHITE and is_equal_approx(float(card.get_meta("swell", 1.0)), 1.07 if k == lane else 1.0)
	_check("%s: the letters are seen on the way (%d looks)" % [ride, looks], looks > 60)
	_check("%s: no letter is smaller than 100 of 900 (%.0f)" % [ride, small], small >= 100.0)
	_check("%s: no letter lies over another" % ride, apart)
	_check("%s: every letter is on the screen and clear of the pill" % ride, inside)
	_check("%s: nothing marks the right letter before the answer" % ride, same)
	while _results.is_empty():
		await get_tree().process_frame
	var had := int(_run_hud().get("_stars"))
	await _until_gate(26.0)
	await _wait(1.0)
	var stars := int(_run_hud().get("_stars"))
	_check("%s: stars are the right answers (%d)" % [ride, stars], stars == (1 if _results[0] else 0) and had <= stars)
	var right := int(_asked.get("correct_lane", 1))
	(((hud.get("_cards") as Array)[right]) as Button).pressed.emit()
	await _wait(0.6)
	_check("%s: a touch on a letter goes to its lane" % ride, int(_player().get("current_lane")) == right)
	var before := _results.size()
	while _results.size() == before:
		await get_tree().process_frame
	await _wait(1.6)
	_check("%s: a right answer brings one star" % ride, bool(_results[-1]) and int(_run_hud().get("_stars")) == stars + 1)
	await _until_gate(24.0)
	var wrong := (int(_asked.get("correct_lane", 1)) + 1) % 3
	if bool((_asked["letters"][wrong] as Dictionary).get("flower", false)):
		wrong = (wrong + 1) % 3
	ListenManager.request_lane(wrong)
	before = _results.size()
	while _results.size() == before:
		await get_tree().process_frame
	await _wait(0.5)
	_check("%s: after a miss the right letter is told and nothing is taken" % ride, not bool(_results[-1]) and float((hud.get("_hint_panel") as Control).modulate.a) > 0.5 and int(_run_hud().get("_stars")) == stars + 1 and GameManager.is_playing())


func _run_hud() -> Node:
	return get_tree().get_first_node_in_group("run_hud")
