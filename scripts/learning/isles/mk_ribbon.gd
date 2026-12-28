extends "res://scripts/learning/isles/mk_make.gd"
## চারটি রঙিন ফিতা (3.17) - for every murakkab made a coloured ribbon comes loose and flies in the wind, on the way from the dock to the sail maker's shop; the brass dial wakes up bit by bit.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")


func _ready() -> void:
	game_title = "চারটি রঙিন ফিতা"
	first_line = "mk_ribbon"
	if at.is_empty():
		at = "dock"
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
	TownArea.next_state = {"dial": 0, "toy": 0, "tight": 0, "mill": 0}
	super._build_scene()


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166))


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	SailsIsle.ribbon(place, _round - 1)
	var flag: Node3D = place.own["ribbons"][-1]
	var full := flag.scale
	flag.scale = full * 0.05
	flag.create_tween().tween_property(flag, "scale", full, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	place.sparkle(flag.position, 14)
	var arrow: Node3D = place.own["arrow"]
	arrow.create_tween().tween_property(arrow, "rotation:z", arrow.rotation.z + 0.4, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await wait(1.1)


func _all_done() -> void:
	joy(Vector2(MID, 420))
	await say("mk_ribbon_done", 2.6)
