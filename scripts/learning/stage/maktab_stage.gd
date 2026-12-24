extends Node3D
## MaktabStage - the village maktab, where the lessons begin: a sunlit hall with
## arched windows, carpets, rehals and books, the imam teaching, pupils reading,
## the child's own hero in front and Doel as a classmate.
##
## The room is one mesh with one picture and one light map (tools/blender/maktab:
## Cycles worked out the morning sun beforehand), so it costs one draw call and no
## lights. The curtains sway in its shader, the fans turn, the village lies
## outside the windows. Nothing here knows an answer: the letters and buttons
## stay 2D in front of the green board (see StagePresets).

const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const KidCharacter = preload("res://scripts/player/kid_character.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const DIR := "res://assets/premium/maktab/"

## The floor lies a little over the grass outside.
const FLOOR := 0.05
const SIZE := 1.7
## Who sits where (the rehals in room.py stand in front of these places): place, turn in degrees (0 looks at the child).
const HERO := [Vector3(6.5, FLOOR + 0.09, 0.2), -36.0]
const CLASS := [
	["maktab_imam", Vector3(5.5, FLOOR + 0.15, -4.4), -24.0, ["maktab_teach", "maktab_teach", "maktab_read"]],
	["maktab_boy", Vector3(-6.7, FLOOR + 0.09, -4.5), 72.0, ["maktab_read", "maktab_say", "maktab_listen"]],
	["maktab_girl", Vector3(-6.9, FLOOR + 0.09, -2.4), 80.0, ["maktab_say", "maktab_read", "maktab_read", "maktab_listen"]],
	["maktab_girl_b", Vector3(7.9, FLOOR + 0.09, -2.5), -78.0, ["maktab_read", "maktab_listen", "maktab_say"]],
	["maktab_boy_b", Vector3(3.9, FLOOR + 0.09, -1.9), -58.0, ["maktab_listen", "maktab_read", "maktab_say"]],
]
## Doel's places: her own wooden perch (never a book), the sill of the left window, the carpet beside the hero.
const PERCHES: Array[Vector3] = [Vector3(-6.55, FLOOR + 0.76, 1.2), Vector3(-5.5, 2.26, -6.72), Vector3(4.9, FLOOR + 0.07, 1.35)]
const DOEL_TURN: Array[float] = [-0.75, -1.1, 0.15]
## The camera of a lesson's start, and where its short way in begins.
const VIEW := [Vector3(0.0, 4.6, 9.6), Vector3(0.0, 3.6, -3.0), 52.0]
const VIEW_IN := [Vector3(4.2, 1.9, 3.9), Vector3(5.9, 1.05, -0.3), 42.0]

const SHADER := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D light : source_color, filter_linear_mipmap, repeat_disable;
uniform float even = 0.0;
// How far the carpets step back behind the buttons of a game (their strips lie together in the atlas).
uniform float calm = 0.0;
void vertex() {
	// Cloth: the looser, the smaller the alpha (1 = still, 0 = shines by itself).
	float loose = COLOR.a > 0.15 && COLOR.a < 0.97 ? 1.0 - COLOR.a : 0.0;
	VERTEX += loose * vec3(0.10, 0.0, 0.10) * vec3(sin(TIME * 1.1 + VERTEX.z * 1.3 + VERTEX.y * 0.8), 0.0, sin(TIME * 0.9 + VERTEX.x * 1.7 + VERTEX.y * 0.9));
}
void fragment() {
	// The Compatibility renderer paints in sRGB numbers: there 1.37 is twice the light.
	vec3 tint = OUTPUT_IS_SRGB ? COLOR.rgb : mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	vec3 lit = even > 0.0 ? vec3(even) : (COLOR.a < 0.15 ? vec3(1.12) : texture(light, UV2).rgb * (OUTPUT_IS_SRGB ? 1.37 : 2.0));
	vec3 cloth = texture(atlas, UV).rgb;
	if (calm > 0.0 && UV.y > 0.0791 && UV.y < 0.5752) {
		cloth = mix(cloth, vec3(0.13, 0.42, 0.37) * (0.80 + 0.5 * dot(cloth, vec3(0.33))), calm);
	}
	ALBEDO = cloth * tint * lit;
}
"""
const BEAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	// The sheets lie in the plain strip of the atlas: 0..1 from the sill to the arch.
	float up = (0.0762 - UV.y) / 0.0117;
	float side = smoothstep(0.0, 0.25, up) * smoothstep(1.0, 0.75, up);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * side * (0.085 + 0.012 * sin(TIME * 0.5 + UV.x * 3.0));
}
"""

## The hall as a lesson begins: only the imam and the child, near, on both sides
## of the letter cards, and Doel in front on the carpet (never on a book).
const LESSON_HERO := [Vector3(4.15, FLOOR + 0.09, 2.8), -40.0]
const LESSON_IMAM := ["maktab_imam", Vector3(-3.85, FLOOR + 0.15, 2.7), 40.0, ["maktab_listen", "maktab_read"]]
const LESSON_DOEL := Vector3(-4.72, FLOOR + 0.04, 3.45)
const LESSON_VIEW := [Vector3(0.0, 3.55, 10.6), Vector3(0.0, 2.72, 0.0), 45.0]
const LESSON_VIEW_IN := [Vector3(2.3, 1.9, 6.6), Vector3(4.2, 1.1, 2.6), 40.0]

## The way in is shown (not in a test scene, unless a test asks for it). The first one after the start is longer.
static var ways_in: bool = Tutorial.active()
static var _been_here: bool = false
## The places whose way in has been seen. It lives here, not in PlaceActivity: a game's script is held
## by nobody, and Godot 4.6 ends its clean-up at exit too early when such a script has a static Dictionary.
static var been_in: Dictionary = {}
static var sprites: Dictionary = {}     # and the small pictures of the letter workshops (JoinWorld)

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}

var stage: Control
var life: Node3D
var hero: Node3D
var doel: Node3D
var page: MeshInstance3D
var _player: AnimationPlayer
var _hero_wait: float = 9.0
var _doel_wait: float = 7.0
var _doel_at: int = 0
var _voice: CanvasItem
var _flight: Tween
var _way_in: Tween
var _lesson: bool = false
var _imam: Dictionary = {}
var _shown: bool = false      # the imam shows a card now


## Fills a stage (StagePresets "maktab").
## lesson: the start of a mission, not the hall of a game.
static func build(into: Control, lesson: bool = false) -> Node3D:
	var room := new() as Node3D
	room.set("_lesson", lesson)
	room.name = "Maktab"
	room.set("stage", into)
	into.world.add_child(room)
	room.call("_fill")
	return room


## The maktab of a stage, or null.
static func of(from: Control) -> Node3D:
	return from.world.get_node_or_null("Maktab") if from and is_instance_valid(from) else null


static func mesh(part: String) -> Mesh:
	if not _meshes.has(part):
		var root := (load(DIR + part + ".glb") as PackedScene).instantiate()
		_meshes[part] = (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		root.free()
	return _meshes[part]


## even: a steady light instead of the light map (things that move).
## light: another arrangement of the hall has a light map of its own.
static func material(even: float = 0.0, light: String = "L_Maktab") -> ShaderMaterial:
	var key: Variant = even if light == "L_Maktab" else light
	if not _materials.has(key):
		var shader := Shader.new()
		shader.code = SHADER if even >= 0.0 else BEAM_SHADER
		var made := ShaderMaterial.new()
		made.shader = shader
		if even >= 0.0:
			made.set_shader_parameter("atlas", load(DIR + "T_Maktab.png"))
			made.set_shader_parameter("light", load(DIR + light + ".png"))
			made.set_shader_parameter("even", even)
		_materials[key] = made
	return _materials[key]


## 0 the carpets in full colour .. 1 one quiet tone.
func calm(amount: float) -> void:
	material(0.0, "L_MaktabLesson" if _lesson else "L_Maktab").set_shader_parameter("calm", amount)


func _piece(part: String, at: Vector3, even: float = 0.0, parent: Node3D = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh(part)
	node.material_override = material(even)
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _fill() -> void:
	var low: bool = GraphicsSettings.get_level() == "low"
	stage.call("look", Vector3(0.0, 4.6, 9.0), Vector3(0.0, 2.2, -3.0), 50.0)
	stage.call("set_mood", "morning")
	# The shadows are in the light map already; the sun only gives the faces their shape.
	stage.sun.shadow_enabled = false
	# (In a lesson it comes from the front: the imam and the child turn to the cards, away from the window.)
	stage.sun.look_at_from_position(Vector3.ZERO, Vector3(-0.15, -0.55, -0.80) if _lesson else Vector3(0.8, -0.75, -0.35))
	stage.sun.light_energy *= 1.25 if _lesson else 0.80
	stage.env.ambient_light_color = Color(0.86, 0.82, 0.76)
	stage.env.ambient_light_energy = 0.92
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR   # the light map has its own shoulder
	if _lesson:
		_piece("maktab_lesson", Vector3(0, FLOOR, 0)).material_override = material(0.0, "L_MaktabLesson")
	else:
		_piece("maktab_room", Vector3(0, FLOOR, 0))
	calm(0.55)
	for x: float in [-4.8, 4.8]:
		var fan := _piece("maktab_fan", Vector3(x, 6.75, -2.4), 0.92)
		fan.scale = Vector3.ONE * 0.95
		stage.call("spin", fan, Vector3.UP, 0.8 if _lesson else 1.5)
	if not low:
		var beams := _piece("maktab_beams", Vector3(0, FLOOR, 0), -1.0)
		beams.sorting_offset = 10.0
	_village()
	life = Animals.new()
	life.name = "Life"
	add_child(life)
	for one: Array in ([LESSON_IMAM] if _lesson else CLASS):
		var who: Dictionary = life.call("add", one[0], one[1], "stay", {"yaw": deg_to_rad(one[2]), "size": SIZE, "clips": one[3], "first": one[3][0], "baked": true})
		if _lesson:
			_imam = who
	life.call("ready_up")
	_seat_hero()


## Fields, homes and palms outside, in the morning.
func _village() -> void:
	stage.call("add_ground", Color("86C35C"))
	stage.call("add_patch", Vector3(-6.0, 0, -22.0), Vector2(60.0, 4.0), false)
	for one: Array in [["house_tin_b", Vector3(-11.5, 0, -30.0), 1.9, 0.35], ["house_mud_a", Vector3(12.0, 0, -29.0), 1.9, -0.3],
			["mango", Vector3(-4.0, 0, -33.0), 2.0, 0.0], ["banana", Vector3(6.6, 0, -25.0), 1.7, 0.0], ["haystack", Vector3(16.5, 0, -25.0), 1.7, 0.0],
			["mango", Vector3(-21.0, 0, -9.0), 1.9, 1.0], ["banana", Vector3(-17.0, 0, -4.5), 1.7, 0.4], ["mango", Vector3(22.0, 0, -8.0), 1.9, 2.0], ["banana", Vector3(17.5, 0, -3.0), 1.7, 2.4]]:
		stage.call("add_village", one[0], one[1], one[2], one[3])
	for one: Array in [["coconut", Vector3(-15.5, 0, -27.0), 1.7], ["coconut_b", Vector3(8.8, 0, -34.0), 1.9], ["coconut", Vector3(18.5, 0, -33.0), 1.8], ["coconut_b", Vector3(-19.0, 0, -13.0), 1.6], ["coconut", Vector3(20.0, 0, -13.0), 1.6]]:
		stage.call("add_nature", one[0], one[1], one[2], one[1].x)
	for k in 6:
		stage.call("add_bush", Vector3(-15.0 + 6.0 * float(k), 0, -20.0 - 1.4 * float(k % 2)), 1.6)
	stage.call("add_clouds", 3, 15.0, -46.0)


## The child's own hero on a cushion in front, reading, in the clothes and colour that were picked.
func _seat_hero() -> void:
	hero = make_hero()
	if hero == null:
		return
	hero.position = LESSON_HERO[0] if _lesson else HERO[0]
	hero.rotation.y = deg_to_rad(LESSON_HERO[1] if _lesson else HERO[1])
	hero.scale = Vector3.ONE * SIZE * (1.22 if _lesson else 1.0)
	add_child(hero)
	for found: Node in hero.find_children("*", "AnimationPlayer", true, false):
		_player = found as AnimationPlayer
	page = _piece("maktab_page", Vector3(0.0, 0.180 - 0.09 / SIZE, 0.335), 1.0, hero)
	page.visible = false


## The child's hero as it sits cross-legged (null for an outfit without that model); not in the scene yet.
static func make_hero(clip: String = "MaktabRead") -> Node3D:
	var outfit := HeroProfile.get_outfit()
	var scene_path := str((ThemeRegistryScript.NATURE_PLAYER_VARIANTS.get(outfit, {}) as Dictionary).get("base_scene_path", ""))
	var model := "res://assets/premium/characters/models/%s_sit.gltf" % scene_path.get_file().get_basename()
	if not ResourceLoader.exists(model):
		return null
	var hero := Node3D.new()
	hero.set_script(KidCharacter)
	hero.name = "Hero"
	hero.set("model", model)
	hero.set("clips_scene", "res://assets/premium/characters/kid_maktab.glb")
	hero.set("autoplay", clip)
	hero.call("_add_model")
	PlayerOutfits.apply(hero, outfit, HeroProfile.get_color_index())
	for found: Node in hero.find_children("*", "GeometryInstance3D", true, false):
		(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return hero


## Doel joins the class. voice: the helper that speaks for her; while that is hidden
## (another Doel leads a tour) she is not there either.
func seat_doel(voice: CanvasItem = null) -> void:
	_voice = voice
	if doel:
		return
	doel = stage.call("add_doel", LESSON_DOEL if _lesson else PERCHES[0], 3.1 if _lesson else 3.7, -0.75 if _lesson else DOEL_TURN[0])


## A letter card is heard: the imam shows it with his open hand (across: -1 the
## left end of the cards .. 1 the right end), the child looks up and listens.
func show_card(across: float) -> void:
	if not _lesson:
		return
	_shown = true
	_imam["clips"] = ["maktab_show"]
	life.call("play", _imam, "maktab_show")
	_imam["wait"] = 1.0
	create_tween().tween_property(self, "_imam_turn", deg_to_rad(LESSON_IMAM[2] + 5.0 * across), 0.5).set_trans(Tween.TRANS_SINE)
	if _player:
		_player.play("MaktabListen", 0.4)
		_hero_wait = 3.0


## It is quiet again.
func rest_card() -> void:
	if not _lesson or not _shown:
		return
	_shown = false
	_imam["clips"] = LESSON_IMAM[3]
	life.call("play", _imam, "maktab_listen")
	_imam["wait"] = 5.0
	create_tween().tween_property(self, "_imam_turn", deg_to_rad(LESSON_IMAM[2]), 0.6).set_trans(Tween.TRANS_SINE)


## A right answer: the imam smiles, nods and lays his hand on his heart, the
## child throws up its arms and claps. (Doel is the game's own.)
func cheer() -> void:
	_react("maktab_praise", 1.45, "MaktabJoy", 1.35, 2.1)


## A miss: he holds his open hand towards all the cards (never one of them), the
## child looks up again.
func invite() -> void:
	_react("maktab_show", 1.0, "MaktabListen", 1.0, 2.4)


var _reaction: int = 0


func _react(imam_clip: String, imam_speed: float, hero_clip: String, hero_speed: float, seconds: float) -> void:
	if not _lesson:
		return
	_shown = true
	_reaction += 1
	_imam["clips"] = [imam_clip]
	_imam["speed"] = imam_speed
	life.call("play", _imam, imam_clip)
	_imam["wait"] = seconds + 1.0
	if _player and _player.has_animation(hero_clip):
		_player.play(hero_clip, 0.2, hero_speed)
		_hero_wait = 2.0
	get_tree().create_timer(seconds).timeout.connect(_calm_again.bind(_reaction))


func _calm_again(reaction: int) -> void:
	if reaction != _reaction:
		return
	_imam["speed"] = 1.0
	rest_card()
	if _player:
		_player.play("MaktabListen", 0.4)


var _imam_turn: float = 0.0:
	set(value):
		_imam_turn = value
		if not _imam.is_empty():
			_imam["yaw"] = value


## Where Doel is on the screen (her words come from there).
func doel_spot() -> Vector2:
	return stage.call("project", LESSON_DOEL + Vector3(0, 0.5, 0))


## The short way in: from the hero's open book back to the whole class. then: called at its end, or when it is skipped.
func enter(then: Callable) -> void:
	var seconds := 1.3 if _been_here else 2.8
	_been_here = true
	_glide(0.0)
	_way_in = create_tween()
	_way_in.tween_method(_glide, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_way_in.finished.connect(then)


func skip_enter() -> void:
	if _way_in and _way_in.is_running():
		_way_in.custom_step(100.0)


## The view of a lesson's start.
func settle() -> void:
	calm(0.25)
	_glide(1.0)


func _glide(k: float) -> void:
	var from: Array = LESSON_VIEW_IN if _lesson else VIEW_IN
	var to: Array = LESSON_VIEW if _lesson else VIEW
	var fov := lerpf(from[2], to[2], k)
	if _lesson and stage.size.x > 0.0:
		# A squarer screen sees as much of the hall from side to side.
		fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov * 0.5)) * maxf(1.0, 16.0 / 9.0 * stage.size.y / stage.size.x)))
	stage.call("look", (from[0] as Vector3).lerp(to[0], k), (from[1] as Vector3).lerp(to[1], k), fov)


func _process(delta: float) -> void:
	if _player:
		_hero_lives(delta)
	if doel:
		_doel_lives(delta)


func _hero_lives(delta: float) -> void:
	# The leaf turns under the hand, in the last part of the reading clip.
	var at := _player.current_animation_position / maxf(0.1, _player.current_animation_length)
	var turning := _player.current_animation == "MaktabRead" and at > 0.82
	page.visible = turning
	if turning:
		page.rotation.z = PI * smoothstep(0.82, 0.99, at)
	_hero_wait -= delta
	if _hero_wait <= 0.0 and not _shown:
		var next: String = ["MaktabRead", "MaktabRead", "MaktabListen", "MaktabRead" if _lesson else "MaktabSay"][randi() % 4]
		_player.play(next, 0.5)
		_hero_wait = _player.get_animation(next).length * float(randi_range(1, 2))


## She sits on her perch while she talks; when it is quiet she visits the window and the hero's book.
func _doel_lives(delta: float) -> void:
	doel.visible = _voice == null or not is_instance_valid(_voice) or _voice.visible
	var talks := VoiceLines.is_playing()
	doel.call("set_talking", talks and _doel_at == 0)
	if _lesson:
		return   # nobody flies about while letters are heard
	_doel_wait -= delta
	if _flight and _flight.is_running():
		return
	if talks and _doel_at != 0:
		_fly_to(0)
	elif not talks and _doel_wait <= 0.0:
		_fly_to(randi_range(1, 2) if _doel_at == 0 else 0)


func _fly_to(spot: int) -> void:
	_doel_at = spot
	_doel_wait = randf_range(7.0, 12.0)
	var from := doel.position
	var to := PERCHES[spot]
	var way := to - from
	doel.rotation.y = atan2(-way.z, way.x)
	_flight = create_tween()
	_flight.tween_method(func(k: float) -> void: doel.position = from.lerp(to, k) + Vector3(0.0, 1.1 * sin(PI * k), 0.0), 0.0, 1.0, clampf(way.length() / 5.0, 0.9, 2.2)).set_trans(Tween.TRANS_SINE)
	_flight.tween_property(doel, "rotation:y", DOEL_TURN[spot], 0.25)
