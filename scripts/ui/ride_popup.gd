extends "res://scripts/ui/kit/popup.gd"
## RidePopup - "কীভাবে যাবে?": running, car, bicycle, boat or plane, each a
## picture of the child's own ride in its own colours, and the garage. The
## chosen one is mint with a green tick. A tap picks it and the page closes.

signal picked(mode: String)
signal garage_wanted

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const CARD := Vector2(392, 326)
const CELL := Vector2(420, 350)

var _cards: Dictionary = {}
var _waiting: Array[String] = []


func _init() -> void:
	box = Vector2(1330, 782)
	title = "কীভাবে যাবে?"
	name = "RidePopup"


func _fill() -> void:
	var keys: Array[String] = AdventureMode.MODES.duplicate()
	keys.append("garage")
	for i in keys.size():
		var key := keys[i]
		var card: Button = Kit.CardButton.new().setup(CARD, key == AdventureMode.get_mode())
		card.name = "Ride_%s" % key
		card.position = Vector2(49.0 + CELL.x * float(i % 3), 66.0 + CELL.y * float(i / 3))
		var face := card.get("face") as Control
		var word := Kit.label(ride_name(key), 50)
		word.position = Vector2(0, 238)
		word.size = Vector2(CARD.x, 74)
		face.add_child(word)
		if key == "garage":
			face.add_child(Kit.pic("i_garage", Vector2(300, 228), Vector2(46, 16)))
			card.pressed.connect(_garage)
		else:
			_waiting.append(key)
			card.pressed.connect(_pick.bind(key))
		panel.add_child(card)
		_cards[key] = card


## The child's own bicycle may be a rickshaw: then it says so.
static func ride_name(key: String) -> String:
	if key == "garage":
		return "গ্যারেজ"
	if key == AdventureMode.BIKE:
		return str(VehicleCatalog.get_info(key, VehicleCatalog.get_selected(key)).get("name", "সাইকেল"))
	return AdventureMode.get_mode_name(key)


## One 3D picture a frame, so the page opens without a stop.
func _process(_delta: float) -> void:
	if _waiting.is_empty():
		set_process(false)
		return
	var key: String = _waiting.pop_front()
	var view: Control = Kit.Portrait.new().setup(Vector2(330, 236), false)
	view.position = Vector2(31, 8)
	view.modulate.a = 0.0
	var face := (_cards[key] as Button).get("face") as Control
	face.add_child(view)
	view.call("ride", key)
	face.move_child(view, 1)
	view.create_tween().tween_property(view, "modulate:a", 1.0, 0.2)


func _pick(key: String) -> void:
	if _closing:
		return
	for other: String in _cards:
		if other != "garage":
			_cards[other].call("set_on", other == key)
	picked.emit(key)
	# A moment to see the tick, then back to the village.
	_closing = true
	create_tween().tween_callback(func() -> void:
		_closing = false
		close()).set_delay(0.45)


func _garage() -> void:
	if _closing:
		return
	_closing = true
	garage_wanted.emit()
	closed.emit()
	queue_free()
