extends "res://scripts/learning/activities/medals.gd"
## আমের ডালে হরফ (level 1.11) - boards with letters hang from a bough of the mango tree. First they are met;
## then the one that is heard lets its mangoes fall into the child's basket.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const VIEW := [Vector3(0.0, 2.7, 20.0), Vector3(0.0, 2.35, 9.0), 38.0]
const BASKET := Vector3(-1.7, 0.0, 13.6)

var _picked: int = 0


func _ready() -> void:
	game_title = "আমের ডালে হরফ"
	meet = true
	line_meet = "mango_meet"
	line_find = "mango_find"
	task_find = "শুনে আম পাড়ো"
	super._ready()


func _make_place() -> void:
	Garden.bare = Rect2(-4.6, 10.0, 9.6, 5.0)
	place = Garden.build(stage, false, true)
	Garden.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	var bough := place.call("put", "great_bough", Vector3(0.0, 4.55, 10.6), 1.25, 0.0, place) as Node3D
	bough.name = "Bough"
	for k in 3:
		place.call("late", "mango", Vector3([-5.6, 5.8, 0.4][k], [0.0, 0.0, 1.9][k], [9.6, 9.4, 8.4][k]), [1.5, 1.5, 1.35][k], 0.7 * k)
	_hero = place.call("add_hero", Vector3(-3.05, 0.0, 12.9), 0.8, 1.30)
	place.call("put", "fruit_basket", BASKET, 1.05, 0.0, place)
	word_at("shajara", Vector3(5.6, 3.0, 9.4))


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.1, 0.0, 13.2), 2.1, 2.75)
	_doel.call("set_home", Vector2(1330, 700))
	_doel.set("bubble_offset", Vector2(-70, -240))


func _medal_size() -> float:
	return 1.52


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * (2.9 if n == 2 else 2.35) + 0.35, 2.45, 11.6))


## Three mangoes hang beside the board.
func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	for k in 3:
		var fruit := place.call("put", "fruit_mango", Vector3(-0.95 + 0.95 * k, 1.02 + 0.10 * (k % 2), -0.15), 1.5, k + i, node) as Node3D
		fruit.name = "Fruit%d" % k
	return node


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	stage.call("act", _hero, "Celebrate", 1.4)
	for k in 3:
		var fruit := node.get_node_or_null("Fruit%d" % k) as Node3D
		if fruit == null:
			continue
		fruit.reparent(place)
		var from := fruit.position
		_picked += 1
		var to := BASKET + Vector3(0.42 * sin(_picked * 2.4), 0.55 + 0.022 * _picked, 0.34 * cos(_picked * 1.9))
		var fall := create_tween()
		fall.tween_interval(0.4 + 0.18 * k)
		fall.tween_method(func(f: float) -> void:
			fruit.position = from.lerp(to, f) + Vector3(0.0, 0.7 * sin(PI * f), 0.0)
			fruit.rotation.z = 5.0 * f, 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
		fall.tween_callback(func() -> void:
			AudioManager.play_sfx(load("res://assets/Audio/Gameplay/impact_sounds/impactSoft_heavy_00%d.ogg" % k), 0.1)
			place.call("sparkle", to + Vector3(0.0, 0.2, 0.2), 4))
	get_tree().create_timer(2.1).timeout.connect(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	for i in _marks.size():
		if is_instance_valid(_marks[i]["node"]) and not _marks[i]["busy"] and not _round_locked:
			(_marks[i]["node"] as Node3D).rotation.z = 0.035 * sin(_clock * 1.3 + i * 2.0)
