extends "res://scripts/ui/mini_games/mini_game.gd"
## অক্ষর জোড়া (letter puzzle) - a letter plays and a wooden frame waits
## for it. The letter has been cut into a top and a bottom piece, mixed
## with a piece of another letter. The child taps a piece: a piece of the
## heard letter flies into its place; another letter's piece wiggles and
## goes back. With both pieces in, the whole letter shines and is said
## again. Tapping is enough (no exact dragging), and nothing is timed.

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
	func _draw() -> void:
		ActivityArt.glyph_centered(self, text, size * 0.5, FONT_SIZE, Color("1E5128"))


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
	var back := ColorRect.new()
	back.color = Color("F3E6C8")
	back.size = BASE_SIZE
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(back)
	var table := ColorRect.new()
	table.color = Color("B98451")
	table.position = Vector2(0, 560)
	table.size = Vector2(BASE_SIZE.x, 340)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(table)
	_frame = FrameArt.new()
	_frame.set("game", self)
	_frame.position = FRAME_POS
	_frame.size = GLYPH_BOX
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_frame)


func _half_size() -> Vector2:
	return Vector2(GLYPH_BOX.x * 0.5, GLYPH_BOX.y) if _wide else Vector2(GLYPH_BOX.x, GLYPH_BOX.y * 0.5)


func _half_offset(half: int) -> Vector2:
	return Vector2(GLYPH_BOX.x * 0.5 * float(half), 0) if _wide else Vector2(0, GLYPH_BOX.y * 0.5 * float(half))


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
	var card := ColorRect.new()
	card.color = Color(1, 0.99, 0.94, 0.95)
	card.size = half_size
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.add_child(card)
	var clip := Control.new()
	clip.clip_contents = true
	clip.size = half_size
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.add_child(clip)
	var glyph := GlyphDraw.new()
	glyph.text = letter_text(letter_id)
	glyph.size = GLYPH_BOX
	glyph.position = -_half_offset(half)
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(glyph)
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
		piece.pressed.connect(_on_piece.bind(i))
		_root.add_child(piece)
		_root.move_child(piece, _frame.get_index() + 1)
		_pieces.append(piece)
		_piece_info.append({"letter": str(entries[i][0]), "half": int(entries[i][1]), "placed": false,
			"home": piece.position})


func _on_piece(index: int) -> void:
	if _round_locked or bool(_piece_info[index]["placed"]):
		return
	var info := _piece_info[index]
	var piece := _pieces[index]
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
		done.tween_callback(func() -> void: ListenManager.play_letter_sound(correct_id))
		done.tween_interval(1.3)
		done.tween_callback(_round_done)


func _choice_control(letter_id: String) -> Control:
	for i in _pieces.size():
		if str(_piece_info[i]["letter"]) == letter_id and not bool(_piece_info[i]["placed"]):
			return _pieces[i]
	return null
