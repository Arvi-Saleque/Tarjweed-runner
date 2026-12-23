extends "res://scripts/ui/mini_games/mini_game.gd"
## আঙুলে আঁকো (draw with your finger) - a big faint letter on a slate. The
## letter plays, the child draws over it with a finger (or the mouse). When
## most of the letter is covered and the lines stay near it, it turns gold
## and the next letter comes. "মুছে ফেলো" wipes the slate; "পরের অক্ষর"
## skips. After each letter a small reminder: now write it in the copybook.
##
## The letter is drawn once into a SubViewport so its shape can be read as a
## coarse grid (MASK_CELLS x MASK_CELLS). If that read fails (some web
## browsers), any long enough drawing is accepted, so the child never gets
## stuck.

const SLATE_RECT := Rect2(500.0, 170.0, 600.0, 600.0)
const MASK_CELLS: int = 40
const BRUSH_WIDTH: float = 38.0
const NEED_COVER: float = 0.6
const MAX_OUTSIDE: float = 0.35
const FALLBACK_POINTS: int = 60
const COL_SLATE := Color("2F4A3A")
const COL_CHALK := Color("FFF4C9")
const COL_FAINT := Color(1.0, 1.0, 1.0, 0.28)

var _slate: Panel
var _canvas: Control
var _ghost: TextureRect
var _viewport: SubViewport
var _viewport_label: Label
var _lines: Array[Line2D] = []
var _drawing: Line2D
var _ink: PackedByteArray = PackedByteArray()
var _ink_count: int = 0
var _touched: PackedByteArray = PackedByteArray()
var _points_total: int = 0
var _points_outside: int = 0
var _mask_ready: bool = false
var _done_label: Label
var _round_token: int = 0


func _ready() -> void:
	game_title = "আঙুলে আঁকো"
	if not mission_mode:
		rounds_total = 5
	skill = Mastery.SKILL_PRACTICE
	super._ready()


func _choice_count() -> int:
	return 1


func _build_scene() -> void:
	# The maktab, as in the lesson before it; calm behind the slate.
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	load("res://scripts/learning/stage/stage_presets.gd").build(stage, "maktab")

	# Wooden frame and the slate.
	var frame := Panel.new()
	frame.position = SLATE_RECT.position - Vector2(26, 26)
	frame.size = SLATE_RECT.size + Vector2(52, 52)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", make_style(Color("8A5A35"), Color("5A3A20"), 4, 26))
	_root.add_child(frame)
	_slate = Panel.new()
	_slate.position = SLATE_RECT.position
	_slate.size = SLATE_RECT.size
	_slate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slate.add_theme_stylebox_override("panel", make_style(COL_SLATE, Color(0, 0, 0, 0), 0, 14))
	_root.add_child(_slate)

	# The letter is drawn into a small viewport; the slate shows it faintly.
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(int(SLATE_RECT.size.x), int(SLATE_RECT.size.y))
	_viewport.transparent_bg = true
	_viewport.disable_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	_viewport_label = make_arabic_label("", 420, Color.WHITE)
	_viewport_label.position = Vector2.ZERO
	_viewport_label.size = SLATE_RECT.size
	_viewport.add_child(_viewport_label)

	_ghost = TextureRect.new()
	_ghost.texture = _viewport.get_texture()
	_ghost.size = SLATE_RECT.size
	_ghost.modulate = COL_FAINT
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slate.add_child(_ghost)

	_canvas = Control.new()
	_canvas.size = SLATE_RECT.size
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.gui_input.connect(_on_canvas_input)
	_slate.add_child(_canvas)

	var wipe := make_button("মুছে ফেলো", 28, Vector2(240, 76))
	wipe.position = Vector2(190, 560)
	wipe.pressed.connect(_wipe)
	_root.add_child(wipe)
	var skip := make_button("পরের অক্ষর", 28, Vector2(240, 76))
	skip.position = Vector2(1170, 560)
	skip.pressed.connect(_skip)
	_root.add_child(skip)

	var tip := make_bangla_label("শোনো, তারপর আঙুল দিয়ে অক্ষরের উপর আঁকো", 28, COL_DARK_GREEN)
	tip.position = Vector2(300, 108)
	tip.size = Vector2(1000, 50)
	tip.add_theme_constant_override("outline_size", 14)
	tip.add_theme_color_override("font_outline_color", Color("FFFBEA"))
	_root.add_child(tip)

	_done_label = make_bangla_label("", 34, COL_DARK_GREEN)
	_done_label.position = Vector2(300, 806)
	_done_label.size = Vector2(1000, 60)
	_root.add_child(_done_label)


func _start_round(question: Dictionary) -> void:
	_round_token += 1
	_wipe()
	_done_label.text = ""
	_ghost.modulate = COL_FAINT
	_viewport_label.text = letter_text(str(question.get("correct", "")))
	_mask_ready = false
	_read_mask(_round_token)


## Waits for the viewport to draw the new letter, then reads its shape.
func _read_mask(token: int) -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_inside_tree() or token != _round_token:
		return
	_ink = PackedByteArray()
	_ink.resize(MASK_CELLS * MASK_CELLS)
	_ink.fill(0)
	_ink_count = 0
	var image: Image = _viewport.get_texture().get_image()
	if image == null or image.is_empty():
		return
	var cell := Vector2(float(image.get_width()) / MASK_CELLS, float(image.get_height()) / MASK_CELLS)
	for cy in MASK_CELLS:
		for cx in MASK_CELLS:
			# Three samples across each cell are enough at this size.
			var ink := false
			for sy in 3:
				for sx in 3:
					var px := int(cell.x * (float(cx) + (float(sx) + 0.5) / 3.0))
					var py := int(cell.y * (float(cy) + (float(sy) + 0.5) / 3.0))
					if image.get_pixel(px, py).a > 0.5:
						ink = true
			if ink:
				_ink[cy * MASK_CELLS + cx] = 1
				_ink_count += 1
	_mask_ready = _ink_count >= 8


func _on_canvas_input(event: InputEvent) -> void:
	if _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_drawing = Line2D.new()
			_drawing.width = BRUSH_WIDTH
			_drawing.default_color = COL_CHALK
			_drawing.joint_mode = Line2D.LINE_JOINT_ROUND
			_drawing.begin_cap_mode = Line2D.LINE_CAP_ROUND
			_drawing.end_cap_mode = Line2D.LINE_CAP_ROUND
			_canvas.add_child(_drawing)
			_lines.append(_drawing)
			_add_point(button.position)
		else:
			_drawing = null
			_check_done()
	elif event is InputEventMouseMotion and _drawing != null:
		var motion := event as InputEventMouseMotion
		if motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
			var count := _drawing.get_point_count()
			if count == 0 or _drawing.get_point_position(count - 1).distance_to(motion.position) > 6.0:
				_add_point(motion.position)


func _add_point(point: Vector2) -> void:
	_drawing.add_point(point)
	_points_total += 1
	var cell_size: float = SLATE_RECT.size.x / MASK_CELLS
	var cx := int(point.x / cell_size)
	var cy := int(point.y / cell_size)
	var reach := int(ceil(BRUSH_WIDTH * 0.5 / cell_size))
	var near_ink := false
	for y in range(cy - reach, cy + reach + 1):
		for x in range(cx - reach, cx + reach + 1):
			if x < 0 or y < 0 or x >= MASK_CELLS or y >= MASK_CELLS:
				continue
			var index := y * MASK_CELLS + x
			_touched[index] = 1
			if _mask_ready and _ink[index] == 1:
				near_ink = true
	if _mask_ready and not near_ink:
		_points_outside += 1


func _check_done() -> void:
	if _round_locked:
		return
	var good := false
	if _mask_ready:
		var covered: int = 0
		for i in _ink.size():
			if _ink[i] == 1 and _touched[i] == 1:
				covered += 1
		var cover: float = float(covered) / float(maxi(_ink_count, 1))
		var outside: float = float(_points_outside) / float(maxi(_points_total, 1))
		good = cover >= NEED_COVER and outside <= MAX_OUTSIDE
	else:
		good = _points_total >= FALLBACK_POINTS
	if not good:
		return
	_answer(str(_current.get("correct", "")))
	_done_label.text = "দারুণ! এবার খাতায়ও একবার লেখো"
	for line in _lines:
		line.default_color = COL_GOLD
	var tween := create_tween()
	tween.tween_property(_ghost, "modulate", Color(1.0, 0.85, 0.3, 0.6), 0.3)
	tween.tween_interval(1.6)
	tween.tween_callback(_round_done)


func _wipe() -> void:
	for line in _lines:
		if is_instance_valid(line):
			line.queue_free()
	_lines.clear()
	_drawing = null
	_touched = PackedByteArray()
	_touched.resize(MASK_CELLS * MASK_CELLS)
	_touched.fill(0)
	_points_total = 0
	_points_outside = 0


func _skip() -> void:
	if _round_locked:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_round_locked = true
	_round_done()
