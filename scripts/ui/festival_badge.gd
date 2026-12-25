extends Control
## FestivalBadge - the feast days on the home screen: small things on strings from the top edge, swinging
## a little. `kind` is today's festival ("" when none): moons (Ramadan, Eids), red kites (Pohela Boishakh)
## or flags (Bijoy Dibosh). `lanterns` is true once the Ramadan gift was given and `flags` once the Bijoy
## Dibosh gift was: these hang there for good.

const Tracker = preload("res://scripts/learning/mission_tracker.gd")

## Between the signs of the village, two for every thing.
const PLACES: Array = [[30.0, 450.0], [-42.0, 522.0], [306.0, 378.0]]

var kind: String = ""
var lanterns: bool = false
var flags: bool = false
var _hung: Array[Control] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func refresh() -> void:
	for old in _hung:
		old.queue_free()
	_hung.clear()
	var things: Array[String] = []
	match kind:
		"ramadan", "eid_fitr", "eid_adha":
			things.append("crescent")
		"boishakh":
			things.append("kite")
	if flags or kind == "bijoy":
		things.append("flag")
	if lanterns:
		things.append("lantern")
	for i in things.size():
		for k in 2:
			_hang(things[i], Vector2(PLACES[i][k], 36.0 + (20.0 if i % 2 else 0.0)), -1.0 if k == 0 else 1.0)


func _hang(thing: String, at: Vector2, side: float) -> void:
	var one := Control.new()
	one.mouse_filter = Control.MOUSE_FILTER_IGNORE
	one.position = Vector2(at.x, -position.y - 2.0)
	var string := ColorRect.new()
	string.mouse_filter = Control.MOUSE_FILTER_IGNORE
	string.color = Color("9A6B3A")
	string.position = Vector2(-1.5, -60)
	string.size = Vector2(3, at.y + 66.0)
	one.add_child(string)
	var picture := Tracker.piece(thing, 76.0)
	picture.position = Vector2(-38.0, at.y)
	one.add_child(picture)
	add_child(one)
	_hung.append(one)
	var sway := one.create_tween().set_loops()
	sway.tween_property(one, "rotation", 0.05 * side, 1.7).set_trans(Tween.TRANS_SINE)
	sway.tween_property(one, "rotation", -0.05 * side, 1.7).set_trans(Tween.TRANS_SINE)
