extends Control
## Makes the two pictures of Book Uncle's memory (3.32) out of the real night harbour of stage 2 (FarewellHarbour), seen with the eyes of the child: so it fits every hero.
##   godot --rendering-method gl_compatibility --resolution 1280x720 res://tools/godot/memory_shot.tscn   ->  assets/premium/ui/play/T_Memory_*.webp

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Harbour = preload("res://scripts/learning/town/farewell_harbour.gd")
const VIEWS := {"quay": [Vector3(13.0, 3.4, 11.6), Vector3(1.6, 2.5, 0.6), 44.0], "uncle": [Vector3(1.5, 1.75, 6.3), Vector3(0.75, 1.55, 3.0), 38.0]}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("high")
	var stage: Control = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	var port: Node3D = Harbour.build_night(stage)
	port.hero.visible = false
	port.doel.visible = false
	for name_: String in VIEWS:
		stage.call("look", VIEWS[name_][0], VIEWS[name_][1], VIEWS[name_][2])
		await get_tree().create_timer(1.2).timeout
		if name_ == "uncle":
			for who: String in ["student_girl", "visitor_child", "student_boy"]:      # (they would stand before him)
				port.send_away(who)
			await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
		image.save_webp("res://assets/premium/ui/play/T_Memory_%s.webp" % name_, true, 0.86)
	get_tree().quit()
