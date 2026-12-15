extends Control
## WorldMapPage - the drawing on the map's parchment: soft fields, a river
## with a little bridge, trees, clouds, a compass rose and the dashed path
## through the six places (with a ring of grass under every place). Drawn
## in code, under the place buttons.

var points: Array[Vector2] = []
## Keep the drawing inside the page.
var clip: Rect2 = Rect2(0, 0, 1600, 900)

const FIELD := Color("CFE6A6")
const FIELD_DARK := Color("A9D07E")
const RIVER := Color("9CCBEA")
const RIVER_EDGE := Color("6FAAD6")
const PATH := Color("A9583A")
const TREE := Color("5E9A3A")
const TREE_DARK := Color("3F7A2A")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	# Soft fields.
	for f in [Rect2(110, 470, 420, 300), Rect2(600, 160, 460, 240), Rect2(1040, 470, 400, 300), Rect2(1250, 160, 240, 200)]:
		_blob(f.get_center(), f.size * 0.5, FIELD, 18)
		_blob(f.get_center() + Vector2(20, 18), f.size * 0.32, FIELD_DARK, 14)
	# A river from the top middle down to the bottom.
	var river := PackedVector2Array()
	var y := clip.position.y
	while y <= clip.end.y:
		river.append(Vector2(842 + sin(y * 0.012) * 70.0, y))
		y += 12.0
	draw_polyline(river, RIVER_EDGE, 44.0, true)
	draw_polyline(river, RIVER, 34.0, true)
	for k in 6:
		var wy := clip.position.y + 80.0 + k * 120.0
		var wx := 842 + sin(wy * 0.012) * 70.0
		draw_arc(Vector2(wx - 6, wy), 8.0, PI * 1.1, PI * 1.9, 8, Color(1, 1, 1, 0.7), 2.5)
	# Trees and clouds.
	for t in [Vector2(150, 250), Vector2(190, 290), Vector2(360, 230), Vector2(610, 470), Vector2(1080, 250),
			Vector2(1120, 290), Vector2(1310, 720), Vector2(1460, 560), Vector2(560, 780), Vector2(980, 760)]:
		draw_rect(Rect2(t + Vector2(-3, 8), Vector2(6, 16)), Color("7A4E2A"))
		draw_circle(t + Vector2(0, 3), 18.0, TREE_DARK)
		draw_circle(t, 16.0, TREE)
		draw_circle(t + Vector2(-5, -5), 6.0, Color(1, 1, 1, 0.18))
	for cl in [Vector2(300, 150), Vector2(1240, 760), Vector2(640, 760)]:
		for o in [Vector2(-22, 4), Vector2(0, -6), Vector2(24, 4)]:
			draw_circle(cl + o, 20.0, Color(1, 1, 1, 0.75))
	_compass(Vector2(1440, 760), 44.0)

	if points.size() < 2:
		return
	# Grass rings under the places, then the dashed path between them.
	var curve := _curve()
	for p in points:
		draw_circle(p + Vector2(0, 14), 92.0, Color(0.2, 0.35, 0.1, 0.12))
		_blob(p + Vector2(0, 10), Vector2(96, 84), Color("BFE08F"), 16)
	draw_polyline(curve, Color(0.45, 0.25, 0.1, 0.12), 16.0, true)
	var dist := 0.0
	for i in curve.size() - 1:
		var a := curve[i]
		var b := curve[i + 1]
		var seg := a.distance_to(b)
		var t := 0.0
		while t < seg:
			var on := fmod(dist + t, 34.0) < 20.0
			var step := minf(4.0, seg - t)
			if on and not _near_stop(a.lerp(b, t / seg)):
				draw_line(a.lerp(b, t / seg), a.lerp(b, (t + step) / seg), PATH, 9.0, true)
			t += step
		dist += seg
	# A little wooden bridge where the path crosses the river.
	for i in curve.size() - 1:
		var mid := curve[i]
		if absf(mid.x - (842 + sin(mid.y * 0.012) * 70.0)) < 6.0:
			draw_rect(Rect2(mid + Vector2(-34, -16), Vector2(68, 32)), Color("B07A47"))
			for k in 5:
				draw_line(mid + Vector2(-30 + k * 15, -16), mid + Vector2(-30 + k * 15, 16), Color("7A4E2A"), 2.0)
			break


func _curve() -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var mid := (a + b) * 0.5 + Vector2(0, 60 if i % 2 == 0 else -60)
		for step in 24:
			var t := float(step) / 24.0
			out.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
	out.append(points[points.size() - 1])
	return out


func _near_stop(p: Vector2) -> bool:
	for s in points:
		if p.distance_to(s) < 92.0:
			return true
	return false


func _blob(c: Vector2, r: Vector2, color: Color, n: int) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		var wobble := 1.0 + 0.07 * sin(a * 3.0 + c.x * 0.01)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y) * wobble)
	draw_colored_polygon(pts, color)


func _compass(c: Vector2, r: float) -> void:
	draw_circle(c, r, Color(1, 1, 1, 0.35))
	draw_arc(c, r, 0, TAU, 32, Color("8A5A35"), 2.5, true)
	for k in 4:
		var a := PI * 0.5 * float(k) - PI * 0.5
		var tip := c + Vector2(cos(a), sin(a)) * r * 0.9
		var side := Vector2(cos(a + PI * 0.5), sin(a + PI * 0.5)) * r * 0.16
		draw_colored_polygon(PackedVector2Array([tip, c + side, c - side]), Color("C0392B") if k == 0 else Color("8A5A35"))
	draw_circle(c, r * 0.1, Color("E9B949"))
