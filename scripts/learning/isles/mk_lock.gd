extends "res://scripts/learning/isles/mk_make.gd"
## গিয়ারের তালা (3.13) - on a clean leaf the child sets the letters of a murakkab in their order. With every one the wheels on the doors turn, and the great gate opens a piece further.

const GearsIsle = preload("res://scripts/learning/isles/gears_isle.gd")
var _open_so_far := 0.0


func _ready() -> void:
	game_title = "গিয়ারের তালা"
	first_line = "mk_lock"
	clean_board = true
	if at.is_empty():
		at = "town_gate"
	slots_at = Vector2(MID, 590.0)
	place_size = 150.0
	chips_y = 798.0
	chip_size = 142.0
	show_model = 1
	slots_room = 660.0
	chips_room = 880.0
	done_wait = 0.4
	shows_place = true
	super._ready()


func _build_board() -> void:
	sheet(Rect2(470, 500, 720, 186))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 706, 920, 180))


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	var to := float(_round) / rounds_total
	create_tween().tween_method(func(f: float) -> void: GearsIsle.doors(place, f), _open_so_far, to, 1.5).set_trans(Tween.TRANS_SINE)
	_open_so_far = to
	AudioManager.play_impact()
	place.sparkle(GearsIsle.GATE + Vector3(0.0, 2.0, 0.6), 16)
	await wait(1.6)


func _all_done() -> void:
	joy(Vector2(MID, 420))
	await say("mk_lock_done", 2.8)
