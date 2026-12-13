extends Control
## LevelIntro - the card that opens a level the first time it is played.
##
## Stages 1-4: the new letters of the level, big, one after another; each
## plays its sound and glows. Stage 6 (letter forms): a few example letters,
## each in its four shapes (alone, start, middle, end, right to left as in
## Arabic), with the shape this level asks for marked in gold.
## Tapping a letter plays it again. "চলো খেলি" closes the card; the game
## waits underneath (the tree is paused) until then.

signal finished

const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_TILE := Color("FFFDF5")
const COL_GOLD := Color("E3A41E")
const COL_GLOW := Color("FFF1BF")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_SOFT := Color("5F604F")
const FORM_KEYS: Array[String] = ["isolated", "initial", "medial", "final"]
const FORM_LABELS: Array[String] = ["একা", "শুরুতে", "মাঝে", "শেষে"]
const STEP_SECONDS: float = 1.5

var intro: Dictionary = {}

var _tiles: Array[Dictionary] = []   # {"id", "style", "control"}
var _play_button: Button
var _sequence_tween: Tween
var _done: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	# Let the panel appear, then say each letter once.
	_sequence_tween = create_tween()
	_sequence_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_sequence_tween.tween_interval(0.6)
	for i in _tiles.size():
		_sequence_tween.tween_callback(_say_tile.bind(i))
		_sequence_tween.tween_interval(STEP_SECONDS)
	_sequence_tween.tween_callback(_pulse_play_button)


func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.12, 0.06, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 0)
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_DARK_GREEN, 8, 36, 28))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	vbox.add_child(_make_bangla_label(str(intro.get("title", "")), 46, COL_DARK_GREEN))
	var subtitle := _make_bangla_label(str(intro.get("subtitle", "")), 26, COL_SOFT)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(760, 0)
	vbox.add_child(subtitle)

	var items: Array = intro.get("items", [])
	if bool(intro.get("forms", false)):
		for item in items:
			vbox.add_child(_make_forms_row(item as Dictionary))
	else:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 22)
		# Arabic order: the first letter on the right.
		row.layout_direction = Control.LAYOUT_DIRECTION_RTL
		vbox.add_child(row)
		for item in items:
			row.add_child(_make_letter_tile(item as Dictionary))

	_play_button = Button.new()
	_play_button.text = "▶  চলো খেলি"
	_play_button.custom_minimum_size = Vector2(320, 96)
	_play_button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		_play_button.add_theme_font_override("font", UITheme.font_bangla)
	_play_button.add_theme_font_size_override("font_size", 40)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_play_button.add_theme_color_override(color_name, Color.WHITE)
	_play_button.add_theme_stylebox_override("normal", _make_style(COL_BUTTON, COL_DARK_GREEN, 3, 28, 12))
	_play_button.add_theme_stylebox_override("hover", _make_style(COL_BUTTON_HOVER, COL_DARK_GREEN, 3, 28, 12))
	_play_button.add_theme_stylebox_override("pressed", _make_style(COL_DARK_GREEN, COL_DARK_GREEN, 3, 28, 12))
	_play_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_play_button.pressed.connect(_close)
	var button_row := CenterContainer.new()
	button_row.add_child(_play_button)
	vbox.add_child(button_row)

	panel.pivot_offset = Vector2(410, 300)
	panel.scale = Vector2(0.8, 0.8)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## One big letter with its Bangla name (stages 1-4).
func _make_letter_tile(item: Dictionary) -> Control:
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(200, 250)
	tile.focus_mode = Control.FOCUS_NONE
	var style := _make_style(COL_TILE, Color("9B7445"), 4, 28, 8)
	for state in ["normal", "hover", "pressed", "focus"]:
		tile.add_theme_stylebox_override(state, style)
	# The letter fills the top of the tile and its name sits on a soft strip
	# at the bottom, both placed by anchors so a tall Arabic line can't push
	# the name out of the tile.
	var letter := _make_arabic_label(str(item.get("letter", "")), 112)
	letter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	letter.offset_bottom = -58
	letter.layout_direction = Control.LAYOUT_DIRECTION_LTR
	tile.add_child(letter)
	var strip := Panel.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -58
	strip.offset_left = 8
	strip.offset_right = -8
	strip.offset_bottom = -8
	strip.add_theme_stylebox_override("panel", _make_style(Color("EAF4DF"), Color(0, 0, 0, 0), 0, 20, 0))
	tile.add_child(strip)
	var name_label := _make_bangla_label(str(item.get("bangla", "")), 30, COL_DARK_GREEN)
	name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip.add_child(name_label)
	var index := _tiles.size()
	tile.pressed.connect(_on_tile_pressed.bind(index))
	_tiles.append({"id": str(item.get("id", "")), "style": style, "control": tile})
	return tile


## One example letter in its four shapes (stage 6). The shape this level
## asks for has a gold frame.
func _make_forms_row(item: Dictionary) -> Control:
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(760, 150)
	tile.focus_mode = Control.FOCUS_NONE
	var style := _make_style(COL_TILE, Color("9B7445"), 4, 24, 8)
	for state in ["normal", "hover", "pressed", "focus"]:
		tile.add_theme_stylebox_override(state, style)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Right to left, as a word is read: alone, start, middle, end.
	row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	tile.add_child(row)

	var name_label := _make_bangla_label(str(item.get("bangla", "")), 30, COL_DARK_GREEN)
	name_label.custom_minimum_size = Vector2(110, 0)
	row.add_child(name_label)

	var forms: Array = item.get("forms", [])
	var focus: String = str(item.get("focus_form", ""))
	for i in mini(forms.size(), FORM_KEYS.size()):
		var is_focus: bool = FORM_KEYS[i] == focus
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(140, 130)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_theme_stylebox_override("panel", _make_style(
				COL_GLOW if is_focus else Color(1, 1, 1, 0),
				COL_GOLD if is_focus else Color(0, 0, 0, 0), 4 if is_focus else 0, 18, 4))
		row.add_child(cell)
		var cell_box := VBoxContainer.new()
		cell_box.alignment = BoxContainer.ALIGNMENT_CENTER
		cell_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_box.add_theme_constant_override("separation", -6)
		cell.add_child(cell_box)
		cell_box.add_child(_make_arabic_label(str(forms[i]), 76))
		cell_box.add_child(_make_bangla_label(FORM_LABELS[i], 22, COL_GOLD.darkened(0.35) if is_focus else COL_SOFT))

	var index := _tiles.size()
	tile.pressed.connect(_on_tile_pressed.bind(index))
	_tiles.append({"id": str(item.get("id", "")), "style": style, "control": tile})
	return tile


func _say_tile(index: int) -> void:
	if _done or index < 0 or index >= _tiles.size():
		return
	var entry: Dictionary = _tiles[index]
	ListenManager.play_letter_sound(str(entry.get("id", "")))
	for i in _tiles.size():
		var style: StyleBoxFlat = _tiles[i]["style"]
		style.bg_color = COL_GLOW if i == index else COL_TILE
		style.border_color = COL_GOLD if i == index else Color("9B7445")
	var control: Control = entry["control"]
	control.pivot_offset = control.size * 0.5
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(control, "scale", Vector2(1.06, 1.06), 0.15)
	tween.tween_property(control, "scale", Vector2.ONE, 0.2)


func _on_tile_pressed(index: int) -> void:
	_say_tile(index)


func _pulse_play_button() -> void:
	if _done or _play_button == null:
		return
	_play_button.pivot_offset = _play_button.size * 0.5
	var tween := create_tween().set_loops(4)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_play_button, "scale", Vector2(1.08, 1.08), 0.35)
	tween.tween_property(_play_button, "scale", Vector2.ONE, 0.35)


func _close() -> void:
	if _done:
		return
	_done = true
	if _sequence_tween and _sequence_tween.is_valid():
		_sequence_tween.kill()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	finished.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_close()


# =============================================================================
# Helpers
# =============================================================================

func _make_arabic_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text_direction = Control.TEXT_DIRECTION_RTL
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", COL_DARK_GREEN)
	return label


func _make_bangla_label(text: String, size: int, color: Color) -> Label:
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


func _make_style(bg: Color, border: Color, border_width: int, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style
