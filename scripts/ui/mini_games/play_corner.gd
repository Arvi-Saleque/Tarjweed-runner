extends Control
## PlayCorner - the খেলাঘর opened from the home screen: four short letter
## games to play between runs. Each tile opens its game on top; closing the
## game comes back here, and the red ✕ goes back home.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const FireflyScript = preload("res://scripts/ui/mini_games/firefly_catch.gd")
const BoatRaceScript = preload("res://scripts/ui/mini_games/boat_race.gd")
const TraceScript = preload("res://scripts/ui/mini_games/letter_trace.gd")
const ButterflyScript = preload("res://scripts/ui/mini_games/butterfly_catch.gd")
const GAMES: Array[Dictionary] = [
	{"name": "জোনাকি ধরো", "note": "শুনে ঠিক জোনাকিটা ধরো", "icon": "firefly", "game": 0},
	{"name": "নৌকা বাইচ", "note": "শুনে ঠিক ঘাটে নৌকা নাও", "icon": "boat_race", "game": 1},
	{"name": "প্রজাপতি ধরো", "note": "উড়ন্ত প্রজাপতির পিছে ছোটো", "icon": "butterfly", "game": 3},
	{"name": "আঙুলে আঁকো", "note": "অক্ষরের উপর আঙুলে আঁকো", "icon": "trace", "game": 2},
]
const BASE_SIZE := Vector2(1600.0, 900.0)
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const TILE_SIZE := Vector2(300.0, 420.0)
const ICON_SIZE: float = 200.0

var _root: Control
var _game: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.08, 0.16, 0.08, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	_root = Control.new()
	_root.size = BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var panel := Panel.new()
	panel.position = Vector2(110, 90)
	panel.size = Vector2(1380, 720)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _style(COL_CREAM, COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := _bangla_label("খেলাঘর", 54, COL_DARK_GREEN)
	title.position = Vector2(500, 112)
	title.size = Vector2(600, 80)
	_root.add_child(title)
	var subtitle := _bangla_label("একটা খেলা বেছে নাও", 30, Color("5F604F"))
	subtitle.position = Vector2(500, 186)
	subtitle.size = Vector2(600, 50)
	_root.add_child(subtitle)

	for i in GAMES.size():
		var tile := _make_tile(GAMES[i])
		tile.position = Vector2(140.0 + 340.0 * float(i), 270.0)
		tile.pressed.connect(_open_game.bind(i))
		_root.add_child(tile)

	var back := KidUI.make_close_button()
	back.position = Vector2(1490, 30)
	back.pressed.connect(_close)
	_root.add_child(back)

	_layout()
	resized.connect(_layout)


func _layout() -> void:
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_root.scale = Vector2(scale_value, scale_value)
	_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5


func _make_tile(game: Dictionary) -> Button:
	var tile := Button.new()
	tile.size = TILE_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	tile.add_theme_stylebox_override("normal", _style(Color("FFF3D1"), COL_PANEL_LINE, 4, 30))
	tile.add_theme_stylebox_override("hover", _style(Color("FFF8E3"), COL_GOLD, 6, 30))
	tile.add_theme_stylebox_override("pressed", _style(Color("FCE7B0"), COL_GOLD, 6, 30))
	tile.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", str(game.get("icon", "")))
	icon.size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.position = Vector2((TILE_SIZE.x - ICON_SIZE) * 0.5, 30)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(icon)

	var name_label := _bangla_label(str(game.get("name", "")), 38, COL_DARK_GREEN)
	name_label.position = Vector2(0, 250)
	name_label.size = Vector2(TILE_SIZE.x, 60)
	tile.add_child(name_label)
	var note := _bangla_label(str(game.get("note", "")), 24, Color("5F604F"))
	note.position = Vector2(10, 312)
	note.size = Vector2(TILE_SIZE.x - 20, 70)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tile.add_child(note)
	return tile


func _open_game(index: int) -> void:
	if _game != null and is_instance_valid(_game):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var scripts: Array[Script] = [FireflyScript, BoatRaceScript, TraceScript, ButterflyScript]
	var script: Script = scripts[int(GAMES[index].get("game", 0))]
	_game = Control.new()
	_game.set_script(script)
	_root.visible = false
	add_child(_game)
	_game.connect("closed", _on_game_closed)


func _on_game_closed() -> void:
	_game = null
	_root.visible = true


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _game != null and is_instance_valid(_game):
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _bangla_label(text: String, size_value: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", size_value)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, size_value: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", size_value)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(color_name, Color.WHITE)
	button.add_theme_stylebox_override("normal", _style(COL_BUTTON, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("hover", _style(COL_BUTTON_HOVER, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("pressed", _style(COL_DARK_GREEN, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button


func _style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	return style
