extends "res://scripts/learning/isles/mk_pick.gd"
## ছোট্ট নির্মাতা (3.1) - the jetty lies there with its gap; every board bears a murakkab. Doel names one, the child takes the board, and it goes into the
## jetty itself: six right boards and one can walk across.

const Life = preload("res://scripts/learning/stage/stage_life.gd")


func _ready() -> void:
	game_title = "ছোট্ট নির্মাতা"
	first_line = "mk_planks"
	task_text = "ঠিক তক্তাটা বসাও"
	eye = [Vector3(-7.4, 7.4, 20.6), Vector3(-7.4, -1.7, 8.2), 38.0]
	hero_at = Vector3(-8.0, CoralIsle.DECK, 12.9)
	hero_turn = PI - 0.5
	doel_at = Vector3(-6.4, CoralIsle.DECK, 13.2)
	super._ready()


func _build_scene() -> void:
	TownArea.next_pieces = 0
	super._build_scene()
	for one: Array in [["student_boy", Vector3(-7.95, CoralIsle.DECK, 5.6), "stay", {"face": 0, "size": 1.42, "clips": ["look", "wave", "idle"]}, true], ["student_girl", Vector3(-6.85, CoralIsle.DECK, 5.4), "stay", {"face": -5, "size": 1.42, "clips": ["wave", "look", "idle"]}, true]]:
		Life.add(place.life, one)


func _taken(id: String, tile: Tile) -> void:
	var k := _round - 1
	var from := Vector3(-7.4 + (tile.middle().x - MID) * 0.006, 2.6, 15.2)
	var board_ := place.put("isle_plank", from, 0.9) as Node3D
	create_tween().tween_property(tile, "modulate:a", 0.0, 0.2)
	var to := CoralIsle.piece_at(k)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		board_.position = from.lerp(to, f) + Vector3(0.0, 1.5 * sin(PI * f), 0.0)
		board_.rotation.y = 0.5 * (1.0 - f), 0.0, 1.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fly.parallel().tween_property(board_, "scale", Vector3.ONE, 0.85)
	await fly.finished
	if not is_inside_tree():
		return
	AudioManager.play_impact()
	place.sparkle(to + Vector3(0.0, 0.3, 0.0), 12)
	place.act("student_boy" if k % 2 else "student_girl", "wave")
	await hear(id)
	if _round < rounds_total:
		await wait(0.3)
		return
	for one in _things:                    # (the jetty is whole: over it to the friends)
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	_doel.call("say", "mk_planks_done", "", 3.0)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	place.hero.rotation.y = PI
	var go := create_tween()
	go.tween_property(place.hero, "position", Vector3(-7.4, CoralIsle.DECK, 7.0), 2.6)
	go.parallel().tween_property(_doel3d, "position", Vector3(-6.5, CoralIsle.DECK, 7.8), 2.2)
	await go.finished
	if is_inside_tree():
		stage.call("act", place.hero, "Celebrate", 1.6)
		place.act("student_boy", "wave")
		place.act("student_girl", "wave")
		await wait(1.8)
