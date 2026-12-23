extends RefCounted
## SoftDraw - the drawing helpers SoftUI's controls share (soft shadows,
## glossy discs, a rounded play sign).
##
## A round button is made of 10 to 25 circles and shapes. Drawn one by one
## each costs a draw call; a Paint collects them and draws them all at once,
## in the same order, with the same soft edges.


class Paint:
	const N := 48
	static var _ring := PackedVector2Array()
	static var _disc_index: Dictionary = {}   # first vertex -> indices

	var _points := PackedVector2Array()
	var _colors := PackedColorArray()
	var _index := PackedInt32Array()

	## A filled circle with a one-pixel soft edge (an ellipse with `squash`).
	func disc(c: Vector2, r: float, color: Color, squash: float = 1.0) -> void:
		if _ring.is_empty():
			for i in N:
				_ring.append(Vector2.from_angle(TAU * float(i) / float(N)))
		var base := _points.size()
		_points.append(c)
		_points.append_array(Transform2D(Vector2(r - 0.5, 0), Vector2(0, (r - 0.5) * squash), c) * _ring)
		_points.append_array(Transform2D(Vector2(r + 0.5, 0), Vector2(0, (r + 0.5) * squash), c) * _ring)
		var solid := PackedColorArray()
		solid.resize(N + 1)
		solid.fill(color)
		_colors.append_array(solid)
		var clear := PackedColorArray()
		clear.resize(N)
		clear.fill(Color(color, 0.0))
		_colors.append_array(clear)
		if not _disc_index.has(base):
			var index := PackedInt32Array()
			for i in N:
				var a := base + 1 + i
				var b := base + 1 + (i + 1) % N
				index.append_array(PackedInt32Array([base, a, b, a, a + N, b + N, a, b + N, b]))
			_disc_index[base] = index
		_index.append_array(_disc_index[base])

	## A filled shape without dents (its points in order).
	func shape(points: PackedVector2Array, color: Color) -> void:
		var base := _points.size()
		_points.append_array(points)
		var solid := PackedColorArray()
		solid.resize(points.size())
		solid.fill(color)
		_colors.append_array(solid)
		for i in range(1, points.size() - 1):
			_index.append_array(PackedInt32Array([base, base + i, base + i + 1]))

	## A thick line with round ends left open.
	func bar(a: Vector2, b: Vector2, width: float, color: Color) -> void:
		var side := (b - a).orthogonal().normalized() * width * 0.5
		shape(PackedVector2Array([a - side, b - side, b + side, a + side]), color)

	## Soft round shadow: a few rings that fade out (cheaper than a blur).
	func soft_shadow(c: Vector2, r: float, alpha: float = 0.22, squash: float = 0.35) -> void:
		for k in 4:
			var f := float(k) / 4.0
			disc(c, r * (1.0 + 0.10 * f), Color(0, 0, 0, alpha * (1.0 - f) * 0.4), squash)

	## A glossy ball: darker rim, lighter middle, a soft top highlight.
	func glossy_disc(c: Vector2, r: float, base: Color) -> void:
		disc(c, r, base.darkened(0.28))
		disc(c + Vector2(0, -r * 0.04), r * 0.93, base)
		disc(c + Vector2(0, -r * 0.12), r * 0.78, base.lightened(0.08))
		shape(half_moon(c + Vector2(0, -r * 0.18), Vector2(r * 0.66, r * 0.5)), Color(1, 1, 1, 0.22))
		disc(c + Vector2(-r * 0.42, -r * 0.46), r * 0.09, Color(1, 1, 1, 0.55))

	func rounded_triangle(c: Vector2, s: float, color: Color) -> void:
		var a := c + Vector2(-s * 0.38, -s * 0.5)
		var b := c + Vector2(-s * 0.38, s * 0.5)
		var d := c + Vector2(s * 0.52, 0)
		shape(PackedVector2Array([a, b, d]), color)
		for p: Vector2 in [a, b, d]:
			disc(p, s * 0.1, color)
		bar(a, b, s * 0.2, color)
		bar(b, d, s * 0.2, color)
		bar(d, a, s * 0.2, color)

	static func half_moon(c: Vector2, r: Vector2) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 24:
			var a := PI + PI * float(i) / 23.0
			out.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		return out

	## Draws everything collected so far on `ci` (inside its _draw).
	func put(ci: CanvasItem) -> void:
		if not _index.is_empty():
			RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _index, _points, _colors)
		_points.clear()
		_colors.clear()
		_index.clear()


# One shape on its own, for controls that draw only that.

static func soft_shadow(ci: CanvasItem, c: Vector2, r: float, alpha: float = 0.22, squash: float = 0.35) -> void:
	var ink := Paint.new()
	ink.soft_shadow(c, r, alpha, squash)
	ink.put(ci)


static func glossy_disc(ci: CanvasItem, c: Vector2, r: float, base: Color) -> void:
	var ink := Paint.new()
	ink.glossy_disc(c, r, base)
	ink.put(ci)


static func rounded_triangle(ci: CanvasItem, c: Vector2, s: float, color: Color) -> void:
	var ink := Paint.new()
	ink.rounded_triangle(c, s, color)
	ink.put(ci)
