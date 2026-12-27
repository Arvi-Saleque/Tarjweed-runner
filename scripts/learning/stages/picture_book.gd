extends "res://scripts/learning/stages/scene.gd"
## Level 1.19 ends: in the finished reading room the child finds an old picture book. As it opens, a little city of arches
## stands up from its pages between hills: a picture of any old city, not of a real place. Doel names Bayt al-Maqdis,
## and the eye goes into the picture: the next level.

const Room = preload("res://scripts/learning/stage/reading_room.gd")
const TABLE := Vector3(0.3, 0.0, 1.3)
const IN := [Vector3(-1.6, 2.4, 7.2), Vector3(0.2, 1.3, -0.6), 46.0]
const AT_BOOK := [Vector3(0.3, 2.25, 4.3), Vector3(0.3, 1.05, 1.1), 42.0]
const DEEP := [Vector3(0.3, 1.42, 2.75), Vector3(0.3, 1.12, 1.0), 38.0]

var _stage3d: Control
var _room: Node3D
var _hero: Node3D
var _page: Node3D
var _city: Array[Node3D] = []


func _build() -> void:
	_stage3d = _stage()
	_room = Room.build(_stage3d, true)
	_hero = _room.call("add_hero", Vector3(-1.75, 0.0, 1.7), 0.9, 1.12)
	_stage3d.call("add_doel", Vector3(1.75, 0.0, 2.0), 1.8, 2.9)
	var life: Node3D = _room.get("life")
	life.call("add", "student_girl", Vector3(-3.7, 0.0, -0.9), "stay", {"face": 20, "size": 1.05, "clips": ["look", "idle"]})
	life.call("add", "student_boy", Vector3(3.7, 0.0, -0.8), "stay", {"face": -20, "size": 1.05, "clips": ["look", "idle"]})
	life.call("ready_up")
	_room.call("put", "low_table", TABLE, 1.15, 0.0, _room)
	_page = Node3D.new()
	_page.position = TABLE + Vector3(0.0, 0.95, 0.0)
	_room.add_child(_page)
	_room.call("put", "story_book", Vector3.ZERO, 0.86, 0.0, _page)
	for one: Array in [["blue_hill", -0.46, -0.30, 0.018, -PI * 0.5], ["blue_hill", 0.44, -0.34, 0.021, -PI * 0.5], ["hall_arcade", -0.02, -0.16, 0.125, 0.0], ["hall_arcade", -0.44, 0.04, 0.066, 0.25], ["hall_arcade", 0.48, 0.04, 0.066, -0.25], ["ruin_pillar", -0.66, 0.20, 0.11, 0.0], ["ruin_pillar", 0.68, 0.20, 0.11, 1.0], ["coconut", -0.24, 0.16, 0.055, 0.0], ["taal", 0.26, 0.18, 0.055, 1.0], ["bush", 0.16, 0.30, 0.08, 0.0], ["bush", -0.52, 0.28, 0.07, 1.0], ["bush", 0.50, 0.30, 0.07, 2.0]]:
		var node: Node3D
		if one[0] in ["hall_arcade", "ruin_pillar"]:
			node = _room.call("put", one[0], Vector3(one[1], 0.10, one[2]), one[3], one[4], _page)
		else:
			node = _stage3d.call("add_nature", one[0], Vector3(one[1], 0.10, one[2]), one[3], one[4], _page)
		node.set_meta("full", node.scale)
		node.scale = Vector3(node.scale.x, 0.001, node.scale.z)
		_city.append(node)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 440.0)
	_doel.call("set_home", Vector2(1120, 930))
	_doel.set("bubble_offset", Vector2(-60, -190))
	_look(_stage3d, IN, AT_BOOK, 3.6)
	await _wait(1.4)
	_stage3d.call("act", _hero, "Point", 1.8)
	await _say("s119_end_1", 3.4)
	if _over:
		return
	_room.call("sparkle", _page.position + Vector3(0.0, 0.3, 0.2), 20)
	for k in _city.size():   # the picture stands up from the page
		create_tween().tween_property(_city[k], "scale", _city[k].get_meta("full"), 0.7).set_delay(0.09 * k).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(1.2)
	_look(_stage3d, AT_BOOK, DEEP, 8.0)
	await _say("s119_end_2", 8.0)
	await _wait(0.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
