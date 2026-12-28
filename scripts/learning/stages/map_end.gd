extends "res://scripts/learning/stages/scene.gd"
## Level 1.10 ends: the painted map becomes the real country; the eye rises over the trees to the gate of the
## mango garden, where two boards hang under leaves: the next level's letters.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const PaperMap = preload("res://scripts/learning/stage/paper_map.gd")
const START := [Vector3(0.0, 2.3, 17.2), Vector3(0.0, 1.3, 11.0), 40.0]
const HIGH := [Vector3(0.0, 11.5, 19.0), Vector3(0.0, 0.0, -4.0), 48.0]
const GATE := [Vector3(-0.4, 4.1, -13.4), Vector3(0.0, 2.6, -21.0), 40.0]

var _garden_stage: Control
var _garden: Node3D
var _paper: Node3D
var _hero: Node3D
var _bird: Node3D


func _build() -> void:
	_garden_stage = _stage()
	_garden = Garden.build(_garden_stage, false, true)
	_hero = _garden.call("add_hero", Vector3(-1.2, 0.0, 12.6), 0.5, 1.25)
	_bird = _garden_stage.call("add_doel", Vector3(1.6, 0.0, 12.9), 2.0, 2.6)
	_paper = Node3D.new()
	_paper.position = Vector3(0.25, 1.35, 13.6)
	_paper.rotation.x = 1.25
	_garden.add_child(_paper)
	PaperMap.build(_garden, _paper, 1.0)
	gate(_garden, Vector3(0.0, _garden.call("ground", 0.0, -21.0), -21.0), true)


## The bamboo gate of the garden with two round boards; covered: leaves hang over them.
static func gate(garden: Node3D, at: Vector3, covered: bool, size: float = 1.35) -> Node3D:
	var node := Node3D.new()
	node.position = at
	node.scale = Vector3.ONE * size
	garden.add_child(node)
	garden.call("put", "gate", Vector3.ZERO, 1.0, 0.0, node)
	if covered:
		for k in 2:
			var face := Node3D.new()
			face.position = Vector3(0.62 - 1.24 * k, 1.75, 0.25)
			face.rotation.x = PI * 0.5
			node.add_child(face)
			garden.call("put", "leaf_medal", Vector3.ZERO, 0.62, 0.0, face)
			for q in 2:
				var leaf := garden.call("put", "big_leaf", Vector3(0.62 - 1.24 * k + 0.12 * q, 1.70 + 0.14 * q, 0.42), 0.36, 0.0, node) as Node3D
				leaf.rotation = Vector3(1.2, 0.3 * q, 0.7 - 1.3 * q)
	return node


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1010, 560))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_garden_stage, START, START, 0.01)
	_garden_stage.call("act", _hero, "Celebrate", 1.8)
	await _say("s110_end_1", 3.4)
	if _over:
		return
	create_tween().tween_property(_paper, "scale", Vector3.ONE * 0.02, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_look(_garden_stage, START, HIGH, 3.4)
	var from := _bird.position
	_garden_stage.call("act", _bird, "WingCelebrate", 6.0)
	create_tween().tween_method(func(f: float) -> void:
		_bird.position = from.lerp(Vector3(1.4, 3.6, -19.4), f) + Vector3(1.6 * sin(f * 6.0), 2.6 * sin(PI * f), 0.0), 0.0, 1.0, 6.6).set_trans(Tween.TRANS_SINE)
	await _wait(3.6)
	if _over:
		return
	_look(_garden_stage, HIGH, GATE, 3.2)
	await _wait(2.8)
	await _say("s110_end_2", 4.8)
	if _over:
		return
	# A hoopoe of the village crosses the sky: what became of the one in the true story comes tomorrow.
	_doel.set("bubble_offset", Vector2(-420, 60))   # (her words stay out of the sky)
	var hoopoe: Node3D = _garden_stage.call("add_hudhud", Vector3(-6.0, 5.0, -18.6), 3.4, 0.0, _garden)
	hoopoe.set("auto_fly", false)
	Stage3D.play_anim(hoopoe, ["Fly"] as Array[String])
	create_tween().tween_method(func(f: float) -> void: hoopoe.position = Vector3(lerpf(-4.6, 5.2, f), 3.05 + 0.35 * sin(f * 9.0) + 1.6 * f * f, -18.4), 0.0, 1.0, 5.6)
	await _say("s110_end_3", 6.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
