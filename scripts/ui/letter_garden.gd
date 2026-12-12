extends Control
## LetterGarden - "অক্ষরের বাগান", opened from the stage map.
##
## One flower bed per Arabic letter (all 28, alphabet order, right to left).
## A letter the child has never met is a seed; each time they pick it right
## in a run the flower grows: sprout, bud, then full bloom. Tapping a bed
## plays the letter's sound and makes the flower wiggle. Built in code.

const MapIconScript = preload("res://scripts/ui/map_icon.gd")

const BASE_SIZE := Vector2(1600.0, 900.0)
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const COLUMNS: int = 7
const TILE_SIZE := Vector2(196.0, 168.0)
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BED := Color("F3E6C4")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const PETAL_COLORS: Array[Color] = [
	Color("F28DB2"), Color("FFB347"), Color("9B7FE0"), Color("FF7A7A"), Color("5DB7E8"), Color("F2C94C"),
]
## Right answers needed for each growth step: sprout, bud, full flower.
const GROWTH_STEPS: Array[int] = [1, 3, 6]

var _root: Control
var _icons: Dictionary = {}   # letter id -> MapIcon control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_layout()
	resized.connect(_layout)


func _build() -> void:
	var wash := ColorRect.new()
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.06, 0.12, 0.05, 0.72)
	add_child(wash)

	_root = Control.new()
	_root.size = BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var panel := Panel.new()
	panel.position = Vector2(60, 30)
	panel.size = Vector2(1480, 840)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := _make_bangla_label("অক্ষরের বাগান", 44, COL_DARK_GREEN)
	title.position = Vector2(500, 44)
	title.size = Vector2(600, 60)
	_root.add_child(title)

	var stats: Dictionary = ListenManager.get_letter_stats()
	var grown: int = 0
	for entry: Dictionary in ListenManager.get_all_letters():
		if _growth_for(stats, str(entry.get("id", ""))) >= 3:
			grown += 1
	var sub := _make_bangla_label("ঠিক ধরলে ফুল বড় হয়। ছুঁয়ে শোনো! পুরো ফুটেছে %s / ২৮" % _bn(grown), 24, Color("5F604F"))
	sub.position = Vector2(300, 100)
	sub.size = Vector2(1000, 40)
	_root.add_child(sub)

	var back := _make_button("ফিরে যাও", 26, Vector2(190, 64))
	back.position = Vector2(96, 54)
	back.pressed.connect(_close)
	_root.add_child(back)

	var letters: Array[Dictionary] = ListenManager.get_all_letters()
	var grid_width: float = TILE_SIZE.x * float(COLUMNS)
	var start := Vector2((BASE_SIZE.x - grid_width) * 0.5, 150)
	for i in letters.size():
		var entry: Dictionary = letters[i]
		var id: String = str(entry.get("id", ""))
		# Arabic reads right to left, so ا starts at the top right.
		var col: int = COLUMNS - 1 - (i % COLUMNS)
		var row: int = i / COLUMNS
		var tile := _make_tile(entry, _growth_for(stats, id), PETAL_COLORS[i % PETAL_COLORS.size()])
		tile.position = start + Vector2(float(col) * TILE_SIZE.x, float(row) * TILE_SIZE.y)
		_root.add_child(tile)


func _make_tile(entry: Dictionary, growth: int, petal: Color) -> Button:
	var id: String = str(entry.get("id", ""))
	var tile := Button.new()
	tile.size = TILE_SIZE - Vector2(12, 12)
	tile.focus_mode = Control.FOCUS_NONE
	var style := _make_style(COL_BED, Color(COL_PANEL_LINE, 0.5), 2, 22)
	var hover := _make_style(COL_BED.lightened(0.25), COL_PANEL_LINE, 3, 22)
	tile.add_theme_stylebox_override("normal", style)
	tile.add_theme_stylebox_override("hover", hover)
	tile.add_theme_stylebox_override("pressed", hover)
	tile.add_theme_stylebox_override("focus", style)
	tile.pressed.connect(_on_tile_pressed.bind(id))

	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", "flower")
	icon.set("growth", growth)
	icon.set("petal_color", petal)
	icon.set("draw_badge", false)
	icon.position = Vector2(-4, -8)
	icon.size = Vector2(116, 124)
	icon.pivot_offset = Vector2(58, 100)
	tile.add_child(icon)
	_icons[id] = icon

	var letter := Label.new()
	letter.text = str(entry.get("letter", ""))
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.position = Vector2(92, 6)
	letter.size = Vector2(90, 100)
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		letter.add_theme_font_override("font", UITheme.font_arabic)
	letter.add_theme_font_size_override("font_size", 64)
	letter.add_theme_color_override("font_color", COL_DARK_GREEN)
	tile.add_child(letter)

	var name_label := _make_bangla_label(str(entry.get("bangla", "")), 22, COL_DARK_GREEN)
	name_label.position = Vector2(0, 112)
	name_label.size = Vector2(tile.size.x, 40)
	tile.add_child(name_label)
	return tile


func _growth_for(stats: Dictionary, id: String) -> int:
	var entry: Variant = stats.get(id, {})
	var right: int = int((entry as Dictionary).get("right", 0)) if entry is Dictionary else 0
	var growth: int = 0
	for step in GROWTH_STEPS:
		if right >= step:
			growth += 1
	return growth


func _on_tile_pressed(id: String) -> void:
	ListenManager.play_letter(id)
	var icon: Control = _icons.get(id)
	if icon == null:
		return
	var tween := icon.create_tween()
	tween.tween_property(icon, "rotation", 0.18, 0.08)
	tween.tween_property(icon, "rotation", -0.18, 0.12)
	tween.tween_property(icon, "rotation", 0.0, 0.08)


func _layout() -> void:
	if _root == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_root.scale = Vector2(scale_value, scale_value)
	_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _make_bangla_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, font_size: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _make_style(COL_BUTTON, COL_CREAM, 3, 20))
	button.add_theme_stylebox_override("hover", _make_style(COL_BUTTON_HOVER, COL_CREAM, 3, 20))
	button.add_theme_stylebox_override("pressed", _make_style(COL_BUTTON.darkened(0.1), COL_CREAM, 3, 20))
	return button


func _make_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	return style


func _bn(value: int) -> String:
	var out := ""
	for ch in str(value):
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
