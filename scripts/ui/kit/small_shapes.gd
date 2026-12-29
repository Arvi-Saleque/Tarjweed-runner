class_name SmallShapes
extends RefCounted
## SmallShapes - small round points and stars drawn by the hundred (night skies, drops, sparks). A circle or a star made with draw_circle / draw_colored_polygon is a drawing of its own for the phone; the same as
## a piece of one small picture, all of them together are one. They look the same. Large ones are still drawn as shapes: a picture would be soft at its edge.

const SIZES: Array[int] = [6, 10, 18, 34, 58]        # (discs, each with a soft edge of one point; the one nearest to the size on the screen is taken)
const STAR := 58
static var _sheet: ImageTexture
static var _spots: Array[Rect2] = []


static func circle(on: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	if r > 26.0:
		on.draw_circle(at, r, color, true, -1.0, true)
		return
	if r <= 0.0 or color.a <= 0.0:
		return
	if _sheet == null:
		_make()
	var k := 0
	while k < SIZES.size() - 1 and SIZES[k] < 2.0 * r + 1.0:
		k += 1
	var half := r * (SIZES[k] * 0.5) / (SIZES[k] * 0.5 - 1.0)
	on.draw_texture_rect_region(_sheet, Rect2(at.x - half, at.y - half, half * 2.0, half * 2.0), _spots[k], color)


## Five points, one of them straight up.
static func star(on: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	if r > 26.0:
		on.draw_colored_polygon(points(at, r), color)
		return
	if _sheet == null:
		_make()
	var half := r * (STAR * 0.5) / (STAR * 0.5 - 1.0)
	on.draw_texture_rect_region(_sheet, Rect2(at.x - half, at.y - half, half * 2.0, half * 2.0), _spots[SIZES.size()], color)


static func points(at: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 10:
		out.append(at + Vector2.from_angle(-PI * 0.5 + PI * k / 5.0) * (r if k % 2 == 0 else r * 0.48))
	return out


static func _make() -> void:
	var x := 1
	for size: int in SIZES + ([STAR] as Array[int]):
		_spots.append(Rect2(x, 1, size, size))
		x += size + 2
	var image := Image.create(x, 60, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))
	for k in _spots.size():
		var mid := _spots[k].size * 0.5
		var shape := points(mid, mid.x - 1.0)
		for py in int(_spots[k].size.y):
			for px in int(_spots[k].size.x):
				var a := 0.0
				if k < SIZES.size():
					a = clampf(mid.x - 0.5 - Vector2(px + 0.5, py + 0.5).distance_to(mid), 0.0, 1.0)
				else:
					for s in 9:
						a += float(Geometry2D.is_point_in_polygon(Vector2(px + (s % 3 + 0.5) / 3.0, py + (s / 3 + 0.5) / 3.0), shape)) / 9.0
				image.set_pixel(int(_spots[k].position.x) + px, 1 + py, Color(1, 1, 1, a))
	_sheet = ImageTexture.create_from_image(image)
