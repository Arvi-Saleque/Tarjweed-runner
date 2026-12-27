extends "res://scripts/learning/stages/scene.gd"
## Level 1.8 ends: the bridge stands. Doel flies over it, everybody claps, and below in the grass the
## ant of the first day goes by with its grain of sugar, safe.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const UNDER := [Vector3(-6.6, 0.55, -1.2), Vector3(-1.6, 1.3, -2.2), 48.0]
const WIDE := [Vector3(-11.6, 3.1, 1.6), Vector3(-2.6, 1.15, -0.6), 44.0]
const ANTS := [Vector3(-3.5, 0.78, 8.6), Vector3(-3.4, 0.30, 7.0), 34.0]

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _bird: Node3D
var _maker: Dictionary
var _ant: Dictionary
var _grain: MeshInstance3D


func _build() -> void:
	_canal_stage = _stage()
	Canal.bare = Rect2(-7.0, 6.0, 7.0, 3.0)   # (no grass before the ants)
	_canal = Canal.build(_canal_stage)
	Canal.bare = Rect2()
	_canal.call("send_away", "butterfly")
	_canal.call("bend")
	_canal.call("dusk", 0.10)
	var span := Node3D.new()
	span.position = BridgeSpan.AT
	_canal.add_child(span)
	BridgeSpan.build(_canal, span)
	_hero = _canal.call("add_hero", Vector3(-5.4, 0.2, 4.4), 2.3, 1.25)
	_maker = _canal.call("add_maker", Vector3(-4.2, 0.2, 4.7), 150.0, ["talk", "wave", "talk"])
	_bird = _canal_stage.call("add_doel", Vector3(-2.2, 1.5, 3.9), 2.1, PI * 0.5)
	for one: Dictionary in _canal.get("life").list:   # the first of the row carries sugar home
		if one["kind"] == "ant":
			_ant = one
			break
	_grain = MeshInstance3D.new()
	_grain.mesh = AntWorld._grain_of_sugar()
	_grain.material_override = AntWorld.sugar_look(Vector3(0.5, -0.75, -0.3).normalized())
	_grain.scale = Vector3.ONE * 0.05
	_canal.add_child(_grain)


func _process(delta: float) -> void:
	super._process(delta)
	if _grain and not _ant.is_empty():
		_grain.position = (_ant["pos"] as Vector3) + Vector3(0.0, 0.135, 0.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1010, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, UNDER, UNDER, 0.01)
	await _wait(0.8)
	_look(_canal_stage, UNDER, WIDE, 4.0)
	await _wait(2.6)
	_canal_stage.call("act", _bird, "WingCelebrate", 4.0)
	create_tween().tween_method(func(f: float) -> void:
		var z := lerpf(3.9, -7.4, f)
		_bird.position = Vector3(BridgeSpan.AT.x + 0.3 * sin(f * 9.0), BridgeSpan.height(z) + 1.5, z), 0.0, 1.0, 4.4).set_trans(Tween.TRANS_SINE)
	await _wait(1.4)
	_canal_stage.call("act", _hero, "Clap", 3.0)
	await _tell("মিস্ত্রি", "s18_end_1", 4.6)
	if _over:
		return
	_hush_teller()
	_row_here()
	_look(_canal_stage, WIDE, ANTS, 2.4)
	await _wait(1.8)
	await _say("s18_end_2", 4.0)
	if _over:
		return
	await _say("s18_end_3", 4.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## The row of ants is where the eye goes now (they are slow: from the edge of the land they would come too late).
func _row_here() -> void:
	var k := 0
	for one: Dictionary in _canal.get("life").list:
		if one["kind"] != "ant":
			continue
		var x := -3.05 - 0.30 * k
		var path: Array = one["path"]
		one["going"] = true
		one["index"] = 1
		one["pos"] = (path[0] as Vector3).lerp(path[1], clampf((x + 7.5) / 4.5, 0.0, 1.0))
		one["yaw"] = PI * 0.5
		_canal.get("life").call("play", one, "walk")
		k += 1
