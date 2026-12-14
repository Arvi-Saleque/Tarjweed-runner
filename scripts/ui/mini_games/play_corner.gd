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
const VillageBackdropScript = preload("res://scripts/ui/village_backdrop.gd")
const GAMES: Array[Dictionary] = [
	{"name": "জোনাকি ধরো", "note": "শুনে ঠিক জোনাকিটা ধরো", "icon": "firefly", "game": 0, "color": Color("3B4BA8")},
	{"name": "নৌকা বাইচ", "note": "শুনে ঠিক ঘাটে নৌকা নাও", "icon": "boat_race", "game": 1, "color": Color("2E8FD0")},
	{"name": "প্রজাপতি ধরো", "note": "উড়ন্ত প্রজাপতির পিছে ছোটো", "icon": "butterfly", "game": 3, "color": Color("D9577A")},
	{"name": "আঙুলে আঁকো", "note": "অক্ষরের উপর আঙুলে আঁকো", "icon": "trace", "game": 2, "color": Color("E8892B")},
]
const BASE_SIZE := Vector2(1600.0, 900.0)
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const TILE_SIZE := Vector2(340.0, 480.0)
const ICON_SIZE: float = 200.0

var _root: Control
var _game: Control
var _backdrop: Control


func _ready() -> void:
	# A bright meadow behind the cards, like the home screen's village.
	_backdrop = Control.new()
	_backdrop.name = "Meadow"
	_backdrop.set_script(VillageBackdropScript)
	_backdrop.set("calm", true)
	_root = KidUI.make_screen(self, Color(0.04, 0.12, 0.05, 0.18))
	add_child(_backdrop)
	move_child(_backdrop, 0)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))

	var ribbon := KidUI.make_ribbon("খেলাঘর", 620, Color("E07A2E"), 50)
	ribbon.position = Vector2(490, 40)
	_root.add_child(ribbon)

	for i in GAMES.size():
		var holder := Control.new()
		holder.position = Vector2(90.0 + 370.0 * float(i), 250.0)
		holder.size = TILE_SIZE
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(holder)
		var tile := _make_tile(GAMES[i])
		tile.pressed.connect(_open_game.bind(i))
		holder.add_child(tile)
		# Each card floats a little, out of step with its neighbours.
		var float_tween := KidUI.bob(holder, 8.0, 2.4)
		float_tween.set_speed_scale(0.8 + 0.12 * float(i))

	var back := KidUI.make_close_button(84.0)
	back.position = Vector2(1480, 30)
	back.pressed.connect(_close)
	_root.add_child(back)
	KidUI.open_screen(self, _root)


func _make_tile(game: Dictionary) -> Button:
	var color: Color = game.get("color", COL_BUTTON)
	var tile := Button.new()
	tile.size = TILE_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	KidUI.apply_candy_style(tile, color, 44)
	KidUI.add_shine(tile, 44)
	tile.mouse_entered.connect(func(): AudioManager.play_ui_sound(AudioManager.ui_hover))

	# The game's picture in a big white ring.
	var disc := Panel.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.size = Vector2(ICON_SIZE + 24.0, ICON_SIZE + 24.0)
	disc.position = Vector2((TILE_SIZE.x - disc.size.x) * 0.5, 34)
	var ring := KidUI.make_style(Color("FFFDF4"), color.lightened(0.55), 8, int(disc.size.x * 0.5), 0)
	ring.shadow_color = Color(0, 0, 0, 0.18)
	ring.shadow_size = 6
	ring.shadow_offset = Vector2(0, 4)
	disc.add_theme_stylebox_override("panel", ring)
	tile.add_child(disc)
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", str(game.get("icon", "")))
	icon.size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.position = Vector2(12, 12)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.add_child(icon)

	var name_label := KidUI.make_label(str(game.get("name", "")), 44, Color.WHITE)
	name_label.add_theme_color_override("font_outline_color", color.darkened(0.5))
	name_label.add_theme_constant_override("outline_size", 10)
	name_label.position = Vector2(0, 300)
	name_label.size = Vector2(TILE_SIZE.x, 70)
	tile.add_child(name_label)
	# A small ▶ under the name says "tap to play" without words.
	var play := Control.new()
	play.set_script(MapIconScript)
	play.set("kind", "play")
	play.size = Vector2(64, 64)
	play.position = Vector2((TILE_SIZE.x - 64.0) * 0.5, 380)
	play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(play)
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
	_backdrop.visible = false
	add_child(_game)
	_game.connect("closed", _on_game_closed)


func _on_game_closed() -> void:
	_game = null
	_root.visible = true
	_backdrop.visible = true


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if _game != null and is_instance_valid(_game):
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
