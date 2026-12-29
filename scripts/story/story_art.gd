extends RefCounted
## StoryArt - what is still drawn on a CanvasItem (call it from _draw()): Doel and the hero from their
## pictures, one Arabic letter, a line of text, and the small flat things a few activities and the village's
## tray need. The story pages, places and feast days are real models (StoryStage).

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")

const WATER := Color("4FA3D9")
const WATER_LIGHT := Color("8CCBEF")
const WOOD := Color("8A5A2B")
const WOOD_DARK := Color("5E3B1A")
const ROOF := Color("C9653A")
const LEAF := Color("3E8E41")
const LEAF_DARK := Color("2E6B30")
const DOEL_BLACK := Color("1D2230")
const DOEL_WHITE := Color("F7F7F2")
const SKIN := Color("C68A5E")
const HAIR := Color("2A1B12")
const TIGER := Color("E98A2C")
const TIGER_STRIPE := Color("3A2412")


# =============================================================================
# Pieces
# =============================================================================

static func tree(ci: CanvasItem, base: Vector2, s: float, bend: float = 0.0, leaf: Color = LEAF) -> void:
	var top := base + Vector2(bend * 60.0, -120.0) * s
	ci.draw_line(base, top, WOOD, 16.0 * s)
	ci.draw_circle(top + Vector2(-30, 10) * s, 46.0 * s, leaf.darkened(0.12))
	ci.draw_circle(top + Vector2(30, 10) * s, 46.0 * s, leaf.darkened(0.12))
	ci.draw_circle(top + Vector2(0, -24) * s, 54.0 * s, leaf)


## Small country boat. with_boatman adds the boatman (মাঝি চাচা) with an oar.
static func boat(ci: CanvasItem, center: Vector2, s: float, with_boatman: bool = false) -> void:
	var hull := PackedVector2Array([
		center + Vector2(-110, -10) * s, center + Vector2(110, -10) * s,
		center + Vector2(80, 22) * s, center + Vector2(-80, 22) * s,
	])
	ci.draw_colored_polygon(hull, WOOD)
	ci.draw_line(center + Vector2(-110, -10) * s, center + Vector2(110, -10) * s, WOOD_DARK, 5.0 * s)
	ci.draw_arc(center + Vector2(0, -12) * s, 46.0 * s, PI, TAU, 12, Color("D9B47A"), 10.0 * s)
	if with_boatman:
		var feet := center + Vector2(78, -12) * s
		ci.draw_line(feet, feet + Vector2(0, -50) * s, Color("F4F1E6"), 18.0 * s)
		ci.draw_circle(feet + Vector2(0, -64) * s, 14.0 * s, SKIN.darkened(0.15))
		ci.draw_rect(Rect2(feet + Vector2(-16, -82) * s, Vector2(32, 8) * s), Color("F4F1E6"))
		ci.draw_line(feet + Vector2(-30, -60) * s, feet + Vector2(40, 30) * s, WOOD_DARK, 4.0 * s)


## Pictures of the premium 3D characters, rendered in Blender
## (tools/blender/characters/build_doel.py). Missing pictures fall back to
## the drawn art.
const SPRITE_DIR := "res://assets/premium/characters/sprites/"
const DOEL_SPRITE_MOODS: Array[String] = ["happy", "cheer", "think", "scared", "sad_soft", "sleep", "yawn", "talk", "point"]
static var _sprites: Dictionary = {}


static func sprite(sprite_name: String) -> Texture2D:
	if not _sprites.has(sprite_name):
		var path := SPRITE_DIR + sprite_name + ".png"
		_sprites[sprite_name] = load(path) if ResourceLoader.exists(path) else null
	return _sprites[sprite_name]


## Doel (magpie robin): black with a white wing bar and belly, tail up.
## mood: happy, cheer, think, scared, sad_soft, sleep, yawn, talk, point.
static func doel(ci: CanvasItem, center: Vector2, s: float, mood: String = "happy", t: float = 0.0) -> void:
	var pic := mood if DOEL_SPRITE_MOODS.has(mood) else "happy"
	if pic == "cheer" and fmod(t * 7.0, 2.0) < 1.0:
		pic = "happy"  # flaps: wings up, wings down
	var tex := sprite("doel_" + pic)
	if tex != null:
		var size := Vector2(215.0, 215.0) * s
		ci.draw_texture_rect(tex, Rect2(center - size * 0.5 + Vector2(0, -8) * s, size), false)
		var head := center + Vector2(38, -26) * s
		if mood == "sleep":
			var bob := 6.0 * sin(t * 1.5)
			draw_text(ci, "z", head + Vector2(10, -40 + bob) * s, 22.0 * s, Color(1, 1, 1, 0.9))
			draw_text(ci, "z", head + Vector2(30, -62 + bob) * s, 30.0 * s, Color(1, 1, 1, 0.8))
		elif mood == "think":
			draw_text(ci, "?", head + Vector2(-6, -44) * s + Vector2(0, 3.0 * sin(t * 3.0)) * s, 34.0 * s, Color("F2C94C"))
		return
	var tail := PackedVector2Array([
		center + Vector2(-36, -4) * s, center + Vector2(-74, -54) * s,
		center + Vector2(-60, -62) * s, center + Vector2(-24, -16) * s,
	])
	ci.draw_colored_polygon(tail, DOEL_BLACK)
	ellipse(ci, center, 44.0 * s, 30.0 * s, DOEL_BLACK)
	ellipse(ci, center + Vector2(8, 12) * s, 30.0 * s, 15.0 * s, DOEL_WHITE)
	var wing_up := 0.0
	if mood == "happy":
		wing_up = 6.0 * sin(t * 6.0)
	elif mood == "cheer":
		wing_up = 2.0 + 8.0 * absf(sin(t * 14.0))
	var wing := PackedVector2Array([
		center + Vector2(-20, -10 - wing_up) * s, center + Vector2(18, -14 - wing_up) * s,
		center + Vector2(6, 0) * s, center + Vector2(-26, 2) * s,
	])
	ci.draw_colored_polygon(wing, DOEL_BLACK.lightened(0.15))
	ci.draw_line(center + Vector2(-18, -2) * s, center + Vector2(10, -6) * s, DOEL_WHITE, 5.0 * s)
	var head := center + Vector2(38, -26) * s
	ci.draw_circle(head, 21.0 * s, DOEL_BLACK)
	var beak := PackedVector2Array([
		head + Vector2(18, -4) * s, head + Vector2(38, 2) * s, head + Vector2(18, 6) * s,
	])
	ci.draw_colored_polygon(beak, Color("2B2B2B"))
	var eye := head + Vector2(6, -6) * s
	match mood:
		"sleep":
			ci.draw_arc(eye, 5.0 * s, 0.2, PI - 0.2, 6, DOEL_WHITE, 2.5 * s)
			var zpos := head + Vector2(10, -40) * s
			var bob := 6.0 * sin(t * 1.5)
			draw_text(ci, "z", zpos + Vector2(0, bob) * s, 22.0 * s, Color(1, 1, 1, 0.9))
			draw_text(ci, "z", zpos + Vector2(20, -22 + bob) * s, 30.0 * s, Color(1, 1, 1, 0.8))
		"yawn":
			ci.draw_arc(eye, 5.0 * s, 0.2, PI - 0.2, 6, DOEL_WHITE, 2.5 * s)
			ci.draw_circle(head + Vector2(20, 2) * s, 6.0 * s, Color("C0392B"))
		"scared":
			ci.draw_circle(eye, 6.0 * s, DOEL_WHITE)
			ci.draw_circle(eye, 3.0 * s, DOEL_BLACK)
		"cheer":
			ci.draw_arc(eye + Vector2(0, 2) * s, 5.5 * s, PI + 0.3, TAU - 0.3, 8, DOEL_WHITE, 3.0 * s)
			ci.draw_circle(head + Vector2(-4, 8) * s, 4.0 * s, Color(1, 0.55, 0.6, 0.8))
		"think":
			ci.draw_circle(eye, 5.5 * s, DOEL_WHITE)
			ci.draw_circle(eye + Vector2(1.5, -2) * s, 2.6 * s, DOEL_BLACK)
			draw_text(ci, "?", head + Vector2(-6, -36) * s + Vector2(0, 3.0 * sin(t * 3.0)) * s, 34.0 * s, Color("F2C94C"))
		"sad_soft":
			ci.draw_circle(eye, 4.5 * s, DOEL_WHITE)
			ci.draw_circle(eye + Vector2(0, 1) * s, 2.2 * s, DOEL_BLACK)
		_:
			ci.draw_circle(eye, 5.0 * s, DOEL_WHITE)
			ci.draw_circle(eye + Vector2(1, 0) * s, 2.5 * s, DOEL_BLACK)
	# Little feet.
	ci.draw_line(center + Vector2(-4, 28) * s, center + Vector2(-8, 42) * s, Color("3A3A3A"), 3.0 * s)
	ci.draw_line(center + Vector2(10, 28) * s, center + Vector2(8, 42) * s, Color("3A3A3A"), 3.0 * s)


## Premium heroes (the 3D kids) as pictures: the whole kid, then the cloth
## (and the girl's hijab) tinted with the picked colour, as in 3D.
const HERO_SPRITES := {
	"bd_panjabi": "kid_panjabi", "bd_lungi": "kid_lungi", "bd_school": "kid_school",
	"bd_salwar": "kid_salwar", "bd_frock": "kid_frock", "bd_school_girl": "kid_school_girl",
}
const HIJAB_PASTEL := 0.5


static func _hero_sprite(ci: CanvasItem, base: Vector2, s: float, t: float, cheer: bool, outfit: String, color: Color) -> bool:
	if not HERO_SPRITES.has(outfit):
		return false
	var key := "%s_%s" % [HERO_SPRITES[outfit], "cheer" if cheer else "idle"]
	var body := sprite(key + "_base")
	if body == null:
		return false
	# 256 x 320 pictures, 1.25 m tall; the kid (~1.12 m) is as tall as the
	# drawn hero (~205 px at s = 1). Feet sit 2.4 % above the bottom edge.
	var h := 229.0 * s
	var size := Vector2(h * 0.8, h)
	var bob := 3.0 * sin(t * 4.0) * s
	var rect := Rect2(base + Vector2(-size.x * 0.5, -size.y * 0.976 + bob), size)
	ci.draw_texture_rect(body, rect, false)
	var cloth := sprite(key + "_cloth")
	if cloth != null:
		ci.draw_texture_rect(cloth, rect, false, color)
	var hijab := sprite(key + "_hijab")
	if hijab != null:
		ci.draw_texture_rect(hijab, rect, false, color.lerp(Color.WHITE, HIJAB_PASTEL))
	return true


## The child's own hero, in the outfit and colour picked in the hero maker.
## base is where the feet stand. cheer raises both arms.
static func hero(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0, cheer: bool = false,
		outfit: String = "", color: Color = Color(0, 0, 0, 0)) -> void:
	if outfit.is_empty():
		outfit = HeroProfile.get_outfit()
		color = HeroProfile.get_main_color()
	elif color.a <= 0.0:
		color = PlayerOutfits.get_color(outfit, 0)
	if _hero_sprite(ci, base, s, t, cheer, outfit, color):
		return
	var girl := PlayerOutfits.is_girl_outfit(outfit)
	var bob := 3.0 * sin(t * 4.0) * s
	var hip := base + Vector2(0, -70) * s + Vector2(0, bob)
	var neck := hip + Vector2(0, -78) * s
	var head := neck + Vector2(0, -34) * s
	var leg_color := Color("1E2A44")
	match outfit:
		"bd_panjabi":
			leg_color = Color("F4F1E6")
		"bd_lungi":
			leg_color = Color("234A8C")
		"bd_school":
			leg_color = color
		"bd_salwar":
			leg_color = PlayerOutfits.SALWAR_CREAM
		"bd_frock":
			leg_color = PlayerOutfits.LEGGING_WHITE
		"bd_school_girl":
			leg_color = Color.WHITE
	# Legs
	ci.draw_line(hip + Vector2(-12, 0) * s, base + Vector2(-14, 0), leg_color, 16.0 * s)
	ci.draw_line(hip + Vector2(12, 0) * s, base + Vector2(14, 0), leg_color, 16.0 * s)
	ci.draw_circle(base + Vector2(-16, 0), 8.0 * s, Color("3A2414"))
	ci.draw_circle(base + Vector2(16, 0), 8.0 * s, Color("3A2414"))
	# Body
	var body_color := color
	if outfit == "bd_school":
		body_color = Color(0.96, 0.97, 0.98)
	var hem := 26.0 if not girl else 40.0
	var body := PackedVector2Array([
		neck + Vector2(-24, 0) * s, neck + Vector2(24, 0) * s,
		hip + Vector2(hem, 14) * s, hip + Vector2(-hem, 14) * s,
	])
	if outfit == "bd_lungi":
		body = PackedVector2Array([
			neck + Vector2(-24, 0) * s, neck + Vector2(24, 0) * s,
			hip + Vector2(26, -24) * s, hip + Vector2(-26, -24) * s,
		])
		var lungi := PackedVector2Array([
			hip + Vector2(-26, -24) * s, hip + Vector2(26, -24) * s,
			base + Vector2(24, -14) * s, base + Vector2(-24, -14) * s,
		])
		ci.draw_colored_polygon(lungi, Color("234A8C"))
		for k in 3:
			var y := hip.y + (-16.0 + 22.0 * float(k)) * s
			ci.draw_line(Vector2(hip.x - 24 * s, y), Vector2(hip.x + 24 * s, y), Color("2E7D57"), 4.0 * s)
	ci.draw_colored_polygon(body, body_color)
	if outfit == "bd_frock":
		ci.draw_line(hip + Vector2(-hem, 12) * s, hip + Vector2(hem, 12) * s, color.lerp(Color.WHITE, 0.62), 6.0 * s)
	if outfit == "bd_school":
		ci.draw_line(neck + Vector2(0, 4) * s, neck + Vector2(0, 44) * s, color, 7.0 * s)
	# Arms
	var arm_color := body_color if girl or outfit == "bd_panjabi" else SKIN
	if outfit == "bd_frock":
		arm_color = SKIN
	var hand_l := neck + (Vector2(-52, -60) if cheer else Vector2(-40, 50)) * s
	var hand_r := neck + (Vector2(52, -60) if cheer else Vector2(40, 50)) * s
	if not cheer:
		hand_r += Vector2(0, -6.0 * sin(t * 4.0)) * s
	ci.draw_line(neck + Vector2(-20, 6) * s, hand_l, arm_color, 12.0 * s)
	ci.draw_line(neck + Vector2(20, 6) * s, hand_r, arm_color, 12.0 * s)
	ci.draw_circle(hand_l, 7.0 * s, SKIN)
	ci.draw_circle(hand_r, 7.0 * s, SKIN)
	# Head
	var scarf := outfit == "bd_salwar" or outfit == "bd_school_girl"
	if scarf:
		var scarf_color := Color.WHITE if outfit == "bd_school_girl" else color.lerp(Color.WHITE, 0.55)
		ci.draw_circle(head + Vector2(0, 4) * s, 36.0 * s, scarf_color)
		var drape := PackedVector2Array([
			head + Vector2(-34, 10) * s, head + Vector2(34, 10) * s,
			neck + Vector2(34, 22) * s, neck + Vector2(-34, 22) * s,
		])
		ci.draw_colored_polygon(drape, scarf_color)
	elif girl:
		ci.draw_circle(head + Vector2(0, -2) * s, 33.0 * s, HAIR)
		ci.draw_rect(Rect2(head + Vector2(-33, -2) * s, Vector2(66, 44) * s), HAIR)
	ci.draw_circle(head, 27.0 * s, SKIN)
	if outfit == "bd_frock":
		ci.draw_circle(head + Vector2(0, -24) * s, 22.0 * s, HAIR)
		ci.draw_circle(head + Vector2(26, -26) * s, 9.0 * s, color)
		var orna := PackedVector2Array([
			neck + Vector2(-26, -2) * s, neck + Vector2(26, -2) * s,
			neck + Vector2(20, 12) * s, neck + Vector2(-20, 12) * s,
		])
		ci.draw_colored_polygon(orna, color.lerp(Color.WHITE, 0.62))
	elif not girl:
		ci.draw_arc(head + Vector2(0, -4) * s, 27.0 * s, PI + 0.3, TAU - 0.3, 10, HAIR, 10.0 * s)
		if outfit == "bd_panjabi":
			ci.draw_rect(Rect2(head + Vector2(-26, -34) * s, Vector2(52, 16) * s), Color("FBFBF6"))
	# Face
	ci.draw_circle(head + Vector2(-9, -2) * s, 3.5 * s, Color("2A1B12"))
	ci.draw_circle(head + Vector2(9, -2) * s, 3.5 * s, Color("2A1B12"))
	ci.draw_arc(head + Vector2(0, 6) * s, 9.0 * s, 0.3, PI - 0.3, 8, Color("7A3B22"), 2.5 * s)


static func crescent_points(center: Vector2, radius: float) -> PackedVector2Array:
	var d := 0.5 * radius
	var r2 := 0.85 * radius
	var theta0 := acos((radius * radius + d * d - r2 * r2) / (2.0 * radius * d))
	var p0 := Vector2(cos(theta0), sin(theta0)) * radius
	var phi0 := atan2(p0.y, p0.x - d)
	var points := PackedVector2Array()
	var steps := 18
	for i in steps + 1:
		var a := lerpf(theta0, TAU - theta0, float(i) / float(steps))
		points.append(center + Vector2(cos(a), sin(a)) * radius)
	for i in range(1, steps):
		var a := lerpf(TAU - phi0, phi0, float(i) / float(steps))
		points.append(center + Vector2(d, 0) + Vector2(cos(a), sin(a)) * r2)
	return points


## A paper lantern (ফানুস-লণ্ঠন) hanging from top.
static func lantern(ci: CanvasItem, top: Vector2, s: float, color: Color, t: float = 0.0) -> void:
	var swing := 3.0 * sin(t * 2.0 + top.x * 0.05) * s
	var body := top + Vector2(swing, 34.0 * s)
	ci.draw_line(top, body + Vector2(0, -16) * s, Color("5E3B1A"), 2.0 * s)
	ci.draw_circle(body, 26.0 * s, Color(color, 0.25))
	ci.draw_rect(Rect2(body + Vector2(-8, -20) * s, Vector2(16, 6) * s), Color("8A5A2B"))
	ellipse(ci, body, 12.0 * s, 16.0 * s, color)
	ellipse(ci, body, 5.0 * s, 9.0 * s, color.lerp(Color.WHITE, 0.6))
	ci.draw_rect(Rect2(body + Vector2(-6, 15) * s, Vector2(12, 5) * s), Color("8A5A2B"))


## A cow with a flower garland (for Eid ul-Adha).
static func cow(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0) -> void:
	var body := base + Vector2(0, -70) * s
	ellipse(ci, body, 80.0 * s, 42.0 * s, Color("8C5A3C"))
	ellipse(ci, body + Vector2(-20, -6) * s, 22.0 * s, 16.0 * s, Color("F2E6D8"))
	for k in 4:
		var lx := body.x + (-54.0 + 34.0 * float(k)) * s
		ci.draw_line(Vector2(lx, body.y + 24 * s), Vector2(lx, base.y), Color("6E4530"), 13.0 * s)
	var nod := 4.0 * sin(t * 2.0) * s
	var head := body + Vector2(88, -20) * s + Vector2(0, nod)
	ellipse(ci, head, 30.0 * s, 26.0 * s, Color("8C5A3C"))
	ellipse(ci, head + Vector2(14, 12) * s, 18.0 * s, 12.0 * s, Color("E8B9A2"))
	ci.draw_line(head + Vector2(-14, -20) * s, head + Vector2(-26, -40) * s, Color("EFE6C9"), 6.0 * s)
	ci.draw_line(head + Vector2(10, -22) * s, head + Vector2(20, -42) * s, Color("EFE6C9"), 6.0 * s)
	ci.draw_circle(head + Vector2(2, -6) * s, 4.0 * s, Color("1B1B1B"))
	var colors := [Color("E45A5A"), Color("F2B33D"), Color("F7F7F2")]
	for k in 7:
		var a := 0.6 + 0.3 * float(k)
		ci.draw_circle(head + Vector2(-34, 6) * s + Vector2(cos(a), sin(a)) * 30.0 * s, 7.0 * s, colors[k % colors.size()])
	ci.draw_line(body + Vector2(-78, -10) * s, body + Vector2(-92, 26 + 4.0 * sin(t * 3.0)) * s, Color("6E4530"), 4.0 * s)


static func tiger_cub(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0) -> void:
	var body := base + Vector2(0, -40) * s
	ellipse(ci, body, 58.0 * s, 34.0 * s, TIGER)
	for k in 4:
		var x := body.x + (-30.0 + 18.0 * float(k)) * s
		ci.draw_line(Vector2(x, body.y - 30 * s), Vector2(x + 6 * s, body.y - 8 * s), TIGER_STRIPE, 5.0 * s)
	var tail_tip := body + Vector2(-90, -30 + 8.0 * sin(t * 3.0)) * s
	ci.draw_line(body + Vector2(-54, -6) * s, tail_tip, TIGER, 9.0 * s)
	for k in 4:
		var lx := body.x + (-38.0 + 24.0 * float(k)) * s
		ci.draw_line(Vector2(lx, body.y + 20 * s), Vector2(lx, base.y), TIGER, 13.0 * s)
	var head := body + Vector2(56, -26) * s
	ci.draw_circle(head + Vector2(-20, -26) * s, 12.0 * s, TIGER)
	ci.draw_circle(head + Vector2(20, -26) * s, 12.0 * s, TIGER)
	ci.draw_circle(head, 34.0 * s, TIGER)
	ellipse(ci, head + Vector2(0, 12) * s, 20.0 * s, 13.0 * s, Color("FFF4E0"))
	ci.draw_line(head + Vector2(-6, -32) * s, head + Vector2(-2, -18) * s, TIGER_STRIPE, 4.0 * s)
	ci.draw_line(head + Vector2(6, -32) * s, head + Vector2(2, -18) * s, TIGER_STRIPE, 4.0 * s)
	ci.draw_circle(head + Vector2(-12, -4) * s, 4.5 * s, Color("1B1B1B"))
	ci.draw_circle(head + Vector2(12, -4) * s, 4.5 * s, Color("1B1B1B"))
	ci.draw_circle(head + Vector2(0, 8) * s, 4.0 * s, Color("5A2E1B"))


## An Arabic letter (or short text) centred on a point.
static func letter_glyph(ci: CanvasItem, text: String, center: Vector2, size: float, color: Color,
		_tilt: float = 0.0, with_halo: bool = false) -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var font_size := int(maxf(8.0, size))
	var text_size := font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	# Joined shapes are wider: drawn smaller (never squeezed) to fit.
	if text.length() > 1 and text_size.x > size * 1.35:
		font_size = int(maxf(8.0, float(font_size) * size * 1.35 / text_size.x))
		text_size = font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	if with_halo:
		ci.draw_circle(center, size * 0.75, Color(1, 1, 0.9, 0.75))
	var pos := center + Vector2(-text_size.x * 0.5, font.get_ascent(font_size) - text_size.y * 0.5)
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Plain Latin / Bangla text (used for the sleeping "z").
static func draw_text(ci: CanvasItem, text: String, pos: Vector2, size: float, color: Color) -> void:
	var font: Font = UITheme.font_bangla if UITheme.font_bangla else ThemeDB.fallback_font
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(maxf(8.0, size)), color)


static func ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, segments: int = 20) -> void:
	var points := PackedVector2Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(points, color)
