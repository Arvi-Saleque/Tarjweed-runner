extends "res://scripts/learning/activities/medals.gd"
## মিষ্টির বয়ামে হরফ (level 1.14) - before the stall stand glass jars of sweets, each with a letter: three new
## ones at once, met one by one, then found by their name.

const Shop = preload("res://scripts/learning/activities/shop_stage.gd")
const VIEW := [Vector3(0.0, 2.8, 11.6), Vector3(0.0, 1.55, 0.0), 40.0]


func _ready() -> void:
	game_title = "মিষ্টির বয়ামে হরফ"
	meet = true
	line_meet = "sweet_meet"
	line_apart = "sweet_diff"
	line_find = "sweet_find"
	task_meet = "বয়াম ছুঁয়ে শোনো"
	task_find = "শুনে বয়াম ছোঁও"
	super._ready()


func _make_place() -> void:
	place = Shop.build(stage)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.7, 0.0, 5.0), 0.7, 1.30)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.5, 0.0, 5.4), 2.0, 2.75)
	_doel.call("set_home", Vector2(1350, 660))
	_doel.set("bubble_offset", Vector2(-80, -260))


func _medal_size() -> float:
	return 1.16


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.05, 0.0, 4.4))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	place.call("put", "sweet_jar", Vector3.ZERO, 1.05, 0.5 * i + _round, node)
	place.call("shade", node, 1.0)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.72, 0.0)
	node.add_child(on)
	return on


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	for k in 9:   # sweets jump out for joy
		place.call("_drop", node.position + Vector3(0.0, 0.85, 0.1), Vector3(randf_range(-1.2, 1.2), randf_range(2.4, 4.0), randf_range(0.0, 0.9)), 1.1, 0.075, [Color("FF9E29"), Color("F54D61"), Color("6BC266"), Color("F280B8")][k % 4])
	var hop := create_tween()
	hop.tween_property(node, "position:y", 0.4, 0.2).set_ease(Tween.EASE_OUT)
	hop.tween_property(node, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	hop.tween_interval(1.1)
	hop.tween_callback(_round_done)
