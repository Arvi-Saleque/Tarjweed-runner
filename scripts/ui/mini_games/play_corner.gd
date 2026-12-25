extends Control
## PlayCorner - the খেলাঘর opened from the home screen: four short letter games to play between
## runs, on four large picture cards in the rice fields, with Doel on the ribbon. A whole card is
## the button. Closing a game comes back here; the red ✕ and the phone's Back go home.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const RiceField = preload("res://scripts/ui/rice_field.gd")
const GamePictures = preload("res://scripts/ui/mini_games/game_pictures.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const FireflyScript = preload("res://scripts/ui/mini_games/firefly_catch.gd")
const BoatRaceScript = preload("res://scripts/ui/mini_games/boat_race.gd")
const TraceScript = preload("res://scripts/ui/mini_games/letter_trace.gd")
const ButterflyScript = preload("res://scripts/ui/mini_games/butterfly_catch.gd")
const GAMES: Array[Dictionary] = [
	{"id": "firefly", "name": "জোনাকি ধরো", "script": FireflyScript},
	{"id": "boat_race", "name": "নৌকা বাইচ", "script": BoatRaceScript},
	{"id": "butterfly", "name": "প্রজাপতি ধরো", "script": ButterflyScript},
	{"id": "trace", "name": "আঙুলে আঁকো", "script": TraceScript},
]
const CARD := Vector2(360, 610)

var _root: Control
var _right: Control
var _game: Control
var _field: Control
var _doel: Control
var _going: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_field = RiceField.new()
	_field.name = "Field"
	add_child(_field)
	_root = KidUI.make_screen(self, Color(0.0, 0.10, 0.04, 0.0))
	resized.connect(_fit)
	_build()
	_fit()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon("খেলাঘর", 700.0, 66)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 110)
	(ribbon.get_node("Title") as Control).position.y -= 7.0
	_root.add_child(ribbon)
	# Doel sits on the ribbon. (On Low she is a picture.)
	_doel = Kit.Portrait.new().setup(Vector2(220, 150), false, GraphicsSettings.get_level() != "low")
	_doel.name = "Doel"
	_doel.position = Vector2(690, -20)
	_root.add_child(_doel)
	var stage := _doel.get("stage") as Control
	stage.call("add_doel", Vector3.ZERO, 1.0, -0.55)
	stage.call("look", Vector3(0.0, 0.24, 1.2), Vector3(0.0, 0.165, 0.0), 22.0)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	for i in GAMES.size():
		_root.add_child(_make_card(i))


func _make_card(i: int) -> Button:
	var card: Button = Kit.PressButton.new()
	card.name = "Game_%s" % GAMES[i]["id"]
	card.size = CARD
	card.pivot_offset = CARD * 0.5
	card.position = Vector2(44.0 + (CARD.x + 24.0) * float(i), 256)
	var face := card.get("face") as Control
	card.add_child(face)
	face.add_child(Kit.patch("panel", CARD + Vector2(36, 40), Vector2(-18, -13)))
	var frame := Rect2(27, 28, CARD.x - 54.0, 384)
	face.add_child(GamePictures.picture(str(GAMES[i]["id"]), frame.size, frame.position))
	face.add_child(Kit.rim(frame, 28.0, Color("FFF6DF"), 4.0))
	var title := Kit.label(str(GAMES[i]["name"]), 48)
	title.name = "Title"
	title.position = Vector2(8, 414)
	title.size = Vector2(CARD.x - 16.0, 70)
	face.add_child(title)
	# (Only a sign: the whole card is the button.)
	var play: Button = Kit.RoundButton.new().setup("green", 104.0, "s_play", 0.72)
	play.name = "Play"
	play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play.position = Vector2((CARD.x - 104.0) * 0.5, 488)
	play.pivot_offset = play.size * 0.5
	face.add_child(play)
	KidUI.breathe(play, 0.05, 1.7 + 0.15 * float(i))
	card.pressed.connect(_open_game.bind(i))
	# They are laid out one after the other.
	card.scale = Vector2.ONE * 0.86
	card.modulate.a = 0.0
	var come := card.create_tween().set_parallel()
	come.tween_property(card, "scale", Vector2.ONE, 0.34).set_delay(0.06 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	come.tween_property(card, "modulate:a", 1.0, 0.18).set_delay(0.06 * float(i))
	return card


## The card comes nearer, then its game opens on top of the page.
func _open_game(index: int) -> void:
	if _going or is_instance_valid(_game):
		return
	_going = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var card := _root.get_node("Game_%s" % GAMES[index]["id"]) as Control
	card.z_index = 1
	var near := card.create_tween()
	near.tween_property(card, "scale", Vector2.ONE * 1.06, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await near.finished
	card.scale = Vector2.ONE
	card.z_index = 0
	_game = Control.new()
	_game.name = "Game"
	_game.set_script(GAMES[index]["script"])
	_game.connect("closed", _on_game_closed)
	_show_page(false)
	add_child(_game)
	_going = false


## What lies under a game is not drawn, and gives its pictures' memory back.
func _show_page(on: bool) -> void:
	_root.visible = on
	_field.visible = on
	(_field.get("stage") as Control).call("put_away", not on)
	if _doel.get("live"):   # (on Low she is a small still picture: it stays)
		(_doel.get("stage") as Control).call("put_away", not on)
	if on:
		_field.call("_again")


func _on_game_closed() -> void:
	_game = null
	_show_page(true)
	KidUI.open_screen(self, _root)


func _close() -> void:
	if _going:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(_game):
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
