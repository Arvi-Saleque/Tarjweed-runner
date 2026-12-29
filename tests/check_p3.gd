extends Node
## Pictures, films and checks of the learning check, the look back at what was mixed up, and the
## celebration (P3 scene 08).
##   CHECK_DIR=<folder> CHECK_WANT=pages CHECK_ONLY=w1_m06,w6_m03 CHECK_LEVEL=low|medium|high CHECK_BOX=2400x1080
##   pages: a question to hear, one to look for, a right and a wrong answer, the look back, the celebration
##   fit: every kind of item on 16:9, 20:9 and 4:3; rules: what counts, what never happens; cost: draw calls and time
##   film: CHECK_PLAN=right,wrong,right plays the check with a finger and goes on to the celebration
##   godot --path . --resolution 1600x900 res://tests/check_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

## One mission of every kind of item.
const KINDS := {"w1_m06": "letters", "w2_m04": "joined", "w3_m02": "openings", "w4_m03": "harakat", "w5_m03": "tanween", "w6_m03": "words", "w7_m03": "standing"}

var _dir: String
var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_dir = OS.get_environment("CHECK_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("CHECK_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("CHECK_HERO", "bd_salwar"), 0, "আয়েশা")
	MaktabStage.ways_in = false
	if OS.has_environment("CHECK_BOX"):
		_set_box(Vector2i(int(OS.get_environment("CHECK_BOX").get_slice("x", 0)), int(OS.get_environment("CHECK_BOX").get_slice("x", 1))))
	for want in OS.get_environment("CHECK_WANT").split(","):
		match want:
			"pages":
				await _pages()
			"fit":
				await _fit()
			"rules":
				await _rules()
			"film":
				await _film()
			"cost":
				await _cost()
	if is_instance_valid(_page):
		_page.free()
	print("check_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _set_box(box: Vector2i) -> void:
	if _frame == null:
		_frame = SubViewport.new()
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	_frame.size = box


func _only() -> Array:
	var only := OS.get_environment("CHECK_ONLY")
	return Array(only.split(",")) if not only.is_empty() else KINDS.keys()


func _open(id: String, step: String = "check", results: Dictionary = {}) -> void:
	if is_instance_valid(_page):
		_page.free()
	MissionSession.clear()
	Tutorial.mark("mission")
	Tutorial.mark("game_learning_check")
	MissionSession.start(Curriculum.mission(id), [] as Array[String])
	MissionSession.step = step
	MissionSession.results = results
	_page = MissionScreen.new()
	_page.set("mission", Curriculum.mission(id))
	(_frame if _frame else get_tree().root).add_child(_page)
	await _wait(0.4)


func _begin(id: String) -> Control:
	await _open(id)
	(_page.find_child("Go", true, false) as Button).pressed.emit()
	await _wait(1.0)
	return _page.get("_activity")


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("CHECK_TAG"), shot_name])


## The letter can be answered now.
func _until_heard(game: Control) -> void:
	while is_instance_valid(game) and (bool(game.get("_round_locked")) or bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) - float(game.get("_sound_at")) < 0.5 or (game.get("_items") as Array).is_empty()):
		await get_tree().process_frame


func _pick(game: Control, right: bool) -> int:
	var ids: Array = game.get("_item_ids")
	for i in ids.size():
		if (str(ids[i]) == str(game.get("_current")["correct"])) == right:
			return i
	return -1


func _touch(game: Control, right: bool) -> void:
	((game.get("_items") as Array)[_pick(game, right)] as Button).pressed.emit()


# =============================================================================
# Pictures
# =============================================================================

func _pages() -> void:
	for id: String in _only():
		var name_of := "%s_%s" % [id, KINDS.get(id, "")]
		var game := await _begin(id)
		await _until_heard(game)
		await _shot(name_of + "_1hear")
		_touch(game, false)
		await _wait(0.45)
		await _shot(name_of + "_2wrong")
		await _wait(2.2)
		_touch(game, true)
		await _wait(0.5)
		await _shot(name_of + "_3right")
		await _wait(1.6)
		await _until_heard(game)
		await _shot(name_of + "_4look")
		await _open(id, "celebrate", {"check": {"rounds": 5, "mistakes": int(_env("CHECK_MISSES", "1")), "mixed": _mix(id, int(_env("CHECK_PAIRS", "1")))}})
		await _wait(2.6)
		await _shot(name_of + "_5review")
		(_page.find_child("Go", true, false) as Button).pressed.emit()
		await _wait(3.4)
		await _shot(name_of + "_6party")


## Pairs a child could really mix up: a letter of the mission and what looks or sounds like it.
func _mix(id: String, count: int) -> Array:
	var out := []
	for item in Curriculum.mission_letters(Curriculum.mission(id)):
		for other in Mastery.confusable(item):
			if out.size() < count and not out.has([other, item]) and not ListenManager.get_letter(other).is_empty():
				out.append([item, other])
				break
	return out


# =============================================================================
# Checks
# =============================================================================

func _on_screen(node: Control) -> Rect2:
	var way := node.get_global_transform()
	return Rect2(way * Vector2.ZERO, node.size * way.get_scale())


## The ink of a letter inside its card, in the card's own coordinates.
func _inside(label: Label, box: Vector2, edge: float) -> bool:
	return Rect2(Vector2.ZERO, box).grow(-edge).encloses(label.get_meta("ink"))


func _fit() -> void:
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_set_box(box)
		var full := Rect2(Vector2.ZERO, Vector2(box))
		for id: String in _only():
			var tag := "%s %dx%d" % [KINDS.get(id, id), box.x, box.y]
			var game := await _begin(id)
			for looks in [false, true]:
				if looks:
					await _until_heard(game)
					_touch(game, true)
					await _wait(2.3)
				var k: float = (game.get("_root") as Control).scale.x
				var places: Array[Rect2] = []
				for part: String in ["Back", "Close", "Again", "Steps"]:
					places.append(_on_screen(game.find_child(part, true, false)))
				if looks:
					places.append(_on_screen(game.get("_target_card")))
					_check("%s: the shape to look for is whole on its card" % tag, _inside(game.get("_target_label"), (game.get("_target_card") as Control).size, 10.0))
				_check("%s: the model stands there only when it is a question for the eyes" % tag, (game.get("_target_card") as Control).visible == looks and str(game.get("_kind_now")) == ("look" if looks else "listen"))
				var whole := true
				var apart := true
				var large := true
				for item: Button in game.get("_items"):
					item.scale = Vector2.ONE
					var at := _on_screen(item)
					large = large and minf(item.size.x, item.size.y) >= (170.0 if not looks else 150.0)
					whole = whole and full.encloses(at) and _inside(item.get_node("Letter"), item.size, 9.0)
					for other in places:
						apart = apart and not other.grow(-3.0 * k).intersects(at)
					places.append(at)
				_check("%s %s: the cards are large" % [tag, "look" if looks else "hear"], large)
				_check("%s %s: every letter with its marks lies whole on its card" % [tag, "look" if looks else "hear"], whole)
				_check("%s %s: nothing lies over anything" % [tag, "look" if looks else "hear"], apart)
				var doel := game.get("_doel") as Control
				doel.call("say", "try_again_2")
				await _wait(0.2)
				var words := _on_screen(doel.get("_bubble") as Control)
				var clear := full.encloses(words)
				for other in places:
					clear = clear and not other.grow(-4.0 * k).intersects(words)
				_check("%s: Doel's words cover nothing" % tag, clear)
			await _open(id, "celebrate", {"check": {"rounds": 5, "mistakes": 1, "mixed": _mix(id, 1)}})
			var review := _page.find_child("Review", true, false) as Control
			var spots: Array[Rect2] = [_on_screen(review.get("go_button")), _on_screen(review.get("again_button")), _on_screen(review.get_node("PairLine")), _on_screen(_page.find_child("Steps", true, false))]
			var apart := true
			for card: Control in review.get("cards"):
				card.scale = Vector2.ONE
				var at := _on_screen(card)
				for other in spots:
					apart = apart and not other.grow(-3.0).intersects(at)
				apart = apart and full.encloses(at) and card.size.x >= 280.0
				spots.append(at)
			_check("%s: the look back is large and nothing lies over anything" % tag, apart and spots.size() == 6)


func _rules() -> void:
	var id := "w1_m06"
	# A miss, a second miss, the right one: gentle, no help, no answer shown, one mistake.
	var game := await _begin(id)
	var room := MaktabStage.of(game.get("_scene3d"))
	_check("the check has its own place in the steps, with the imam and the child in front", str(game.get("frame_step")) == "check" and bool(room.get("_lesson")) and room.get("hero") != null)
	_check("one Doel, on the carpet", game.get("_doel3d") == room.get("doel") and room.get("doel") != null and (room.get("doel") as Node3D).position == MaktabStage.LESSON_DOEL)
	await _until_heard(game)
	var asked := str(game.get("_current")["correct"])
	var wrong := _pick(game, false)
	var touched := str((game.get("_item_ids") as Array)[wrong])
	var before := {}
	for i in (game.get("_items") as Array).size():
		before[i] = ((game.get("_items") as Array)[i] as Control).modulate
	_touch(game, false)
	await _wait(0.3)
	_check("a miss: the imam shows the cards, the child looks up", str(room.life.list[0]["clip"]) == "maktab_show" and (room.get("_player") as AnimationPlayer).current_animation == "MaktabListen")
	_check("a miss: he points at none of them", is_equal_approx(float(room.life.list[0]["yaw"]), deg_to_rad(MaktabStage.LESSON_IMAM[2])))
	_check("a miss: his words are the known ones", str(game.get("_doel").get("last_line")).begins_with("try_again_"))
	await _wait(1.6)
	_touch(game, false)
	await _wait(2.2)   # (a busy computer: the cards need a moment to be themselves again)
	var same := true
	for i in before:
		var item := (game.get("_items") as Array)[i] as Control
		same = same and item.modulate == before[i] and item.get_node_or_null("Tick") == null and is_equal_approx(item.scale.x, 1.0)
	_check("after two misses nothing tells the right card", same and not bool(game.get("_doel").get("_pointing")) and not bool(game.get("_round_hinted")))
	_check("the same question stays for another try", int(game.get("_round")) == 1 and str(game.get("_current")["correct"]) == asked and not bool(game.get("_round_locked")))
	_check("only the first miss counts", int(game.get("_mistakes")) == 1)
	_check("what was mixed up is remembered once", (game.get("mixed") as Array).size() == 1 and game.get("mixed")[0] == [asked, touched])
	_touch(game, true)
	await _wait(0.4)
	var right := (game.get("_items") as Array)[_pick(game, true)] as Control
	_check("right: the card is mint with a tick", right.get_node_or_null("Tick") != null)
	_check("right: the imam nods, the child is glad", str(room.life.list[0]["clip"]) == "maktab_praise" and (room.get("_player") as AnimationPlayer).current_animation == "MaktabJoy")
	await _wait(1.8)
	_check("then the next question, for the eyes: no speaker, no sound", int(game.get("_round")) == 2 and str(game.get("_kind_now")) == "look" and not ((game.get("_again").get("_sound") as Array)[0] as Control).visible and not ListenManager.is_letter_playing())
	await _until_heard(game)
	_touch(game, false)
	_check("a miss without a sound: 'nearly, try again'", str(game.get("_doel").get("last_line")) == "try_again_2")
	await _wait(0.5)
	_touch(game, true)
	await _wait(2.4)
	_check("then the imam is at rest again", str(room.life.list[0]["clip"]) in ["maktab_listen", "maktab_read"] and is_equal_approx(float(room.life.list[0]["speed"]), 1.0))
	var saved := Journey.is_done(id)
	while is_instance_valid(game) and not game.is_queued_for_deletion():   # (the rest right)
		await _until_heard(game)
		if is_instance_valid(game) and not game.is_queued_for_deletion():
			_touch(game, true)
		await _wait(2.2)
	await _wait(0.5)
	# The look back.
	var review := _page.find_child("Review", true, false) as Control
	_check("the look back comes after the check", review != null and MissionSession.step == "celebrate")
	_check("the mission is saved before it", Journey.is_done(id) and not saved)
	_check("stars as before: %d" % int(_page.call("get_stars")), int(_page.call("get_stars")) == MissionScreen.stars_for(MissionSession.results) and int(_page.call("get_stars")) < 3)
	var items: Array = review.get("_items")
	_check("the missed letter stands beside the one touched", items.slice(0, 2) == [asked, touched])
	var records := JSON.stringify(Mastery.all_records())
	var clock := 0.0
	while int(review.call("active_card")) < 0 and clock < 6.0:
		await _wait(0.1)
		clock += 0.1
	_check("the cards say their names by themselves", int(review.call("active_card")) == 0)
	((review.get("cards") as Array)[1].get("speaker") as Button).pressed.emit()
	await _wait(0.1)
	_check("a card's own speaker says just that one", int(review.call("active_card")) == 1)
	clock = 0.0
	while not ListenManager.is_letter_playing() and clock < 5.0:
		await _wait(0.1)
		clock += 0.1
	_check("with its recording", ListenManager.is_letter_playing())
	_check("looking back counts for nothing", JSON.stringify(Mastery.all_records()) == records)
	var pairs: Array = (MissionSession.results["check"] as Dictionary)["mixed"]
	(review.get("go_button") as Button).pressed.emit()
	await _wait(0.3)
	# (Now and then chance asks the same letter again and the same two are mixed up: one pair.)
	if pairs.size() > 1:
		_check("the second pair, in the same maktab", _page.get("_lesson") != review and _page.find_child("Stars", true, false) == null)
		((_page.get("_lesson") as Control).get("go_button") as Button).pressed.emit()
	await _wait(2.2)
	_check("then the celebration", _page.find_child("Stars", true, false) != null and _page.find_child("Next", true, false) != null and _page.find_child("Map", true, false) != null and _page.find_child("Review", true, false) == null)
	_check("one Doel at the party", not bool(_page.get("_doel").get("show_bird")))
	# No mistake: straight to the celebration.
	await _open(id, "celebrate", {"check": {"rounds": 5, "mistakes": 0, "mixed": []}})
	_check("nothing mixed up: straight to the celebration", _page.find_child("Review", true, false) == null and _page.find_child("Stars", true, false) != null)
	# Leaving from the look back keeps the mission.
	var other := "w1_m07"
	await _open(other, "celebrate", {"check": {"rounds": 5, "mistakes": 0, "mixed": _mix(other, 1)}})
	(_page.find_child("Back", true, false) as Button).pressed.emit()
	await _wait(0.6)
	_check("who leaves from the look back keeps the mission and its stars", Journey.is_done(other) and Journey.stars(other) == 3)
	# Two pairs: one after the other, then the celebration.
	await _open(id, "celebrate", {"check": {"rounds": 5, "mistakes": 2, "mixed": _mix(id, 2)}})
	var seen := []
	for k in 2:
		review = _page.get("_lesson")
		seen.append(Array(review.get("_items")) if review else [])
		(review.get("go_button") as Button).pressed.emit()
		await _wait(0.4)
	_check("two pairs come one after the other", str(seen) == str(_mix(id, 2)) and _page.find_child("Stars", true, false) != null)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for what: String in _env("CHECK_STEPS", "check,right,review,party").split(","):
		if what == "check":
			await _begin("w1_m06")
		elif what == "right":
			await _until_heard(_page.get("_activity"))
			_touch(_page.get("_activity"), true)
		elif what == "review":
			await _open("w1_m06", "celebrate", {"check": {"rounds": 5, "mistakes": 1, "mixed": _mix("w1_m06", 1)}})
		else:
			await _open("w1_m06", "celebrate", {"check": {"rounds": 5, "mistakes": 1}})
		if what != "right":
			await _wait(1.5)
		var times: Array[float] = []
		var draws := 0
		var tris := 0
		var last := Time.get_ticks_usec()
		for k in (240 if what != "right" else 150):
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		times.sort()
		print("COST %-7s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [what, draws, tris, times[times.size() / 2], times[int(times.size() * 0.95)], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


# =============================================================================
# A child's finger
# =============================================================================

class Finger extends Control:
	var down := false
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 30.0 if down else 22.0, Color(1, 1, 1, 0.55 if down else 0.28))
		draw_arc(Vector2.ZERO, 30.0 if down else 22.0, 0, TAU, 32, Color(0.1, 0.3, 0.25, 0.7 if down else 0.3), 3.0, true)


var _finger: Finger


func _tap(node: Control) -> void:
	var at := _on_screen(node).get_center()
	var go := create_tween()
	go.tween_property(_finger, "position", at, 0.55).set_trans(Tween.TRANS_SINE)
	await go.finished
	for down in [true, false]:
		_finger.down = down
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		get_viewport().push_input(event, true)
		await _wait(0.15)
	go = create_tween()
	go.tween_property(_finger, "position", at + Vector2(0, 170), 0.4)


func _film() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	get_tree().root.add_child(layer)
	_finger = Finger.new()
	_finger.position = Vector2(640, 760)
	layer.add_child(_finger)
	seed(int(_env("CHECK_SEED", "5")))
	await _open(_env("CHECK_ONLY", "w1_m06"))
	if OS.get_environment("CHECK_FROM") == "review":
		await _open(_env("CHECK_ONLY", "w1_m06"), "celebrate", {"check": {"rounds": 5, "mistakes": 1, "mixed": _mix(_env("CHECK_ONLY", "w1_m06"), int(_env("CHECK_PAIRS", "1")))}})
	else:
		await _wait(1.0)
		await _tap(_page.find_child("Go", true, false))
		await _wait(0.6)
		var game: Control = _page.get("_activity")
		var plan := _env("CHECK_PLAN", "right,wrong,right").split(",")
		game.set("rounds_total", plan.count("right"))
		for answer in plan:
			await _until_heard(game)
			await _wait(1.1)
			await _tap((game.get("_items") as Array)[_pick(game, answer == "right")])
			await _wait(2.4 if answer == "wrong" else 1.9)
	await _wait(1.0)
	var review := _page.find_child("Review", true, false) as Control
	if review:
		while int(review.call("active_card")) < 0:
			await _wait(0.1)
		while int(review.call("active_card")) >= 0 or not (review.get("_queue") as Array).is_empty():
			await _wait(0.1)
		await _wait(0.4)
		await _tap((review.get("cards") as Array)[1])
		await _wait(0.5)
		while int(review.call("active_card")) >= 0:
			await _wait(0.1)
		await _wait(0.3)
		await _tap(_page.find_child("Go", true, false))
	if OS.get_environment("CHECK_PARTY") != "0":
		await _wait(8.5)
	layer.queue_free()
