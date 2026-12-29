extends Node

const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const UISkinIds = preload("res://scripts/ui/ui_skin_ids.gd")
const UIThemeAssets = preload("res://scripts/ui/ui_theme_assets.gd")
const UIThemeTokens = preload("res://scripts/ui/ui_theme_tokens.gd")
## UITheme — Centralized UI theme and font management.
## Provides consistent fonts, colors, and styling across all UI screens.

# --- Fonts ---
var font_primary: Font
var font_narrow: Font
var font_display: Font
var font_button: Font
var font_arabic: Font   # Noto Naskh Arabic Bold
var font_bangla: Font   # Noto Sans Bengali SemiBold

# --- Colors ---
const COLOR_PRIMARY := UIThemeTokens.COLOR_PRIMARY         # Warm brown
const COLOR_PRIMARY_DARK := UIThemeTokens.COLOR_PRIMARY_DARK
const COLOR_ACCENT := UIThemeTokens.COLOR_ACCENT          # Gold
const COLOR_DANGER := UIThemeTokens.COLOR_DANGER          # Clay red
const COLOR_TEXT := UIThemeTokens.COLOR_TEXT              # Parchment white
const COLOR_TEXT_DIM := UIThemeTokens.COLOR_TEXT_DIM      # Warm dim text
const COLOR_TEXT_INK := UIThemeTokens.COLOR_TEXT_INK      # Dark readable text on light UI
const COLOR_TEXT_INK_SOFT := UIThemeTokens.COLOR_TEXT_INK_SOFT
const COLOR_PANEL_BG := UIThemeTokens.COLOR_PANEL_BG      # Dark wood panel
const COLOR_PANEL_LIGHT := UIThemeTokens.COLOR_PANEL_LIGHT
const COLOR_OVERLAY := UIThemeTokens.COLOR_OVERLAY        # Dim overlay

# --- Font Sizes ---
const FONT_TITLE: int = UIThemeTokens.FONT_TITLE
const FONT_HEADING: int = UIThemeTokens.FONT_HEADING
const FONT_BODY: int = UIThemeTokens.FONT_BODY
const FONT_SMALL: int = UIThemeTokens.FONT_SMALL
const FONT_HUD: int = UIThemeTokens.FONT_HUD

# --- Button and Panel Textures ---
var btn_primary_texture: Texture2D
var btn_secondary_texture: Texture2D
var btn_danger_texture: Texture2D
var btn_round_texture: Texture2D
var btn_round_dark_texture: Texture2D
var panel_texture: Texture2D
var panel_dark_texture: Texture2D
var banner_texture: Texture2D
var progress_green_texture: Texture2D
var progress_red_texture: Texture2D
var progress_white_texture: Texture2D
var cyber_btn_primary_texture: Texture2D
var cyber_btn_secondary_texture: Texture2D
var cyber_btn_danger_texture: Texture2D
var cyber_btn_round_texture: Texture2D
var cyber_btn_round_dark_texture: Texture2D
var cyber_panel_texture: Texture2D
var cyber_panel_dark_texture: Texture2D
var cyber_banner_texture: Texture2D
var cyber_progress_fill_texture: Texture2D
var cyber_progress_alert_texture: Texture2D
var cyber_progress_back_texture: Texture2D

# Icon textures
var icon_play: Texture2D
var icon_pause: Texture2D
var icon_home: Texture2D
var icon_gear: Texture2D
var icon_trophy: Texture2D
var icon_cross: Texture2D
var icon_check: Texture2D
var icon_audio_on: Texture2D
var icon_audio_off: Texture2D
var icon_music_on: Texture2D
var icon_music_off: Texture2D
var icon_coin: Texture2D
var icon_star: Texture2D
var icon_warning: Texture2D


func _ready() -> void:
	_load_fonts()
	_load_textures()
	# Every button squishes when tapped (scripts/ui/button_feel.gd).
	var feel := Node.new()
	feel.name = "ButtonFeel"
	feel.set_script(load("res://scripts/ui/button_feel.gd"))
	add_child(feel)


func _load_fonts() -> void:
	font_primary = _try_load_font(UIThemeAssets.FONT_PRIMARY)
	font_narrow = _try_load_font(UIThemeAssets.FONT_NARROW)
	font_display = _try_load_font(UIThemeAssets.FONT_DISPLAY)
	font_button = _try_load_font(UIThemeAssets.FONT_BUTTON)
	font_arabic = _try_load_font(UIThemeAssets.FONT_ARABIC)
	font_bangla = _make_rounded_bangla(_try_load_font(UIThemeAssets.FONT_BANGLA))
	if font_primary == null and ThemeDB.fallback_font != null:
		font_primary = ThemeDB.fallback_font
	if font_button == null:
		font_button = font_display if font_display != null else font_primary
	_add_symbol_fallbacks()


## Lets every UI font draw the little signs (★ ▶ ⚙ ✓ ...) from the bundled
## symbol subsets when the font itself has no such glyph.
func _add_symbol_fallbacks() -> void:
	var symbols: Array[Font] = []
	for path in UIThemeAssets.FONT_SYMBOLS:
		var symbol_font := _try_load_font(path)
		if symbol_font:
			symbols.append(symbol_font)
	if symbols.is_empty():
		return
	for font in [font_primary, font_narrow, font_display, font_button, font_bangla]:
		if font == null or font == ThemeDB.fallback_font:
			continue
		var fallbacks: Array[Font] = font.fallbacks.duplicate()
		for symbol_font in symbols:
			if not fallbacks.has(symbol_font):
				fallbacks.append(symbol_font)
		font.fallbacks = fallbacks


## Baloo Da 2 (rounded, easy for young readers) at semi-bold, falling back to
## Noto Sans Bengali. Returns the Noto font alone if Baloo can't be loaded.
func _make_rounded_bangla(noto: Font) -> Font:
	var rounded := _try_load_font(UIThemeAssets.FONT_BANGLA_ROUNDED)
	if rounded == null:
		return noto
	# Baloo Da 2 draws the Bangla; Noto stays behind it for any glyph it lacks.
	var wrapped := FontVariation.new()
	wrapped.base_font = rounded
	var fallbacks: Array[Font] = []
	if noto:
		fallbacks.append(noto)
	wrapped.fallbacks = fallbacks
	return wrapped


func _load_textures() -> void:
	btn_primary_texture = _try_load_tex(UIThemeAssets.BTN_PRIMARY)
	btn_secondary_texture = _try_load_tex(UIThemeAssets.BTN_SECONDARY)
	btn_danger_texture = _try_load_tex(UIThemeAssets.BTN_DANGER)
	btn_round_texture = _try_load_tex(UIThemeAssets.BTN_ROUND)
	btn_round_dark_texture = _try_load_tex(UIThemeAssets.BTN_ROUND_DARK)
	panel_texture = _try_load_tex(UIThemeAssets.PANEL)
	panel_dark_texture = _try_load_tex(UIThemeAssets.PANEL_DARK)
	banner_texture = _try_load_tex(UIThemeAssets.BANNER)
	progress_green_texture = _try_load_tex(UIThemeAssets.PROGRESS_GREEN)
	progress_red_texture = _try_load_tex(UIThemeAssets.PROGRESS_RED)
	progress_white_texture = _try_load_tex(UIThemeAssets.PROGRESS_WHITE)

	icon_play = _try_load_tex(UIThemeAssets.ICON_PLAY)
	icon_pause = _try_load_tex(UIThemeAssets.ICON_PAUSE)
	icon_home = _try_load_tex(UIThemeAssets.ICON_HOME)
	icon_gear = _try_load_tex(UIThemeAssets.ICON_GEAR)
	icon_trophy = _try_load_tex(UIThemeAssets.ICON_TROPHY)
	icon_cross = _try_load_tex(UIThemeAssets.ICON_CROSS)
	icon_check = _try_load_tex(UIThemeAssets.ICON_CHECK)
	icon_audio_on = _try_load_tex(UIThemeAssets.ICON_AUDIO_ON)
	icon_audio_off = _try_load_tex(UIThemeAssets.ICON_AUDIO_OFF)
	icon_music_on = _try_load_tex(UIThemeAssets.ICON_MUSIC_ON)
	icon_music_off = _try_load_tex(UIThemeAssets.ICON_MUSIC_OFF)
	icon_coin = _try_load_tex(UIThemeAssets.ICON_COIN)
	icon_star = _try_load_tex(UIThemeAssets.ICON_STAR)
	icon_warning = _try_load_tex(UIThemeAssets.ICON_WARNING)


func _try_load_font(path: String) -> FontFile:
	if ResourceLoader.exists(path):
		return load(path) as FontFile
	return null


func _try_load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


# --- Theme Helpers ---

func get_gameplay_skin() -> String:
	return ThemeRegistryScript.get_profile().get("ui", {}).get("skin", UISkinIds.NATURE)


func get_color(color_id: String, skin_override: String = "") -> Color:
	var colors := _get_skin_colors(_resolve_skin(skin_override))
	return colors.get(color_id, COLOR_TEXT)


func make_label(text: String, size: int = FONT_BODY, color: Color = COLOR_TEXT, skin_override: String = "") -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if size >= FONT_HEADING and font_display:
		label.add_theme_font_override("font", font_display)
	elif font_button:
		# Fredoka-SemiBold for body text — rounded, child-friendly
		label.add_theme_font_override("font", font_button)
	elif font_primary:
		label.add_theme_font_override("font", font_primary)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func make_button(text: String, icon: Texture2D = null, size: int = FONT_BODY, variant: String = "primary", skin_override: String = "") -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(280, 76)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if font_button:
		btn.add_theme_font_override("font", font_button)
	btn.add_theme_font_size_override("font_size", max(size, 24))
	if icon:
		btn.icon = icon
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = false

	_apply_button_variant(btn, variant, skin_override)
	_attach_button_motion(btn)
	return btn


func align_text_button_left(btn: Button, use_icon: bool = true) -> void:
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_constant_override("h_separation", 8)
	btn.add_theme_constant_override("icon_max_width", 18)
	if use_icon:
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = false
	else:
		btn.icon = null
	_apply_button_content_layout(btn, use_icon)


func _apply_button_content_layout(btn: Button, use_icon: bool = true) -> void:
	var button_text := btn.text.strip_edges()
	var button_icon := btn.icon if use_icon else null
	btn.text = ""
	btn.icon = null

	if btn.has_node("ContentMargin"):
		btn.get_node("ContentMargin").free()

	var margin := MarginContainer.new()
	margin.name = "ContentMargin"
	margin.anchors_preset = Control.PRESET_FULL_RECT
	margin.anchor_right = 1.0
	margin.anchor_bottom = 1.0
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	btn.add_child(margin)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 8)
	margin.add_child(row)

	if button_icon != null:
		var icon_rect := TextureRect.new()
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.texture = button_icon
		icon_rect.custom_minimum_size = Vector2(16, 16)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.modulate = btn.get_theme_color("font_color")
		row.add_child(icon_rect)

	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = button_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", btn.get_theme_font_size("font_size"))
	var btn_font := btn.get_theme_font("font")
	if btn_font != null:
		label.add_theme_font_override("font", btn_font)
	label.add_theme_color_override("font_color", btn.get_theme_color("font_color"))
	row.add_child(label)


func _apply_button_variant(btn: Button, variant: String, skin_override: String = "") -> void:
	var skin_id := _resolve_skin(skin_override)
	var colors := _get_skin_colors(skin_id)
	var source_texture: Texture2D = btn_primary_texture
	var base_modulate := Color(1, 1, 1, 1)
	var hover_modulate := Color(1.08, 1.08, 1.08, 1)
	var pressed_modulate := Color(0.92, 0.92, 0.92, 1)

	if skin_id == "cyberprank":
		match variant:
			"secondary":
				source_texture = cyber_btn_secondary_texture
				base_modulate = Color(0.44, 0.86, 1.0, 0.95)
				hover_modulate = Color(0.54, 0.94, 1.0, 1.0)
				pressed_modulate = Color(0.26, 0.62, 0.82, 0.98)
			"danger":
				source_texture = cyber_btn_danger_texture
				base_modulate = Color(0.95, 0.32, 1.0, 0.92)
				hover_modulate = Color(1.0, 0.44, 1.0, 1.0)
				pressed_modulate = Color(0.74, 0.18, 0.82, 0.98)
			_:
				source_texture = cyber_btn_primary_texture
				base_modulate = Color(0.18, 0.92, 1.0, 0.96)
				hover_modulate = Color(0.34, 0.98, 1.0, 1.0)
				pressed_modulate = Color(0.10, 0.62, 0.82, 0.98)
	else:
		var normal := StyleBoxFlat.new()
		var hover := StyleBoxFlat.new()
		var pressed := StyleBoxFlat.new()
		for style in [normal, hover, pressed]:
			style.corner_radius_top_left = 24
			style.corner_radius_top_right = 24
			style.corner_radius_bottom_left = 24
			style.corner_radius_bottom_right = 24
			style.border_width_left = 4
			style.border_width_top = 4
			style.border_width_right = 4
			style.border_width_bottom = 4
			style.content_margin_left = 26
			style.content_margin_right = 26
			style.content_margin_top = 18
			style.content_margin_bottom = 18
			style.shadow_size = 7
			style.shadow_offset = Vector2(0, 5)
			style.shadow_color = Color(0.34, 0.21, 0.07, 0.16)
		match variant:
			"secondary":
				normal.bg_color = Color("FFF4D8")
				normal.border_color = Color("8A5A35")
				hover.bg_color = Color("FFF8E6")
				hover.border_color = colors["primary"]
				pressed.bg_color = Color("F2E5C2")
				pressed.border_color = Color("8A5A35")
			"danger":
				normal.bg_color = Color("C95A5A")
				normal.border_color = colors["danger"]
				hover.bg_color = Color("D66B6B")
				hover.border_color = colors["danger"].lightened(0.06)
				pressed.bg_color = Color("B74F4F")
				pressed.border_color = colors["danger"].darkened(0.10)
			_:
				normal.bg_color = Color("6DBE57")
				normal.border_color = Color("2F6B3B")
				hover.bg_color = Color("7ACC63")
				hover.border_color = Color("2F6B3B")
				pressed.bg_color = Color("5DA64A")
				pressed.border_color = Color("2F6B3B")
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", pressed)
		var disabled := normal.duplicate() as StyleBoxFlat
		disabled.bg_color = Color(0.86, 0.84, 0.78, 1.0)
		disabled.border_color = Color(0.68, 0.62, 0.52, 1.0)
		disabled.shadow_size = 0
		btn.add_theme_stylebox_override("disabled", disabled)
		var focus := StyleBoxFlat.new()
		focus.draw_center = false
		focus.corner_radius_top_left = 28
		focus.corner_radius_top_right = 28
		focus.corner_radius_bottom_left = 28
		focus.corner_radius_bottom_right = 28
		focus.border_width_left = 4
		focus.border_width_top = 4
		focus.border_width_right = 4
		focus.border_width_bottom = 4
		focus.border_color = colors["primary"].lightened(0.18)
		btn.add_theme_stylebox_override("focus", focus)
		var button_text_color := Color.WHITE if variant == "primary" or variant == "danger" else Color("234126")
		btn.add_theme_color_override("font_color", button_text_color)
		btn.add_theme_color_override("font_hover_color", button_text_color)
		btn.add_theme_color_override("font_pressed_color", button_text_color)
		btn.add_theme_color_override("font_disabled_color", Color(0.46, 0.44, 0.36, 1.0))
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = false
		btn.add_theme_constant_override("h_separation", 8)
		btn.add_theme_color_override("icon_normal_color", button_text_color)
		btn.add_theme_color_override("icon_hover_color", button_text_color)
		btn.add_theme_color_override("icon_pressed_color", button_text_color)
		btn.add_theme_constant_override("icon_max_width", 28)
		return

	btn.add_theme_stylebox_override("normal", _make_texture_stylebox(source_texture, base_modulate, 28.0, 22.0))
	btn.add_theme_stylebox_override("hover", _make_texture_stylebox(source_texture, hover_modulate, 28.0, 22.0))
	btn.add_theme_stylebox_override("pressed", _make_texture_stylebox(source_texture, pressed_modulate, 28.0, 22.0))

	var focus := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("font_color", colors["text_ink"])
	btn.add_theme_color_override("font_hover_color", colors["text_ink"])
	btn.add_theme_color_override("font_pressed_color", colors["text_ink_soft"])


func make_panel(variant: String = "dark", skin_override: String = "") -> PanelContainer:
	var panel := PanelContainer.new()
	var skin_id := _resolve_skin(skin_override)
	var colors := _get_skin_colors(skin_id)
	if skin_id != "cyberprank":
		var style := StyleBoxFlat.new()
		style.corner_radius_top_left = 30
		style.corner_radius_top_right = 30
		style.corner_radius_bottom_left = 30
		style.corner_radius_bottom_right = 30
		style.border_width_left = 6
		style.border_width_top = 6
		style.border_width_right = 6
		style.border_width_bottom = 6
		style.shadow_size = 16
		style.shadow_offset = Vector2(0, 7)
		style.shadow_color = Color(0.28, 0.18, 0.07, 0.12)
		style.content_margin_left = 18
		style.content_margin_right = 18
		style.content_margin_top = 18
		style.content_margin_bottom = 18
		if variant == "dark":
			style.bg_color = colors["panel_bg"]
			style.border_color = Color("8A5A35")
		else:
			style.bg_color = colors["panel_light"]
			style.border_color = Color("8A5A35")
		panel.add_theme_stylebox_override("panel", style)
		return panel
	var tex := panel_dark_texture if variant == "dark" else panel_texture
	if skin_id == "cyberprank":
		tex = cyber_panel_dark_texture if variant == "dark" else cyber_panel_texture
	var tint: Color = colors["panel_bg"] if variant == "dark" else colors["panel_light"]
	var style := _make_texture_stylebox(tex, tint, 28.0, 26.0)
	if skin_id != "cyberprank" and style is StyleBoxTexture:
		var boxed := style as StyleBoxTexture
		boxed.expand_margin_left = 2.0
		boxed.expand_margin_right = 2.0
		boxed.expand_margin_top = 2.0
		boxed.expand_margin_bottom = 2.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func make_icon_button(icon: Texture2D, tooltip: String = "", variant: String = "dark", skin_override: String = "") -> Button:
	var btn := Button.new()
	btn.icon = icon
	btn.expand_icon = true
	btn.tooltip_text = tooltip
	btn.custom_minimum_size = Vector2(64, 64)
	var skin_id := _resolve_skin(skin_override)
	var colors := _get_skin_colors(skin_id)
	if skin_id != "cyberprank":
		var normal := StyleBoxFlat.new()
		var hover := StyleBoxFlat.new()
		var pressed := StyleBoxFlat.new()
		for style in [normal, hover, pressed]:
			style.corner_radius_top_left = 22
			style.corner_radius_top_right = 22
			style.corner_radius_bottom_left = 22
			style.corner_radius_bottom_right = 22
			style.border_width_left = 4
			style.border_width_top = 4
			style.border_width_right = 4
			style.border_width_bottom = 4
			style.shadow_size = 6
			style.shadow_offset = Vector2(0, 4)
			style.shadow_color = Color(0.34, 0.21, 0.07, 0.12)
		normal.bg_color = Color("FFF4D8")
		normal.border_color = Color("8A5A35")
		hover.bg_color = Color("FFF8E6")
		hover.border_color = colors["primary"]
		pressed.bg_color = Color("F2E5C2")
		pressed.border_color = Color("8A5A35")
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", pressed)
		var focus := StyleBoxEmpty.new()
		btn.add_theme_stylebox_override("focus", focus)
		btn.add_theme_color_override("icon_normal_color", Color("234126"))
		btn.add_theme_color_override("icon_hover_color", Color("234126"))
		btn.add_theme_color_override("icon_pressed_color", Color("234126"))
		_attach_button_motion(btn)
		return btn
	var tex := btn_round_dark_texture if variant == "dark" else btn_round_texture
	if skin_id == "cyberprank":
		tex = cyber_btn_round_dark_texture if variant == "dark" else cyber_btn_round_texture
	btn.add_theme_stylebox_override("normal", _make_texture_stylebox(tex, Color(1, 1, 1, 0.96), 18.0, 18.0))
	btn.add_theme_stylebox_override("hover", _make_texture_stylebox(tex, Color(1.06, 1.06, 1.06, 1), 18.0, 18.0))
	btn.add_theme_stylebox_override("pressed", _make_texture_stylebox(tex, Color(0.92, 0.92, 0.92, 1), 18.0, 18.0))

	var focus := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("icon_normal_color", colors["text_ink"])
	btn.add_theme_color_override("icon_hover_color", colors["text_ink"])
	btn.add_theme_color_override("icon_pressed_color", colors["text_ink_soft"])
	_attach_button_motion(btn)
	return btn


func make_line_edit(placeholder: String = "", text: String = "", skin_override: String = "") -> LineEdit:
	var line := LineEdit.new()
	line.placeholder_text = placeholder
	line.text = text
	line.custom_minimum_size = Vector2(320, 66)
	line.max_length = 20
	var skin_id := _resolve_skin(skin_override)
	var colors := _get_skin_colors(skin_id)
	if font_primary:
		line.add_theme_font_override("font", font_primary)
	line.add_theme_font_size_override("font_size", FONT_BODY)
	line.add_theme_color_override("font_color", colors["text_ink"])
	line.add_theme_color_override("font_placeholder_color", colors["text_dim"])
	line.add_theme_color_override("caret_color", colors["primary_dark"])
	var normal := StyleBoxFlat.new()
	normal.bg_color = colors["panel_light"]
	normal.border_color = Color(0.718, 0.522, 0.306, 1.0)
	normal.border_width_left = 3
	normal.border_width_top = 3
	normal.border_width_right = 3
	normal.border_width_bottom = 3
	normal.corner_radius_top_left = 22
	normal.corner_radius_top_right = 22
	normal.corner_radius_bottom_left = 22
	normal.corner_radius_bottom_right = 22
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 16
	normal.content_margin_bottom = 16
	line.add_theme_stylebox_override("normal", normal)
	var focus := normal.duplicate() as StyleBoxFlat
	focus.border_color = colors["primary"]
	focus.shadow_color = colors["primary"].darkened(0.15)
	focus.shadow_size = 8
	line.add_theme_stylebox_override("focus", focus)
	var read_only := normal.duplicate() as StyleBoxFlat
	read_only.bg_color = colors["panel_bg"].darkened(0.04)
	line.add_theme_stylebox_override("read_only", read_only)
	return line


func make_banner(text: String, size: int = FONT_HEADING, color: Color = COLOR_TEXT, skin_override: String = "", texture_override: String = "") -> Control:
	if _resolve_skin(skin_override) != "cyberprank":
		var banner_root := Control.new()
		banner_root.custom_minimum_size = Vector2(420, 112)
		banner_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var wood := PanelContainer.new()
		wood.anchors_preset = Control.PRESET_FULL_RECT
		wood.anchor_right = 1.0
		wood.anchor_bottom = 1.0
		var wood_style := StyleBoxFlat.new()
		wood_style.bg_color = Color(0.56, 0.35, 0.17, 0.98)
		wood_style.border_color = Color(0.72, 0.52, 0.30, 1.0)
		wood_style.border_width_left = 6
		wood_style.border_width_top = 6
		wood_style.border_width_right = 6
		wood_style.border_width_bottom = 6
		wood_style.corner_radius_top_left = 30
		wood_style.corner_radius_top_right = 30
		wood_style.corner_radius_bottom_left = 30
		wood_style.corner_radius_bottom_right = 30
		wood_style.shadow_size = 14
		wood_style.shadow_offset = Vector2(0, 6)
		wood_style.shadow_color = Color(0.30, 0.18, 0.08, 0.18)
		wood.add_theme_stylebox_override("panel", wood_style)
		banner_root.add_child(wood)

		var inner := PanelContainer.new()
		inner.anchor_left = 0.0
		inner.anchor_top = 0.0
		inner.anchor_right = 1.0
		inner.anchor_bottom = 1.0
		inner.offset_left = 18.0
		inner.offset_top = 18.0
		inner.offset_right = -18.0
		inner.offset_bottom = -18.0
		var inner_style := StyleBoxFlat.new()
		inner_style.bg_color = Color(0.98, 0.95, 0.84, 1.0)
		inner_style.border_color = Color(0.72, 0.52, 0.30, 0.82)
		inner_style.border_width_left = 3
		inner_style.border_width_top = 3
		inner_style.border_width_right = 3
		inner_style.border_width_bottom = 3
		inner_style.corner_radius_top_left = 24
		inner_style.corner_radius_top_right = 24
		inner_style.corner_radius_bottom_left = 24
		inner_style.corner_radius_bottom_right = 24
		inner.add_theme_stylebox_override("panel", inner_style)
		banner_root.add_child(inner)

		if icon_star:
			var leaf_left := TextureRect.new()
			leaf_left.texture = icon_star
			leaf_left.custom_minimum_size = Vector2(24, 24)
			leaf_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			leaf_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			leaf_left.modulate = Color("6DBE57")
			leaf_left.position = Vector2(22, 42)
			banner_root.add_child(leaf_left)

			var leaf_right := TextureRect.new()
			leaf_right.texture = icon_star
			leaf_right.custom_minimum_size = Vector2(24, 24)
			leaf_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			leaf_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			leaf_right.modulate = Color("6DBE57")
			leaf_right.position = Vector2(374, 42)
			banner_root.add_child(leaf_right)

		var label := make_label(text, size, Color("2F6B3B"), skin_override)
		label.anchors_preset = Control.PRESET_FULL_RECT
		label.anchor_right = 1.0
		label.anchor_bottom = 1.0
		label.position.y = -2.0
		banner_root.add_child(label)

		var float_tween := banner_root.create_tween()
		float_tween.set_loops()
		float_tween.tween_property(banner_root, "position:y", -3.0, 1.8).from(0.0)
		float_tween.tween_property(banner_root, "position:y", 0.0, 1.8)
		return banner_root

	var banner := Control.new()
	banner.custom_minimum_size = Vector2(320, 84)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var texture_rect := TextureRect.new()
	texture_rect.anchors_preset = Control.PRESET_FULL_RECT
	texture_rect.anchor_right = 1.0
	texture_rect.anchor_bottom = 1.0
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var banner_texture_to_use := cyber_banner_texture if _resolve_skin(skin_override) == "cyberprank" else banner_texture
	if not texture_override.is_empty() and ResourceLoader.exists(texture_override):
		banner_texture_to_use = load(texture_override) as Texture2D
	texture_rect.texture = banner_texture_to_use
	banner.add_child(texture_rect)

	var label := make_label(text, size, color, skin_override)
	label.anchors_preset = Control.PRESET_FULL_RECT
	label.anchor_right = 1.0
	label.anchor_bottom = 1.0
	label.position.y = -4.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font_display:
		label.add_theme_font_override("font", font_display)
	banner.add_child(label)
	return banner


func make_progress_stylebox(part: String = "fill", skin_override: String = "") -> StyleBox:
	var skin_id := _resolve_skin(skin_override)
	if skin_id == "cyberprank":
		match part:
			"background":
				return _make_texture_stylebox(cyber_progress_back_texture, Color(0.04, 0.10, 0.16, 0.96), 0.0, 0.0)
			"alert_fill":
				return _make_texture_stylebox(cyber_progress_alert_texture, Color(0.88, 0.24, 1.0, 0.98), 0.0, 0.0)
			_:
				return _make_texture_stylebox(cyber_progress_fill_texture, Color(0.10, 0.90, 1.0, 0.98), 0.0, 0.0)

	match part:
		"background":
			return _make_texture_stylebox(panel_dark_texture, Color(1, 1, 1, 0.9), 0.0, 0.0)
		"alert_fill":
			return _make_texture_stylebox(progress_red_texture, Color(1, 1, 1, 1.0), 0.0, 0.0)
		_:
			return _make_texture_stylebox(progress_green_texture, Color(1, 1, 1, 1.0), 0.0, 0.0)


func _make_texture_stylebox(texture: Texture2D, modulate_color: Color, horizontal_margin: float, vertical_margin: float) -> StyleBox:
	if texture == null:
		var fallback := StyleBoxFlat.new()
		fallback.bg_color = modulate_color
		fallback.corner_radius_top_left = 14
		fallback.corner_radius_top_right = 14
		fallback.corner_radius_bottom_left = 14
		fallback.corner_radius_bottom_right = 14
		fallback.content_margin_left = horizontal_margin
		fallback.content_margin_right = horizontal_margin
		fallback.content_margin_top = vertical_margin
		fallback.content_margin_bottom = vertical_margin
		return fallback

	var style := StyleBoxTexture.new()
	style.texture = texture
	style.modulate_color = modulate_color
	style.texture_margin_left = 18.0
	style.texture_margin_right = 18.0
	style.texture_margin_top = 18.0
	style.texture_margin_bottom = 18.0
	style.content_margin_left = horizontal_margin
	style.content_margin_right = horizontal_margin
	style.content_margin_top = vertical_margin
	style.content_margin_bottom = vertical_margin
	return style


func _attach_button_motion(btn: Button) -> void:
	btn.pivot_offset = btn.custom_minimum_size * 0.5
	btn.mouse_entered.connect(func():
		var tw := btn.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2(1.05, 1.05), 0.12)
	)
	btn.mouse_exited.connect(func():
		var tw := btn.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12)
	)
	btn.button_down.connect(func():
		var tw := btn.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2(0.98, 0.98), 0.06)
	)
	btn.button_up.connect(func():
		var target_scale := Vector2(1.05, 1.05) if btn.get_rect().has_point(btn.get_local_mouse_position()) else Vector2.ONE
		var tw := btn.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", target_scale, 0.08)
	)


func _resolve_skin(skin_override: String = "") -> String:
	if not skin_override.is_empty():
		return skin_override
	return get_gameplay_skin()


func _get_skin_colors(skin_id: String) -> Dictionary:
	if skin_id == UISkinIds.CYBERPRANK:
		return {
			"primary": Color(0.14, 0.86, 1.0),
			"primary_dark": Color(0.08, 0.28, 0.38),
			"accent": Color(0.95, 0.28, 1.0),
			"danger": Color(1.0, 0.32, 0.52),
			"text": Color(0.89, 0.98, 1.0),
			"text_dim": Color(0.56, 0.78, 0.90),
			"text_ink": Color(0.03, 0.10, 0.14),
			"text_ink_soft": Color(0.07, 0.16, 0.22),
			"panel_bg": Color(0.03, 0.08, 0.12, 0.94),
			"panel_light": Color(0.06, 0.14, 0.22, 0.90),
			"overlay": Color(0.01, 0.04, 0.08, 0.74),
			"panel_line": Color(0.12, 0.82, 1.0, 0.24),
		}

	return {
		"primary": COLOR_PRIMARY,
		"primary_dark": COLOR_PRIMARY_DARK,
		"accent": COLOR_ACCENT,
		"danger": COLOR_DANGER,
		"text": COLOR_TEXT,
		"text_dim": COLOR_TEXT_DIM,
		"text_ink": COLOR_TEXT_INK,
		"text_ink_soft": COLOR_TEXT_INK_SOFT,
		"panel_bg": COLOR_PANEL_BG,
		"panel_light": COLOR_PANEL_LIGHT,
		"overlay": COLOR_OVERLAY,
		"panel_line": Color(0.718, 0.522, 0.306, 0.45),
	}


# =============================================================================
# The letters that were drawn
# =============================================================================

const MOST_SIZES := 14

## A font keeps a picture of every letter in every size it was ever drawn in, for good: after a walk through all levels the Arabic one alone had 60 sizes and 300 MB. Between two games (a step of a level
## begins, Home opens) those of a font that has gathered many are thrown away; what is still on the screen is drawn anew in the same frame.
func forget_letters() -> void:
	var server := TextServerManager.get_primary_interface()
	var gone := false
	for font: Font in [font_arabic, font_bangla, preload("res://scripts/ui/kit/kit.gd").font()]:
		if font == null:
			continue
		for rid in font.get_rids():
			if server.font_get_size_cache_list(rid).size() > MOST_SIZES:
				server.font_clear_size_cache(rid)
				gone = true
	if gone:
		for font: Font in [font_arabic, font_bangla, preload("res://scripts/ui/kit/kit.gd").font()]:
			if font:
				font.emit_changed()
		get_tree().root.propagate_call("queue_redraw")
