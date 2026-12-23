extends Node3D
## Test only: the six premium outfits side by side play every clip, then
## Doel plays its clips. For the animation video:
##   godot --rendering-method gl_compatibility --path . --resolution 1600x900 \
##     res://tests/kid_anim_demo.tscn --write-movie anim.avi --fixed-fps 30
## KID_DEMO_SHOT=<folder> saves one picture of the lineup instead and quits.

const OUTFITS: Array[String] = ["bd_panjabi", "bd_lungi", "bd_school", "bd_salwar", "bd_frock", "bd_school_girl"]
const KID_CLIPS: Array[String] = [
	"Idle", "Wave", "Walk", "Run", "Jump_Start", "Celebrate", "Clap", "Think", "Point",
	"LookAround", "Reading", "Fishing", "Digging", "Cycling", "Rowing", "RideDrive", "Talk", "Happy",
]
const DOEL_CLIPS: Array[String] = [
	"Idle", "Talk", "HeadTilt", "HappyJump", "WingCelebrate", "Fly", "Hover", "Point", "Surprise", "Think", "Sleep",
]
const SECONDS := 2.6

var _kids: Array[Node3D] = []
var _doel: Node3D
var _label: Label
var _cam: Camera3D


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("CFE8F4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.86, 0.82)
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 28, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 20)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("A9D18E")
	ground.material_override = gm
	add_child(ground)
	var Registry: Script = load("res://scripts/theme/theme_registry.gd")
	var Outfits: Script = load("res://scripts/player/player_outfits.gd")
	var x := -float(OUTFITS.size() - 1) * 0.75
	for outfit in OUTFITS:
		var profile: Dictionary = Registry.get("NATURE_PLAYER_VARIANTS").get(outfit, {})
		var kid := (load(str(profile.get("base_scene_path"))) as PackedScene).instantiate() as Node3D
		kid.scale = Vector3.ONE * 0.45
		kid.position = Vector3(x, 0, 0)
		add_child(kid)
		Outfits.call("apply", kid, outfit, 1)
		_kids.append(kid)
		x += 1.5
	_cam = Camera3D.new()
	_cam.fov = 32
	add_child(_cam)
	_cam.position = Vector3(0, 1.4, 9.5)
	_cam.look_at(Vector3(0, 0.8, 0))
	var layer := CanvasLayer.new()
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(40, 30)
	_label.add_theme_font_size_override("font_size", 44)
	_label.add_theme_color_override("font_color", Color("23324A"))
	layer.add_child(_label)
	_run.call_deferred()


func _play(node: Node, clip: String) -> void:
	for found in node.find_children("*", "AnimationPlayer", true, false):
		var player := found as AnimationPlayer
		if player.has_animation(clip):
			player.play(clip, 0.2)


func _run() -> void:
	await get_tree().process_frame
	var shot := OS.get_environment("KID_DEMO_SHOT")
	if not shot.is_empty():
		for kid in _kids:
			_play(kid, "Idle")
		for i in 30:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot + "/six_outfits.png")
		get_tree().quit(0)
		return
	for clip in KID_CLIPS:
		_label.text = "Kids: " + clip
		for kid in _kids:
			_play(kid, clip)
		await get_tree().create_timer(SECONDS).timeout
	for kid in _kids:
		kid.queue_free()
	_doel = (load("res://assets/premium/characters/doel.tscn") as PackedScene).instantiate() as Node3D
	_doel.set("auto_fly", false)
	_doel.scale = Vector3.ONE * 3.2
	_doel.rotation.y = -PI * 0.25
	add_child(_doel)
	_cam.position = Vector3(0, 1.3, 5.0)
	_cam.look_at(Vector3(0, 0.6, 0))
	for clip in DOEL_CLIPS:
		_label.text = "Doel: " + clip
		_play(_doel, clip)
		await get_tree().create_timer(SECONDS).timeout
	get_tree().quit(0)
