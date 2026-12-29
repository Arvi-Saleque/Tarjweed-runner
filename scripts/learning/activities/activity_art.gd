extends RefCounted
## ActivityArt - small flat pieces of the learning activities, drawn in code: gems on the treasure map,
## dots of the letters, puzzle frames, a letter in the middle of its ink.

const StoryArt = preload("res://scripts/story/story_art.gd")


static func gem_shape(ci: CanvasItem, c: Vector2, r: float, color: Color, t: float = 0.0) -> void:
	var pts := PackedVector2Array([
		c + Vector2(-r, -r * 0.3), c + Vector2(-r * 0.5, -r * 0.9), c + Vector2(r * 0.5, -r * 0.9),
		c + Vector2(r, -r * 0.3), c + Vector2(0, r),
	])
	ci.draw_colored_polygon(pts, color)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.9), c + Vector2(0, -r * 0.3), c + Vector2(-r, -r * 0.3)]), color.lightened(0.35))
	var tw := 0.5 + 0.5 * sin(t * 5.0)
	ci.draw_circle(c + Vector2(r * 0.3, -r * 0.5), r * 0.12 * (0.6 + tw), Color(1, 1, 1, 0.9))


## A dot pattern card: a short grey stroke with dots above or below it.
## pattern: "none", "1a" .. "3a" (above), "1b", "2b" (below), "1m" (middle).
static func dot_pattern(ci: CanvasItem, c: Vector2, s: float, pattern: String, color: Color) -> void:
	ci.draw_line(c + Vector2(-60, 0) * s, c + Vector2(60, 0) * s, Color(0.55, 0.55, 0.5, 0.55), 8.0 * s)
	if pattern == "none":
		ci.draw_circle(c + Vector2(0, -42) * s, 14.0 * s, Color(0, 0, 0, 0), false, 3.0 * s)
		StoryArt.draw_text(ci, "০", c + Vector2(-12, -26) * s, 40.0 * s, Color(0.4, 0.4, 0.4, 0.8))
		return
	var n := int(pattern.substr(0, 1))
	var where := pattern.substr(1, 1)
	var y := -42.0
	if where == "b":
		y = 42.0
	elif where == "m":
		y = 26.0
	var points: Array[Vector2] = []
	match n:
		1:
			points = [Vector2(0, y)]
		2:
			points = [Vector2(-22, y), Vector2(22, y)]
		3:
			points = [Vector2(-24, y + 10), Vector2(24, y + 10), Vector2(0, y - 16)]
	for p in points:
		ci.draw_circle(c + p * s, 15.0 * s, color)


static func dashed_rect(ci: CanvasItem, rect: Rect2, color: Color, width: float = 4.0) -> void:
	var dash := 22.0
	var corners := [rect.position, rect.position + Vector2(rect.size.x, 0), rect.end, rect.position + Vector2(0, rect.size.y)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var length := a.distance_to(b)
		var d := 0.0
		while d < length:
			ci.draw_line(a.lerp(b, d / length), a.lerp(b, minf(d + dash * 0.6, length) / length), color, width)
			d += dash


## The ink box of `text` drawn with draw_string at (0, 0) (the baseline's
## left end), from the font's own glyph sizes; so a letter can be centred
## by its ink, not by its line box (Arabic letters sit very differently).
static func glyph_ink(text: String, font: Font, font_size: int) -> Rect2:
	var ts := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	line.add_string(text, font, font_size)
	var pen := 0.0
	var box := Rect2()
	var first := true
	for g: Dictionary in ts.shaped_text_get_glyphs(line.get_rid()):
		var frid: RID = g["font_rid"]
		var index: int = int(g["index"])
		var off: Vector2 = ts.font_get_glyph_offset(frid, Vector2i(font_size, 0), index)
		var size: Vector2 = ts.font_get_glyph_size(frid, Vector2i(font_size, 0), index)
		var rect := Rect2(Vector2(pen + (g["offset"] as Vector2).x + off.x, (g["offset"] as Vector2).y + off.y), size)
		pen += float(g["advance"])
		if size.x <= 0.0 or size.y <= 0.0:
			continue
		box = rect if first else box.merge(rect)
		first = false
	if first:
		var fallback := font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		return Rect2(Vector2(0, -font.get_ascent(font_size)), fallback)
	return box


## Draws `text` so the middle of its ink lands on `center`.
static func glyph_centered(ci: CanvasItem, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := glyph_ink(text, font, font_size)
	ci.draw_string(font, center - ink.get_center(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
