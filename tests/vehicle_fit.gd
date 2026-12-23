extends Node3D
## Test only: how a child sits in a vehicle. Four views of one moment, or a
## sheet of the six outfits.
##   VEHICLE=car:jeep|bike:bicycle|boat:dingi|plane:small  OUT=<png>
##   OUTFITS=1 one view for each outfit   LEVEL=low|medium|high   AT=<seconds>  STEER=-1..1

const VehicleRig = preload("res://scripts/adventure/vehicle_rig.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const Outfits = preload("res://scripts/player/player_outfits.gd")
const Themes = preload("res://scripts/theme/theme_registry.gd")
const VIEWS := [Vector3(2.4, 1.3, -2.6), Vector3(2.9, 0.9, 0.2), Vector3(-1.8, 1.6, 3.0), Vector3(0.0, 1.6, -3.6)]


func _env(name: String, fallback: String) -> String:
	var value := OS.get_environment(name)
	return fallback if value.is_empty() else value


func _ready() -> void:
	GraphicsSettings.set_level(_env("LEVEL", "high"))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("BFD9E8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.80, 0.84, 0.92)
	env.environment.ambient_light_energy = 0.6
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_color = Color("FFF4E2")
	sun.shadow_enabled = true
	add_child(sun)
	var parts := _env("VEHICLE", "car:jeep").split(":")
	var outfits: Array = ["bd_panjabi", "bd_lungi", "bd_school", "bd_salwar", "bd_frock", "bd_school_girl"] if _env("OUTFITS", "") == "1" else [_env("OUTFIT", "bd_salwar")]
	var six := outfits.size() > 1
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(1500, 1000)
	var grid := GridContainer.new()
	grid.columns = 3 if six else 2
	add_child(grid)
	for i in 6 if six else 4:
		var box := SubViewportContainer.new()
		box.stretch = true
		box.custom_minimum_size = Vector2(1488.0 / grid.columns, 497)
		grid.add_child(box)
		var view := SubViewport.new()
		view.msaa_3d = Viewport.MSAA_4X
		box.add_child(view)
		var eye := Camera3D.new()
		eye.fov = 38.0
		view.add_child(eye)
		var at := Vector3(12.0 * float(i) if six else 0.0, 0.85 if parts[0] != "plane" else 0.35, 0.0)
		var far := {"bike": 1.05, "plane": 1.45}.get(parts[0], 1.35) as float
		eye.look_at_from_position(at + (VIEWS[0] if six else VIEWS[i]) * far, at)
	for i in outfits.size():
		var ride := Node3D.new()
		ride.position.x = 12.0 * float(i)
		add_child(ride)
		_seat(ride, parts[0], parts[1], str(outfits[i]))
	await get_tree().create_timer(float(_env("AT", "1.5"))).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_env("OUT", "user://fit.png"))
	get_tree().quit()


func _seat(ride: Node3D, mode: String, id: String, outfit: String) -> void:
	var profile: Dictionary = Themes.NATURE_PLAYER_VARIANTS[outfit]
	var hero := (load(str(profile["base_scene_path"])) as PackedScene).instantiate() as Node3D
	hero.name = "VisualRig"
	Outfits.apply(hero, outfit, 1)
	hero.scale = Vector3.ONE * 0.58
	hero.rotation.y = PI
	ride.add_child(hero)
	var pose := "drive"
	if mode == "plane":
		var plane := PlaneRig.new()
		plane.setup(null, ride, id, "sky")
	else:
		var info := VehicleCatalog.get_info(mode, id).duplicate()
		info.merge({"mode": mode, "color": VehicleCatalog.COLORS[int(info["color"])], "trim": int(_env("TRIM", "0")), "sticker": _env("STICKER", "star")}, true)
		var rig := VehicleRig.new()
		rig.preview_speed = 7.0
		rig.setup(null, ride, info)
		pose = str(rig.vehicle.get_meta("pose"))
	var player := hero.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.play(str({"pedal": "Cycling", "row": "Rowing"}.get(pose, "RideDrive")))
