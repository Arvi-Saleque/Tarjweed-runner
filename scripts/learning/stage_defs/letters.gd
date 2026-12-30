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


func things() -> String:
	return "হরফ"


func known_words() -> String:
	return "হরফ চেনে"


func grows_village() -> bool:
	return true


static func _curriculum() -> GDScript:
	return load("res://scripts/learning/curriculum.gd")
