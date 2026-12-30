extends "res://scripts/learning/stage_def.gd"
## Stage 1, হরফের রাজ্য. Its levels stand in Curriculum.STAGE1; what only it does (old saves, the village) stands where it always did.


func world() -> String:
	return "letters"


func order() -> int:
	return 1


func level_prefix() -> String:
	return "s1_l"


func info() -> Dictionary:
	return _curriculum().call("world", world())


func is_ready() -> bool:
	return true


func levels() -> Array[Dictionary]:
	return _curriculum().call("missions_of", world())


func chapters() -> Array[Dictionary]:
	return _curriculum().call("chapters_of", world())


func is_done() -> bool:
	return _journey().call("world_done", world())


## The village: mosque, maktab, palms and the jetty.
func isle() -> Dictionary:
	return {"lands": [["isle_1", "isle_rim_1", 0.0, 0.0, 1.0]], "num": Vector3(-1.5, 0.5, 6.2), "things": [
			["mosque", 1.2, -1.6, 1.0, 0.0], ["maktab", -5.2, -1.4, 0.62, 0.25], ["jetty", 4.6, 3.3, 1.0, 0.12, -0.55],
			["~coconut", -6.6, 1.0, 1.05, 0.4], ["~coconut_b", -3.4, -4.0, 1.25, 2.0], ["~coconut", 6.3, -1.6, 1.1, 3.6], ["~banana", 7.0, 0.8, 0.8, 1.0], ["~bush", 5.4, -3.2, 1.2, 0.0], ["~bush_hibiscus", -7.0, 2.4, 0.85, 1.0],
			["~bush_pink", -5.2, 3.4, 0.8, 0.0], ["~bush", -7.4, -1.6, 1.0, 2.0], ["~bush", -1.0, -5.0, 1.3, 0.5], ["~bush_hibiscus", 3.2, 2.0, 0.6, 2.0], ["~fern", -3.9, 4.4, 0.9, 0.0], ["~fern", 6.6, 2.6, 1.0, 1.0], ["~flower_pink", -6.2, 3.0, 2.0, 0.0], ["~flower_red", 2.6, 4.7, 2.0, 0.0], ["~flower_yellow", 1.5, 5.0, 2.0, 1.0]]}


func things() -> String:
	return "হরফ"


func known_words() -> String:
	return "হরফ চেনে"


func grows_village() -> bool:
	return true


static func _curriculum() -> GDScript:
	return load("res://scripts/learning/curriculum.gd")
