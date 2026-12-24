extends "res://scripts/ui/mini_games/mini_game.gd"
## অক্ষর জোড়া (letter puzzle) - a letter plays and a wooden frame waits
## for it. The letter has been cut into a top and a bottom piece, mixed
## with a piece of another letter. The child taps a piece: a piece of the
## heard letter flies into its place; another letter's piece wiggles and
## goes back. With both pieces in, the whole letter shines and is said
## again. A piece can be dragged into the frame (it snaps in like a magnet
## near its place) or simply tapped; nothing is timed. The frame stands on a
## table in a 3D village courtyard.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const MAGNET := 160.0
var _drag: int = -1
var _drag_grab: Vector2 = Vector2.ZERO
var _drag_moved: bool = false
var _skip: int = -1

const StoryArt = preload("res://scripts/story/story_art.gd")
const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const GLYPH_BOX := Vector2(300, 320)
const FONT_SIZE := 230
const FRAME_POS := Vector2(650, 150)

var _pieces: Array[Button] = []
var _wide: bool = false   # this round's letter is cut left / right
var _piece_info: Array[Dictionary] = []   # {"letter", "half"}
var _placed: int = 0
var _frame_glow: float = 0.0
var _frame: Control


## The whole letter drawn centred by its ink; a piece shows part of it.
class GlyphDraw extends Control:
	var text: String = ""
	var font_size: int = FONT_SIZE
	func _draw() -> void:
		ActivityArt.glyph_centered(self, text, size * 0.5, font_size, Color("1E5128"))


## The zigzag cut on one side of a piece.
class CutEdge extends Control:
	var side: int = 0   # 0 left, 1 top, 2 right, 3 bottom: the side that was cut
	func _draw() -> void:
		var pts := PackedVector2Array()
		var teeth := 9
		var along_x := side == 1 or side == 3
		var length := size.x if along_x else size.y
		for i in teeth * 2 + 1:
			var f := float(i) / float(teeth * 2) * length
			var d := 7.0 if i % 2 == 1 else 0.0
			match side:
				0: pts.append(Vector2(d, f))
				1: pts.append(Vector2(f, d))
				2: pts.append(Vector2(size.x - d, f))
				_: pts.append(Vector2(f, size.y - d))
		draw_polyline(pts, Color("C9A867"), 3.0, true)


class FrameArt extends Control:
	var game: Object
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		draw_rect(rect.grow(16), StoryArt.WOOD)
		draw_rect(rect, Color("FFF7DE"))
		ActivityArt.dashed_rect(self, rect.grow(-8), Color("C9A867"), 4.0)
		if bool(game.get("_wide")) if game else false:
			draw_line(Vector2(size.x * 0.5, 8), Vector2(size.x * 0.5, size.y - 8), Color("C9A867", 0.6), 3.0)
		else:
			draw_line(Vector2(8, size.y * 0.5), Vector2(size.x - 8, size.y * 0.5), Color("C9A867", 0.6), 3.0)
		var glow := float(game.get("_frame_glow")) if game else 0.0
		if glow > 0.0:
			draw_rect(rect, Color(1, 0.9, 0.4, 0.25 * glow))


func _ready() -> void:
	if game_title.is_empty():
		game_title = "অক্ষর জোড়া"
	if not mission_mode:
		rounds_total = 5
	super._ready()


func _build_scene() -> void:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	StagePresets.build(stage, "maktab")
	var table := Panel.new()
	var wood := StyleBoxFlat.new()
	wood.bg_color = Color("B98451")
	wood.border_color = Color("8A5E36")
	wood.set_border_width_all(6)
	wood.set_corner_radius_all(26)
	wood.shadow_color = Color(0, 0, 0, 0.25)
	wood.shadow_size = 14
	table.add_theme_stylebox_override("panel", wood)
	table.position = Vector2(60, 540)
	table.size = Vector2(BASE_SIZE.x - 120, 330)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(table)
	_frame = FrameArt.new()
	_frame.set("game", self)
	_frame.position = FRAME_POS
	_frame.size = GLYPH_BOX
	_frame.pivot_offset = GLYPH_BOX * 0.5
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_frame)


func _half_size() -> Vector2:
	return Vector2(GLYPH_BOX.x * 0.5, GLYPH_BOX.y) if _wide else Vector2(GLYPH_BOX.x, GLYPH_BOX.y * 0.5)


func _half_offset(half: int) -> Vector2:
	return Vector2(GLYPH_BOX.x * 0.5 * float(half), 0) if _wide else Vector2(0, GLYPH_BOX.y * 0.5 * float(half))


## The biggest font size at which the letter's ink stays well inside the
## card (wide letters like س ش ص are drawn a little smaller).
func _fit_size(letter_id: String) -> int:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := ActivityArt.glyph_ink(letter_text(letter_id), font, FONT_SIZE)
	if ink.size.x <= 0.0 or ink.size.y <= 0.0:
		return FONT_SIZE
	var fit := minf((GLYPH_BOX.x - 70.0) / ink.size.x, (GLYPH_BOX.y - 70.0) / ink.size.y)
	return int(float(FONT_SIZE) * minf(1.0, fit))


## A piece: a clipped window onto the letter, one half.
func _make_piece(letter_id: String, half: int) -> Button:
	var piece := Button.new()
	piece.flat = true
	piece.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		piece.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	var half_size := _half_size()
	piece.size = half_size
	piece.pivot_offset = half_size * 0.5
	var card := Panel.new()
	var face := StyleBoxFlat.new()
	face.bg_color = Color(1, 0.99, 0.94, 0.97)
	face.border_color = Color("C9A867")
	face.set_border_width_all(3)
	face.set_corner_radius_all(14)
	face.shadow_color = Color(0, 0, 0, 0.2)
	face.shadow_size = 6
	face.shadow_offset = Vector2(0, 4)
	card.add_theme_stylebox_override("panel", face)
	card.size = half_size
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.add_child(card)
	# The ink is clipped a little inside the card's border, so no stroke
	# ever runs over the card's edge.
	var inset := 7.0
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(inset, inset)
	clip.size = half_size - Vector2(inset, inset) * 2.0
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.add_child(clip)
	var glyph := GlyphDraw.new()
	glyph.text = letter_text(letter_id)
	glyph.font_size = _fit_size(letter_id)
	glyph.size = GLYPH_BOX
	glyph.position = -_half_offset(half) - Vector2(inset, inset)
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(glyph)
	# A torn edge on the cut side shows it is half of a letter.
	var edge := CutEdge.new()
	edge.size = half_size
	edge.side = (2 if half == 0 else 0) if _wide else (3 if half == 0 else 1)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.add_child(edge)
	return piece


func _start_round(question: Dictionary) -> void:
	for piece in _pieces:
		piece.queue_free()
	_pieces.clear()
	_piece_info.clear()
	_placed = 0
	_frame_glow = 0.0
	var correct_id := str(question.get("correct", ""))
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := ActivityArt.glyph_ink(letter_text(correct_id), font, FONT_SIZE)
	_wide = ink.size.x > ink.size.y * 1.15
	var entries: Array = [[correct_id, 0], [correct_id, 1]]
	# Other letters' pieces: never from the same look-alike family (their
	# halves can look the same, which would not be fair).
	var family := Mastery.confusable(correct_id)
	var others: Array[String] = _pool.duplicate()
	for entry: Dictionary in ListenManager.get_all_letters():
		if not others.has(str(entry["id"])):
			others.append(str(entry["id"]))
	others.shuffle()
	var extra: int = clampi(_choice_count() - 1, 1, 2)
	for other in others:
		if extra <= 0:
			break
		if other == correct_id or family.has(other):
			continue
		entries.append([other, randi() % 2])
		extra -= 1
	entries.shuffle()
	var piece_w := _half_size().x
	var gap := (BASE_SIZE.x - float(entries.size()) * piece_w) / float(entries.size() + 1)
	for i in entries.size():
		var piece := _make_piece(str(entries[i][0]), int(entries[i][1]))
		piece.position = Vector2(gap + (piece_w + gap) * float(i), (560.0 if _wide else 640.0) + 20.0 * float(i % 2))
		piece.rotation = randf_range(-0.12, 0.12)
		piece.pressed.connect(_on_piece_pressed.bind(i))
		piece.gui_input.connect(_on_piece_gui.bind(i))
		_root.add_child(piece)
		_root.move_child(piece, _frame.get_index() + 1)
		_pieces.append(piece)
		_piece_info.append({"letter": str(entries[i][0]), "half": int(entries[i][1]), "placed": false,
			"home": piece.position})


func _on_piece_pressed(index: int) -> void:
	if _skip == index:
		_skip = -1
		return
	_on_piece(index)


func _on_piece_gui(event: InputEvent, index: int) -> void:
	if _round_locked or index >= _pieces.size() or bool(_piece_info[index]["placed"]):
		return
	var piece := _pieces[index]
	var to_root := _root.get_global_transform().affine_inverse()
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_drag = index
			_drag_grab = to_root * button.global_position - piece.position
			_drag_moved = false
		elif _drag == index:
			_drag = -1
			if _drag_moved:
				_skip = index
				piece.z_index = 0
				var slot := FRAME_POS + _half_offset(int(_piece_info[index]["half"]))
				if (piece.position + piece.size * 0.5).distance_to(slot + piece.size * 0.5) < MAGNET or Rect2(FRAME_POS, GLYPH_BOX).grow(40).has_point(piece.position + piece.size * 0.5):
					_on_piece(index)
				else:
					create_tween().tween_property(piece, "position", _piece_info[index]["home"], 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif event is InputEventMouseMotion and _drag == index:
		var p := to_root * (event as InputEventMouseMotion).global_position - _drag_grab
		if not _drag_moved and p.distance_to(piece.position) > 14.0:
			_drag_moved = true
			piece.z_index = 10
		if _drag_moved:
			piece.position = p
			piece.rotation = 0.0


func _on_piece(index: int) -> void:
	if _round_locked or bool(_piece_info[index]["placed"]):
		return
	var info := _piece_info[index]
	var piece := _pieces[index]
	if _too_early():
		create_tween().tween_property(piece, "position", info["home"], 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	var correct_id := str(_current.get("correct", ""))
	if str(info["letter"]) != correct_id:
		_answer(str(info["letter"]))
		var tween := create_tween()
		tween.tween_property(piece, "position", piece.position + Vector2(0, -60), 0.15)
		tween.tween_property(piece, "rotation", 0.2, 0.08)
		tween.tween_property(piece, "rotation", -0.2, 0.12)
		tween.tween_property(piece, "position", info["home"], 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		return
	info["placed"] = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var slot := FRAME_POS + _half_offset(int(info["half"]))
	var fly := create_tween().set_parallel(true)
	fly.tween_property(piece, "position", slot, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fly.tween_property(piece, "rotation", 0.0, 0.4)
	_placed += 1
	if _placed >= 2:
		_answer(correct_id)
		var done := create_tween()
		done.tween_interval(0.45)
		done.tween_property(self, "_frame_glow", 1.0, 0.3)
		done.tween_property(_frame, "scale", Vector2(1.08, 1.08), 0.15)
		done.tween_property(_frame, "scale", Vector2.ONE, 0.2)
		done.tween_callback(func() -> void: ListenManager.play_letter_sound(correct_id))
		done.tween_interval(1.3)
		done.tween_callback(_round_done)


func _choice_control(letter_id: String) -> Control:
	for i in _pieces.size():
		if str(_piece_info[i]["letter"]) == letter_id and not bool(_piece_info[i]["placed"]):
			return _pieces[i]
	return null
