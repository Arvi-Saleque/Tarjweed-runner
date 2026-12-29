extends Node
## Pictures, a film and checks of the maktab lesson (P3 scene 05).
##   LESSON_DIR=<folder> LESSON_WANT=pages,steps,cards,use,sound,taps,shapes,film,cost LESSON_LEVEL=low|medium|high
##   LESSON_BOX=2400x1080: on a canvas of just that size (a window never gets larger than
##   the PC's screen)      LESSON_ONLY=w1_m06: only that mission
##   godot --path . --resolution 1600x900 res://tests/lesson_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## Lessons of every kind: 2 letters, 7 to review, shapes, openings, marks, tanween, words, 9 words, standing marks.
const KINDS: Array[String] = ["w1_m06", "w1_m04", "w2_m05", "w2_m14", "w3_m03", "w4_m02", "w5_m02", "w6_m01", "w6_m10", "w7_m02"]

var _dir: String
var _page: Control
var _hub: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_dir = OS.get_environment("LESSON_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("LESSON_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	for want in OS.get_environment("LESSON_WANT").split(","):
		match want:
			"pages":
				await _pages()
			"steps":
				await _steps()
			"cards":
				await _cards()
			"sound":
				await _sound()
			"taps":
				await _taps()
			"use":
				await _use()
			"shapes":
				await _shapes()
			"film":
				await _film()
			"cost":
				await _cost()
	print("lesson_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _canvas() -> Node:
	var box := OS.get_environment("LESSON_BOX")
	if box.is_empty():
		return self
	if _frame == null:
		_frame = SubViewport.new()
		_frame.size = Vector2i(int(box.get_slice("x", 0)), int(box.get_slice("x", 1)))
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	return _frame


func _open(id: String, step: String = "intro", wait: float = 1.0) -> void:
	if is_instance_valid(_page):
		_page.free()
	MissionSession.clear()
	Tutorial.mark("mission")
	Tutorial.mark("run")
	_page = MissionScreen.new()
	_page.set("mission", Curriculum.mission(id))
	if step != "intro":
		MissionSession.start(Curriculum.mission(id), [] as Array[String])
		MissionSession.step = step
	_canvas().add_child(_page)
	await _wait(wait)


func _lesson() -> Control:
	return _page.find_child("Lesson", true, false) as Control


func _pages() -> void:
	var only := OS.get_environment("LESSON_ONLY")
	for id in KINDS:
		if not only.is_empty() and not id in only.split(","):
			continue
		await _open(id, "intro", 1.8)
		if id == "w1_m06":
			await _shot("quiet")
		_lesson().call("ask", 0)
		await _wait(1.3)
		await _shot(id)


## The other steps of a mission wear the same frame.
func _steps() -> void:
	for step in ["practice", "run", "special", "check"]:
		await _open("w1_m06", step, 1.4)
		await _shot("step_" + step)


# =============================================================================
# Checks
# =============================================================================

func _node(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


## Every mission of every World: its own letters, right to left, whole, large,
## and nothing over anything else.
func _cards() -> void:
	for world: String in Curriculum.MISSION_WORLDS:
		var right := true
		var order := true
		var whole := true
		var free := true
		var named := true
		var small := 999.0
		for entry in Curriculum.missions_of(world):
			await _open(str(entry["id"]), "intro", 0.0)
			var cards: Array = _lesson().get("cards")
			var want: Array = entry.get("new", [])
			if want.is_empty():
				want = Curriculum.mission_letters(entry).slice(0, 9 if world == Curriculum.WORLD_JOINED else 7)
			right = right and cards.size() == want.size()
			var fixed: Array[Rect2] = [Rect2(560, 112, 480, 88), Rect2(_node("Again").position, _node("Again").size), Rect2(_node("Go").position, _node("Go").size)]
			for i in cards.size():
				var card := cards[i] as Control
				var text := str(ListenManager.get_letter(str(want[i])).get("letter", ""))
				right = right and card.get("item_id") == str(want[i]) and (card.get("_letter") as Label).text == text and not text.is_empty()
				right = right and (card.get("speaker") as Button) != null
				if i > 0:
					var before := cards[i - 1] as Control
					order = order and (card.position.x < before.position.x or card.position.y > before.position.y + 10.0)
				var room: Rect2 = card.get("_room")
				var ink: Rect2 = (card.get("_letter") as Label).get_meta("ink")
				ink.position += room.position
				whole = whole and Rect2(Vector2(4, 4), card.size - Vector2(8, 8)).encloses(ink) and ink.size.y > 8.0
				small = minf(small, maxf(ink.size.x, ink.size.y))
				var said := card.get("_name") as Label
				var print_size := said.get_theme_font_size("font_size")
				if not said.visible or ink.end.y > said.position.y + 10.0 or print_size < (13 if ListenManager.item_kind(str(want[i])) == "word" else 18):
					named = false
					print("NAME ", entry["id"], " ", i, " ", said.text, " size ", print_size, " ink to ", ink.end.y, " name from ", said.position.y)
				var speaker := card.get("speaker") as Control
				var touch := ink.intersection(Rect2(speaker.position, speaker.size).grow(-2.0)).get_area()
				if touch > 0.0:
					whole = false
					print("TOUCH ", entry["id"], " ", i, " ", text)
				var here := Rect2(card.position, card.size)
				for other in fixed:
					free = free and not here.intersects(other)
				fixed.append(here)
		_check("%s: every card has the lesson's own text and a speaker" % world, right)
		_check("%s: from right to left, row by row" % world, order)
		_check("%s: the whole letter with its marks is on the card, off the speaker" % world, whole)
		_check("%s: no card lies over another, the steps or the buttons" % world, free)
		_check("%s: every card has its Bangla name, readable and clear of the letter" % world, named)
		_check("%s: the smallest letter is large enough (%d)" % [world, int(small)], small > 48.0)


## Listens all the time: never two voices, and which recordings were heard.
var _ears: bool = false
var _both: int = 0
var _heard: Array[String] = []
var _last_stream: String = ""


func _process(_delta: float) -> void:
	if not _ears:
		return
	var voice: AudioStreamPlayer = ListenManager.get("_voice_player")
	var letter: bool = voice.playing
	if letter and VoiceLines.is_playing():
		_both += 1
	var now := voice.stream.resource_path if letter and voice.stream else ""
	if now != _last_stream and not now.is_empty():
		_heard.append(now.get_file().get_basename())
	_last_stream = now


func _quiet(limit: float = 30.0) -> void:
	var waited := 0.0
	while waited < limit and (_lesson().call("is_speaking") or not (_lesson().get("_queue") as Array).is_empty() or float(_lesson().get("_wait")) >= 0.0 or VoiceLines.is_playing()):
		await _wait(0.1)
		waited += 0.1


func _sound() -> void:
	_ears = true
	var only := OS.get_environment("LESSON_ONLY")
	for id: String in (only.split(",") if not only.is_empty() else PackedStringArray(["w1_m05", "w2_m01", "w3_m01", "w4_m01", "w5_m01", "w6_m01", "w7_m01"])):
		await _open(id, "intro", 0.2)
		var want: Array = (Curriculum.mission(id)["new"] as Array).map(func(item: String) -> String: return (ListenManager.call("_get_letter_stream", ListenManager.sound_id(item)) as AudioStream).resource_path.get_file().get_basename())
		_heard.clear()
		_lesson().call("hush")
		(_node("Again") as Button).pressed.emit()
		var lit: Array[int] = []
		while _lesson().call("is_speaking"):
			var at: int = _lesson().call("active_card")
			if lit.is_empty() or lit[-1] != at:
				lit.append(at)
			await get_tree().process_frame
		_check("%s: আবার শুনি plays every card once, from the first" % id, _heard == Array(want, TYPE_STRING, "", null) and lit == Array(range(want.size()), TYPE_INT, "", null))
	_check("never two voices at the same time", _both == 0)
	_ears = false
	# The old limiter raised everything by some 6 dB and let it clip.
	var guard := AudioServer.get_bus_effect(0, 0) as AudioEffectHardLimiter
	_check("the mix is held under -1 dB and not made louder", guard != null and AudioServer.is_bus_effect_enabled(0, 0) and guard.ceiling_db <= -1.0 and guard.pre_gain_db <= 0.0)


func _taps() -> void:
	_ears = true
	# Impatient fingers: the last one counts, the others are never heard.
	await _open("w1_m05", "intro", 0.2)
	_heard.clear()
	_lesson().call("hush")
	for i in [0, 1, 2, 0, 2, 1]:
		((_lesson().get("cards") as Array)[i].get("speaker") as Button).pressed.emit()
		await _wait(0.12)
	_check("fast taps: the last card is the one that glows", _lesson().call("active_card") == 1 and (_lesson().get("cards") as Array).filter(func(card: Control) -> bool: return card.call("is_lit")).size() == 1)
	await _quiet()
	_check("fast taps: only the last letter is heard", _heard == ["08_dal"])
	((_lesson().get("cards") as Array)[0] as Button).pressed.emit()
	while not ListenManager.is_letter_playing():
		await get_tree().process_frame
	((_lesson().get("cards") as Array)[2] as Button).pressed.emit()
	await get_tree().process_frame
	_check("a tap while a letter sounds: silence, then the new one", not ListenManager.is_letter_playing() and _lesson().call("active_card") == 2)
	await _wait(0.4)
	# The introduction: the story, then the letters by themselves; a tap in between does not lose the others.
	await _open("w1_m05", "intro", 0.3)
	_heard.clear()
	await _quiet(60.0)
	_check("the letters introduce themselves after the story", _heard == ["12_sin", "08_dal", "20_fa"])
	(_node("Again") as Button).pressed.emit()
	await _wait(0.6)
	(_node("Go") as Button).pressed.emit()
	await _wait(0.05)
	_check("চলো: silence, and on to the game", not ListenManager.is_letter_playing() and MissionSession.step == "practice" and _node("Lesson") == null)
	_check("the story of the village stays behind too", _node("StoryGoal") == null)
	await _wait(2.5)
	_check("চলো: no letter comes after it", not ListenManager.is_letter_playing())
	await _open("w1_m05", "intro", 0.3)
	(_node("Again") as Button).pressed.emit()
	await _wait(1.0)
	_page.free()
	await _wait(1.5)
	_check("leaving: silence", not ListenManager.is_letter_playing())
	_check("never two voices at the same time", _both == 0)
	_ears = false


func _back_key() -> void:
	var event := InputEventAction.new()
	event.action = "ui_cancel"
	event.pressed = true
	Input.parse_input_event(event)


func _use() -> void:
	for id in ["map", "home", "mission", "run"]:
		Tutorial.mark(id)
	for i in 5:
		Journey.complete(Curriculum.MISSIONS[i], 3)
	var saved := var_to_str(SaveManager.get_setting(Journey.KEY, {}))
	var menu := Control.new()
	menu.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(menu)
	await _wait(0.7)
	_hub = menu.get_node("HomeHub")
	for way: Array in [["Back", "map"], ["key", "map"], ["Close", "home"], ["Back", "map", true], ["Close", "home"]]:
		var from_home: bool = way.size() > 2
		if from_home:   # (Home's big button leads over the map too, once a level is done)
			_hub.call("_on_play_pressed")
			await _wait(0.8)
		elif not _hub.has_node("JourneyMap"):
			_hub.call("_open_map", false, "letters")
			await _wait(0.8)
		((_hub.get_node("JourneyMap") as Control).find_child("Go", true, false) as Button).pressed.emit()
		await _wait(2.8)   # (first "লেভেল ৬")
		_page = _hub.get_node("Mission")
		_check("%s: the lesson has begun" % way[0], _lesson() != null and (_node("Ribbon").get_node("Title") as Label).text == str(Curriculum.MISSIONS[5]["title"]))
		if way[0] == "key":
			_back_key()
		else:
			(_node(way[0]) as Button).pressed.emit()
		await _wait(1.4)
		_check("%s from %s: to the %s" % [way[0], "Home" if from_home else "the map", way[1]], not _hub.has_node("Mission") and _hub.has_node("JourneyMap") == (way[1] == "map"))
	_check("leaving a lesson changes nothing that is saved", var_to_str(SaveManager.get_setting(Journey.KEY, {})) == saved)
	# The hall: the child's own hero, the imam who shows the card, Doel off the books.
	await _open("w1_m06", "intro", 0.6)
	var room := MaktabStage.of(_page.get("_classroom"))
	_check("the hall of a lesson: the imam, the child's hero and Doel", room.hero != null and room.doel != null and (room.life.list as Array).size() == 1 and str(room.life.list[0]["kind"]) == "maktab_imam")
	_check("Doel does not sit on a book", (room.doel as Node3D).position.y < 0.2)
	_lesson().call("ask", 1)
	await _wait(0.4)
	_check("the imam shows the card, the child listens", str(room.life.list[0]["clip"]) == "maktab_show" and (room.get("_player") as AnimationPlayer).current_animation == "MaktabListen")
	await _quiet()
	await _wait(0.8)
	_check("afterwards he rests his hand", str(room.life.list[0]["clip"]) != "maktab_show")
	_check("six steps, the first one now", (_page.get("_dots") as Control).get_children().filter(func(dot: Node) -> bool: return not dot.is_queued_for_deletion()).size() == 6)
	_page.free()
	menu.queue_free()
	await _wait(0.3)


## Nothing over anything else on every screen; the letters as sharp on Low.
func _shapes() -> void:
	for box: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1440, 1080)]:
		for id in ["w1_m06", "w6_m10"]:
			var frame := SubViewport.new()
			frame.size = box
			add_child(frame)
			MissionSession.clear()
			_page = MissionScreen.new()
			_page.set("mission", Curriculum.mission(id))
			frame.add_child(_page)
			await _wait(0.4)
			var screen := Rect2(Vector2.ZERO, box)
			var spots: Array[Rect2] = []
			for one in ["Back", "Close", "Ribbon", "Again", "Go"]:
				spots.append(_node(one).get_global_rect())
			for card: Control in _lesson().get("cards"):
				spots.append(Rect2(card.global_position, card.size * card.get_global_transform().get_scale()))
			var ok := true
			for a in spots.size():
				ok = ok and screen.encloses(spots[a])
				for b in a:
					ok = ok and not spots[a].intersects(spots[b])
			var room := MaktabStage.of(_page.get("_classroom"))
			for who: Vector3 in [(MaktabStage.LESSON_IMAM[1] as Vector3) + Vector3(0, 1.2, 0), (MaktabStage.LESSON_HERO[0] as Vector3) + Vector3(0, 1.0, 0), MaktabStage.LESSON_DOEL + Vector3(0, 0.3, 0)]:
				ok = ok and screen.has_point(room.stage.call("project", who))
			_check("%d x %d, %s: all on the screen, nothing over anything" % [box.x, box.y, id], ok)
			frame.queue_free()
			await _wait(0.1)


# =============================================================================
# The film and the cost
# =============================================================================

func _touch(button: Control, after: float) -> void:
	var ring := ColorRect.new()
	var code := Shader.new()
	code.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(1.0, 1.0, 1.0, 0.6 * smoothstep(0.5, 0.44, d)); }"
	var material := ShaderMaterial.new()
	material.shader = code
	ring.material = material
	ring.size = Vector2(80, 80)
	ring.position = button.get_global_rect().get_center() - ring.size * 0.5
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.z_index = 100
	add_child(ring)
	await _wait(0.2)
	(button as Button).pressed.emit()
	ring.create_tween().tween_property(ring, "modulate:a", 0.0, 0.25).finished.connect(ring.queue_free)
	await _wait(after)


func _film() -> void:
	var only := OS.get_environment("LESSON_ONLY")
	if not only.is_empty():   # (just these lessons: the first three cards are heard)
		for id in only.split(","):
			await _open(id, "intro", 1.0)
			_lesson().call("hush")
			for card: Control in (_lesson().get("cards") as Array).slice(0, 3):
				await _touch(card.get("speaker"), 0.2)
				await _quiet()
				await _wait(0.3)
		return
	MaktabStage.ways_in = true
	await _open("w1_m06", "intro", 3.4)
	await _quiet(40.0)
	await _wait(0.6)
	var cards: Array = _lesson().get("cards")
	await _touch(cards[1].get("speaker"), 0.2)
	await _quiet()
	await _touch(cards[0].get("speaker"), 0.2)
	await _quiet()
	await _touch(_node("Again"), 0.2)
	await _quiet()
	await _wait(0.4)
	MaktabStage.ways_in = false
	for id in ["w2_m01", "w4_m01", "w6_m01"]:
		await _open(id, "intro", 0.7)
		_lesson().call("hush")
		await _touch((_lesson().get("cards") as Array)[0].get("speaker"), 0.2)
		await _quiet()
		await _touch((_lesson().get("cards") as Array)[1].get("speaker"), 0.2)
		await _quiet()
	await _open("w1_m06", "intro", 0.8)
	_lesson().call("hush")
	await _touch(_node("Go"), 2.4)
	_page.free()
	await _wait(0.2)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var info := func(what: RenderingServer.RenderingInfo) -> int: return RenderingServer.get_rendering_info(what)
	print("COST before | textures %.0f MB" % (info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))
	for id in ["w1_m06", "w2_m14", "w6_m10"]:
		var start := Time.get_ticks_usec()
		await _open(id, "intro", 0.0)
		await RenderingServer.frame_post_draw
		var opening := (Time.get_ticks_usec() - start) / 1000.0
		await _wait(1.0)
		_lesson().call("hush")
		var result: Array = []
		for part in ["still", "heard"]:
			if part == "heard":
				_lesson().call("hear_all")
			var times: Array[float] = []
			var last := Time.get_ticks_usec()
			for i in 500:
				await get_tree().process_frame
				var now := Time.get_ticks_usec()
				times.append(float(now - last) / 1000.0)
				last = now
			times.sort()
			result.append("%s: draw %d, triangles %dk, median %.2f, p95 %.2f, worst %.1f" % [part, info.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), info.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, times[250], times[475], times[499]])
		print("COST %s | opening %.0f ms | %s | textures %.0f MB" % [id, opening, " | ".join(result), info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
	_page.free()
	await _wait(0.5)
	print("COST closed | textures %.0f MB" % (info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("LESSON_TAG"), shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAILED: ", what)
