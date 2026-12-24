extends RefCounted
## StoryArt - simple flat pictures drawn in code for the story pages, the
## bridge game, the goodbye card and the hero maker. No image files.
##
## Every function draws on a CanvasItem (call it from _draw()). Scenes are
## drawn inside a Rect2; positions are given as fractions of that rect, and
## sizes scale with its height (a 520 px high rect is scale 1).
##
## Scene kinds (draw_scene):
##   village_calm, storm, letters_gone, doel_meets_hero, paddy, ghat, tea,
##   forest, fair, beach, letters_home, night_sleep, doel_yawn, celebrate,
##   ramadan_moon, iftar, eid_morning, eid_gift_gold, eid_gift_emerald,
##   eid_adha, boishakh_morning, boishakh_mela, boishakh_gift, bijoy_sunrise,
##   bijoy_flag, bijoy_gift, teacher

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")

const SKY_DAY_TOP := Color("8FD0F2")
const SKY_DAY_LOW := Color("DFF3F8")
const SKY_EVENING_TOP := Color("F3A66B")
const SKY_EVENING_LOW := Color("FCE3B3")
const SKY_STORM_TOP := Color("4A5568")
const SKY_STORM_LOW := Color("8A94A6")
const SKY_NIGHT_TOP := Color("1F2A4D")
const SKY_NIGHT_LOW := Color("44507A")
const GRASS := Color("7CC051")
const GRASS_DARK := Color("4E9A3A")
const PADDY := Color("B9D65A")
const WATER := Color("4FA3D9")
const WATER_LIGHT := Color("8CCBEF")
const SAND := Color("F0D9A0")
const MUD := Color("9C7A4F")
const WOOD := Color("8A5A2B")
const WOOD_DARK := Color("5E3B1A")
const ROOF := Color("C9653A")
const WALL := Color("F4E2B8")
const LEAF := Color("3E8E41")
const LEAF_DARK := Color("2E6B30")
const DOEL_BLACK := Color("1D2230")
const DOEL_WHITE := Color("F7F7F2")
const SKIN := Color("C68A5E")
const HAIR := Color("2A1B12")
const TIGER := Color("E98A2C")
const TIGER_STRIPE := Color("3A2412")
const ELEPHANT := Color("9AA3AE")
const ELEPHANT_DARK := Color("6F7883")
const SUN := Color("FFD54A")
const LETTER_INK := Color("1E5128")
## Bangladesh flag colours (green field, red disc).
const FLAG_GREEN := Color("006A4E")
const FLAG_RED := Color("F42A41")
## Pohela Boishakh red and white.
const BOISHAKH_RED := Color(0.80, 0.11, 0.13)
const BOISHAKH_WHITE := Color("FBF7EE")


# =============================================================================
# Whole scenes
# =============================================================================

static func draw_scene(ci: CanvasItem, kind: String, rect: Rect2, t: float = 0.0) -> void:
	var s := rect.size.y / 520.0
	match kind:
		"village_calm":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.84, 0.18), 46.0 * s)
			cloud(ci, _p(rect, 0.22 + 0.02 * sin(t * 0.4), 0.16), 1.0 * s)
			_ground(ci, rect, 0.62, GRASS)
			paddy_rows(ci, rect, 0.70)
			tree(ci, _p(rect, 0.12, 0.62), 1.1 * s)
			maktab(ci, _p(rect, 0.55, 0.62), 1.0 * s, true)
			doel(ci, _p(rect, 0.55, 0.30), 0.8 * s, "happy", t)
		"storm":
			_sky(ci, rect, SKY_STORM_TOP, SKY_STORM_LOW)
			cloud(ci, _p(rect, 0.25, 0.14), 1.4 * s, Color("5D6677"))
			cloud(ci, _p(rect, 0.70, 0.12), 1.6 * s, Color("5D6677"))
			_ground(ci, rect, 0.64, GRASS_DARK)
			tree(ci, _p(rect, 0.14, 0.64), 1.1 * s, 0.25 + 0.05 * sin(t * 3.0))
			maktab(ci, _p(rect, 0.40, 0.64), 0.9 * s, true)
			_rain(ci, rect, t)
			var flying := ["ا", "ب", "ت", "م", "ن", "ل", "ر"]
			for i in flying.size():
				var fx := 0.50 + 0.07 * float(i) + 0.02 * sin(t * 2.0 + float(i))
				var fy := 0.20 + 0.06 * float(i % 3) + 0.03 * cos(t * 2.4 + float(i))
				letter_glyph(ci, flying[i], _p(rect, fx, fy), 54.0 * s, Color(1, 1, 1, 0.95), 0.4 * sin(t + float(i)))
			doel(ci, _p(rect, 0.20, 0.34), 0.7 * s, "scared", t)
		"letters_gone":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.62, GRASS)
			maktab(ci, _p(rect, 0.50, 0.62), 1.2 * s, false)
			doel(ci, _p(rect, 0.27, 0.44), 0.9 * s, "sad_soft", t)
			hero(ci, _p(rect, 0.75, 0.86), 1.0 * s, t)
		"doel_meets_hero":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.12, 0.16), 40.0 * s)
			_ground(ci, rect, 0.66, GRASS)
			tree(ci, _p(rect, 0.80, 0.66), 1.2 * s)
			hero(ci, _p(rect, 0.40, 0.90), 1.3 * s, t)
			doel(ci, _p(rect, 0.58, 0.42 + 0.02 * sin(t * 3.0)), 0.9 * s, "happy", t)
			_heart(ci, _p(rect, 0.50, 0.30), 16.0 * s)
		"paddy":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.84, 0.16), 42.0 * s)
			_ground(ci, rect, 0.52, PADDY)
			paddy_rows(ci, rect, 0.56)
			paddy_rows(ci, rect, 0.72)
			hero(ci, _p(rect, 0.32, 0.92), 1.1 * s, t)
			doel(ci, _p(rect, 0.45, 0.48), 0.7 * s, "happy", t)
			letter_glyph(ci, "ب", _p(rect, 0.70, 0.62), 70.0 * s, LETTER_INK, 0.0, true)
		"ghat":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.48, GRASS)
			_water(ci, rect, 0.56, t)
			boat(ci, _p(rect, 0.58 + 0.01 * sin(t), 0.68), 1.3 * s, true)
			for i in 4:
				ci.draw_rect(Rect2(_p(rect, 0.06 + 0.05 * float(i), 0.52), Vector2(60 * s, 10 * s)), MUD)
			hero(ci, _p(rect, 0.18, 0.62), 0.9 * s, t)
			doel(ci, _p(rect, 0.34, 0.34), 0.7 * s, "happy", t)
			letter_glyph(ci, "س", _p(rect, 0.82, 0.30), 64.0 * s, LETTER_INK, 0.0, true)
		"tea":
			_sky(ci, rect, SKY_EVENING_TOP, SKY_EVENING_LOW)
			sun(ci, _p(rect, 0.80, 0.30), 50.0 * s)
			for row in 5:
				var y := 0.46 + 0.11 * float(row)
				var hill := PackedVector2Array()
				for k in 17:
					var x := float(k) / 16.0
					hill.append(_p(rect, x, y - 0.04 * sin(x * 6.0 + float(row))))
				hill.append(_p(rect, 1.0, 1.0))
				hill.append(_p(rect, 0.0, 1.0))
				ci.draw_colored_polygon(hill, LEAF.lerp(GRASS, 0.18 * float(row)))
			hero(ci, _p(rect, 0.30, 0.92), 1.1 * s, t)
			doel(ci, _p(rect, 0.44, 0.50), 0.7 * s, "happy", t)
			letter_glyph(ci, "ش", _p(rect, 0.68, 0.40), 64.0 * s, Color.WHITE, 0.0, true)
		"forest":
			_sky(ci, rect, Color("9ED9C9"), Color("E3F5EA"))
			_water(ci, rect, 0.72, t)
			for i in 6:
				mangrove(ci, _p(rect, 0.06 + 0.18 * float(i), 0.74), (0.9 + 0.2 * float(i % 2)) * s)
			tiger_cub(ci, _p(rect, 0.66, 0.74), 1.0 * s, t)
			hero(ci, _p(rect, 0.30, 0.86), 1.0 * s, t)
			doel(ci, _p(rect, 0.46, 0.40), 0.7 * s, "happy", t)
		"fair":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.64, SAND.darkened(0.08))
			var stall_colors := [Color("E45A5A"), Color("F2B33D"), Color("4FA3D9"), Color("8E5BC8")]
			for i in 4:
				_stall(ci, _p(rect, 0.12 + 0.24 * float(i), 0.64), 0.9 * s, stall_colors[i])
			_bunting(ci, rect, 0.10)
			hero(ci, _p(rect, 0.50, 0.94), 1.0 * s, t)
			letter_glyph(ci, "ح", _p(rect, 0.30, 0.80), 58.0 * s, LETTER_INK, 0.0, true)
			letter_glyph(ci, "ه", _p(rect, 0.70, 0.80), 58.0 * s, LETTER_INK, 0.0, true)
			doel(ci, _p(rect, 0.62, 0.46), 0.7 * s, "happy", t)
		"beach":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.18, 0.18), 44.0 * s)
			_water(ci, rect, 0.42, t)
			_ground(ci, rect, 0.62, SAND)
			for i in 3:
				var wx := 0.15 + 0.3 * float(i)
				ci.draw_arc(_p(rect, wx, 0.61), 40.0 * s, PI, TAU, 12, Color(1, 1, 1, 0.9), 4.0 * s)
			hero(ci, _p(rect, 0.28, 0.94), 1.0 * s, t)
			doel(ci, _p(rect, 0.42, 0.52), 0.7 * s, "happy", t)
			letter_glyph(ci, "بـ", _p(rect, 0.66, 0.80), 48.0 * s, MUD.darkened(0.2))
			letter_glyph(ci, "ـبـ", _p(rect, 0.76, 0.80), 48.0 * s, MUD.darkened(0.2))
			letter_glyph(ci, "ـب", _p(rect, 0.86, 0.80), 48.0 * s, MUD.darkened(0.2))
		"letters_home":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.86, 0.16), 44.0 * s)
			_ground(ci, rect, 0.64, GRASS)
			maktab(ci, _p(rect, 0.46, 0.64), 1.2 * s, true)
			hero(ci, _p(rect, 0.80, 0.92), 1.0 * s, t)
			doel(ci, _p(rect, 0.64, 0.40 + 0.02 * sin(t * 4.0)), 0.8 * s, "happy", t)
			for i in 6:
				var sp := _p(rect, 0.15 + 0.14 * float(i), 0.12 + 0.05 * float(i % 2))
				_sparkle(ci, sp, (8.0 + 3.0 * sin(t * 3.0 + float(i))) * s, SUN)
		"night_sleep":
			_sky(ci, rect, SKY_NIGHT_TOP, SKY_NIGHT_LOW)
			_moon(ci, _p(rect, 0.80, 0.18), 36.0 * s)
			for i in 9:
				_sparkle(ci, _p(rect, 0.06 + 0.1 * float(i), 0.08 + 0.08 * float(i % 3)), 5.0 * s, Color(1, 1, 0.8, 0.8))
			_ground(ci, rect, 0.70, GRASS_DARK.darkened(0.3))
			tree(ci, _p(rect, 0.45, 0.70), 1.4 * s, 0.0, LEAF_DARK.darkened(0.3))
			doel(ci, _p(rect, 0.45, 0.36), 0.9 * s, "sleep", t)
		"doel_yawn":
			_sky(ci, rect, SKY_EVENING_TOP, SKY_EVENING_LOW)
			sun(ci, _p(rect, 0.82, 0.62), 50.0 * s)
			_ground(ci, rect, 0.70, GRASS_DARK)
			tree(ci, _p(rect, 0.40, 0.70), 1.4 * s)
			doel(ci, _p(rect, 0.40, 0.36), 0.9 * s, "yawn", t)
			hero(ci, _p(rect, 0.70, 0.96), 0.9 * s, t)
		"celebrate":
			_sky(ci, rect, SKY_EVENING_TOP, SKY_EVENING_LOW)
			_ground(ci, rect, 0.66, GRASS)
			hero(ci, _p(rect, 0.40, 0.94), 1.2 * s, t, true)
			doel(ci, _p(rect, 0.60, 0.36 + 0.03 * sin(t * 5.0)), 0.9 * s, "happy", t)
			_confetti(ci, rect, t)
		"ramadan_moon":
			_sky(ci, rect, SKY_NIGHT_TOP, Color("6B5B95"))
			crescent(ci, _p(rect, 0.80, 0.20), 40.0 * s, Color("FFF4C2"))
			for i in 10:
				_sparkle(ci, _p(rect, 0.05 + 0.09 * float(i), 0.07 + 0.07 * float(i % 3)), (4.0 + 1.5 * sin(t * 2.0 + float(i))) * s, Color(1, 1, 0.8, 0.85))
			_ground(ci, rect, 0.70, GRASS_DARK.darkened(0.25))
			mosque(ci, _p(rect, 0.30, 0.70), 1.0 * s, Color("E9E2D0"))
			_lantern_string(ci, rect, 0.36, t)
			hero(ci, _p(rect, 0.66, 0.96), 1.0 * s, t)
			doel(ci, _p(rect, 0.82, 0.52 + 0.02 * sin(t * 3.0)), 0.7 * s, "happy", t)
		"iftar":
			_sky(ci, rect, SKY_EVENING_TOP, SKY_EVENING_LOW)
			sun(ci, _p(rect, 0.84, 0.50), 40.0 * s)
			_ground(ci, rect, 0.62, GRASS)
			_lantern_string(ci, rect, 0.12, t)
			iftar_mat(ci, _p(rect, 0.46, 0.84), 1.0 * s)
			hero(ci, _p(rect, 0.18, 0.96), 1.0 * s, t)
			doel(ci, _p(rect, 0.78, 0.50 + 0.02 * sin(t * 3.0)), 0.75 * s, "happy", t)
			ellipse(ci, _p(rect, 0.83, 0.52), 7.0 * s, 4.0 * s, Color("6B3A1E"))
		"eid_morning":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.86, 0.16), 44.0 * s)
			_ground(ci, rect, 0.66, GRASS)
			mosque(ci, _p(rect, 0.26, 0.66), 1.0 * s, Color("F4EBD6"))
			_bunting(ci, rect, 0.08)
			hero(ci, _p(rect, 0.64, 0.95), 1.2 * s, t, true)
			doel(ci, _p(rect, 0.82, 0.38 + 0.03 * sin(t * 5.0)), 0.8 * s, "happy", t)
			for i in 6:
				_sparkle(ci, _p(rect, 0.45 + 0.09 * float(i), 0.22 + 0.06 * float(i % 2)), (7.0 + 3.0 * sin(t * 3.0 + float(i))) * s, SUN)
		"eid_gift_gold", "eid_gift_emerald":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.66, GRASS)
			_bunting(ci, rect, 0.08)
			var gift_color := Color(0.93, 0.74, 0.25) if kind == "eid_gift_gold" else Color(0.05, 0.55, 0.42)
			hero(ci, _p(rect, 0.36, 0.95), 1.2 * s, t, true, HeroProfile.get_outfit(), gift_color)
			gift_box(ci, _p(rect, 0.64, 0.90), 1.0 * s, gift_color, t)
			doel(ci, _p(rect, 0.80, 0.40 + 0.03 * sin(t * 4.0)), 0.8 * s, "happy", t)
			_confetti(ci, rect, t)
		"eid_adha":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.14, 0.16), 40.0 * s)
			_ground(ci, rect, 0.64, GRASS)
			_bunting(ci, rect, 0.08)
			tree(ci, _p(rect, 0.88, 0.64), 1.1 * s)
			cow(ci, _p(rect, 0.62, 0.90), 1.0 * s, t)
			hero(ci, _p(rect, 0.28, 0.95), 1.1 * s, t)
			doel(ci, _p(rect, 0.44, 0.40 + 0.02 * sin(t * 3.0)), 0.7 * s, "happy", t)
		"boishakh_morning":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.84, 0.18), 46.0 * s)
			_ground(ci, rect, 0.64, GRASS)
			_bunting(ci, rect, 0.08, [BOISHAKH_RED, BOISHAKH_WHITE, Color("F2B33D")])
			tree(ci, _p(rect, 0.12, 0.64), 1.1 * s)
			_alpona(ci, _p(rect, 0.62, 0.86), 1.0 * s)
			hero(ci, _p(rect, 0.42, 0.95), 1.2 * s, t, true)
			doel(ci, _p(rect, 0.66, 0.36 + 0.03 * sin(t * 5.0)), 0.8 * s, "happy", t)
		"boishakh_mela":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			kite(ci, _p(rect, 0.20 + 0.02 * sin(t * 0.9), 0.18), 0.9 * s, BOISHAKH_RED, t)
			kite(ci, _p(rect, 0.72 + 0.02 * cos(t * 1.1), 0.12), 0.7 * s, Color("F2B33D"), t + 1.0)
			_ground(ci, rect, 0.64, SAND.darkened(0.08))
			nagordola(ci, _p(rect, 0.80, 0.64), 1.0 * s, t)
			_stall(ci, _p(rect, 0.14, 0.64), 0.85 * s, BOISHAKH_RED)
			_stall(ci, _p(rect, 0.40, 0.64), 0.85 * s, Color("F2B33D"))
			_bunting(ci, rect, 0.06, [BOISHAKH_RED, BOISHAKH_WHITE])
			hero(ci, _p(rect, 0.56, 0.95), 1.1 * s, t)
			doel(ci, _p(rect, 0.40, 0.30 + 0.03 * sin(t * 4.0)), 0.7 * s, "happy", t)
		"boishakh_gift":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.66, GRASS)
			_bunting(ci, rect, 0.08, [BOISHAKH_RED, BOISHAKH_WHITE, Color("F2B33D")])
			hero(ci, _p(rect, 0.36, 0.95), 1.2 * s, t, true, HeroProfile.get_outfit(), BOISHAKH_RED)
			gift_box(ci, _p(rect, 0.64, 0.90), 1.0 * s, BOISHAKH_WHITE.darkened(0.05), t)
			doel(ci, _p(rect, 0.80, 0.40 + 0.03 * sin(t * 4.0)), 0.8 * s, "happy", t)
			_confetti(ci, rect, t)
		"bijoy_sunrise":
			_sky(ci, rect, Color("F6B57A"), Color("FFE9C2"))
			ci.draw_circle(_p(rect, 0.50, 0.62), 70.0 * s, FLAG_RED)
			_ground(ci, rect, 0.62, FLAG_GREEN.lightened(0.15))
			paddy_rows(ci, rect, 0.70)
			tree(ci, _p(rect, 0.10, 0.62), 1.0 * s)
			tree(ci, _p(rect, 0.90, 0.62), 0.9 * s)
			hero(ci, _p(rect, 0.30, 0.96), 1.0 * s, t)
			doel(ci, _p(rect, 0.70, 0.30 + 0.03 * sin(t * 3.0)), 0.75 * s, "happy", t)
		"bijoy_flag":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			sun(ci, _p(rect, 0.86, 0.16), 40.0 * s)
			_ground(ci, rect, 0.68, GRASS)
			bd_flag(ci, _p(rect, 0.50, 0.70), 1.3 * s, t, 200.0)
			for i in 5:
				_flower(ci, _p(rect, 0.40 + 0.05 * float(i), 0.73), 1.0 * s, [FLAG_RED, Color("F2B33D"), BOISHAKH_WHITE][i % 3])
			hero(ci, _p(rect, 0.22, 0.96), 1.0 * s, t)
			grown_up(ci, _p(rect, 0.82, 0.96), 1.0 * s, t)
			doel(ci, _p(rect, 0.70, 0.30 + 0.02 * sin(t * 3.0)), 0.6 * s, "happy", t)
		"bijoy_gift":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.66, GRASS)
			_bunting(ci, rect, 0.08, [FLAG_GREEN, FLAG_RED])
			hero(ci, _p(rect, 0.36, 0.95), 1.2 * s, t, true)
			bd_flag(ci, _p(rect, 0.50, 0.92), 0.8 * s, t, 200.0)
			doel(ci, _p(rect, 0.74, 0.40 + 0.03 * sin(t * 4.0)), 0.8 * s, "happy", t)
			_sparkle(ci, _p(rect, 0.62, 0.30), 10.0 * s, SUN)
			_sparkle(ci, _p(rect, 0.86, 0.26), 8.0 * s, SUN)
		"teacher":
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.68, Color("E8D3A6"))
			ci.draw_rect(Rect2(_p(rect, 0.40, 0.18), Vector2(0.30 * rect.size.x, 0.36 * rect.size.y)), Color("2E4A3A"))
			ci.draw_rect(Rect2(_p(rect, 0.40, 0.18), Vector2(0.30 * rect.size.x, 0.36 * rect.size.y)), WOOD, false, 8.0 * s)
			letter_glyph(ci, "ب", _p(rect, 0.55, 0.36), 90.0 * s, Color.WHITE)
			hero(ci, _p(rect, 0.30, 0.96), 1.1 * s, t)
			grown_up(ci, _p(rect, 0.80, 0.96), 1.0 * s, t)
			doel(ci, _p(rect, 0.22, 0.30 + 0.02 * sin(t * 3.0)), 0.6 * s, "happy", t)
			_heart(ci, _p(rect, 0.62, 0.62), 14.0 * s)
		_:
			_sky(ci, rect, SKY_DAY_TOP, SKY_DAY_LOW)
			_ground(ci, rect, 0.64, GRASS)


# =============================================================================
# Pieces
# =============================================================================

static func sun(ci: CanvasItem, center: Vector2, radius: float) -> void:
	for i in 12:
		var a := TAU * float(i) / 12.0
		ci.draw_line(center + Vector2(cos(a), sin(a)) * radius * 1.15,
				center + Vector2(cos(a), sin(a)) * radius * 1.45, SUN, maxf(2.0, radius * 0.08))
	ci.draw_circle(center, radius, SUN)


static func cloud(ci: CanvasItem, center: Vector2, s: float, color: Color = Color(1, 1, 1, 0.95)) -> void:
	ci.draw_circle(center + Vector2(-40, 8) * s, 28.0 * s, color)
	ci.draw_circle(center + Vector2(0, -6) * s, 38.0 * s, color)
	ci.draw_circle(center + Vector2(42, 8) * s, 28.0 * s, color)
	ci.draw_rect(Rect2(center + Vector2(-40, 8) * s, Vector2(82, 28) * s), color)


static func tree(ci: CanvasItem, base: Vector2, s: float, bend: float = 0.0, leaf: Color = LEAF) -> void:
	var top := base + Vector2(bend * 60.0, -120.0) * s
	ci.draw_line(base, top, WOOD, 16.0 * s)
	ci.draw_circle(top + Vector2(-30, 10) * s, 46.0 * s, leaf.darkened(0.12))
	ci.draw_circle(top + Vector2(30, 10) * s, 46.0 * s, leaf.darkened(0.12))
	ci.draw_circle(top + Vector2(0, -24) * s, 54.0 * s, leaf)


static func mangrove(ci: CanvasItem, base: Vector2, s: float) -> void:
	for k in 4:
		var foot := base + Vector2(-30.0 + 20.0 * float(k), 0.0) * s
		ci.draw_line(foot, base + Vector2(0, -40) * s, WOOD_DARK, 4.0 * s)
	ci.draw_line(base + Vector2(0, -40) * s, base + Vector2(0, -110) * s, WOOD_DARK, 8.0 * s)
	ci.draw_circle(base + Vector2(-22, -116) * s, 34.0 * s, LEAF_DARK)
	ci.draw_circle(base + Vector2(22, -116) * s, 34.0 * s, LEAF_DARK)
	ci.draw_circle(base + Vector2(0, -140) * s, 38.0 * s, LEAF)


## Village school (maktab): mud walls, tin roof, a slate on the wall.
## with_letters puts letters back on the slate.
static func maktab(ci: CanvasItem, base: Vector2, s: float, with_letters: bool) -> void:
	var w := 220.0 * s
	var h := 120.0 * s
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, h)), WALL)
	var roof := PackedVector2Array([
		base + Vector2(-w * 0.62, -h), base + Vector2(w * 0.62, -h), base + Vector2(0, -h - 80.0 * s),
	])
	ci.draw_colored_polygon(roof, ROOF)
	ci.draw_rect(Rect2(base + Vector2(-24, -70) * s, Vector2(48, 70) * s), WOOD)
	var slate := Rect2(base + Vector2(40, -100) * s, Vector2(64, 44) * s)
	ci.draw_rect(slate, Color("2F4F3A"))
	ci.draw_rect(slate, WOOD, false, 3.0 * s)
	if with_letters:
		letter_glyph(ci, "ا ب ت", slate.get_center(), 22.0 * s, Color.WHITE)
	var left_slate := Rect2(base + Vector2(-104, -100) * s, Vector2(64, 44) * s)
	ci.draw_rect(left_slate, Color("2F4F3A"))
	ci.draw_rect(left_slate, WOOD, false, 3.0 * s)
	if with_letters:
		letter_glyph(ci, "م ن", left_slate.get_center(), 22.0 * s, Color.WHITE)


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


## A crescent moon opening to the right (a real crescent shape, so it shows
## on any sky).
static func crescent(ci: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	ci.draw_colored_polygon(crescent_points(center, radius), color)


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


## A simple village mosque: white walls, a dome and one minaret.
static func mosque(ci: CanvasItem, base: Vector2, s: float, wall: Color) -> void:
	ci.draw_rect(Rect2(base + Vector2(-90, -80) * s, Vector2(180, 80) * s), wall)
	ci.draw_rect(Rect2(base + Vector2(-22, -54) * s, Vector2(44, 54) * s), Color("6B4A2B"))
	ci.draw_circle(base + Vector2(0, -54) * s, 22.0 * s, Color("6B4A2B"))
	ellipse(ci, base + Vector2(0, -88) * s, 54.0 * s, 44.0 * s, Color("3E9C72"))
	ci.draw_rect(Rect2(base + Vector2(-90, -88) * s, Vector2(180, 10) * s), wall)
	ci.draw_line(base + Vector2(0, -132) * s, base + Vector2(0, -150) * s, Color("D9A52A"), 3.0 * s)
	crescent(ci, base + Vector2(0, -158) * s, 8.0 * s, Color("F2C744"))
	ci.draw_rect(Rect2(base + Vector2(100, -170) * s, Vector2(22, 170) * s), wall)
	ellipse(ci, base + Vector2(111, -172) * s, 16.0 * s, 14.0 * s, Color("3E9C72"))
	crescent(ci, base + Vector2(111, -196) * s, 6.0 * s, Color("F2C744"))


## The iftar mat: dates, piyaju, muri and a jug of sherbet.
static func iftar_mat(ci: CanvasItem, center: Vector2, s: float) -> void:
	ellipse(ci, center, 210.0 * s, 46.0 * s, Color("C9653A"))
	ellipse(ci, center, 196.0 * s, 38.0 * s, Color("E8A25A"))
	ellipse(ci, center + Vector2(-110, -6) * s, 42.0 * s, 14.0 * s, Color.WHITE)
	for k in 4:
		ellipse(ci, center + Vector2(-128 + 12 * k, -10) * s, 6.0 * s, 4.0 * s, Color("6B3A1E"))
	ellipse(ci, center + Vector2(-10, -4) * s, 46.0 * s, 15.0 * s, Color.WHITE)
	for k in 5:
		ci.draw_circle(center + Vector2(-34 + 12 * k, -8 + 3 * (k % 2)) * s, 5.0 * s, Color("D98B2B"))
	ellipse(ci, center + Vector2(96, -6) * s, 40.0 * s, 14.0 * s, Color.WHITE)
	ellipse(ci, center + Vector2(96, -10) * s, 30.0 * s, 9.0 * s, Color("F3E2B3"))
	ci.draw_rect(Rect2(center + Vector2(150, -52) * s, Vector2(26, 44) * s), Color(1, 0.55, 0.55, 0.85))


static func gift_box(ci: CanvasItem, base: Vector2, s: float, color: Color, t: float = 0.0) -> void:
	var hop := absf(sin(t * 3.0)) * 6.0 * s
	var box := Rect2(base + Vector2(-56, -100) * s + Vector2(0, -hop), Vector2(112, 100) * s)
	ci.draw_rect(box, color)
	ci.draw_rect(Rect2(box.position + Vector2(-8, -24) * s, Vector2(128, 26) * s), color.darkened(0.15))
	ci.draw_rect(Rect2(box.position + Vector2(48, -24) * s, Vector2(16, 124) * s), Color("E45A5A"))
	ci.draw_circle(box.position + Vector2(44, -32) * s, 14.0 * s, Color("E45A5A"))
	ci.draw_circle(box.position + Vector2(68, -32) * s, 14.0 * s, Color("E45A5A"))


## A grown-up (আম্মু or আব্বু) sitting and listening, kept simple.
static func grown_up(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0) -> void:
	var body := base + Vector2(0, -60) * s
	ci.draw_colored_polygon(PackedVector2Array([
		body + Vector2(-46, -90) * s, body + Vector2(46, -90) * s,
		body + Vector2(70, 60) * s, body + Vector2(-70, 60) * s,
	]), Color("7A4E8C"))
	var head := body + Vector2(0, -124) * s + Vector2(0, 2.0 * sin(t * 2.0)) * s
	ci.draw_circle(head + Vector2(0, 4) * s, 42.0 * s, Color("EDE3F0"))
	ci.draw_circle(head, 32.0 * s, SKIN)
	ci.draw_circle(head + Vector2(-11, -2) * s, 4.0 * s, Color("2A1B12"))
	ci.draw_circle(head + Vector2(11, -2) * s, 4.0 * s, Color("2A1B12"))
	ci.draw_arc(head + Vector2(0, 8) * s, 11.0 * s, 0.3, PI - 0.3, 8, Color("7A3B22"), 3.0 * s)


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


static func elephant(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0) -> void:
	var body := base + Vector2(0, -60) * s
	ellipse(ci, body, 74.0 * s, 48.0 * s, ELEPHANT)
	for k in 4:
		var lx := body.x + (-48.0 + 30.0 * float(k)) * s
		ci.draw_rect(Rect2(Vector2(lx - 10 * s, body.y + 20 * s), Vector2(20, 40) * s), ELEPHANT)
	var head := body + Vector2(70, -22) * s
	ellipse(ci, head + Vector2(-16, 0) * s, 26.0 * s, 34.0 * s, ELEPHANT_DARK)
	ci.draw_circle(head, 36.0 * s, ELEPHANT)
	var swing := 10.0 * sin(t * 2.0)
	var trunk := PackedVector2Array([
		head + Vector2(22, 6) * s, head + Vector2(40, 40) * s,
		head + Vector2(46 + swing, 70) * s, head + Vector2(34 + swing, 74) * s,
		head + Vector2(26, 44) * s, head + Vector2(10, 16) * s,
	])
	ci.draw_colored_polygon(trunk, ELEPHANT)
	ci.draw_circle(head + Vector2(10, -8) * s, 4.5 * s, Color("1B1B1B"))
	ci.draw_line(body + Vector2(-72, -8) * s, body + Vector2(-86, 16) * s, ELEPHANT_DARK, 4.0 * s)


## An Arabic letter (or short text) centred on a point.
static func letter_glyph(ci: CanvasItem, text: String, center: Vector2, size: float, color: Color,
		_tilt: float = 0.0, with_halo: bool = false) -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var font_size := int(maxf(8.0, size))
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	# Joined shapes are wider: drawn smaller (never squeezed) to fit.
	if text.length() > 1 and text_size.x > size * 1.35:
		font_size = int(maxf(8.0, float(font_size) * size * 1.35 / text_size.x))
		text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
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


static func paddy_rows(ci: CanvasItem, rect: Rect2, y_frac: float) -> void:
	var s := rect.size.y / 520.0
	var y := rect.position.y + rect.size.y * y_frac
	var x := rect.position.x + 10.0 * s
	while x < rect.end.x:
		ci.draw_line(Vector2(x, y), Vector2(x - 6 * s, y - 22 * s), GRASS_DARK, 3.0 * s)
		ci.draw_line(Vector2(x, y), Vector2(x + 6 * s, y - 24 * s), GRASS_DARK, 3.0 * s)
		x += 26.0 * s


# =============================================================================
# Inner helpers
# =============================================================================

static func _p(rect: Rect2, fx: float, fy: float) -> Vector2:
	return rect.position + Vector2(rect.size.x * fx, rect.size.y * fy)


static func _sky(ci: CanvasItem, rect: Rect2, top: Color, low: Color) -> void:
	var bands := 8
	for i in bands:
		var f := float(i) / float(bands)
		var band := Rect2(rect.position + Vector2(0, rect.size.y * f), Vector2(rect.size.x, rect.size.y / float(bands) + 1.0))
		ci.draw_rect(band, top.lerp(low, f))


static func _ground(ci: CanvasItem, rect: Rect2, from_y: float, color: Color) -> void:
	var top := rect.position.y + rect.size.y * from_y
	ci.draw_rect(Rect2(Vector2(rect.position.x, top), Vector2(rect.size.x, rect.end.y - top)), color)


static func _water(ci: CanvasItem, rect: Rect2, from_y: float, t: float) -> void:
	var s := rect.size.y / 520.0
	_ground(ci, rect, from_y, WATER)
	var top := rect.position.y + rect.size.y * from_y
	for row in 3:
		var y := top + (20.0 + 30.0 * float(row)) * s
		var x := rect.position.x + fmod(t * 20.0 + float(row) * 40.0, 80.0) * s
		while x < rect.end.x:
			ci.draw_arc(Vector2(x, y), 14.0 * s, PI + 0.4, TAU - 0.4, 6, WATER_LIGHT, 3.0 * s)
			x += 80.0 * s


static func _rain(ci: CanvasItem, rect: Rect2, t: float) -> void:
	var s := rect.size.y / 520.0
	for i in 40:
		var fx := fmod(float(i) * 0.137 + t * 0.15, 1.0)
		var fy := fmod(float(i) * 0.291 + t * 0.9, 1.0)
		var p := _p(rect, fx, fy)
		ci.draw_line(p, p + Vector2(-8, 22) * s, Color(0.85, 0.9, 1.0, 0.7), 2.0 * s)


static func _moon(ci: CanvasItem, center: Vector2, radius: float) -> void:
	ci.draw_circle(center, radius, Color("FFF4C2"))
	ci.draw_circle(center + Vector2(radius * 0.45, -radius * 0.2), radius * 0.85, SKY_NIGHT_TOP)


static func _sparkle(ci: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	ci.draw_line(center + Vector2(-size, 0), center + Vector2(size, 0), color, maxf(1.5, size * 0.25))
	ci.draw_line(center + Vector2(0, -size), center + Vector2(0, size), color, maxf(1.5, size * 0.25))


static func _heart(ci: CanvasItem, center: Vector2, size: float) -> void:
	var red := Color("E5534B")
	ci.draw_circle(center + Vector2(-size * 0.5, 0), size * 0.6, red)
	ci.draw_circle(center + Vector2(size * 0.5, 0), size * 0.6, red)
	ci.draw_colored_polygon(PackedVector2Array([
		center + Vector2(-size * 1.05, size * 0.2), center + Vector2(size * 1.05, size * 0.2),
		center + Vector2(0, size * 1.3),
	]), red)


static func _stall(ci: CanvasItem, base: Vector2, s: float, color: Color) -> void:
	ci.draw_rect(Rect2(base + Vector2(-60, -90) * s, Vector2(120, 90) * s), Color("F7E7C4"))
	var roof := PackedVector2Array([
		base + Vector2(-72, -90) * s, base + Vector2(72, -90) * s, base + Vector2(0, -140) * s,
	])
	ci.draw_colored_polygon(roof, color)
	for k in 3:
		ci.draw_circle(base + Vector2(-34 + 34 * k, -40) * s, 12.0 * s, color.lerp(Color.WHITE, 0.3))


static func _bunting(ci: CanvasItem, rect: Rect2, y_frac: float, palette: Array = []) -> void:
	var s := rect.size.y / 520.0
	var y := rect.position.y + rect.size.y * y_frac
	ci.draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color("7A5A3A"), 2.0 * s)
	var colors := palette if not palette.is_empty() else [Color("E45A5A"), Color("F2B33D"), Color("4FA3D9"), Color("6FB24A")]
	var x := rect.position.x + 20.0 * s
	var i := 0
	while x < rect.end.x - 20.0 * s:
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(x - 14 * s, y), Vector2(x + 14 * s, y), Vector2(x, y + 26 * s),
		]), colors[i % colors.size()])
		x += 44.0 * s
		i += 1


static func _confetti(ci: CanvasItem, rect: Rect2, t: float) -> void:
	var colors := [Color("E45A5A"), Color("F2B33D"), Color("4FA3D9"), Color("6FB24A"), Color("C86BD9")]
	for i in 36:
		var fx := fmod(float(i) * 0.173, 1.0)
		var fy := fmod(float(i) * 0.311 + t * 0.25, 1.0)
		var p := _p(rect, fx, fy * 0.8)
		ci.draw_rect(Rect2(p, Vector2(8, 12) * (rect.size.y / 520.0)), colors[i % colors.size()])


## A string of lanterns across the top of a picture.
static func _lantern_string(ci: CanvasItem, rect: Rect2, y_frac: float, t: float) -> void:
	var s := rect.size.y / 520.0
	var y := rect.position.y + rect.size.y * y_frac
	ci.draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color("7A5A3A"), 2.0 * s)
	var colors := [Color("F2B33D"), Color("E45A5A"), Color("4FC3A1"), Color("C86BD9")]
	var x := rect.position.x + 60.0 * s
	var i := 0
	while x < rect.end.x - 40.0 * s:
		lantern(ci, Vector2(x, y), s, colors[i % colors.size()], t)
		x += 120.0 * s
		i += 1


## The Bangladesh flag on a bamboo pole: green field, red disc a little
## toward the pole (10:6, disc radius 1/5 of the length). `base` is the
## pole's foot; the cloth waves gently.
static func bd_flag(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0, pole_height: float = 180.0) -> void:
	var top := base + Vector2(0, -pole_height) * s
	ci.draw_line(base, top + Vector2(0, -6) * s, WOOD, 6.0 * s)
	ci.draw_circle(top + Vector2(0, -8) * s, 5.0 * s, SUN)
	var w := 100.0 * s
	var h := 60.0 * s
	var cols := 10
	var wave := func(x: float) -> float:
		return sin(t * 3.0 - x / w * 4.0) * 4.0 * s * (x / w)
	for i in cols:
		var x0 := w * float(i) / float(cols)
		var x1 := w * float(i + 1) / float(cols)
		ci.draw_colored_polygon(PackedVector2Array([
			top + Vector2(x0, wave.call(x0)), top + Vector2(x1, wave.call(x1)),
			top + Vector2(x1, h + wave.call(x1)), top + Vector2(x0, h + wave.call(x0)),
		]), FLAG_GREEN)
	var cx := w * 0.45
	ci.draw_circle(top + Vector2(cx, h * 0.5 + wave.call(cx)), w * 0.2, FLAG_RED)


## A paper kite (ঘুড়ি) with a wavy tail.
static func kite(ci: CanvasItem, center: Vector2, s: float, color: Color, t: float = 0.0) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -40) * s, center + Vector2(30, 0) * s,
		center + Vector2(0, 46) * s, center + Vector2(-30, 0) * s,
	])
	ci.draw_colored_polygon(pts, color)
	ci.draw_line(pts[0], pts[2], color.darkened(0.3), 2.0 * s)
	ci.draw_line(pts[1], pts[3], color.darkened(0.3), 2.0 * s)
	var prev := pts[2]
	for i in 6:
		var p := pts[2] + Vector2(10.0 * sin(t * 3.0 + float(i)), 14.0 * float(i + 1)) * s
		ci.draw_line(prev, p, Color("7A5A3A"), 2.0 * s)
		prev = p


## A small fair wheel (নাগরদোলা) turning slowly.
static func nagordola(ci: CanvasItem, base: Vector2, s: float, t: float = 0.0) -> void:
	var hub := base + Vector2(0, -120) * s
	var r := 90.0 * s
	ci.draw_line(base + Vector2(-60, 0) * s, hub, WOOD, 8.0 * s)
	ci.draw_line(base + Vector2(60, 0) * s, hub, WOOD, 8.0 * s)
	ci.draw_arc(hub, r, 0.0, TAU, 40, WOOD_DARK, 5.0 * s)
	var seat_colors := [Color("E45A5A"), Color("F2B33D"), Color("4FA3D9"), Color("6FB24A"), Color("C86BD9"), Color("F2994A")]
	for i in 6:
		var a := t * 0.4 + TAU * float(i) / 6.0
		var p := hub + Vector2(cos(a), sin(a)) * r
		ci.draw_line(hub, p, WOOD_DARK, 3.0 * s)
		ci.draw_rect(Rect2(p + Vector2(-14, 2) * s, Vector2(28, 18) * s), seat_colors[i])
	ci.draw_circle(hub, 9.0 * s, WOOD)


## A simple round floor pattern (আলপনা) in white on red earth.
static func _alpona(ci: CanvasItem, center: Vector2, s: float) -> void:
	ellipse(ci, center, 120.0 * s, 34.0 * s, BOISHAKH_RED.darkened(0.1))
	for i in 12:
		var a := TAU * float(i) / 12.0
		ellipse(ci, center + Vector2(cos(a) * 78.0, sin(a) * 20.0) * s, 12.0 * s, 5.0 * s, BOISHAKH_WHITE)
	ellipse(ci, center, 40.0 * s, 12.0 * s, BOISHAKH_WHITE)
	ellipse(ci, center, 22.0 * s, 6.0 * s, Color("F2B33D"))


## A small flower on a short stem.
static func _flower(ci: CanvasItem, base: Vector2, s: float, color: Color) -> void:
	var head := base + Vector2(0, -26) * s
	ci.draw_line(base, head, LEAF, 3.0 * s)
	for i in 5:
		var a := TAU * float(i) / 5.0
		ci.draw_circle(head + Vector2(cos(a), sin(a)) * 7.0 * s, 6.0 * s, color)
	ci.draw_circle(head, 4.0 * s, SUN)
