extends Control
## RibbonBanner - a cloth ribbon title like a storybook's: a coloured band
## with folded tails behind both ends and the title in white with a dark
## outline. Set `text`, `color` and `font_size`; the size comes from the
## parent (set `size` or anchors). Drawn in code.

@export var text: String = "":
	set(value):
		text = value
		if _label:
			_label.text = value
@export var color: Color = Color("2E8B45"):
	set(value):
		color = value
		queue_redraw()
		if _label:
			_label.add_theme_color_override("font_outline_color", color.darkened(0.55))
@export var font_size: int = 44

var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.text = text
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.clip_text = true
	if UITheme.font_bangla:
		_label.add_theme_font_override("font", UITheme.font_bangla)
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", color.darkened(0.55))
	_label.add_theme_constant_override("outline_size", maxi(6, font_size / 6))
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	_label.add_theme_constant_override("shadow_offset_y", 3)
	add_child(_label)
	resized.connect(_layout)
	_layout()


func get_label() -> Label:
	return _label


func _layout() -> void:
	if _label == null:
		return
	var h := size.y
	_label.position = Vector2(h * 0.75, 0)
	_label.size = Vector2(maxf(10.0, size.x - h * 1.5), h * 0.8)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var band_h := h * 0.8
	var tail_w := h * 1.05
	var drop := h * 0.2
	var dark := color.darkened(0.3)
	var darker := color.darkened(0.5)
	# Tails, behind the band and a little lower, with a V cut.
	for side in [-1, 1]:
		var x0: float = 0.0 if side < 0 else w
		var xi: float = tail_w if side < 0 else w - tail_w
		var pts := PackedVector2Array([
			Vector2(x0, drop), Vector2(xi, drop), Vector2(xi, drop + band_h),
			Vector2(x0, drop + band_h), Vector2(x0 - side * h * 0.32, drop + band_h * 0.5),
		])
		draw_colored_polygon(_shift(pts, Vector2(0, 4)), Color(0, 0, 0, 0.18))
		draw_colored_polygon(pts, dark)
		# The fold where the tail goes behind the band.
		var bx: float = h * 0.6 if side < 0 else w - h * 0.6
		draw_colored_polygon(PackedVector2Array([
			Vector2(bx, band_h), Vector2(xi, band_h), Vector2(xi, drop + band_h),
		]), darker)
	# The band with a soft shadow, a light top stripe and stitched edges.
	var band := Rect2(h * 0.6, 0, w - h * 1.2, band_h)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(h * 0.12))
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 4)
	style.anti_aliasing = true
	style.draw(get_canvas_item(), band)
	draw_rect(Rect2(band.position + Vector2(8, 6), Vector2(band.size.x - 16, band_h * 0.22)), Color(1, 1, 1, 0.16))
	var stitch := Color(1, 1, 1, 0.45)
	var x := band.position.x + 14.0
	while x < band.end.x - 22.0:
		draw_line(Vector2(x, 7), Vector2(x + 9, 7), stitch, 2.0)
		draw_line(Vector2(x, band_h - 7), Vector2(x + 9, band_h - 7), stitch, 2.0)
		x += 18.0


func _shift(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + by)
	return out
