extends Control
## ModeIcon - a small flat drawing for each way to travel (home screen mode
## chips, the garage tabs): a running child, a car, a bicycle, a boat on
## water, and a garage. Drawn with simple shapes so it stays sharp at any
## size and needs no image files.

@export var kind: String = "car":
	set(value):
		kind = value
		queue_redraw()
@export var tint: Color = Color.WHITE:
	set(value):
		tint = value
		queue_redraw()

const INK := Color("2A1A0E")
const TIRE := Color("2B2B2E")
const RIM := Color("EDE7D6")
const WATER := Color("5FB4D9")
const SKIN := Color("E9B48A")


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var o := (size - Vector2(s, s)) * 0.5
	match kind:
		"runner":
			_runner(o, s)
		"car":
			_car(o, s)
		"bike":
			_bike(o, s)
		"boat":
			_boat(o, s)
		"plane":
			_plane(o, s)
		"garage":
			_garage(o, s)


func _p(o: Vector2, s: float, x: float, y: float) -> Vector2:
	return o + Vector2(x * s, y * s)


func _runner(o: Vector2, s: float) -> void:
	var body := Color("2D7A3D")
	var w := s * 0.075
	# Head, cap.
	draw_circle(_p(o, s, 0.56, 0.18), s * 0.095, SKIN)
	draw_circle(_p(o, s, 0.56, 0.14), s * 0.085, Color.WHITE)
	draw_rect(Rect2(_p(o, s, 0.47, 0.14), Vector2(s * 0.18, s * 0.04)), SKIN)
	# Body leaning forward.
	draw_line(_p(o, s, 0.54, 0.30), _p(o, s, 0.46, 0.56), body, w * 1.6, true)
	# Arms.
	draw_line(_p(o, s, 0.52, 0.34), _p(o, s, 0.70, 0.44), SKIN, w, true)
	draw_line(_p(o, s, 0.52, 0.34), _p(o, s, 0.34, 0.40), SKIN, w, true)
	# Legs mid-stride.
	draw_line(_p(o, s, 0.46, 0.56), _p(o, s, 0.64, 0.70), Color.WHITE, w * 1.1, true)
	draw_line(_p(o, s, 0.64, 0.70), _p(o, s, 0.62, 0.86), SKIN, w, true)
	draw_line(_p(o, s, 0.46, 0.56), _p(o, s, 0.34, 0.72), Color.WHITE, w * 1.1, true)
	draw_line(_p(o, s, 0.34, 0.72), _p(o, s, 0.20, 0.76), SKIN, w, true)
	# Motion lines.
	for i in 3:
		var y := 0.34 + i * 0.12
		draw_line(_p(o, s, 0.06, y), _p(o, s, 0.20, y), Color(1, 1, 1, 0.75), s * 0.025, true)


func _car(o: Vector2, s: float) -> void:
	var body := tint if tint != Color.WHITE else Color("D94B3D")
	var outline := body.darkened(0.45)
	var shape := PackedVector2Array([
		_p(o, s, 0.08, 0.66), _p(o, s, 0.10, 0.50), _p(o, s, 0.30, 0.46),
		_p(o, s, 0.38, 0.30), _p(o, s, 0.66, 0.30), _p(o, s, 0.76, 0.46),
		_p(o, s, 0.90, 0.50), _p(o, s, 0.92, 0.66),
	])
	draw_colored_polygon(shape, body)
	shape.append(shape[0])
	draw_polyline(shape, outline, s * 0.025, true)
	# Windows.
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.33, 0.46), _p(o, s, 0.40, 0.34), _p(o, s, 0.51, 0.34), _p(o, s, 0.51, 0.46)]), Color("BFE3F5"))
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.55, 0.46), _p(o, s, 0.55, 0.34), _p(o, s, 0.64, 0.34), _p(o, s, 0.71, 0.46)]), Color("BFE3F5"))
	# Light.
	draw_circle(_p(o, s, 0.88, 0.56), s * 0.03, Color("FFE9A8"))
	for x in [0.27, 0.73]:
		draw_circle(_p(o, s, x, 0.68), s * 0.12, TIRE)
		draw_circle(_p(o, s, x, 0.68), s * 0.055, RIM)


func _bike(o: Vector2, s: float) -> void:
	var frame := tint if tint != Color.WHITE else Color("2E86AB")
	var w := s * 0.045
	for x in [0.24, 0.76]:
		draw_arc(_p(o, s, x, 0.64), s * 0.17, 0, TAU, 28, TIRE, s * 0.05, true)
		draw_circle(_p(o, s, x, 0.64), s * 0.03, RIM)
	var back := _p(o, s, 0.24, 0.64)
	var front := _p(o, s, 0.76, 0.64)
	var crank := _p(o, s, 0.47, 0.64)
	var seat := _p(o, s, 0.40, 0.36)
	var head := _p(o, s, 0.68, 0.34)
	draw_line(back, crank, frame, w, true)
	draw_line(back, seat, frame, w, true)
	draw_line(seat, crank, frame, w, true)
	draw_line(seat, head, frame, w, true)
	draw_line(crank, head, frame, w, true)
	draw_line(head, front, frame, w, true)
	draw_line(_p(o, s, 0.34, 0.33), _p(o, s, 0.46, 0.33), INK, w * 1.3, true)
	draw_line(head, _p(o, s, 0.62, 0.24), INK, w * 0.8, true)
	draw_line(_p(o, s, 0.58, 0.24), _p(o, s, 0.70, 0.24), INK, w, true)
	draw_circle(crank, s * 0.05, INK)


func _boat(o: Vector2, s: float) -> void:
	var hull := tint if tint != Color.WHITE else Color("D94B3D")
	# Sail.
	draw_line(_p(o, s, 0.50, 0.62), _p(o, s, 0.50, 0.10), Color("6B4428"), s * 0.03, true)
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.52, 0.12), _p(o, s, 0.80, 0.52), _p(o, s, 0.52, 0.54)]), Color("FFF6E0"))
	draw_line(_p(o, s, 0.56, 0.36), _p(o, s, 0.72, 0.44), Color("E3A41E"), s * 0.03, true)
	# Hull with raised ends, like a nouka.
	var shape := PackedVector2Array([
		_p(o, s, 0.04, 0.50), _p(o, s, 0.18, 0.62), _p(o, s, 0.82, 0.62),
		_p(o, s, 0.96, 0.50), _p(o, s, 0.86, 0.76), _p(o, s, 0.14, 0.76),
	])
	draw_colored_polygon(shape, hull)
	draw_line(_p(o, s, 0.16, 0.66), _p(o, s, 0.84, 0.66), Color("F2B632"), s * 0.03, true)
	draw_circle(_p(o, s, 0.12, 0.62), s * 0.022, Color.WHITE)
	# Water.
	var wave := PackedVector2Array()
	for i in 13:
		var x := 0.02 + i * 0.08
		wave.append(_p(o, s, x, 0.84 + (0.03 if i % 2 == 0 else -0.01)))
	draw_polyline(wave, WATER, s * 0.05, true)


func _plane(o: Vector2, s: float) -> void:
	var body := tint if tint != Color.WHITE else Color("3D7BD9")
	var wing := body.darkened(0.25)
	# Cloud below.
	for c: Vector3 in [Vector3(0.22, 0.80, 0.10), Vector3(0.34, 0.76, 0.13), Vector3(0.48, 0.80, 0.10)]:
		draw_circle(_p(o, s, c.x, c.y), s * c.z, Color(1, 1, 1, 0.85))
	# Back wing, body, tail, front wing.
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.50, 0.44), _p(o, s, 0.64, 0.44), _p(o, s, 0.42, 0.20), _p(o, s, 0.36, 0.20)]), wing)
	var shape := PackedVector2Array([
		_p(o, s, 0.10, 0.50), _p(o, s, 0.20, 0.42), _p(o, s, 0.80, 0.42),
		_p(o, s, 0.92, 0.48), _p(o, s, 0.86, 0.56), _p(o, s, 0.20, 0.56),
	])
	draw_colored_polygon(shape, body)
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.12, 0.48), _p(o, s, 0.08, 0.26), _p(o, s, 0.16, 0.26), _p(o, s, 0.26, 0.44)]), wing)
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.46, 0.52), _p(o, s, 0.62, 0.52), _p(o, s, 0.40, 0.80), _p(o, s, 0.33, 0.80)]), body.lightened(0.12))
	# Windows and nose.
	for i in 5:
		draw_circle(_p(o, s, 0.34 + i * 0.08, 0.47), s * 0.018, Color("BFE3F5"))
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.80, 0.43), _p(o, s, 0.88, 0.47), _p(o, s, 0.80, 0.49)]), Color("1B2B3F"))
	# Speed lines.
	for i in 2:
		var y := 0.62 + i * 0.07
		draw_line(_p(o, s, 0.62, y), _p(o, s, 0.82, y), Color(1, 1, 1, 0.75), s * 0.022, true)


func _garage(o: Vector2, s: float) -> void:
	var wall := Color("F6E7C8")
	var roof := Color("C45A3A")
	draw_colored_polygon(PackedVector2Array([
		_p(o, s, 0.06, 0.42), _p(o, s, 0.50, 0.10), _p(o, s, 0.94, 0.42)]), roof)
	draw_rect(Rect2(_p(o, s, 0.14, 0.40), Vector2(s * 0.72, s * 0.48)), wall)
	draw_rect(Rect2(_p(o, s, 0.26, 0.52), Vector2(s * 0.48, s * 0.36)), Color("6B7C8A"))
	for i in 4:
		var y := 0.58 + i * 0.075
		draw_line(_p(o, s, 0.26, y), _p(o, s, 0.74, y), Color("8FA0AE"), s * 0.02)
	# A star above the door: the garage opens with stars.
	var c := _p(o, s, 0.50, 0.30)
	var pts := PackedVector2Array()
	for i in 10:
		var r := s * (0.075 if i % 2 == 0 else 0.032)
		var a := -PI * 0.5 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, Color("FFD54A"))
