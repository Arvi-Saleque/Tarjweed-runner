extends Control
## StarShape - a big glossy gold star (or an empty socket when `filled` is
## off), drawn in code. pop() makes it spring in with a little spin, for the
## level-end stars.

@export var filled: bool = true:
	set(value):
		filled = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	var outer := _star(c + Vector2(0, r * 0.06), r * 0.98, 0.5)
	draw_colored_polygon(outer, Color(0, 0, 0, 0.18))
	var body := _star(c, r * 0.96, 0.5)
	if not filled:
		draw_colored_polygon(body, Color(0.33, 0.22, 0.1, 0.22))
		draw_polyline(_closed(body), Color(0.45, 0.3, 0.14, 0.45), maxf(2.0, r * 0.06), true)
		return
	draw_colored_polygon(body, Color("F2A516"))
	draw_colored_polygon(_star(c - Vector2(0, r * 0.04), r * 0.78, 0.5), Color("FFC93C"))
	draw_colored_polygon(_star(c - Vector2(r * 0.12, r * 0.16), r * 0.36, 0.5), Color("FFE58A"))
	draw_polyline(_closed(body), Color("B86E0A"), maxf(2.0, r * 0.07), true)
	draw_circle(c + Vector2(-r * 0.28, -r * 0.3), r * 0.09, Color(1, 1, 1, 0.85))


func pop(delay: float = 0.0) -> void:
	pivot_offset = size * 0.5
	scale = Vector2(0.05, 0.05)
	rotation = -0.6
	var tween := create_tween().set_parallel(true)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "scale", Vector2.ONE, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", 0.0, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _star(c: Vector2, r: float, inner_ratio: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + PI * float(i) / 5.0
		var rr := r if i % 2 == 0 else r * inner_ratio
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts


func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	out.append(pts[0])
	return out
