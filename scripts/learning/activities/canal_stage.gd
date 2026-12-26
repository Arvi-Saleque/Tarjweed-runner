extends "res://scripts/learning/activities/pond_stage.gd"
## CanalStage - the canal of levels 1.5 and 1.6: a turquoise water between two green
## banks, a bamboo jetty with a boat, lotus and water hyacinth, homes under palms, and
## on the far side the bamboo that a bridge can be built of. On this side runs the
## cart's track, and the ants walk beside it.
##
## Water, land and light are made as those of the fishing pond (PondStage);
## tools/blender/canal reads the two tables below and paints the map. dusk() turns
## the afternoon into sunset (level 1.6).

const CANAL := "res://assets/premium/canal/"
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const TrackLook = preload("res://scripts/learning/activities/dot_board.gd")
const BAMBOO := Vector3(5.6, 0.20, -8.2)
const JETTY := Vector3(3.7, 0.0, 1.6)
const BOAT := Vector3(6.6, -0.10, 0.2)

## [set, model, x, z, size, turn, how wide its soft shadow is]
const CANAL_PLACES := [
	["village", "house_mud_a", -9.6, -12.6, 1.2, 0.35, 3.0],
	["village", "house_tin_a", 1.0, -14.2, 1.15, -0.05, 3.0],
	["village", "house_mud_b", 11.6, -13.0, 1.2, -0.40, 3.0],
	["village", "haystack", -13.6, -10.4, 1.15, 0.0, 1.5],
	["village", "fence", -5.4, -9.4, 1.0, 0.05, 0.7],
	["village", "fence", -2.9, -9.3, 1.0, -0.02, 0.7],
	["nature", "mango", -8.6, 7.6, 1.5, 0.5, 3.0],
	["nature", "mango", 7.6, -16.4, 1.5, 0.4, 2.7],
	["nature", "krishnachura", -4.4, -15.6, 1.45, 2.4, 2.7],
	["nature", "jackfruit", 15.4, -15.4, 1.45, 1.0, 2.4],
	["nature", "banana", 8.7, -11.2, 1.25, 0.3, 1.4],
	["nature", "banana", 2.0, -10.8, 1.15, 1.9, 1.4],
	["nature", "banana", -6.8, -11.0, 1.15, 0.9, 1.4],
	["nature", "coconut", -11.6, -8.8, 1.15, 2.6, 1.5],
	["nature", "coconut_b", 4.4, -12.6, 1.25, 0.2, 1.5],
	["nature", "coconut", 13.6, -9.8, 1.15, 2.9, 1.5],
	["nature", "bamboo", 17.6, -10.6, 1.4, 0.5, 2.0],
	["nature", "bamboo", -17.8, -9.0, 1.4, 1.7, 2.0],
	["nature", "bush_pink", 2.6, -8.3, 1.0, 0.7, 1.0],
	["nature", "bush_hibiscus", 9.3, -8.5, 1.0, 1.2, 1.0],
	["nature", "bush_pink", -3.8, -8.1, 0.95, 2.1, 1.0],
	["nature", "bush", -8.4, -8.3, 1.1, 0.2, 1.1],
	["nature", "bush_pink", 12.4, -8.2, 1.05, 1.4, 1.0],
	["nature", "bush_pink", -7.4, 4.4, 0.95, 0.7, 1.0],
	["nature", "bush_hibiscus", 10.2, 4.6, 1.0, 1.2, 1.0],
	["nature", "fern", 7.6, 3.9, 0.9, 0.4, 0.5],
	["nature", "taro", -5.9, 3.7, 0.9, 1.3, 0.6],
	["nature", "rock_a", 1.7, 3.5, 0.55, 0.4, 0.5],
	["nature", "rock_b", -4.3, 3.6, 0.45, 1.4, 0.4],
]
## [[[x, z], ...], half width]
const CANAL_PATHS := [
	[[[-16.0, 7.0], [-6.0, 6.3], [0.0, 5.9], [6.0, 5.5], [16.0, 5.9]], 1.0],
	[[[3.7, 5.4], [3.7, 3.0]], 0.7],
	[[[-10.0, -10.6], [-4.0, -10.2], [2.0, -11.6]], 0.6],
	[[[2.0, -11.6], [5.6, -8.4], [10.4, -10.8]], 1.0],
]
## Green things in or on the water: [model, x, z, size, turn].
const CANAL_AFLOAT := [
	["reed", -7.2, -5.5, 0.9, 0.3], ["reed", -5.6, -5.8, 0.8, 1.4], ["reed", 0.6, -5.7, 0.8, 2.0], ["reed", 10.2, -5.5, 0.9, 0.9], ["reed", -8.6, 1.7, 0.8, 0.1], ["reed", 9.4, 1.9, 0.8, 2.6],
	["hyacinth", -7.9, -4.6, 0.95, 0.2], ["hyacinth", 11.4, -4.4, 1.0, 1.4], ["hyacinth", -9.6, 0.8, 0.9, 2.2], ["hyacinth", 8.9, -4.9, 0.8, 0.7],
]
const CANAL_LILIES := [
	["lotus", -4.6, -3.4, 1.0, 0.0], ["lotus", 1.9, -4.3, 1.0, 1.1], ["lily", 3.4, -3.6, 0.95, 2.4], ["lily", -6.4, -2.2, 0.9, 3.0], ["lotus", 8.0, -2.6, 0.95, 0.6],
	["lily", -2.0, -4.8, 0.9, 0.4], ["lotus", -7.0, 0.2, 0.9, 1.2], ["lily", 9.6, -1.4, 0.9, 2.0],
]
const CANAL_FOLK := [
	["egret", Vector3(-6.4, -0.05, -5.2), "perch", {"size": 1.25, "spots": [Vector3(-6.4, -0.05, -5.2), Vector3(10.6, -0.05, -4.9), Vector3(-9.0, -0.05, 1.4)], "rest": [9.0, 18.0], "glides": 0.6, "beat": 0.6, "pace": 2.6, "clips": ["eat", "idle", "eat"]}, true],
	["mother", Vector3(-7.4, 0.35, -11.0), "stay", {"face": 25, "size": 1.1, "clips": ["fold", "fold", "look"]}, false],
	["goat", Vector3(-1.0, 0.25, -10.6), "roam", {"round": 0.8, "hungry": 0.9}, false],
]
const CANAL_VIEW := [Vector3(-0.6, 2.75, 10.6), Vector3(0.6, 0.95, -3.0), 42.0]

var bamboo: Array[Node3D] = []
var boat: Node3D
var ants: Node3D
var _fish: Array = []           # [node, middle, round, pace, lag]
var _dusk: float = 0.0


static func build(into: Control) -> Node3D:
	var canal := new() as Node3D
	canal.name = "Canal"
	canal.set("stage", into)
	into.world.add_child(canal)
	canal.call("_fill")
	return canal


static func near_shore(x: float) -> float:
	return 2.5 + 0.45 * sin(0.33 * x + 0.5) + 0.20 * sin(0.85 * x + 1.0)


func ground(_x: float, z: float) -> float:
	return 0.20 + 0.50 * smoothstep(-9.0, -14.0, z)


func _fill() -> void:
	view = CANAL_VIEW
	view_in = [Vector3(-3.4, 1.9, 9.0), Vector3(-2.2, 1.0, 1.0), 42.0]
	surface = WATER_Y
	doel_home = Vector3(-1.75, 0.20, 4.5)
	doel_size = 2.4
	doel_turn = -0.5
	fly_spots = [Vector3(-4.4, 0.7, -2.6), Vector3(2.0, 0.8, -3.6), Vector3(0.4, 0.9, 2.4), Vector3(7.6, 0.8, -2.0), Vector3(-6.0, 1.0, 2.6)]
	morning("morning")
	stage.sun.light_color = Color("FFEAC4")
	var look := land_material()
	look.set_shader_parameter("map", load(CANAL + "T_CanalMap.png"))
	part("canal_land", look, Vector3.ZERO, self, CANAL).name = "Land"
	_water = made(WATER_SHADER.replace("uniform float still", "uniform float dusk = 0.0;\nuniform float night = 0.0;\nuniform float still").replace("	ALBEDO = mix(c, vec3(0.96", """	// Sunset: the water takes the sky's colours, and a road of light lies on it.
	vec3 late = mix(vec3(0.20, 0.28, 0.42), vec3(0.98, 0.58, 0.36), smoothstep(2.0, -7.0, wp.z)) * (0.75 + 0.5 * dot(c, vec3(0.333)));
	float road = smoothstep(2.6, 0.0, abs(wp.x - 1.5 + wave * 5.0)) * smoothstep(-0.10, 0.25, wave);
	c = mix(c, late + vec3(0.75, 0.50, 0.22) * road, dusk * 0.86);
	cover = mix(cover, max(cover, 0.80), dusk);
	// Night: deep blue, the moon's road, and what is warm on the banks lies in it as streaks.
	float moon = smoothstep(1.7, 0.0, abs(wp.x - 6.5 + wave * 4.0)) * smoothstep(-0.05, 0.25, wave);
	c = mix(c, vec3(0.03, 0.10, 0.20) + vec3(0.02, 0.07, 0.10) * (0.5 + wave) + vec3(0.55, 0.66, 0.70) * moon * 0.55, night * 0.92);
	cover = mix(cover, 0.90, night);
	ALBEDO = mix(c, vec3(0.96"""))
	_water.set_shader_parameter("map", load(CANAL + "T_CanalMap.png"))
	_water.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	if ResourceLoader.exists(CANAL + "T_CanalMirror.png"):
		_water.set_shader_parameter("mirror", load(CANAL + "T_CanalMirror.png"))
	_water.set_shader_parameter("box", BOX)
	_water.set_shader_parameter("rich", 0.0 if _low else 1.0)
	_see()
	stage.resized.connect(_see)
	part("canal_water", _water, Vector3(0.0, WATER_Y, 0.0), self, CANAL).name = "Water"
	add_places(CANAL_PLACES)
	for one: Array in CANAL_AFLOAT:
		(stage.call("add_nature", one[0], Vector3(one[1], WATER_Y - (0.25 if one[0] == "reed" else 0.0), one[2]), one[3], one[4]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	put("jetty", JETTY, 1.0, 0.0)
	add_grass(110, Vector2(3.2, 7.4), Vector2(-9.6, -7.0), 10.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 5, 13.0, -48.0)
	stage.call("join_still")
	for k in 3:   # the bamboo across the water
		var heap := put("bamboo_stack", BAMBOO + [Vector3.ZERO, Vector3(-0.3, 0.0, -1.95), Vector3(-5.2, 0.0, 0.2)][k], 1.0, 0.04 * (k - 1), self)
		bamboo.append(heap)
	boat = put("nouka", BOAT, 0.62, PI * 0.5 + 0.1, self)
	for one: Array in CANAL_LILIES:
		var pad: Node3D
		if one[0] == "lotus":
			pad = part("lotus", plain(), Vector3(one[1], WATER_Y + 0.01, one[2]), self, DIR)
			pad.rotation.y = one[4]
			pad.scale = Vector3.ONE * float(one[3])
		else:
			pad = stage.call("add_nature", one[0], Vector3(one[1], WATER_Y + 0.01, one[2]), one[3], one[4], self)
		pad.set_meta("home", pad.position)
		lilies.append(pad)
	_track()
	_folk()
	add_effects()
	for k in (2 if _low else 5):
		var fish := add_fish(FISH[k % FISH.size()], self, 0.34)
		_fish.append([fish, Vector3([-2.4, 1.6, 5.0, -4.8, 0.2][k], WATER_Y - 0.22 - 0.05 * k, [0.4, -0.8, -1.8, -1.6, 1.2][k]), 1.3 + 0.25 * k, 0.55 + 0.07 * k, 1.7 * k])


## The cart's two ruts on this bank.
func _track() -> void:
	var strip := PlaneMesh.new()
	strip.size = Vector2(1.7, 24.0)
	var node := MeshInstance3D.new()
	node.name = "Track"
	node.mesh = strip
	node.material_override = TrackLook.TRACK_LOOK()
	(node.material_override as ShaderMaterial).set_shader_parameter("bars", 100.0)
	(node.material_override as ShaderMaterial).set_shader_parameter("strong", 0.42)
	node.position = Vector3(2.0, 0.245, 5.80)
	node.rotation.y = PI * 0.5 + 0.045
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _folk() -> void:
	add_folk(CANAL_FOLK)
	StageLife.ducks(life, Vector3(-3.2, WATER_Y + 0.02, -4.2), 1.6, 0.45, 1 if _low else 3, 1.15)
	for k in (1 if _low else 2):
		life.call("add", "butterfly", Vector3(-6.4, 1.0, 4.4), "flit", {"size": 0.9, "tint": [Color("FFD25A"), Color("FF9FC4")][k],
			"flowers": [Vector3(-7.0, 1.0, 4.4), Vector3(9.6, 1.0, 4.6), Vector3(1.6, 0.6, 4.2), Vector3(-3.0, 0.7, 5.0)]})
	# The ants walk beside the ruts, as they did yesterday.
	for k in (4 if _low else 8):
		var row: Array[Vector3] = [Vector3(-7.5, 0.24, 7.35), Vector3(-3.0, 0.24, 6.95), Vector3(1.0, 0.24, 6.75), Vector3(5.0, 0.24, 6.45), Vector3(8.5, 0.24, 6.55)]
		life.call("add", "ant", row[0], "route", {"path": row, "walk": "walk", "lag": 2.0 + 0.5 * k, "pause": [0.0, 0.1], "size": 0.17, "tempo": 1.5, "far": false})
	life.call("ready_up")
	add_dragonflies(1 if _low else 3)


## 0 the afternoon .. 1 the sun is going down.
func dusk(k: float) -> void:
	_dusk = clampf(k, 0.0, 1.0)
	stage.call("set_mood", "morning")
	stage.call("set_mood", "evening", _dusk)
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0010
	_water.set_shader_parameter("dusk", _dusk)


## 0 sunset .. 1 night: moon, stars, warm windows. (Whoever comes after this stands in a soft light of their own.)
func night(k: float) -> void:
	k = clampf(k, 0.0, 1.0)
	dusk(1.0)
	stage.call("set_mood", "night", k)
	stage.env.ambient_light_color = stage.env.ambient_light_color.lerp(Color(0.46, 0.54, 0.80), k * 0.8)
	stage.sun.light_energy = lerpf(0.85, 0.42, k)
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0010
	_water.set_shader_parameter("night", k)
	for one: Array in stage.get("_drifters"):
		(one[0] as Node3D).visible = k < 0.35
	if _lights == null:
		_light_up()
	_lights.visible = k > 0.05
	for glow: GeometryInstance3D in _lights.get_children():
		glow.transparency = 0.0
		if glow.material_override is ShaderMaterial and glow.has_meta("strong"):
			(glow.material_override as ShaderMaterial).set_shader_parameter("strong", float(glow.get_meta("strong")) * k)


const GLOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
uniform vec4 color : source_color = vec4(1.0);
uniform float strong = 1.0;
uniform float disc = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float halo = pow(clamp(1.0 - r, 0.0, 1.0), 2.0);
	float bow = smoothstep(0.34, 0.31, r) * smoothstep(0.30, 0.33, length(p - vec2(-0.14, -0.07)));   // the crescent
	ALBEDO = color.rgb;
	ALPHA = clamp((halo * color.a + disc * bow) * strong, 0.0, 1.0);
}
"""
var _lights: Node3D


## A warm (or pale) light that needs no lamp. flat: it lies on the ground or the water.
func add_glow(at: Vector3, size: Vector2, color: Color, flat: bool = false, parent: Node3D = null, strong: float = 1.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	node.mesh = quad
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if flat:
		node.rotation.x = -PI * 0.5
	var look := made(GLOW_SHADER)
	look.set_shader_parameter("color", color)
	look.set_shader_parameter("strong", strong)
	look.render_priority = 3
	node.material_override = look
	node.set_meta("strong", strong)
	(parent if parent else self).add_child(node)
	return node


func _light_up() -> void:
	_lights = Node3D.new()
	_lights.name = "Lights"
	add_child(_lights)
	add_glow(Vector3(9.5, 11.6, -40.0), Vector2(9.0, 9.0), Color(1.0, 0.96, 0.80, 0.42), false, _lights).material_override.set_shader_parameter("disc", 1.0)
	var warm := Color(1.0, 0.70, 0.30, 0.95)
	for one: Array in CANAL_PLACES:
		var name_ := str(one[1])
		if not name_.begins_with("house"):
			continue
		var hut := Transform3D(Basis(Vector3.UP, one[5]).scaled(Vector3.ONE * float(one[4])), Vector3(one[2], ground(one[2], one[3]), one[3]))
		if PremiumMeshes.WINDOWS.has(name_):
			add_glow(hut * (PremiumMeshes.WINDOWS[name_] as Vector3) + Vector3(0.0, 0.0, 0.2), Vector2(1.8, 1.8), warm, false, _lights)
		add_glow(hut * Vector3(0.0, 1.5, 2.2), Vector2(5.2, 3.6), Color(1.0, 0.62, 0.25, 0.34), false, _lights)
		add_glow(Vector3(one[2], WATER_Y + 0.03, -4.4), Vector2(1.0, 4.4), Color(1.0, 0.66, 0.28, 0.55), true, _lights)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = model("star", "res://assets/premium/places/")
	mm.instance_count = 70
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 70:
		mm.set_instance_transform(k, Transform3D(Basis(Vector3.BACK, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.2, 0.5)), Vector3(rng.randf_range(-40, 40), rng.randf_range(9, 25), -42.0)))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stars.set_meta("strong", 1.0)
	stars.material_override = made("""
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, blend_add, depth_draw_never;
uniform float strong = 1.0;
varying flat float own;
void vertex() { own = float(INSTANCE_ID); }
void fragment() { ALBEDO = vec3(1.0, 0.97, 0.80) * (0.72 + 0.28 * sin(TIME * 1.3 + own * 2.4)); ALPHA = strong; }
""")
	_lights.add_child(stars)


## Fireflies that hang in the air and glow, all one draw. Move them by moving the node or `spots`.
func add_glows(spots: Array, size: float = 0.55) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	mm.mesh = quad
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, Transform3D(Basis(), spots[i]))
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), 1.0))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-20, -3, -20), Vector3(40, 12, 40))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var look := made("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
varying flat vec4 own;
void vertex() {
	own = INSTANCE_CUSTOM;
	vec3 to = MODEL_MATRIX[3].xyz + vec3(0.16 * sin(TIME * (0.5 + own.x) + own.y * 6.28), 0.12 * sin(TIME * (0.8 + own.y) + own.z * 6.28), 0.10 * cos(TIME * (0.6 + own.z)));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(to, 1.0));
}
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float beat = 0.62 + 0.38 * sin(TIME * (1.6 + own.x) + own.y * 6.28);
	ALBEDO = mix(vec3(1.0, 0.80, 0.25), vec3(1.0, 1.0, 0.85), smoothstep(0.22, 0.05, r));
	ALPHA = clamp(pow(max(0.0, 1.0 - r), 2.4) * 0.9 * beat + smoothstep(0.16, 0.08, r), 0.0, 1.0);
}
""")
	look.render_priority = 4
	node.material_override = look
	add_child(node)
	return node


func send_away(kind: String) -> void:
	for one: Dictionary in life.get("list"):
		if one["kind"] == kind:
			one["pos"] = Vector3(0.0, -60.0, 0.0)
			one["live"] = func(_one: Dictionary, _delta: float) -> void: pass


## The bamboo maker of the village (gamcha and lungi). face: degrees.
func add_maker(at: Vector3, face: float, clips: Array = ["talk", "idle", "wave"]) -> Dictionary:
	life.call("add", "boatman", at, "stay", {"face": face, "size": 1.12, "clips": clips})
	life.call("ready_up")
	return (life.get("list") as Array)[-1]


func _process(delta: float) -> void:
	super._process(delta)
	for one: Array in _fish:
		var a: float = _t * float(one[3]) + float(one[4])
		var fish: Node3D = one[0]
		fish.position = (one[1] as Vector3) + Vector3(cos(a) * float(one[2]) * 1.5, 0.0, sin(a) * float(one[2]) * 0.6)
		fish.rotation.y = atan2(-sin(a) * 1.5, cos(a) * 0.6)
		(fish.get_meta("look") as ShaderMaterial).set_shader_parameter("beat", _t * 7.0 + float(one[4]))
	if boat:
		boat.position.y = BOAT.y + 0.03 * sin(_t * 1.3)
		boat.rotation.z = 0.02 * sin(_t * 1.1)
	for i in lilies.size():
		lilies[i].position.y = WATER_Y + 0.01 + 0.012 * sin(_t * 1.2 + i * 1.7)
