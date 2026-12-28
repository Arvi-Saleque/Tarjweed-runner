extends "res://scripts/learning/town/shape_build.gd"
## ভাঙা পাত্র (2.8) - six pieces have broken out of the great flower pot. The pieces all have one form, a letter stands whole on each (a letter is never
## broken): only the letter tells which one is asked for. When the pot is whole again flowers grow in it.

const POT := preload("res://assets/premium/ui/play/T_TownPotbig.webp")
const SHARD := preload("res://assets/premium/ui/play/T_TownShard.webp")
const FLOWERS := preload("res://assets/premium/ui/rewards/R_flower_bush.png")
const AT := Rect2(490, 226, 620, 445)
const U := 82.7

var _bush: TextureRect
var _all: Control                      # pot, pieces and flowers together


func _ready() -> void:
	game_title = "ভাঙা পাত্র"
	rounds = 6
	answer_art = SHARD
	answer_size = Vector2(178, 148)
	letter_at = Vector2(0.5, 0.5)
	letter_room = Vector2(0.52, 0.52)
	show_at = Vector2(376, 430)
	show_size = 200.0
	first_line = "sh_mend"
	super._ready()


func _spot(i: int) -> Vector2:
	return Vector2(AT.get_center().x + (1 - i % 3) * 2.12 * U, AT.end.y - ([3.02, 1.62][i / 3] + 0.02) * U)


func _build_thing() -> void:
	_all = Control.new()
	_all.size = BASE_SIZE
	_all.pivot_offset = Vector2(AT.get_center().x, AT.end.y)
	_all.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_all)
	_bush = add_picture(FLOWERS, Rect2(530, -40, 540, 540), _all)
	_bush.pivot_offset = Vector2(270, 330)
	_bush.scale = Vector2.ZERO
	add_picture(POT, AT, _all)
	for i in 6:
		var hole := add_picture(SHARD, Rect2(_spot(i) - Vector2(86, 71), Vector2(172, 142)), _all)
		hole.self_modulate = Color(0.24, 0.12, 0.08, 0.92)


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, _spot(i), 0.965, func(tile: Tile) -> void:
		AudioManager.play_impact()
		tile.hop()
		tile.reparent(_all, false)
		joy(tile.middle()))


func _all_done() -> float:
	var up := create_tween()
	up.tween_interval(1.3)
	up.tween_callback(func() -> void:
		_doel.call("say", "sh_mend_done", "", 3.0)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	up.tween_property(_all, "scale", Vector2.ONE * 0.68, 0.7).set_trans(Tween.TRANS_SINE)
	up.tween_property(_bush, "scale", Vector2.ONE, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return 4.4
