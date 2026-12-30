extends "res://tests/future/stage_a.gd"
## TEST ONLY: a made-up stage of any size (SIM_GROW things, eight in a level), to see what a bigger curriculum does to the little adventure (tests/learn_sim.gd).

var many := int(OS.get_environment("SIM_GROW")) if OS.has_environment("SIM_GROW") else 100


func world() -> String:
	return "test_grow"


func level_prefix() -> String:
	return "zzg_l"


func item_prefix() -> String:
	return "zzg:"


func levels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in ceili(many / 8.0):
		out.append({"id": "zzg_l%02d" % (i + 1), "world": "test_grow", "chapter": 910, "title": "", "kind": "treasure", "new": range(i * 8, mini(many, i * 8 + 8)).map(func(n: int) -> String: return "zzg:%d" % n), "review": [], "steps": ["firefly", "check", "celebrate"], "check": 4})
	return out


func aims() -> Dictionary:
	return {}


func item(id: String) -> Dictionary:
	return {"id": id, "letter": id.get_slice(":", 1), "bangla": id.get_slice(":", 1), "kind": "sign"} if id.get_slice(":", 1).is_valid_int() else {}


func sound(_id: String) -> AudioStream:
	return null


func alike(id: String) -> Array[String]:
	var n := int(id.get_slice(":", 1))
	var out: Array[String] = []
	if n + 1 < many:
		out.append("zzg:%d" % (n + 1 if n % 2 == 0 else n - 1))
	return out


func rewards() -> Dictionary:
	return {}
