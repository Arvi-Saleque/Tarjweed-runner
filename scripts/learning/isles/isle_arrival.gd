extends "res://scripts/learning/stages/scene.gd"
## IsleArrival - the way into stage 3 (3.1): it begins where stage 2 ended, at night in the same boat, with the child, Doel, the blue book and one warm light in the
## mist. The night turns to morning, the mist goes, and the light is a lighthouse. About 24 seconds; » goes on.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const CoralIsle = preload("res://scripts/learning/isles/coral_isle.gd")
const LONG := 21.0
## The way of the boat: from far out to near the jetty.
const FROM := Vector3(3.0, 0.0, 46.0)
const TO := Vector3(-2.2, 0.0, 27.5)       # (the last piece one rows oneself: the run)
const NIGHT := {"top": Color("0B1638"), "low": Color("22305A"), "sun": Color("8FA6E8"), "sun_e": 0.28, "amb": Color(0.34, 0.42, 0.78), "amb_e": 0.50, "deep": Color("0A2145"), "shallow": Color("1D4272")}
const DAWN := {"top": Color("6C86D8"), "low": Color("FFC9B0"), "sun": Color("FFD2A8"), "sun_e": 0.9, "amb": Color(0.92, 0.82, 0.86), "amb_e": 0.85, "deep": Color("1F6A93"), "shallow": Color("7CC4CC")}

var stage: Control
var place: Node3D
var _boat: Node3D
var _water: ShaderMaterial
var _mist: Array[MeshInstance3D] = []
var _lamp: MeshInstance3D
var _stars: Node3D
var _day: Dictionary = {}
var _clouds: Material
var _sail := 0.0


func _build() -> void:
	stage = _stage()
	place = TownArea.new()
	place.pieces = 0
	place.setup(stage, "coral")
	var env: Environment = stage.env
	_day = {"top": stage._sky_material.sky_top_color, "low": stage._sky_material.sky_horizon_color, "sun": stage.sun.light_color, "sun_e": stage.sun.light_energy, "amb": env.ambient_light_color, "amb_e": env.ambient_light_energy, "deep": CoralIsle.DEEP, "shallow": CoralIsle.SHALLOW}
	_water = place.sea
	for entry: Array in stage._drifters:
		var cloud := entry[0] as MeshInstance3D
		if _clouds == null:
			_clouds = (cloud.material_override if cloud.material_override else cloud.get_active_material(0)).duplicate()
		cloud.material_override = _clouds
	_boat = Node3D.new()
	stage.world.add_child(_boat)
	var hull := place.put("town_rowboat", Vector3.ZERO, 1.0, 0.0, _boat) as Node3D
	hull.set("cast_shadow", GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	place.put("town_bluebook", Vector3(0.62, 0.74, -0.5), 0.72, 0.5, _boat)
	place.hero.reparent(_boat, false)
	place.hero.position = Vector3(-0.45, 0.34, 0.35)
	place.hero.rotation.y = PI - 0.18
	Stage3D.play_anim(place.hero, ["Sit"] as Array[String])
	place.set("_bored", 999.0)
	place.doel.reparent(_boat, false)
	place.doel.position = Vector3(-1.18, 1.12, -1.7)
	place.doel.rotation.y = PI * 0.5
	_stars = Node3D.new()
	stage.world.add_child(_stars)
	place.add_stars(_stars)
	for one: Array in [[-18.0, 2.2, 13.0, 34.0], [4.0, 1.8, 11.0, 40.0], [20.0, 2.4, 9.0, 32.0], [-34.0, 4.0, -20.0, 60.0], [10.0, 4.6, -22.0, 70.0]]:
		_mist.append(place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(one[3], 11.0), Color("C6D6EE"), false, null, 0.8))
	_lamp = place.add_glow(Vector3(-16.9, 8.1, -2.6), Vector2(7.0, 7.0), Color("FFC65A"), false, null, 1.0)
	_set_light(0.0)
	_go(0.0)


## 0 night, 1 dawn, 2 day.
func _set_light(f: float) -> void:
	var a := NIGHT if f < 1.0 else DAWN
	var b := DAWN if f < 1.0 else _day
	var u := fposmod(f, 1.0) if f < 2.0 else 1.0
	var env: Environment = stage.env
	stage._sky_material.sky_top_color = (a["top"] as Color).lerp(b["top"], u)
	for part: String in ["sky_horizon_color", "ground_horizon_color"]:
		stage._sky_material.set(part, (a["low"] as Color).lerp(b["low"], u))
	stage.sun.light_color = (a["sun"] as Color).lerp(b["sun"], u)
	stage.sun.light_energy = lerpf(a["sun_e"], b["sun_e"], u)
	env.ambient_light_color = (a["amb"] as Color).lerp(b["amb"], u)
	env.ambient_light_energy = lerpf(a["amb_e"], b["amb_e"], u)
	if _water:
		var deep := (a["deep"] as Color).lerp(b["deep"], u)
		var light := (a["shallow"] as Color).lerp(b["shallow"], u)
		_water.set_shader_parameter("deep", deep)
		_water.set_shader_parameter("middle", deep.lerp(light, 0.38))
		_water.set_shader_parameter("shallow", light)
		_water.set_shader_parameter("sky", stage._sky_material.sky_horizon_color)
	_stars.visible = f < 0.8
	(_clouds as BaseMaterial3D).albedo_color = Color("3A4672").lerp(Color("FFD9C4"), f) if f < 1.0 else Color("FFD9C4").lerp(Color.WHITE, u)
	for i in _mist.size():
		var gone := smoothstep(0.7, 1.8, f)
		_mist[i].visible = gone < 0.98
		_mist[i].scale = Vector3.ONE * (1.0 + 0.9 * gone)
		_fade(_mist[i], lerpf(0.34, 0.72, smoothstep(0.1, 1.0, f)) * (1.0 - gone))
	_fade(_lamp, 1.0 - 0.75 * smoothstep(0.9, 1.9, f))


func _fade(glow: MeshInstance3D, strong: float) -> void:
	var paint := glow.material_override
	if paint is ShaderMaterial:
		(paint as ShaderMaterial).set_shader_parameter("strong", strong)
	elif paint is StandardMaterial3D:
		(paint as StandardMaterial3D).albedo_color.a = strong


func _go(t: float) -> void:
	var f := smoothstep(0.0, 1.0, clampf(t / LONG, 0.0, 1.0))
	_boat.position = FROM.lerp(TO, f) + Vector3(0.0, -0.46 + 0.05 * sin(t * 1.3), 0.0)
	_boat.rotation = Vector3(0.012 * sin(t * 1.1), 0.12 + 0.05 * sin(t * 0.3), 0.02 * sin(t * 0.9))
	var up := smoothstep(0.35, 0.75, f)
	stage.call("look", _boat.to_global(Vector3(0.3, 2.9 + 1.6 * up, 5.4 + 1.8 * up)), _boat.to_global(Vector3(-0.6 - 1.4 * up, 2.0 + 0.4 * up, -12.0)), 44.0)


func _process(delta: float) -> void:
	super(delta)
	if _over:
		return
	_sail += delta
	_go(_sail)
	_set_light(2.0 * lerpf(clampf((_sail / LONG - 0.08) / 0.80, 0.0, 1.0), smoothstep(0.08, 0.88, _sail / LONG), 0.5))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1120, 420))
	_doel.set("bubble_offset", Vector2(-190, -200))
	_doel.call("set_bubble_width", 440.0)
	await _wait(8.6)
	await _say("c1_where", 3.4)
	await _wait(1.2)
	await _say("c1_light", 3.4)
	await _wait(1.0)
	await _say("c1_calls", 3.2)
	await _wait(0.6)
	_end(finished)
