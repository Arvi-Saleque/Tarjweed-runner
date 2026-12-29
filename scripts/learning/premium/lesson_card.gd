extends Button
## LessonCard - one letter (or shape, opening, word) of a lesson on a thick cream
## card with a golden rim, and its own round speaker. While it is heard the card
## grows a little and glows. The letter is written in again from right to left,
## the way Arabic is written, with a small golden light at the pen.
##
## A joined shape grows out of its plain letter, and three small bars show where
## in a word it sits (read from the right: start, middle, end).
##
## The text is a Label in the game's Arabic font, so shaping and marks are the
## font's own and it is sharp on every graphics level.

signal asked

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const INK := Color("12392B")

var item_id: String = ""
var speaker: Button
var reveal: float = 1.0
var _face: Control
var _glow: Panel
var _clip: Control
var _letter: Label
var _plain: Label
var _name: Label
var _room: Rect2             # where the letter stands on the card
var _corner: Rect2           # the speaker
var _move: Tween
var _write: Tween
var _alive: bool = false


func setup(id: String, box: Vector2) -> Button:
	item_id = id
	name = "Letter_%s" % id.replace("@", "_")
	size = box
	custom_minimum_size = box
	pivot_offset = box * 0.5
	flat = true
	focus_mode = Control.FOCUS_NONE
	set_meta("no_feel", true)
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	_glow = Panel.new()
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var light := StyleBoxFlat.new()
	light.bg_color = Color(1.0, 0.80, 0.20, 0.85)
	light.set_corner_radius_all(46)
	light.shadow_color = Color(1.0, 0.76, 0.12, 0.60)
	light.shadow_size = 30
	_glow.add_theme_stylebox_override("panel", light)
	_glow.position = Vector2(-7, -5)
	_glow.size = box + Vector2(14, 10)
	_glow.modulate.a = 0.0
	add_child(_glow)
	_face = Control.new()
	_face.name = "Face"
	_face.size = box
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)
	_face.add_child(Kit.patch("card", box + Vector2(24, 24), Vector2(-12, -8)))
	var entry: Dictionary = ListenManager.get_letter(id)
	var joined := ListenManager.form_of(id) != "isolated" and id.contains("@")
	var round_wide := clampf(box.x * 0.25, 50.0, 82.0)
	# (On the small cards of a full table the name takes a larger share, or nobody could read it.)
	var name_high := maxf(clampf(box.y * 0.11, 26.0, 44.0), minf(box.y * 0.17, 38.0))
	# A whole word is as wide as the card: it starts under the speaker.
	var wordy := ListenManager.item_kind(id) in ["word", "muqattaat"]
	if wordy:
		round_wide = clampf(box.x * 0.19, 44.0, 64.0)
		name_high = maxf(clampf(box.y * 0.17, 32.0, 50.0), minf(box.y * 0.30, 62.0))
	var from := round_wide * (0.35 if wordy else 0.55)
	_room = Rect2(box.x * 0.07, from, box.x * 0.86, box.y - from - name_high - (34.0 if joined else 14.0))
	_corner = Rect2(box.x - round_wide - box.x * 0.05, box.x * 0.05, round_wide, round_wide)
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.add_child(_clip)
	var text := str(entry.get("letter", ""))
	_letter = _glyph(text)
	_clip.add_child(_letter)
	if joined:
		_plain = _glyph(str(ListenManager.get_letter(ListenManager.base_id(id)).get("letter", "")))
		_plain.position = _room.position + (_plain.get_meta("at") as Vector2)
		_plain.modulate.a = 0.0
		_face.add_child(_plain)
		var slot := int({"initial": 0, "medial": 1, "final": 2}.get(ListenManager.form_of(id), -1))
		for k in 3:
			var bar := Panel.new()
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var paint := StyleBoxFlat.new()
			paint.bg_color = Color("F0A81E") if k == slot else Color(0.55, 0.50, 0.40, 0.35)
			paint.set_corner_radius_all(5)
			bar.add_theme_stylebox_override("panel", paint)
			bar.size = Vector2(box.x * 0.18, 9)
			bar.position = Vector2(box.x * (0.63 - 0.22 * float(k)), box.y - name_high - 26.0)
			_face.add_child(bar)
	_name = Kit.label("%s%s" % [Lang.t(str(entry.get("bangla", ""))), " · %s" % Lang.t(str(entry["form_bn"])) if joined and entry.has("form_bn") else ""], int(name_high * 0.72), Color("6E6148"))
	_name.name = "Name"
	_name.position = Vector2(8, box.y - name_high - 10.0)
	_name.size = Vector2(box.x - 16.0, name_high)
	var wide := Kit.font().get_string_size(Lang.t(_name.text), HORIZONTAL_ALIGNMENT_LEFT, -1, int(name_high * 0.72)).x
	if wordy:
		# The spelling of a word, for the grown-up beside the child: one or two
		# small lines. On a small card only the word itself.
		var small := int(name_high * 0.42)
		var lines := 1
		while small >= 13:
			lines = ceili(Kit.font().get_string_size(Lang.t(_name.text), HORIZONTAL_ALIGNMENT_LEFT, -1, small).x * 1.12 / (box.x - 22.0))
			if (float(lines) * 1.22 + 0.45) * float(small) <= name_high + 2.0:
				break
			small -= 1
		_name.visible = small >= 13
		_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_name.add_theme_font_size_override("font_size", maxi(13, small))
		_name.add_theme_constant_override("line_spacing", -int(small * 0.42))
		_name.set_deferred("size", Vector2(box.x - 16.0, name_high))
		if lines > 1:
			_name.position.y -= 9.0
	elif wide > box.x - 24.0:
		_name.add_theme_font_size_override("font_size", maxi(15, int(name_high * 0.72 * (box.x - 24.0) / wide)))
	_face.add_child(_name)
	var pen := Pen.new()
	pen.card = self
	pen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.add_child(pen)
	speaker = Kit.RoundButton.new().setup("cream", round_wide, "s_sound_on", 0.72)
	speaker.name = "Speaker"
	speaker.position = _corner.position
	speaker.pressed.connect(func() -> void: asked.emit())
	add_child(speaker)
	pressed.connect(func() -> void: asked.emit())
	_lay()
	return self


## The text as large as its room allows, measured by its ink (not by the font's
## tall line), marks and all, and with the ink in the middle.
func _glyph(text: String) -> Label:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var probe := ink_of(font, text, 100)
	var big := 100.0 * minf(_room.size.x * 0.96 / maxf(1.0, probe.size.x), _room.size.y * 0.92 / maxf(1.0, probe.size.y))
	# (Small letters do not become giants: alif beside kaf keeps its measure.)
	big = clampf(big, 24.0, _room.size.y * 0.88)
	# In the middle of the card; when it would touch the speaker, a little to the
	# left or lower, and only then smaller.
	var corner := Rect2(_corner.position - _room.position, _corner.size).grow(3.0)
	var edge := Rect2(Vector2(-_room.position.x + 11.0, -4.0), Vector2(_room.size.x + _room.position.x * 2.0 - 22.0, _room.size.y + 6.0))
	var ink := Rect2()
	var place := Vector2.ZERO
	for attempt in 40:
		# (Measured once and reckoned from there: a font keeps a picture of every
		# size it was ever asked for, so the sizes also go in steps of six.)
		big = floorf(big / 6.0) * 6.0
		ink = Rect2(probe.position * big / 100.0, probe.size * big / 100.0)
		var middle := _room.size * 0.5 - ink.size * 0.5
		var found := false
		for at: Vector2 in [middle, Vector2(minf(middle.x, corner.position.x - ink.size.x), middle.y), Vector2(middle.x, maxf(middle.y, corner.end.y))]:
			var there := Rect2(at, ink.size)
			if edge.encloses(there) and not there.intersects(corner):
				place = at
				found = true
				break
		if found:
			break
		big -= 6.0
	var node := Label.new()
	node.name = "Letter"
	node.text = text
	node.text_direction = Control.TEXT_DIRECTION_RTL
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font", font)
	node.add_theme_font_size_override("font_size", int(big))
	node.add_theme_color_override("font_color", INK)
	node.set_meta("at", place - ink.position)
	node.set_meta("ink", Rect2(place, ink.size))
	return node


## Where the ink of a shaped line lies, from the line's top left corner.
static func ink_of(font: Font, text: String, big: int) -> Rect2:
	var line := TextLine.new()
	line.direction = TextServer.DIRECTION_RTL
	line.add_string(text, font, big)
	var server := TextServerManager.get_primary_interface()
	var out := Rect2()
	var x := 0.0
	var base := line.get_line_ascent()
	for glyph: Dictionary in server.shaped_text_get_glyphs(line.get_rid()):
		var face: RID = glyph["font_rid"]
		var tall := Vector2i(int(glyph["font_size"]), 0)
		for k in int(glyph["repeat"]):
			if face.is_valid() and int(glyph["index"]) != 0:
				var box := server.font_get_glyph_size(face, tall, glyph["index"])
				if box.x > 0.0 and box.y > 0.0:
					var piece := Rect2(Vector2(x, base) + (glyph["offset"] as Vector2) + server.font_get_glyph_offset(face, tall, glyph["index"]), box)
					out = piece if out.size == Vector2.ZERO else out.merge(piece)
			x += float(glyph["advance"])
	return out


## The written part of the letter: from the right end to the pen.
func _lay() -> void:
	var wide := _room.size.x * clampf(reveal, 0.0, 1.0)
	_clip.position = Vector2(_room.end.x - wide, _room.position.y)
	_clip.size = Vector2(wide, _room.size.y)
	_clip.clip_contents = reveal < 0.999
	_letter.position = Vector2(_room.position.x - _clip.position.x, 0) + (_letter.get_meta("at") as Vector2)


## Heard now: larger, golden, and written in again.
func light_up() -> void:
	_alive = true
	z_index = 1
	_restart().tween_property(self, "scale", Vector2.ONE * 1.06, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_move.parallel().tween_property(_glow, "modulate:a", 1.0, 0.25)
	if _write and _write.is_valid():
		_write.kill()
	_write = create_tween()
	if _plain:
		# The plain letter turns into its shape.
		reveal = 1.0
		_letter.modulate.a = 0.0
		_plain.modulate.a = 1.0
		_write.tween_interval(0.35)
		_write.tween_property(_plain, "modulate:a", 0.0, 0.7)
		_write.parallel().tween_property(_letter, "modulate:a", 1.0, 0.7)
	else:
		reveal = 0.0
		_lay()
		_write.tween_property(self, "reveal", 1.0, 1.0).set_trans(Tween.TRANS_SINE)
		_write.tween_interval(0.05)


## Quiet again.
func calm_down() -> void:
	if not _alive:
		return
	_alive = false
	z_index = 0
	_restart().tween_property(self, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_SINE)
	_move.parallel().tween_property(_glow, "modulate:a", 0.0, 0.30)


func is_lit() -> bool:
	return _alive


func _restart() -> Tween:
	if _move and _move.is_valid():
		_move.kill()
	_move = create_tween()
	return _move


func _process(_delta: float) -> void:
	if _write and _write.is_running():
		_lay()


## The golden light at the pen, over everything on the card.
class Pen extends Control:
	var card: Button
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var f: float = card.get("reveal")
		if f <= 0.02 or f >= 0.98:
			return
		var room: Rect2 = card.get("_room")
		var at := Vector2(room.end.x - room.size.x * f, room.get_center().y + sin(f * 14.0) * room.size.y * 0.12)
		draw_circle(at, 15.0, Color(1.0, 0.82, 0.25, 0.40), true, -1.0, true)
		draw_circle(at, 6.5, Color(1.0, 0.95, 0.6, 0.95), true, -1.0, true)
