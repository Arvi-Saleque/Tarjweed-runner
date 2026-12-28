extends "res://scripts/learning/isles/mk_pick.gd"
## কোন পথে যাব? (3.25) - three guide posts on the way to the lift. The leaf whose letters are named says where to: the arrow on the post swings round to it and one goes on.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const POSTS: Array[Vector3] = [Vector3(-3.6, 0.0, 2.6), Vector3(-0.4, 0.0, 2.8), Vector3(3.0, 0.0, 2.6)]
var eye_own := true
var _arrows: Array[Node3D] = []


func _ready() -> void:
	game_title = "কোন পথে যাব?"
	first_line = "mk_way"
	task_text = "কোন পথে যাব? শুনে ছোঁও"
	clean_board = true
	hero_at = Vector3(-7.4, 0.0, 3.2)
	hero_turn = 1.2
	doel_at = Vector3(-6.2, 0.0, 4.4)
	super._ready()
	rounds_total = mini(items.size(), POSTS.size())


func _build_scene() -> void:
	TownArea.next_state = {"path": 0, "lift": 0, "car": 0, "compass": 0}
	super._build_scene()
	CloudIsle.mist(place, 0.4)
	for k in POSTS.size():
		place.put("cloud_sign", POSTS[k], 0.82, 0.0)
		_arrows.append(place.put("cloud_arrow", POSTS[k] + Vector3(0.0, 2.24, 0.0), 0.86, 1.2))
	_watch(0.0)


func _watch(f: float) -> void:
	var at_: Vector3 = POSTS[int(f)].lerp(POSTS[mini(POSTS.size() - 1, int(f) + 1)], f - int(f))
	stage.call("look", at_ + Vector3(-0.6, 2.6, 8.4), at_ + Vector3(0.2, 2.5, 0.0), 46.0)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 176), PAPER, Vector2(0.76, 0.72))


func _start_round(question: Dictionary) -> void:
	spots.assign([Vector2(1230, 600), Vector2(800, 772), Vector2(480, 690)] if _round != 2 else [Vector2(1230, 640), Vector2(480, 690)])
	super._start_round(question)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	var arrow := _arrows[_round - 1]
	var side := tile.middle().x
	arrow.create_tween().tween_property(arrow, "rotation:y", 0.0 if side > 1000.0 else (PI if side < 600.0 else -PI * 0.5), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_impact()
	await wait(1.0)
	if not is_inside_tree():
		return
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	var from := 0.4 * (1.0 - float(_round - 1) / rounds_total)
	create_tween().tween_method(func(k: float) -> void: CloudIsle.mist(place, k), from, 0.4 * (1.0 - float(_round) / rounds_total), 2.0)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	var next: Vector3 = POSTS[mini(_round, POSTS.size() - 1)] + (Vector3(-3.7, 0.0, 0.6) if _round < rounds_total else Vector3(-0.4, 0.0, 0.9))
	var on := create_tween().set_parallel()
	on.tween_property(place.hero, "position", next, 2.6)
	on.tween_property(place.doel, "position", next + Vector3(1.0, 0.0, 1.0), 2.6)
	if _round < rounds_total:
		on.tween_method(_watch, float(_round - 1), float(_round), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	if is_inside_tree():
		Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
