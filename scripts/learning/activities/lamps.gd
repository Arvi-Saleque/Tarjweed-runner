extends "res://scripts/learning/activities/medals.gd"
## আলো জ্বালাও (level 1.7) - on either bank of the dark canal stands a lantern. Every letter that is
## found sends its light over: three make the near lantern burn (the new letters), three
## the far one (letters from before). Then their light lies on the water.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const VIEW := [Vector3(-0.2, 2.85, 11.4), Vector3(0.1, 1.15, -1.0), 42.0]
const NEAR := Vector3(-3.7, 0.2, 3.1)
const FAR := Vector3(3.4, 0.2, -6.9)

var fresh: Array = []                 # the letters of the first lantern
var _lamps: Array[Dictionary] = []    # {at, lamp, pool, streak, lit}


func _ready() -> void:
	game_title = "আলো জ্বালাও"
	lit = true
	many = 6
	choices = 3
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("night", 1.0)
	place.get("boat").visible = false
	place.call("send_away", "butterfly")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	_hero = place.call("add_hero", Vector3(-2.2, 0.2, 4.5), 0.75, 1.25)
	place.call("add_maker", Vector3(5.0, 0.2, -7.2), -20.0, ["idle", "look", "wave"])
	for at: Vector3 in [NEAR, FAR]:
		_lamps.append(lantern(place, at, 1.25 if at == NEAR else 1.5))
	place.call("add_glows", [Vector3(-6.0, 1.2, 3.0), Vector3(5.4, 1.5, 2.4), Vector3(1.4, 0.8, 4.0), Vector3(6.2, 1.0, 4.2)], 0.3)
	word_at("nur", NEAR + Vector3(0.7, 2.4, 0.0))
	word_at("layl", Vector3(-9.0, 9.0, -36.0))


## A lantern post that can burn: strong() 0..1 on its glow, on the grass and in the water.
static func lantern(place_: Node3D, at: Vector3, size: float) -> Dictionary:
	place_.call("put", "lantern_post", at, size, 0.0, place_)
	var lamp := at + Vector3(0.62, 1.95, 0.05) * size
	var shore := 1.6 if at.z > -2.0 else -4.9
	var out := {"at": lamp, "lit": 0.0, "glows": [
		place_.call("add_glow", lamp, Vector2(3.6, 3.6), Color(1.0, 0.74, 0.34, 0.95), false, null, 0.0),
		place_.call("add_glow", Vector3(lamp.x, 0.28, at.z), Vector2(6.4, 5.0), Color(1.0, 0.68, 0.30, 0.55), true, null, 0.0),
		place_.call("add_glow", Vector3(lamp.x, Canal.WATER_Y + 0.03, shore - (1.4 if at.z > -2.0 else -1.4)), Vector2(1.5, 5.0), Color(1.0, 0.70, 0.32, 0.8), true, null, 0.0)]}
	return out


static func burn(lamp: Dictionary, k: float) -> void:
	lamp["lit"] = k
	for glow: MeshInstance3D in lamp["glows"]:
		(glow.material_override as ShaderMaterial).set_shader_parameter("strong", k)
		glow.set_meta("strong", k)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.5, 0.2, 5.2), 2.1, 2.75)
	_doel.call("set_home", Vector2(1340, 620))
	_doel.set("bubble_offset", Vector2(-70, -260))


func _make_question(count: int) -> Dictionary:
	# The first lantern asks the new letters, the second those from before.
	var ask: Array = fresh if _round <= 3 else _pool.filter(func(id: String) -> bool: return not fresh.has(id))
	if ask.is_empty():
		ask = _pool
	var left: Array = ask.filter(func(id: String) -> bool: return not _asked.has(id))
	var right: String = str((left if not left.is_empty() else ask).pick_random())
	_asked.append(right)
	var all: Array = [right]
	for id: String in Mastery.confusable(right) + _shuffled(_pool):
		if all.size() < count and _pool.has(id) and not all.has(id):
			all.append(id)
	all.shuffle()
	return {"correct": right, "choices": all}


static func _shuffled(list: Array) -> Array:
	var out := list.duplicate()
	out.shuffle()
	return out


var _asked: Array[String] = []


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(-0.10, 0.0, 0.0)), Vector3((0.5 * (n - 1) - i) * 2.05, 1.02, 6.2))


func _medal_size() -> float:
	return 1.15


func _good(i: int) -> void:
	var lamp := _lamps[0 if _round <= 3 else 1]
	var from: Vector3 = (_marks[i]["node"] as Node3D).position + Vector3(0.0, 0.0, 0.3)
	var to: Vector3 = lamp["at"]
	stage.call("act", _hero, "Clap", 1.3)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var spark := place.call("add_glow", from, Vector2(1.3, 1.3), Color(1.0, 0.86, 0.45, 1.0)) as MeshInstance3D
	var fly := create_tween()
	fly.tween_interval(0.5)
	fly.tween_method(func(f: float) -> void: spark.position = from.lerp(to, f) + Vector3(0.0, 1.5 * sin(PI * f), 0.0), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		spark.queue_free()
		place.call("sparkle", to, 12)
		AudioManager.play_coin_sound())
	var was := float(lamp["lit"])
	fly.tween_method(func(k: float) -> void: burn(lamp, k), was, minf(1.0, was + 0.34), 0.6)
	fly.tween_interval(0.5)
	fly.tween_callback(_round_done)
