extends Control
## Takes the little pictures of what a run collects (MissionTracker) and of the feast days (FestivalBadge),
## of the game's own models, without a background.
##   godot --path . --rendering-method gl_compatibility --resolution 1280x768 res://tools/godot/goal_pictures.tscn
## Writes T_Goals.webp, in the order of MissionTracker.PIECES.

const Tracker = preload("res://scripts/learning/mission_tracker.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const Firefly = preload("res://scripts/ui/mini_games/firefly_catch.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
## name -> [folder ("" the village), model, turn (3), colour or null]
const THINGS := {
	"plank": ["", "sanko_plank", Vector3(0.75, 0.55, 0.0)], "parcel": ["", "gift_boxes", Vector3(0.0, 0.4, 0.0)],
	"gem": ["treasure", "jewel_a", Vector3(0.35, 0.3, 0.0), Color("E8413C")], "balloon": ["fair", "letter_balloon", Vector3.ZERO, Color("F0533F")],
	"firefly": ["fly", "firefly", Vector3(0.25, 0.35, 0.0)], "sky_balloon": ["", "hot_balloon", Vector3.ZERO],
	"crescent": ["", "crescent", Vector3.ZERO, Color("FFC93A")], "kite": ["", "kite_red", Vector3(0.0, 0.0, 0.35)], "flag": ["", "bd_flag", Vector3.ZERO], "lantern": ["", "feast_lantern", Vector3(0.0, 0.3, 0.0)],
}


func _ready() -> void:
	GraphicsSettings.set_level("high")
	var one := Tracker.PIECE
	var sheet := Image.create_empty(one * Tracker.PIECES.size(), one, false, Image.FORMAT_RGBA8)
	for i in Tracker.PIECES.size():
		var what: Array = THINGS[Tracker.PIECES[i]]
		var stage: Control = Stage3D.new()
		stage.set("stretch_shrink", 1)
		stage.size = Vector2.ONE * one * 3.0
		add_child(stage)
		stage.viewport.transparent_bg = true
		stage.env.background_mode = Environment.BG_CLEAR_COLOR
		stage.env.glow_enabled = false
		stage.env.fog_enabled = false
		stage.env.ambient_light_color = Color(0.95, 0.93, 0.90)
		stage.env.ambient_light_energy = 0.9
		stage.sun.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
		var node: MeshInstance3D
		if str(what[0]).is_empty():
			node = stage.call("add_village", what[1], Vector3.ZERO)
			if what.size() > 3:
				var gold := StandardMaterial3D.new()
				gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				gold.albedo_color = what[3]
				node.material_override = gold
		else:
			node = MeshInstance3D.new()
			node.mesh = PlaceStage.model(what[1], "res://assets/premium/%s/" % ("games" if what[0] == "fly" else what[0]))
			if what[0] == "fly":
				var look := PlaceStage.made(Firefly.FLY_SHADER)
				look.set_shader_parameter("own", 1.0)
				node.material_override = look
			else:
				var look := StandardMaterial3D.new()
				look.vertex_color_use_as_albedo = what[0] == "treasure"
				look.albedo_color = what[3]
				look.roughness = 0.15
				look.rim_enabled = true
				look.emission_enabled = true
				look.emission = what[3]
				look.emission_energy_multiplier = 0.18
				node.material_override = look
			stage.world.add_child(node)
		node.rotation = what[2]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var box := node.global_transform * node.get_aabb()
		stage.call("look", box.get_center() + Vector3(0.0, 0.18, 1.0).normalized() * box.size.length() * 3.0, box.get_center(), 19.0)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		for y in shot.get_height():
			for x in shot.get_width():   # (what is half there was mixed with nothing)
				var c := shot.get_pixel(x, y)
				if c.a > 0.0 and c.a < 1.0:
					shot.set_pixel(x, y, Color(minf(1.0, c.r / c.a), minf(1.0, c.g / c.a), minf(1.0, c.b / c.a), c.a))
		var used := shot.get_used_rect()
		var side := maxi(used.size.x, used.size.y) + 6
		var square := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
		square.blit_rect(shot, used, (Vector2i(side, side) - used.size) / 2)
		square.resize(one, one, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(square, Rect2i(0, 0, one, one), Vector2i(one * i, 0))
		stage.queue_free()
	sheet.save_png(Tracker.SHEET)
	print("goals: ", sheet.get_size())
	get_tree().quit()
