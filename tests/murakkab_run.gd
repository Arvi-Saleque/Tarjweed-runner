extends Node
## The run by the eye (murakkab): the gallery starts it, a finger changes the lane after having looked for three seconds; in the third gate it takes a wrong one. Looked at: the letters stand apart on the board, three
## murakkab on the gates as long as each other, no name before the gate, the name after it, time enough to read.      MR_SHOTS=<folder>

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
var _passed := 0
var _failed := 0
var _asked := {}
var _at := 0.0
var _clock := 0.0
var _said: Array = []
var _results: Array = []
var _read_for: Array = []


func check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL ", what)


func _ready() -> void:
	_go.call_deferred()


func _process(delta: float) -> void:
	_clock += delta


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name_: String) -> void:
	if OS.has_environment("MR_SHOTS"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("MR_SHOTS").path_join("run_%s.jpg" % name_), 0.88)


func _go() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	SaveManager.set_setting("letters_tutorial_done", true)
	for one in ["home", "mission", "run", "map"]:
		preload("res://scripts/learning/tutorial.gd").mark(one)
	OS.set_environment("MK_ROUNDS", "6")
	OS.set_environment("MK_LOOK", "run")
	ListenManager.question_changed.connect(func(q: Dictionary) -> void:
		if not q.is_empty():
			_asked = q
			_at = _clock)
	ListenManager.answer_result.connect(func(ok: bool, _a: int, _b: int) -> void:
		_results.append(ok)
		_read_for.append(_clock - _at))
	stand_in.add_child(preload("res://scripts/learning/murakkab/gallery.gd").new())
	await _wait(3.0)
	var begin := _clock
	while not GameManager.is_playing() and _clock - begin < 30.0:
		await _wait(0.5)
		var intro := get_tree().current_scene.find_child("Go", true, false) as Button if get_tree().current_scene else null
		if intro and intro.is_visible_in_tree():
			intro.pressed.emit()
	check(GameManager.is_playing(), "the run begins")
	var n := 0
	var last := {}
	begin = _clock
	while _results.size() < 7 and _clock - begin < 150.0 and GameManager.is_playing():
		await get_tree().process_frame
		if get_tree().paused:
			for one in root.find_children("*", "Button", true, false):
				if one.name in ["Go", "Start"] and one.is_visible_in_tree():
					one.pressed.emit()
		if _asked.is_empty() or _asked == last:
			continue
		last = _asked
		n += 1
		var id := str(_asked["correct_id"])
		check(bool(_asked.get("eye", false)), "gate %d asks the eye" % n)
		var words: Array = (_asked["letters"] as Array).map(func(one: Dictionary) -> String: return str(one.get("id", "")))
		check(words.size() == 3 and words.all(func(one: String) -> bool: return Tools.open_for(one) and Tools.names(one).size() == Tools.names(id).size()), "gate %d: three murakkab as long as each other (%s)" % [n, words])
		await _wait(1.2)
		check(get_tree().current_scene.find_children("*Apart*", "Control", true, false).size() > 0, "gate %d: the letters stand apart on the board" % n)
		check(not ListenManager.is_letter_playing(), "gate %d: nobody has said a name" % n)
		await _shot("%d_a" % n)
		await _wait(1.8)
		var lane := int(_asked["correct_lane"])
		if n == 3:
			lane = (lane + 1) % 3
		var before := _results.size()
		ListenManager.choose_lane(lane) if ListenManager.has_method("choose_lane") else get_tree().get_first_node_in_group("player").call("move_to_lane", lane)
		while _results.size() == before and GameManager.is_playing() and _clock - begin < 150.0:
			await get_tree().process_frame
		await _wait(0.3)
		check(ListenManager.is_letter_playing(), "gate %d: now its names are heard" % n)
		await _shot("%d_b" % n)
	check(_results.size() >= 6, "gates passed: %d" % _results.size())
	check(_results.count(false) <= 1, "answers as they were meant: %s" % [_results])
	print("time between the board and the gate: %s s" % [_read_for.map(func(x: float) -> float: return snappedf(x, 0.1))])
	check(_read_for.is_empty() or _read_for.min() > 5.0, "time enough to read")
	print("murakkab_run: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))
