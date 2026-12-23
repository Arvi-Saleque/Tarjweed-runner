extends SceneTree
## Turns the bone pictures Blender wrote (art_source/animals/work/<kind>.bin and
## .json) into Godot images with their clip list.
## godot --headless --path . --script res://tools/godot/pack_animals.gd

func _init() -> void:
	var from := ProjectSettings.globalize_path("res://art_source/animals/work/")
	for file in DirAccess.get_files_at(from):
		if not file.ends_with(".bin"):
			continue
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + file.get_basename() + ".json"))
		var image := Image.create_from_data(int(info["bones"]) * 3, int(info["rows"]), false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(from + file))
		var clips := {}
		for clip: String in info["clips"]:
			clips[clip] = (info["clips"][clip] as Array).map(func(x: float) -> float: return snappedf(x, 0.001))
		image.set_meta("clips", clips)
		var error := ResourceSaver.save(image, "res://assets/premium/animals/%s.res" % file.get_basename(), ResourceSaver.FLAG_COMPRESS)
		print("%s %dx%d %s %s" % [file.get_basename(), image.get_width(), image.get_height(), clips, error_string(error)])
	quit()
