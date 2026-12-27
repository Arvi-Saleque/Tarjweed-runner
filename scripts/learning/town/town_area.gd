extends "res://scripts/learning/activities/place_stage.gd"
## TownArea - one quarter of the town of books in 3D, with the places where its three or four levels stand.
## Each number stands beside the thing its level is about, so a child that cannot read knows it again.
## It answers the same questions as MapWorld (node_point, spot, walk_to ...), so the page of the map can use it.

signal arrived

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const HERO_SIZE := 1.62
const DOEL_SIZE := 2.9
const WALK := 3.4
const EYE := [Vector3(0.0, 4.9, 16.4), Vector3(0.0, 2.15, 0.0), 36.0]
const FOLK := {
	"port": [
		["book_elder", Vector3(-6.62, 0.10, -0.55), "stay", {"face": 24, "size": 1.5, "clips": ["talk", "wave", "look", "idle"]}, true],
		["craftsman", Vector3(-2.8, 0, -7.6), "stay", {"face": -30, "size": 1.42, "clips": ["fold", "look", "idle"]}, true],
		["visitor_man", Vector3(3.2, 0, -13.0), "route", {"path": [Vector3(1.4, 0, -11.0), Vector3(3.4, 0, -44.0)], "walk": "walk", "pause": [3.0, 8.0], "size": 1.42}, false],
		["visitor_woman", Vector3(3.9, 0, -9.0), "stay", {"face": 20, "size": 1.38, "clips": ["look", "idle"]}, false],
		["seagull", Vector3(9.4, 1.05, -2.6), "stay", {"size": 1.3, "clips": ["idle"]}, false],
	],
}
## [set, model, x, z, size, turn, (height)]
const THINGS := {
	"port": [
		["village", "town_quay", 0.0, 0.0, 1.0, 0.0],
		["village", "town_stall", -6.7, -0.7, 1.12, 0.42],
		["village", "town_house_a", -11.4, -5.4, 1.15, 0.62],
		["village", "town_house_b", -6.6, -10.4, 1.05, 0.34],
		["village", "town_house_a", -8.6, -19.0, 1.0, 0.40],
		["village", "town_arcade", -8.4, -28.0, 1.1, 0.45],
		["village", "town_house_b", 9.4, -30.0, 1.0, -0.40],
		["village", "town_gate", 7.3, -2.8, 0.90, -0.46],
		["village", "town_far", 1.2, -66.0, 0.47, 0.0],
		["village", "town_hills", 0.0, -92.0, 1.0, 0.0],
		["village", "town_box", -3.05, -1.0, 1.25, 0.40],
		["village", "town_box", -1.75, -1.75, 1.55, 0.10],
		["village", "town_box", -0.20, -1.25, 1.20, -0.35],
		["village", "town_pot", -4.05, 0.25, 0.90, 0.0],
		["village", "town_pot", -8.5, 3.3, 1.12, 0.5],
		["village", "town_pot", 4.35, -2.0, 0.95, 1.0],
		["village", "town_climber", -4.72, -1.55, 0.85, 0.42, 3.15],
		["village", "town_climber", -9.55, -1.05, 1.15, 0.62, 5.0],
		["village", "town_climber", 4.55, -2.95, 1.1, -0.46, 6.1],
		["village", "town_climber", -4.5, -8.0, 1.1, 0.34, 3.6],
		["village", "town_blooms", -10.6, 1.5, 1.25, 0.3],
		["village", "town_blooms", -3.4, -12.0, 1.3, 1.3],
		["village", "town_blooms", 4.6, -15.0, 1.2, 0.3],
		["village", "town_blooms", -3.0, -24.0, 1.6, 2.0],
		["village", "town_cypress", -4.6, -16.5, 1.3, 0.0],
		["village", "town_cypress", 5.8, -19.0, 1.2, 0.0],
		["village", "town_cypress", 6.9, -20.4, 1.45, 0.0],
		["village", "town_lamp", 3.2, -7.4, 1.0, 0.0],
		["nature", "tree_round", 5.6, -34.0, 1.5, 0.0],
		["nature", "tree_round", -15.0, -15.0, 1.6, 1.0],
		["nature", "coconut", 4.3, -8.6, 0.80, 2.0],
		["nature", "shade_tree", -10.6, 5.6, 0.9, 0.6],
	],
}
## Where a level's number stands (its foot), and on which side of it the hero waits.
const SPOTS := {
	"port": [[Vector3(-4.75, 0, 2.55), 1.0], [Vector3(-0.15, 0, 2.75), 1.0], [Vector3(4.85, 0, 1.75), -1.0]],
}

var area: String = "port"
var hero: Node3D
var eye_x: float = 0.0
var _at: int = 0
var _walk: Array = []     # [from, to, seconds gone, seconds]
var _bored: float = 5.0
var _boat: Node3D


func setup(new_stage: Control, which: String) -> void:
	stage = new_stage
	area = which
	stage.world.add_child(self)
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	stage.sun.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	stage.sun.light_color = Color("FFE9C2")
	for one: Array in THINGS[area]:
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], one[6] if one.size() > 6 else 0.0, one[3]), one[4], one[5], self) as Node3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if one[1] in ["town_far", "town_quay", "town_hills"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	call("_" + area)
	stage.call("add_clouds", 5, 26.0, -84.0)
	add_folk(FOLK[area])
	hero = stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], HERO_SIZE)
	doel = stage.call("add_doel", Vector3.ZERO, DOEL_SIZE)
	stage.call("add_blob_shadow", doel, 0.26, true)
	add_effects()
	stage.call("join_still", self)


func _port() -> void:
	surface = -0.52
	stage.call("add_water", Vector3(6.0, -0.52, -18.0), Vector2(150.0, 84.0), false, Color("0E7F96"), Color("49C4C0"), false)
	_boat = put("town_boat", Vector3(13.6, -0.50, -14.5), 1.30, 2.95)
	stage.call("bob", _boat, 0.05, 0.9)
	for one: Array in [[5.6, 6.3, 0.5], [6.6, 5.9, 0.42], [-6.8, 6.8, 0.5], [8.6, 4.9, 0.5]]:
		stage.call("add_nature", "lily", Vector3(one[0], -0.50, one[1]), one[2], one[0])


func ground(_x: float, _z: float) -> float:
	return 0.0


# --- what the page asks (as MapWorld) -----------------------------------------

func frame(box: Vector2) -> void:
	# A squarer screen sees as much from side to side, and more above and below.
	var wide := box.x / maxf(1.0, box.y)
	var fov := float(EYE[2])
	if wide < 16.0 / 9.0:
		fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov) * 0.5) * (16.0 / 9.0) / wide))
	stage.call("look", EYE[0], EYE[1], fov)


func count() -> int:
	return (SPOTS[area] as Array).size()


func node_point(i: int) -> Vector3:
	return SPOTS[area][i][0]


func spot(p: Vector3) -> Vector2:
	return stage.call("project", p)


func pixels(p: Vector3) -> float:
	return spot(p).distance_to(spot(p + Vector3(1.0, 0.0, 0.0)))


func hero_rect() -> Rect2:
	var foot := spot(hero.position)
	var tall := foot.y - spot(hero.position + Vector3(0, 1.95, 0)).y
	return Rect2(foot.x - tall * 0.24, foot.y - tall, tall * 0.48, tall)


func sees(_i: int) -> bool:
	return true


func half_view() -> float:
	return 100.0


func look_at_x(_x: float) -> void:
	pass


func glide(_x: float, _seconds: float) -> void:
	pass


func stop_glide() -> void:
	pass


func drag(_pixels: float) -> void:
	pass


func fling(_pixels: float) -> void:
	pass


func _side(i: int) -> float:
	return SPOTS[area][i][1]


func _stand(i: int) -> Vector3:
	return node_point(i) + Vector3(1.62 * _side(i), 0.0, 0.05)


func _perch(i: int) -> Vector3:
	return node_point(i) + Vector3(2.62 * _side(i), 0.02, 0.75)


func stand_at(i: int) -> void:
	_at = i
	_walk.clear()
	hero.position = _stand(i)
	hero.rotation.y = -0.35 * _side(i)
	doel.position = _perch(i)
	doel.rotation.y = PI if _side(i) > 0.0 else 0.0


func walk_to(i: int) -> void:
	var from := hero.position
	var to := _stand(i)
	_at = i
	if from.distance_to(to) < 0.05:
		arrived.emit()
		return
	_walk = [from, to, 0.0, clampf(from.distance_to(to) / WALK, 0.5, 2.4), doel.position, _perch(i)]
	Stage3D.play_anim(hero, ["Walk"] as Array[String])
	_bored = 6.0


func is_walking() -> bool:
	return not _walk.is_empty()


func cheer(clip: String, seconds: float) -> void:
	Stage3D.act(hero, clip, seconds, "Idle")
	Stage3D.act(doel, "WingCelebrate", seconds, "Idle")
	_bored = seconds + 5.0


func _process(delta: float) -> void:
	super(delta)
	if hero == null:
		return
	if not _walk.is_empty():
		_walk[2] = float(_walk[2]) + delta
		var u := clampf(float(_walk[2]) / float(_walk[3]), 0.0, 1.0)
		var from: Vector3 = _walk[0]
		var to: Vector3 = _walk[1]
		# In front of the numbers he passes, not through them.
		hero.position = from.lerp(to, u) + Vector3(0.0, 0.0, 1.0 * sin(PI * u))
		var way := to - from + Vector3(0.0, 0.0, PI * cos(PI * u))
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(way.x, way.z), minf(1.0, delta * 10.0))
		var e := u * u * (3.0 - 2.0 * u)
		doel.position = (_walk[4] as Vector3).lerp(_walk[5], e) + Vector3(0.0, 1.5 * sin(PI * e), 0.0)
		doel.rotation.y = 0.0 if to.x > from.x else PI
		if u >= 1.0:
			_walk.clear()
			Stage3D.play_anim(hero, ["Idle"] as Array[String])
			create_tween().tween_property(hero, "rotation:y", -0.35 * _side(_at), 0.3)
			doel.rotation.y = PI if _side(_at) > 0.0 else 0.0
			arrived.emit()
		return
	_bored -= delta
	if _bored <= 0.0:
		_bored = randf_range(7.0, 11.0)
		Stage3D.act(hero, "Wave" if randf() < 0.5 else "LookAround", 2.2, "Idle")
