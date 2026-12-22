extends Control
## LetterCard - one new letter as a thick, soft paper card (premium
## prototype): rounded, lifted off the page with a soft shadow, a coloured
## tab with a speaker at the top, and the letter big in dark ink.
##
## present() is the demonstration: the card lifts, sound rings spread from
## the speaker, and the letter is written in again from right to left (the
## way Arabic is written) with a small golden pen light at the ink's edge.
## The card is only a picture: the mission screen's Button around it takes
## the taps and plays Doel's line and the letter's sound.

const D = preload("res://scripts/ui/premium/soft_draw.gd")

var glyph: String = ""
var rim: Color = Color("2FA35A")
var font_size: int = 170
var t: float = 0.0
var lift: float = 0.0
var reveal: float = 1.0
var _rings: float = 0.0
var _clip: Control
var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clip)
	_label = Label.new()
	_label.name = "Letter"
	_label.text = glyph
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if UITheme.font_arabic:
		_label.add_theme_font_override("font", UITheme.font_arabic)
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", Color("1E3A2A"))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(_label)
	resized.connect(_layout)
	_layout()


## Shrinks the letter to fit (two-letter openings, long words).
func fit_font() -> void:
	var face: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var wide := face.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	if wide > size.x * 0.8:
		font_size = int(float(font_size) * size.x * 0.8 / wide)
		if _label:
			_label.add_theme_font_size_override("font_size", font_size)


func _body() -> Rect2:
	return Rect2(Vector2(0, -lift), Vector2(size.x, size.y - 10.0))


func _layout() -> void:
	if _clip == null:
		return
	var body := _body()
	var inner := Rect2(body.position + Vector2(10, size.y * 0.16), Vector2(body.size.x - 20, body.size.y - size.y * 0.16 - 12))
	var w := inner.size.x * clampf(reveal, 0.0, 1.0)
	_clip.position = Vector2(inner.end.x - w, inner.position.y)
	_clip.size = Vector2(w, inner.size.y)
	_label.position = Vector2(inner.position.x - _clip.position.x, 0)
	_label.size = inner.size


## The demonstration: lift, sound rings, write the letter in again.
func present() -> void:
	var tween := create_tween()
	tween.tween_property(self, "lift", 18.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "reveal", 0.0, 0.12)
	tween.tween_property(self, "reveal", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "lift", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	_rings = 2.2


func _process(delta: float) -> void:
	t += delta
	_rings = maxf(0.0, _rings - delta)
	_layout()
	queue_redraw()


func _draw() -> void:
	var body := _body()
	var r := int(minf(size.x, size.y) * 0.16)
	# Soft shadow that grows as the card lifts.
	for k in 5:
		var f := float(k) / 4.0
		var spread := 4.0 + 10.0 * f + lift * 0.6
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.05, 0.12, 0.05, (0.10 - 0.016 * float(k)) * (1.0 - lift / 60.0))
		box.set_corner_radius_all(r + int(spread))
		box.anti_aliasing = true
		draw_style_box(box, Rect2(Vector2(-spread * 0.5, 8.0 + spread * 0.3), size + Vector2(spread, spread * 0.4 - 10.0)))
	# Thick paper: a darker edge under a cream face.
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color("E7D9B8")
	edge.set_corner_radius_all(r)
	edge.anti_aliasing = true
	draw_style_box(edge, Rect2(body.position + Vector2(0, 8), body.size))
	var face := StyleBoxFlat.new()
	face.bg_color = Color("FFFCF2")
	face.set_corner_radius_all(r)
	face.anti_aliasing = true
	draw_style_box(face, body)
	# The coloured tab along the top.
	var tab := StyleBoxFlat.new()
	tab.bg_color = rim
	tab.corner_radius_top_left = r
	tab.corner_radius_top_right = r
	tab.anti_aliasing = true
	draw_style_box(tab, Rect2(body.position, Vector2(body.size.x, size.y * 0.13)))
	draw_rect(Rect2(body.position + Vector2(r * 0.6, size.y * 0.035), Vector2(body.size.x - r * 1.2, 5)), Color(1, 1, 1, 0.35))
	# Faint guide lines like a copybook.
	for k in 2:
		var y := body.position.y + size.y * (0.42 + 0.3 * float(k))
		draw_line(Vector2(body.position.x + 22, y), Vector2(body.end.x - 22, y), Color(rim, 0.13), 2.0, true)
	# The speaker in the tab, with rings while the sound plays.
	var sp := Vector2(body.end.x - size.y * 0.1, body.position.y + size.y * 0.065)
	var sr := size.y * 0.055
	draw_circle(sp, sr * 1.25, Color.WHITE, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([sp + Vector2(-sr * 0.6, -sr * 0.3), sp + Vector2(-sr * 0.2, -sr * 0.3),
		sp + Vector2(sr * 0.25, -sr * 0.7), sp + Vector2(sr * 0.25, sr * 0.7), sp + Vector2(-sr * 0.2, sr * 0.3), sp + Vector2(-sr * 0.6, sr * 0.3)]), rim.darkened(0.2))
	if _rings > 0.0:
		for k in 3:
			var f := fmod(t * 1.4 + float(k) / 3.0, 1.0)
			draw_arc(sp, sr * (1.3 + 1.6 * f), -0.9, 0.9, 12, Color(rim.lightened(0.3), (1.0 - f) * minf(1.0, _rings)), 4.0, true)
	# The golden pen light at the edge of the ink while it is written.
	if reveal > 0.02 and reveal < 0.98:
		var inner_x := body.position.x + 10.0 + (body.size.x - 20.0) * (1.0 - reveal)
		var y := body.position.y + size.y * 0.55 + sin(t * 9.0) * size.y * 0.12
		draw_circle(Vector2(inner_x, y), 14.0, Color(1.0, 0.85, 0.3, 0.35), true, -1.0, true)
		draw_circle(Vector2(inner_x, y), 6.0, Color(1.0, 0.95, 0.6, 0.95), true, -1.0, true)
