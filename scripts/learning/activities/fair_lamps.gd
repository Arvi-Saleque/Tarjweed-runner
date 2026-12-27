extends "res://scripts/learning/activities/medals.gd"
## মেলার বাতি জ্বালাই (level 1.17) - dusk over the fair. Every letter that is found lights a part of it: the
## stalls, the merry-go-round, the tent, the tea stall, the great wheel, the string over the lane.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const VIEW := [Vector3(0.0, 3.3, 8.4), Vector3(0.0, 2.5, -4.0), 48.0]


func _ready() -> void:
	game_title = "মেলার বাতি জ্বালাই"
	many = Fair.LAMPS.size()
	choices = 3
	lit = true
	task_find = "শুনে বাতি জ্বালাও"
	super._ready()


func _make_place() -> void:
	place = Fair.build(stage)
	place.call("evening", 0.85)
	place.call("hang_lamps")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.9, 0.0, 1.6), 0.8, 1.25)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.8, 0.0, 2.0), 2.0, 2.75)
	_doel.call("set_home", Vector2(1370, 660))
	_doel.set("bubble_offset", Vector2(-90, -260))


func _medal_size() -> float:
	return 1.08


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.2, 0.0, 1.6))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sign_pole", Vector3.ZERO, 1.0, 0.0, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.45, 0.16)
	node.add_child(on)
	return on


func _good(_i: int) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	place.call("light_up", clampi(_round - 1, 0, many - 1))
	get_tree().create_timer(1.8).timeout.connect(_round_done)
