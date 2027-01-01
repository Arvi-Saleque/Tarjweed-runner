extends "res://scripts/learning/isles/mk_pick.gd"
## নৌকায় গুহার ভেতরে (3.11) - in the boat of the cave, with a life vest on. A wall with two ways stands ahead and a plate over each: through the one whose letters are named the boat
## glides on. It waits before every wall as long as one likes; a wrong plate only shakes.

const CaveIsle = preload("res://scripts/learning/isles/cave_isle.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const PLATE := Vector2(300, 130)
var _boat: Node3D
var _eye_z := 7.4
var _sides: Array[float] = []            # which way was taken at every wall so far


func _ready() -> void:
	game_title = "গুহার ভেতরে নৌকায়"
	first_line = "mk_tunnel"
	task_text = "কোন পথে যাব? শুনে ছোঁও"
	at = "cave_water"
	hero_at = Vector3(0.0, -60.0, 0.0)
	spots.assign([Vector2(1080, 380), Vector2(560, 380)])
	super._ready()
	rounds_total = CaveIsle.WALLS.size()


func _build_scene() -> void:
	super._build_scene()
	place.hero.visible = false
	place.doel.position.y = -60.0
	_boat = RowBoat.build(stage, place, Vector3(0.0, -0.5, 2.8), 0.0, 1.5)
	_watch(7.4)


## The eye goes through the same arch as the boat: beside the pillar with its lantern, under the plate.
func _watch(z: float) -> void:
	_eye_z = z
	var x := 0.0
	var near := 0.0
	for k in _sides.size():
		var far: float = z + 1.4 - CaveIsle.WALLS[k]
		var f := 1.0 - (smoothstep(1.2, 7.0, far) if far > 0.0 else smoothstep(0.8, 3.4, -far))
		x += f * _sides[k]
		near = maxf(near, f)
	stage.call("look", Vector3(x, lerpf(2.9, 1.95, near), z + 1.4), Vector3(x * 0.8, 1.55, z - 9.4), 50.0)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, PLATE, PAPER, Vector2(0.72, 0.72))


func _process(delta: float) -> void:
	super._process(delta)
	if _things.is_empty() or _round < 1 or _round_locked:
		return
	for i in _things.size():                # (the writing stands on the plates of the wall)
		if is_instance_valid(_things[i]):
			var on: Vector2 = stage.camera.unproject_position(Vector3(2.7 if i == 0 else -2.7, 3.46, CaveIsle.WALLS[_round - 1] + 0.6))
			_things[i].put(on)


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
	var side := 2.7 if _things.find(tile) == 0 else -2.7
	var wall: float = CaveIsle.WALLS[_round - 1]
	var next := wall - 9.5
	_sides.append(side)
	_boat.call("go", [Vector3(side, 0.0, wall + 2.2), Vector3(side, 0.0, wall - 0.2), Vector3(side * 0.5, 0.0, wall - 4.0), Vector3(0.0, 0.0, next)], 6.0)
	var along := create_tween()
	along.tween_method(_watch, _eye_z, next + 4.6, 6.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await along.finished
	if _round == rounds_total and is_inside_tree():
		await say("mk_tunnel_done", 2.6)
