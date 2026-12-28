extends "res://scripts/learning/isles/mk_pick.gd"
## চাকার হারানো অংশ (3.10) - vessels of the great wheel lie about, a murakkab on each. The one that is named goes into the next free place, and the wheel turns a little on.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const SCOOP := preload("res://assets/premium/ui/play/T_IsleScoop.webp")


func _ready() -> void:
	game_title = "চাকার হারানো অংশ"
	first_line = "mk_scoops"
	task_text = "শুনে পাত্রটা বাছো"
	if at.is_empty():
		at = "mill"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"bed": 1, "wheel": 0, "scoops": 12 - items.size(), "water": 0}
	super._build_scene()


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 198), SCOOP, Vector2(0.56, 0.44))


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	name_it(id)
	for one in _things:
		if one != tile:
			create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	var hub: Node3D = place.own["hub"]
	var from := tile.create_tween().set_parallel()
	from.tween_property(tile, "position", Vector2(MID - 40.0, 430.0) - tile.size * 0.5, 0.7).set_trans(Tween.TRANS_CUBIC)
	from.tween_property(tile, "scale", Vector2.ONE * 0.25, 0.7)
	from.tween_property(tile, "modulate:a", 0.0, 0.2).set_delay(0.5)
	await from.finished
	if not is_inside_tree():
		return
	var arm: Node3D = FallsIsle.add_scoop(place)
	var full := arm.scale
	arm.scale = full * 0.1
	arm.create_tween().tween_property(arm, "scale", full, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_impact()
	place.sparkle(FallsIsle.HUB + Vector3(0.0, 1.6, 1.0), 14)
	hub.create_tween().tween_property(hub, "rotation:z", hub.rotation.z + TAU / 6.0, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wait(1.2)
	if _round == rounds_total:
		await say("mk_scoops_done", 2.6)
