extends Node3D
## PlaceStage - what the premium places of the learning games share: the fishing
## pond, the treasure garden, the railway halt, the fair ... A place stands in a
## Stage3D and brings its land with painted soft shadows (so no sun shadow is
## drawn), its people and animals, Doel on a seat of her own, a short way in for
## the camera and cheap effects: all rings, all drops and all puffs are one draw
## each, whatever happens.
##
## A place only looks; who is right and what a finger does is decided in the
## activity (see PlaceActivity).

const Animals = preload("res://scripts/world/animals.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## The painted maps cover this square: west and north edge, side in metres.
const LAND_BOX := Vector3(-21.0, -26.0, 42.0)
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled;
void vertex() {
	float wing = 1.0 - COLOR.a;
	VERTEX.y += wing * abs(VERTEX.x) * 0.28 * sin(TIME * 46.0 + VERTEX.z * 20.0);
}
void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 0.4;
}
"""

static var _cache: Dictionary = {}

## The place's view and where its short way in begins: [from, at, angle].
var view: Array = [Vector3(0.0, 5.4, 12.4), Vector3(0.0, 0.95, -1.6), 45.0]
var view_in: Array = [Vector3(-1.4, 1.5, 7.4), Vector3(-4.0, 0.7, 0.8), 42.0]
## Where drops and rings lie down (water or ground).
var surface: float = 0.0
## Doel's own seat, her turn and her size.
var doel_home: Vector3 = Vector3(-5.45, 1.42, 5.0)
var doel_turn: float = -0.75
var doel_size: float = 3.4
var fly_spots: Array[Vector3] = []
## Nothing grows here (x, z): something of a game stands on the grass.
static var bare := Rect2()

var stage: Control
var life: Node3D
var doel: Node3D
var _voice: Control             # the helper that speaks for Doel
var _rings: MultiMeshInstance3D
var _ring_list: Array = []      # [place, age, life, size]
var _drops: MultiMeshInstance3D
var _drop_list: Array = []      # [place, speed, age, life, size, colour, is a star]
var _stars: MultiMeshInstance3D
var _puffs: MultiMeshInstance3D
var _puff_list: Array = []      # [place, speed, age, life, size, colour]
var _flies: Array = []          # [node, from, to, f, trip, wait]
var _way_in: Tween
var _dance: Tween
var _low: bool = false
var _t: float = 0.0


## A model of a folder (its "_low" version on Low), loaded once.
static func model(part_name: String, dir: String) -> ArrayMesh:
	var file := dir + part_name
	if GraphicsSettings.get_level() == "low" and ResourceLoader.exists(file + "_low.glb"):
		file += "_low"
	if not _cache.has(file):
		var root := (load(file + ".glb") as PackedScene).instantiate()
		_cache[file] = (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		root.free()
	return _cache[file]


static func made(code: String) -> ShaderMaterial:
	if not _cache.has(code):
		var shader := Shader.new()
		shader.code = code
		_cache[code] = shader
	var material := ShaderMaterial.new()
	material.shader = _cache[code]
	return material


## Vertex colours, a little shine.
static func plain() -> StandardMaterial3D:
	if not _cache.has("plain"):
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = 0.6
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cache["plain"] = material
	return _cache["plain"]


func part(part_name: String, material: Material, at: Vector3, parent: Node3D, dir: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = model(part_name, dir)
	node.material_override = material
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


## Dragonflies stand in the air, then dart to another of fly_spots.
func add_dragonflies(count: int) -> void:
	for k in count:
		var fly := part("dragonfly", made(WING_SHADER), fly_spots[k % fly_spots.size()], self, "res://assets/premium/fishing/")
		fly.scale = Vector3.ONE * 0.46
		_flies.append([fly, fly.position, fly.position, 1.0, 1.0, 1.0 + 1.7 * float(k)])


## People and animals: a list as in StageLife ([kind, place, way of life, needs, also on Low]).
func add_folk(folk: Array) -> void:
	life = Animals.new()
	life.name = "Life"
	life.set("painted_shadows", true)
	add_child(life)
	for one: Array in folk:
		if not _low or one[4]:
			StageLife.add(life, one)


## Somebody of the place does something now (the station master signals the train).
func act(kind: String, clip: String) -> void:
	for one: Dictionary in life.get("list"):
		if one["kind"] == kind:
			life.call("play", one, clip)
			one["wait"] = life.call("clip_length", one)


## What stands still, from a PLACES table: [set, model, x, z, size, turn, shadow].
func add_places(places: Array) -> void:
	for one: Array in places:
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], ground(one[2], one[3]), one[3]), one[4], one[5]) as Node3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The child's hero on foot, with a soft shadow on every phone (no sun shadows here).
func add_hero(pos: Vector3, turn: float, size: float, clip: String = "Idle") -> Node3D:
	var hero: Node3D = stage.call("add_hero", pos, turn, [clip] as Array[String], size)
	if hero and not _low:
		stage.call("add_blob_shadow", hero, 0.42 * size, true)
		for found: Node in hero.find_children("*", "GeometryInstance3D", true, false):
			(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return hero


## One thing of the village kit, without a sun shadow.
func put(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0, parent: Node3D = null) -> Node3D:
	var node := stage.call("add_village", kind, at, size, turn, parent) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## A thing of the kit in a tint of its own (its paint times this colour).
static func tint(node: Node3D, color: Color) -> void:
	var one := node as MeshInstance3D
	var look := (one.material_override if one.material_override else one.get_active_material(0)).duplicate() as BaseMaterial3D
	look.albedo_color = color
	one.material_override = look


## The game's own view of a shared place; Doel stands at the lower left of it.
func set_view(from: Vector3, at: Vector3, fov: float) -> void:
	view = [from, at, fov]
	view_in = [from + Vector3(-1.4, -0.9, -1.8), at + Vector3(-1.0, -0.1, -0.8), fov]
	stage.call("look", from, at, fov)
	doel_home = (stage.call("ground_point", Vector2(112, 680), surface) as Vector3) + Vector3(0.0, 0.02, 0.0)


## A tree or plant that comes after the still things were joined.
func late(kind: String, at: Vector3, size: float, turn: float = 0.0) -> Node3D:
	var node := stage.call("add_nature", kind, at, size, turn, self) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade(node, 3.6 / maxf(0.1, size))
	return node


## A soft dark spot under something that stands or moves here (there are no sun shadows).
func shade(under: Node3D, wide: float) -> void:
	var spot := MeshInstance3D.new()
	spot.mesh = NatureMeshes.shadow_mesh()
	spot.scale = Vector3(wide, 1.0, wide * 0.8)
	spot.position = Vector3(wide * 0.06, 0.03, -wide * 0.04)
	spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(spot)


## A little animal that a game moves itself; it looks along +x as the old friends did.
func critter(kind: String, at: Vector3, size: float, parent: Node3D) -> Node3D:
	var friend := Node3D.new()
	var one := preload("res://scripts/world/critter.gd").new()
	one.setup(kind, {"kid": ["idle", "jump", "idle"], "cat": ["idle", "sit", "idle"], "hen": ["idle", "eat", "flap"]}.get(kind, ["idle"]))
	one.rotation.y = PI * 0.5
	friend.add_child(one)
	friend.position = at
	friend.rotation.y = -PI * 0.5 + 0.4
	friend.scale = Vector3.ONE * size
	parent.add_child(friend)
	return friend


## A soft cloud (tools/blender/games/things.py), lit from above.
func cloud(at: Vector3, size: float, color: Color, parent: Node3D = null) -> Node3D:
	var look := made("""
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec4 color : source_color = vec4(1.0);
varying float up;
void vertex() {
	up = NORMAL.y;
	VERTEX += NORMAL * 0.02 * sin(TIME * 0.9 + VERTEX.x * 3.0 + MODEL_MATRIX[3].x);
}
void fragment() {
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 low = color.rgb * vec3(0.70, 0.78, 0.92);
	ALBEDO = mix(low, color.rgb, smoothstep(-0.7, 0.6, up)) + vec3(0.10) * rim * rim;
}
""")
	look.set_shader_parameter("color", color)
	var node := part("soft_cloud", look, at, parent if parent else stage.world, "res://assets/premium/games/")
	node.scale = Vector3.ONE * size
	return node


## Late golden light, for a place that is by day otherwise.
func golden() -> void:
	stage.call("set_mood", "evening")
	stage.env.fog_density = 0.0010
	stage.env.ambient_light_color = Color(0.80, 0.76, 0.76)
	stage.sun.light_color = Color("FFE0B8")


## A warm star's own light.
func golden_look() -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_color = Color("FFD95A")
	look.emission_enabled = true
	look.emission = Color("FFC23A")
	look.emission_energy_multiplier = 0.55
	return look


## Tufts and flowers: in front (z from..to) and at the back.
func add_grass(count: int, front: Vector2, back: Vector2, wide: float = 9.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var kinds := ["grass_a", "grass_b", "grass_a", "flower_yellow", "grass_a", "flower_red", "grass_b", "flower_pink", "grass_a", "flower_purple"]
	for k in (count / 2 if _low else count):
		var near := k % 3 != 0
		var p := Vector3(rng.randf_range(-wide, wide), 0.0, rng.randf_range(front.x, front.y)) if near else Vector3(rng.randf_range(-15.0, 15.0), 0.0, rng.randf_range(back.x, back.y))
		var tall := rng.randf_range(0.7, 1.15)
		var way := rng.randf() * TAU
		if bare.has_point(Vector2(p.x, p.z)):
			continue
		p.y = ground(p.x, p.z) - 0.04
		(stage.call("add_nature", kinds[k % kinds.size()], p, tall, way) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Clear morning light without sun shadows (they are painted on the land).
func morning(mood: String = "clear") -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("look", view[0], view[1], view[2])
	stage.call("set_mood", mood)
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0010
	stage.sun.light_energy *= 0.92
	stage.sun.shadow_enabled = false
	stage.sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)


## The land of a place without water: one gentle meadow for all (tools/blender/places), painted
## by each place's own map (R trodden earth, G sand, B soft shadows).
func add_land(map: String) -> MeshInstance3D:
	var look := made(NatureMeshes.GROUND_SHADER)
	look.set_shader_parameter("map", load(map))
	look.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	look.set_shader_parameter("box", LAND_BOX)
	var land := part("place_land", look, Vector3.ZERO, self, "res://assets/premium/places/")
	land.name = "Land"
	return land


## How high the land lies.
func ground(_x: float, z: float) -> float:
	return 0.9 * smoothstep(-9.0, -17.0, z)


# =============================================================================
# Effects: all rings in one draw, all drops in another, all puffs in a third
# =============================================================================

const MOST_RINGS := 24
const MOST_DROPS := 110
const MOST_PUFFS := 40


func add_effects() -> void:
	_rings = NatureMeshes.ripples(MOST_RINGS)
	_rings.material_override = made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying vec2 p;
varying flat float age;
void vertex() { p = VERTEX.xz * 2.0; age = INSTANCE_CUSTOM.x; }
void fragment() {
	float r = length(p);
	float ring = smoothstep(0.13, 0.0, abs(r - 0.86)) + 0.55 * smoothstep(0.10, 0.0, abs(r - 0.56)) + 0.3 * smoothstep(0.08, 0.0, abs(r - 0.30));
	ALBEDO = vec3(0.96, 1.0, 1.0);
	ALPHA = clamp(ring * (1.0 - age) * (1.0 - age) * 0.85, 0.0, 1.0);
}
""")
	_rings.material_override.render_priority = 2
	_rings.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 10, 40))
	_rings.multimesh.visible_instance_count = 0
	add_child(_rings)
	_drops = MultiMeshInstance3D.new()
	_drops.multimesh = _many(model("drop", "res://assets/premium/fishing/"))
	_drops.custom_aabb = _rings.custom_aabb
	_drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var look := StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_drops.material_override = look
	add_child(_drops)
	_stars = _drops.duplicate() as MultiMeshInstance3D
	_stars.multimesh = _many(model("star", "res://assets/premium/places/"))
	add_child(_stars)
	var cloud := MultiMesh.new()
	cloud.transform_format = MultiMesh.TRANSFORM_3D
	cloud.use_colors = true
	var card := QuadMesh.new()
	card.size = Vector2(2.0, 2.0)
	cloud.mesh = card
	cloud.instance_count = MOST_PUFFS
	cloud.visible_instance_count = 0
	_puffs = MultiMeshInstance3D.new()
	_puffs.multimesh = cloud
	_puffs.custom_aabb = _rings.custom_aabb
	_puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cards that look at the camera; three soft balls make one a little cloud.
	_puffs.material_override = made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = min(length(p - vec2(-0.28, 0.12)) - 0.46, min(length(p - vec2(0.30, 0.16)) - 0.42, length(p - vec2(0.02, -0.16)) - 0.56));
	ALBEDO = COLOR.rgb * (1.0 - 0.16 * smoothstep(-0.3, 0.6, p.y));
	ALPHA = COLOR.a * smoothstep(0.10, -0.22, d);
}
""")
	add_child(_puffs)


## Room for MOST_DROPS of `mesh`, none of them seen yet. (Never MultiMesh.duplicate(): that copies the list of places too, and fetches it from the graphics chip for it; without a window there is none, and
## Godot reports "a buffer of a different size".)
func _many(mesh: Mesh) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = MOST_DROPS
	mm.visible_instance_count = 0
	return mm


func ring(at: Vector3, size: float = 1.0, seconds: float = 1.3) -> void:
	if _ring_list.size() >= MOST_RINGS:
		_ring_list.pop_front()
	_ring_list.append([Vector3(at.x, surface + 0.015, at.z), 0.0, seconds, size])


## Water thrown up: rings and drops. s 0.3 a dip .. 1.5 a big fish.
func splash(at: Vector3, s: float = 1.0) -> void:
	ring(at, 0.9 * s)
	if s > 0.6:
		ring(at, 1.7 * s, 1.8)
	var count := int((9.0 if _low else 17.0) * s)
	for k in count:
		var a := TAU * float(k) / float(count) + randf() * 0.5
		var out := randf_range(0.5, 1.5) * (0.5 + 0.5 * s)
		_drop(Vector3(at.x, surface, at.z) + Vector3(cos(a), 0.0, sin(a)) * 0.12 * s, Vector3(cos(a) * out, randf_range(1.8, 4.2) * (0.45 + 0.55 * s), sin(a) * out), 1.2, randf_range(0.045, 0.10) * (0.6 + 0.4 * s), Color(0.90, 0.98, 1.0))


## Little golden stars (a catch, a find).
func sparkle(at: Vector3, count: int = 22) -> void:
	var colors := [Color("FFD54A"), Color("FFF3B0"), Color("FF9F6B"), Color("8FE3C2")]
	for k in (count / 2 if _low else count):
		var a := TAU * float(k) / float(count) * 2.0 + randf()
		_drop(at, Vector3(cos(a) * randf_range(0.8, 2.2), randf_range(1.6, 3.6), sin(a) * 1.2), 1.1, randf_range(0.10, 0.20), colors[k % 4], true)


func _drop(at: Vector3, speed: Vector3, seconds: float, size: float, color: Color, star: bool = false) -> void:
	if _drop_list.size() >= MOST_DROPS:
		_drop_list.pop_front()
	_drop_list.append([at, speed, 0.0, seconds, size, color, star])


## A soft little cloud: dust, steam, smoke.
func puff(at: Vector3, speed: Vector3, size: float = 0.4, seconds: float = 1.2, color: Color = Color(1.0, 1.0, 1.0, 0.8)) -> void:
	if _puff_list.size() >= MOST_PUFFS:
		_puff_list.pop_front()
	_puff_list.append([at, speed, 0.0, seconds, size, color])


## Earth thrown up: clods and a little dust.
func dirt(at: Vector3, s: float = 1.0, color: Color = Color("7A4A24")) -> void:
	for k in int((5.0 if _low else 9.0) * s):
		_drop(at + Vector3(randf_range(-0.35, 0.35), 0.1, randf_range(-0.2, 0.3)), Vector3(randf_range(-1.8, 1.8), randf_range(2.0, 4.4), randf_range(-0.4, 1.8)), 1.0, randf_range(0.05, 0.13), color.lightened(randf_range(-0.05, 0.22)))
	puff(at + Vector3(0.0, 0.25, 0.2), Vector3(randf_range(-0.3, 0.3), 0.5, 0.2), 0.45 * s, 0.9, Color(0.80, 0.66, 0.48, 0.45))


func _tick_effects(delta: float) -> void:
	for i in range(_puff_list.size() - 1, -1, -1):
		var one: Array = _puff_list[i]
		one[2] += delta
		one[0] += (one[1] as Vector3) * delta
		one[1] = (one[1] as Vector3) * (1.0 - 0.9 * delta)
		if one[2] >= one[3]:
			_puff_list.remove_at(i)
	_puffs.multimesh.visible_instance_count = _puff_list.size()
	for i in _puff_list.size():
		var one: Array = _puff_list[i]
		var f: float = one[2] / one[3]
		var wide: float = float(one[4]) * (0.45 + 1.1 * sqrt(f))
		_puffs.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * wide), one[0]))
		var tint: Color = one[5]
		tint.a *= smoothstep(0.0, 0.12, f) * (1.0 - f)
		_puffs.multimesh.set_instance_color(i, tint)
	for i in range(_ring_list.size() - 1, -1, -1):
		_ring_list[i][1] += delta
		if _ring_list[i][1] >= _ring_list[i][2]:
			_ring_list.remove_at(i)
	var mm := _rings.multimesh
	mm.visible_instance_count = _ring_list.size()
	for i in _ring_list.size():
		var one: Array = _ring_list[i]
		var f: float = one[1] / one[2]
		var wide: float = float(one[3]) * (0.35 + 1.9 * sqrt(f))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(wide, 1.0, wide)), one[0] + Vector3(0.0, 0.001 * float(i), 0.0)))
		mm.set_instance_custom_data(i, Color(f, 0, 0, 0))
	for i in range(_drop_list.size() - 1, -1, -1):
		var one: Array = _drop_list[i]
		one[2] += delta
		one[1].y -= 8.5 * delta
		one[0] += (one[1] as Vector3) * delta
		if one[2] >= one[3] or one[0].y < surface - 0.02 and one[1].y < 0.0:
			_drop_list.remove_at(i)
	mm = _drops.multimesh
	var stars := _stars.multimesh
	var used := Vector2i.ZERO
	for one: Array in _drop_list:
		var speed: Vector3 = one[1]
		var size: float = float(one[4]) * (1.0 - 0.5 * float(one[2]) / float(one[3]))
		if one[6]:
			stars.set_instance_transform(used.y, Transform3D(Basis(Vector3.BACK, float(one[2]) * 5.0 + float(one[4]) * 40.0).scaled(Vector3.ONE * size * 1.6), one[0]))
			stars.set_instance_color(used.y, one[5])
			used.y += 1
			continue
		# Drawn out along their way.
		var up := speed.normalized() if speed.length() > 0.2 else Vector3.UP
		var side := up.cross(Vector3.BACK).normalized() if absf(up.z) < 0.95 else Vector3.RIGHT
		mm.set_instance_transform(used.x, Transform3D(Basis(side * size, up * size * (1.0 + 0.14 * speed.length()), side.cross(up) * size), one[0]))
		mm.set_instance_color(used.x, one[5])
		used.x += 1
	mm.visible_instance_count = used.x
	stars.visible_instance_count = used.y


# =============================================================================
# Lights that need no lamp, fireflies, and what stays readable at night
# =============================================================================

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


func add_stars(parent: Node3D) -> void:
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
	parent.add_child(stars)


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


## What must be read at night shines a little by itself: no light, no shadow falls on it.
static func bright(node: Node3D, much: float = 1.0) -> void:
	for found: Node in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var part_ := found as MeshInstance3D
		var look := part_.material_override as StandardMaterial3D
		if look == null or look.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			continue
		var key := "bright%d_%.2f" % [look.get_instance_id(), much]
		if not _cache.has(key):
			var own := look.duplicate() as StandardMaterial3D
			own.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			own.albedo_color = Color(own.albedo_color.r * much, own.albedo_color.g * much, own.albedo_color.b * much)
			_cache[key] = own
		part_.material_override = _cache[key]


# =============================================================================
# Doel, the way in, every frame
# =============================================================================

## Doel sits in her own place and flies up for joy. voice: the helper that
## speaks for her; while that one flies out to point at an answer, she is it.
func seat_doel(voice: Control) -> void:
	_voice = voice
	doel = stage.call("add_doel", doel_home, doel_size, doel_turn)


## Once round the child with beating wings, and back to her post.
func rejoice(around: Vector3) -> void:
	if doel == null or _dance and _dance.is_running():
		return
	var from := doel.position
	var place := func(f: float) -> Vector3: return around + Vector3(cos(PI * 0.8 + TAU * 1.25 * f) * 1.35, 1.75 + 0.35 * sin(TAU * f), sin(PI * 0.8 + TAU * 1.25 * f) * 0.95)
	var fly := func(to: Vector3) -> void:
		var way := to - doel.position
		if Vector2(way.x, way.z).length() > 0.002:
			doel.rotation.y = lerp_angle(doel.rotation.y, atan2(-way.z, way.x), 0.35)
		doel.position = to
	_dance = create_tween()
	_dance.tween_method(func(f: float) -> void: fly.call(from.lerp(place.call(0.0), f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	_dance.tween_method(func(f: float) -> void: fly.call(place.call(f)), 0.0, 1.0, 1.5)
	_dance.tween_method(func(f: float) -> void: fly.call((place.call(1.0) as Vector3).lerp(doel_home, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	_dance.tween_property(doel, "rotation:y", doel_turn, 0.25)
	_dance.tween_callback(func() -> void: stage.call("act", doel, "WingCelebrate", 1.0))


## The short way in. then: at its end, or when it is skipped.
func enter(seconds: float, then: Callable) -> void:
	_glide(0.0)
	_way_in = create_tween()
	_way_in.tween_method(_glide, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_way_in.finished.connect(then)


func skip_enter() -> void:
	if _way_in and _way_in.is_running():
		_way_in.custom_step(100.0)


func _glide(k: float) -> void:
	stage.call("look", (view_in[0] as Vector3).lerp(view[0], k), (view_in[1] as Vector3).lerp(view[1], k), lerpf(view_in[2], view[2], k))
	_still(smoothstep(0.90, 1.0, k))


## 1 while the camera stands in the game's view (a mirror needs to know).
func _still(_k: float) -> void:
	pass


## The camera leans in a little to see a catch (0 the game's view .. 1).
func lean_in(k: float, at: Vector3) -> void:
	stage.call("look", (view[0] as Vector3).lerp(at + Vector3(0.5, 2.3, 6.2), 0.74 * k), (view[1] as Vector3).lerp(at + Vector3(0.0, 1.25, 0.0), 0.86 * k), float(view[2]))
	_still(1.0 - smoothstep(0.0, 0.20, k))


func _process(delta: float) -> void:
	_t += delta
	if _rings:
		_tick_effects(delta)
	for one: Array in _flies:
		var fly: Node3D = one[0]
		if one[3] < 1.0:
			one[3] = minf(1.0, one[3] + delta / float(one[4]))
			var k := smoothstep(0.0, 1.0, one[3])
			fly.position = (one[1] as Vector3).lerp(one[2], k)
		else:
			one[5] -= delta
			if one[5] <= 0.0:
				one[5] = randf_range(1.5, 4.5)
				one[1] = one[2]
				one[2] = fly_spots[randi() % fly_spots.size()] + Vector3(randf_range(-0.4, 0.4), randf_range(-0.1, 0.3), randf_range(-0.3, 0.3))
				one[3] = 0.0
				one[4] = clampf((one[1] as Vector3).distance_to(one[2]) / 5.5, 0.35, 2.4)
				var way: Vector3 = one[2] - one[1]
				create_tween().tween_property(fly, "rotation:y", atan2(way.x, way.z), 0.2)
		fly.position.y += 0.006 * sin(_t * 3.1 + fly.position.x)
	if doel:
		var out: bool = _voice != null and is_instance_valid(_voice) and (bool(_voice.get("_pointing")) or not _voice.visible)
		if _voice != null and is_instance_valid(_voice):      # (else the game itself says when she is seen: MiniGame, while she points)
			doel.visible = not out
			_voice.set("show_bird", out)
		if not (_dance and _dance.is_running()):
			doel.call("set_talking", VoiceLines.is_playing())
