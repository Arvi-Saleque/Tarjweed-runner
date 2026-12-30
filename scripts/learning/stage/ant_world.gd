extends Node3D
## AntWorld - the yard as an ant sees it (stage 1): grass as tall as trees, drops
## of dew like glass balls, the ants on their way home with grains of sugar.
##
## The light and the soft shadows were worked out beforehand in Blender
## (tools/blender/ant/world.py) and lie in the pictures and corner colours, so
## the place needs no lamp and no shadow of its own. What is far is a
## painted, out-of-focus picture: the renderer of phones has no depth of field. One metre here is half a centimetre.
##
##   var ants := AntWorld.new(); stage.world.add_child(ants); ants.fill(stage)
##   ants.friend      the ant of the story (an Animals dictionary)
##   ants.kind = "valley" before fill(): the valley of the ants (Quran 27:18), no trace of people in it
##   ants.height(x, z) how high the ground lies there

const Animals = preload("res://scripts/world/animals.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const DIR := "res://assets/premium/ant/"
const MIST := Color("cdeb9a")

const LAND := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mist : source_color;
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(paint, UV).rgb;
	float g = texture(grain, at.xz * 0.42).r * 0.6 + texture(grain, at.zx * 1.35).r * 0.4;
	float near = 1.0 - smoothstep(4.0, 15.0, -VERTEX.z);
	c *= mix(1.0, 0.72 + 0.56 * g, near);
	ALBEDO = mix(c, mist, smoothstep(9.0, 30.0, -VERTEX.z) * 0.75);
}
"""
const GREEN := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 mist : source_color;
// What stands nearer to the eye than this (z) is not there: games lay their things in front.
uniform float front = 99.0;
varying vec3 tint;
void vertex() {
	// COLOR.a: how far the wind moves this point (0 at the root).
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 1.1;
	float gust = 0.6 + 0.4 * sin(t * 0.35 + p.x * 0.10);
	VERTEX.x += COLOR.a * gust * (0.20 * sin(t + p.x * 0.35 + p.z * 0.25) + 0.05 * sin(t * 2.7 + p.x * 1.7));
	VERTEX.z += COLOR.a * gust * 0.12 * sin(t * 0.8 + p.x * 0.5);
	VERTEX.y -= step(front, p.z) * step(0.001, COLOR.a + step(0.42, p.y)) * 40.0;   // (pebbles stay: under them the earth is dark)
	tint = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
}
void fragment() { ALBEDO = mix(tint, mist, smoothstep(9.0, 30.0, -VERTEX.z) * 0.72); }
"""
## Dew: the world upside down in it, a bright rim and the sun as a spark.
const DEW := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform vec3 sun;
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.0 - max(0.0, n.z);
	vec3 l = normalize((VIEW_MATRIX * vec4(-sun, 0.0)).xyz);
	float spark = smoothstep(0.93, 0.965, dot(n, normalize(l + vec3(0.0, 0.0, 1.0))));
	float glow = smoothstep(0.1, 1.0, dot(n.xy, -normalize(l.xy)) * 0.5 + 0.5) * (0.35 + 0.65 * edge);
	vec3 c = mix(vec3(0.62, 0.80, 0.46), vec3(0.93, 1.0, 0.86), glow);
	ALBEDO = mix(c, vec3(1.0), spark);
	ALPHA = clamp(0.20 + 0.45 * glow + 0.55 * pow(edge, 2.5) + spark, 0.0, 1.0);
}
"""
## Sugar: clear and white; now and then one of its many sides flashes.
const SUGAR := """
shader_type spatial;
render_mode unshaded;
uniform vec3 sun;
varying vec3 way;
void vertex() { way = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float lit = dot(way, -sun) * 0.5 + 0.5;
	float through = pow(max(0.0, dot(way, sun)), 2.0) * 0.35;
	float side = fract(sin(dot(floor(way * 9.0), vec3(12.99, 78.23, 37.72))) * 43758.5);
	float flash = step(0.80, side) * pow(max(0.0, sin(TIME * 1.6 + side * 60.0)), 12.0);
	ALBEDO = mix(vec3(0.66, 0.73, 0.82), vec3(1.0, 0.985, 0.95), clamp(lit * 1.15 + through, 0.0, 1.0)) + vec3(0.5) * flash;
}
"""

const KINDS := {"yard": {"plan": "ant_world", "land": "ant_land", "green": "ant_green", "paint": "T_Land.jpg", "far": "T_Far.png", "mist": "cdeb9a"},
	"valley": {"plan": "valley", "land": "valley_land", "green": "valley_green", "paint": "T_ValleyLand.jpg", "far": "T_ValleyFar.png", "mist": "f1e6c4"}}

var kind: String = "yard"
var doors: Array[Vector3] = []
var _heights := PackedFloat32Array()
var _low := Vector2.ZERO
var _step: float = 0.5
var _wide: int = 1
var animals: Animals
var friend: Dictionary = {}
var way: Array[Vector3] = []
var door := Vector3.ZERO
var _sun := Vector3(0.6, -0.7, 0.4)
var _sugar: MultiMeshInstance3D
var _carriers: Array[Dictionary] = []
var _walkers: Array[Dictionary] = []     # those that walk() leads
var _motes: MultiMeshInstance3D
var _t: float = 0.0


## stage: the Stage3D it stands in (its sky, sun and mist are set to this place).
func fill(stage: Control, ants: int = 12) -> void:
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + str(KINDS[kind]["plan"]) + ".json"))
	for p: Array in plan["way"]:
		way.append(Vector3(p[0], p[1], p[2]))
	door = _v(plan["door"])
	for d: Array in plan["doors"]:
		doors.append(_v(d))
	_heights = PackedFloat32Array(plan["heights"])
	_low = Vector2(plan["low"][0], plan["low"][1])
	_step = plan["step"]
	_wide = int(plan["wide"])
	var mist := Color(str(KINDS[kind]["mist"]))
	_sun = _v(plan["sun"]).normalized()
	_light(stage)
	_still(KINDS[kind]["land"], _paint(LAND, {"paint": load(DIR + str(KINDS[kind]["paint"])), "grain": _grain(), "mist": mist}))
	_still(KINDS[kind]["green"], _paint(GREEN, {"mist": mist}))
	_round_about()
	if not (plan["drops"] as Array).is_empty():
		_dew(plan["drops"])
	animals = Animals.new()
	animals.painted_shadows = true
	add_child(animals)
	if ants > 0:
		_ants(ants)
	else:
		var none: Array[Transform3D] = []
		_sugar = _many(_grain_of_sugar(), sugar_look(_sun), none)
	_dust()


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## Only the ants are lit by the stage's sun: the same way as the painted light.
func _light(stage: Control) -> void:
	var sun: DirectionalLight3D = stage.sun
	sun.basis = Basis.looking_at(_sun, Vector3.UP)
	sun.light_color = Color("ffe6bd")
	sun.light_energy = 1.5
	sun.shadow_enabled = false
	var env: Environment = stage.env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(str(KINDS[kind]["mist"]))
	env.ambient_light_color = Color("f0f0da")
	env.ambient_light_energy = 0.86
	env.fog_enabled = false
	# The colours were settled when the light was painted: nothing may wash them out again.
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR


static func sugar_look(sun: Vector3) -> ShaderMaterial:
	return _paint(SUGAR, {"sun": sun})


static func _paint(code: String, more: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = code
	for key: String in more:
		material.set_shader_parameter(key, more[key])
	return material


func _still(file: String, material: Material) -> void:
	if GraphicsSettings.get_level() == "low" and ResourceLoader.exists(DIR + file + "_low.glb"):
		file += "_low"
	var root := (load(DIR + file + ".glb") as PackedScene).instantiate()
	var node := MeshInstance3D.new()
	node.mesh = (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	root.free()
	node.name = file.trim_suffix("_low").to_pascal_case()      # (the games look for it by its name)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Fine soil for the ground right before the eye, where the big picture is too coarse.
func _grain() -> Texture2D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.045
	noise.fractal_octaves = 4
	var image := noise.get_seamless_image(256, 256)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## The meadow behind, bent round the place, so that the eye may turn. The picture goes to and fro.
func _round_about() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 30
	for i in STEPS + 1:
		var f := float(i) / STEPS
		var a := lerpf(-2.05, 2.05, f)
		var u := pingpong(f * 2.4 + 1.3, 1.0)
		for high: float in [-3.5, 21.5]:
			tool.set_uv(Vector2(u, 0.995 if high < 0.0 else 0.005))
			tool.add_vertex(Vector3(sin(a) * 25.0, high, 4.0 - cos(a) * 25.0))
	for i in STEPS:
		for k: int in [0, 1, 2, 2, 1, 3]:
			tool.add_index(i * 2 + k)
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_texture = load(DIR + str(KINDS[kind]["far"]))
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	node.material_override = look
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _many(mesh: Mesh, material: Material, places: Array[Transform3D]) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.mesh = mesh
	node.multimesh.instance_count = places.size()
	for i in places.size():
		node.multimesh.set_instance_transform(i, places[i])
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 16, 32))
	add_child(node)
	return node


func _dew(drops: Array) -> void:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 1.8
	ball.radial_segments = 20
	ball.rings = 10
	var places: Array[Transform3D] = []
	for d: Array in drops:
		places.append(Transform3D(Basis.from_scale(Vector3.ONE * float(d[3])), _v(d)))
	_drops = _many(ball, _paint(DEW, {"sun": _sun}), places)


## A grain of sugar is a heap of small clear cubes that have grown together.
static func _grain_of_sugar() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var box := BoxMesh.new()
	var tool := SurfaceTool.new()
	for i in 15:
		var a := i * 2.39996
		var up := 1.0 - 2.0 * (i + 0.5) / 15.0
		var out := Vector3(cos(a) * sqrt(1.0 - up * up), up * 0.72, sin(a) * sqrt(1.0 - up * up)) * 0.27
		var size := Vector3(rng.randf_range(0.30, 0.46), rng.randf_range(0.30, 0.44), rng.randf_range(0.30, 0.46))
		tool.append_from(box, 0, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * 1.5).scaled_local(size), out))
	return tool.commit()


func _ants(count: int) -> void:
	var home: Array[Vector3] = way.duplicate()
	home.append(door + Vector3(0.0, -0.18, 0.05))
	home.append(door + Vector3(0.12, -0.20, -0.75))
	for i in count:
		var aside := Vector3(0.0, 0.0, (i % 3 - 1) * 0.16)
		var path: Array[Vector3] = []
		for p in home:
			path.append(p + aside * clampf(p.distance_to(door) - 1.0, 0.0, 1.0))
		var clip := "carry"
		var size: float = [1.0, 0.92, 0.86][i % 3]   # (the small ones step faster: nobody runs into anybody)
		var ant := animals.add("ant", path[0], "route", {"path": path, "walk": clip, "pause": [0.4, 0.4], "tempo": 1.7 / size, "size": size, "far": GraphicsSettings.get_level() != "high"})
		# When the child looks for the first time, the row is already long.
		var along := (float(i) + 0.3) * 1.85
		var k := 1
		while k < path.size() - 1 and along > path[k - 1].distance_to(path[k]):
			along -= path[k - 1].distance_to(path[k])
			k += 1
		ant["going"] = true
		ant["index"] = k
		ant["pos"] = path[k - 1].move_toward(path[k], along)
		animals._turn_to(ant, path[k], 1.0, 100.0)
		animals.play(ant, clip)
		if i % 3 != 2:
			_carriers.append(ant)
	friend = animals.add("ant", Vector3(-1.2, 0.0, 1.7), "stay", {"clips": ["hold"], "first": "hold", "yaw": 0.25, "size": 1.35})
	friend["pos"] = Vector3(-1.2, height(-1.2, 1.7), 1.7)
	_carriers.append(friend)
	animals.ready_up()
	var none: Array[Transform3D] = []
	for one in _carriers:
		none.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	# A few grains lie on the path, where the bag of the fair's cart has dropped them.
	for spot: Array in [[-3.6, 0.55, 0.42, 0.4], [-2.6, 2.6, 0.34, 1.3], [-6.4, 0.2, 0.46, 2.0], [3.9, 1.1, 0.36, 0.9]]:
		none.append(Transform3D(Basis.from_euler(Vector3(0.2, spot[3], 0.1)).scaled(Vector3.ONE * float(spot[2])), Vector3(spot[0], height(spot[0], spot[1]) + float(spot[2]) * 0.34, spot[1])))
	_sugar = _many(_grain_of_sugar(), sugar_look(_sun), none)
	_loose_from = _carriers.size()


## Grass, leaves and pebbles in front of this line make room for a game, dew too.
func clear_front(z: float) -> void:
	for node in get_children():
		if node is MeshInstance3D and str(node.name).ends_with("Green"):
			((node as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("front", z)
	if _drops:
		for i in _drops.multimesh.instance_count:
			var at := _drops.multimesh.get_instance_transform(i)
			if at.origin.z > z:
				at.origin.y -= 40.0
				_drops.multimesh.set_instance_transform(i, at)


var _drops: MultiMeshInstance3D


## How high the ground is there (from the plan's own table).
func height(x: float, z: float) -> float:
	var u := clampf((x - _low.x) / _step, 0.0, float(_wide - 2))
	var v := clampf((z - _low.y) / _step, 0.0, float(_heights.size() / _wide - 2))
	var i := int(u)
	var j := int(v)
	var a := lerpf(_heights[j * _wide + i], _heights[j * _wide + i + 1], u - i)
	var b := lerpf(_heights[(j + 1) * _wide + i], _heights[(j + 1) * _wide + i + 1], u - i)
	return lerpf(a, b, v - j)


func on_ground(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)


## Somebody more to be moved by a game: it stays where it is put (walk() leads it).
func add_ant(at: Vector3, size: float = 1.0, yaw: float = 0.0, clip: String = "idle", sugar: bool = false) -> Dictionary:
	var ant := animals.add("ant", at, "stay", {"clips": [clip], "first": clip, "yaw": yaw, "size": size, "far": false})
	ant["pos"] = on_ground(at.x, at.z)
	ant["live"] = _led.bind()
	ant["way"] = []
	ant["rest"] = clip
	_walkers.append(ant)
	if sugar:
		_carriers.append(ant)
		_more_sugar()
	return ant


func _more_sugar() -> void:
	var mm := _sugar.multimesh
	var keep: Array[Transform3D] = []
	for i in range(mini(_loose_from, mm.instance_count), mm.instance_count):
		keep.append(mm.get_instance_transform(i))
	mm.instance_count = _carriers.size() + keep.size()
	for i in keep.size():
		mm.set_instance_transform(_carriers.size() + i, keep[i])
	_loose_from = _carriers.size()


var _loose_from: int = 0


## Along these places (x, z), then: what follows. The ground carries it up and down.
func walk(ant: Dictionary, places: Array, pace: float = 1.5, then: Callable = Callable()) -> void:
	ant["way"] = places.duplicate()
	ant["pace"] = pace
	ant["then"] = then


func _led(one: Dictionary, delta: float) -> void:
	var way: Array = one["way"]
	if way.is_empty():
		if one["clip"] in ["walk", "carry"]:
			animals.play(one, one["rest"])
			one["speed"] = 1.0
		return
	animals.play(one, "carry" if _carriers.has(one) else "walk")
	var pace: float = one["pace"]
	one["speed"] = pace / (0.36 if one["clip"] == "carry" else 0.48) / float(one["size"])
	var pos: Vector3 = one["pos"]
	var to := Vector2((way[0] as Vector2).x, (way[0] as Vector2).y)
	var here := Vector2(pos.x, pos.z)
	animals._turn_to(one, Vector3(to.x, pos.y, to.y), delta, 7.0)
	here = here.move_toward(to, pace * delta)
	one["pos"] = Vector3(here.x, lerpf(pos.y, _ground_of(one, here), 1.0 - exp(-14.0 * delta)), here.y)
	if here.distance_to(to) < 0.02:
		way.pop_front()
		if way.is_empty():
			var then: Callable = one["then"]
			one["then"] = Callable()      # (what follows mostly knows the ant itself: kept in it, the two would hold each other for ever, and with them the script of the game)
			if then.is_valid():
				then.call()


## The place is left while somebody still walks: see _led.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for ant in _walkers:
			ant["then"] = Callable()


## A game may lay something over the ground (a stick over a rut): lift(x, z) -> height or NAN.
var lift: Callable


func _ground_of(_one: Dictionary, at: Vector2) -> float:
	if lift.is_valid():
		var h: float = lift.call(at.x, at.y)
		if not is_nan(h):
			return h
	return height(at.x, at.y)


## Specks of light that drift through the grass.
func _dust() -> void:
	if GraphicsSettings.get_level() == "low":
		return
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	look.albedo_color = Color(1.0, 0.95, 0.70, 0.55)
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(0.5, 0.0)
	soft.gradient = Gradient.new()
	soft.gradient.set_color(0, Color.WHITE)
	soft.gradient.set_color(1, Color(1, 1, 1, 0))
	look.albedo_texture = soft
	var places: Array[Transform3D] = []
	places.resize(34)
	_motes = _many(quad, look, places)


func _process(delta: float) -> void:
	if animals == null or not is_visible_in_tree():
		return
	_t += delta
	for i in _carriers.size():
		var ant := _carriers[i]
		var size: float = float(ant["size"])
		var turn := Basis(Vector3.UP, ant["yaw"])
		# On its back, so that the child sees its face.
		var step := sin(float(ant["time"]) * TAU * 2.5) * 0.010 if ant["clip"] == "carry" else 0.0
		var at: Vector3 = (ant["pos"] as Vector3) + turn * Vector3(0.0, 0.515 + step, -0.02) * size
		_sugar.multimesh.set_instance_transform(i, Transform3D(turn * Basis.from_euler(Vector3(0.35, i * 1.3, 0.2)) * Basis.from_scale(Vector3.ONE * 0.46 * size), at))
	if _motes:
		for i in _motes.multimesh.instance_count:
			var k := float(i)
			var at := Vector3(fposmod(k * 3.71 + _t * (0.10 + 0.03 * sin(k)), 18.0) - 9.0, 0.6 + fposmod(k * 1.37 + _t * 0.07, 4.6), -fposmod(k * 2.13, 9.0) + 2.0)
			at += Vector3(0.0, 0.16 * sin(_t * 0.8 + k), 0.0)
			_motes.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.05 + 0.05 * absf(sin(k * 1.7))) * (0.6 + 0.4 * sin(_t * 1.3 + k * 2.0))), at))
