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


func _draw() -> void:
	var fade := 1.0 - lit
	for line in _lines:
		var many := int(joined * (line.size() - 1))
		if many > 0:
			draw_polyline(line.slice(0, many + 1), Color(1.0, 0.80, 0.30, 0.28 * fade), 22.0, true)
			draw_polyline(line.slice(0, many + 1), Color(1.0, 0.92, 0.60, fade), 7.0, true)
		for i in range(0, line.size(), 5):
			var on := i <= many and joined > 0.0
			var r := (13.0 if on else 8.0) * (1.0 + 0.16 * sin(_t * 3.0 + i))
			if on:
				draw_circle(line[i], r * 2.1, Color(1.0, 0.88, 0.45, 0.22 * fade), true, -1.0, true)
			var star := PackedVector2Array()
			for k in 10:
				star.append(line[i] + Vector2.from_angle(-PI * 0.5 + PI * k / 5.0) * (r if k % 2 == 0 else r * 0.48))
			draw_colored_polygon(star, Color(1.0, 0.86, 0.42, fade) if on else Color(0.86, 0.91, 1.0, 0.9 * fade))
