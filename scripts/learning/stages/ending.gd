extends "res://scripts/learning/stages/scene.gd"
## Ending of stage 1.4: the ants are home; the eye rises back to the size of the
## village, and across the canal lies bamboo: the riddle of the next level.

const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")

var _ant_stage: Control
var _ants: Node3D
var _canal: Control
var _place: Node3D
var _cards: Array = []
var _asking: bool = false


func _build() -> void:
	_canal = _stage()
	_place = StagePresets.build(_canal, "riverbank")
	for k in 9:   # the bamboo on the far bank, ready for a bridge
		var row := 4 - (0 if k < 4 else (1 if k < 7 else 2))
		var i := k if k < 4 else (k - 4 if k < 7 else k - 7)
		var cane := _place.call("put", "bamboo_tall", Vector3(5.4 - 0.10 * i, 0.55 + 0.30 * (4 - row), -4.2 - 0.36 * i - 0.18 * (4 - row)), 1.15, 0.0, _place) as Node3D
		cane.rotation = Vector3(0.0, 0.06 * sin(k * 2.0), PI * 0.5 - 0.02)
	_ant_stage = _stage()
	_ants = AntWorld.new()
	_ant_stage.world.add_child(_ants)
	_ants.call("fill", _ant_stage)


func _book_at() -> Vector2:
	return Vector2.ZERO


func _play() -> void:
	_doel.call("set_home", Vector2(130, 780))
	_doel.set("bubble_offset", Vector2(-70, -330))
	_look(_ant_stage, [Vector3(2.6, 1.3, 1.6), Vector3(5.2, 0.9, -3.4), 42.0], [Vector3(2.2, 2.0, 3.4), Vector3(4.6, 0.9, -3.2), 42.0], 4.0)
	await _wait(1.0)
	_ants.animals.play(_ants.friend, "cheer")
	await _say("end14_1", 3.4)
	_look(_ant_stage, [Vector3(2.2, 2.0, 3.4), Vector3(4.6, 0.9, -3.2), 42.0], [Vector3(1.0, 9.5, 11.0), Vector3(1.6, 0.0, -2.0), 44.0], 1.6)
	await _wait(1.0)
	if _over:
		return
	await _change(_ant_stage, _canal, AntWorld.MIST)
	var view: Array = _place.get("view")
	_look(_canal, view, [Vector3(1.4, 2.6, 6.0), Vector3(2.3, 0.7, -4.6), 36.0], 4.2)
	await _wait(1.2)
	await _say("end14_2", 5.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 730)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
