extends "res://scripts/learning/isles/mk_make.gd"
## পাল তুলি (3.18) - the sail of one's own goes up the mast of the small boat on the bench, a piece with every murakkab made.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
var _jib: Node3D
var _up := 0.0


func _ready() -> void:
	game_title = "পাল তুলি"
	first_line = "mk_hoist"
	if at.is_empty():
		at = "bench"
	slots_at = Vector2(MID, 640.0)
	place_size = 140.0
	chips_y = 806.0
	chip_size = 134.0
	show_model = 0
	slots_room = 640.0
	chips_room = 880.0
	done_wait = 0.4
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"dial": 1, "toy": 0, "tight": 0, "mill": 0}
	super._build_scene()
	place.own["held"] = true
	var boat: Node3D = place.own["toy"]
	boat.scale = Vector3.ONE * 1.35
	_jib = place.put("sail_jib_" + SailsIsle.design(), Vector3.ZERO, 1.0, 0.0, boat)
	_hoist(0.0)


func _hoist(f: float) -> void:
	_up = f
	_jib.visible = f > 0.01
	_jib.scale.y = maxf(0.02, f)
	_jib.position.y = 0.45 * (1.0 - f)


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166))


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	create_tween().tween_method(_hoist, _up, float(_round) / rounds_total, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	place.sparkle((place.own["toy"] as Node3D).position + Vector3(0.0, 1.0, 0.2), 14)
	await wait(1.2)


func _all_done() -> void:
	joy(Vector2(MID, 420))
	await say("c18_sail", 3.0)
	await say("c18_float", 2.8)
