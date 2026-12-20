extends RefCounted
## ActivityArt - flat pictures for the learning activities, drawn in code
## like StoryArt (no image files): treasure chests, fish, village doors,
## gems, dot cards and puzzle frames.

const StoryArt = preload("res://scripts/story/story_art.gd")

const GEM_COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0")]
const FISH_COLORS: Array[Color] = [Color("F28C28"), Color("E85A71"), Color("3BA7D8"), Color("F2C94C"), Color("8DC63F"), Color("B07CD8")]
const DOOR_COLORS: Array[Color] = [Color("2E86AB"), Color("C2553A"), Color("3E8E41"), Color("8E5BB5"), Color("D98E1F")]


## A backdrop scene (StoryArt) under a soft light layer so letters read well.
static func backdrop(ci: CanvasItem, kind: String, rect: Rect2, t: float) -> void:
	StoryArt.draw_scene(ci, kind, rect, t)
	ci.draw_rect(rect, Color(1, 1, 0.95, 0.12))


static func chest(ci: CanvasItem, base: Vector2, s: float, open: float, t: float, gem: Color) -> void:
	var w := 150.0 * s
	var h := 96.0 * s
	StoryArt.ellipse(ci, base + Vector2(0, 4 * s), w * 0.62, 14.0 * s, Color(0, 0, 0, 0.18))
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, h)), Color("9A5B2C"))
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, 14 * s)), Color("7A4320"))
	for x in [-0.32, 0.32]:
		ci.draw_rect(Rect2(base + Vector2(w * x - 8 * s, -h), Vector2(16 * s, h)), Color("E0B04A"))
	if open > 0.01:
		# Light and a gem rising out of the open chest.
		var glow_c := base + Vector2(0, -h - 20 * s)
		ci.draw_circle(glow_c, (40.0 + 16.0 * sin(t * 4.0)) * s * open, Color(1, 0.95, 0.6, 0.45 * open))
		gem_shape(ci, glow_c + Vector2(0, -36 * s * open), 26.0 * s, gem, t)
		ci.draw_colored_polygon(PackedVector2Array([
			base + Vector2(-w * 0.5, -h), base + Vector2(w * 0.5, -h),
			base + Vector2(w * 0.42, -h - 70 * s), base + Vector2(-w * 0.42, -h - 70 * s),
		]), Color("B36A33"))
	else:
		var lid := PackedVector2Array()
		for i in 13:
			var a := PI + PI * float(i) / 12.0
			lid.append(base + Vector2(cos(a) * w * 0.5, -h + sin(a) * 34.0 * s))
		ci.draw_colored_polygon(lid, Color("B36A33"))
		ci.draw_rect(Rect2(base + Vector2(-12 * s, -h - 8 * s), Vector2(24 * s, 26 * s)), Color("F2C94C"))
		ci.draw_circle(base + Vector2(0, -h + 6 * s), 4.0 * s, Color("5E3B1A"))


static func gem_shape(ci: CanvasItem, c: Vector2, r: float, color: Color, t: float = 0.0) -> void:
	var pts := PackedVector2Array([
		c + Vector2(-r, -r * 0.3), c + Vector2(-r * 0.5, -r * 0.9), c + Vector2(r * 0.5, -r * 0.9),
		c + Vector2(r, -r * 0.3), c + Vector2(0, r),
	])
	ci.draw_colored_polygon(pts, color)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.9), c + Vector2(0, -r * 0.3), c + Vector2(-r, -r * 0.3)]), color.lightened(0.35))
	var tw := 0.5 + 0.5 * sin(t * 5.0)
	ci.draw_circle(c + Vector2(r * 0.3, -r * 0.5), r * 0.12 * (0.6 + tw), Color(1, 1, 1, 0.9))


static func fish(ci: CanvasItem, c: Vector2, s: float, color: Color, facing: float, t: float) -> void:
	var dir := 1.0 if facing >= 0.0 else -1.0
	var wag := sin(t * 8.0) * 10.0 * s
	var tail := PackedVector2Array([
		c + Vector2(-dir * 70 * s, 0), c + Vector2(-dir * 108 * s, -30 * s + wag), c + Vector2(-dir * 108 * s, 30 * s + wag),
	])
	ci.draw_colored_polygon(tail, color.darkened(0.15))
	StoryArt.ellipse(ci, c, 80.0 * s, 48.0 * s, color, 24)
	StoryArt.ellipse(ci, c + Vector2(dir * 6 * s, 14 * s), 60.0 * s, 22.0 * s, color.lightened(0.3), 20)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-dir * 10 * s, -44 * s), c + Vector2(dir * 26 * s, -64 * s), c + Vector2(dir * 34 * s, -40 * s),
	]), color.darkened(0.1))
	var eye := c + Vector2(dir * 52 * s, -12 * s)
	ci.draw_circle(eye, 9.0 * s, Color.WHITE)
	ci.draw_circle(eye + Vector2(dir * 2 * s, 0), 4.5 * s, Color("1D2230"))
	# A round white patch for the letter.
	ci.draw_circle(c + Vector2(-dir * 4 * s, 0), 36.0 * s, Color(1, 1, 0.97, 0.95))


static func door_house(ci: CanvasItem, base: Vector2, s: float, color: Color, open: float, t: float) -> void:
	var w := 230.0 * s
	var h := 220.0 * s
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, h)), StoryArt.WALL)
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-w * 0.62, -h), base + Vector2(w * 0.62, -h), base + Vector2(0, -h - 120 * s),
	]), StoryArt.ROOF)
	var door := Rect2(base + Vector2(-60 * s, -150 * s), Vector2(120 * s, 150 * s))
	ci.draw_rect(door, Color("3A2412"))
	if open > 0.01:
		# A smiling friend waves from inside.
		ci.draw_circle(door.get_center() + Vector2(0, 10 * s), 30.0 * s, Color("F2C94C"))
		ci.draw_circle(door.get_center() + Vector2(-10 * s, 2 * s), 4.0 * s, Color("1D2230"))
		ci.draw_circle(door.get_center() + Vector2(10 * s, 2 * s), 4.0 * s, Color("1D2230"))
		ci.draw_arc(door.get_center() + Vector2(0, 14 * s), 12.0 * s, 0.2, PI - 0.2, 8, Color("1D2230"), 3.0 * s)
		var leaf_w := door.size.x * (1.0 - open * 0.8)
		ci.draw_rect(Rect2(door.position, Vector2(leaf_w, door.size.y)), color)
	else:
		ci.draw_rect(door, color)
		ci.draw_rect(door.grow(-12 * s), color.lightened(0.12), false, 4.0 * s)
		ci.draw_circle(door.position + Vector2(door.size.x - 20 * s, door.size.y * 0.55), 6.0 * s, Color("F2C94C"))
	# Little window with a flower pot.
	ci.draw_rect(Rect2(base + Vector2(70 * s, -170 * s), Vector2(40 * s, 40 * s)), Color("9ED8F5"))
	ci.draw_circle(base + Vector2(-90 * s, -20 * s), 12.0 * s + sin(t * 2.0) * s, Color("F28DB2"))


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


static func bush(ci: CanvasItem, base: Vector2, s: float, color: Color) -> void:
	for k in 3:
		StoryArt.ellipse(ci, base + Vector2(-44 + 44 * k, -34 - 10 * (k % 2)) * s, 46.0 * s, 38.0 * s, color.lightened(0.05 * float(k)))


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
		var fallback := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		return Rect2(Vector2(0, -font.get_ascent(font_size)), fallback)
	return box


## Draws `text` so the middle of its ink lands on `center`.
static func glyph_centered(ci: CanvasItem, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := glyph_ink(text, font, font_size)
	ci.draw_string(font, center - ink.get_center(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
