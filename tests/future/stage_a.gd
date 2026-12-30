extends "res://scripts/learning/stage_def.gd"
## TEST ONLY, no lesson: a stage of three levels with six made-up signs ("A1" ... ). It uses only games that are there already, so it shows what a stage gets without a line of its own code.

const SIGNS := {"zza:1": "A1", "zza:2": "A2", "zza:3": "A3", "zza:4": "A4", "zza:5": "A5", "zza:6": "A6"}


func world() -> String:
	return "test_a"


func order() -> int:
	return 91


func level_prefix() -> String:
	return "zza_l"


func item_prefix() -> String:
	return "zza:"


func info() -> Dictionary:
	return {"id": "test_a", "num": 91, "name": "পরীক্ষার ধাপ ক", "topic": "পরীক্ষার চিহ্ন", "type": "sign", "status": "playable", "color": Color("4C9A3F")}


func is_ready() -> bool:
	return true


func is_test() -> bool:
	return true


func after() -> String:
	return "murakkab"


func levels() -> Array[Dictionary]:
	return [
		{"id": "zza_l01", "world": "test_a", "chapter": 910, "title": "পরীক্ষার লেভেল এক", "kind": "treasure", "new": ["zza:1", "zza:2", "zza:3"], "review": [], "steps": ["firefly", "check", "celebrate"], "check": 4, "ride": "runner", "scene": "river"},
		{"id": "zza_l02", "world": "test_a", "chapter": 910, "title": "পরীক্ষার লেভেল দুই", "kind": "treasure", "new": ["zza:4", "zza:5"], "review": ["zza:1", "zza:2"], "steps": ["firefly", "check", "celebrate"], "check": 4, "ride": "runner", "scene": "river"},
		{"id": "zza_l03", "world": "test_a", "chapter": 910, "title": "পরীক্ষার লেভেল তিন", "kind": "treasure", "new": ["zza:6"], "review": ["zza:3", "zza:4", "zza:5"], "steps": ["firefly", "check", "celebrate"], "check": 4, "ride": "runner", "scene": "river"}]


func chapters() -> Array[Dictionary]:
	return [{"num": 910, "name": "পরীক্ষার অধ্যায়", "stage": 1, "scene": "river"}]


func aims() -> Dictionary:
	return {"zza_l01": "tell three signs apart", "zza_l02": "five signs", "zza_l03": "all six signs"}


func item(id: String) -> Dictionary:
	return {"id": id, "letter": SIGNS[id], "bangla": SIGNS[id], "kind": "sign"} if SIGNS.has(id) else {}


func alike(id: String) -> Array[String]:
	var out: Array[String] = []
	for other: String in SIGNS:
		if other != id:
			out.append(other)
	return out


func daily_games() -> Array[String]:
	return ["firefly", "fishing"]


func things() -> String:
	return "পরীক্ষার চিহ্ন"


func rewards() -> Dictionary:
	return {"c_zza_l01": ["collect", "পরীক্ষার পাথর", "", "star"]}


func words_file() -> String:
	return "res://tests/future/words_%s.po"


## (A second of silence of its own: these signs are asked by ear, and no recording of the game may be used for them.)
func sound(id: String) -> AudioStream:
	var still := AudioStreamWAV.new()
	still.format = AudioStreamWAV.FORMAT_16_BITS
	still.data = PackedByteArray()
	still.data.resize(44100)
	return still if SIGNS.has(id) else null
