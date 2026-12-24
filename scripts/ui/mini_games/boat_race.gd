extends "res://scripts/ui/mini_games/mini_game.gd"
## নৌকা বাইচ (boat race) - a little boat on a village river. Each round a
## letter plays and a few ghats (river steps) show letter signboards. The
## child taps the ghat with that letter; the boat rows there and moves one
## step along the race track to the finish flag. A wrong ghat: the boat
## bumps back gently and the letter is said again. No timer.

const COL_SKY := Color("BFE6F2")
const COL_FIELD := Color("8CC152")
const COL_BANK := Color("C9A36B")
const COL_RIVER := Color("3E8FB8")
const COL_RIVER_LIGHT := Color("6DB3D6")
const COL_BOARD := Color("FFF6DA")
const COL_POST := Color("6B4526")
const BOAT_SIZE := Vector2(220.0, 90.0)
const BOAT_HOME := Vector2(800.0, 610.0)
const GHAT_Y: float = 330.0
const BOARD_SIZE := Vector2(190.0, 170.0)
const TRACK_RECT := Rect2(250.0, 820.0, 1100.0, 26.0)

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
var _track_boat: Control
var _waves: Array[ColorRect] = []


func _ready() -> void:
	game_title = "নৌকা বাইচ"
	if not mission_mode:
		rounds_total = 8
	super._ready()


func _build_scene() -> void:
	# The river of the village in 3D; the child rows its own dingi.
	_stage = load("res://scripts/learning/stage/stage3d.gd").new()
	_stage.size = BASE_SIZE
	_root.add_child(_stage)
	_place = load("res://scripts/learning/stage/stage_presets.gd").build(_stage, "riverbank")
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

	_boat = _make_boat(1.0)
	_boat.position = BOAT_HOME - BOAT_SIZE * 0.5
	_boat.modulate.a = 0.0   # only where the dingi is
	_root.add_child(_boat)
	var bob := create_tween().set_loops()
	bob.tween_property(_boat, "rotation", 0.03, 0.9).set_trans(Tween.TRANS_SINE)
	bob.tween_property(_boat, "rotation", -0.03, 0.9).set_trans(Tween.TRANS_SINE)

	# The race track at the bottom: a small boat moves toward the flag.
	var track := Panel.new()
	track.position = TRACK_RECT.position
	track.size = TRACK_RECT.size
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_theme_stylebox_override("panel", make_style(Color(1, 1, 1, 0.55), COL_POST, 3, 13))
	_root.add_child(track)
	var flag_pole := ColorRect.new()
	flag_pole.position = Vector2(TRACK_RECT.end.x + 14, TRACK_RECT.position.y - 50)
	flag_pole.size = Vector2(6, 80)
	flag_pole.color = COL_POST
	flag_pole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(flag_pole)
	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([Vector2(0, 0), Vector2(56, 18), Vector2(0, 36)])
	flag.color = Color("E2483D")
	flag.position = Vector2(TRACK_RECT.end.x + 20, TRACK_RECT.position.y - 50)
	_root.add_child(flag)
	_track_boat = _make_boat(0.32)
	_track_boat.position = Vector2(TRACK_RECT.position.x - 20, TRACK_RECT.position.y - 22)
	_root.add_child(_track_boat)

	var tip := make_bangla_label("শোনো, তারপর সেই অক্ষরের ঘাটে নৌকা নিয়ে যাও", 28, COL_DARK_GREEN)
	tip.position = Vector2(300, 112)
	tip.size = Vector2(1000, 50)
	tip.add_theme_constant_override("outline_size", 14)
	tip.add_theme_color_override("font_outline_color", Color("FFFBEA"))
	_root.add_child(tip)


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


func _add_rect(pos: Vector2, size_value: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = pos
	rect.size = size_value
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rect)
	return rect


## A simple nouka: dark hull, a curved bow and stern, a small sail.
func _make_boat(scale_value: float) -> Control:
	var boat := Control.new()
	boat.size = BOAT_SIZE
	boat.pivot_offset = BOAT_SIZE * 0.5
	boat.scale = Vector2(scale_value, scale_value)
	boat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hull := Polygon2D.new()
	hull.polygon = PackedVector2Array([
		Vector2(0, 40), Vector2(30, 52), Vector2(190, 52), Vector2(220, 40),
		Vector2(196, 86), Vector2(24, 86),
	])
	hull.color = Color("5B3A22")
	boat.add_child(hull)
	var rim := Polygon2D.new()
	rim.polygon = PackedVector2Array([Vector2(30, 52), Vector2(190, 52), Vector2(186, 60), Vector2(34, 60)])
	rim.color = Color("D9A441")
	boat.add_child(rim)
	var mast := Polygon2D.new()
	mast.polygon = PackedVector2Array([Vector2(106, -40), Vector2(112, -40), Vector2(112, 52), Vector2(106, 52)])
	mast.color = Color("3D2817")
	boat.add_child(mast)
	var sail := Polygon2D.new()
	sail.polygon = PackedVector2Array([Vector2(114, -36), Vector2(176, 40), Vector2(114, 40)])
	sail.color = Color("F3E6C4")
	boat.add_child(sail)
	return boat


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
		var style := make_style(COL_BOARD, COL_POST, 6, 18)
		var hover := make_style(Color("FFFDF0"), COL_GOLD, 6, 18)
		board.add_theme_stylebox_override("normal", style)
		board.add_theme_stylebox_override("hover", hover)
		board.add_theme_stylebox_override("pressed", hover)
		board.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		board.add_theme_stylebox_override("disabled", style)
		var label := make_arabic_label(letter_text(letter_id), 104, COL_DARK_GREEN)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		board.add_child(label)
		var center_x: float = 200.0 + gap * (float(i) + 0.5)
		board.position = Vector2(center_x - BOARD_SIZE.x * 0.5, GHAT_Y - BOARD_SIZE.y * 0.5)
		board.pressed.connect(_on_board_pressed.bind(i))
		# The landing place under the board (it is only drawn; the button is the board).
		var foot: Vector3 = _stage.call("ground_point", Vector2(center_x, 480.0), 0.0)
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
	var target := Vector2(board.position.x + BOARD_SIZE.x * 0.5, 540.0) - BOAT_SIZE * 0.5
	if _answer(_board_ids[index]):
		var tween := create_tween()
		tween.tween_property(_boat, "position", target, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(board, "scale", Vector2(1.15, 1.15), 0.15)
		tween.tween_property(board, "scale", Vector2.ONE, 0.15)
		tween.tween_callback(_advance_track)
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


func _advance_track() -> void:
	var step: float = TRACK_RECT.size.x / float(rounds_total)
	var x: float = TRACK_RECT.position.x - 20.0 + step * float(_round)
	var tween := create_tween()
	tween.tween_property(_track_boat, "position:x", x, 0.4).set_trans(Tween.TRANS_SINE)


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


func _restart() -> void:
	_track_boat.position.x = TRACK_RECT.position.x - 20.0
	super._restart()
