extends SceneTree
## Turns the bone pictures Blender wrote (art_source/animals/work/<kind>.bin and
## .json; the people's in art_source/people/work) into Godot images with their clip list.
## godot --headless --path . --script res://tools/godot/pack_animals.gd

func _init() -> void:
	for who: String in ["animals", "people"]:
		_pack(ProjectSettings.globalize_path("res://art_source/%s/work/" % who), "res://assets/premium/%s/" % who)
	quit()


func _pack(from: String, to: String) -> void:
	for file in DirAccess.get_files_at(from):
		if not file.ends_with(".bin"):
			continue
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + file.get_basename() + ".json"))
		var image := Image.create_from_data(int(info["bones"]) * 3, int(info["rows"]), false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(from + file))
		var clips := {}
		for clip: String in info["clips"]:
			clips[clip] = (info["clips"][clip] as Array).map(func(x: float) -> float: return snappedf(x, 0.001))
		image.set_meta("clips", clips)
		var error := ResourceSaver.save(image, to + "%s.res" % file.get_basename(), ResourceSaver.FLAG_COMPRESS)
		print("%s %dx%d %s %s" % [file.get_basename(), image.get_width(), image.get_height(), clips, error_string(error)])
