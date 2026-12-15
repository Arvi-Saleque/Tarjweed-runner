extends Control
## Confetti - paper bits in the flag's green and red, gold and bright
## colours that rain down over the whole screen for a few seconds, then the
## node frees itself. Drawn in code; add it to a full-screen parent.

const LIFE := 3.6
const COLORS: Array[Color] = [
	Color("1F8F4E"), Color("E23B3B"), Color("FFC93C"), Color("3E8ED0"), Color("F28DB2"), Color("FFFFFF"),
]

var count: int = 90
var _parts: Array[Dictionary] = []
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var w := maxf(get_viewport_rect().size.x, 320.0)
	var h := maxf(get_viewport_rect().size.y, 240.0)
	var unit := h / 900.0
	for i in count:
		_parts.append({
			"pos": Vector2(randf() * w, -randf() * h * 0.6 - 20.0),
			"vel": Vector2(randf_range(-60, 60), randf_range(220, 420)) * unit,
			"size": Vector2(randf_range(10, 18), randf_range(5, 9)) * unit,
			"rot": randf() * TAU,
			"spin": randf_range(-6.0, 6.0),
			"sway": randf() * TAU,
			"color": COLORS[i % COLORS.size()],
		})


func _process(delta: float) -> void:
	_time += delta
	if _time >= LIFE:
		queue_free()
		return
	for part in _parts:
		part["sway"] = float(part["sway"]) + delta * 3.0
		part["pos"] = (part["pos"] as Vector2) + (part["vel"] as Vector2) * delta + Vector2(sin(float(part["sway"])) * 50.0 * delta, 0)
		part["rot"] = float(part["rot"]) + float(part["spin"]) * delta
	queue_redraw()


func _draw() -> void:
	var fade := clampf((LIFE - _time) / 0.8, 0.0, 1.0)
	for part in _parts:
		var col: Color = part["color"]
		col.a = fade
		var s: Vector2 = part["size"]
		# A flat paper bit turning in the air: its width shrinks and grows.
		var turn := absf(cos(float(part["rot"]) * 1.3))
		draw_set_transform(part["pos"], float(part["rot"]), Vector2(1.0, maxf(0.2, turn)))
		draw_rect(Rect2(-s * 0.5, s), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
