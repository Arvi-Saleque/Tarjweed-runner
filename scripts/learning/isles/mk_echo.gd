extends "res://scripts/learning/isles/mk_check.gd"
## প্রতিধ্বনির রহস্য (3.11) - it is all about listening: which letter came first, which in the middle, which last, which whole one was it? With every right answer a lantern of the cave
## grows brighter. The names of the letters themselves never echo: they stay as the owner recorded them.

const CaveIsle = preload("res://scripts/learning/isles/cave_isle.gd")


func _ready() -> void:
	practice = true
	practice_line = "mk_echo"
	at = "cave_water"
	super._ready()
	assessment = false
	game_title = "প্রতিধ্বনির রহস্য"


func _build_scene() -> void:
	super._build_scene()
	place.hero.position = Vector3(-3.7, 0.05, 1.9)


func _right_one(_tile: Tile) -> void:
	var side := 1.0 if _round % 2 else -1.0
	place.add_glow(Vector3(side * 4.4, 3.5, -1.7 - 7.0 * ((_round - 1) / 2)), Vector2(5.6, 5.6), Color("FFC65A"), false, null, 0.9)
	await wait(0.3)
