extends "res://scripts/learning/activities/medals.gd"
## ট্রেনের বগিতে হরফ (level 1.13) - on the near track stand coaches, over each a letter. First they are met,
## then found by their name; the right coach rings its bell and rolls a little for joy.

const Train = preload("res://scripts/learning/activities/train_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const VIEW := [Vector3(0.0, 3.08, 12.6), Vector3(0.0, 1.87, 0.0), 40.0]
const CARS: Array[String] = ["car_coach_red", "car_coach_blue", "car_flowers", "car_mango", "car_summer", "car_pots"]


func _ready() -> void:
	game_title = "ট্রেনের বগিতে হরফ"
	meet = true
	many = 4
	line_meet = "coach_meet"
	line_apart = "coach_diff"
	line_find = "coach_find"
	task_find = "শুনে বগি ছোঁও"
	super._ready()


func _make_place() -> void:
	place = Train.build(stage)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	TrainSet.build(place, Vector3(6.5, 0.0, 0.0), ["car_coach_red", "car_coach_blue", "car_coach_red"])
	_hero = place.call("add_hero", Vector3(-3.7, 0.0, 6.0), 0.7, 1.25)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.5, 0.0, 6.4), 2.0, 2.75)
	_doel.call("set_home", Vector2(1340, 680))
	_doel.set("bubble_offset", Vector2(-70, -260))


func _medal_size() -> float:
	return 1.34


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * (3.2 if n == 2 else 2.6), TrainSet.RAIL, 4.2))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	TrainSet.coach(place, CARS[(i + _round * 2) % CARS.size()], Vector3.ZERO, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 2.15, 0.35)
	node.add_child(on)
	return on


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	TrainSet.sound("clank")
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var x := node.position.x
	var roll := create_tween()
	roll.tween_property(node, "position:x", x + 0.5, 0.35).set_trans(Tween.TRANS_SINE)
	roll.tween_property(node, "position:x", x, 0.45).set_trans(Tween.TRANS_BACK)
	roll.tween_callback(func() -> void: TrainSet.sound("whistle", 0.1))
	roll.tween_interval(1.0)
	roll.tween_callback(_round_done)
