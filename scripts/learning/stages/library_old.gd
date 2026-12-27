extends "res://scripts/learning/stages/scene.gd"
## Level 1.18 ends: with their crate of found cards the child and Doel come to a house that nobody has finished. The builder of
## the village stands before it and has a wish; then the eye goes in: empty holes for windows, no boards in the
## racks, books in a heap. To build it is the next level.

const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const FAR := [Vector3(-3.4, 3.2, 12.6), Vector3(0.0, 1.5, 0.0), 44.0]
const NEAR := [Vector3(-0.6, 2.4, 9.4), Vector3(0.4, 1.35, 1.0), 42.0]
const IN := [Vector3(0.4, 2.0, 5.6), Vector3(0.0, 1.35, -2.4), 46.0]

var _stage3d: Control
var _room: Node3D
var _hero: Node3D


func _build() -> void:
	_stage3d = _stage()
	_room = Room.build(_stage3d)
	_room.call("add_racks")
	_room.call("add_maker", Vector3(2.7, 0.0, 3.3), -28.0, ["talk", "look", "talk"])
	_room.get("life").call("ready_up")
	_hero = _room.call("add_hero", Vector3(-1.7, 0.0, 3.6), 0.55, 1.15)
	_stage3d.call("add_doel", Vector3(0.85, 0.0, 3.9), 1.7, 2.6)
	_room.call("put", "letter_crate", Vector3(-0.35, 0.0, 3.7), 0.8, 0.15, _room)
	for k in 2:
		var card := Letters3D.sign(_stage3d, ["ع", "ب"][k], 0.44)
		_room.add_child(card)
		card.position = Vector3(-0.68 + 0.62 * k, 0.60, 3.66)
		card.rotation = Vector3(-0.2, 0.15, 0.14 * (0.5 - k))
	for one: Array in [["wood_stick", -3.6, -0.4, 0.6, 0.4], ["wood_stick", -3.2, 0.2, 0.55, 0.9], ["bamboo_bundle", 3.9, -0.6, 0.9, 1.2]]:
		_room.call("put", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[4], _room)
	for k in 7:   # a heap of books on the floor
		var book: Node3D = _room.call("book", Room.COVERS[k % 6])
		book.position = Vector3(0.5 + 0.36 * sin(k * 2.2), 0.06 + 0.115 * (k % 4), -1.3 + 0.24 * cos(k * 1.7))
		book.rotation = Vector3(-PI * 0.5, k * 0.8, 0.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 400.0)
	_doel.call("set_home", Vector2(420, 330))
	_doel.set("bubble_offset", Vector2(-60, -190))
	_look(_stage3d, FAR, NEAR, 3.4)
	await _wait(1.6)
	await _tell("মিস্ত্রি", "s118_lib", 5.4)
	_hush_teller()
	if _over:
		return
	_stage3d.call("act", _hero, "Celebrate", 1.6)
	_look(_stage3d, NEAR, IN, 5.0)
	await _say("s118_end", 4.4)
	await _wait(1.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
