extends "res://scripts/learning/isles/mk_check.gd"
## ছোট্ট কারিগর (3.18) - on the bench lies a sail in three pieces. Every right answer brings one to its place, and the thread sews it on by itself. Then the child chooses what its sail
## shall bear: a sun, waves or stripes; the island remembers it (also for the great mill of 3.20).

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const SAILS := {"sun": preload("res://assets/premium/ui/play/T_IsleSailSun.webp"), "waves": preload("res://assets/premium/ui/play/T_IsleSailWaves.webp"), "stripes": preload("res://assets/premium/ui/play/T_IsleSailStripes.webp")}
var _sheet: Control
var _ink: Control
var _have := 0
var _part := 0.0
var _choice: Array[Tile] = []


func _ready() -> void:
	practice = true
	practice_line = "mk_sew"
	super._ready()
	game_title = "ছোট্ট কারিগর"


func _build_board() -> void:
	super._build_board()
	_sheet = Control.new()
	_sheet.position = Vector2(330, 236)
	_sheet.size = Vector2(1000, 640)
	_sheet.pivot_offset = _sheet.size * 0.5
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.visible = false
	var wood := StyleBoxFlat.new()
	wood.bg_color = Color("A8703E")
	wood.border_color = Color("6E4524")
	wood.set_border_width_all(12)
	wood.set_corner_radius_all(34)
	_ink = Control.new()
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(func() -> void:
		_ink.draw_style_box(wood, Rect2(0, 0, 1000, 630))
		for k in 5:
			_ink.draw_line(Vector2(24, 110 + 102 * k), Vector2(976, 110 + 102 * k), Color("94602F"), 5.0, true)
		_draw_sail())
	_sheet.add_child(_ink)
	board.add_child(_sheet)


## The three pieces: where each belongs, and from where it comes.
func _draw_sail() -> void:
	var top := Vector2(500, 60)
	var foot := [Vector2(190, 560), Vector2(390, 560), Vector2(620, 560), Vector2(810, 560)]
	for k in 3:
		var f := 1.0 if k < _have else (_part if k == _have else 0.0)
		var off: Vector2 = [Vector2(-150, 30), Vector2(0, 70), Vector2(150, 30)][k] * (1.0 - smoothstep(0.0, 0.5, f))
		var piece := PackedVector2Array([top + off, (foot[k] as Vector2) + off, (foot[k + 1] as Vector2) + off])
		_ink.draw_colored_polygon(piece, Color("FFF8E2") if f > 0.0 else Color(1, 1, 1, 0.28))
		piece.append(piece[0])
		_ink.draw_polyline(piece, Color(Color("2A7FC4"), 1.0 if f > 0.0 else 0.35), 7.0, true)
		if f > 0.5 and k > 0:                  # the thread runs down the seam
			var many := int(22.0 * (f - 0.5) * 2.0)
			for i in many:
				var p := top.lerp(foot[k], (i + 0.5) / 22.0)
				_ink.draw_line(p + Vector2(-11, -5), p + Vector2(11, 5), Color("E2483F"), 6.0, true)


func _right_one(_tile: Tile) -> void:
	await wait(0.8)
	board.move_child(_sheet, -1)
	_sheet.visible = true
	KidUI.pop_in(_sheet)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var grow := create_tween()
	grow.tween_method(func(f: float) -> void:
		_part = f
		_ink.queue_redraw(), 0.0, 1.0, 1.8)
	await grow.finished
	_have += 1
	_part = 0.0
	_ink.queue_redraw()
	if _round < rounds_total or not is_inside_tree():
		await wait(0.6)
		_sheet.visible = false
		return
	await _choose()


## Which pattern? There is no wrong one.
func _choose() -> void:
	_sheet.visible = false
	for one in board.get_children():
		if one != _sheet and one is CanvasItem:
			(one as CanvasItem).visible = false
	task("কোন নকশা চাও?")
	_doel.call("say", "mk_sew_choose", "", 3.0)
	for i in SailsIsle.DESIGNS.size():
		var kind := SailsIsle.DESIGNS[i]
		var tile := Tile.new().setup(SAILS[kind], Vector2(300, 300))
		tile.item = kind
		tile.put(Vector2(MID + (1 - i) * 350.0, 540))
		tile.pressed.connect(func() -> void:
			SailsIsle.choose(kind)
			tile.hop()
			joy(tile.middle())
			for other in _choice:
				if other != tile:
					other.create_tween().tween_property(other, "modulate:a", 0.0, 0.3)
			_choice.clear())
		board.add_child(tile)
		_choice.append(tile)
	while not _choice.is_empty() and is_inside_tree():
		await get_tree().process_frame
	await wait(1.4)


func right_move() -> Array:
	if not _choice.is_empty():
		return ["tap", _choice[1].middle(), Vector2.ZERO]
	return super.right_move()
