extends "res://scripts/learning/stages/scene.gd"
## Level 1.2 ends in the yard: birds sit on the fence and call to each other. Doel asks what they say, and
## that Sulaiman (alaihis salam) understood them: the next level's story. Only birds are seen.

const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const START := [Vector3(0.6, 2.8, 12.6), Vector3(0.6, 1.5, 0.0), 42.0]
const CLOSE := [Vector3(1.0, 1.9, 10.8), Vector3(1.15, 1.42, 2.0), 38.0]
const SPOTS := [Vector3(1.9, 1.62, 2.3), Vector3(2.9, 1.62, 2.3), Vector3(4.0, 1.62, 2.3), Vector3(4.9, 1.62, 2.3)]

var _yard_stage: Control
var _yard: Node3D
var _hero: Node3D
var _bird: Node3D


func _build() -> void:
	_yard_stage = _stage()
	_yard = Yard.build(_yard_stage)
	_hero = _yard.call("add_hero", Vector3(-0.9, 0.0, 4.4), 0.95, 1.28)
	_bird = _yard_stage.call("add_doel", Vector3(0.55, 0.0, 5.0), 2.3, 2.6)
	_yard.call("shade", _bird, 0.5)
	var bar := _yard.call("put", "bamboo_tall", Vector3(5.6, 1.55, 2.3), 0.52, 0.0, _yard) as Node3D
	bar.rotation.z = PI * 0.5
	for x: float in [1.55, 5.2]:
		_yard.call("put", "sign_pole", Vector3(x, 0.0, 2.2), 0.9, 0.0, _yard)
	var life: Node3D = _yard.get("life")
	for k in 4:
		life.call("add", "sparrow", SPOTS[k], "perch", {"size": 2.0, "spots": [Vector3(9.0 + k, 8.0, -9.0)], "left": 90.0, "yaw": [0.5, -0.4, 0.2, -0.6][k]})   # (they stay as long as Doel speaks)
	life.call("ready_up")


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 460.0)
	_doel.call("set_home", Vector2(720, 690))
	_doel.set("bubble_offset", Vector2(110, -40))
	_look(_yard_stage, START, START, 0.01)
	AudioManager.play_sfx(load("res://assets/Audio/ambience/morning_birds.ogg"), 0.8)
	await _wait(1.0)
	_look(_yard_stage, START, CLOSE, 2.6)
	await _wait(2.2)
	_yard_stage.call("act", _bird, "Surprise", 1.4)
	await _say("birds_1", 5.4)
	if _over:
		return
	_yard_stage.call("act", _hero, "Think", 1.6)
	await _wait(0.8)
	await _say("birds_2", 7.6)
	if _over:
		return
	_yard_stage.call("act", _hero, "Celebrate", 1.4)
	for one: Dictionary in _yard.get("life").get("list"):   # off they go, one after the other
		if one["kind"] == "sparrow":
			one["left"] = 0.3 + 1.2 * randf()
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _process(delta: float) -> void:
	super._process(delta)
	if _bird:
		_bird.call("set_talking", VoiceLines.is_playing())
