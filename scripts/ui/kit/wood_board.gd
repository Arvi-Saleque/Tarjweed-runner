extends Control
## WoodBoard - the storybook board behind the map, the level card, the
## level-end card and the grown-ups' corner: a warm wooden frame with brass
## studs and a soft drop shadow around a parchment page with darker,
## "old paper" edges. Drawn in code (StyleBoxFlat), so it is sharp at any
## screen size and costs nothing in the web build.

@export var frame_color: Color = Color("8A5A35")
@export var page_color: Color = Color("FBEFCF")
@export var frame_width: float = 24.0
@export var radius: float = 46.0
## Faint wood grain on the frame and burnt edges on the page.
@export var detail: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var ci := get_canvas_item()

	# Frame with its drop shadow and a darker lip at the bottom.
	var frame := StyleBoxFlat.new()
	frame.bg_color = frame_color
	frame.set_corner_radius_all(int(radius))
	frame.border_color = frame_color.darkened(0.35)
	frame.set_border_width_all(4)
	frame.border_width_bottom = 12
	frame.shadow_color = Color(0, 0, 0, 0.32)
	frame.shadow_size = 18
	frame.shadow_offset = Vector2(0, 10)
	frame.anti_aliasing = true
	frame.draw(ci, rect)

	if detail:
		# Wood grain: thin light and dark streaks along the four sides.
		var grain_light := Color(1, 0.9, 0.7, 0.13)
		var grain_dark := Color(0.2, 0.1, 0.03, 0.16)
		var fw := frame_width
		for i in 3:
			var off := 5.0 + float(i) * (fw - 10.0) * 0.5
			var col := grain_light if i % 2 == 0 else grain_dark
			draw_line(Vector2(radius, off), Vector2(size.x - radius, off + 1.5), col, 2.0, true)
			draw_line(Vector2(radius, size.y - off - 8.0), Vector2(size.x - radius, size.y - off - 9.5), col, 2.0, true)
			draw_line(Vector2(off, radius), Vector2(off + 1.5, size.y - radius), col, 2.0, true)
			draw_line(Vector2(size.x - off, radius), Vector2(size.x - off - 1.5, size.y - radius), col, 2.0, true)

	# The parchment page.
	var page_rect := rect.grow(-frame_width)
	page_rect.size.y -= 6.0
	var page := StyleBoxFlat.new()
	page.bg_color = page_color
	page.set_corner_radius_all(int(maxf(8.0, radius - frame_width * 0.6)))
	page.border_color = frame_color.darkened(0.5)
	page.set_border_width_all(3)
	page.anti_aliasing = true
	page.draw(ci, page_rect)
	if detail:
		# Old-paper edges: a wide, soft, slightly darker border inside.
		var burn := StyleBoxFlat.new()
		burn.draw_center = false
		burn.border_color = Color(0.62, 0.42, 0.18, 0.16)
		burn.set_border_width_all(20)
		burn.border_blend = true
		burn.set_corner_radius_all(page.corner_radius_top_left)
		burn.draw(ci, page_rect.grow(-3.0))

	# Brass studs in the corners.
	var inset := frame_width * 0.5
	for p in [Vector2(inset, inset), Vector2(size.x - inset, inset), Vector2(inset, size.y - inset - 4.0), Vector2(size.x - inset, size.y - inset - 4.0)]:
		draw_circle(p + Vector2(0, 1.5), 7.5, Color(0, 0, 0, 0.25))
		draw_circle(p, 7.0, Color("E9B949"))
		draw_circle(p + Vector2(-2, -2), 2.6, Color("FFF1BF"))
