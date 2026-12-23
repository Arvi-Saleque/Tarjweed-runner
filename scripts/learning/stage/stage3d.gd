extends SubViewportContainer
## Stage3D - a small living 3D diorama behind a learning activity or the
## village, built from the same low-poly kit as the adventure runs (Kenney /
## Quaternius CC0 models, VillageMeshes, the wind and water shaders).
##
## The camera stays still at a gentle angle (the "2.5D" look); the game's
## buttons stay 2D on top and follow 3D things with project(). Everything
## here is decoration: no answer lives in the 3D world, so taps and the
## learning logic stay in the activity.
##
## Low graphics (phones): the 3D is drawn at half size, no shadows, no MSAA.

const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const StaticBatch = preload("res://scripts/world/static_batch.gd")
const DOEL_SCENE := "res://assets/premium/characters/doel.tscn"

## Sky moods: [sky top, horizon, ground, sun colour, sun energy, ambient, fog].
const MOODS := {
	"day": [Color("2F7DCC"), Color("A8D2EC"), Color("9DBFA0"), Color("FFF1D8"), 1.15, Color(0.78, 0.82, 0.86), Color(0.80, 0.87, 0.93)],
	"morning": [Color("5A9BD8"), Color("F6D9B0"), Color("A8C39A"), Color("FFE1B5"), 1.0, Color(0.82, 0.80, 0.78), Color(0.95, 0.88, 0.80)],
	"evening": [Color("4A5D9A"), Color("F3A66B"), Color("8E8A6E"), Color("FFB37A"), 0.85, Color(0.74, 0.66, 0.66), Color(0.93, 0.70, 0.55)],
	"golden": [Color("4F86D6"), Color("FFC48A"), Color("B79A6A"), Color("FFC27C"), 0.88, Color(0.48, 0.49, 0.62), Color(1.0, 0.80, 0.62)],
	"night": [Color("0E1730"), Color("2C3B66"), Color("1C2A2A"), Color("9FB4FF"), 0.25, Color(0.30, 0.36, 0.55), Color(0.16, 0.20, 0.32)],
	"rain": [Color("56657A"), Color("A3AEBC"), Color("7C8C80"), Color("D8E0EA"), 0.55, Color(0.62, 0.66, 0.72), Color(0.66, 0.71, 0.77)],
}

var viewport: SubViewport
var world: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var env: Environment
var mood: String = "day"
var t: float = 0.0
var _sky_material: ProceduralSkyMaterial
var _plain_cache: Dictionary = {}
var _spinners: Array = []   # [node, axis, speed]
var _bobbers: Array = []    # [node, base_y, amp, speed, phase]
var _still: Array = []      # nodes to join on the next frame (see join_still)
var _still_owner: Object

## Cheap shaders made for these small stages, so phones (Low graphics) get
## swaying trees and moving water too: one tree sways with a sine on its
## height, the water is a colour ramp with drifting ripple bands.
const SWAY_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform float sway = 0.03;
uniform float height = 3.0;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y / height, 0.0, 1.5);
	float w = sin(TIME * 1.3 + wp.x * 0.35 + wp.z * 0.2) + 0.4 * sin(TIME * 2.9 + wp.x);
	VERTEX.x += w * sway * h * h * height;
	VERTEX.z += w * sway * 0.5 * h * h * height;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
"""
const WATER_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 deep : source_color = vec4(0.16, 0.47, 0.62, 1.0);
uniform vec4 shallow : source_color = vec4(0.42, 0.74, 0.82, 1.0);
uniform vec4 glint : source_color = vec4(1.0, 1.0, 0.95, 1.0);
uniform float rim = 0.35;
varying vec3 wp;
varying vec2 uvv;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	uvv = VERTEX.xz;
}
void fragment() {
	float r = length(uvv * 2.0);
	vec3 c = mix(deep.rgb, shallow.rgb, smoothstep(1.0 - rim, 1.0, r));
	float band = sin(wp.x * 2.3 + TIME * 1.1) * sin(wp.z * 3.1 - TIME * 0.9);
	float band2 = sin((wp.x + wp.z) * 1.4 - TIME * 0.7);
	c += vec3(0.06) * smoothstep(0.55, 1.0, band) + vec3(0.04) * smoothstep(0.75, 1.0, band2);
	float sp = smoothstep(0.985, 1.0, sin(wp.x * 7.0 + TIME * 2.0) * sin(wp.z * 9.0 - TIME * 1.7));
	c = mix(c, glint.rgb, sp * 0.8);
	ALBEDO = c;
	ROUGHNESS = 0.18;
	SPECULAR = 0.7;
}
"""
const RIVER_SHADER := """
shader_type spatial;
uniform vec4 deep : source_color;
uniform vec4 shallow : source_color;
uniform vec4 sky : source_color;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = COLOR.r;
	float a = sin(wp.x * 2.1 + wp.z * 0.7 + TIME * 0.9) * sin(wp.z * 2.7 - wp.x * 0.5 - TIME * 0.8);
	float b = sin((wp.x - wp.z) * 1.1 - TIME * 0.6 + a);
	vec3 c = mix(shallow.rgb, deep.rgb, smoothstep(0.0, 0.8, d + 0.08 * b));
	float away = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	c = mix(c, sky.rgb, 0.04 + 0.5 * away * away * away);
	c += vec3(0.07, 0.07, 0.06) * smoothstep(0.35, 0.95, a) + vec3(0.05) * smoothstep(0.7, 1.0, b);
	float foam = smoothstep(0.075, 0.03, abs(d - 0.05 - 0.035 * sin(TIME * 0.8 + wp.x * 1.3 + wp.z)));
	c = mix(c, vec3(0.96, 0.98, 0.95), foam * 0.55);
	ALBEDO = c;
	ROUGHNESS = 0.25;
	SPECULAR = 0.5;
}
"""
## kind -> [sway, height] for the trees and plants that move in the wind.
const SWAY := {
	"kit_tree_a": [0.025, 4.0], "kit_tree_b": [0.025, 4.0], "kit_tree_c": [0.025, 3.5], "kit_tree_small": [0.035, 2.0],
	"kit_round_tree_a": [0.02, 3.5], "kit_round_tree_b": [0.02, 3.5], "kit_krishnachura": [0.025, 3.5],
	"kit_radhachura": [0.025, 3.0], "kit_palm_tall": [0.03, 5.0], "kit_palm_bend": [0.03, 4.0], "kit_palm_short": [0.035, 3.0],
	"kit_bamboo": [0.05, 2.5], "kit_grass": [0.10, 0.4], "kit_flower_a": [0.08, 0.5], "kit_flower_b": [0.08, 0.5],
	"kit_flower_c": [0.08, 0.5], "kit_flower_red": [0.08, 0.5], "kit_flower_yellow": [0.08, 0.5], "kit_bush_leafy": [0.04, 1.0],
	"mango": [0.02, 4.0], "jackfruit": [0.02, 4.0], "coconut": [0.03, 6.0], "taal": [0.025, 7.0], "banana": [0.05, 3.0],
	"bamboo": [0.04, 5.0], "krishnachura": [0.02, 4.0],
}
const GROUND_SHADER := """
shader_type spatial;
uniform vec4 base : source_color = vec4(0.45, 0.71, 0.32, 1.0);
uniform vec4 patch : source_color = vec4(0.38, 0.63, 0.27, 1.0);
uniform vec4 light : source_color = vec4(0.56, 0.78, 0.38, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = sin(wp.x * 0.31 + sin(wp.z * 0.23) * 2.0) * sin(wp.z * 0.27 + sin(wp.x * 0.19) * 1.7);
	float m = sin(wp.x * 1.3 + wp.z * 0.7) * sin(wp.z * 1.1 - wp.x * 0.4);
	vec3 c = mix(base.rgb, patch.rgb, smoothstep(0.2, 0.7, n));
	c = mix(c, light.rgb, smoothstep(0.6, 0.95, m) * 0.5);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
}
"""
static var _shader_cache: Dictionary = {}


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if GraphicsSettings.get_level() == "low":
		stretch_shrink = 2
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_DISABLED if GraphicsSettings.get_level() == "low" else Viewport.MSAA_2X
	viewport.transparent_bg = false
	add_child(viewport)
	world = Node3D.new()
	world.name = "World"
	viewport.add_child(world)
	_build_sky_and_light()
	camera = Camera3D.new()
	camera.fov = 40.0
	camera.current = true
	world.add_child(camera)


func _process(delta: float) -> void:
	t += delta
	if not _still.is_empty():
		_join_now()
	for i in range(_spinners.size() - 1, -1, -1):
		var entry: Array = _spinners[i]
		if not is_instance_valid(entry[0]):
			_spinners.remove_at(i)
			continue
		(entry[0] as Node3D).rotate_object_local(entry[1], float(entry[2]) * delta)
	for i in range(_bobbers.size() - 1, -1, -1):
		var entry: Array = _bobbers[i]
		if not is_instance_valid(entry[0]):
			_bobbers.remove_at(i)
			continue
		(entry[0] as Node3D).position.y = float(entry[1]) + sin(t * float(entry[3]) + float(entry[4])) * float(entry[2])


## Everything standing in the world now never moves again, except what
## `owner` keeps in its variables: on the next frame it is joined into a few
## meshes (see StaticBatch). Colours may still be changed until then.
func join_still(owner: Object = null) -> void:
	_still.append_array(world.get_children())
	_still_owner = owner


func _join_now() -> void:
	var keep: Array = StaticBatch.held_by(_still_owner) if is_instance_valid(_still_owner) else []
	for entry: Array in _spinners + _bobbers:
		keep.append(entry[0])
	StaticBatch.bake(world, _still, keep)
	_still.clear()


## Stops drawing the 3D: the last picture stays on screen, for nothing (a
## page lies over this stage).
func freeze(on: bool) -> void:
	if on == (viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED):
		return
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if on else SubViewport.UPDATE_WHEN_VISIBLE
	process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


## Hidden for a while: also gives back the memory of its pictures (tens of
## megabytes on a phone). Shown again, it draws a fresh one.
func put_away(on: bool) -> void:
	if on != stretch:
		return
	visible = not on
	stretch = not on
	if on:
		viewport.size = Vector2i(2, 2)


## Puts the camera at `from` looking at `at`.
func look(from: Vector3, at: Vector3, fov: float = 40.0) -> void:
	camera.position = from
	camera.fov = fov
	camera.look_at(at, Vector3.UP)


## A point in the 3D world -> a point in this control's own coordinates
## (the activity's 1600x900 board when the stage fills it).
func project(pos: Vector3) -> Vector2:
	var vp_size := Vector2(viewport.size)
	if vp_size.x <= 0.0:
		return Vector2.ZERO
	var p := camera.unproject_position(pos)
	return p * (size / vp_size)


func is_behind(pos: Vector3) -> bool:
	return camera.is_position_behind(pos)


## A point on this control -> where it meets the flat ground at height y.
func ground_point(local: Vector2, y: float = 0.0) -> Vector3:
	var vp_size := Vector2(viewport.size)
	var p := local * (vp_size / size) if size.x > 0.0 else local
	var origin := camera.project_ray_origin(p)
	var dir := camera.project_ray_normal(p)
	if absf(dir.y) < 0.0001:
		return origin
	var k := (y - origin.y) / dir.y
	return origin + dir * maxf(k, 0.0)


# =============================================================================
# Sky, light, ground, water
# =============================================================================

func _build_sky_and_light() -> void:
	_sky_material = ProceduralSkyMaterial.new()
	_sky_material.sky_curve = 0.12
	_sky_material.sun_angle_max = 20.0
	var sky := Sky.new()
	sky.sky_material = _sky_material
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_light_energy = 0.8
	env.fog_density = 0.0028
	env.fog_sky_affect = 0.0
	if GraphicsSettings.get_level() != "low":
		env.glow_enabled = true
		env.glow_intensity = 0.6
		env.glow_bloom = 0.05
		env.glow_hdr_threshold = 1.1
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	world.add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 140.0, 0.0)
	sun.light_indirect_energy = 0.5
	sun.shadow_enabled = GraphicsSettings.get_level() != "low"
	sun.shadow_blur = 1.6
	sun.directional_shadow_max_distance = 40.0
	# One shadow picture, not four: the camera stands still over a small
	# place, so near and far need the same sharpness.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	world.add_child(sun)
	set_mood("day")


## "day", "morning", "golden", "evening", "night" or "rain"; blend 0..1 eases toward it.
func set_mood(kind: String, blend: float = 1.0) -> void:
	if not MOODS.has(kind):
		return
	mood = kind
	var m: Array = MOODS[kind]
	var b := clampf(blend, 0.0, 1.0)
	_sky_material.sky_top_color = _sky_material.sky_top_color.lerp(m[0], b) if b < 1.0 else m[0]
	_sky_material.sky_horizon_color = _sky_material.sky_horizon_color.lerp(m[1], b) if b < 1.0 else m[1]
	_sky_material.ground_horizon_color = _sky_material.sky_horizon_color
	_sky_material.ground_bottom_color = m[2]
	sun.light_color = sun.light_color.lerp(m[3], b) if b < 1.0 else m[3]
	sun.light_energy = lerpf(sun.light_energy, float(m[4]), b)
	env.ambient_light_color = env.ambient_light_color.lerp(m[5], b) if b < 1.0 else m[5]
	env.fog_light_color = env.fog_light_color.lerp(m[6], b) if b < 1.0 else m[6]
	NatureFX.set_water_sky(_sky_material.sky_horizon_color)


## One flat coloured ground plane (or the place's painted ground).
func add_ground(color: Color, size_xz: Vector2 = Vector2(120, 120), y: float = 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	plane.subdivide_width = 2
	plane.subdivide_depth = 2
	node.mesh = plane
	node.position = Vector3(0.0, y, 0.0)
	var material := ShaderMaterial.new()
	material.shader = _shader("ground", GROUND_SHADER)
	material.set_shader_parameter("base", color)
	material.set_shader_parameter("patch", color.darkened(0.12))
	material.set_shader_parameter("light", color.lightened(0.14))
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)
	return node


## A water surface: a soft-edged oval (or a rectangle with oval=false) with
## the stage's own cheap ripple shader, on a muddy bank ring.
func add_water(center: Vector3, size_xz: Vector2, oval: bool = true, deep: Color = Color("2A7FA3"), shallow: Color = Color("6CBFD0")) -> MeshInstance3D:
	if oval:
		var bank := MeshInstance3D.new()
		var bank_mesh := CylinderMesh.new()
		bank_mesh.top_radius = 0.5
		bank_mesh.bottom_radius = 0.5
		bank_mesh.height = 0.04
		bank_mesh.radial_segments = 36
		bank.mesh = bank_mesh
		bank.scale = Vector3(size_xz.x + 0.9, 1.0, size_xz.y + 0.7)
		bank.position = center + Vector3(0, -0.015, 0)
		bank.material_override = plain(Color("8C6E45"))
		bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(bank)
	var node := MeshInstance3D.new()
	if oval:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.5
		disc.bottom_radius = 0.5
		disc.height = 0.02
		disc.radial_segments = 36
		node.mesh = disc
		node.scale = Vector3(size_xz.x, 1.0, size_xz.y)
	else:
		var plane := PlaneMesh.new()
		plane.size = size_xz
		node.mesh = plane
	node.position = center
	var material := ShaderMaterial.new()
	material.shader = _shader("water", WATER_SHADER)
	material.set_shader_parameter("deep", deep)
	material.set_shader_parameter("shallow", shallow)
	material.set_shader_parameter("rim", 0.35 if oval else 0.0)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)
	return node


## A river's own surface: a mesh whose vertex red tells how deep it is there.
## Lighter by the bank with a moving line of foam, the sky's colour far away.
func add_river(mesh: Mesh, deep: Color = Color("116C8C"), shallow: Color = Color("58BDBE")) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var material := ShaderMaterial.new()
	material.shader = _shader("river", RIVER_SHADER)
	material.set_shader_parameter("deep", deep)
	material.set_shader_parameter("shallow", shallow)
	material.set_shader_parameter("sky", _sky_material.sky_horizon_color)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)
	return node


func plain(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var key := "%s_%s" % [color.to_html(), emission]
	if _plain_cache.has(key):
		return _plain_cache[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	material.metallic_specular = 0.15
	material.set_meta("stage_plain", true)
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	_plain_cache[key] = material
	return material


# =============================================================================
# Props
# =============================================================================

## A kit model ("kit_round_tree_a", ...) with its wind and paint.
func add_kit(kind: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	if not KitMeshes.has_kind(kind):
		return null
	var node := MeshInstance3D.new()
	node.mesh = KitMeshes.get_mesh(kind)
	node.material_override = prop_material(kind)
	_place(node, pos, s, rot_y, parent)
	return node


## The vertex-colour material, swaying when the kind is a tree or plant.
func prop_material(kind: String) -> Material:
	if PremiumMeshes.has_kind(kind):
		return PremiumMeshes.get_material(kind)
	if not SWAY.has(kind):
		return KitMeshes.plain_material()
	var key := "sway_" + kind
	if not _shader_cache.has(key):
		var material := ShaderMaterial.new()
		material.shader = _shader("sway", SWAY_SHADER)
		material.set_shader_parameter("sway", float(SWAY[kind][0]))
		material.set_shader_parameter("height", float(SWAY[kind][1]))
		_shader_cache[key] = material
	return _shader_cache[key]


static func _shader(key: String, code: String) -> Shader:
	if not _shader_cache.has(key):
		var shader := Shader.new()
		shader.code = code
		_shader_cache[key] = shader
	return _shader_cache[key]


## A VillageMeshes plant or a premium village model ("house_tin", "mosque",
## "mango", "haystack", "boat", ...).
func add_village(kind: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	kind = PremiumMeshes.variant(kind, pos)
	node.mesh = VillageMeshes.get_mesh(kind)
	node.material_override = prop_material(kind)
	_place(node, pos, s, rot_y, parent)
	return node


## A PlaceMeshes model ("ghat_steps", "tea_stall", "jetty", ...).
func add_place(kind: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	if not PlaceMeshes.has_kind(kind):
		return null
	var node := MeshInstance3D.new()
	node.mesh = PlaceMeshes.get_mesh(kind)
	node.material_override = prop_material(kind)
	_place(node, pos, s, rot_y, parent)
	return node


## Any .glb / .gltf scene.
func add_model(path: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	if node == null:
		return null
	_place(node, pos, s, rot_y, parent)
	return node


## A mesh made here (SurfaceTool, vertex colours).
func add_mesh(mesh: Mesh, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = KitMeshes.plain_material()
	_place(node, pos, s, rot_y, parent)
	return node


## Doel, the premium 3D model (it flaps when it is moved fast). Same size
## and facing as Props3D.doel() at the same scale.
func add_doel(pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	var packed := load(DOEL_SCENE) as PackedScene if ResourceLoader.exists(DOEL_SCENE) else null
	if packed == null:
		return add_mesh(Props3D.doel(), pos, s, rot_y, parent)
	var node := packed.instantiate() as Node3D
	_place(node, pos, s, rot_y, parent)
	return node


## Duck, hen or doel (kind 0, 1, 2) for the little visitor games.
func add_friend(kind: int, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	match kind % 3:
		0:
			return add_mesh(Props3D.duck(), pos, s, rot_y, parent)
		1:
			return add_mesh(Props3D.hen(), pos, s, rot_y, parent)
	return add_doel(pos, s, rot_y, parent)


func _place(node: Node3D, pos: Vector3, s: float, rot_y: float, parent: Node3D) -> void:
	node.position = pos
	node.rotation.y = rot_y
	node.scale = Vector3.ONE * s
	(parent if parent != null else world).add_child(node)


## The child's own hero (the outfit they picked), playing `anims` (first found).
func add_hero(pos: Vector3, rot_y: float = 0.0, anims: Array[String] = ["Idle"], s: float = 1.0) -> Node3D:
	var outfit := HeroProfile.get_outfit()
	var profile: Dictionary = ThemeRegistryScript.NATURE_PLAYER_VARIANTS.get(outfit, {})
	var scene_path := str(profile.get("base_scene_path", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return null
	var packed := load(scene_path) as PackedScene
	var hero := packed.instantiate() as Node3D if packed else null
	if hero == null:
		return null
	PlayerOutfits.apply(hero, outfit, HeroProfile.get_color_index())
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	_place(hero, pos, float(player_profile.get("visual_scale", 0.44)) * s, rot_y, null)
	play_anim(hero, anims)
	return hero


## A short gesture on a premium kid (Wave, Clap, Think...), then back to
## what it was doing. Older models keep their clip.
static func act(node: Node, clip: String, seconds: float, back: String = "") -> void:
	if node != null and is_instance_valid(node) and node.has_method("act"):
		node.call("act", clip, seconds, back)


static func play_anim(node: Node, names: Array[String], speed: float = 1.0) -> bool:
	if node == null:
		return false
	for found: Node in node.find_children("*", "AnimationPlayer", true, false):
		var player := found as AnimationPlayer
		for wanted in names:
			for anim_name in player.get_animation_list():
				if str(anim_name) == wanted or str(anim_name).ends_with("/" + wanted):
					var anim := player.get_animation(anim_name)
					if anim:
						anim.loop_mode = Animation.LOOP_LINEAR
					player.play(anim_name, 0.2, speed)
					return true
	return false


## Spins a node for ever round its own (local) axis (a nagordola wheel...).
func spin(node: Node3D, axis: Vector3, speed: float) -> void:
	_spinners.append([node, axis.normalized(), speed])


## Bobs a node up and down for ever (floating things, boats).
func bob(node: Node3D, amp: float, speed: float, phase: float = 0.0) -> void:
	_bobbers.append([node, node.position.y, amp, speed, phase])


func unbob(node: Node3D) -> void:
	for i in range(_bobbers.size() - 1, -1, -1):
		if _bobbers[i][0] == node:
			_bobbers.remove_at(i)


## A soft round bush (instead of the kit bushes, which need the painted
## shader to look round).
func add_bush(pos: Vector3, s: float = 1.0, color: Color = Color("3E8E41"), parent: Node3D = null) -> MeshInstance3D:
	var node := add_mesh(Props3D.round_bush(color, int(absf(pos.x * 7.0 + pos.z * 3.0)) % 5), pos, s, randf() * TAU, parent)
	return node


## A few soft clouds far away.
func add_clouds(count: int = 4, height: float = 14.0, depth: float = -40.0) -> void:
	var kinds := ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"]
	for i in count:
		var node := add_kit(kinds[i % kinds.size()], Vector3(-30.0 + 60.0 * float(i) / maxf(1.0, float(count - 1)), height + 3.0 * float(i % 2), depth - 6.0 * float(i % 3)), 2.4 + 0.6 * float(i % 2))
		if node:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
