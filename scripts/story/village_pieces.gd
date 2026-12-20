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
const Rewards = preload("res://scripts/learning/rewards.gd")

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
	# Opened by learning (scripts/learning/rewards.gd): stage -1.
	"flower_garden": ["ফুলের বাগান", -1, 190.0, 90.0],
	"jackfruit_tree": ["কাঁঠাল গাছ", -1, 160.0, 200.0],
	"lotus_pond": ["শাপলা পুকুর", -1, 210.0, 80.0],
	"swing": ["দোলনা", -1, 140.0, 170.0],
	"palm_tree": ["তালগাছ", -1, 130.0, 230.0],
	"bamboo_bridge": ["বাঁশের সাঁকো", -1, 230.0, 110.0],
	"village_house": ["টিনের ঘর", -1, 200.0, 170.0],
	"bunting": ["রঙিন পতাকা", -1, 190.0, 120.0],
	"lantern_post": ["হারিকেন খুঁটি", -1, 60.0, 150.0],
	"bird_house": ["পাখির বাসা", -1, 80.0, 160.0],
	"firefly_jar": ["জোনাকির বয়াম", -1, 60.0, 80.0],
}
const ORDER: Array[String] = [
	"hut", "mango_tree", "pot", "duck", "hen", "haystack", "banana", "flower_bush",
	"tubewell", "fence", "hero", "cow", "boat", "tea_bush", "tiger_cub", "nagordola", "coconut",
	"flower_garden", "jackfruit_tree", "lotus_pond", "swing", "palm_tree", "bunting",
	"lantern_post", "bird_house", "firefly_jar", "bamboo_bridge", "village_house",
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
	if stage < 0:
		return Rewards.has(id)
	return stage <= 0 or ListenManager.is_stage_complete(stage)


static func get_name_bn(id: String) -> String:
	if is_letter(id):
		return LetterPictures.get_caption(letter_id_of(id))
	return str(PIECES.get(id, [""])[0])


## For a closed piece: what opens it ("স্টেজ ২ শেষে").
static func get_lock_text(id: String) -> String:
	if not PIECES.has(id):
		return ""
	if int(PIECES[id][1]) < 0:
		return Rewards.why_of(id)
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
	# Pieces opened by learning come first, newest first, so a new reward
	# is right there when the child comes to place it.
	var got: Array = Rewards.got()
	for i in range(got.size() - 1, -1, -1):
		var id := str(got[i])
		if PIECES.has(id) and not out.has(id):
			out.append(id)
	for id in ORDER:
		if not out.has(id):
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
		"story_train":
			_story_train(ci, base, s)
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
		"flower_garden", "jackfruit_tree", "lotus_pond", "swing", "palm_tree", "bamboo_bridge", \
				"village_house", "bunting", "lantern_post", "bird_house", "firefly_jar":
			_learning_piece(ci, id, base, s, t)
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


# =============================================================================
# Pieces opened by learning
# =============================================================================

static func _learning_piece(ci: CanvasItem, id: String, base: Vector2, s: float, t: float) -> void:
	match id:
		"flower_garden":
			StoryArt.ellipse(ci, base + Vector2(0, -20) * s, 92.0 * s, 26.0 * s, Color("7A5A35"))
			var colors := [Color("F28DB2"), Color("FFB347"), Color("E2373E"), Color("FFFFFF"), Color("B07CD8")]
			for k in 11:
				var x := -78.0 + 15.6 * float(k)
				var y := -30.0 - 10.0 * float(k % 3)
				ci.draw_line(base + Vector2(x, -12) * s, base + Vector2(x, y) * s, Color("4E9A3A"), 3.0 * s)
				ci.draw_circle(base + Vector2(x, y + sin(t * 2.0 + k) * 1.5) * s, 8.0 * s, colors[k % colors.size()])
			for k in 8:
				var x2 := -90.0 + 25.7 * float(k)
				ci.draw_line(base + Vector2(x2, -2) * s, base + Vector2(x2, -26) * s, Color("C9A867"), 4.0 * s)
		"jackfruit_tree":
			StoryArt.tree(ci, base, s * 0.95, 0.0, StoryArt.LEAF_DARK)
			for k in 3:
				StoryArt.ellipse(ci, base + Vector2(-16 + 16 * k, -70 - 8 * (k % 2)) * s, 10.0 * s, 16.0 * s, Color("A8B83A"))
		"lotus_pond":
			StoryArt.ellipse(ci, base + Vector2(0, -26) * s, 100.0 * s, 30.0 * s, StoryArt.WATER)
			StoryArt.ellipse(ci, base + Vector2(0, -28) * s, 86.0 * s, 22.0 * s, StoryArt.WATER_LIGHT)
			for p in [Vector2(-50, -30), Vector2(10, -22), Vector2(52, -34)]:
				StoryArt.ellipse(ci, base + p * s, 22.0 * s, 8.0 * s, Color("4E9A3A"))
			for p in [Vector2(-40, -42), Vector2(46, -46)]:
				for k in 5:
					var a := -PI * 0.5 + (-0.9 + 0.45 * float(k))
					ci.draw_line(base + p * s, base + (p + Vector2(cos(a), sin(a)) * 16.0) * s, Color("F07BA8"), 6.0 * s)
		"swing":
			ci.draw_line(base + Vector2(-60, 0) * s, base + Vector2(-50, -160) * s, StoryArt.WOOD, 8.0 * s)
			ci.draw_line(base + Vector2(60, 0) * s, base + Vector2(50, -160) * s, StoryArt.WOOD, 8.0 * s)
			ci.draw_line(base + Vector2(-60, -160) * s, base + Vector2(60, -160) * s, StoryArt.WOOD_DARK, 9.0 * s)
			var sw := sin(t * 1.6) * 14.0
			ci.draw_line(base + Vector2(-24, -158) * s, base + Vector2(-24 + sw, -46) * s, Color("C9A867"), 3.0 * s)
			ci.draw_line(base + Vector2(24, -158) * s, base + Vector2(24 + sw, -46) * s, Color("C9A867"), 3.0 * s)
			ci.draw_rect(Rect2(base + Vector2(-32 + sw, -48) * s, Vector2(64, 10) * s), Color("D98E1F"))
		"palm_tree":
			ci.draw_line(base, base + Vector2(6, -190) * s, Color("8A6A45"), 14.0 * s)
			for k in 9:
				var a := TAU * float(k) / 9.0
				var tip := base + Vector2(6, -196) * s + Vector2(cos(a) * 46.0, sin(a) * 30.0) * s
				ci.draw_line(base + Vector2(6, -196) * s, tip, Color("3E8E41"), 10.0 * s)
			ci.draw_circle(base + Vector2(6, -196) * s, 16.0 * s, Color("2E6B30"))
		"bamboo_bridge":
			StoryArt.ellipse(ci, base + Vector2(0, -12) * s, 112.0 * s, 16.0 * s, StoryArt.WATER)
			var pts := PackedVector2Array()
			for i in 13:
				var f := float(i) / 12.0
				pts.append(base + Vector2(-110 + 220 * f, -14 - sin(f * PI) * 56.0) * s)
			ci.draw_polyline(pts, Color("C9A867"), 10.0 * s)
			for i in [2, 5, 7, 10]:
				ci.draw_line(pts[i], pts[i] + Vector2(0, 30) * s, Color("A9834C"), 5.0 * s)
			var rail := PackedVector2Array()
			for p in pts:
				rail.append(p + Vector2(0, -26) * s)
			ci.draw_polyline(rail, Color("B88A35"), 4.0 * s)
		"village_house":
			ci.draw_rect(Rect2(base + Vector2(-80, -96) * s, Vector2(160, 96) * s), Color("E9C89A"))
			ci.draw_colored_polygon(PackedVector2Array([
				base + Vector2(-100, -92) * s, base + Vector2(100, -92) * s, base + Vector2(70, -160) * s, base + Vector2(-70, -160) * s,
			]), Color("9AA3AE"))
			for k in 8:
				var x := -90.0 + 25.7 * float(k)
				ci.draw_line(base + Vector2(x, -94) * s, base + Vector2(x * 0.72, -158) * s, Color("7E8893"), 2.0 * s)
			ci.draw_rect(Rect2(base + Vector2(-20, -64) * s, Vector2(40, 64) * s), Color("2E86AB"))
			ci.draw_rect(Rect2(base + Vector2(34, -70) * s, Vector2(32, 28) * s), Color("9ED8F5"))
			ci.draw_rect(Rect2(base + Vector2(-66, -70) * s, Vector2(32, 28) * s), Color("9ED8F5"))
		"bunting":
			ci.draw_line(base + Vector2(-90, 0) * s, base + Vector2(-90, -120) * s, StoryArt.WOOD, 6.0 * s)
			ci.draw_line(base + Vector2(90, 0) * s, base + Vector2(90, -120) * s, StoryArt.WOOD, 6.0 * s)
			var colors := [Color("E2373E"), Color("F2B233"), Color("3FB36B"), Color("2F8FD9"), Color("B07CD8")]
			for k in 9:
				var x := -80.0 + 20.0 * float(k)
				var y := -116.0 + 18.0 * sin(PI * float(k) / 8.0)
				ci.draw_colored_polygon(PackedVector2Array([
					base + Vector2(x - 8, y) * s, base + Vector2(x + 8, y) * s, base + Vector2(x, y + 20 + sin(t * 3.0 + k) * 2.0) * s,
				]), colors[k % colors.size()])
		"lantern_post":
			ci.draw_line(base, base + Vector2(0, -130) * s, StoryArt.WOOD_DARK, 7.0 * s)
			ci.draw_line(base + Vector2(0, -126) * s, base + Vector2(26, -126) * s, StoryArt.WOOD_DARK, 5.0 * s)
			var glow := 0.75 + 0.25 * sin(t * 3.0)
			ci.draw_circle(base + Vector2(26, -96) * s, 26.0 * s, Color(1, 0.85, 0.4, 0.3 * glow))
			StoryArt.lantern(ci, base + Vector2(26, -124) * s, s * 0.8, Color("E8892B"), t)
		"bird_house":
			ci.draw_line(base, base + Vector2(0, -110) * s, StoryArt.WOOD, 7.0 * s)
			ci.draw_rect(Rect2(base + Vector2(-30, -150) * s, Vector2(60, 46) * s), Color("C9935A"))
			ci.draw_colored_polygon(PackedVector2Array([
				base + Vector2(-38, -148) * s, base + Vector2(38, -148) * s, base + Vector2(0, -176) * s,
			]), StoryArt.ROOF)
			ci.draw_circle(base + Vector2(0, -128) * s, 9.0 * s, Color("3A2412"))
			StoryArt.doel(ci, base + Vector2(30, -188) * s, s * 0.32, "happy", t)
		"firefly_jar":
			StoryArt.ellipse(ci, base + Vector2(0, -34) * s, 26.0 * s, 34.0 * s, Color(0.75, 0.9, 1.0, 0.45))
			ci.draw_rect(Rect2(base + Vector2(-16, -74) * s, Vector2(32, 10) * s), Color("8A5A35"))
			for k in 5:
				var p := Vector2(sin(t * 1.3 + k * 1.7) * 14.0, -20.0 - 9.0 * float(k) + cos(t + k) * 4.0)
				ci.draw_circle(base + p * s, 4.0 * s, Color(1, 0.95, 0.4, 0.6 + 0.4 * sin(t * 4.0 + k)))


## A little toy train (the village station's picture on cards).
static func _story_train(ci: CanvasItem, base: Vector2, s: float) -> void:
	var colors := [Color("2E7D4F"), Color("E2373E"), Color("2F8FD9")]
	for k in 3:
		var x := base.x + (-70.0 + 50.0 * float(k)) * s
		var h := (46.0 if k == 0 else 36.0) * s
		ci.draw_rect(Rect2(Vector2(x - 22.0 * s, base.y - 14.0 * s - h), Vector2(44.0 * s, h)), colors[k])
		ci.draw_circle(Vector2(x - 12.0 * s, base.y - 10.0 * s), 9.0 * s, Color("333333"))
		ci.draw_circle(Vector2(x + 12.0 * s, base.y - 10.0 * s), 9.0 * s, Color("333333"))
	ci.draw_rect(Rect2(Vector2(base.x - 82.0 * s, base.y - 76.0 * s), Vector2(12.0 * s, 18.0 * s)), Color("333333"))
	ci.draw_circle(Vector2(base.x - 76.0 * s, base.y - 88.0 * s), 9.0 * s, Color(1, 1, 1, 0.8))
