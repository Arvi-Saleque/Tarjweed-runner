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
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const Critter = preload("res://scripts/world/critter.gd")
const StaticBatch = preload("res://scripts/world/static_batch.gd")
const DOEL_SCENE := "res://assets/premium/characters/doel.tscn"
const HUDHUD_SCENE := "res://assets/premium/characters/hudhud.tscn"

## Sky moods: [sky top, horizon, ground, sun colour, sun energy, ambient, fog].
const MOODS := {
	"day": [Color("2F7FD6"), Color("A6D8F2"), Color("9DBFA0"), Color("FFF3DC"), 1.05, Color(0.70, 0.76, 0.84), Color(0.78, 0.88, 0.96)],
	"morning": [Color("3F8EDC"), Color("DDE6D8"), Color("A8C39A"), Color("FFE9C6"), 1.0, Color(0.72, 0.75, 0.80), Color(0.88, 0.90, 0.88)],
	"evening": [Color("4A5D9A"), Color("F3A66B"), Color("8E8A6E"), Color("FFB37A"), 0.85, Color(0.74, 0.66, 0.66), Color(0.93, 0.70, 0.55)],
	"clear": [Color("1F74D8"), Color("8FCBF2"), Color("9DBFA0"), Color("FFF3DC"), 1.0, Color(0.68, 0.76, 0.86), Color(0.72, 0.87, 0.97)],
	"night": [Color("0E1730"), Color("2C3B66"), Color("1C2A2A"), Color("9FB4FF"), 0.25, Color(0.30, 0.36, 0.55), Color(0.16, 0.20, 0.32)],
	"rain": [Color("56657A"), Color("A3AEBC"), Color("7C8C80"), Color("D8E0EA"), 0.78, Color(0.62, 0.66, 0.72), Color(0.66, 0.71, 0.77)],
}

var viewport: SubViewport
var world: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
const FIGURES := 1 << 10        # the layer of whoever stands in the night light
var env: Environment
var mood: String = "day"
var t: float = 0.0
var _sky_material: ProceduralSkyMaterial
var _plain_cache: Dictionary = {}
var _spinners: Array = []   # [node, axis, speed]
var _bobbers: Array = []    # [node, base_y, amp, speed, phase]
var _drifters: Array = []     # [cloud, metres a second]
var _still: Array = []      # nodes to join on the next frame (see join_still)
var _still_owner: Object
var _ground: ShaderMaterial
var _spots: Array = []
var _spot_kinds: Array = []
var _fov: float = 40.0
var _board: Vector2 = Vector2.ZERO   # a stage behind a board (see fill_board)
var _blobs: Array = []      # [who, shadow, radius]: soft shadows on Low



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
	for entry: Array in _drifters:
		(entry[0] as Node3D).position.x = wrapf((entry[0] as Node3D).position.x + float(entry[1]) * delta, -48.0, 48.0)
	for i in range(_blobs.size() - 1, -1, -1):
		var who: Node3D = _blobs[i][0] if is_instance_valid(_blobs[i][0]) else null
		var blob: MeshInstance3D = _blobs[i][1]
		if who == null or not who.is_inside_tree():
			blob.queue_free()
			_blobs.remove_at(i)
			continue
		blob.visible = who.is_visible_in_tree() and not (who.has_meta("in_air") and who.get_meta("in_air"))
		blob.global_position = who.global_position + Vector3(0.0, 0.03, 0.0)


## Low graphics have no shadows: a soft dark spot under whoever stands there,
## so nobody seems to float.
func add_blob_shadow(who: Node3D, radius: float, always: bool = false) -> void:
	if who == null or GraphicsSettings.get_level() != "low" and not always:
		return
	var blob := MeshInstance3D.new()
	blob.mesh = NatureMeshes.shadow_mesh()
	blob.scale = Vector3(radius * 2.0, 1.0, radius * 2.0)
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(blob)
	_blobs.append([who, blob, radius])


## Everything standing in the world now never moves again, except what
## `owner` keeps in its variables: on the next frame it is joined into a few
## meshes (see StaticBatch). Colours may still be changed until then.
func join_still(owner: Object = null) -> void:
	_still.append_array(world.get_children())
	_still_owner = owner


func _join_now() -> void:
	var keep: Array = StaticBatch.held_by(_still_owner) if is_instance_valid(_still_owner) else []
	for entry: Array in _spinners + _bobbers + _drifters:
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
	_fov = fov
	_aim()
	camera.look_at(at, Vector3.UP)


## Behind a board of 1600x900 on a screen of any shape: the stage reaches `spare`
## beyond the board on each side, and the board shows just what it always showed.
func fill_board(spare: Vector2) -> void:
	_board = size if _board == Vector2.ZERO else _board
	position = -spare
	size = _board + spare * 2.0
	_aim()


## The angle of a look belongs to the board's height; on a taller screen (4:3) the
## board's width decides, or its sides would be lost.
func _aim() -> void:
	var tall := _board != Vector2.ZERO and size.x / size.y < _board.x / _board.y - 0.001
	camera.keep_aspect = Camera3D.KEEP_WIDTH if tall else Camera3D.KEEP_HEIGHT
	camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(_fov) * 0.5) * _board.x / _board.y)) if tall else _fov


## A point in the 3D world -> a point in this control's own coordinates
## (the activity's 1600x900 board when the stage fills it).
func project(pos: Vector3) -> Vector2:
	var vp_size := Vector2(viewport.size)
	if vp_size.x <= 0.0:
		return Vector2.ZERO
	var p := camera.unproject_position(pos)
	return p * (size / vp_size) + (position if _board != Vector2.ZERO else Vector2.ZERO)


func is_behind(pos: Vector3) -> bool:
	return camera.is_position_behind(pos)


## A point on this control -> where it meets the flat ground at height y.
func ground_point(local: Vector2, y: float = 0.0) -> Vector3:
	var vp_size := Vector2(viewport.size)
	if _board != Vector2.ZERO:
		local -= position
	var p := local * (vp_size / size) if size.x > 0.0 else local
	var origin := camera.project_ray_origin(p)
	var dir := camera.project_ray_normal(p)
	if absf(dir.y) < 0.0001:
		return origin
	var k := (y - origin.y) / dir.y
	return origin + dir * maxf(k, 0.0)


## A point on this control -> the place so many metres before the camera there.
func before(local: Vector2, metres: float) -> Vector3:
	if _board != Vector2.ZERO:
		local -= position
	var p := local * (Vector2(viewport.size) / size)
	var way := camera.project_ray_normal(p)
	return camera.project_ray_origin(p) + way * metres / maxf(0.01, way.dot(-camera.global_basis.z))


## How many metres a length on this control is, so far before the camera.
func metres_of(length: float, metres: float) -> float:
	return before(Vector2(800.0 + length, 450.0), metres).distance_to(before(Vector2(800.0, 450.0), metres))


# =============================================================================
# Sky, light, ground, water
# =============================================================================

static var _undrawn: Array[Sky] = []


## Godot 4.6.3 (Compatibility): a sky that is freed before it was drawn once leaves its two pictures of light in the graphics memory for ever. A stage can be gone that soon: the writing games build the
## maktab and take their own place instead in the same moment, every time one opens. So each new sky is held until one picture was drawn.
static func _keep_until_drawn(sky: Sky) -> void:
	if DisplayServer.get_name() == "headless":      # (nothing is ever drawn there)
		return
	if _undrawn.is_empty() and not RenderingServer.frame_post_draw.is_connected(_drawn):
		RenderingServer.frame_post_draw.connect(_drawn, CONNECT_ONE_SHOT)      # (never a lambda here: when the game ends before the next picture, one that still waits breaks the end)
	_undrawn.append(sky)


static func _drawn() -> void:
	_undrawn.clear()


func _build_sky_and_light() -> void:
	_sky_material = ProceduralSkyMaterial.new()
	_sky_material.sky_curve = 0.12
	_sky_material.sun_angle_max = 20.0
	var sky := Sky.new()
	_keep_until_drawn(sky)
	sky.sky_material = _sky_material
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.75
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_light_energy = 0.8
	env.fog_density = 0.0016
	env.fog_sky_affect = 0.0
	if GraphicsSettings.get_level() != "low":
		env.glow_enabled = true
		env.glow_intensity = 0.6
		env.glow_bloom = 0.0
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


## "day", "morning", "clear", "evening", "night" or "rain"; blend 0..1 eases toward it.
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
	# No glow on Low to lift the picture: a little more light instead.
	var low: bool = GraphicsSettings.get_level() == "low"
	sun.light_energy = lerpf(sun.light_energy, float(m[4]) * (1.3 if low else 1.0), b)
	env.ambient_light_energy = 0.86 if low else 0.75
	env.ambient_light_color = env.ambient_light_color.lerp(m[5], b) if b < 1.0 else m[5]
	env.fog_light_color = env.fog_light_color.lerp(m[6], b) if b < 1.0 else m[6]


## The ground of the place: grass (or sand, when `color` is a brown one)
## that shows no pattern. add_patch draws yards and lanes into it.
func add_ground(color: Color, size_xz: Vector2 = Vector2(120, 120), y: float = 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	node.mesh = plane
	node.position = Vector3(0.0, y, 0.0)
	var sandy := color.r > color.g
	_ground = NatureMeshes.make_land([color.darkened(0.24), color.lightened(0.08), color.lerp(Color("C9C56A"), 0.45) if not sandy else color.darkened(0.12),
		Color("8A6440") if not sandy else color.darkened(0.30), Color("DDB98A") if not sandy else color.lightened(0.18), 1.0 if sandy else 0.0])
	node.material_override = _ground
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)
	if y == 0.0:
		_add_woods()
	return node


## Two rows of far woods in the haze, where the land ends.
func _add_woods() -> void:
	for k in 22:
		var far := k % 2
		var row := add_nature("treeline", Vector3(-84.0 + 8.0 * float(k), 0.0, -44.0 - 12.0 * float(far)), 1.7 + 0.5 * float(far), 0.0)
		row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A trodden yard (oval) or a lane (box) in the ground, with a ragged edge.
## Eight of these at most, ponds and canals included.
func add_patch(center: Vector3, size_xz: Vector2, oval: bool = true) -> void:
	_add_spot(center, size_xz, 0.0 if oval else 1.0)


func _add_spot(center: Vector3, size_xz: Vector2, kind: float) -> void:
	if _ground == null or _spots.size() >= 8:
		return
	_spots.append(Vector4(center.x, center.z, size_xz.x * 0.5, size_xz.y * 0.5))
	_spot_kinds.append(kind)
	var spots := _spots.duplicate()
	var kinds := _spot_kinds.duplicate()
	while spots.size() < 8:
		spots.append(Vector4(0, 0, 1, 1))
		kinds.append(0.0)
	_ground.set_shader_parameter("spots", _spots.size())
	_ground.set_shader_parameter("spot", spots)
	_ground.set_shader_parameter("spot_kind", kinds)


## Still water with a ragged shore: an oval pond, or a canal (oval = false).
## `deep` and `shallow` paint it; `shore` lays a muddy bank in the ground.
func add_water(center: Vector3, size_xz: Vector2, oval: bool = true, deep: Color = Color("17667A"), shallow: Color = Color("8CC0A0"), shore: bool = true) -> MeshInstance3D:
	if shore:
		_add_spot(center, size_xz + Vector2(1.3, 1.1), 2.0 if oval else 3.0)
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz * 1.08
	node.mesh = plane
	node.position = center
	var material := NatureMeshes.make_water("stage")
	material.set_shader_parameter("deep", deep)
	material.set_shader_parameter("middle", deep.lerp(shallow, 0.38))
	material.set_shader_parameter("shallow", shallow)
	material.set_shader_parameter("sky", _sky_material.sky_horizon_color)
	material.set_shader_parameter("shape", 2 if oval else 3)
	material.set_shader_parameter("size", size_xz)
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


## The material of a kind: a real model brings its own.
func prop_material(kind: String) -> Material:
	if PremiumMeshes.has_kind(kind):
		return PremiumMeshes.get_material(kind)
	if NatureMeshes.has_alias(kind):
		return NatureMeshes.alias_material(kind)
	return KitMeshes.plain_material()


## A VillageMeshes plant or a premium village model ("house_tin", "mosque",
## "mango", "haystack", "boat", ...).
func add_village(kind: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	kind = PremiumMeshes.variant(kind, pos)
	node.mesh = VillageMeshes.get_mesh(kind)
	node.material_override = prop_material(kind)
	_place(node, pos, s, rot_y, parent)
	return node


## A plant or rock of the nature set ("mango", "bush_pink", "reed", ...).
func add_nature(kind: String, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = NatureMeshes.get_mesh(kind)
	node.material_override = NatureMeshes.plant_material()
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


## Doel, the premium 3D model (it flaps when it is moved fast). She looks along +X.
func add_doel(pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	return _add_bird(DOEL_SCENE, pos, s, rot_y, parent)


## The hoopoe (tools/blender/characters/build_hudhud.py); she looks along +X as Doel does.
func add_hudhud(pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	return _add_bird(HUDHUD_SCENE, pos, s, rot_y, parent)


func _add_bird(scene: String, pos: Vector3, s: float, rot_y: float, parent: Node3D) -> Node3D:
	var packed := load(scene) as PackedScene
	var node := packed.instantiate() as Node3D
	_place(node, pos, s, rot_y, parent)
	add_blob_shadow(node, 0.085 * s)
	_night_light(node, 1.1)
	return node


## Duck, hen or doel (kind 0, 1, 2) for the little visitor games.
func add_friend(kind: int, pos: Vector3, s: float = 1.0, rot_y: float = 0.0, parent: Node3D = null) -> Node3D:
	if kind % 3 == 2:
		return add_doel(pos, s, rot_y, parent)
	# Doel looks along +X, so a friend does too.
	var friend := Node3D.new()
	var critter := Critter.new()
	critter.setup("duck" if kind % 3 == 0 else "hen", ["idle", "idle", "eat", "flap"] if kind % 3 == 0 else ["idle", "eat", "idle", "flap"])
	critter.rotation.y = PI * 0.5
	friend.add_child(critter)
	_place(friend, pos, s, rot_y, parent)
	return friend


func _place(node: Node3D, pos: Vector3, s: float, rot_y: float, parent: Node3D) -> void:
	node.position = pos
	node.rotation.y = rot_y
	node.scale = Vector3.ONE * s
	(parent if parent != null else world).add_child(node)


## The child's own hero (the outfit they picked), playing `anims` (first found).
## The child's own hero; or, to try something on, the `wear` outfit in colour `dye`.
func add_hero(pos: Vector3, rot_y: float = 0.0, anims: Array[String] = ["Idle"], s: float = 1.0, wear: String = "", dye: int = 0) -> Node3D:
	var outfit := wear if not wear.is_empty() else HeroProfile.get_outfit()
	var profile: Dictionary = ThemeRegistryScript.NATURE_PLAYER_VARIANTS.get(outfit, {})
	var scene_path := str(profile.get("base_scene_path", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return null
	var packed := load(scene_path) as PackedScene
	var hero := packed.instantiate() as Node3D if packed else null
	if hero == null:
		return null
	PlayerOutfits.apply(hero, outfit, dye if not wear.is_empty() else HeroProfile.get_color_index())
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	_place(hero, pos, float(player_profile.get("visual_scale", 0.44)) * s, rot_y, null)
	play_anim(hero, anims)
	for player: AnimationPlayer in hero.find_children("*", "AnimationPlayer", true, false):
		player.advance(0.0)   # (never a moment with the arms stretched out)
	add_blob_shadow(hero, 0.42 * s)
	_night_light(hero, 1.9)
	return hero


## At night the hero and Doel stand in a soft warm light of their own (their layer only: nothing else is lit twice).
func _night_light(node: Node3D, up: float) -> void:
	if mood != "night":
		return
	for part: Node in node.find_children("*", "GeometryInstance3D", true, false):
		(part as GeometryInstance3D).layers |= FIGURES
	var lamp := OmniLight3D.new()
	lamp.name = "NightLight"
	lamp.light_color = Color("FFE2B4")
	lamp.light_energy = 1.5
	lamp.light_specular = 0.0
	lamp.omni_range = 4.2
	lamp.light_cull_mask = FIGURES
	node.add_child(lamp)
	lamp.global_position = node.global_position + Vector3(0.0, up, 0.0) + Vector3(-0.5, 0.0, 1.7)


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


## A leafy bush.
func add_bush(pos: Vector3, s: float = 1.0, _color: Color = Color("3E8E41"), parent: Node3D = null) -> MeshInstance3D:
	return add_nature("bush", pos, s, pos.x * 1.7 + pos.z, parent)


## A few soft clouds far away.
func add_clouds(count: int = 4, height: float = 14.0, depth: float = -40.0) -> void:
	var kinds := ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"]
	for i in count:
		var node := add_kit(kinds[i % kinds.size()], Vector3(-30.0 + 60.0 * float(i) / maxf(1.0, float(count - 1)), height + 3.0 * float(i % 2), depth - 6.0 * float(i % 3)), 2.4 + 0.6 * float(i % 2))
		if node:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# They drift: so slowly that nobody looks up from a letter.
			_drifters.append([node, 0.25 + 0.12 * float(i % 3)])
