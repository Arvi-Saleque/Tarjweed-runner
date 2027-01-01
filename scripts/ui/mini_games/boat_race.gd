extends "res://scripts/ui/mini_games/mini_game.gd"
## নৌকা বাইচ (boat race) - a little boat on a village river. Each round a
## letter plays and a few ghats (river steps) show letter signboards. The
## child taps the ghat with that letter; the boat rows there and moves one
## step along the race track to the finish flag. A wrong ghat: the boat
## bumps back gently and the letter is said again. No timer.

const BOAT_SIZE := Vector2(220.0, 90.0)
const DOWN := 66.0        # the picture lies lower than the place's own view (px)
const BOAT_HOME := Vector2(800.0, 610.0 + DOWN)
const GHAT_Y: float = 394.0
const BOARD_SIZE := Vector2(190.0, 190.0)

var _boat: Control
var _stage: Control
var _place: Node3D
var _dingi: Node3D
var _hero: Node3D
var _flag: Node3D
var _ghats: Array[Node3D] = []
var _wake: float = 0.0
var _t: float = 0.0
var _boards: Array[Button] = []
var _board_ids: Array[String] = []


func _ready() -> void:
	game_title = "নৌকা বাইচ"
	if not mission_mode:
		rounds_total = 8
	super._ready()


func _build_scene() -> void:
	# The river of the village in 3D; the child rows its own dingi.
	var here := _place_stage("riverbank")
	_stage = here[0]
	_place = here[1]
	var view := lowered(_place.get("view"), DOWN)
	_stage.call("look", view[0], view[1], view[2])
	_dingi = Node3D.new()
	_stage.world.add_child(_dingi)
	var hull: Node3D = load("res://scripts/adventure/vehicle_model.gd").build(Node3D.new(), "dingi", Color("F4B63C"), Color("D9442F"))
	hull.rotation.y = -PI * 0.5
	hull.scale = Vector3.ONE * 0.95
	hull.position.y = 0.10
	_dingi.add_child(hull)
	for found: Node in hull.find_children("*", "GeometryInstance3D", true, false):
		(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hero = load("res://scripts/learning/stage/maktab_stage.gd").make_hero("Rowing")
	if _hero:
		_hero.position = Vector3(-0.1, 0.22, 0.0)
		_hero.rotation.y = 0.6
		_hero.scale = Vector3.ONE * 1.25
		_dingi.add_child(_hero)
	_flag = _place.call("put", "race_flag", Vector3(6.6, 0.4, 1.0), 1.0, 0.0, _place)

	_boat = Control.new()   # only where the dingi is
	_boat.size = BOAT_SIZE
	_boat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boat.position = BOAT_HOME - BOAT_SIZE * 0.5
	_root.add_child(_boat)


func _build_header() -> void:
	super._build_header()
	_seat_doel.call_deferred(_stage, Vector2(150, 830), 3.0)


## The dingi goes where the old flat boat goes; a wake behind it.
func _process(delta: float) -> void:
	super._process(delta)
	if _dingi == null:
		return
	_t += delta
	var at: Vector3 = _stage.call("ground_point", _boat.position + BOAT_SIZE * 0.5 + Vector2(0, 20), 0.05)
	var before := _dingi.position
	_dingi.position = _dingi.position.lerp(at, minf(1.0, delta * 9.0))
	var speed := (_dingi.position - before) / maxf(delta, 0.001)
	_dingi.rotation.y = lerp_angle(_dingi.rotation.y, clampf(-speed.x * 0.02, -0.25, 0.25) + (0.0 if speed.x >= -0.2 else 0.12), minf(1.0, delta * 4.0))
	_dingi.rotation.z = 0.03 * sin(_t * 1.7)
	_dingi.position.y = 0.05 + 0.02 * sin(_t * 1.3)
	_wake -= delta
	if _wake <= 0.0 and speed.length() > 0.8:
		_wake = 0.16
		_place.call("ring", _dingi.position - speed.normalized() * 1.2, 1.1, 1.2)


func _start_round(question: Dictionary) -> void:
	_clear_boards()
	var choices: Array = question.get("choices", [])
	var count: int = choices.size()
	var gap: float = 1200.0 / float(count)
	for i in count:
		var letter_id: String = str(choices[i])
		var board := Button.new()
		board.size = BOARD_SIZE
		board.focus_mode = Control.FOCUS_NONE
		board.pivot_offset = BOARD_SIZE * 0.5
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			board.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var medal := GameFrame.Medal.new()
		medal.size = BOARD_SIZE
		board.add_child(medal)
		board.add_child(make_letter(letter_text(letter_id), BOARD_SIZE * 0.5, Vector2(116, 108)))
		var center_x: float = 200.0 + gap * (float(i) + 0.5)
		board.position = Vector2(center_x - BOARD_SIZE.x * 0.5, GHAT_Y - BOARD_SIZE.y * 0.5)
		board.pressed.connect(_on_board_pressed.bind(i))
		# The landing place under the board (it is only drawn; the button is the board).
		var foot: Vector3 = _stage.call("ground_point", Vector2(center_x, 480.0 + DOWN), 0.0)
		var ghat: Node3D = _place.call("put", "ghat_board", Vector3(foot.x, 0.0, foot.z), 1.0, 0.0, _place)
		_ghats.append(ghat)
		_root.add_child(board)
		board.scale = Vector2(0.3, 0.3)
		var appear := create_tween()
		appear.tween_property(board, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_boards.append(board)
		_board_ids.append(letter_id)
	# The boat waits in the middle of the river.
	var back := create_tween()
	back.tween_property(_boat, "position", BOAT_HOME - BOAT_SIZE * 0.5, 0.4).set_trans(Tween.TRANS_SINE)


func _on_board_pressed(index: int) -> void:
	if _round_locked or index < 0 or index >= _boards.size():
		return
	if _too_early():
		return
	var board: Button = _boards[index]
	var target := Vector2(board.position.x + BOARD_SIZE.x * 0.5, 540.0 + DOWN) - BOAT_SIZE * 0.5
	if _answer(_board_ids[index]):
		var tween := create_tween()
		tween.tween_property(_boat, "position", target, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(board, "scale", Vector2(1.15, 1.15), 0.15)
		tween.tween_property(board, "scale", Vector2.ONE, 0.15)
		tween.tween_callback(_joy)
		tween.tween_interval(0.6)
		tween.tween_callback(_round_done)
		return
	# Wrong ghat: the boat sets off and bumps back; the letter is said again.
	board.modulate = Color(0.75, 0.75, 0.75, 0.85)
	var halfway := BOAT_HOME - BOAT_SIZE * 0.5 + (target - (BOAT_HOME - BOAT_SIZE * 0.5)) * 0.4
	var bump := create_tween()
	bump.tween_property(_boat, "position", halfway, 0.35).set_trans(Tween.TRANS_SINE)
	bump.tween_property(_boat, "position", BOAT_HOME - BOAT_SIZE * 0.5, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _joy() -> void:
	_place.call("sparkle", _dingi.position + Vector3(0.0, 1.6, 0.2), 24)
	_place.call("splash", _dingi.position + Vector3(0.9, 0.0, 0.3), 0.7)
	if _hero and _hero.has_method("set_face"):
		_hero.call("set_face", "happy")
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.05)


func _choice_control(letter_id: String) -> Control:
	var index: int = _board_ids.find(letter_id)
	return _boards[index] if index >= 0 and index < _boards.size() else null


func _clear_boards() -> void:
	for board in _boards:
		if is_instance_valid(board):
			board.queue_free()
	for ghat in _ghats:
		if is_instance_valid(ghat):
			ghat.queue_free()
	_ghats.clear()
	_boards.clear()
	_board_ids.clear()


## (The board that was wrong is as bright again as the others: a grey one would be an answer struck out.)
func _mix_answers() -> int:
	var those: Array[Control] = []
	for board in _boards:
		if is_instance_valid(board):
			create_tween().tween_property(board, "modulate", Color.WHITE, MIX_TIME)
			those.append(board)
	return _mix_controls(those)
