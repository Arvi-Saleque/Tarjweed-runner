extends "res://scripts/learning/activities/medals.gd"
## চিনির বস্তা ঢাকি (level 1.14) - sugar runs out of three sacks. The sack whose letter is heard gets its red
## cloth, and no more sugar runs there. So the ants need not come to the fair any more.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const VIEW := [Vector3(0.0, 3.0, 6.6), Vector3(0.0, 1.65, -3.0), 44.0]

var _pour: float = 0.0
var _shut: Dictionary = {}


func _ready() -> void:
	game_title = "চিনির বস্তা ঢাকি"
	many = 5
	choices = 3
	task_find = "শুনে বস্তা ঢাকো"
	super._ready()


func _make_place() -> void:
	Fair.bare = Rect2(-4.6, -3.0, 9.4, 6.0)
	place = Fair.build(stage)
	Fair.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.6, 0.0, 0.2), 0.8, 1.25)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.5, 0.0, 0.8), 2.0, 2.75)
	_doel.call("set_home", Vector2(1370, 640))
	_doel.set("bubble_offset", Vector2(-90, -260))


func _medal_size() -> float:
	return 0.92


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.1, 0.0, -0.6))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sugar_sack", Vector3.ZERO, 1.30, 0.0, node)
	place.call("shade", node, 1.7)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.95, 0.0)
	node.add_child(on)
	return on


func _start_round(question: Dictionary) -> void:
	_shut.clear()
	super._start_round(question)


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Clap", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var cloth := place.call("put", "sack_cloth", Vector3(0.0, 3.6, 0.0), 1.30, 0.0, node) as Node3D
	var down := create_tween()
	down.tween_interval(0.4)
	down.tween_property(cloth, "position:y", 1.32, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	down.tween_callback(func() -> void:
		_shut[i] = true
		AudioManager.play_sfx(load("res://assets/Audio/Gameplay/impact_sounds/impactSoft_heavy_000.ogg"), 0.1)
		place.call("sparkle", node.position + Vector3(0.0, 1.5, 0.4), 18))
	down.tween_interval(1.2)
	down.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	_pour -= delta
	if _pour > 0.0:
		return
	_pour = 0.016
	var open := range(_marks.size()).filter(func(i: int) -> bool: return not _shut.has(i))
	if not open.is_empty():
		var node: Node3D = _marks[open.pick_random()]["node"]
		if is_instance_valid(node):
			place.call("_drop", node.position + Vector3(0.0, 0.40, 0.62), Vector3(randf_range(-0.2, 0.2), 0.35, randf_range(0.4, 0.9)), 0.8, 0.055, Color(1, 1, 1))
