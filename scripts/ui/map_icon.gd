extends Control
## MapIcon - small round picture badges drawn in code, for the stage map
## stops and the letter garden: a village hut, a ghat with a boat, a tea
## hill, the Sundarbans trees, the fair's nagordola, and a flower that grows
## from a seed to full bloom (growth 0..3).

@export var kind: String = "village"
## For "flower": 0 seed, 1 sprout, 2 bud, 3 full flower.
@export var growth: int = 0
@export var petal_color: Color = Color("F28DB2")
@export var draw_badge: bool = true
@export var locked: bool = false

const CREAM := Color("FFFAE8")
const EDGE := Color("9B7445")
const SKY := Color("CFEAF7")
const GRASS := Color("7CC04E")
const GRASS_DARK := Color("4E9A3A")
const MUD := Color("B9824A")
const THATCH := Color("D8A94B")
const WATER := Color("3E8ED0")
const WOOD := Color("8A5A35")
const TEA := Color("2E9C6A")
const TEA_DARK := Color("1F7550")
const FOREST := Color("2F5D2A")
const PINK := Color("D9577A")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var c := size * 0.5
	var r: float = s * 0.5
	if draw_badge:
		draw_circle(c, r, EDGE)
		draw_circle(c, r - 3.0, SKY if kind != "flower" else CREAM)
	match kind:
		"village":
			_village(c, r)
		"ghat":
			_ghat(c, r)
		"tea":
			_tea(c, r)
		"forest":
			_forest(c, r)
		"fair":
			_fair(c, r)
		"flower":
			_flower(c, r)
	if locked and draw_badge:
		draw_circle(c, r - 3.0, Color(0.55, 0.55, 0.5, 0.55))


func _p(c: Vector2, r: float, x: float, y: float) -> Vector2:
	# x, y in -1..1 badge space.
	return c + Vector2(x, y) * r


func _poly(c: Vector2, r: float, pts: Array, color: Color) -> void:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(_p(c, r, q.x, q.y))
	draw_colored_polygon(out, color)


func _ground(c: Vector2, r: float, color: Color) -> void:
	_poly(c, r, [Vector2(-0.92, 0.25), Vector2(0.92, 0.25), Vector2(0.75, 0.62), Vector2(0.4, 0.86), Vector2(-0.4, 0.86), Vector2(-0.75, 0.62)], color)


func _village(c: Vector2, r: float) -> void:
	_ground(c, r, GRASS)
	_poly(c, r, [Vector2(-0.45, -0.02), Vector2(0.45, -0.02), Vector2(0.45, 0.42), Vector2(-0.45, 0.42)], MUD)
	_poly(c, r, [Vector2(-0.62, 0.02), Vector2(0.0, -0.55), Vector2(0.62, 0.02)], THATCH)
	_poly(c, r, [Vector2(-0.1, 0.14), Vector2(0.1, 0.14), Vector2(0.1, 0.42), Vector2(-0.1, 0.42)], WOOD)
	# Palm on the side.
	draw_line(_p(c, r, 0.62, 0.45), _p(c, r, 0.68, -0.35), WOOD, maxf(2.0, r * 0.07))
	for a in [-2.4, -1.9, -1.2, -0.7]:
		var tip := _p(c, r, 0.68, -0.35) + Vector2(cos(a), sin(a)) * r * 0.32
		draw_line(_p(c, r, 0.68, -0.35), tip, GRASS_DARK, maxf(2.0, r * 0.08))


func _ghat(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.95, 0.05), Vector2(0.95, 0.05), Vector2(0.8, 0.6), Vector2(0.4, 0.86), Vector2(-0.4, 0.86), Vector2(-0.8, 0.6)], WATER)
	# Brick steps on the left.
	for i in 3:
		var y0: float = 0.05 + 0.13 * float(i)
		_poly(c, r, [Vector2(-0.9, y0), Vector2(-0.45 + 0.1 * float(i), y0), Vector2(-0.45 + 0.1 * float(i), y0 + 0.13), Vector2(-0.9, y0 + 0.13)], Color("C0643F").darkened(0.08 * float(i)))
	# Boat with a sail.
	_poly(c, r, [Vector2(-0.2, 0.30), Vector2(0.75, 0.30), Vector2(0.55, 0.46), Vector2(0.0, 0.46)], WOOD)
	draw_line(_p(c, r, 0.3, 0.30), _p(c, r, 0.3, -0.55), WOOD, maxf(2.0, r * 0.05))
	_poly(c, r, [Vector2(0.32, -0.52), Vector2(0.32, 0.22), Vector2(0.78, 0.18)], Color("F6E7C8"))


func _tea(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.95, 0.4), Vector2(-0.4, -0.45), Vector2(0.1, -0.1), Vector2(0.45, -0.55), Vector2(0.95, 0.4), Vector2(0.4, 0.86), Vector2(-0.4, 0.86)], TEA)
	for i in 4:
		var y: float = -0.18 + 0.2 * float(i)
		draw_line(_p(c, r, -0.7 + 0.08 * float(i), y + 0.12), _p(c, r, 0.75 - 0.05 * float(i), y), TEA_DARK, maxf(2.0, r * 0.07))
	# Shade tree.
	draw_line(_p(c, r, -0.05, 0.05), _p(c, r, -0.05, -0.45), WOOD, maxf(2.0, r * 0.05))
	draw_circle(_p(c, r, -0.05, -0.52), r * 0.2, GRASS_DARK)


func _forest(c: Vector2, r: float) -> void:
	_ground(c, r, Color("6A8F3A"))
	for t: Vector3 in [Vector3(-0.45, 0.45, 0.7), Vector3(0.45, 0.45, 0.75), Vector3(0.0, 0.5, 1.0)]:
		var x: float = t.x
		var base: float = t.y
		var h: float = t.z
		draw_line(_p(c, r, x, base), _p(c, r, x, base - 0.2), WOOD, maxf(2.0, r * 0.07))
		_poly(c, r, [Vector2(x - 0.28 * h, base - 0.15), Vector2(x, base - 0.95 * h - 0.05), Vector2(x + 0.28 * h, base - 0.15)], FOREST.lightened(0.08 * (1.0 - h)))
	# Small tiger stripes peeking (orange with dark stripes).
	_poly(c, r, [Vector2(0.18, 0.62), Vector2(0.55, 0.62), Vector2(0.55, 0.76), Vector2(0.18, 0.76)], Color("E8892B"))
	for i in 3:
		var x: float = 0.26 + 0.1 * float(i)
		draw_line(_p(c, r, x, 0.62), _p(c, r, x, 0.76), Color("2A1A0E"), maxf(1.5, r * 0.035))


func _fair(c: Vector2, r: float) -> void:
	_ground(c, r, Color("E6C98F"))
	var hub := _p(c, r, 0.0, -0.12)
	var wheel_r: float = r * 0.52
	draw_arc(hub, wheel_r, 0.0, TAU, 28, PINK, maxf(2.0, r * 0.07))
	for k in 8:
		var a: float = TAU * float(k) / 8.0
		var tip := hub + Vector2(cos(a), sin(a)) * wheel_r
		draw_line(hub, tip, PINK.darkened(0.2), maxf(1.0, r * 0.03))
		draw_circle(tip, r * 0.08, [Color("FFD166"), Color("3E8ED0"), Color("6FB24A"), Color("F28DB2")][k % 4])
	draw_line(hub, _p(c, r, -0.35, 0.6), WOOD, maxf(2.0, r * 0.06))
	draw_line(hub, _p(c, r, 0.35, 0.6), WOOD, maxf(2.0, r * 0.06))
	draw_circle(hub, r * 0.07, Color("FFD166"))


func _flower(c: Vector2, r: float) -> void:
	# Soil mound.
	_poly(c, r, [Vector2(-0.6, 0.62), Vector2(-0.3, 0.46), Vector2(0.3, 0.46), Vector2(0.6, 0.62), Vector2(0.4, 0.78), Vector2(-0.4, 0.78)], MUD)
	if growth <= 0:
		draw_circle(_p(c, r, 0.0, 0.44), r * 0.08, WOOD.darkened(0.2))
		return
	var stem_tops: Array[float] = [0.46, 0.15, -0.12, -0.3]
	var stem_top_y: float = stem_tops[clampi(growth, 0, 3)]
	draw_line(_p(c, r, 0.0, 0.5), _p(c, r, 0.0, stem_top_y), GRASS_DARK, maxf(2.0, r * 0.07))
	_poly(c, r, [Vector2(0.0, 0.3), Vector2(0.32, 0.12), Vector2(0.12, 0.32)], GRASS)
	if growth >= 2:
		_poly(c, r, [Vector2(0.0, 0.2), Vector2(-0.3, 0.02), Vector2(-0.12, 0.22)], GRASS)
	if growth == 1:
		_poly(c, r, [Vector2(0.0, 0.22), Vector2(-0.2, 0.08), Vector2(-0.06, 0.24)], GRASS)
		return
	var head := _p(c, r, 0.0, stem_top_y)
	if growth == 2:
		draw_circle(head, r * 0.17, petal_color)
		_poly(c, r, [Vector2(-0.14, stem_top_y + 0.04), Vector2(0.0, stem_top_y + 0.2), Vector2(0.14, stem_top_y + 0.04)], GRASS_DARK)
		return
	var petals: int = 8
	for k in petals:
		var a: float = TAU * float(k) / float(petals)
		draw_circle(head + Vector2(cos(a), sin(a)) * r * 0.25, r * 0.17, petal_color if k % 2 == 0 else petal_color.lightened(0.15))
	draw_circle(head, r * 0.15, Color("FFD166"))
