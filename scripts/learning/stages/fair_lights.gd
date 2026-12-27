extends "res://scripts/learning/stages/scene.gd"
## The end of stage 1 (level 1.17): evening at the fair. The lamps go on, the wheel turns, and far below the
## ant of the first day carries its grain of sugar into its house. Then the name of the stage once more.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const WIDE := [Vector3(-1.0, 4.2, 11.0), Vector3(0.0, 4.2, -8.0), 54.0]
const NEAR := [Vector3(-0.6, 2.4, 5.0), Vector3(0.2, 2.2, -6.0), 50.0]

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _ant_stage: Control
var _ants: Node3D
var _carrier: Dictionary


func _build() -> void:
	_ant_stage = _stage()
	_ants = AntWorld.new()
	_ant_stage.world.add_child(_ants)
	_ants.call("fill", _ant_stage, 0)
	var way: Array = _ants.get("way")
	_carrier = _ants.call("add_ant", way[maxi(0, way.size() - 4)], 1.25, 1.2, "carry", true)
	_ants.animals.ready_up()
	_fair_stage = _stage()
	_fair = Fair.build(_fair_stage)
	_fair.call("evening", 0.85)
	_fair.call("hang_lamps")
	for part in 6:
		_fair.call("light_up", part, 0.02)
	_hero = _fair.call("add_hero", Vector3(-1.5, 0.0, 0.2), 2.8, 1.25)
	_fair_stage.call("add_doel", Vector3(-0.2, 0.0, 0.4), 2.0, 1.2)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1060, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_ant_stage.visible = false
	_ant_stage.call("freeze", true)
	_look(_fair_stage, WIDE, NEAR, 6.0)
	await _wait(2.0)
	_fair_stage.call("act", _hero, "Celebrate", 2.4)
	await _say("fair_1", 4.4)
	if _over:
		return
	await _wait(1.0)
	await _change(_fair_stage, _ant_stage, AntWorld.MIST, func() -> void:
		var d: Vector3 = _ants.get("door")
		_look(_ant_stage, [d + Vector3(-3.4, 1.7, 5.6), d + Vector3(-0.8, 0.5, 0.6), 42.0], [d + Vector3(-1.6, 1.3, 4.4), d + Vector3(0.0, 0.5, 0.0), 40.0], 5.0)
		_ants.call("walk", _carrier, [Vector2(d.x - 0.3, d.z + 1.3), Vector2(d.x, d.z + 0.3), Vector2(d.x + 0.1, d.z - 0.7)], 1.15, func() -> void: _carrier["pos"] = Vector3(0, -60, 0)))
	await _wait(1.2)
	await _say("fair_2", 5.0)
	if _over:
		return
	await _change(_ant_stage, _fair_stage, Color("1E2A50"), func() -> void: _look(_fair_stage, NEAR, WIDE, 4.0))
	var card := Control.new()
	_doel.set("bubble_offset", Vector2(60, 70))   # (below the card, not over its name)
	card.size = KidUI.BASE_SIZE
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(card)
	_root.move_child(card, _doel.get_index())
	card.add_child(Kit.patch("panel", Vector2(920, 330), Vector2(340, 236)))
	var ribbon := Kit.ribbon("ছোট্ট পায়ের পথ", 860, 74)
	ribbon.position = Vector2(370, 190)
	card.add_child(ribbon)
	var line := Kit.label("মাশাআল্লাহ! স্টেজ ১ শেষ!", 58, Color("4A5B4E"))
	line.position = Vector2(360, 366)
	line.size = Vector2(880, 110)
	card.add_child(line)
	KidUI.pop_in(card)
	AudioManager.play_coin_sound()
	await _say("fair_3", 4.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 640)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
