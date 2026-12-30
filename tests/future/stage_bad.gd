extends "res://tests/future/stage_a.gd"
## TEST ONLY: the good made-up stage with one thing broken at a time. The checking tool has to catch each (tests/stage_validator.tscn, SV_SELF=1).

const BROKEN := {
	"stage-twice": "ERROR stage-twice", "order-twice": "ERROR order-twice", "prefix": "ERROR prefix-clash", "item-prefix": "ERROR prefix-clash", "circle": "ERROR circle", "before": "ERROR unknown-before",
	"before-shut": "ERROR never-opens", "stays-shut": "ERROR never-opens", "map": "ERROR no-map", "map-signal": "ERROR map-signal", "level-twice": "ERROR level-twice", "level-id": "ERROR level-id",
	"level-world": "ERROR level-world", "aim": "ERROR no-aim", "end": "ERROR no-end", "step": "ERROR unknown-step", "script": "ERROR no-script", "thing": "ERROR unknown-thing", "deep": "ERROR unknown-thing",
	"untracked": "ERROR untracked", "skill": "ERROR unknown-skill", "sound": "ERROR no-sound", "english": "ERROR no-english", "line-twice": "ERROR line-twice", "save-kind": "ERROR save-kind",
	"save-key-twice": "ERROR save-key-twice", "revision": "ERROR unknown-step", "revision-empty": "ERROR revision", "facts": "ERROR facts", "picture": "ERROR picture", "early": "ERROR done-too-early",
	"never-done": "ERROR never-done", "no-levels": "ERROR no-levels", "no-check": "WARNING no-check", "no-daily": "WARNING no-revision", "holy": "HUMAN holy-name", "prize": "ERROR prize-twice", "protected-broken": "ERROR protected-broken"}
var bad := ""


func world() -> String:
	return "murakkab" if bad == "stage-twice" else ("test_other" if bad == "circle-other" else "test_a")


func order() -> int:
	return 3 if bad == "order-twice" else (95 if bad == "circle-other" else 91)


func level_prefix() -> String:
	return "s3_l0" if bad == "prefix" else ("zzq_l" if bad == "circle-other" else "zza_l")


func item_prefix() -> String:
	return "mk_" if bad == "item-prefix" else ("zzq:" if bad == "circle-other" else "zza:")


func after() -> String:
	return {"circle": "test_other", "circle-other": "test_a", "before": "nowhere", "before-shut": "test_off"}.get(bad, "murakkab")


func is_ready() -> bool:
	return true


func may_open() -> bool:
	return bad != "stays-shut"


func is_done() -> bool:
	return false if bad == "never-done" else (true if bad == "early" else super())


func map_script() -> String:
	return {"map": "res://tests/future/nothing.gd", "map-signal": "res://scripts/learning/journey.gd"}.get(bad, super())


func levels() -> Array[Dictionary]:
	var out := super()
	match bad:
		"no-levels": return []
		"level-twice": out[1]["id"] = "zza_l01"
		"level-id": out[1]["id"] = "other_l02"
		"level-world": out[1]["world"] = "letters"
		"end": out[2]["steps"] = ["firefly", "check"]
		"step": out[2]["steps"] = ["zza_nobody", "celebrate"]
		"script", "untracked", "skill": out[2]["steps"] = ["zza_own", "check", "celebrate"]
		"thing": out[0]["new"] = ["zza:1", "zza:99"]
		"deep": out[0]["set"] = {"firefly": {"just": [["x", "mk_99_9_9"]]}}
		"no-check": out[0]["steps"] = ["firefly", "celebrate"]
	return out


func aims() -> Dictionary:
	return {} if bad == "aim" else super()


func games() -> Dictionary:
	return {"zza_own": {"script": "res://tests/future/nothing.gd", "untracked": "res://scripts/learning/activities/three_fish.gd", "skill": "res://tests/future/test_wrong_skill.gd"}[bad]} if bad in ["script", "untracked", "skill"] else {}


func sound(id: String) -> AudioStream:
	return null if bad == "sound" else super(id)


func info() -> Dictionary:
	var out := super()
	if bad == "english":
		out["name"] = "এর ইংরেজি নেই"
	return out


func lines() -> Array:
	return [["zzb_hello", "পরীক্ষার কথা।", "পরীক্ষা"]] if bad == "line-twice" else []


func save_keys() -> Dictionary:
	return {"save-kind": {"zza_book": "something"}, "save-key-twice": {"zzb_book": "learning"}}.get(bad, {})


func rewards() -> Dictionary:
	return {"c_s3_l01": ["collect", "পরীক্ষার পাথর", "", "star"]} if bad == "prize" else super()


func daily_games() -> Array[String]:
	return [["zza_nobody"] as Array[String], [] as Array[String], super()][["revision", "no-daily"].find(bad)]


func daily(entry: Dictionary, rows: Array, last_games: Array) -> void:
	if bad != "revision-empty":
		super(entry, rows, last_games)


func facts() -> Array:
	return ["only a word"] if bad == "facts" else super()


func picture() -> String:
	return "i_nothing" if bad == "picture" else super()


func item(id: String) -> Dictionary:
	var out := super(id)
	if bad == "holy" and id == "zza:1":
		out["letter"] = "محمد"
	return out
