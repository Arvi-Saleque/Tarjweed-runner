extends Control
## StarBurst - a small burst of gold stars and dots that fly out from one
## point and fade, used as a "well done" when a child picks the right letter.
## Drawn with _draw, no textures, so it costs nothing in the web build.
## Add it to a full-screen Control, call burst(position), it frees itself.

const LIFE := 0.85
const STAR_COLORS: Array[Color] = [Color("FFD54A"), Color("FFE58A"), Color("FFFFFF"), Color("8FE39E")]

var _parts: Array[Dictionary] = []
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func burst(at: Vector2, count: int = 14) -> void:
	for i in count:
		var angle := TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
		var speed := randf_range(320.0, 520.0)
		_parts.append({
			"pos": at,
			"vel": Vector2(cos(angle), sin(angle)) * speed + Vector2(0, -80),
			"size": randf_range(14.0, 26.0),
			"spin": randf_range(-4.0, 4.0),
			"color": STAR_COLORS[i % STAR_COLORS.size()],
			"star": i % 3 != 2,
		})
	_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _time >= LIFE:
		queue_free()
		return
	for part in _parts:
		part["vel"] = (part["vel"] as Vector2) * (1.0 - 2.6 * delta) + Vector2(0, 260.0 * delta)
		part["pos"] = (part["pos"] as Vector2) + (part["vel"] as Vector2) * delta
	queue_redraw()


func _draw() -> void:
	var t := _time / LIFE
	var alpha := 1.0 - t * t
	for part in _parts:
		var color: Color = part["color"]
		color.a = alpha
		var radius: float = float(part["size"]) * (1.0 - 0.4 * t)
		var center: Vector2 = part["pos"]
		if part["star"]:
			_draw_star(center, radius, float(part["spin"]) * _time, color)
		else:
			draw_circle(center, radius * 0.45, color)


func _draw_star(center: Vector2, radius: float, turn: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var r := radius if i % 2 == 0 else radius * 0.45
		var a := turn - PI * 0.5 + PI * float(i) / 5.0
		points.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(points, color)
