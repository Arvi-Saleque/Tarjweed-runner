extends RefCounted
## DoelNest - "দোয়েলের বাসা", the doel's nest on the stage map.
##
## Every level the child finishes for the first time brings one thing for the
## nest (straw, a feather, kash flowers, a leaf, ...). The child puts it in
## the nest wherever they like, and the doel sings. Playing a level again
## gives nothing more, so there is nothing to grind for, and nothing is ever
## taken away.
##
## Kept in the setting "doel_nest": {"placed": [[kind, x, y, rot], ...]}
## with x, y relative to the nest's centre (1600x900 screen units).

const StoryArt = preload("res://scripts/story/story_art.gd")

const KEY := "doel_nest"
## Kind id -> Bangla name. Items come in this order, one per finished level.
const KINDS: Array[String] = ["straw", "feather", "kash", "leaf", "cotton", "twig", "joba", "bokul"]
const NAMES: Dictionary = {
	"straw": "খড়",
	"feather": "পালক",
	"kash": "কাশফুল",
	"leaf": "পাতা",
	"cotton": "শিমুল তুলো",
	"twig": "শুকনো ডাল",
	"joba": "জবা ফুল",
	"bokul": "বকুল ফুল",
}


## Levels finished at least once (any stars), over all stages.
static func get_earned_count() -> int:
	var count := 0
	for stage in range(1, ListenManager.get_stage_count() + 1):
		for level in range(1, ListenManager.get_level_count() + 1):
			if ListenManager.get_stage_level_stars(stage, level) > 0:
				count += 1
	return count


static func get_placed() -> Array:
	var raw = SaveManager.get_setting(KEY, {})
	if not (raw is Dictionary):
		return []
	var placed = (raw as Dictionary).get("placed", [])
	var out: Array = []
	if placed is Array:
		for item in placed:
			if item is Array and (item as Array).size() >= 4:
				out.append(item)
	return out


static func get_pending_count() -> int:
	return maxi(0, get_earned_count() - get_placed().size())


## The kind of the next thing waiting to go in the nest.
static func get_next_kind() -> String:
	return KINDS[get_placed().size() % KINDS.size()]


static func item_name(kind: String) -> String:
	return str(NAMES.get(kind, ""))


## Puts the next waiting thing at pos (relative to the nest's centre).
## Returns false when nothing is waiting.
static func place_next(pos: Vector2, rot: float) -> bool:
	if get_pending_count() <= 0:
		return false
	var placed := get_placed()
	placed.append([get_next_kind(), pos.x, pos.y, rot])
	SaveManager.set_setting(KEY, {"placed": placed})
	SaveManager.save_now()
	return true


## One nest thing, centred on c. s = 1 is about 70 px long.
static func draw_item(ci: CanvasItem, kind: String, c: Vector2, s: float, rot: float = 0.0) -> void:
	var dir := Vector2(cos(rot), sin(rot))
	var side := Vector2(-dir.y, dir.x)
	match kind:
		"straw":
			for k in 5:
				var off := side * (float(k) - 2.0) * 4.0 * s
				var bend := side * sin(float(k) * 1.7) * 6.0 * s
				ci.draw_line(c - dir * 34.0 * s + off, c + dir * 34.0 * s + off + bend, Color("D9B45A").darkened(0.06 * float(k % 2)), 3.0 * s)
		"feather":
			ci.draw_line(c - dir * 34.0 * s, c + dir * 34.0 * s, Color("EDEDE6"), 2.5 * s)
			var points := PackedVector2Array()
			for i in 9:
				var f := float(i) / 8.0
				points.append(c + dir * lerpf(-28.0, 34.0, f) * s + side * sin(f * PI) * 13.0 * s)
			for i in range(8, -1, -1):
				var f := float(i) / 8.0
				points.append(c + dir * lerpf(-28.0, 34.0, f) * s - side * sin(f * PI) * 10.0 * s)
			ci.draw_colored_polygon(points, Color("F7F7F2"))
			ci.draw_line(c - dir * 28.0 * s, c + dir * 34.0 * s, Color("B9B9B0"), 1.5 * s)
		"kash":
			ci.draw_line(c - dir * 34.0 * s, c + dir * 20.0 * s, Color("8FA866"), 3.0 * s)
			for i in 7:
				var f := float(i) / 6.0
				var p := c + dir * lerpf(4.0, 36.0, f) * s
				ci.draw_circle(p + side * 6.0 * s * sin(f * 9.0), (7.0 - 3.0 * f) * s, Color("FBFAF3"))
		"leaf":
			var points := PackedVector2Array()
			for i in 11:
				var f := float(i) / 10.0
				points.append(c + dir * lerpf(-32.0, 32.0, f) * s + side * sin(f * PI) * 15.0 * s)
			for i in range(9, 0, -1):
				var f := float(i) / 10.0
				points.append(c + dir * lerpf(-32.0, 32.0, f) * s - side * sin(f * PI) * 15.0 * s)
			ci.draw_colored_polygon(points, Color("5FA548"))
			ci.draw_line(c - dir * 36.0 * s, c + dir * 30.0 * s, Color("3E7A32"), 2.0 * s)
		"cotton":
			for k in 5:
				var a := TAU * float(k) / 5.0
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * 10.0 * s, 12.0 * s, Color("FFFFFF"))
			ci.draw_circle(c, 13.0 * s, Color("F4F1EA"))
			ci.draw_circle(c + side * 2.0 * s, 4.0 * s, Color("8A5A35"))
		"twig":
			ci.draw_line(c - dir * 36.0 * s, c + dir * 36.0 * s, Color("7A5232"), 5.0 * s)
			ci.draw_line(c + dir * 6.0 * s, c + (dir + side) * 22.0 * s, Color("7A5232"), 3.5 * s)
			ci.draw_line(c - dir * 14.0 * s, c + (-dir - side) * 20.0 * s, Color("7A5232"), 3.0 * s)
		"joba":
			for k in 5:
				var a := rot + TAU * float(k) / 5.0
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * 12.0 * s, 13.0 * s, Color("E2373E"))
			ci.draw_circle(c, 7.0 * s, Color("B4262C"))
			ci.draw_line(c, c + dir * 24.0 * s, Color("F2C94C"), 2.5 * s)
		"bokul":
			for k in 8:
				var a := rot + TAU * float(k) / 8.0
				ci.draw_line(c, c + Vector2(cos(a), sin(a)) * 14.0 * s, Color("F3E3B5"), 5.0 * s)
			ci.draw_circle(c, 5.0 * s, Color("D9A441"))
		_:
			ci.draw_circle(c, 12.0 * s, Color("D9B45A"))


## The nest bowl itself, centred on c (rx about 260 * s).
static func draw_nest(ci: CanvasItem, c: Vector2, s: float, front: bool) -> void:
	if not front:
		StoryArt.ellipse(ci, c + Vector2(0, -6) * s, 250.0 * s, 74.0 * s, Color("6E4A2A"), 32)
		StoryArt.ellipse(ci, c + Vector2(0, -2) * s, 214.0 * s, 54.0 * s, Color("4A2F18"), 32)
		return
	# Front half of the bowl: woven twigs.
	var bowl := PackedVector2Array()
	for i in 17:
		var a := PI * float(i) / 16.0
		bowl.append(c + Vector2(cos(a) * 252.0, sin(a) * 120.0) * s)
	for i in range(16, -1, -1):
		var a := PI * float(i) / 16.0
		bowl.append(c + Vector2(cos(a) * 252.0, sin(a) * 14.0) * s)
	ci.draw_colored_polygon(bowl, Color("8A5E36"))
	for k in 14:
		var y := float(k) * 8.0
		var w := 250.0 * sqrt(maxf(0.0, 1.0 - pow(y / 120.0, 2.0)))
		var color := Color("A97A47") if k % 2 == 0 else Color("6E4A2A")
		ci.draw_line(c + Vector2(-w, y + 6.0) * s, c + Vector2(w * 0.9, y + 10.0) * s, color, 3.0 * s)
	for k in 10:
		var x := -220.0 + 48.0 * float(k)
		ci.draw_line(c + Vector2(x, 10) * s, c + Vector2(x + 30.0, 80.0 - absf(x) * 0.2) * s, Color("C79A5E"), 2.0 * s)
