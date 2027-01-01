extends RefCounted
## KidUI - small shared helpers of every screen: the 1600x900 root that fits any phone, the one way to open
## and close a page, letter tiles (dark ink on cream), confetti, tags, Bangla digits. The green and golden
## look itself (panels, ribbons, buttons) is Kit (scripts/ui/kit/kit.gd).

const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const COL_SOFT := Color("5F604F")
const COL_LOCKED := Color("9A9A8E")
## The dark ink for Arabic letters.
const COL_INK := Color("2A1A0E")
const StarScript = preload("res://scripts/ui/kit/star_shape.gd")
const ConfettiScript = preload("res://scripts/ui/kit/confetti.gd")
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const BASE_SIZE := Vector2(1600.0, 900.0)


static func make_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return Lang.fit(label)


static func make_arabic_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text_direction = Control.TEXT_DIRECTION_RTL
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	# A joined shape is wider than a lone letter: drawn smaller, never squeezed.
	var fit := size
	if text.length() > 1 and not text.contains(" "):
		var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
		var width := font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if width > float(size) * 1.25:
			fit = int(maxf(float(size) * 0.45, float(size) * 1.25 * float(size) / width))
	label.add_theme_font_size_override("font_size", fit)
	label.add_theme_color_override("font_color", color)
	return label


static func make_button(text: String, size: int, min_size: Vector2, bg: Color = COL_BUTTON) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", size)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	apply_candy_style(button, bg)
	return button


## A small bobbing "নতুন!" tag for the corner of a button.
static func add_new_tag(parent: Control, at: Vector2, text: String = "নতুন!") -> Control:
	var tag := PanelContainer.new()
	tag.name = "NewTag"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.position = at
	tag.add_theme_stylebox_override("panel", make_style(Color("E5534B"), Color.WHITE, 3, 18, 10))
	tag.add_child(make_label(text, 20, Color.WHITE))
	parent.add_child(tag)
	tag.pivot_offset = Vector2(40, 18)
	var tween := tag.create_tween().set_loops()
	tween.tween_property(tag, "scale", Vector2(1.12, 1.12), 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(tag, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)
	return tag


## The "candy" look shared by the kids' buttons: a soft top shine, a darker
## lip under the button that flattens when it is pressed, so a tap looks and
## feels like pushing a real button (ButtonFeel adds the squish and sound).
static func apply_candy_style(button: Button, bg: Color, radius: int = 22) -> void:
	var hover := COL_BUTTON_HOVER if bg == COL_BUTTON else bg.lightened(0.12)
	button.add_theme_stylebox_override("normal", make_candy_style(bg, radius, false))
	button.add_theme_stylebox_override("hover", make_candy_style(hover, radius, false))
	button.add_theme_stylebox_override("pressed", make_candy_style(bg.darkened(0.12), radius, true))
	button.add_theme_stylebox_override("disabled", make_candy_style(COL_LOCKED, radius, false))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


static func make_candy_style(bg: Color, radius: int, pressed: bool) -> StyleBoxFlat:
	var style := make_style(bg, bg.darkened(0.38), 3, radius)
	# The lip: a thick, dark bottom edge that is nearly gone when pressed.
	style.border_width_bottom = 3 if pressed else 8
	# Keep the text in the same place on screen as the lip shrinks.
	style.content_margin_top += 5.0 if pressed else 0.0
	style.shadow_color = Color(0, 0, 0, 0.0 if pressed else 0.18)
	style.shadow_size = 0 if pressed else 6
	style.shadow_offset = Vector2(0, 3)
	style.anti_aliasing = true
	return style


static func make_style(bg: Color, border: Color, border_width: int, radius: int, margin: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = maxi(margin / 2, 4)
	style.content_margin_bottom = maxi(margin / 2, 4)
	return style


## A full-screen dimmed backdrop and a 1600x900 root that scales to fit.
## Returns the scaled root; call fit_root() again on resize.
static func make_screen(owner: Control, dim_color: Color = Color(0.05, 0.12, 0.06, 0.6)) -> Control:
	owner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	owner.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = dim_color
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owner.add_child(dim)
	var root := Control.new()
	root.size = BASE_SIZE
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owner.add_child(root)
	fit_root(owner, root)
	return root


static func fit_root(owner: Control, root: Control) -> void:
	if root == null or not owner.is_inside_tree():
		return
	var viewport_size := owner.get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	root.scale = Vector2(scale_value, scale_value)
	root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5


## The room beside (x) and above (y) the 1600x900 board, in units of the board: buttons that go out to the edges of the screen go so far, and not under a camera hole.
## The same on both sides, so that the page stays even. (TAJWEED_CUTOUT=<pixels> plays a hole on a computer.)
static func room(root: Control) -> Vector2:
	var out := root.position / maxf(root.scale.x, 0.001)
	return Vector2(maxf(0.0, out.x - cutout(root) / maxf(root.scale.x, 0.001)), out.y)


## How far a camera hole or a round corner reaches in from the left or the right, in units of the viewport.
static func cutout(node: Control) -> float:
	var window := float(DisplayServer.window_get_size().x)
	if window <= 0.0 or not node.is_inside_tree():
		return 0.0
	var hole := 0.0
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.size.x > 0.0:
			hole = maxf(safe.position.x, window - safe.end.x)
	elif OS.has_environment("TAJWEED_CUTOUT"):
		hole = float(OS.get_environment("TAJWEED_CUTOUT"))
	return clampf(hole, 0.0, window * 0.12) * node.get_viewport_rect().size.x / window


static func bn(value: int) -> String:
	return Lang.num(value)


## Grows a control in from 80% with a little bounce.
static func pop_in(control: Control, pause_safe: bool = true) -> void:
	control.pivot_offset = control.size * 0.5
	control.scale = Vector2(0.8, 0.8)
	var tween := control.create_tween()
	if pause_safe:
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(control, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# =============================================================================
# Design kit
# =============================================================================

static func make_star(star_size: float, filled: bool = true) -> Control:
	var star := Control.new()
	star.set_script(StarScript)
	star.set("filled", filled)
	star.custom_minimum_size = Vector2(star_size, star_size)
	star.size = Vector2(star_size, star_size)
	return star


static func add_confetti(parent: Node, pieces: int = 90) -> Control:
	var confetti := Control.new()
	confetti.set_script(ConfettiScript)
	confetti.set("count", pieces)
	parent.add_child(confetti)
	return confetti


## An Arabic letter as a child sees it in a primer: dark ink, big, on a
## cream tile with a coloured rim. `rim` follows the screen's colours.
static func make_letter_tile(text: String, tile_size: Vector2, font_size: int, rim: Color = COL_PANEL_LINE) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.custom_minimum_size = tile_size
	var style := make_style(Color("FFFDF4"), rim, 4, int(minf(tile_size.x, tile_size.y) * 0.2), 4)
	style.border_width_bottom = 8
	style.shadow_color = Color(0, 0, 0, 0.12)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	tile.add_theme_stylebox_override("panel", style)
	var label := make_arabic_label(text, font_size, COL_INK)
	label.name = "Letter"
	tile.add_child(label)
	return tile


static var _world_covers: int = 0

## The 3D world is not drawn while `page` covers it. Pages may lie over each other and leave in any
## order: the world comes back with the last one.
static func hide_world(page: Node) -> void:
	var window := page.get_tree().root
	_world_covers += 1
	window.disable_3d = true
	page.tree_exiting.connect(func() -> void:
		_world_covers -= 1
		window.disable_3d = _world_covers > 0, CONNECT_ONE_SHOT)


## The one way every screen opens: the dim fades in and the content grows
## in with a soft bounce. `root` is the 1600x900 root from make_screen.
static func open_screen(owner: Control, root: Control) -> void:
	owner.modulate.a = 0.0
	var fade := owner.create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(owner, "modulate:a", 1.0, 0.18)
	if root == null:
		return
	var end_scale := root.scale
	var end_pos := root.position
	root.scale = end_scale * 0.92
	root.position = end_pos + BASE_SIZE * end_scale * 0.04
	var grow := root.create_tween().set_parallel(true)
	grow.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	grow.tween_property(root, "scale", end_scale, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property(root, "position", end_pos, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Fades a screen out, then calls `done` (which usually frees it).
static func close_screen(owner: Control, done: Callable) -> void:
	owner.mouse_filter = Control.MOUSE_FILTER_STOP
	var fade := owner.create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(owner, "modulate:a", 0.0, 0.14)
	fade.tween_callback(done)


## A gentle up-and-down float, for markers and "look here" things.
static func bob(control: Control, height: float = 10.0, period: float = 1.2) -> Tween:
	var base_y := control.position.y
	var tween := control.create_tween().set_loops()
	tween.tween_property(control, "position:y", base_y - height, period * 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(control, "position:y", base_y, period * 0.5).set_trans(Tween.TRANS_SINE)
	return tween


## A slow "breathe" (scale up and back) for the one main button on a screen.
static func breathe(control: Control, amount: float = 0.04, period: float = 1.8) -> Tween:
	control.pivot_offset = control.size * 0.5
	var tween := control.create_tween().set_loops()
	tween.tween_property(control, "scale", Vector2.ONE * (1.0 + amount), period * 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(control, "scale", Vector2.ONE, period * 0.5).set_trans(Tween.TRANS_SINE)
	return tween
