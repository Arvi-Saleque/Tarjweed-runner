extends Node
## Game-feel check (not part of the game; left out of every export).
## Plays a real letters run in the village and checks, with the game's own
## code, what a child feels: lane changes (cards and a screen tap), the jump,
## running into a bump and jumping over one, and the letter gates (right,
## wrong and the gentle help after a wrong one). Prints one "CHECK" line per
## item and "game_feel_check: N passed, M failed" at the end.
## Run: godot --rendering-method gl_compatibility --path . res://tests/game_feel_check.tscn
## (add --write-movie out.avi --fixed-fps 30 for a short video of the run).

const PathBumpScript = preload("res://scripts/world/path_bump.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")

var _passed: int = 0
var _failed: int = 0
var _player: Node3D
var _results: Array = []
var _questions: Array = []
var _bumped: int = 0
var _cleared: int = 0


func _ready() -> void:
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


## Waits this much game time (stops while the game is paused).
func _physics_seconds(t: float) -> void:
	var left := t
	while left > 0.0:
		await get_tree().physics_frame
		if not get_tree().paused:
			left -= 1.0 / Engine.physics_ticks_per_second


func _run() -> void:
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", false)
	PlayDifficulty.set_id("medium")
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 2
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _seconds(1.5)
	_skip_cards()
	await _seconds(1.0)
	_skip_cards()
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_check("player found", _player != null)
	if _player == null:
		_finish()
		return
	_check("tutorial on for a first run", ListenManager.is_tutorial())
	ListenManager.answer_result.connect(func(correct, chosen, right): _results.append([correct, chosen, right]))
	ListenManager.question_changed.connect(func(q): if not q.is_empty(): _questions.append(q))
	_player.connect("bumped", func(): _bumped += 1)
	var juice := get_tree().get_first_node_in_group("bump_listeners")
	if juice and juice.has_signal("bump_cleared"):
		juice.connect("bump_cleared", func(_n): _cleared += 1)

	# 1. Lane change from the HUD cards: eases over, ends on the lane.
	_check("run is going", GameManager.is_playing() and not get_tree().paused, "paused=%s" % get_tree().paused)
	ListenManager.request_lane(0)
	await _physics_seconds(0.45)
	_check("card lane change", absf(_player.global_position.x - (-2.0)) < 0.12, "x=%.2f" % _player.global_position.x)
	# 2. A tap on the right side of the screen moves one lane right.
	var size := get_viewport().get_visible_rect().size
	_tap(Vector2(size.x * 0.88, size.y * 0.45))
	await _physics_seconds(0.45)
	_check("screen tap lane change", int(_player.get("current_lane")) == 1, "lane=%d" % int(_player.get("current_lane")))

	# 3. The jump: high enough to clear a bump, down again soon.
	var top := 0.0
	_player.call("listen_jump")
	var t := 0.0
	while t < 1.2:
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		top = maxf(top, _player.global_position.y)
	_check("jump height", top > 1.2 and top < 3.2, "top=%.2f" % top)
	_check("lands again", bool(_player.get("is_grounded")), "air time < 1.2 s")

	# 4. Running into a bump: a soft wobble, a small slow-down, the run goes on.
	var speed_before: float = GameManager.current_speed
	await _roll_bump("hay", false)
	_check("bump hit is felt", _bumped == 1, "bumped=%d" % _bumped)
	_check("bump hit is gentle", GameManager.is_playing() and GameManager.current_speed >= speed_before - 1.9,
		"speed %.1f -> %.1f" % [speed_before, GameManager.current_speed])
	await _seconds(1.0)   # the short safe time after a bump
	# 5. Jumping over a bump: no wobble, a cheer.
	await _roll_bump("pots", true)
	_check("bump jumped over", _bumped == 1 and _cleared >= 1, "bumped=%d cleared=%d" % [_bumped, _cleared])

	# 6. Letter gates: two right answers, then one wrong one.
	var answered := 0
	var wait := 0.0
	while answered < 3 and wait < 60.0:
		if _questions.size() > answered:
			var q: Dictionary = _questions[answered]
			var lane: int = int(q.get("correct_lane", 1))
			if answered == 2:
				lane = (lane + 1) % 3
				if str((q["letters"][lane] as Dictionary).get("id", "")).is_empty():
					lane = (lane + 1) % 3
			await _seconds(1.0)   # a child takes a moment
			ListenManager.request_lane(lane)
			while _results.size() <= answered and wait < 60.0:
				await _seconds(0.1)
				wait += 0.1
			answered += 1
		else:
			await _seconds(0.1)
			wait += 0.1
	_check("three gates reached", _results.size() >= 3, "results=%d" % _results.size())
	if _results.size() >= 3:
		_check("right letter counts", _results[0][0] and _results[1][0])
		_check("wrong letter is soft", not _results[2][0] and GameManager.is_playing(), "run still going")
		_check("help after a wrong letter", ListenManager.get_announce_seconds() > ListenManager.ANNOUNCE_SECONDS,
			"listen time %.2f s" % ListenManager.get_announce_seconds())
	_finish()


## Rolls a bump toward the runner in its own lane at the run's speed, the way
## the path brings one; jumps over it when asked.
func _roll_bump(kind: String, jump: bool) -> void:
	var bump := Node3D.new()
	bump.set_script(PathBumpScript)
	bump.set("kind", kind)
	get_tree().current_scene.add_child(bump)
	bump.global_position = Vector3(_player.global_position.x, 0.0, -9.0)
	var jumped := false
	var t := 0.0
	while is_instance_valid(bump) and bump.global_position.z < 3.0 and t < 4.0:
		await get_tree().physics_frame
		var dt := 1.0 / Engine.physics_ticks_per_second
		t += dt
		bump.global_position.z += GameManager.current_speed * dt
		if jump and not jumped and bump.global_position.z > -GameManager.current_speed * 0.32:
			_player.call("listen_jump")
			jumped = true
	if is_instance_valid(bump):
		bump.queue_free()


func _tap(pos: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.position = pos
	down.pressed = true
	Input.parse_input_event(down)
	var up := InputEventScreenTouch.new()
	up.position = pos
	up.pressed = false
	Input.parse_input_event(up)


func _find_listen_hud(node: Node) -> Node:
	if node == null:
		return null
	if node.has_method("_show_level_panel"):
		return node
	for child in node.get_children():
		var found := _find_listen_hud(child)
		if found:
			return found
	return null


func _skip_cards() -> void:
	var hud := _find_listen_hud(get_tree().current_scene)
	if hud:
		for child in hud.get_children():
			if child.has_signal("finished"):
				child.emit_signal("finished")
				if is_instance_valid(child):
					child.queue_free()
	if get_tree().paused and GameManager.is_playing():
		get_tree().paused = false


func _finish() -> void:
	print("game_feel_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
