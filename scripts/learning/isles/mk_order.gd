extends "res://scripts/learning/isles/mk_make.gd"
## ঝরনার স্মৃতি (3.29) - the letters of a murakkab are put in their order again, and the water of the valley goes on a piece: gate, flume, wheel.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")


func _ready() -> void:
	game_title = "পানির চাকা"
	first_line = "mk_order"
	at = "mill"
	show_model = 9
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"bed": 1, "wheel": 1, "spokes": 1, "water": 0, "stones": 1}
	super._build_scene()


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var f := 2.4 * _round / rounds_total
	create_tween().tween_method(func(k: float) -> void: FallsIsle.water(place, k), float(place.own["water"]), f, 1.6)
	place.sparkle(FallsIsle.HUB + Vector3(0.0, 1.6, 1.0), 14)
	await wait(1.6)
