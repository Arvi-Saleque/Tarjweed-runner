extends "res://tools/godot/hero_thumbs.gd"
## Takes the small pictures for "আমার গ্যারেজ" of the game's own vehicles, each in its first colour.
##   godot --path . --rendering-method gl_compatibility res://tools/godot/ride_thumbs.tscn
## Run it again when a vehicle's model changes. Writes T_Rides.png.

const Rides = preload("res://scripts/ui/garage_pictures.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")


func _ready() -> void:
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	var rows := ceili(float(Rides.ORDER.size()) / float(Rides.COLUMNS))
	var sheet := Image.create_empty(Rides.CELL.x * Rides.COLUMNS, Rides.CELL.y * rows, false, Image.FORMAT_RGBA8)
	for i in Rides.ORDER.size():
		var id := Rides.ORDER[i]
		var view: Control = Kit.Portrait.new().setup(Vector2(Rides.CELL), false, true)
		view.stage.size = Vector2(Rides.CELL) * 3.0
		add_child(view)
		var mode := "plane"
		var look := {"plane": id, "paint": "sky"}
		for key: String in VehicleCatalog.VEHICLES:
			for info: Dictionary in VehicleCatalog.VEHICLES[key]:
				if str(info["id"]) == id:
					mode = key
					look = info.duplicate()
					look["color"] = VehicleCatalog.COLORS[int(info["color"])]
					look["mode"] = key
		view.ride(mode, look)
		for disc: Node3D in view.find_children("glass_disc", "", true, false):
			disc.visible = false
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = view.stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		_unmix(shot)
		var used := shot.get_used_rect()
		var part := shot.get_region(used)
		var room := Rides.CELL - Vector2i(16, 14)
		var k := minf(float(room.x) / float(used.size.x), float(room.y) / float(used.size.y))
		part.resize(int(used.size.x * k), int(used.size.y * k), Image.INTERPOLATE_LANCZOS)
		var cell := Vector2i(i % Rides.COLUMNS, i / Rides.COLUMNS) * Rides.CELL
		sheet.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), cell + Vector2i((Rides.CELL.x - part.get_width()) / 2, Rides.CELL.y - 8 - part.get_height()))
		view.queue_free()
	DirAccess.make_dir_recursive_absolute(Rides.FILE.get_base_dir())
	sheet.save_png(Rides.FILE)
	print("ride_thumbs: ", sheet.get_size())
	GraphicsSettings.set_level(level)
	get_tree().quit()
