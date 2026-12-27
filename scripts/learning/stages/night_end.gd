extends "res://scripts/learning/stages/scene.gd"
## Level 1.7 ends: both lanterns burn, their light lies on the canal. The night passes over the
## place where the bridge will stand, and the sun comes up.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Lamps = preload("res://scripts/learning/activities/lamps.gd")
const NightOpen = preload("res://scripts/learning/stages/night_open.gd")
const START := [Vector3(-3.4, 2.4, 9.4), Vector3(-0.4, 1.3, -1.0), 42.0]
const WIDE := [Vector3(0.0, 4.4, 12.6), Vector3(0.2, 1.2, -3.0), 44.0]
const SITE := [Vector3(1.2, 3.4, 8.6), Vector3(0.2, 0.3, -2.4), 44.0]

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _bird: Node3D
var _lamps: Array[Dictionary] = []


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.call("night", 1.0)
	_canal.call("send_away", "butterfly")
	_hero = _canal.call("add_hero", Vector3(-1.6, 0.2, 4.6), 2.7, 1.30)
	_bird = _canal_stage.call("add_doel", Vector3(-0.4, 0.2, 4.7), 2.3, 1.2)
	_canal.call("add_maker", Vector3(5.0, 0.2, -7.2), -20.0, ["wave", "talk", "look"])
	NightOpen.bamboo_pile(_canal)
	for at: Vector3 in [Lamps.NEAR, Lamps.FAR]:
		_lamps.append(Lamps.lantern(_canal, at, 1.25 if at == Lamps.NEAR else 1.5))
		Lamps.burn(_lamps[-1], 1.0)
	var spots: Array = []
	for k in 16:
		spots.append(Vector3(6.4 * sin(k * 2.1), 0.7 + 1.5 * absf(sin(k * 1.3)), 3.6 + 1.3 * sin(k * 3.7)))
	_canal.call("add_glows", spots, 0.34)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(900, 540))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, START, WIDE, 5.0)
	await _wait(2.0)
	_canal_stage.call("act", _hero, "Celebrate", 1.8)
	await _say("s17_end_1", 4.2)
	if _over:
		return
	_look(_canal_stage, WIDE, SITE, 3.0)
	await _wait(1.0)
	await _say("s17_end_2", 3.6)
	if _over:
		return
	# Dawn.
	create_tween().tween_method(func(k: float) -> void:
		_canal.call("night", 1.0 - k)
		for lamp in _lamps:
			Lamps.burn(lamp, 1.0 - 0.8 * k), 0.0, 1.0, 3.2)
	await _wait(3.2)
	create_tween().tween_method(func(k: float) -> void: _canal.call("dusk", 1.0 - k), 0.0, 0.7, 1.6)
	await _wait(1.2)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
