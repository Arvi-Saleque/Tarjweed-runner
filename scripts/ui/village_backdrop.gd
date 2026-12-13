extends Control
## VillageBackdrop - a living Bangladeshi village drawn in code, used behind
## the main menu and the village stage map. No image files, so it adds
## nothing to the download and stays sharp on every screen.
##
## From back to front: a soft sky, the sun, drifting clouds, far green hills
## and a line of trees, a river with a slowly drifting country boat, thatched
## huts with banana and coconut trees, and the paddy field in front. A doel
## flies a lazy loop and a few Arabic letters float up in soap bubbles.
##
## The picture is laid out on a 1600x900 canvas and scaled to cover the
## control (the edges may be cut a little on very wide or tall screens).
## Set `calm = true` for a quieter picture (no bubbles, a slower doel).

const Art = preload("res://scripts/story/story_art.gd")

const CANVAS := Vector2(1600.0, 900.0)
const SKY_TOP := Color("7EC8EE")
const SKY_LOW := Color("E4F6F7")
const HILL_FAR := Color("A9D7A0")
const HILL_NEAR := Color("8BC77E")
const TREE_LINE := Color("4F9A4C")
const RIVER := Color("5DB3DE")
const RIVER_LIGHT := Color("B6E2F5")
const BANK := Color("8FC965")
const FIELD := Color("B5D964")
const FIELD_DARK := Color("98C24E")
const THATCH := Color("D9A441")
const THATCH_DARK := Color("A9772A")
const MUD_WALL := Color("C99A6B")
const MUD_WALL_DARK := Color("A87A4F")
const BUBBLE_LETTERS: Array[String] = ["ا", "ب", "ت", "م", "ل", "ن", "ر"]

## A quieter picture for screens with a lot on top of it.
@export var calm: bool = false
## Draw the child's own hero waving in the field.
@export var show_hero: bool = false

var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	# Scale the 1600x900 picture to cover the whole control.
	var scale_value := maxf(size.x / CANVAS.x, size.y / CANVAS.y)
	var offset := (size - CANVAS * scale_value) * 0.5
	draw_set_transform(offset, 0.0, Vector2(scale_value, scale_value))
	var t := _t

	_draw_sky()
	Art.sun(self, Vector2(1340, 130), 62.0)
	for i in 3:
		var speed := 9.0 + 4.0 * float(i)
		var x := fposmod(220.0 + 560.0 * float(i) + t * speed, CANVAS.x + 400.0) - 200.0
		Art.cloud(self, Vector2(x, 100.0 + 55.0 * float(i % 2)), 1.1 - 0.15 * float(i))

	_draw_hills()
	_draw_tree_line()
	_draw_river(t)
	_draw_far_bank()
	_draw_huts()
	_draw_field(t)
	if show_hero:
		Art.hero(self, Vector2(300, 836), 1.25, t, false)
	_draw_doel(t)
	if not calm:
		_draw_bubbles(t)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_sky() -> void:
	var bands := 12
	for i in bands:
		var f := float(i) / float(bands)
		draw_rect(Rect2(0, 520.0 * f, CANVAS.x, 520.0 / float(bands) + 1.0), SKY_TOP.lerp(SKY_LOW, f))


func _draw_hills() -> void:
	_hill_band(400.0, 70.0, 0.0045, 1.3, HILL_FAR)
	_hill_band(440.0, 50.0, 0.0065, 0.4, HILL_NEAR)


func _hill_band(base_y: float, height: float, freq: float, phase: float, color: Color) -> void:
	var points := PackedVector2Array()
	var steps := 40
	for k in steps + 1:
		var x := CANVAS.x * float(k) / float(steps)
		var y := base_y - height * (0.5 + 0.5 * sin(x * freq + phase)) * (0.7 + 0.3 * sin(x * freq * 2.3))
		points.append(Vector2(x, y))
	points.append(Vector2(CANVAS.x, 560))
	points.append(Vector2(0, 560))
	draw_colored_polygon(points, color)


## A line of round trees on the far bank, with a palm here and there.
func _draw_tree_line() -> void:
	var x := -20.0
	var i := 0
	while x < CANVAS.x + 40.0:
		var r := 26.0 + 10.0 * sin(float(i) * 1.7)
		draw_circle(Vector2(x, 470.0 - r * 0.4), r, TREE_LINE.lerp(HILL_NEAR, 0.15 * float(i % 3)))
		x += r * 1.35
		i += 1
	for px in [180.0, 760.0, 1180.0, 1480.0]:
		_palm(Vector2(px, 480.0), 0.75, TREE_LINE.darkened(0.08))


func _draw_river(t: float) -> void:
	draw_rect(Rect2(0, 482, CANVAS.x, 78), RIVER)
	# Little light streaks that slide along the water.
	for row in 3:
		var y := 496.0 + 20.0 * float(row)
		var x := fposmod(t * (14.0 + 6.0 * float(row)) + 130.0 * float(row), 190.0) - 190.0
		while x < CANVAS.x:
			draw_line(Vector2(x, y), Vector2(x + 46.0, y), RIVER_LIGHT, 3.0)
			x += 190.0
	# The country boat drifts across and comes round again.
	var boat_x := fposmod(t * 18.0 + 560.0, CANVAS.x + 400.0) - 200.0
	Art.boat(self, Vector2(boat_x, 520.0 + 3.0 * sin(t * 1.6)), 0.55, true)


func _draw_far_bank() -> void:
	var points := PackedVector2Array()
	for k in 33:
		var x := CANVAS.x * float(k) / 32.0
		points.append(Vector2(x, 556.0 + 8.0 * sin(x * 0.011)))
	points.append(Vector2(CANVAS.x, 900))
	points.append(Vector2(0, 900))
	draw_colored_polygon(points, BANK)


## Thatched mud huts, a haystack, banana and coconut trees.
func _draw_huts() -> void:
	_palm(Vector2(560, 640), 1.25, Color("3E8E41"))
	_hut(Vector2(700, 640), 1.0)
	_haystack(Vector2(840, 636), 0.9)
	_banana(Vector2(930, 640), 1.0)
	_hut(Vector2(1080, 650), 1.25)
	_palm(Vector2(1250, 655), 1.45, Color("3E8E41"))
	Art.tree(self, Vector2(1440, 650), 1.15)
	_banana(Vector2(470, 650), 0.85)


func _hut(base: Vector2, s: float) -> void:
	var w := 150.0 * s
	var h := 78.0 * s
	draw_rect(Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, h)), MUD_WALL)
	draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.22), Vector2(w, h * 0.22)), MUD_WALL_DARK)
	draw_rect(Rect2(base + Vector2(-16, -52) * s, Vector2(32, 52) * s), Color("6B4423"))
	var roof := PackedVector2Array([
		base + Vector2(-w * 0.66, -h + 6.0 * s), base + Vector2(-w * 0.30, -h - 66.0 * s),
		base + Vector2(w * 0.30, -h - 66.0 * s), base + Vector2(w * 0.66, -h + 6.0 * s),
	])
	draw_colored_polygon(roof, THATCH)
	# Straw lines on the roof.
	for k in 7:
		var f := float(k) / 6.0
		var top := base + Vector2(lerpf(-w * 0.30, w * 0.30, f), -h - 66.0 * s)
		var low := base + Vector2(lerpf(-w * 0.62, w * 0.62, f), -h + 4.0 * s)
		draw_line(top, low, THATCH_DARK, 2.0 * s)
	draw_line(base + Vector2(-w * 0.66, -h + 6.0 * s), base + Vector2(w * 0.66, -h + 6.0 * s), THATCH_DARK, 5.0 * s)


func _haystack(base: Vector2, s: float) -> void:
	Art.ellipse(self, base + Vector2(0, -34) * s, 44.0 * s, 40.0 * s, THATCH)
	draw_line(base + Vector2(0, -74) * s, base + Vector2(0, -104) * s, Color("6B4423"), 5.0 * s)
	Art.ellipse(self, base + Vector2(0, -60) * s, 26.0 * s, 14.0 * s, THATCH_DARK)


func _palm(base: Vector2, s: float, leaf: Color) -> void:
	var top := base + Vector2(22, -150) * s
	var trunk := PackedVector2Array()
	for k in 9:
		var f := float(k) / 8.0
		trunk.append(base.lerp(top, f) + Vector2(14.0 * sin(f * PI), 0) * s)
	draw_polyline(trunk, Color("8A6A3F"), 9.0 * s)
	# Drooping fronds: a leaf shape that bends down at its tip.
	for k in 6:
		var a := -PI * 0.95 + PI * 0.9 * float(k) / 5.0
		var dir := Vector2(cos(a), 0.0)
		var tip := top + Vector2(dir.x * 78.0, 34.0 + 10.0 * absf(dir.x)) * s
		var mid := top + Vector2(dir.x * 44.0, -18.0 + 8.0 * absf(sin(a))) * s
		var points := PackedVector2Array([
			top, mid + Vector2(0, -15) * s, tip, mid + Vector2(0, 12) * s,
		])
		draw_colored_polygon(points, leaf.darkened(0.1 * float(k % 2)))
	draw_circle(top + Vector2(0, 8) * s, 7.0 * s, Color("6B4A22"))


func _banana(base: Vector2, s: float) -> void:
	var top := base + Vector2(0, -92) * s
	draw_line(base, top, Color("7DA34A"), 10.0 * s)
	var leaf := Color("5DAA3F")
	for k in 5:
		var a := -PI * 0.92 + PI * 0.84 * float(k) / 4.0
		var tip := top + Vector2(cos(a) * 80.0, sin(a) * 52.0 + 34.0) * s
		var mid := top.lerp(tip, 0.5)
		var side := Vector2(-(tip - top).y, (tip - top).x).normalized() * 16.0 * s
		var points := PackedVector2Array([top, mid + side, tip, mid - side * 0.4])
		draw_colored_polygon(points, leaf.darkened(0.1 * float(k % 2)))
		draw_line(top, tip, leaf.darkened(0.3), 2.0 * s)


## The paddy field in front, gently swaying.
func _draw_field(t: float) -> void:
	draw_rect(Rect2(0, 690, CANVAS.x, 210), FIELD)
	# Plots in two greens, like a real paddy field.
	for k in 5:
		var x0 := -80.0 + 360.0 * float(k)
		var plot := PackedVector2Array([
			Vector2(x0, 690), Vector2(x0 + 330.0, 690), Vector2(x0 + 400.0, 900), Vector2(x0 + 40.0, 900),
		])
		draw_colored_polygon(plot, FIELD if k % 2 == 0 else FIELD.darkened(0.06))
	draw_line(Vector2(0, 690), Vector2(CANVAS.x, 690), FIELD_DARK, 4.0)
	for row in 4:
		var y := 728.0 + 50.0 * float(row)
		var s := 0.75 + 0.2 * float(row)
		var sway := (2.0 + float(row)) * sin(t * 1.4 + float(row) * 0.8)
		var x := 10.0 + 18.0 * float(row % 2)
		var color := FIELD_DARK.darkened(0.06 * float(row))
		while x < CANVAS.x + 20.0:
			# A tuft of three blades.
			draw_line(Vector2(x, y), Vector2(x - 9.0 * s + sway, y - 22.0 * s), color, 3.0 * s)
			draw_line(Vector2(x, y), Vector2(x + sway * 1.2, y - 32.0 * s), color, 3.0 * s)
			draw_line(Vector2(x, y), Vector2(x + 9.0 * s + sway, y - 24.0 * s), color, 3.0 * s)
			x += 34.0 + 6.0 * float(row)
	# A raised earth path (আল) between the plots.
	draw_line(Vector2(0, 760), Vector2(CANVAS.x, 744), Color("C9A66B"), 8.0)


func _draw_doel(t: float) -> void:
	var speed := 0.18 if calm else 0.26
	var a := t * speed * TAU
	var center := Vector2(800.0 + 430.0 * cos(a), 250.0 + 70.0 * sin(a * 2.0))
	Art.doel(self, center, 0.62, "happy", t)


## Arabic letters rising slowly in soap bubbles.
func _draw_bubbles(t: float) -> void:
	for i in BUBBLE_LETTERS.size():
		var period := 15.0 + 2.0 * float(i % 3)
		var life := fposmod(t + float(i) * 2.3, period) / period
		var x := 120.0 + 225.0 * float(i) + 24.0 * sin(t * 0.9 + float(i))
		var y := 880.0 - life * 820.0
		var fade := minf(1.0, minf(life * 6.0, (1.0 - life) * 4.0))
		var r := 34.0 + 6.0 * float(i % 2)
		var c := Vector2(x, y)
		draw_circle(c, r, Color(1, 1, 1, 0.22 * fade))
		draw_arc(c, r, 0.0, TAU, 32, Color(1, 1, 1, 0.75 * fade), 2.5)
		draw_arc(c, r * 0.72, PI * 1.1, PI * 1.45, 8, Color(1, 1, 1, 0.9 * fade), 3.0)
		Art.letter_glyph(self, BUBBLE_LETTERS[i], c + Vector2(0, -4), r * 1.2, Color(0.12, 0.32, 0.16, 0.85 * fade))
