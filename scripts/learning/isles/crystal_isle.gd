extends RefCounted
## CrystalIsle - inside the cave of blue crystals (3.23), as a quarter of TownArea ("crystal"): still water, golden mirrors that turn, crystals that light up when a beam meets them; at
## its end a way out between the roots of the giant tree. It is quiet and light enough there, never frightening.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.45
const EYE := [Vector3(0.0, 3.0, 7.6), Vector3(0.0, 1.9, -4.0), 50.0]
## The crystals that light up one after the other in the last game; the way out behind them.
const POINTS: Array[Vector3] = [Vector3(4.5, -0.4, -1.8), Vector3(-4.5, -0.4, -5.6), Vector3(4.2, -0.4, -9.6), Vector3(-2.9, 0.1, -17.6)]
const EXIT := Vector3(0.0, 0.0, -22.2)
const THINGS := [["village", "glow_cavern", 0.0, 0.0, 1.0, 0.0], ["village", "glow_roots", 0.0, -22.2, 1.0, 0.0]]
const SPOTS := [[Vector3(-4.0, 0.07, 2.4), 1.0]]
const FOLK := []
const NO_SHADOW := ["glow_cavern", "glow_roots"]
const GONE := [0.0]
const BLUE := Color("58C8FF")


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.call("set_mood", "evening")
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("2A2F74")
	sky.sky_horizon_color = Color("7A62BC")
	var env: Environment = stage.env
	env.ambient_light_color = Color(0.60, 0.74, 1.0)
	env.ambient_light_energy = 1.2
	stage.sun.light_color = Color("CFE4FF")
	stage.sun.light_energy = 0.5
	stage.sun.shadow_enabled = false
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -8.0), Vector2(40.0, 44.0), false, Color("0C4A86"), Color("39A8D8"), false) as MeshInstance3D).material_override
	for k in 14:                           # (the crystals of the walls shine softly by themselves)
		var side := 1.0 if k % 2 else -1.0
		place.add_glow(Vector3(side * 5.2, 0.9, 2.0 - 1.7 * k), Vector2(3.0, 3.4), BLUE, false, null, 0.32)
	place.own["points"] = []
	for k in POINTS.size():
		place.put("glow_crystal", POINTS[k], 1.0, k * 1.3)
	for k in int(place.state.get("points", POINTS.size() if Journey.is_passed("s3_l23") else 0)):
		light(place, k)


static func light(place: Node3D, k: int) -> void:
	var glow := place.add_glow(POINTS[k] + Vector3(0.0, 0.9, 0.5), Vector2(4.6, 4.6), Color("9BE8FF"), false, null, 0.95) as MeshInstance3D
	place.own["points"].append(glow)
	glow.scale = Vector3.ONE * 0.2
	place.add_glow(POINTS[k] + Vector3(0.0, 1.1, 0.7), Vector2(1.7, 1.9), Color("FFFFFF"), false, null, 0.8)      # (its heart is white)
	place.add_glow(Vector3(POINTS[k].x * 0.62, WATER + 0.05, POINTS[k].z + 1.3), Vector2(4.4, 5.6), Color("7FD8FF"), true, null, 0.55)      # (it lies on the water)
	place.add_glow(Vector3(signf(POINTS[k].x) * 5.6, 2.2, POINTS[k].z - 0.6), Vector2(4.4, 5.2), BLUE, false, null, 0.45)      # (and on the rock behind it)
	if place.is_inside_tree():
		glow.create_tween().tween_property(glow, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		glow.scale = Vector3.ONE
	if k == POINTS.size() - 1:             # (and with the last one the way out)
		place.add_glow(EXIT + Vector3(0.0, 1.6, -0.6), Vector2(5.4, 5.0), Color("FFD48A"), false, null, 0.95)


static func live(_place: Node3D, _t: float) -> void:
	pass


static func dots(_place: Node3D, _gone: float) -> void:
	pass
