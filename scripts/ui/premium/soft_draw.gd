extends RefCounted
## SoftDraw - the drawing helpers SoftUI's controls share (soft shadows,
## glossy discs, a rounded ▶).

## Soft round shadow: a few rings that fade out (cheaper than a blur).
static func soft_shadow(ci: CanvasItem, c: Vector2, r: float, alpha: float = 0.22, squash: float = 0.35) -> void:
	for k in 5:
		var f := float(k) / 4.0
		var rr := r * (1.0 + 0.10 * f)
		var pts := PackedVector2Array()
		for i in 28:
			var a := TAU * float(i) / 28.0
			pts.append(c + Vector2(cos(a) * rr, sin(a) * rr * squash))
		ci.draw_colored_polygon(pts, Color(0, 0, 0, alpha * (1.0 - f) * 0.4))


## A glossy ball: darker rim, lighter middle, a soft top highlight.
static func glossy_disc(ci: CanvasItem, c: Vector2, r: float, base: Color) -> void:
	ci.draw_circle(c, r, base.darkened(0.28), true, -1.0, true)
	ci.draw_circle(c + Vector2(0, -r * 0.04), r * 0.93, base)
	ci.draw_circle(c + Vector2(0, -r * 0.12), r * 0.78, base.lightened(0.08))
	var hl := PackedVector2Array()
	for i in 20:
		var a := PI + PI * float(i) / 19.0
		hl.append(c + Vector2(cos(a) * r * 0.66, -r * 0.18 + sin(a) * r * 0.5))
	ci.draw_colored_polygon(hl, Color(1, 1, 1, 0.22))
	ci.draw_circle(c + Vector2(-r * 0.42, -r * 0.46), r * 0.09, Color(1, 1, 1, 0.55))


static func rounded_triangle(ci: CanvasItem, c: Vector2, s: float, color: Color) -> void:
	var a := c + Vector2(-s * 0.38, -s * 0.5)
	var b := c + Vector2(-s * 0.38, s * 0.5)
	var d := c + Vector2(s * 0.52, 0)
	ci.draw_colored_polygon(PackedVector2Array([a, b, d]), color)
	for p: Vector2 in [a, b, d]:
		ci.draw_circle(p, s * 0.1, color, true, -1.0, true)
	ci.draw_line(a, b, color, s * 0.2, true)
	ci.draw_line(b, d, color, s * 0.2, true)
	ci.draw_line(d, a, color, s * 0.2, true)


