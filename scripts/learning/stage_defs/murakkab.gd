extends "res://scripts/learning/stage_defs/letters.gd"
## Stage 3, হারানো দ্বীপপুঞ্জ (Curriculum.STAGE3).


func world() -> String:
	return "murakkab"


func order() -> int:
	return 3


func level_prefix() -> String:
	return "s3_l"


func is_ready() -> bool:
	return _curriculum().call("stage3_on")


func after() -> String:
	return "joined"


func map_script() -> String:
	return "res://scripts/learning/isles/isle_home.gd"


func things() -> String:
	return "মুরাক্কাব"


func known_words() -> String:
	return "মুরাক্কাব"


func picture() -> String:
	return "i_photo"


func protected_items() -> Array[String]:
	var out: Array[String] = []
	out.assign((load("res://scripts/learning/isles/murakkab.gd") as GDScript).get_script_constant_map()["CLEAN"])
	return out


func grows_village() -> bool:
	return false
