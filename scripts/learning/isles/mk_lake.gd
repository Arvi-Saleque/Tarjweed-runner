extends "res://scripts/learning/isles/mk_pick.gd"
## ছোট্ট মাঝি (3.22) - in the small boat with flowers over the lagoon to the cave, a life vest on. Between the lilies there are two ways, over each a leaf: the one whose letters are named is
## the way. The boat waits before every fork; a wrong leaf only shakes.

const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const PLATE := Vector2(330, 140)
const FORKS: Array[float] = [3.4, 0.2, -3.0]
const SIDE := 1.55
const MIDDLE := 0.35
var eye_own := true
var _boat: Node3D
var _eye_x := 6.6


func _ready() -> void:
	game_title = "ছোট্ট মাঝি"
	first_line = "mk_lake"
	task_text = "কোন পথে যাব? শুনে ছোঁও"
	hero_at = Vector3(0.0, -60.0, 0.0)
	spots.assign([Vector2(1080, 420), Vector2(560, 420)])
	super._ready()
	rounds_total = mini(FORKS.size(), items.size())


func _build_scene() -> void:
	TownArea.next_state = {"walk": 1, "lake": 0, "crystals": 0, "lantern": 0, "rows": 1}
	super._build_scene()
	place.hero.visible = false
	place.doel.position.y = -60.0
	for x in FORKS:
		for one: Array in [[x + 0.2, MIDDLE, 1.0], [x - 0.8, MIDDLE - 0.25, 0.8], [x, MIDDLE + SIDE * 1.95, 0.8], [x - 0.3, MIDDLE - SIDE * 1.95, 0.8]]:
			place.put("glow_lily", Vector3(one[0], -0.53, one[1]), one[2], one[0] * 2.0)
	_boat = RowBoat.build(stage, place, Vector3(6.6, -0.5, MIDDLE), PI * 0.5, 1.1)
	_watch(6.6)


func _watch(x: float) -> void:
	_eye_x = x
	stage.call("look", Vector3(x + 5.0, 3.5, MIDDLE - 0.4), Vector3(x - 5.0, 1.1, MIDDLE - 0.2), 50.0)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, PLATE, PAPER, Vector2(0.76, 0.74))


func _side(i: int) -> float:                 # (looking to the left end of the lagoon, the right way is the far one)
	return MIDDLE + (-SIDE if i == 0 else SIDE)


func _process(delta: float) -> void:
	super._process(delta)
	if _things.is_empty() or _round < 1 or _round_locked:
		return
	for i in _things.size():
		if is_instance_valid(_things[i]):
			var on: Vector2 = stage.camera.unproject_position(Vector3(FORKS[_round - 1] - 0.6, 1.9, _side(i)))
			_things[i].put(Vector2(on.x + (110.0 if i == 0 else -110.0), maxf(380.0, on.y)))


## After a miss the plates change ways (their place in the list says over which way they hang).
func _mix_answers() -> int:
	if _things.size() < 2:
		return 0
	var before := _things.duplicate()
	var new_ := mix_order(before.size())
	for i in before.size():
		_things[new_[i]] = before[i]
		before[i].modulate.a = 0.0
		create_tween().tween_property(before[i], "modulate:a", 1.0, MIX_TIME)
	return before.size()


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	var z := _side(_things.find(tile))
	var x: float = FORKS[_round - 1]
	var last := _round == rounds_total
	var next := x - 1.6 if not last else -4.6
	_boat.call("go", [Vector3(x + 0.9, 0.0, z), Vector3(x - 0.6, 0.0, z), Vector3(next, 0.0, MIDDLE if not last else -1.0)], 4.6)
	for k in 3:
		place.add_glow(Vector3(x + 0.4 - 0.9 * k, -0.48, z), Vector2(1.0, 1.0), Color("FFE27A"), true, null, 0.6)
	var along := create_tween()
	along.tween_method(_watch, _eye_x, next if not last else -2.6, 4.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await along.finished
	if last and is_inside_tree():
		await say("mk_lake_done", 2.6)
