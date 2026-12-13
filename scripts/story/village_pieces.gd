extends RefCounted
## VillagePieces - the things a child can put in "আমার গ্রাম" (my village).
##
## A few are always there (hut, clay pot, trees, ducks, a tube well, the
## child's own hero, ...). Finishing a stage opens one thing from that
## stage's place (a cow, a boat, a tea bush, a tiger cub, the fair's
## nagordola, a coconut tree). Every letter picture the child has opened in
## the album can stand in the village too, on a little wooden board.
## Everything is drawn in code from its base point (where it stands); s = 1
## is about 130 px tall.

const StoryArt = preload("res://scripts/story/story_art.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")

const LETTER_PREFIX := "letter:"

## id -> [Bangla name, stage that opens it (0 = always), width, height]
const PIECES: Dictionary = {
	"hut": ["কুঁড়েঘর", 0, 170.0, 150.0],
	"pot": ["মাটির হাঁড়ি", 0, 80.0, 80.0],
	"mango_tree": ["আমগাছ", 0, 150.0, 190.0],
	"banana": ["কলাগাছ", 0, 120.0, 170.0],
	"haystack": ["খড়ের গাদা", 0, 130.0, 120.0],
	"duck": ["হাঁস", 0, 90.0, 70.0],
	"hen": ["মুরগি", 0, 80.0, 80.0],
	"flower_bush": ["ফুলের ঝোপ", 0, 110.0, 80.0],
	"tubewell": ["চাপকল", 0, 90.0, 130.0],
	"fence": ["বাঁশের বেড়া", 0, 150.0, 80.0],
	"hero": ["আমি", 0, 90.0, 160.0],
	"cow": ["গরু", 1, 170.0, 120.0],
	"boat": ["নৌকা", 2, 170.0, 90.0],
	"tea_bush": ["চায়ের ঝোপ", 3, 130.0, 80.0],
	"tiger_cub": ["বাঘের ছানা", 4, 140.0, 90.0],
	"nagordola": ["নাগরদোলা", 5, 150.0, 190.0],
	"coconut": ["নারকেল গাছ", 6, 130.0, 210.0],
}
const ORDER: Array[String] = [
	"hut", "mango_tree", "pot", "duck", "hen", "haystack", "banana", "flower_bush",
	"tubewell", "fence", "hero", "cow", "boat", "tea_bush", "tiger_cub", "nagordola", "coconut",
]


static func is_letter(id: String) -> bool:
	return id.begins_with(LETTER_PREFIX)


static func letter_id_of(id: String) -> String:
	return id.substr(LETTER_PREFIX.length()) if is_letter(id) else ""


static func is_open(id: String) -> bool:
	if is_letter(id):
		return LetterPictures.is_unlocked(letter_id_of(id))
	if not PIECES.has(id):
		return false
	var stage := int(PIECES[id][1])
	return stage <= 0 or ListenManager.is_stage_complete(stage)


static func get_name_bn(id: String) -> String:
	if is_letter(id):
		return LetterPictures.get_caption(letter_id_of(id))
	return str(PIECES.get(id, [""])[0])


## For a closed piece: what opens it ("স্টেজ ২ শেষে").
static func get_lock_text(id: String) -> String:
	if not PIECES.has(id):
		return ""
	var digits := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var stage := clampi(int(PIECES[id][1]), 0, 9)
	return "স্টেজ %s শেষে" % digits[stage]


## Width and height of a piece at s = 1 (for taps and drag hits).
static func get_size(id: String) -> Vector2:
	if is_letter(id):
		return Vector2(110.0, 150.0)
	var entry: Array = PIECES.get(id, ["", 0, 100.0, 100.0])
	return Vector2(float(entry[2]), float(entry[3]))


## The palette: every piece in ORDER (open or not), then the letter
## pictures the child has opened, in alphabet order.
static func get_palette() -> Array[String]:
	var out: Array[String] = []
	for id in ORDER:
		out.append(id)
	for entry: Dictionary in ListenManager.get_all_letters():
		var letter_id := str(entry.get("id", ""))
		if LetterPictures.is_unlocked(letter_id):
			out.append(LETTER_PREFIX + letter_id)
	return out


static func draw_piece(ci: CanvasItem, id: String, base: Vector2, s: float, t: float = 0.0) -> void:
	if is_letter(id):
		_letter_board(ci, letter_id_of(id), base, s, t)
		return
	match id:
		"hut":
			_hut(ci, base, s)
		"pot":
			_pot(ci, base, s)
		"mango_tree":
			StoryArt.tree(ci, base, s * 0.85, 0.0, StoryArt.LEAF)
			for k in 4:
				var a := 0.8 + 1.3 * float(k)
				ci.draw_circle(base + Vector2(cos(a) * 44.0, -120.0 + sin(a) * 28.0) * s, 7.0 * s, Color("F2C94C"))
		"banana":
			_banana(ci, base, s, t)
		"haystack":
			_haystack(ci, base, s)
		"duck":
			_duck(ci, base, s, t)
		"hen":
			_hen(ci, base, s, t)
		"flower_bush":
			StoryArt.ellipse(ci, base + Vector2(0, -34) * s, 54.0 * s, 36.0 * s, Color("4E9A3A"))
			var colors := [Color("F28DB2"), Color("FFB347"), Color("E2373E"), Color("FFFFFF")]
			for k in 7:
				var a := -2.6 + 0.75 * float(k)
				ci.draw_circle(base + Vector2(cos(a) * 40.0, -34.0 + sin(a) * 26.0) * s, 8.0 * s, colors[k % colors.size()])
		"tubewell":
			_tubewell(ci, base, s)
		"fence":
			for k in 6:
				var x := -66.0 + 26.0 * float(k)
				ci.draw_line(base + Vector2(x, 0) * s, base + Vector2(x, -74) * s, Color("C9A867"), 8.0 * s)
			ci.draw_line(base + Vector2(-74, -24) * s, base + Vector2(74, -24) * s, Color("A9834C"), 6.0 * s)
			ci.draw_line(base + Vector2(-74, -54) * s, base + Vector2(74, -54) * s, Color("A9834C"), 6.0 * s)
		"hero":
			StoryArt.hero(ci, base, s * 0.75, t)
		"cow":
			StoryArt.cow(ci, base, s * 0.75, t)
		"boat":
			StoryArt.ellipse(ci, base + Vector2(0, -8) * s, 90.0 * s, 20.0 * s, StoryArt.WATER_LIGHT)
			StoryArt.boat(ci, base + Vector2(0, -26 + 2.0 * sin(t * 2.0)) * s, s * 0.7, true)
		"tea_bush":
			for k in 3:
				StoryArt.ellipse(ci, base + Vector2(-40 + 40 * k, -30 - 8 * (k % 2)) * s, 32.0 * s, 28.0 * s, StoryArt.LEAF.lightened(0.05 * float(k)))
			for k in 5:
				ci.draw_circle(base + Vector2(-48 + 24 * k, -50 + 6 * (k % 2)) * s, 5.0 * s, Color("9BD46A"))
		"tiger_cub":
			StoryArt.tiger_cub(ci, base, s * 0.85, t)
		"nagordola":
			_nagordola(ci, base, s, t)
		"coconut":
			_coconut(ci, base, s, t)
		_:
			ci.draw_circle(base + Vector2(0, -30) * s, 30.0 * s, Color("D9B47A"))


# =============================================================================
# Pieces
# =============================================================================

static func _hut(ci: CanvasItem, base: Vector2, s: float) -> void:
	ci.draw_rect(Rect2(base + Vector2(-70, -76) * s, Vector2(140, 76) * s), Color("C9935A"))
	ci.draw_rect(Rect2(base + Vector2(-70, -12) * s, Vector2(140, 12) * s), Color("A87542"))
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-90, -72) * s, base + Vector2(90, -72) * s,
		base + Vector2(56, -146) * s, base + Vector2(-56, -146) * s,
	]), Color("D8A94B"))
	for k in 7:
		var x := -80.0 + 26.0 * float(k)
		ci.draw_line(base + Vector2(x, -74) * s, base + Vector2(x * 0.62, -144) * s, Color("B88A35"), 2.0 * s)
	ci.draw_rect(Rect2(base + Vector2(-18, -56) * s, Vector2(36, 56) * s), Color("6E4A2A"))
	ci.draw_rect(Rect2(base + Vector2(30, -56) * s, Vector2(26, 22) * s), Color("4A2F18"))


static func _pot(ci: CanvasItem, base: Vector2, s: float) -> void:
	StoryArt.ellipse(ci, base + Vector2(0, -32) * s, 36.0 * s, 32.0 * s, Color("C0653A"))
	ci.draw_rect(Rect2(base + Vector2(-16, -74) * s, Vector2(32, 14) * s), Color("A9532E"))
	StoryArt.ellipse(ci, base + Vector2(0, -74) * s, 20.0 * s, 6.0 * s, Color("8A3F22"))
	ci.draw_arc(base + Vector2(0, -34) * s, 30.0 * s, PI * 1.1, PI * 1.6, 8, Color("E08A5C"), 3.0 * s)


static func _banana(ci: CanvasItem, base: Vector2, s: float, t: float) -> void:
	ci.draw_line(base, base + Vector2(0, -110) * s, Color("8FA866"), 16.0 * s)
	var sway := 4.0 * sin(t * 1.5)
	for k in 5:
		var a := -PI * 0.5 + (-1.3 + 0.65 * float(k))
		var tip := base + Vector2(0, -110) * s + Vector2(cos(a) * 70.0 + sway, sin(a) * 50.0 + 20.0) * s
		var mid := base + Vector2(0, -110) * s + Vector2(cos(a) * 36.0, sin(a) * 40.0) * s
		ci.draw_colored_polygon(PackedVector2Array([
			base + Vector2(0, -110) * s, mid + Vector2(0, -10) * s, tip, mid + Vector2(0, 8) * s,
		]), Color("5FA548"))
	ci.draw_circle(base + Vector2(14, -84) * s, 10.0 * s, Color("7A3B5E"))


static func _haystack(ci: CanvasItem, base: Vector2, s: float) -> void:
	var points := PackedVector2Array()
	for i in 17:
		var a := PI + PI * float(i) / 16.0
		points.append(base + Vector2(cos(a) * 62.0, sin(a) * 100.0) * s)
	ci.draw_colored_polygon(points, Color("E3B85A"))
	for k in 6:
		var y := -14.0 - 15.0 * float(k)
		var w := 60.0 * sqrt(maxf(0.0, 1.0 - pow(y / 100.0, 2.0)))
		ci.draw_line(base + Vector2(-w, y) * s, base + Vector2(w, y + 4.0) * s, Color("C79A3E"), 2.0 * s)
	ci.draw_line(base + Vector2(0, -96) * s, base + Vector2(0, -124) * s, Color("7A5232"), 4.0 * s)


static func _duck(ci: CanvasItem, base: Vector2, s: float, t: float) -> void:
	var bob := 2.0 * sin(t * 3.0) * s
	StoryArt.ellipse(ci, base + Vector2(0, -24) * s + Vector2(0, bob), 40.0 * s, 20.0 * s, Color.WHITE)
	ci.draw_circle(base + Vector2(30, -50) * s + Vector2(0, bob), 14.0 * s, Color.WHITE)
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(42, -52) * s, base + Vector2(58, -48) * s, base + Vector2(42, -44) * s,
	]), Color("F2994A"))
	ci.draw_circle(base + Vector2(33, -54) * s + Vector2(0, bob), 2.5 * s, Color("1B1B1B"))
	ci.draw_line(base + Vector2(-6, -6) * s, base + Vector2(-6, 0) * s, Color("F2994A"), 3.0 * s)
	ci.draw_line(base + Vector2(8, -6) * s, base + Vector2(8, 0) * s, Color("F2994A"), 3.0 * s)


static func _hen(ci: CanvasItem, base: Vector2, s: float, t: float) -> void:
	var peck := maxf(0.0, sin(t * 2.0)) * 6.0 * s
	StoryArt.ellipse(ci, base + Vector2(0, -32) * s, 30.0 * s, 24.0 * s, Color("A0522D"))
	ci.draw_colored_polygon(PackedVector2Array([
		base + Vector2(-24, -40) * s, base + Vector2(-44, -66) * s, base + Vector2(-30, -26) * s,
	]), Color("5A2E1B"))
	var head := base + Vector2(24, -58) * s + Vector2(0, peck)
	ci.draw_circle(head, 12.0 * s, Color("A0522D"))
	ci.draw_circle(head + Vector2(0, -12) * s, 6.0 * s, Color("E2373E"))
	ci.draw_colored_polygon(PackedVector2Array([
		head + Vector2(10, -2) * s, head + Vector2(20, 2) * s, head + Vector2(10, 5) * s,
	]), Color("F2B33D"))
	ci.draw_circle(head + Vector2(3, -2) * s, 2.2 * s, Color("1B1B1B"))
	ci.draw_line(base + Vector2(-6, -10) * s, base + Vector2(-6, 0) * s, Color("F2B33D"), 3.0 * s)
	ci.draw_line(base + Vector2(8, -10) * s, base + Vector2(8, 0) * s, Color("F2B33D"), 3.0 * s)


static func _tubewell(ci: CanvasItem, base: Vector2, s: float) -> void:
	ci.draw_rect(Rect2(base + Vector2(-40, -12) * s, Vector2(80, 12) * s), Color("B5B5AA"))
	ci.draw_rect(Rect2(base + Vector2(-10, -100) * s, Vector2(20, 88) * s), Color("2E7D57"))
	ci.draw_rect(Rect2(base + Vector2(-16, -112) * s, Vector2(32, 16) * s), Color("2E7D57"))
	ci.draw_line(base + Vector2(10, -64) * s, base + Vector2(36, -54) * s, Color("2E7D57"), 8.0 * s)
	ci.draw_line(base + Vector2(-14, -104) * s, base + Vector2(-62, -126) * s, Color("1F5A3E"), 6.0 * s)
	ci.draw_circle(base + Vector2(38, -46) * s, 4.0 * s, Color("8CCBEF"))


static func _nagordola(ci: CanvasItem, base: Vector2, s: float, t: float) -> void:
	var hub := base + Vector2(0, -104) * s
	ci.draw_line(base + Vector2(-56, 0) * s, hub, Color("8A5A35"), 7.0 * s)
	ci.draw_line(base + Vector2(56, 0) * s, hub, Color("8A5A35"), 7.0 * s)
	var turn := t * 0.6
	ci.draw_arc(hub, 74.0 * s, 0.0, TAU, 32, Color("D9577A"), 5.0 * s)
	var colors := [Color("F2C94C"), Color("5DB7E8"), Color("6FB24A"), Color("F28DB2"), Color("9B7FE0"), Color("FF7A7A")]
	for k in 6:
		var a := turn + TAU * float(k) / 6.0
		var p := hub + Vector2(cos(a), sin(a)) * 74.0 * s
		ci.draw_line(hub, p, Color("B4405F"), 3.0 * s)
		ci.draw_rect(Rect2(p + Vector2(-12, 2) * s, Vector2(24, 16) * s), colors[k])
	ci.draw_circle(hub, 9.0 * s, Color("F2C94C"))


static func _coconut(ci: CanvasItem, base: Vector2, s: float, t: float) -> void:
	var top := base + Vector2(30, -176) * s
	var points := PackedVector2Array()
	for i in 9:
		var f := float(i) / 8.0
		points.append(base.lerp(top, f) + Vector2(-sin(f * PI) * 18.0, 0) * s)
	ci.draw_polyline(points, Color("9C7A4F"), 13.0 * s)
	var sway := 0.08 * sin(t * 1.3)
	for k in 6:
		var a := -PI * 0.5 + (-1.6 + 0.64 * float(k)) + sway
		var tip := top + Vector2(cos(a) * 86.0, sin(a) * 40.0 + 36.0) * s
		var mid := top + Vector2(cos(a) * 46.0, sin(a) * 34.0 + 4.0) * s
		ci.draw_colored_polygon(PackedVector2Array([top, mid + Vector2(0, -8) * s, tip, mid + Vector2(0, 6) * s]), Color("3E8E41"))
	for k in 3:
		ci.draw_circle(top + Vector2(-10 + 10 * k, 12 + 3 * (k % 2)) * s, 8.0 * s, Color("6E4A2A"))


## A letter picture on a little wooden board, the letter shown over it.
static func _letter_board(ci: CanvasItem, letter_id: String, base: Vector2, s: float, t: float) -> void:
	ci.draw_line(base, base + Vector2(0, -50) * s, Color("8A5A35"), 8.0 * s)
	var rect := Rect2(base + Vector2(-50, -146) * s, Vector2(100, 100) * s)
	ci.draw_rect(rect.grow(6.0 * s), Color("8A5A35"))
	LetterPictures.draw_picture(ci, letter_id, rect, true, t)
