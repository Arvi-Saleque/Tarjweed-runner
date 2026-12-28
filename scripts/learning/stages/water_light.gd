extends "res://scripts/learning/stages/scene.gd"
## Level 1.16 ends: at the landing of lights the child looks into the water, where the houses, the trees and the moon lie
## once more. Is there a floor that looks like water? For a moment it is seen: the next level.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Lamps = preload("res://scripts/learning/activities/lamps.gd")
const Hall = preload("res://scripts/learning/stage/quiet_hall.gd")
const START := [Vector3(-2.6, 2.6, 9.6), Vector3(0.4, 1.4, -1.0), 42.0]
const WATER := [Vector3(0.6, 2.2, 7.8), Vector3(0.8, 0.2, -3.0), 44.0]

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _hall_stage: Control


func _build() -> void:
	_hall_stage = _stage()
	Hall.build(_hall_stage, "glass")
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.call("night", 1.0)
	_canal.call("send_away", "butterfly")
	for at: Vector3 in [Vector3(-2.0, 0.2, 4.0), Vector3(6.2, 0.2, 4.0), Vector3(3.0, 0.2, -6.6)]:
		Lamps.burn(Lamps.lantern(_canal, at, 1.3), 1.0)
	var water: ShaderMaterial = _canal.get("_water")   # (so late the banks still lie in it, clearer than elsewhere at night)
	water.set_shader_parameter("dusk", 0.0)
	water.set_shader_parameter("night", 0.50)
	_hero = _canal.call("add_hero", Vector3(-2.2, 0.2, 4.6), 2.6, 1.15, "Squat")
	_canal_stage.call("add_doel", Vector3(-1.1, 0.2, 5.0), 2.0, 2.0)
	var spots: Array = []
	for k in 14:
		spots.append(Vector3(6.0 * sin(k * 2.1), 0.7 + 1.5 * absf(sin(k * 1.3)), 2.6 + 1.3 * sin(k * 3.7)))
	_canal.call("add_glows", spots, 0.34)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1080, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_hall_stage.visible = false
	_hall_stage.call("freeze", true)
	_look(_canal_stage, START, WATER, 6.0)
	await _wait(1.4)
	await _say("s116_end_1", 4.6)
	if _over:
		return
	_doel.call("say", "s116_end_2", "", 6.0)
	await _wait(1.6)
	await _change(_canal_stage, _hall_stage, Color("DFF3F6"), func() -> void: _look(_hall_stage, [Vector3(-1.6, 2.0, 8.6), Vector3(0.0, 0.8, -0.6), 44.0], [Vector3(1.0, 2.6, 9.4), Vector3(0.0, 1.0, -0.6), 44.0], 6.0))
	await _heard(2.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
