extends "res://scripts/learning/isles/mk_make.gd"
## মেঘের স্মৃতি (3.29) - a long murakkab is made of its letters, and the red cable car goes on over the clouds.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")


func _ready() -> void:
	game_title = "কেবল কার"
	first_line = "mk_haul"
	at = "cloud_station"
	show_model = 9
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"path": 1, "lift": 1, "car": 0, "compass": 1, "hour": 1.0}
	super._build_scene()


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var from := float(_round - 1) / rounds_total
	var to := float(_round) / rounds_total
	create_tween().tween_method(func(k: float) -> void: CloudIsle.car(place, k), from, to, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	stage.call("look", Vector3(0.6, 13.6, 4.6), Vector3(4.6, 12.6, -8.4), 52.0)
	for one in board.get_children():
		if one is TextureRect:
			(one as TextureRect).visible = false
	await wait(3.2)
	if is_inside_tree() and _round < rounds_total:
		stage.call("look", eye[0], eye[1], eye[2])
		for one in board.get_children():
			if one is TextureRect:
				(one as TextureRect).visible = true
