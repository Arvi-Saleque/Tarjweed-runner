extends Control
## MapIcon - small round picture badges drawn in code, for the stage map
## stops and the letter garden: a village hut, a ghat with a boat, a tea
## hill, the Sundarbans trees, the fair's nagordola, a sea beach, the three
## mini-games (fireflies, boat race, finger tracing), a flower that grows
## from a seed to full bloom (growth 0..3), the doel's nest and "আমার গ্রাম"
## (two little huts with a fence).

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
const INK := Color("1E5128")
const BugArt = preload("res://scripts/ui/bug_art.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
const ActivityArtScript = preload("res://scripts/learning/activities/activity_art.gd")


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
		"beach":
			_beach(c, r)
		"firefly":
			_firefly(c, r)
		"boat_race":
			_boat_race(c, r)
		"trace":
			_trace(c, r)
		"flower":
			_flower(c, r)
		"nest":
			_nest(c, r)
		"my_village":
			_my_village(c, r)
		"butterfly":
			_butterfly_icon(c, r)
		"bag":
			_bag(c, r)
		"playhouse":
			_playhouse(c, r)
		"grownups":
			_grownups(c, r)
		"sound_on", "sound_off":
			_speaker(c, r, kind == "sound_on")
		"lock":
			_lock(c, r, false)
		"unlock":
			_lock(c, r, true)
		"story":
			_story(c, r)
		"album":
			_album(c, r)
		"certificate":
			_certificate(c, r)
		"settings":
			_settings(c, r)
		"report":
			_report(c, r)
		"clock":
			_clock(c, r)
		"family":
			_family(c, r)
		"exit":
			_exit(c, r)
		"hero":
			_hero(c, r)
		"play":
			_play_glyph(c, r)
		"help":
			_help_glyph(c, r)
		"replay":
			_replay_glyph(c, r)
		"home":
			_home_glyph(c, r)
		"map":
			_map_scroll(c, r)
		"flame":
			_flame(c, r)
		"treasure":
			ActivityArtScript.chest(self, _p(c, r, 0, 0.55), r / 125.0, 0.0, 0.0, Color("E2373E"))
		"world":
			# A rolled-up storybook world: green hills, a path and a flag.
			draw_circle(_p(c, r, 0, 0.35), r * 0.62, GRASS)
			draw_circle(_p(c, r, -0.35, 0.45), r * 0.4, GRASS_DARK)
			draw_line(_p(c, r, -0.5, 0.65), _p(c, r, 0.3, 0.05), MUD, r * 0.12)
			draw_line(_p(c, r, 0.3, 0.05), _p(c, r, 0.3, -0.6), WOOD, r * 0.07)
			_poly(c, r, [Vector2(0.3, -0.6), Vector2(0.75, -0.45), Vector2(0.3, -0.3)], Color("E2373E"))
			StoryArt.letter_glyph(self, "ب", _p(c, r, -0.25, -0.2), r * 0.7, INK)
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


func _beach(c: Vector2, r: float) -> void:
	# Sea, foam line and sand.
	_poly(c, r, [Vector2(-0.95, -0.05), Vector2(0.95, -0.05), Vector2(0.95, 0.3), Vector2(-0.95, 0.3)], WATER)
	draw_line(_p(c, r, -0.9, 0.3), _p(c, r, 0.9, 0.3), Color.WHITE, maxf(2.0, r * 0.06))
	_poly(c, r, [Vector2(-0.95, 0.32), Vector2(0.95, 0.32), Vector2(0.75, 0.62), Vector2(0.4, 0.86), Vector2(-0.4, 0.86), Vector2(-0.75, 0.62)], Color("EFD9A0"))
	# Sun.
	draw_circle(_p(c, r, -0.45, -0.45), r * 0.18, Color("FFD166"))
	# Coconut palm.
	draw_line(_p(c, r, 0.45, 0.62), _p(c, r, 0.58, -0.38), WOOD, maxf(2.0, r * 0.07))
	for a in [-2.6, -2.0, -1.3, -0.6, -0.1]:
		var tip := _p(c, r, 0.58, -0.38) + Vector2(cos(a), sin(a)) * r * 0.34
		draw_line(_p(c, r, 0.58, -0.38), tip, GRASS_DARK, maxf(2.0, r * 0.08))
	# Fishing boat on the water.
	_poly(c, r, [Vector2(-0.6, 0.08), Vector2(-0.05, 0.08), Vector2(-0.15, 0.2), Vector2(-0.5, 0.2)], Color("C0643F"))


func _firefly(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color("1B2A4A"))
	_ground(c, r, Color("24452A"))
	for q: Vector3 in [Vector3(-0.45, -0.3, 0.55), Vector3(0.35, -0.42, 0.45), Vector3(0.1, 0.15, 0.8)]:
		BugArt.firefly(self, _p(c, r, q.x, q.y), r * q.z, 0.0, q.x * 5.0)


func _boat_race(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.95, -0.1), Vector2(0.95, -0.1), Vector2(0.8, 0.6), Vector2(0.4, 0.86), Vector2(-0.4, 0.86), Vector2(-0.8, 0.6)], WATER)
	for row in 2:
		var y: float = 0.05 + 0.38 * float(row)
		var x0: float = -0.75 + 0.25 * float(row)
		_poly(c, r, [Vector2(x0, y), Vector2(x0 + 1.3, y), Vector2(x0 + 1.15, y + 0.14), Vector2(x0 + 0.12, y + 0.14)], Color("C0643F") if row == 0 else WOOD)
		for k in 4:
			draw_circle(_p(c, r, x0 + 0.25 + 0.25 * float(k), y - 0.06), r * 0.06, Color("F6E7C8"))


func _trace(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, CREAM)
	# Lined copybook page.
	_poly(c, r, [Vector2(-0.6, -0.65), Vector2(0.6, -0.65), Vector2(0.6, 0.7), Vector2(-0.6, 0.7)], Color.WHITE)
	for i in 4:
		var y: float = -0.4 + 0.3 * float(i)
		draw_line(_p(c, r, -0.55, y), _p(c, r, 0.55, y), Color("BFD4EE"), maxf(1.0, r * 0.02))
	# A dotted ب-like curve with its dot, and a pencil.
	var points: Array[Vector2] = []
	for k in 9:
		var t: float = float(k) / 8.0
		points.append(_p(c, r, 0.4 - 0.8 * t, 0.05 + 0.25 * sin(t * PI)))
	for i in points.size():
		draw_circle(points[i], r * 0.045, Color("1E5128"))
	draw_circle(_p(c, r, 0.0, 0.5), r * 0.07, Color("1E5128"))
	draw_line(_p(c, r, 0.35, -0.55), _p(c, r, 0.75, -0.15), Color("F2C94C"), maxf(3.0, r * 0.12))
	draw_line(_p(c, r, 0.35, -0.55), _p(c, r, 0.28, -0.62), Color("8A5A35"), maxf(3.0, r * 0.12))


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


func _nest(c: Vector2, r: float) -> void:
	# A branch with leaves, the nest on it and the doel beside it.
	draw_line(_p(c, r, -0.95, 0.42), _p(c, r, 0.95, 0.3), WOOD, maxf(3.0, r * 0.12))
	for x in [-0.7, -0.2, 0.55]:
		_poly(c, r, [Vector2(x, 0.36), Vector2(x + 0.12, 0.52), Vector2(x + 0.26, 0.36), Vector2(x + 0.12, 0.28)], GRASS_DARK)
	var bowl: Array = []
	for i in 9:
		var a := PI * float(i) / 8.0
		bowl.append(Vector2(-0.18 + cos(a) * 0.48, 0.2 + sin(a) * 0.22))
	_poly(c, r, bowl, Color("8A5E36"))
	draw_line(_p(c, r, -0.62, 0.22), _p(c, r, 0.28, 0.22), Color("C79A5E"), maxf(2.0, r * 0.06))
	draw_line(_p(c, r, -0.56, 0.32), _p(c, r, 0.2, 0.3), Color("6E4A2A"), maxf(1.5, r * 0.04))
	# Doel: black body, white belly bar, tail up.
	_poly(c, r, [Vector2(0.38, -0.02), Vector2(0.24, -0.42), Vector2(0.32, -0.44), Vector2(0.46, -0.08)], Color("1D2230"))
	draw_circle(_p(c, r, 0.52, 0.0), r * 0.17, Color("1D2230"))
	draw_circle(_p(c, r, 0.68, -0.16), r * 0.1, Color("1D2230"))
	draw_line(_p(c, r, 0.44, 0.06), _p(c, r, 0.62, 0.06), Color("F7F7F2"), maxf(2.0, r * 0.06))
	draw_circle(_p(c, r, 0.7, -0.18), maxf(1.0, r * 0.025), Color("F7F7F2"))
	_poly(c, r, [Vector2(0.77, -0.18), Vector2(0.88, -0.15), Vector2(0.77, -0.12)], Color("2B2B2B"))


func _my_village(c: Vector2, r: float) -> void:
	_ground(c, r, GRASS)
	for hut in [[-0.42, 0.0, 0.7], [0.3, 0.1, 0.85]]:
		var x: float = hut[0]
		var y: float = hut[1]
		var k: float = hut[2]
		_poly(c, r, [Vector2(x - 0.3 * k, y), Vector2(x + 0.3 * k, y), Vector2(x + 0.3 * k, y + 0.36 * k), Vector2(x - 0.3 * k, y + 0.36 * k)], MUD)
		_poly(c, r, [Vector2(x - 0.42 * k, y + 0.03), Vector2(x, y - 0.42 * k), Vector2(x + 0.42 * k, y + 0.03)], THATCH)
		_poly(c, r, [Vector2(x - 0.07 * k, y + 0.14 * k), Vector2(x + 0.07 * k, y + 0.14 * k), Vector2(x + 0.07 * k, y + 0.36 * k), Vector2(x - 0.07 * k, y + 0.36 * k)], WOOD)
	for i in 6:
		var fx := -0.75 + 0.3 * float(i)
		draw_line(_p(c, r, fx, 0.72), _p(c, r, fx, 0.5), Color("C9A867"), maxf(2.0, r * 0.05))
	draw_line(_p(c, r, -0.8, 0.6), _p(c, r, 0.8, 0.6), Color("A9834C"), maxf(1.5, r * 0.04))
	draw_circle(_p(c, r, -0.05, 0.55), r * 0.07, PINK)
	draw_circle(_p(c, r, 0.72, 0.42), r * 0.06, Color("F2C94C"))


# =============================================================================
# Menu pictures (home screen, my bag, grown-ups' corner)
# =============================================================================

func _butterfly_icon(c: Vector2, r: float) -> void:
	_ground(c, r, GRASS)
	for x in [-0.55, 0.0, 0.55]:
		draw_circle(_p(c, r, x, 0.45), r * 0.12, PINK if x != 0.0 else Color("FFD166"))
	BugArt.butterfly(self, _p(c, r, 0.0, -0.12), r * 1.15, 0.0, 0.0, Color("F28DB2"), Color("FFD166"))


## A jute bag (ঝোলা) with a letter tile and a picture peeking out.
func _bag(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color("FFE9C2"))
	# Handle.
	var handle := PackedVector2Array()
	for i in 13:
		var a: float = PI + PI * float(i) / 12.0
		handle.append(_p(c, r, cos(a) * 0.36, -0.2 + sin(a) * 0.5))
	draw_polyline(handle, Color("8A5A35"), maxf(3.0, r * 0.09), true)
	# Things peeking out: a flower, a letter tile.
	_poly(c, r, [Vector2(-0.38, -0.45), Vector2(-0.02, -0.45), Vector2(-0.02, -0.05), Vector2(-0.38, -0.05)], Color.WHITE)
	StoryArt.letter_glyph(self, "ب", _p(c, r, -0.2, -0.27), r * 0.36, INK)
	draw_line(_p(c, r, 0.25, -0.05), _p(c, r, 0.25, -0.5), GRASS_DARK, maxf(2.0, r * 0.05))
	for k in 5:
		var a: float = TAU * float(k) / 5.0
		draw_circle(_p(c, r, 0.25, -0.55) + Vector2(cos(a), sin(a)) * r * 0.1, r * 0.08, PINK)
	draw_circle(_p(c, r, 0.25, -0.55), r * 0.06, Color("FFD166"))
	# The bag body.
	_poly(c, r, [Vector2(-0.6, -0.12), Vector2(0.6, -0.12), Vector2(0.52, 0.72), Vector2(-0.52, 0.72)], Color("C9A060"))
	for i in 5:
		var y: float = -0.02 + 0.15 * float(i)
		draw_line(_p(c, r, -0.57, y), _p(c, r, 0.57, y), Color("B08A4E"), maxf(1.0, r * 0.025))
	_poly(c, r, [Vector2(-0.6, -0.12), Vector2(0.6, -0.12), Vector2(0.58, 0.02), Vector2(-0.58, 0.02)], Color("D9577A"))
	draw_circle(_p(c, r, 0.0, 0.36), r * 0.12, Color("FFD166"))


## খেলাঘর: a ball, a top and a little toy boat.
func _playhouse(c: Vector2, r: float) -> void:
	_ground(c, r, GRASS)
	# Ball.
	draw_circle(_p(c, r, -0.38, 0.1), r * 0.3, Color("E5534B"))
	draw_arc(_p(c, r, -0.38, 0.1), r * 0.3, -0.6, 1.4, 16, Color.WHITE, maxf(2.0, r * 0.06))
	draw_line(_p(c, r, -0.68, 0.1), _p(c, r, -0.08, 0.1), Color("FFD166"), maxf(2.0, r * 0.06))
	# Spinning top (লাটিম).
	_poly(c, r, [Vector2(0.15, -0.35), Vector2(0.65, -0.35), Vector2(0.4, 0.3)], Color("2F80ED"))
	_poly(c, r, [Vector2(0.15, -0.35), Vector2(0.65, -0.35), Vector2(0.56, -0.2), Vector2(0.24, -0.2)], Color("FFD166"))
	draw_line(_p(c, r, 0.4, -0.35), _p(c, r, 0.4, -0.55), WOOD, maxf(2.0, r * 0.07))
	# Paper boat.
	_poly(c, r, [Vector2(-0.1, 0.48), Vector2(0.62, 0.48), Vector2(0.5, 0.66), Vector2(0.02, 0.66)], Color.WHITE)
	_poly(c, r, [Vector2(0.14, 0.48), Vector2(0.28, 0.25), Vector2(0.42, 0.48)], Color("F6E7C8"))


## বড়দের কোণা: a grown-up's cup of tea and an open notebook.
func _grownups(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color("DCEBFA"))
	# Notebook.
	_poly(c, r, [Vector2(-0.7, -0.4), Vector2(0.05, -0.32), Vector2(0.05, 0.5), Vector2(-0.7, 0.42)], Color.WHITE)
	for i in 4:
		var y: float = -0.18 + 0.16 * float(i)
		draw_line(_p(c, r, -0.6, y), _p(c, r, -0.05, y + 0.05), Color("7FA7D6"), maxf(1.0, r * 0.03))
	draw_line(_p(c, r, -0.7, -0.4), _p(c, r, -0.7, 0.42), Color("3F7FA8"), maxf(2.0, r * 0.06))
	# Cup of tea.
	_poly(c, r, [Vector2(0.18, 0.0), Vector2(0.68, 0.0), Vector2(0.6, 0.52), Vector2(0.26, 0.52)], Color("3F7FA8"))
	draw_arc(_p(c, r, 0.7, 0.22), r * 0.14, -1.4, 1.4, 12, Color("3F7FA8"), maxf(2.0, r * 0.07))
	_poly(c, r, [Vector2(0.2, 0.02), Vector2(0.66, 0.02), Vector2(0.65, 0.1), Vector2(0.21, 0.1)], Color("B5793D"))
	for x in [0.32, 0.48]:
		draw_arc(_p(c, r, x, -0.2), r * 0.08, PI * 0.5, PI * 1.5, 8, Color(1, 1, 1, 0.9), maxf(1.5, r * 0.04))


func _speaker(c: Vector2, r: float, on: bool) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color.WHITE)
	_poly(c, r, [Vector2(-0.55, -0.2), Vector2(-0.3, -0.2), Vector2(0.05, -0.5), Vector2(0.05, 0.5), Vector2(-0.3, 0.2), Vector2(-0.55, 0.2)], INK)
	if on:
		for k in 2:
			draw_arc(_p(c, r, 0.08, 0.0), r * (0.28 + 0.2 * float(k)), -0.8, 0.8, 12, INK, maxf(2.0, r * 0.08))
	else:
		draw_line(_p(c, r, 0.2, -0.25), _p(c, r, 0.62, 0.25), Color("E5534B"), maxf(3.0, r * 0.1))
		draw_line(_p(c, r, 0.62, -0.25), _p(c, r, 0.2, 0.25), Color("E5534B"), maxf(3.0, r * 0.1))


func _lock(c: Vector2, r: float, open: bool) -> void:
	var shackle_c := _p(c, r, 0.0 if not open else 0.28, -0.18)
	draw_arc(shackle_c, r * 0.3, PI, TAU, 14, Color("7C7C72"), maxf(3.0, r * 0.12))
	draw_line(shackle_c + Vector2(-r * 0.3, 0), shackle_c + Vector2(-r * 0.3, r * 0.22), Color("7C7C72"), maxf(3.0, r * 0.12))
	if not open:
		draw_line(shackle_c + Vector2(r * 0.3, 0), shackle_c + Vector2(r * 0.3, r * 0.22), Color("7C7C72"), maxf(3.0, r * 0.12))
	_poly(c, r, [Vector2(-0.45, 0.0), Vector2(0.45, 0.0), Vector2(0.45, 0.62), Vector2(-0.45, 0.62)], Color("E3A41E") if not open else Color("6FB24A"))
	draw_circle(_p(c, r, 0.0, 0.25), r * 0.09, Color("5A3A20"))
	_poly(c, r, [Vector2(-0.04, 0.28), Vector2(0.04, 0.28), Vector2(0.06, 0.45), Vector2(-0.06, 0.45)], Color("5A3A20"))


## An open storybook with a little hut picture.
func _story(c: Vector2, r: float) -> void:
	for side: float in [-1.0, 1.0]:
		_poly(c, r, [Vector2(0.0, -0.4), Vector2(0.72 * side, -0.5), Vector2(0.72 * side, 0.45), Vector2(0.0, 0.55)], Color.WHITE)
	draw_line(_p(c, r, 0.0, -0.4), _p(c, r, 0.0, 0.55), EDGE, maxf(2.0, r * 0.05))
	_poly(c, r, [Vector2(-0.62, 0.1), Vector2(-0.12, 0.1), Vector2(-0.12, 0.38), Vector2(-0.62, 0.38)], GRASS)
	_poly(c, r, [Vector2(-0.52, 0.1), Vector2(-0.37, -0.18), Vector2(-0.22, 0.1)], THATCH)
	for i in 4:
		var y: float = -0.25 + 0.17 * float(i)
		draw_line(_p(c, r, 0.12, y), _p(c, r, 0.6, y - 0.03), Color("A9A28E"), maxf(1.0, r * 0.03))


## A photo with a corner fold: the letter picture album.
func _album(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.62, -0.5), Vector2(0.5, -0.62), Vector2(0.62, 0.48), Vector2(-0.5, 0.6)], Color("F6E7C8"))
	_poly(c, r, [Vector2(-0.48, -0.36), Vector2(0.4, -0.46), Vector2(0.49, 0.25), Vector2(-0.39, 0.34)], SKY)
	_poly(c, r, [Vector2(-0.39, 0.34), Vector2(-0.2, 0.0), Vector2(0.05, 0.3)], GRASS_DARK)
	_poly(c, r, [Vector2(-0.05, 0.3), Vector2(0.2, -0.05), Vector2(0.49, 0.25)], GRASS)
	draw_circle(_p(c, r, 0.25, -0.25), r * 0.1, Color("FFD166"))
	StoryArt.letter_glyph(self, "ا", _p(c, r, 0.0, 0.47), r * 0.2, INK)


## A rolled certificate with a red ribbon seal.
func _certificate(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.65, -0.45), Vector2(0.65, -0.45), Vector2(0.65, 0.35), Vector2(-0.65, 0.35)], Color("FFF6D8"))
	draw_rect(Rect2(_p(c, r, -0.58, -0.38), Vector2(r * 1.16, r * 0.66)), Color("E3A41E"), false, maxf(2.0, r * 0.05))
	for i in 3:
		var y: float = -0.22 + 0.15 * float(i)
		draw_line(_p(c, r, -0.45, y), _p(c, r, 0.3 - 0.15 * float(i), y), Color("A9A28E"), maxf(1.0, r * 0.03))
	_poly(c, r, [Vector2(0.3, 0.2), Vector2(0.42, 0.7), Vector2(0.5, 0.55), Vector2(0.58, 0.7), Vector2(0.62, 0.2)], Color("D9534F"))
	draw_circle(_p(c, r, 0.46, 0.18), r * 0.17, Color("D9534F"))
	draw_circle(_p(c, r, 0.46, 0.18), r * 0.09, Color("FFD166"))


## Three sliders: sound and picture settings.
func _settings(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color.WHITE)
	for i in 3:
		var y: float = -0.4 + 0.4 * float(i)
		draw_line(_p(c, r, -0.6, y), _p(c, r, 0.6, y), Color("A9A28E"), maxf(3.0, r * 0.08))
		var knob: float = [-0.25, 0.35, -0.05][i]
		draw_circle(_p(c, r, knob, y), r * 0.14, [Color("2F80ED"), Color("F2994A"), Color("6FB24A")][i])


## Bar chart going up: the learning report.
func _report(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color.WHITE)
	var heights: Array[float] = [0.3, 0.55, 0.8]
	var colors: Array[Color] = [Color("D9534F"), Color("E3A41E"), Color("3CA55C")]
	for i in 3:
		var x: float = -0.5 + 0.38 * float(i)
		_poly(c, r, [Vector2(x, 0.55 - heights[i]), Vector2(x + 0.26, 0.55 - heights[i]), Vector2(x + 0.26, 0.55), Vector2(x, 0.55)], colors[i])
	draw_line(_p(c, r, -0.6, 0.57), _p(c, r, 0.62, 0.57), INK, maxf(2.0, r * 0.05))


func _clock(c: Vector2, r: float) -> void:
	draw_circle(c, r * 0.68, Color("3F7FA8"))
	draw_circle(c, r * 0.58, Color.WHITE)
	for k in 12:
		var a: float = TAU * float(k) / 12.0
		draw_circle(c + Vector2(cos(a), sin(a)) * r * 0.48, r * 0.03, INK)
	draw_line(c, _p(c, r, 0.0, -0.4), INK, maxf(2.0, r * 0.06))
	draw_line(c, _p(c, r, 0.28, 0.1), INK, maxf(2.0, r * 0.06))
	draw_circle(c, r * 0.06, Color("E5534B"))


## A grown-up and a child holding hands.
func _family(c: Vector2, r: float) -> void:
	_ground(c, r, GRASS)
	# Grown-up.
	draw_circle(_p(c, r, -0.28, -0.42), r * 0.16, Color("C68B59"))
	_poly(c, r, [Vector2(-0.5, -0.22), Vector2(-0.06, -0.22), Vector2(0.0, 0.5), Vector2(-0.56, 0.5)], Color("3F7FA8"))
	# Child.
	draw_circle(_p(c, r, 0.36, -0.08), r * 0.13, Color("C68B59"))
	_poly(c, r, [Vector2(0.2, 0.08), Vector2(0.52, 0.08), Vector2(0.56, 0.55), Vector2(0.16, 0.55)], Color("E5534B"))
	draw_line(_p(c, r, -0.03, 0.1), _p(c, r, 0.2, 0.18), Color("C68B59"), maxf(2.0, r * 0.07))


## A door with an arrow going out.
func _exit(c: Vector2, r: float) -> void:
	_poly(c, r, [Vector2(-0.5, -0.6), Vector2(0.1, -0.6), Vector2(0.1, 0.6), Vector2(-0.5, 0.6)], WOOD)
	draw_circle(_p(c, r, 0.0, 0.05), r * 0.05, Color("FFD166"))
	draw_line(_p(c, r, 0.0, 0.0), _p(c, r, 0.62, 0.0), Color("E5534B"), maxf(3.0, r * 0.1))
	_poly(c, r, [Vector2(0.48, -0.16), Vector2(0.72, 0.0), Vector2(0.48, 0.16)], Color("E5534B"))


## The child's own hero, waist up.
func _hero(c: Vector2, r: float) -> void:
	if draw_badge:
		draw_circle(c, r - 3.0, Color("FFE9C2"))
	_ground(c, r, GRASS)
	StoryArt.hero(self, _p(c, r, 0.0, 0.82), r * 0.0075, 0.0, false)


## White button glyphs (drawn with a soft shadow, for coloured buttons).
func _play_glyph(c: Vector2, r: float) -> void:
	var pts := [Vector2(-0.34, -0.56), Vector2(0.6, 0.0), Vector2(-0.34, 0.56)]
	_poly(c + Vector2(0, r * 0.06), r, pts, Color(0, 0, 0, 0.2))
	_poly(c, r, pts, Color.WHITE)
	for i in pts.size():
		draw_line(_p(c, r, pts[i].x, pts[i].y), _p(c, r, pts[(i + 1) % 3].x, pts[(i + 1) % 3].y), Color.WHITE, r * 0.16, true)
		draw_circle(_p(c, r, pts[i].x, pts[i].y), r * 0.08, Color.WHITE)


func _replay_glyph(c: Vector2, r: float) -> void:
	var w := maxf(3.0, r * 0.18)
	draw_arc(c + Vector2(0, r * 0.05), r * 0.5, -PI * 0.35, PI * 1.45, 28, Color(0, 0, 0, 0.2), w, true)
	draw_arc(c, r * 0.5, -PI * 0.35, PI * 1.45, 28, Color.WHITE, w, true)
	var tip := c + Vector2(cos(-PI * 0.35), sin(-PI * 0.35)) * r * 0.5
	draw_colored_polygon(PackedVector2Array([tip + Vector2(-r * 0.34, -r * 0.08), tip + Vector2(r * 0.12, -r * 0.3), tip + Vector2(r * 0.08, r * 0.2)]), Color.WHITE)


func _home_glyph(c: Vector2, r: float) -> void:
	var shadow := Vector2(0, r * 0.06)
	for pass_i in 2:
		var off := shadow if pass_i == 0 else Vector2.ZERO
		var col := Color(0, 0, 0, 0.2) if pass_i == 0 else Color.WHITE
		_poly(c + off, r, [Vector2(-0.66, -0.02), Vector2(0.0, -0.62), Vector2(0.66, -0.02)], col)
		_poly(c + off, r, [Vector2(-0.46, -0.08), Vector2(0.46, -0.08), Vector2(0.46, 0.56), Vector2(-0.46, 0.56)], col)
	_poly(c, r, [Vector2(-0.13, 0.16), Vector2(0.13, 0.16), Vector2(0.13, 0.56), Vector2(-0.13, 0.56)], Color("2E8B45"))


## A parchment map with a dashed path and a little flag: "the village path".
func _map_scroll(c: Vector2, r: float) -> void:
	var paper := Color("FBEFCF")
	_poly(c, r, [Vector2(-0.66, -0.5), Vector2(0.66, -0.5), Vector2(0.66, 0.52), Vector2(-0.66, 0.52)], paper)
	for side: float in [-1.0, 1.0]:
		draw_circle(_p(c, r, 0.66 * side, -0.5), r * 0.1, Color("D9B47A"))
		draw_circle(_p(c, r, 0.66 * side, 0.52), r * 0.1, Color("D9B47A"))
	_poly(c, r, [Vector2(-0.5, 0.1), Vector2(-0.1, -0.05), Vector2(0.15, 0.3), Vector2(-0.4, 0.4)], Color("A8D98A"))
	_poly(c, r, [Vector2(0.18, -0.38), Vector2(0.55, -0.32), Vector2(0.5, 0.0), Vector2(0.2, -0.05)], Color("9CCBEA"))
	var path := [Vector2(-0.5, 0.36), Vector2(-0.22, 0.12), Vector2(0.02, 0.22), Vector2(0.22, -0.06), Vector2(0.4, -0.2)]
	for i in path.size() - 1:
		var a := _p(c, r, path[i].x, path[i].y)
		var b := _p(c, r, path[i + 1].x, path[i + 1].y)
		for k in 3:
			var t0 := float(k) / 3.0
			draw_line(a.lerp(b, t0), a.lerp(b, t0 + 0.17), Color("A9583A"), maxf(2.0, r * 0.06), true)
	var flag := _p(c, r, 0.4, -0.2)
	draw_line(flag, flag + Vector2(0, -r * 0.38), WOOD, maxf(2.0, r * 0.05))
	draw_colored_polygon(PackedVector2Array([flag + Vector2(0, -r * 0.38), flag + Vector2(r * 0.28, -r * 0.3), flag + Vector2(0, -r * 0.2)]), Color("E23B3B"))


## Extreme Adventure: a flame (three layers, orange to yellow).
func _flame(c: Vector2, r: float) -> void:
	var layers: Array = [[Color("E8361C"), 1.0], [Color("FF8A1E"), 0.72], [Color("FFD54A"), 0.42]]
	for layer: Array in layers:
		var k: float = float(layer[1])
		var pts := PackedVector2Array()
		for i in 40:
			var a := TAU * float(i) / 40.0
			# A teardrop: round at the bottom, a flicking tip at the top.
			var x := sin(a) * 0.62 * k
			var y := -cos(a) * 0.62 * k
			if y < 0.0:
				x *= 1.0 + y * 0.9
				y *= 1.0 + 0.85 * (1.0 - absf(sin(a)))
			pts.append(c + Vector2(x, y + 0.22 - (1.0 - k) * 0.18) * r)
		draw_colored_polygon(pts, layer[0])


## Doel's help: a speech bubble with a big question mark.
func _help_glyph(c: Vector2, r: float) -> void:
	var b := c + Vector2(0, -r * 0.08)
	draw_circle(b, r * 0.7, Color.WHITE)
	draw_colored_polygon(PackedVector2Array([b + Vector2(-r * 0.42, r * 0.42), b + Vector2(-r * 0.62, r * 0.86), b + Vector2(-r * 0.05, r * 0.62)]), Color.WHITE)
	var font := ThemeDB.fallback_font
	var fs := int(r * 1.05)
	var w := font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, b + Vector2(-w * 0.5, fs * 0.36), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2E86C1"))
