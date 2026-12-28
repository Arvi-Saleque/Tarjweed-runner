extends Control
## StarLetter - a letter among the stars, as the child joined it in 2.13: the stars stand along the way of the pen (the strokes the writing games use), a golden line runs
## from one to the next, and then the letter itself lights up exactly over them, as the font draws it. Nobody has to touch anything.

const Sand = preload("res://scripts/learning/activities/sand_trace.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")

## 0 only stars, 1 all are joined; and how much of the letter is seen.
var joined := 0.0:
	set(v):
		joined = v
		queue_redraw()
var lit := 0.0:
	set(v):
		lit = v
		if _letter:
			_letter.modulate.a = v
		queue_redraw()
var _lines: Array[PackedVector2Array] = []
var _letter: Label
var _t := 0.0


func setup(id: String, box: Vector2) -> Control:
	size = box
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text := str(ListenManager.get_letter(id).get("letter", ""))
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink: Rect2 = LessonCard.ink_of(font, text, 100)
	var k := minf(box.x / ink.size.x, box.y / ink.size.y)
	var at := (box - ink.size * k) * 0.5
	for line in Sand.strokes_of(id):
		var out := PackedVector2Array()
		for p in line:
			out.append(at + p * ink.size * k)
		_lines.append(out)
	_letter = Label.new()
	_letter.text = text
	_letter.text_direction = Control.TEXT_DIRECTION_RTL
	_letter.add_theme_font_override("font", font)
	_letter.add_theme_font_size_override("font_size", int(100.0 * k))
	_letter.add_theme_color_override("font_color", Color("FFE9A0"))
	_letter.position = at - ink.position * k
	_letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter.modulate.a = 0.0
	add_child(_letter)
	return self


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## A light that fades out softly to nothing (one small picture for all of them: no rim is seen, and it costs one draw).
static var _soft: GradientTexture2D


static func soft() -> GradientTexture2D:
	if _soft == null:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.18, 0.45, 0.72, 1.0])
		ramp.colors = PackedColorArray([Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.52), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.035), Color(1, 1, 1, 0.0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = ramp
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = 96
		_soft.height = 96
	return _soft


func _light(at: Vector2, r: float, color: Color) -> void:
	draw_texture_rect(soft(), Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, color)


func _draw() -> void:
	var fade := 1.0 - lit
	if lit > 0.0:                            # round the whole letter only a breath of light, along its own way
		for line in _lines:
			for i in range(0, line.size(), 3):
				_light(line[i], 46.0, Color(1.0, 0.86, 0.50, (0.075 + 0.02 * sin(_t * 1.4 + i)) * lit))
	for line in _lines:
		var many := int(joined * (line.size() - 1))
		if many > 0:
			var done := line.slice(0, many + 1)
			for one: Array in [[15.0, 0.07], [9.0, 0.13], [4.0, 0.95]]:      # a thin golden stroke with a soft edge
				draw_polyline(done, Color(1.0, 0.86, 0.50, one[1] * fade), one[0], true)
			if joined < 1.0:                 # the point of the pen
				_light(done[-1], 34.0, Color(1.0, 0.94, 0.72, 0.9))
		for i in range(0, line.size(), 5):
			var on := i <= many and joined > 0.0
			var beat := 0.5 + 0.5 * sin(_t * (1.7 + 0.23 * (i % 7)) + i * 1.9)       # (every star shimmers in its own time)
			var r := (9.0 + 3.0 * beat) if on else (6.0 + 1.6 * beat)
			_light(line[i], r * (3.6 if on else 2.6), Color(1.0, 0.88, 0.52, (0.45 + 0.40 * beat) * fade) if on else Color(0.78, 0.86, 1.0, 0.35 + 0.25 * beat))
			var star := PackedVector2Array()
			for k in 8:                      # four fine points
				star.append(line[i] + Vector2.from_angle(-PI * 0.5 + PI * k / 4.0) * (r * 1.25 if k % 2 == 0 else r * 0.34))
			draw_colored_polygon(star, Color(1.0, 0.95, 0.76, fade) if on else Color(0.90, 0.94, 1.0, 0.70 + 0.30 * beat))
