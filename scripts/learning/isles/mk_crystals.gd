extends "res://scripts/learning/isles/mk_pick.gd"
## হারানো আলোর পথ (3.23) - names are heard; the right leaf lights a crystal further in, and one goes on to it. With the last one the way out shines up between the roots.

const CrystalIsle = preload("res://scripts/learning/isles/crystal_isle.gd")
var _z := 7.6


func _ready() -> void:
	game_title = "হারানো আলোর পথ"
	first_line = "mk_crystals"
	task_text = "শুনে ঠিকটা ছোঁও"
	clean_board = true
	at = "crystal"
	spots.assign([Vector2(MID + 350, 690), Vector2(MID, 690), Vector2(MID - 350, 690)])
	super._ready()
	rounds_total = mini(items.size(), CrystalIsle.POINTS.size())


func _build_scene() -> void:
	TownArea.next_state = {"points": 0}
	super._build_scene()
	place.hero.visible = false             # (the child looks for itself here; one goes deeper and deeper)
	_watch(7.6)


func _watch(z: float) -> void:
	_z = z
	stage.call("look", Vector3(0.0, 2.7, z), Vector3(0.0, 1.5, z - 10.0), 50.0)
	place.doel.position = Vector3(1.9, 1.7, z - 5.4)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 176), PAPER, Vector2(0.76, 0.72))


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	CrystalIsle.light(place, _round - 1)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	place.sparkle(CrystalIsle.POINTS[_round - 1] + Vector3(0.0, 1.2, 0.0), 14)
	await wait(0.5)
	var on := create_tween()
	on.tween_method(_watch, _z, [4.6, 0.6, -5.0, -11.0][_round - 1], 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	if _round == rounds_total and is_inside_tree():
		await say("c23_way", 3.0)
		await say("c23_shows", 3.0)
