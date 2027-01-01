extends Control
## MkWord - one murakkab, large, that can come apart: the joined writing is cut exactly where one letter ends and the next begins (the font's own
## glyphs), so every letter can shine, be touched or move away by itself; on its way out it takes the shape it has alone.
## k 0: joined, 1: apart. The font does the joining; nothing is drawn by hand.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const INK := Color("2B2320")
const SHINE := Color("0E8F6B")
const PAD := 0.35                        # how much of a font size a letter may reach over its own end

## The names of Allah among the murakkab (الله لله سميع لطيف حميد عليم عزيز مهيمن): their letters shine and are named one by one, but the name itself never comes apart.
const WHOLE := ["mk_17_1_1", "mk_16_7_2", "mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4", "mk_17_7_2", "mk_18_3_3"]

## A letter of it was touched (0 = the first one read, the right one).
signal touched(i: int)

var item: String = ""
var letters: Array[String] = []
var big := 200
var gap := 250.0                         # between two letters when apart
var k := 0.0
var _line: TextLine
var _spans: Array[Vector2] = []          # from .. to of every letter in the writing, on its own scale
var _pieces: Array[Control] = []
var _alone: Array[Label] = []
var _broad := 1.0                        # the broadest letter, standing alone
var _middle := Vector2.ZERO              # of the ink
var _hue: Array[Color] = []


class Piece extends Control:
	var line: TextLine
	var from := Vector2.ZERO
	var hue := INK
	func _draw() -> void:
		line.draw(get_canvas_item(), -from, hue)


## `room`: the ink fits into it.
func setup(id: String, room: Vector2, most: float = 420.0, hue: Color = INK) -> Control:
	item = id
	letters = Murakkab.letters(id)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = room
	pivot_offset = room * 0.5
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var written := Murakkab.text(id)
	var ink := LessonCard.ink_of(font, written, 100)
	big = int(minf(most, 100.0 * minf(room.x / maxf(1.0, ink.size.x), room.y / maxf(1.0, ink.size.y))))
	_middle = LessonCard.ink_of(font, written, big).get_center()
	_line = TextLine.new()
	_line.direction = TextServer.DIRECTION_RTL
	_line.add_string(written, font, big)
	_spans = spans(_line, letters.size(), written)
	var tall := _line.get_size().y
	for i in letters.size():
		var piece := Piece.new()
		piece.line = _line
		piece.hue = hue
		_hue.append(hue)
		piece.clip_contents = true
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var left := _spans[i].x - (PAD * big if i == letters.size() - 1 else 1.0)       # (a hair under its neighbour: no seam)
		var right := _spans[i].y + (PAD * big if i == 0 else 0.0)
		piece.from = Vector2(left, -0.35 * tall)
		piece.size = Vector2(right - left, tall * 1.7)
		add_child(piece)
		_pieces.append(piece)
		var alone := Label.new()
		alone.text = Murakkab.sign_of(letters[i])
		alone.text_direction = Control.TEXT_DIRECTION_RTL
		alone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		alone.add_theme_font_override("font", font)
		alone.add_theme_font_size_override("font_size", big)
		alone.add_theme_color_override("font_color", hue)
		var own := LessonCard.ink_of(font, alone.text, big)
		alone.set_meta("mid", own.get_center())
		_broad = maxf(_broad, own.size.x)
		add_child(alone)
		_alone.append(alone)
	set_apart(0.0)
	return self


## Where every letter begins and ends in a shaped line, in reading order (a ligature is shared out evenly).
static func spans(line: TextLine, count: int, written: String = "") -> Array[Vector2]:
	var owner: Array[int] = []           # (which letter a sign of the writing belongs to: a zabar to the one before it)
	for c in written:
		owner.append(0 if owner.is_empty() else (owner[-1] if c == Murakkab.MARK else owner[-1] + 1))
	var out: Array[Vector2] = []
	for i in count:
		out.append(Vector2(INF, -INF))
	var x := 0.0
	for glyph: Dictionary in TextServerManager.get_primary_interface().shaped_text_get_glyphs(line.get_rid()):
		var wide := float(glyph["advance"]) * int(glyph["repeat"])
		var first := int(glyph["start"])
		var last := maxi(first, int(glyph["end"]) - 1)
		if last < owner.size():
			first = owner[first]
			last = owner[last]
		var a := clampi(first, 0, count - 1)
		var b := clampi(last, a, count - 1)
		if wide > 0.0:
			for i in range(a, b + 1):        # (right to left: the first letter of a ligature has its right part)
				var part := wide / float(b - a + 1)
				var from := x + part * float(b - i)
				out[i] = Vector2(minf(out[i].x, from), maxf(out[i].y, from + part))
		x += wide
	return out


func set_apart(f: float) -> void:
	k = clampf(f, 0.0, 1.0) if not WHOLE.has(item) else 0.0
	var n := letters.size()
	var mid := size * 0.5
	var small := lerpf(1.0, minf(1.0, gap * 0.84 / _broad), k)      # (five and more: apart they still do not touch each other)
	for i in n:
		var home := Vector2((_spans[i].x + _spans[i].y) * 0.5 - _middle.x, 0.0)
		var away := Vector2(((n - 1) * 0.5 - i) * gap, 0.0)
		var at := mid + home.lerp(away, k)
		var own := Vector2((_spans[i].x + _spans[i].y) * 0.5, _middle.y)     # the letter's place in the writing
		_pieces[i].position = at - (own - _pieces[i].from)
		_pieces[i].modulate.a = 1.0 - smoothstep(0.35, 0.7, k)
		_pieces[i].visible = k < 0.7
		_alone[i].scale = Vector2.ONE * small
		_alone[i].position = at - (_alone[i].get_meta("mid") as Vector2) * small
		_alone[i].modulate.a = smoothstep(0.35, 0.7, k)
		_alone[i].visible = k > 0.35


func apart(seconds: float = 0.7) -> Tween:
	var go := create_tween()
	go.tween_method(set_apart, k, 1.0, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return go


func join(seconds: float = 0.6) -> Tween:
	var go := create_tween()
	go.tween_method(set_apart, k, 0.0, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	return go


## Letter i in this colour, the others in theirs.
func paint(i: int, hue: Color) -> void:
	_hue[i] = hue
	(_pieces[i] as Piece).hue = hue
	_pieces[i].queue_redraw()
	_alone[i].add_theme_color_override("font_color", hue)


func show_letter(i: int, yes: bool) -> void:
	_pieces[i].self_modulate.a = 1.0 if yes else 0.0
	_alone[i].self_modulate.a = 1.0 if yes else 0.0


## The middle of letter i, in this control.
func middle_of(i: int) -> Vector2:
	var n := letters.size()
	var home := Vector2((_spans[i].x + _spans[i].y) * 0.5 - _middle.x, 0.0)
	return size * 0.5 + home.lerp(Vector2(((n - 1) * 0.5 - i) * gap, 0.0), k)


## Which letter lies under `at` (in this control), -1: none.
func letter_at(at: Vector2) -> int:
	if absf(at.y - size.y * 0.5) > size.y * 0.75:
		return -1
	if k > 0.5:
		for i in letters.size():
			if absf(at.x - middle_of(i).x) < gap * 0.5:
				return i
		return -1
	var x := at.x - size.x * 0.5 + _middle.x
	for i in letters.size():
		if x >= _spans[i].x - (PAD * big if i == letters.size() - 1 else 0.0) and x <= _spans[i].y + (PAD * big if i == 0 else 0.0):
			return i
	return -1


func hop() -> void:
	scale = Vector2.ONE * 1.14
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## From now on a finger on it says which letter it touched.
func listen(yes: bool = true) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if yes else Control.MOUSE_FILTER_IGNORE


func _has_point(at: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(30.0).has_point(at) or letter_at(at) >= 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		touched.emit(letter_at((event as InputEventMouseButton).position))
