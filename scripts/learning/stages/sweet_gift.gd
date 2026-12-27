extends "res://scripts/learning/stages/scene.gd"
## Level 1.14 ends: the keeper of the sweet stall gives the child a box, ants go home with a grain of sugar each, and at
## the bend of the road a bullock cart waits: the next level.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Council = preload("res://scripts/learning/stages/story_council.gd")
const OxCart = preload("res://scripts/learning/stage/ox_cart.gd")
const START := [Vector3(1.6, 2.4, 4.6), Vector3(2.4, 1.5, -4.8), 44.0]
const GIFT := [Vector3(0.7, 1.75, 1.7), Vector3(1.0, 1.0, -3.0), 40.0]
const CART_FAR := [Vector3(-3.6, 2.6, 21.0), Vector3(0.4, 1.2, 9.0), 44.0]
const CART_NEAR := [Vector3(-2.6, 2.0, 18.8), Vector3(0.2, 1.2, 12.6), 40.0]

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _box: Node3D
var _road_stage: Control


func _build() -> void:
	_road_stage = _stage()
	Garden.bare = Rect2(-5.4, 8.6, 10.8, 7.0)
	var garden := Garden.build(_road_stage, false, true)
	Garden.bare = Rect2()
	OxCart.build(garden, 0.80).call("stand", Vector3(0.0, 0.0, 14.4), Vector3.FORWARD)
	garden.get("life").add("boatman", Vector3(1.5, 0.0, 13.6), "stay", {"size": 1.10, "yaw": 0.4, "clips": ["look", "idle", "look"]})
	garden.get("life").call("ready_up")
	_fair_stage = _stage()
	Fair.bare = Rect2(-4.0, -5.0, 11.0, 8.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	Council.stall(_fair, false)
	_hero = _fair.call("add_hero", Vector3(0.75, 0.0, -2.5), 0.25, 1.15)
	_fair_stage.call("add_doel", Vector3(1.75, 0.0, -2.2), 1.7, 2.6)
	_box = Node3D.new()
	_box.position = Council.STALL + Vector3(-0.6, 1.0, 0.9)
	_fair.add_child(_box)
	_fair.call("put", "sweet_box", Vector3.ZERO, 0.62, 0.0, _box)
	_fair.call("put", "sweet_lid", Vector3(0.0, 0.27, 0.0), 0.62, 0.0, _box)
	for k in 6:
		var path: Array[Vector3] = []
		for f in 6:
			path.append(Vector3(1.6 - 0.62 * (k * 0.7 + f), 0.02, -1.35 + 0.16 * sin(k * 0.7 + f)))
		_fair.get("life").add("ant", path[0], "route", {"path": path, "walk": "carry", "pause": [2.0, 4.0], "size": 0.24, "far": false})
	_fair.get("life").call("ready_up")


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1120, 420))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_road_stage.visible = false
	_road_stage.call("freeze", true)
	_look(_fair_stage, START, START, 0.01)
	await _wait(0.6)
	_look(_fair_stage, START, GIFT, 2.4)
	var from := _box.position
	var to := Vector3(0.88, 0.92, -1.98)
	create_tween().tween_method(func(f: float) -> void: _box.position = from.lerp(to, f) + Vector3(0.0, 0.7 * sin(PI * f), 0.0), 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE).set_delay(0.9)
	await _wait(1.7)
	Stage3D.play_anim(_hero, ["Carry"] as Array[String])
	await _wait(0.4)
	AudioManager.play_coin_sound()
	_fair.call("sparkle", to + Vector3(0.0, 0.5, 0.1), 24)
	await _say("s114_end_3", 4.6)
	if _over:
		return
	await _change(_fair_stage, _road_stage, Color("FFF4DC"), func() -> void: _look(_road_stage, CART_FAR, CART_NEAR, 5.0))
	await _say("s114_end_4", 6.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
