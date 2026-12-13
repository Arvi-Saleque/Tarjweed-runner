extends RefCounted
## LetterPictures - one memory picture per letter for the letter album.
##
## Each picture is a thing from a Bangladeshi child's day whose shape looks
## like the letter, with the letter's dots as small things around it:
## ب is a boat with a fish under it (one dot below), ت the same boat with
## two birds above (two dots above), and so on. The letter itself is drawn
## over the picture so the child sees the match. Letters never get faces.
##
## A picture "colours in" once the child has picked that letter right at
## least UNLOCK_RIGHT times (in runs or mini-games).

const StoryArt = preload("res://scripts/story/story_art.gd")

const UNLOCK_RIGHT := 2
const SEEN_KEY := "album_seen"

## id -> [what the picture is (Bangla), kind of drawing]
const PICTURES: Dictionary = {
	"01_alif": ["সোজা খুঁটি", "pole"],
	"02_ba": ["নৌকা, নিচে একটা মাছ", "boat_fish_below"],
	"03_ta": ["নৌকা, উপরে দুটো পাখি", "boat_two_birds"],
	"04_tha": ["নৌকা, উপরে তিনটে তারা", "boat_three_stars"],
	"05_jim": ["বড়শি, ভেতরে একটা মাছ", "hook_fish"],
	"06_hha": ["খালি বড়শি", "hook"],
	"07_kha": ["বড়শি, উপরে একটা ফোঁটা", "hook_drop"],
	"08_dal": ["পাহাড়ের ঢাল", "slope"],
	"09_dhal": ["পাহাড়ের ঢাল, উপরে একটা পাখি", "slope_bird"],
	"10_ra": ["পার্কের স্লিপ", "slide"],
	"11_zay": ["স্লিপ, উপরে একটা বল", "slide_ball"],
	"12_sin": ["নদীর ঢেউ", "waves"],
	"13_shin": ["ঢেউ, উপরে তিন ফোঁটা বৃষ্টি", "waves_rain"],
	"14_sad": ["পানিতে ভাসা হাঁস", "duck"],
	"15_dad": ["হাঁস, উপরে একটা ফড়িং", "duck_fly"],
	"16_taa": ["খুঁটিতে বাঁধা নৌকা", "boat_pole"],
	"17_zaa": ["খুঁটিতে বাঁধা নৌকা, পাশে পাখি", "boat_pole_bird"],
	"18_ain": ["বকের বাঁকা গলা", "heron"],
	"19_ghain": ["বকের গলা, উপরে চাঁদ", "heron_moon"],
	"20_fa": ["চায়ের কাপ, উপরে এক ফোঁটা", "cup_one"],
	"21_qaf": ["বড় বাটি-কাপ, উপরে দুই ফোঁটা", "cup_two"],
	"22_kaf": ["ছোট্ট চেয়ার", "chair"],
	"23_lam": ["ছাতার বাঁকা বাঁট", "umbrella"],
	"24_mim": ["গোল মাথার মাছ", "fish"],
	"25_nun": ["বাটিতে একটা মার্বেল", "bowl_marble"],
	"26_waw": ["শামুক", "snail"],
	"27_ha": ["রসগোল্লা", "sweet"],
	"28_ya": ["হাঁস, নিচে দুটো ডিম", "duck_eggs"],
}

const COL_PICTURE := Color("8A5A2B")
const COL_WATER := Color("8CCBEF")
const COL_THING := Color("E3A41E")
const COL_LETTER := Color(0.12, 0.32, 0.16, 0.62)


static func get_caption(letter_id: String) -> String:
	return str(PICTURES.get(letter_id, ["", ""])[0])


static func get_right_count(letter_id: String) -> int:
	var stats: Dictionary = ListenManager.get_letter_stats()
	var entry = stats.get(letter_id, {})
	if entry is Dictionary:
		return int((entry as Dictionary).get("right", 0))
	return 0


static func is_unlocked(letter_id: String) -> bool:
	return get_right_count(letter_id) >= UNLOCK_RIGHT


## Letters whose picture opened since the album was last looked at.
static func get_new_unlocked() -> Array[String]:
	var seen_raw = SaveManager.get_setting(SEEN_KEY, [])
	var seen: Array = seen_raw if seen_raw is Array else []
	var fresh: Array[String] = []
	for letter_id in PICTURES.keys():
		if is_unlocked(str(letter_id)) and not seen.has(str(letter_id)):
			fresh.append(str(letter_id))
	return fresh


static func mark_all_seen() -> void:
	var seen: Array = []
	for letter_id in PICTURES.keys():
		if is_unlocked(str(letter_id)):
			seen.append(str(letter_id))
	SaveManager.set_setting(SEEN_KEY, seen)
	SaveManager.save_now()


## Draws the picture for a letter inside rect. Locked: a soft grey card
## with a question mark.
static func draw_picture(ci: CanvasItem, letter_id: String, rect: Rect2, unlocked: bool, t: float = 0.0) -> void:
	var s := rect.size.y / 200.0
	var c := rect.get_center()
	ci.draw_rect(rect, Color("FFFDF5") if unlocked else Color("E4E2D8"))
	if not unlocked:
		StoryArt.letter_glyph(ci, "?", c, 90.0 * s, Color("B1AEA2"))
		return
	var kind := str(PICTURES.get(letter_id, ["", ""])[1])
	_draw_kind(ci, kind, c, s, t)
	var letter: Dictionary = ListenManager.get_letter(letter_id)
	StoryArt.letter_glyph(ci, str(letter.get("letter", "")), c + Vector2(0, -6) * s, 110.0 * s, COL_LETTER)


static func _draw_kind(ci: CanvasItem, kind: String, c: Vector2, s: float, t: float) -> void:
	match kind:
		"pole":
			ci.draw_line(c + Vector2(0, -70) * s, c + Vector2(0, 70) * s, COL_PICTURE, 14.0 * s)
			ci.draw_line(c + Vector2(-30, 70) * s, c + Vector2(30, 70) * s, Color("6FB24A"), 8.0 * s)
		"boat_fish_below", "boat_two_birds", "boat_three_stars":
			_water_line(ci, c, s, t)
			_boat(ci, c + Vector2(0, 10) * s, s)
			if kind == "boat_fish_below":
				_fish(ci, c + Vector2(0, 62) * s, 0.6 * s, Color("F2994A"))
			elif kind == "boat_two_birds":
				_bird(ci, c + Vector2(-16, -64) * s, s)
				_bird(ci, c + Vector2(16, -70) * s, s)
			else:
				for i in 3:
					_star(ci, c + Vector2(-26 + 26 * i, -66 - 12 * (i % 2)) * s, 10.0 * s)
		"hook_fish", "hook", "hook_drop":
			ci.draw_line(c + Vector2(40, -80) * s, c + Vector2(40, -20) * s, Color("6A6A6A"), 3.0 * s)
			ci.draw_arc(c + Vector2(10, 10) * s, 34.0 * s, -PI * 0.5, PI * 1.2, 16, Color("6A6A6A"), 6.0 * s)
			if kind == "hook_fish":
				_fish(ci, c + Vector2(10, 18) * s, 0.45 * s, Color("F2994A"))
			elif kind == "hook_drop":
				_drop(ci, c + Vector2(-10, -60) * s, 12.0 * s)
		"slope", "slope_bird":
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-70, 60) * s, c + Vector2(60, 60) * s, c + Vector2(20, -40) * s,
			]), Color("7CC051"))
			if kind == "slope_bird":
				_bird(ci, c + Vector2(10, -70) * s, s)
		"slide", "slide_ball":
			ci.draw_line(c + Vector2(30, -50) * s, c + Vector2(30, 60) * s, Color("4FA3D9"), 6.0 * s)
			ci.draw_line(c + Vector2(30, -50) * s, c + Vector2(-60, 60) * s, Color("E45A5A"), 12.0 * s)
			if kind == "slide_ball":
				ci.draw_circle(c + Vector2(40, -74) * s, 13.0 * s, Color("F2B33D"))
		"waves", "waves_rain":
			for row in 2:
				for k in 3:
					ci.draw_arc(c + Vector2(-50 + 50 * k, 20 + 30 * row) * s, 22.0 * s, 0.0, PI, 10, COL_WATER, 6.0 * s)
			if kind == "waves_rain":
				for k in 3:
					_drop(ci, c + Vector2(-26 + 26 * k, -66 + 8 * (k % 2)) * s, 9.0 * s)
		"duck", "duck_fly", "duck_eggs":
			_water_line(ci, c, s, t)
			_duck(ci, c + Vector2(0, 10) * s, s)
			if kind == "duck_fly":
				_dragonfly(ci, c + Vector2(0, -72) * s, s, t)
			elif kind == "duck_eggs":
				StoryArt.ellipse(ci, c + Vector2(-14, 68) * s, 9.0 * s, 12.0 * s, Color("F7F2E4"))
				StoryArt.ellipse(ci, c + Vector2(14, 68) * s, 9.0 * s, 12.0 * s, Color("F7F2E4"))
		"boat_pole", "boat_pole_bird":
			_water_line(ci, c, s, t)
			_boat(ci, c + Vector2(-10, 20) * s, 0.9 * s)
			ci.draw_line(c + Vector2(-30, -70) * s, c + Vector2(-30, 40) * s, COL_PICTURE, 9.0 * s)
			ci.draw_line(c + Vector2(-30, -10) * s, c + Vector2(20, 14) * s, Color("D9B47A"), 2.0 * s)
			if kind == "boat_pole_bird":
				_bird(ci, c + Vector2(20, -64) * s, s)
		"heron", "heron_moon":
			ci.draw_arc(c + Vector2(10, -24) * s, 30.0 * s, PI * 0.2, PI * 1.5, 14, Color.WHITE, 9.0 * s)
			StoryArt.ellipse(ci, c + Vector2(6, 40) * s, 40.0 * s, 22.0 * s, Color.WHITE)
			ci.draw_line(c + Vector2(0, 60) * s, c + Vector2(0, 86) * s, Color("D9A441"), 3.0 * s)
			ci.draw_line(c + Vector2(16, 60) * s, c + Vector2(16, 86) * s, Color("D9A441"), 3.0 * s)
			if kind == "heron_moon":
				ci.draw_circle(c + Vector2(30, -78) * s, 13.0 * s, Color("FFF4C2"))
		"cup_one", "cup_two":
			var w := 46.0 if kind == "cup_one" else 60.0
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-w, 0) * s, c + Vector2(w, 0) * s, c + Vector2(w * 0.7, 50) * s, c + Vector2(-w * 0.7, 50) * s,
			]), Color("F4F1E6"))
			ci.draw_arc(c + Vector2(w + 4, 18) * s, 14.0 * s, -PI * 0.5, PI * 0.5, 8, Color("F4F1E6"), 5.0 * s)
			ci.draw_line(c + Vector2(-w, 2) * s, c + Vector2(w, 2) * s, Color("A0522D"), 5.0 * s)
			if kind == "cup_one":
				_drop(ci, c + Vector2(0, -52) * s, 12.0 * s)
			else:
				_drop(ci, c + Vector2(-16, -52) * s, 11.0 * s)
				_drop(ci, c + Vector2(16, -58) * s, 11.0 * s)
		"chair":
			ci.draw_line(c + Vector2(30, -70) * s, c + Vector2(30, 60) * s, COL_PICTURE, 9.0 * s)
			ci.draw_line(c + Vector2(-40, 10) * s, c + Vector2(30, 10) * s, COL_PICTURE, 9.0 * s)
			ci.draw_line(c + Vector2(-40, 10) * s, c + Vector2(-40, 60) * s, COL_PICTURE, 9.0 * s)
		"umbrella":
			ci.draw_arc(c + Vector2(20, -50) * s, 50.0 * s, PI, TAU, 12, Color("3E7CC9"), 14.0 * s)
			ci.draw_line(c + Vector2(20, -50) * s, c + Vector2(20, 40) * s, Color("333333"), 6.0 * s)
			ci.draw_arc(c + Vector2(0, 40) * s, 20.0 * s, 0.0, PI, 8, Color("333333"), 6.0 * s)
		"fish":
			_water_line(ci, c + Vector2(0, 30) * s, s, t)
			_fish(ci, c + Vector2(-10, 10) * s, 1.0 * s, Color("F2994A"))
		"bowl_marble":
			ci.draw_arc(c + Vector2(0, 0) * s, 50.0 * s, 0.0, PI, 14, Color("C9653A"), 12.0 * s)
			ci.draw_circle(c + Vector2(0, -36) * s, 12.0 * s, Color("4FA3D9"))
			ci.draw_circle(c + Vector2(-3, -39) * s, 4.0 * s, Color(1, 1, 1, 0.8))
		"snail":
			StoryArt.ellipse(ci, c + Vector2(0, 52) * s, 60.0 * s, 12.0 * s, Color("B8A07A"))
			ci.draw_circle(c + Vector2(6, 10) * s, 38.0 * s, Color("D9A441"))
			ci.draw_arc(c + Vector2(6, 10) * s, 22.0 * s, 0.0, TAU * 0.8, 14, Color("8A5A2B"), 5.0 * s)
			ci.draw_line(c + Vector2(-50, 40) * s, c + Vector2(-60, 14) * s, Color("B8A07A"), 5.0 * s)
		"sweet":
			StoryArt.ellipse(ci, c + Vector2(0, 40) * s, 70.0 * s, 22.0 * s, Color("E9D8B0"))
			ci.draw_circle(c + Vector2(0, 6) * s, 40.0 * s, Color("FFF7E6"))
			ci.draw_circle(c + Vector2(-12, -6) * s, 10.0 * s, Color(1, 1, 1, 0.9))
		_:
			ci.draw_circle(c, 40.0 * s, COL_THING)


static func _water_line(ci: CanvasItem, c: Vector2, s: float, t: float) -> void:
	for k in 4:
		var x := -75.0 + 50.0 * float(k) + 6.0 * sin(t * 2.0)
		ci.draw_arc(c + Vector2(x, 44) * s, 14.0 * s, PI + 0.4, TAU - 0.4, 6, COL_WATER, 4.0 * s)


static func _boat(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-80, -14) * s, c + Vector2(80, -14) * s, c + Vector2(56, 22) * s, c + Vector2(-56, 22) * s,
	]), COL_PICTURE)
	ci.draw_line(c + Vector2(-80, -14) * s, c + Vector2(80, -14) * s, Color("5E3B1A"), 5.0 * s)


## A friendly fish shape (no face, as the plan asks for letters and their
## pictures to stay plain).
static func _fish(ci: CanvasItem, c: Vector2, s: float, color: Color) -> void:
	StoryArt.ellipse(ci, c, 48.0 * s, 26.0 * s, color)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-40, 0) * s, c + Vector2(-72, -24) * s, c + Vector2(-72, 24) * s,
	]), color.darkened(0.15))


static func _bird(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_arc(c + Vector2(-8, 0) * s, 9.0 * s, PI + 0.3, TAU - 0.2, 6, Color("1D2230"), 3.0 * s)
	ci.draw_arc(c + Vector2(8, 0) * s, 9.0 * s, PI + 0.2, TAU - 0.3, 6, Color("1D2230"), 3.0 * s)


static func _star(ci: CanvasItem, c: Vector2, r: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		var rr := r if i % 2 == 0 else r * 0.45
		points.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(points, Color("F2B33D"))


static func _drop(ci: CanvasItem, c: Vector2, r: float) -> void:
	ci.draw_circle(c, r, Color("4FA3D9"))
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-r * 0.9, -r * 0.3), c + Vector2(r * 0.9, -r * 0.3), c + Vector2(0, -r * 2.0),
	]), Color("4FA3D9"))


static func _duck(ci: CanvasItem, c: Vector2, s: float) -> void:
	StoryArt.ellipse(ci, c + Vector2(0, 10) * s, 56.0 * s, 26.0 * s, Color.WHITE)
	ci.draw_circle(c + Vector2(40, -24) * s, 18.0 * s, Color.WHITE)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(54, -26) * s, c + Vector2(74, -20) * s, c + Vector2(54, -16) * s,
	]), Color("F2994A"))


static func _dragonfly(ci: CanvasItem, c: Vector2, s: float, t: float) -> void:
	var flap := 4.0 * sin(t * 12.0)
	ci.draw_line(c + Vector2(-18, 0) * s, c + Vector2(18, 0) * s, Color("3E7CC9"), 4.0 * s)
	StoryArt.ellipse(ci, c + Vector2(-2, -8 - flap) * s, 12.0 * s, 5.0 * s, Color(0.8, 0.9, 1.0, 0.8))
	StoryArt.ellipse(ci, c + Vector2(6, -8 - flap) * s, 12.0 * s, 5.0 * s, Color(0.8, 0.9, 1.0, 0.8))
