extends "res://scripts/learning/isles/mk_check.gd"
## কাঠের গুদাম (3.3) - the boards are sorted: which letters are in it, which is the first, which one the last, which of three alike is the right one. It is practice: one
## may try again, and Doel helps. For every right answer a board lies on the pile.

var _pile: Array[TextureRect] = []


func _ready() -> void:
	eye = [Vector3(3.0, 4.9, 16.4), Vector3(5.7, 0.5, 4.8), 42.0]
	hero_at = Vector3(1.6, 0.0, 5.2)
	doel_at = Vector3(9.4, 0.3, 5.2)
	super._ready()
	assessment = false
	practice = true
	game_title = "কাঠের গুদাম"


func _build_board() -> void:
	super._build_board()


func _right_one(tile: Tile) -> void:
	var one := add_picture(PLANK, Rect2(tile.middle() - Vector2(75, 38), Vector2(150, 76)))
	_pile.append(one)
	var k := _pile.size() - 1
	create_tween().tween_property(one, "position", Vector2(1352.0 + 8.0 * (k % 2), 800.0 - 46.0 * k), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
