extends Control
## LetterMagic - "অক্ষর-জাদু" in a letter run.
##
## After three right answers in a row, the last letter grows in a soft glow
## and turns into its memory picture from the album (ب becomes the boat with
## a fish under it) for a moment with a short caption, then
## fades. It sits at the right edge, away from the lanes, takes no taps, and
## goes away at once when the next letter is called, so it never competes
## with listening.

const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")

const CARD_SIZE := Vector2(330, 400)
const PICTURE_SIZE := 250.0
const TOTAL_TIME := 2.8

var _letter_id: String = ""
var _glyph: String = ""
var _t: float = -1.0
var _caption: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	offset_left = -CARD_SIZE.x - 28.0
	offset_right = -28.0
	offset_top = -CARD_SIZE.y * 0.5 - 40.0
	offset_bottom = CARD_SIZE.y * 0.5 - 40.0
	# The panel under what is drawn here, a picture's golden rim over it.
	var panel := Kit.patch("panel", CARD_SIZE + Vector2(36, 40), Vector2(-18, -13))
	panel.show_behind_parent = true
	add_child(panel)
	add_child(Kit.rim(Rect2(Vector2((CARD_SIZE.x - PICTURE_SIZE) * 0.5, 30.0), Vector2(PICTURE_SIZE, PICTURE_SIZE)), 28.0, Color("E0A62B"), 4.0))
	_caption = Kit.label("", 28)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.add_theme_constant_override("line_spacing", -16)
	_caption.position = Vector2(20, CARD_SIZE.y - 112)
	_caption.size = Vector2(CARD_SIZE.x - 40, 96)
	add_child(_caption)
	pivot_offset = CARD_SIZE * 0.5
	visible = false
	set_process(false)


## Shows the magic for one letter (its album picture must exist).
func play(letter_id: String) -> void:
	if not LetterPictures.PICTURES.has(letter_id):
		return
	_letter_id = letter_id
	_glyph = str(ListenManager.get_letter(letter_id).get("letter", ""))
	_caption.text = Lang.f("জাদু! %s", LetterPictures.get_caption(letter_id))
	_caption.modulate.a = 0.0
	_t = 0.0
	modulate.a = 1.0
	visible = true
	set_process(true)


func is_playing() -> bool:
	return visible


## Hides it now (a new letter is being called, or the level ended).
func stop() -> void:
	if not visible:
		return
	_t = maxf(_t, TOTAL_TIME - 0.25)


func _process(delta: float) -> void:
	_t += delta
	if _t >= TOTAL_TIME:
		visible = false
		set_process(false)
		return
	modulate.a = clampf((TOTAL_TIME - _t) / 0.35, 0.0, 1.0)
	scale = Vector2.ONE * (0.9 + 0.1 * smoothstep(0.0, 0.3, _t))
	_caption.modulate.a = clampf((_t - 0.9) / 0.3, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	if _t < 0.0:
		return
	var center := Vector2(CARD_SIZE.x * 0.5, 30.0 + PICTURE_SIZE * 0.5)
	# Sparkles circling while the letter changes.
	for k in 8:
		var a := _t * 2.4 + TAU * float(k) / 8.0
		var r := PICTURE_SIZE * 0.55 + 8.0 * sin(_t * 6.0 + float(k))
		var sparkle_alpha := clampf(1.0 - absf(_t - 0.7) / 0.9, 0.0, 1.0)
		_sparkle(center + Vector2(cos(a), sin(a)) * r, 10.0, Color(1.0, 0.85, 0.3, sparkle_alpha))
	var morph := clampf((_t - 0.45) / 0.5, 0.0, 1.0)
	if morph > 0.0:
		var rect := Rect2(center - Vector2(PICTURE_SIZE, PICTURE_SIZE) * 0.5, Vector2(PICTURE_SIZE, PICTURE_SIZE))
		LetterPictures.draw_picture(self, _letter_id, rect)
		draw_rect(rect, Color(KidUI.COL_CREAM, 1.0 - morph))
	var glyph_alpha := 1.0 - morph
	if glyph_alpha > 0.0:
		var glow := clampf(_t / 0.45, 0.0, 1.0)
		draw_circle(center, PICTURE_SIZE * 0.42 * glow, Color(1.0, 0.95, 0.7, 0.8 * glyph_alpha))
		StoryArt.letter_glyph(self, _glyph, center, 150.0 * (0.6 + 0.4 * glow), Color(KidUI.COL_DARK_GREEN, glyph_alpha))


func _sparkle(at: Vector2, size_value: float, color: Color) -> void:
	if color.a <= 0.0:
		return
	draw_line(at - Vector2(size_value, 0), at + Vector2(size_value, 0), color, 3.0)
	draw_line(at - Vector2(0, size_value), at + Vector2(0, size_value), color, 3.0)
	draw_circle(at, size_value * 0.35, color)
