extends "res://scripts/learning/activities/medals.gd"
## জোনাকির হরফ (level 1.7) - over the dark canal hover two fireflies, each carrying a letter. First
## they are met; then the one that is heard flies to the child's lantern, and with every
## right one the lantern grows brighter. Which firefly carries which letter changes all the time.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const FireflyGame = preload("res://scripts/ui/mini_games/firefly_catch.gd")
const VIEW := [Vector3(0.0, 2.7, 11.6), Vector3(0.0, 2.05, 0.0), 38.0]
const JAR := Vector3(0.0, 0.20, 5.2)

var _jar_glow: MeshInstance3D
var _caught: int = 0


func _ready() -> void:
	game_title = "জোনাকির হরফ"
	meet = true
	lit = true
	line_meet = "glow_meet"
	line_find = "glow_find"
	line_apart = "glow_dots"
	task_meet = "জোনাকি ছুঁয়ে শোনো"
	task_find = "শুনে জোনাকি ছোঁও"
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("night", 1.0)
	place.get("boat").visible = false
	place.call("send_away", "butterfly")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	_hero = place.call("add_hero", Vector3(-3.3, 0.2, 5.4), 0.7, 1.34, "Squat")
	place.call("add_glows", [Vector3(-6.0, 1.2, 3.0), Vector3(-4.6, 2.1, 1.0), Vector3(5.4, 1.5, 2.4), Vector3(4.2, 2.6, -1.0), Vector3(-1.4, 0.9, 4.0), Vector3(2.0, 0.8, 4.6), Vector3(6.4, 0.9, 4.4)], 0.34)
	var jar := place.call("put", "firefly_jar", JAR, 1.05, 0.0, place) as Node3D
	place.call("bright", jar, 0.8)
	_jar_glow = place.call("add_glow", JAR + Vector3(0.0, 0.42, 0.1), Vector2(3.0, 3.0), Color(1.0, 0.80, 0.30, 0.8), false, null, 0.10)
	word_at("qamar", Vector3(9.0, 10.4, -36.0))


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.2, 0.2, 5.5), 2.2, 2.75)
	_doel.call("set_home", Vector2(1330, 640))
	_doel.set("bubble_offset", Vector2(-70, -260))


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * (4.0 if n == 2 else 2.9), 1.95 + 0.18 * (i % 2), 3.4))


func _medal_size() -> float:
	return 1.62


## The firefly holds the frame from above; its lamp pulses.
func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	var fly := MeshInstance3D.new()
	fly.mesh = place.call("model", "firefly", "res://assets/premium/games/")
	var look: ShaderMaterial = place.call("made", FireflyGame.FLY_SHADER)
	look.set_shader_parameter("own", float(i) * 1.7 + _round)
	fly.material_override = look
	fly.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fly.scale = Vector3.ONE * 0.62
	fly.position = Vector3(0.0, 1.30, 0.06)
	node.add_child(fly)
	place.call("add_glow", Vector3(0.0, 0.7, -0.25), Vector2(4.4, 4.4), Color(1.0, 0.84, 0.34, 0.5), false, node)
	return node


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Clap", 1.3)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var from := node.position
	var fly := create_tween()
	fly.tween_interval(0.8)
	fly.tween_method(func(f: float) -> void:
		node.position = from.lerp(JAR + Vector3(0.0, 0.5, 0.0), f) + Vector3(0.6 * sin(f * 6.0) * (1.0 - f), 0.5 * sin(PI * f), 0.0)
		node.scale = Vector3.ONE * lerpf(1.0, 0.12, f), 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		node.visible = false
		_caught += 1
		place.call("sparkle", JAR + Vector3(0.0, 0.7, 0.2), 16)
		AudioManager.play_coin_sound()
		create_tween().tween_method(func(k: float) -> void: (_jar_glow.material_override as ShaderMaterial).set_shader_parameter("strong", k), 0.10 + 0.15 * (_caught - 1), 0.10 + 0.15 * _caught, 0.5))
	fly.tween_interval(0.5)
	fly.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	for i in _marks.size():
		var one := _marks[i]
		if one["busy"] or _round_locked or not is_instance_valid(one["node"]):
			continue
		var rest: Transform3D = one["rest"]
		(one["node"] as Node3D).position = rest.origin + Vector3(0.28 * sin(_clock * 0.9 + 2.0 * i + _round), 0.14 * sin(_clock * 1.5 + 1.3 * i), 0.0)
