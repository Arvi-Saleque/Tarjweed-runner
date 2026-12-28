extends "res://scripts/learning/isles/mk_check.gd"
## তিনটি হারানো অংশ (3.12) - the control wheel under the earth has lost its three spokes. Taking apart, the letter in the middle, the right order: each kind of puzzle brings one back
## out of the toolbox. One may try again; the writing stands on its clean leaf.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")


func _ready() -> void:
	practice = true
	practice_line = "mk_spokes"
	at = "cave_land"
	super._ready()
	assessment = false
	game_title = "তিনটি হারানো অংশ"


func _build_scene() -> void:
	TownArea.next_state = {"spoke": 0}
	super._build_scene()


## The first, third and fifth answer bring a spoke.
func _right_one(_tile: Tile) -> void:
	if _round % 2 == 0:
		return
	for one in board.get_children():
		if one is TextureRect or one is Tile or one is MkWord:
			create_tween().tween_property(one, "modulate:a", 0.0, 0.25)
	var arm: Node3D = FallsIsle.add_spoke(place, place.own["control"])
	var full := arm.scale
	arm.scale = full * 0.05
	await wait(0.35)
	arm.create_tween().tween_property(arm, "scale", full, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	place.sparkle(preload("res://scripts/learning/isles/cave_isle.gd").WHEEL_AT + Vector3(0.0, 1.7, 0.4), 18)
	AudioManager.play_impact()
	await say(["mk_spoke_1", "mk_spoke_2", "mk_spoke_3"][mini(_round / 2, 2)], 2.2)
	for one in board.get_children():
		if one is TextureRect:
			create_tween().tween_property(one, "modulate:a", 1.0, 0.25)
