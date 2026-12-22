extends Control
## StorybookLand - the painted land of the World 1 map (premium prototype):
## a storybook picture drawn in code, in five places along one road.
##   bottom left   ধানক্ষেত: paddy rows, huts, a haystack, palms
##   bottom right  নদীর ঘাট: brick steps down to the river, boats
##   middle right  চা বাগান: round hills striped with tea rows
##   middle left   সুন্দরবন: dark mangroves on stilt roots, a deer
##   top left      মেলা: tents, bunting and a nagordola
## A river winds down the middle; the road crosses it on two bridges.
##
## Two layers: this one is drawn once (it never changes), and a small
## Animated child redraws only what moves (ripples, boats, the wheel,
## fireflies, flags, clouds), so the map stays cheap on old phones.

const RIVER: Array[Vector2] = [Vector2(820, -40), Vector2(760, 180), Vector2(840, 420), Vector2(770, 620), Vector2(830, 790), Vector2(790, 960)]
const RIVER_W := 70.0

## The road, through every mission point (set by the map).
var road: PackedVector2Array = PackedVector2Array()
## How far along the road the child has come (0..1), for the warm part.
var reached: float = 0.0
## Where the moving layer goes (the map bakes this layer into a texture
## once and keeps only the moving layer live). Empty: a child of this.
var animated_parent: Node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var anim := Animated.new()
	anim.size = size
	for i in 101:
		anim.river.append(river_point(float(i) / 100.0))
	anim.name = "Animated"
	add_child(anim)


static func river_point(f: float) -> Vector2:
	var n := RIVER.size() - 1
	var x := clampf(f, 0.0, 0.9999) * float(n)
	var i := int(x)
	return catmull(RIVER, i, x - float(i))


static func catmull(pts: Array, seg: int, u: float) -> Vector2:
	var p0: Vector2 = pts[maxi(seg - 1, 0)]
	var p1: Vector2 = pts[seg]
	var p2: Vector2 = pts[mini(seg + 1, pts.size() - 1)]
	var p3: Vector2 = pts[mini(seg + 2, pts.size() - 1)]
	var u2 := u * u
	var u3 := u2 * u
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)


## A smooth road through the points (many small steps).
static func smooth(points: Array[Vector2], steps_per: int = 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	for seg in points.size() - 1:
		for k in steps_per:
			out.append(catmull(points, seg, float(k) / float(steps_per)))
	out.append(points[points.size() - 1])
	return out


func _draw() -> void:
	_draw_land()
	_draw_paddy()
	_draw_ghat_bank()
	_draw_tea()
	_draw_forest()
	_draw_fair()
	_draw_river()
	_draw_road()
	_draw_bridges()
	_draw_trees()
	_draw_vignette()


# --- Land --------------------------------------------------------------------

func _draw_land() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("8CC85A"))
	# Soft patches of lighter and darker grass, like a painted page.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 26:
		var c := Vector2(rng.randf_range(0, size.x), rng.randf_range(0, size.y))
		var r := rng.randf_range(60, 170)
		_blob(c, Vector2(r, r * 0.6), Color("9ED166") if k % 2 == 0 else Color("7DBA4E"), 0.55)
	for k in 70:
		var p := Vector2(rng.randf_range(0, size.x), rng.randf_range(0, size.y))
		_tuft(p, Color("5E9E3E"))


func _blob(c: Vector2, r: Vector2, color: Color, alpha: float = 1.0) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		var wob := 1.0 + 0.08 * sin(a * 3.0 + c.x * 0.01)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y) * wob)
	draw_colored_polygon(pts, Color(color, alpha))


func _tuft(p: Vector2, color: Color) -> void:
	for k in 3:
		var a := -PI * 0.5 + (float(k) - 1.0) * 0.45
		draw_line(p, p + Vector2(cos(a), sin(a)) * 9.0, color, 2.0, true)


# --- ধানক্ষেত (bottom left) ----------------------------------------------------

func _draw_paddy() -> void:
	var fields := [Rect2(40, 560, 230, 120), Rect2(300, 590, 260, 110), Rect2(60, 820, 300, 70), Rect2(420, 800, 260, 80)]
	for i in fields.size():
		var r: Rect2 = fields[i]
		var base := Color("C9DC6A") if i % 2 == 0 else Color("B5D35A")
		_round_rect(r, base, 18.0)
		for k in int(r.size.y / 14.0):
			var y := r.position.y + 10.0 + 14.0 * float(k)
			draw_line(Vector2(r.position.x + 12, y), Vector2(r.end.x - 12, y), base.darkened(0.14), 3.0, true)
		_round_rect_outline(r, Color("8FA845"), 18.0, 3.0)
	_hut(Vector2(120, 520), 1.0, Color("C8603A"))
	_hut(Vector2(225, 495), 0.8, Color("6F8FA8"))
	_haystack(Vector2(355, 555))
	_haystack(Vector2(395, 568), 0.75)


func _hut(p: Vector2, s: float, roof: Color) -> void:
	_shadow(p + Vector2(0, 6 * s), Vector2(54, 14) * s)
	draw_rect(Rect2(p + Vector2(-38, -40) * s, Vector2(76, 42) * s), Color("E9C994"))
	draw_rect(Rect2(p + Vector2(-38, -40) * s, Vector2(76, 8) * s), Color("D6B27A"))
	draw_rect(Rect2(p + Vector2(-10, -26) * s, Vector2(20, 28) * s), Color("6B4226"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-50, -36) * s, p + Vector2(50, -36) * s, p + Vector2(30, -74) * s, p + Vector2(-30, -74) * s]), roof)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-50, -36) * s, p + Vector2(0, -36) * s, p + Vector2(-8, -74) * s, p + Vector2(-30, -74) * s]), roof.lightened(0.15))


func _haystack(p: Vector2, s: float = 1.0) -> void:
	_shadow(p + Vector2(0, 4), Vector2(30, 9) * s)
	_blob(p + Vector2(0, -20) * s, Vector2(28, 26) * s, Color("E0B455"))
	_blob(p + Vector2(-6, -28) * s, Vector2(14, 12) * s, Color("F0CC74"))
	draw_line(p + Vector2(0, -46) * s, p + Vector2(0, -60) * s, Color("8A5E36"), 3.0, true)


# --- নদীর ঘাট (bottom right) ---------------------------------------------------

func _draw_ghat_bank() -> void:
	# A sandy bank by the river and brick steps going down to it.
	_blob(Vector2(990, 650), Vector2(150, 60), Color("E6CF96"), 0.9)
	for k in 4:
		var y := 600.0 + 14.0 * float(k)
		draw_rect(Rect2(870 + 10.0 * float(k), y, 90 - 10.0 * float(k), 12), Color("C56A45").darkened(0.08 * float(k)))
	_hut(Vector2(1460, 600), 0.9, Color("B5534A"))
	_hut(Vector2(1110, 860), 0.7, Color("5E8C6A"))
	_haystack(Vector2(1540, 760), 0.8)


# --- চা বাগান (middle right) ---------------------------------------------------

func _draw_tea() -> void:
	var hills := [[Vector2(1180, 360), Vector2(190, 110)], [Vector2(1430, 330), Vector2(170, 120)], [Vector2(1010, 330), Vector2(130, 80)]]
	for h in hills:
		var c: Vector2 = h[0]
		var r: Vector2 = h[1]
		_shadow(c + Vector2(0, r.y * 0.55), Vector2(r.x * 0.95, 18))
		_blob(c, r, Color("3E9A5A"))
		_blob(c + Vector2(-r.x * 0.15, -r.y * 0.2), r * 0.7, Color("4FAE68"))
		# Tea rows: curved stripes across the hill.
		for k in 6:
			var f := -0.6 + 0.24 * float(k)
			var pts := PackedVector2Array()
			for i in 13:
				var a := lerpf(-1.0, 1.0, float(i) / 12.0)
				var x := c.x + a * r.x * sqrt(maxf(0.0, 1.0 - f * f)) * 0.78
				var y := c.y + f * r.y * 0.85 - 10.0 * (1.0 - a * a)
				pts.append(Vector2(x, y))
			draw_polyline(pts, Color("2C7A45"), 6.0, true)
	# The tea pickers' little shade hut.
	_hut(Vector2(1320, 470), 0.7, Color("8A6BB8"))


# --- সুন্দরবন (middle left) ----------------------------------------------------

func _draw_forest() -> void:
	_blob(Vector2(330, 330), Vector2(310, 150), Color("4F8F48"), 0.7)
	_blob(Vector2(250, 300), Vector2(160, 80), Color("2E6B3A"), 0.45)
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var spots: Array[Vector2] = []
	for k in 18:
		spots.append(Vector2(rng.randf_range(70, 620), rng.randf_range(250, 400)))
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for p in spots:
		if p.distance_to(Vector2(190, 410)) < 70 or p.distance_to(Vector2(340, 465)) < 70 or p.distance_to(Vector2(490, 410)) < 70:
			continue
		_mangrove(p, rng.randf_range(0.8, 1.15))
	_deer(Vector2(590, 300))


func _mangrove(p: Vector2, s: float) -> void:
	_shadow(p + Vector2(0, 4), Vector2(30, 8) * s)
	for k in 3:
		var x := (float(k) - 1.0) * 10.0 * s
		draw_line(p + Vector2(x * 1.6, 0), p + Vector2(x * 0.4, -18 * s), Color("6B4A2E"), 3.0, true)
	draw_line(p + Vector2(0, -16 * s), p + Vector2(0, -36 * s), Color("6B4A2E"), 5.0 * s, true)
	_blob(p + Vector2(0, -48) * s, Vector2(30, 22) * s, Color("23552E"))
	_blob(p + Vector2(-8, -54) * s, Vector2(18, 12) * s, Color("2F6B3A"))


func _deer(p: Vector2) -> void:
	_shadow(p + Vector2(0, 26), Vector2(26, 6))
	_blob(p, Vector2(24, 13), Color("C7864A"))
	draw_line(p + Vector2(-14, 8), p + Vector2(-16, 28), Color("8C5A30"), 4.0, true)
	draw_line(p + Vector2(14, 8), p + Vector2(16, 28), Color("8C5A30"), 4.0, true)
	_blob(p + Vector2(26, -14), Vector2(9, 8), Color("C7864A"))
	draw_line(p + Vector2(24, -20), p + Vector2(20, -34), Color("8C5A30"), 2.0, true)
	draw_line(p + Vector2(30, -20), p + Vector2(34, -34), Color("8C5A30"), 2.0, true)
	for k in 4:
		draw_circle(p + Vector2(-10 + 7.0 * float(k), -4 + 3.0 * float(k % 2)), 2.5, Color("FFF2D8"), true, -1.0, true)


# --- মেলা (top left) -----------------------------------------------------------

func _draw_fair() -> void:
	_blob(Vector2(330, 150), Vector2(260, 90), Color("E9D99A"), 0.9)
	var colors := [Color("E85A71"), Color("3BA7D8"), Color("F2C94C")]
	for k in 3:
		var p := Vector2(150 + 95.0 * float(k), 160 + 14.0 * float(k % 2))
		_shadow(p + Vector2(0, 4), Vector2(40, 9))
		draw_rect(Rect2(p + Vector2(-36, -36), Vector2(72, 38)), Color("FFF7E6"))
		for j in 4:
			draw_rect(Rect2(p + Vector2(-36 + 18.0 * float(j), -36), Vector2(9, 38)), Color(colors[k], 0.85))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-44, -34), p + Vector2(44, -34), p + Vector2(0, -74)]), colors[k])
		draw_line(p + Vector2(0, -74), p + Vector2(0, -88), Color("8A5E36"), 2.0, true)


# --- River, road, bridges ------------------------------------------------------

func _draw_river() -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var mid := PackedVector2Array()
	for i in 61:
		var f := float(i) / 60.0
		var p := river_point(f)
		var q := river_point(minf(f + 0.01, 1.0)) if f < 1.0 else p + Vector2(0, 1)
		var n := (q - p).normalized().orthogonal()
		var w := RIVER_W * (0.85 + 0.25 * sin(f * 9.0))
		left.append(p + n * w)
		right.append(p - n * w)
		mid.append(p)
	var bank := PackedVector2Array()
	for i in left.size():
		bank.append(left[i] + (left[i] - mid[i]).normalized() * 14.0)
	for i in range(right.size() - 1, -1, -1):
		bank.append(right[i] + (right[i] - mid[i]).normalized() * 14.0)
	draw_colored_polygon(bank, Color("D8C08A"))
	var water := PackedVector2Array(left)
	for i in range(right.size() - 1, -1, -1):
		water.append(right[i])
	draw_colored_polygon(water, Color("3D9CC4"))
	var inner := PackedVector2Array()
	for i in left.size():
		inner.append(mid[i].lerp(left[i], 0.55))
	for i in range(right.size() - 1, -1, -1):
		inner.append(mid[i].lerp(right[i], 0.55))
	draw_colored_polygon(inner, Color("2A84B0"))


func _draw_road() -> void:
	if road.size() < 2:
		return
	draw_polyline(road, Color("B08A55"), 44.0, true)
	draw_polyline(road, Color("EAD3A0"), 34.0, true)
	# The part already walked is warm and solid; the rest has soft dashes.
	var cut := int(float(road.size() - 1) * clampf(reached, 0.0, 1.0))
	if cut > 0:
		draw_polyline(road.slice(0, cut + 1), Color("F5C96A"), 22.0, true)
	for i in range(maxi(cut, 0), road.size() - 1, 3):
		draw_line(road[i], road[mini(i + 1, road.size() - 1)], Color(1, 1, 1, 0.75), 6.0, true)


## Wooden bridges where the road meets the river.
func _draw_bridges() -> void:
	for y: float in [735.0, 450.0]:
		var c := Vector2(_river_x_at(y), y)
		_shadow(c + Vector2(0, 26), Vector2(110, 12))
		var w := RIVER_W * 1.5
		draw_rect(Rect2(c + Vector2(-w, -26), Vector2(w * 2.0, 52)), Color("9A6A3A"))
		for k in int(w * 2.0 / 18.0):
			draw_rect(Rect2(c + Vector2(-w + 18.0 * float(k) + 1, -24), Vector2(15, 48)), Color("C8955A") if k % 2 == 0 else Color("B98549"))
		for side: float in [-1.0, 1.0]:
			draw_line(c + Vector2(-w, 28 * side), c + Vector2(w, 28 * side), Color("6E4A2A"), 5.0, true)
			for k in 6:
				var x := -w + w * 2.0 * float(k) / 5.0
				draw_circle(c + Vector2(x, 28 * side), 6.0, Color("6E4A2A"), true, -1.0, true)


static func _river_x_at(y: float) -> float:
	var best := RIVER[0].x
	var best_d := INF
	for i in 200:
		var p := river_point(float(i) / 199.0)
		if absf(p.y - y) < best_d:
			best_d = absf(p.y - y)
			best = p.x
	return best


# --- Trees and frame ----------------------------------------------------------

func _draw_trees() -> void:
	var trees := [[Vector2(60, 470), 1.1], [Vector2(560, 590), 0.9], [Vector2(660, 860), 1.0], [Vector2(1560, 520), 1.0],
		[Vector2(1250, 870), 0.9], [Vector2(980, 190), 1.0], [Vector2(1080, 120), 0.8], [Vector2(660, 120), 0.9],
		[Vector2(40, 260), 1.0], [Vector2(1560, 860), 1.1]]
	for entry in trees:
		_round_tree(entry[0], float(entry[1]))
	for p: Vector2 in [Vector2(260, 860), Vector2(500, 540), Vector2(1380, 840), Vector2(1560, 640)]:
		_palm(p)


func _round_tree(p: Vector2, s: float) -> void:
	_shadow(p + Vector2(0, 4), Vector2(32, 9) * s)
	draw_line(p, p + Vector2(0, -26) * s, Color("7A5232"), 8.0 * s, true)
	_blob(p + Vector2(0, -46) * s, Vector2(34, 30) * s, Color("3E8E41"))
	_blob(p + Vector2(-8, -54) * s, Vector2(22, 18) * s, Color("56A84F"))


func _palm(p: Vector2) -> void:
	_shadow(p + Vector2(0, 4), Vector2(24, 7))
	draw_line(p, p + Vector2(8, -60), Color("8A6A44"), 7.0, true)
	var top := p + Vector2(8, -60)
	for k in 6:
		var a := -PI * 0.5 + (float(k) - 2.5) * 0.55
		var tip := top + Vector2(cos(a), sin(a) * 0.6 + 0.35) * 42.0
		draw_line(top, tip, Color("3E8E41"), 7.0, true)
		draw_line(top, top.lerp(tip, 0.6), Color("5BAE4E"), 3.0, true)


func _draw_vignette() -> void:
	for k in 6:
		var w := 18.0 + 10.0 * float(k)
		var a := 0.05
		draw_rect(Rect2(0, 0, size.x, w), Color(0.1, 0.25, 0.1, a))
		draw_rect(Rect2(0, size.y - w, size.x, w), Color(0.1, 0.25, 0.1, a))
		draw_rect(Rect2(0, 0, w, size.y), Color(0.1, 0.25, 0.1, a))
		draw_rect(Rect2(size.x - w, 0, w, size.y), Color(0.1, 0.25, 0.1, a))


func _shadow(c: Vector2, r: Vector2) -> void:
	_blob(c, r, Color(0.1, 0.25, 0.05), 0.18)


func _round_rect(r: Rect2, color: Color, radius: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	box.anti_aliasing = true
	draw_style_box(box, r)


func _round_rect_outline(r: Rect2, color: Color, radius: float, width: float) -> void:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = color
	box.set_border_width_all(int(width))
	box.set_corner_radius_all(int(radius))
	box.anti_aliasing = true
	draw_style_box(box, r)


## What moves: river glints, two boats, the nagordola, bunting, fireflies
## in the forest and drifting cloud shadows. Redrawn each frame (small).
class Animated extends Control:
	var t: float = 0.0
	var river: Array[Vector2] = []
	func river_at(f: float) -> Vector2:
		var x := clampf(f, 0.0, 1.0) * float(river.size() - 1)
		var i := mini(int(x), river.size() - 2)
		return river[i].lerp(river[i + 1], x - float(i))
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		# Glints that drift down the river.
		for k in 14:
			var f := fmod(float(k) / 14.0 + t * 0.025, 1.0)
			var p := river_at(f) + Vector2(sin(float(k) * 2.1) * 26.0, 0)
			draw_line(p, p + Vector2(18, 0), Color(1, 1, 1, 0.55 * sin(f * PI)), 3.0, true)
		# Boats bobbing by the ghat.
		for k in 2:
			var p := river_at(0.6 + 0.3 * float(k)) + Vector2(-14 + 28.0 * float(k), 3.0 * sin(t * 1.6 + float(k)))
			_boat(p, [Color("C8603A"), Color("3F7FA8")][k])
		# The nagordola at the fair.
		var hub := Vector2(470, 120)
		draw_line(hub + Vector2(-34, 62), hub, Color("8A5E36"), 5.0, true)
		draw_line(hub + Vector2(34, 62), hub, Color("8A5E36"), 5.0, true)
		draw_arc(hub, 50.0, 0.0, TAU, 32, Color("E85A71"), 4.0, true)
		for k in 6:
			var a := t * 0.6 + TAU * float(k) / 6.0
			var p := hub + Vector2(cos(a), sin(a)) * 50.0
			draw_line(hub, p, Color("F2C94C"), 2.0, true)
			draw_rect(Rect2(p + Vector2(-8, -2), Vector2(16, 12)), [Color("3BA7D8"), Color("8DC63F"), Color("F28C28")][k % 3])
		draw_circle(hub, 7.0, Color("6E4A2A"), true, -1.0, true)
		# Bunting over the fair, gently waving.
		var colors := [Color("E85A71"), Color("F2C94C"), Color("3BA7D8"), Color("8DC63F")]
		for k in 12:
			var x := 110.0 + 26.0 * float(k)
			var y := 90.0 + 10.0 * sin(float(k) / 11.0 * PI) + 2.0 * sin(t * 2.0 + float(k))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y), Vector2(x + 9, y), Vector2(x, y + 18)]), colors[k % 4])
		# Fireflies in the forest.
		for k in 10:
			var p := Vector2(100 + 50.0 * float(k), 300 + 40.0 * sin(float(k) * 1.7)) + Vector2(sin(t * 0.7 + float(k)) * 14.0, cos(t * 0.9 + float(k) * 2.0) * 10.0)
			var a := 0.35 + 0.35 * sin(t * 3.0 + float(k) * 1.3)
			draw_circle(p, 5.0, Color(1.0, 0.95, 0.5, a * 0.5), true, -1.0, true)
			draw_circle(p, 2.2, Color(1.0, 1.0, 0.7, a), true, -1.0, true)
		# Soft cloud shadows drifting over the land.
		for k in 3:
			var x := fmod(t * 14.0 + 560.0 * float(k), 2000.0) - 200.0
			var c := Vector2(x, 180.0 + 260.0 * float(k))
			var pts := PackedVector2Array()
			for i in 20:
				var a := TAU * float(i) / 20.0
				pts.append(c + Vector2(cos(a) * 160.0, sin(a) * 60.0))
			draw_colored_polygon(pts, Color(0.1, 0.2, 0.3, 0.06))
	func _boat(p: Vector2, color: Color) -> void:
		draw_colored_polygon(PackedVector2Array([p + Vector2(-26, -4), p + Vector2(26, -4), p + Vector2(18, 8), p + Vector2(-18, 8)]), Color("6E4A2A"))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -6), p + Vector2(12, -6), p + Vector2(8, -18), p + Vector2(-8, -18)]), color)
