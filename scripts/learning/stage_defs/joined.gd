extends "res://scripts/learning/stage_defs/letters.gd"
## Stage 2, জ্ঞানের নগরী (Curriculum.STAGE2).


func world() -> String:
	return "joined"


func order() -> int:
	return 2


func level_prefix() -> String:
	return "s2_l"


func is_ready() -> bool:
	return _curriculum().call("stage2_on")


func after() -> String:
	return "letters"


func map_script() -> String:
	return "res://scripts/learning/town/town_home.gd" if is_ready() else super()


func things() -> String:
	return "জোড়া রূপ"


func known_words() -> String:
	return "রূপ চেনে"


func picture() -> String:
	return "i_book2"


func grows_village() -> bool:
	return false
