extends "res://scripts/ui/mini_games/mini_game.gd"
## নৌকা বাইচ (boat race) - a little boat on a village river. Each round a
## letter plays and a few ghats (river steps) show letter signboards. The
## child taps the ghat with that letter; the boat rows there and moves one
## step along the race track to the finish flag. A wrong ghat: the boat
## bumps back gently and the right signboard glows. No timer.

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
var _boards: Array[Button] = []
var _board_ids: Array[String] = []
var _track_boat: Control
var _waves: Array[ColorRect] = []


func _ready() -> void:
	game_title = "নৌকা বাইচ"
	rounds_total = 8
	super._ready()


func _build_scene() -> void:
	_add_rect(Vector2.ZERO, Vector2(BASE_SIZE.x, 260), COL_SKY)
	_add_rect(Vector2(0, 200), Vector2(BASE_SIZE.x, 120), COL_FIELD)
	_add_rect(Vector2(0, 300), Vector2(BASE_SIZE.x, 200), COL_BANK)
	_add_rect(Vector2(0, 480), Vector2(BASE_SIZE.x, 300), COL_RIVER)
	_add_rect(Vector2(0, 760), Vector2(BASE_SIZE.x, 140), COL_FIELD)

	# A sun and a few palm-like trees on the far bank.
	var sun := Panel.new()
	sun.position = Vector2(1360, 110)
	sun.size = Vector2(90, 90)
	sun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sun.add_theme_stylebox_override("panel", make_style(Color("FFD75E"), Color(0, 0, 0, 0), 0, 45))
	_root.add_child(sun)
	for i in 6:
		var x: float = 80.0 + 280.0 * float(i)
		_add_rect(Vector2(x, 160), Vector2(14, 90), Color("7A5230"))
		var crown := Panel.new()
		crown.position = Vector2(x - 40, 130)
		crown.size = Vector2(94, 50)
		crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crown.add_theme_stylebox_override("panel", make_style(Color("3C8D3F"), Color(0, 0, 0, 0), 0, 25))
		_root.add_child(crown)

	# Gentle ripples on the water.
	for i in 14:
		var wave := ColorRect.new()
		wave.size = Vector2(randf_range(60, 120), 5)
		wave.position = Vector2(randf_range(0, BASE_SIZE.x), randf_range(500, 750))
		wave.color = COL_RIVER_LIGHT
		wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(wave)
		_waves.append(wave)
		var drift := create_tween().set_loops()
		drift.tween_property(wave, "position:x", wave.position.x + 40.0, randf_range(1.6, 2.6)).set_trans(Tween.TRANS_SINE)
		drift.tween_property(wave, "position:x", wave.position.x, randf_range(1.6, 2.6)).set_trans(Tween.TRANS_SINE)

	_boat = _make_boat(1.0)
	_boat.position = BOAT_HOME - BOAT_SIZE * 0.5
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
	_root.add_child(tip)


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
		# Two posts under each signboard, standing on the ghat steps.
		var steps := ColorRect.new()
		steps.position = Vector2(center_x - 80, 455)
		steps.size = Vector2(160, 34)
		steps.color = Color("B5654A")
		steps.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.set_meta("steps", steps)
		_root.add_child(steps)
		var post := ColorRect.new()
		post.position = Vector2(center_x - 5, GHAT_Y + BOARD_SIZE.y * 0.5)
		post.size = Vector2(10, 455 - GHAT_Y - BOARD_SIZE.y * 0.5)
		post.color = COL_POST
		post.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.set_meta("post", post)
		_root.add_child(post)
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
	var board: Button = _boards[index]
	var target := Vector2(board.position.x + BOARD_SIZE.x * 0.5, 540.0) - BOAT_SIZE * 0.5
	if _answer(_board_ids[index]):
		var tween := create_tween()
		tween.tween_property(_boat, "position", target, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(board, "scale", Vector2(1.15, 1.15), 0.15)
		tween.tween_property(board, "scale", Vector2.ONE, 0.15)
		tween.tween_callback(_advance_track)
		tween.tween_interval(0.6)
		tween.tween_callback(_round_done)
		return
	# Wrong ghat: the boat sets off, bumps back, and the right board glows.
	board.modulate = Color(0.75, 0.75, 0.75, 0.85)
	var halfway := BOAT_HOME - BOAT_SIZE * 0.5 + (target - (BOAT_HOME - BOAT_SIZE * 0.5)) * 0.4
	var bump := create_tween()
	bump.tween_property(_boat, "position", halfway, 0.35).set_trans(Tween.TRANS_SINE)
	bump.tween_property(_boat, "position", BOAT_HOME - BOAT_SIZE * 0.5, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	var right_index: int = _board_ids.find(str(_current.get("correct", "")))
	if right_index >= 0:
		var right_board: Button = _boards[right_index]
		var glow := create_tween().set_loops(3)
		glow.tween_property(right_board, "scale", Vector2(1.14, 1.14), 0.3)
		glow.tween_property(right_board, "scale", Vector2.ONE, 0.3)


func _advance_track() -> void:
	var step: float = TRACK_RECT.size.x / float(rounds_total)
	var x: float = TRACK_RECT.position.x - 20.0 + step * float(_round)
	var tween := create_tween()
	tween.tween_property(_track_boat, "position:x", x, 0.4).set_trans(Tween.TRANS_SINE)


func _clear_boards() -> void:
	for board in _boards:
		if is_instance_valid(board):
			for key in ["steps", "post"]:
				if board.has_meta(key):
					var part: Node = board.get_meta(key)
					if is_instance_valid(part):
						part.queue_free()
			board.queue_free()
	_boards.clear()
	_board_ids.clear()


func _restart() -> void:
	_track_boat.position.x = TRACK_RECT.position.x - 20.0
	super._restart()
