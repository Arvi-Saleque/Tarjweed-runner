extends RefCounted
## KidUI - small shared helpers for the code-built kids' screens
## (hero maker, story pages, letter album, bridge, goodbye card).

const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const COL_SOFT := Color("5F604F")
const COL_LOCKED := Color("9A9A8E")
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
	return label


static func make_arabic_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text_direction = Control.TEXT_DIRECTION_RTL
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", size)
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


static func bn(value: int) -> String:
	var text := str(value)
	var out := ""
	for ch in text:
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


## Grows a control in from 80% with a little bounce.
static func pop_in(control: Control, pause_safe: bool = true) -> void:
	control.pivot_offset = control.size * 0.5
	control.scale = Vector2(0.8, 0.8)
	var tween := control.create_tween()
	if pause_safe:
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(control, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
