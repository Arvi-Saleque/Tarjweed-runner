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


func levels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in super():
		out.append(str_to_var(var_to_str(entry).replace("zza", "zzo").replace("test_a", "test_off")))
	return out


func aims() -> Dictionary:
	return {"zzo_l01": "nothing yet", "zzo_l02": "nothing yet", "zzo_l03": "nothing yet"}


func item(id: String) -> Dictionary:
	var out := super(id.replace("zzo", "zza"))
	if not out.is_empty():
		out["id"] = id
	return out


func sound(id: String) -> AudioStream:
	return super(id.replace("zzo", "zza"))


func alike(id: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(super(id.replace("zzo", "zza")).map(func(one: String) -> String: return one.replace("zza", "zzo")))
	return out


func rewards() -> Dictionary:
	return {}
