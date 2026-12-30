extends "res://scripts/learning/stage_def.gd"
## TEST ONLY, no lesson: a stage of five levels whose things are rows of signs that are put in their order ("B1 B2 B3"). Another number of levels, another kind of question, games, a told part and a map of its own,
## two steps that ask for the stars, a key of its own in the save, one thing that must stay whole.

var bad := false                        # (for the checking tool: a protected thing given to a game that takes things apart)
const ROWS := {"zzb:1": ["B1", "B2"], "zzb:2": ["B2", "B3"], "zzb:3": ["B1", "B2", "B3"], "zzb:4": ["B3", "B1", "B2"], "zzb:5": ["B4", "B1"], "zzb:whole": ["B9", "B9"]}


func world() -> String:
	return "test_b"


func order() -> int:
	return 92


func level_prefix() -> String:
	return "zzb_l"


func item_prefix() -> String:
	return "zzb:"


func info() -> Dictionary:
	return {"id": "test_b", "num": 92, "name": "পরীক্ষার ধাপ খ", "topic": "পরীক্ষার সারি", "type": "row", "status": "playable", "color": Color("2E86AB")}


func is_ready() -> bool:
	return true


func is_test() -> bool:
	return true


func after() -> String:
	return "test_a"


func levels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 5:
		out.append({"id": "zzb_l%02d" % (i + 1), "world": "test_b", "chapter": 920, "title": "পরীক্ষার সারি", "kind": "bridge", "new": ["zzb:%d" % (i + 1)], "review": ["zzb:%d" % maxi(1, i)], "ride": "runner", "check": 0, "scene": "river",
			"steps": ["zzb_told", "zzb_watch", "zzb_order", "zzb_order_two", "celebrate"], "set": {"zzb_order": {"rounds_total": 2, "just": ["zzb:whole"]} if bad else {"rounds_total": 2}, "zzb_order_two": {"rounds_total": 2}}})
	return out


func chapters() -> Array[Dictionary]:
	return [{"num": 920, "name": "পরীক্ষার অধ্যায়", "stage": 1, "scene": "river"}]


func aims() -> Dictionary:
	var out := {}
	for entry in levels():
		out[entry["id"]] = "put the signs of a row in their order"
	return out


func games() -> Dictionary:
	return {"zzb_order": "res://tests/future/test_order.gd", "zzb_order_two": "res://tests/future/test_order.gd", "zzb_watch": "res://tests/future/test_watch.gd"}


func scenes() -> Dictionary:
	return {"zzb_told": "res://tests/future/test_told.gd"}


func checks() -> Array[String]:
	return ["zzb_order", "zzb_order_two"]


func map_script() -> String:
	return "res://tests/future/test_map.gd"


func item(id: String) -> Dictionary:
	return {"id": id, "letter": " ".join(ROWS[id]), "bangla": " ".join(ROWS[id]), "kind": "row", "parts": ROWS[id]} if ROWS.has(id) else {}


func protected_items() -> Array[String]:
	return ["zzb:whole"]


func things() -> String:
	return "পরীক্ষার সারি"


func save_keys() -> Dictionary:
	return {"zzb_book": "learning"}


func lines() -> Array:
	return [["zzb_hello", "পরীক্ষার কথা।", "পরীক্ষা"]]
