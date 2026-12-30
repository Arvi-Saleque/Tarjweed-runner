extends "res://tests/future/stage_a.gd"
## TEST ONLY: a stage that is being made and is not given to children yet.


func world() -> String:
	return "test_off"


func order() -> int:
	return 93


func level_prefix() -> String:
	return "zzo_l"


func item_prefix() -> String:
	return "zzo:"


func is_ready() -> bool:
	return false
