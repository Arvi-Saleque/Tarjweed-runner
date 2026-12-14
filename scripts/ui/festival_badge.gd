extends Control
## FestivalBadge - drawn over the map's title ribbon (480 x 76).
##
## `kind` is today's festival ("" when none): at both ends of the ribbon a
## moon and a star (Ramadan, Eids), a red-white kite (Pohela Boishakh) or a
## small flag (Bijoy Dibosh). The map writes the greeting in the ribbon.
## `lanterns` is true once the Ramadan gift was given: two lanterns hang
## under the ribbon's ends for good. `flags` is true once the Bijoy Dibosh
## gift was given: a small flag stands at each end of the ribbon for good.

const Art = preload("res://scripts/story/story_art.gd")

var kind: String = ""
var lanterns: bool = false
var flags: bool = false

var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func refresh() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if kind.is_empty() and not lanterns and not flags:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if lanterns:
		Art.lantern(self, Vector2(26, size.y - 4), 0.9, Color("F2C94C"), _time)
		Art.lantern(self, Vector2(size.x - 26, size.y - 4), 0.9, Color("E86A8A"), _time + 1.3)
	if flags or kind == "bijoy":
		Art.bd_flag(self, Vector2(6, size.y * 0.5), 0.36, _time, 140.0)
		Art.bd_flag(self, Vector2(size.x - 44, size.y * 0.5), 0.36, _time + 0.7, 140.0)
	if kind == "boishakh":
		Art.kite(self, Vector2(46, size.y * 0.42), 0.42, Art.BOISHAKH_RED, _time)
		Art.kite(self, Vector2(size.x - 46, size.y * 0.42), 0.42, Art.BOISHAKH_RED, _time + 1.0)
	elif kind in ["ramadan", "eid_fitr", "eid_adha"]:
		var glow := 0.75 + 0.25 * sin(_time * 2.0)
		var gold := Color(0.89, 0.64, 0.12, glow)
		Art.crescent(self, Vector2(44, size.y * 0.5), 18.0, gold)
		Art.crescent(self, Vector2(size.x - 44, size.y * 0.5), 18.0, gold)
		draw_circle(Vector2(70, size.y * 0.5 - 14), 3.0, gold)
		draw_circle(Vector2(size.x - 70, size.y * 0.5 - 14), 3.0, gold)
