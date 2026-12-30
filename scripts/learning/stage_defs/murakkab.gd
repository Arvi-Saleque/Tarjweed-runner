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


## The lost islands in small: the place of the inventors with its two blue tents and the blue book, a water wheel and a windmill on islets beside it, a bridge between. (How the stage ends is not told.)
func isle() -> Dictionary:
	return {"lands": [["isle_3", "isle_rim_3", 0.0, 0.0, 0.82], ["isle_4", "isle_rim_4", 8.9, 1.6, 0.38], ["isle_4", "isle_rim_4", 9.6, -5.0, 0.42]], "num": Vector3(-0.2, 0.5, 5.7), "tufts": false, "things": [
			["inv_shop", -3.3, -0.9, 0.50, 0.50, -0.2], ["inv_library", 3.3, -0.9, 0.50, -0.50, -0.2], ["inv_arcade", 0.0, -3.2, 0.50, 0.0, -0.2], ["inv_gate", 0.0, 2.9, 0.38, 0.0, -0.2], ["town_bluebook", 0.0, -0.6, 3.3, 0.0, -0.2],
			["gear_big", -5.4, 1.6, 0.42, 0.5, 0.5], ["sail_mill", 9.6, -5.2, 0.56, -0.35, -0.65], ["town_wheel", 8.9, 1.2, 0.62, 0.35, 0.2], ["isle_bridge", 5.4, 2.9, 0.34, 0.10, -0.4],
			["town_rowboat", 3.4, 6.6, 0.42, 1.9, -1.0], ["~coconut_b", -5.6, -1.6, 0.75, 1.0, -0.2], ["~coconut", 5.9, -1.4, 0.72, 2.0, -0.2], ["~bush_pink", -4.6, 3.0, 0.55, 0.0, -0.2], ["~bush_hibiscus", 4.7, 3.0, 0.55, 0.0, -0.2], ["~fern", 9.9, 2.0, 0.6, 0.0, -0.75]]}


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
