extends RefCounted
## CollectibleArt - the little things in "আমার সংগ্রহ", drawn in code.

const StoryArt = preload("res://scripts/story/story_art.gd")
const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const BugArt = preload("res://scripts/ui/bug_art.gd")


## Draws `look` centred on c, about 2*r across. letter_text: for "star".
static func draw(ci: CanvasItem, look: String, c: Vector2, r: float, t: float = 0.0, letter_text: String = "") -> void:
	var s := r / 60.0
	match look:
		"stick":
			for k in 3:
				var off := Vector2(-18 + 18 * k, 0) * s
				ci.draw_line(c + off + Vector2(-10, 44) * s, c + off + Vector2(10, -44) * s, Color("C9A867"), 12.0 * s)
				ci.draw_line(c + off + Vector2(-4, 10) * s, c + off + Vector2(4, 6) * s, Color("A9834C"), 13.0 * s)
		"letter":
			ci.draw_rect(Rect2(c + Vector2(-50, -32) * s, Vector2(100, 64) * s), Color("FFF7DE"))
			ci.draw_polyline(PackedVector2Array([c + Vector2(-50, -32) * s, c + Vector2(0, 6) * s, c + Vector2(50, -32) * s]), Color("C9A867"), 4.0 * s)
			ci.draw_circle(c + Vector2(0, 8) * s, 9.0 * s, Color("E2373E"))
		"gem_red":
			ActivityArt.gem_shape(ci, c, 44.0 * s, Color("E2373E"), t)
		"gem_green":
			ActivityArt.gem_shape(ci, c, 44.0 * s, Color("3FB36B"), t)
		"grain":
			ci.draw_line(c + Vector2(0, 50) * s, c + Vector2(6, -50) * s, Color("B9A04A"), 5.0 * s)
			for k in 7:
				var y := -40.0 + 12.0 * float(k)
				StoryArt.ellipse(ci, c + Vector2(-10 + 0.1 * y, y) * s, 8.0 * s, 5.0 * s, Color("E3C25A"))
				StoryArt.ellipse(ci, c + Vector2(14 + 0.1 * y, y + 5) * s, 8.0 * s, 5.0 * s, Color("E3C25A"))
		"ticket":
			ci.draw_rect(Rect2(c + Vector2(-50, -28) * s, Vector2(100, 56) * s), Color("F2B233"))
			ci.draw_rect(Rect2(c + Vector2(-40, -18) * s, Vector2(80, 36) * s), Color("FFF3C4"), false, 3.0 * s)
			StoryArt.boat(ci, c + Vector2(0, 0) * s, s * 0.25)
		"fish":
			ActivityArt.fish(ci, c, s * 0.55, Color("C9D2DA"), 1.0, t)
		"rope":
			for k in 3:
				ci.draw_arc(c + Vector2(0, -6 + 6 * k) * s, (22.0 + 8.0 * k) * s, 0, TAU, 20, Color("C9A867"), 6.0 * s)
		"sail":
			ci.draw_line(c + Vector2(-10, 50) * s, c + Vector2(-10, -50) * s, StoryArt.WOOD, 5.0 * s)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -46) * s, c + Vector2(44, 30) * s, c + Vector2(-6, 30) * s]), Color("E2373E"))
		"feather":
			StoryArt.ellipse(ci, c, 18.0 * s, 48.0 * s, Color("F7F7F2"))
			ci.draw_line(c + Vector2(0, 52) * s, c + Vector2(0, -46) * s, Color("9AA3AE"), 3.0 * s)
		"leaf":
			StoryArt.ellipse(ci, c, 26.0 * s, 46.0 * s, StoryArt.LEAF)
			ci.draw_line(c + Vector2(0, 46) * s, c + Vector2(0, -40) * s, Color("9BD46A"), 3.0 * s)
		"flower":
			for k in 6:
				var a := TAU * float(k) / 6.0 + t * 0.3
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * 24.0 * s, 16.0 * s, Color("F28DB2"))
			ci.draw_circle(c, 14.0 * s, Color("F2C94C"))
		"firefly":
			BugArt.firefly(ci, c, s * 0.9, t, 0.0, 0.6)
		"sprout":
			ci.draw_rect(Rect2(c + Vector2(-26, 14) * s, Vector2(52, 36) * s), Color("C0653A"))
			ci.draw_line(c + Vector2(0, 14) * s, c + Vector2(0, -30) * s, Color("4E9A3A"), 5.0 * s)
			StoryArt.ellipse(ci, c + Vector2(-16, -30) * s, 16.0 * s, 9.0 * s, Color("5FA548"))
			StoryArt.ellipse(ci, c + Vector2(16, -38) * s, 16.0 * s, 9.0 * s, Color("5FA548"))
		"shell":
			var pts := PackedVector2Array()
			for k in 13:
				var a := PI + PI * float(k) / 12.0
				pts.append(c + Vector2(cos(a) * 46.0, sin(a) * 40.0 + 14.0) * s)
			ci.draw_colored_polygon(pts, Color("F7D6C4"))
			for k in 5:
				var a2 := PI + PI * (0.15 + 0.175 * float(k))
				ci.draw_line(c + Vector2(0, 14) * s, c + Vector2(cos(a2) * 42.0, sin(a2) * 36.0 + 14.0) * s, Color("E0A48A"), 3.0 * s)
		"paw":
			ci.draw_circle(c + Vector2(0, 14) * s, 24.0 * s, Color("E98A2C"))
			for k in 4:
				ci.draw_circle(c + Vector2(-30 + 20 * k, -22 - 6 * (1 if k in [1, 2] else 0)) * s, 10.0 * s, Color("E98A2C"))
		"crown":
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-50, 30) * s, c + Vector2(50, 30) * s, c + Vector2(50, -24) * s, c + Vector2(25, 0) * s,
				c + Vector2(0, -40) * s, c + Vector2(-25, 0) * s, c + Vector2(-50, -24) * s,
			]), Color("F2B233"))
			for k in 3:
				ci.draw_circle(c + Vector2(-30 + 30 * k, 16) * s, 7.0 * s, ActivityArt.GEM_COLORS[k])
		"star":
			var star := PackedVector2Array()
			for k in 10:
				var a := -PI * 0.5 + PI * float(k) / 5.0
				var rad := (50.0 if k % 2 == 0 else 22.0) * s
				star.append(c + Vector2(cos(a), sin(a)) * rad)
			ci.draw_colored_polygon(star, Color("F2C94C"))
			if not letter_text.is_empty():
				StoryArt.letter_glyph(ci, letter_text, c + Vector2(0, 4) * s, 34.0 * s, Color("7A4A00"))
		_:
			ci.draw_circle(c, 30.0 * s, Color("D9B47A"))
