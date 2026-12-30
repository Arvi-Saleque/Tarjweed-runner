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


## The town of books in small: the great library on its hill, the gate, the harbour, the books, the potters and the tower of the stars.
func isle() -> Dictionary:
	return {"num": Vector3(-0.2, 0.5, 6.3), "tufts": false, "things": [
			["town_library", 0.0, -2.9, 0.46, 0.0], ["town_gate", -4.7, 2.0, 0.44, 0.30], ["town_dome", -5.9, -0.9, 0.56, 0.3], ["town_house_c", 5.7, -0.9, 0.42, -0.25], ["town_house_a", 3.6, 0.9, 0.42, -0.1],
			["town_binder_stall", 0.6, 2.5, 0.62, 0.0], ["town_stall", 3.2, 3.5, 0.60, -0.2], ["town_kiln", 6.3, 2.1, 0.72, -0.5], ["town_vases", 5.3, 3.4, 0.70, 0.0], ["town_book_pile", -1.5, 3.4, 0.95, 0.2],
			["town_pier", -7.4, 4.1, 0.62, 2.9, -0.35], ["town_boat", -9.6, 4.6, 0.46, 0.4, -1.05], ["town_cypress", -2.9, 0.6, 0.62, 0.0], ["town_cypress", 7.0, 0.4, 0.60, 0.0], ["town_cypress", -7.3, 0.9, 0.52, 0.0],
			["town_blooms", -2.7, 2.6, 0.70, 0.0], ["town_blooms", 1.9, 4.6, 0.70, 1.0], ["+town_lamp", -0.9, 4.6, 0.60, 0.0], ["+town_star_globe", -4.3, -0.2, 0.55, 0.0], ["~bush", -7.2, 2.6, 0.7, 0.0], ["~bush", 7.4, 1.5, 0.7, 1.0], ["~bush_pink", -3.4, 4.5, 0.6, 0.0]]}


func things() -> String:
	return "জোড়া রূপ"


func known_words() -> String:
	return "রূপ চেনে"


func picture() -> String:
	return "i_book2"


func grows_village() -> bool:
	return false
