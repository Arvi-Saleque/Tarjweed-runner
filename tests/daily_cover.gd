extends Node
## Can the little adventure reach every single letter of every murakkab? For each of the 162 murakkab and each of its letters: made due (missed the last time), all others known and not due; then the adventure is
## built until it asks for that letter. DC_OUT=<csv>, DC_PART=0/4
## godot --headless --path . res://tests/daily_cover.tscn -- --stage2 --stage3

const Past = preload("res://tests/learn_past.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")


func _ready() -> void:
	seed(9)
	Past.fresh()
	Past.give([22, 24, 32], 1.0, [1, 0])
	Positions.open()
	for id in Murakkab.all():
		for s in Murakkab.letters(id).size():
			for d in [-1, 0]:
				Mastery.day_offset = d
				Positions.note(id, s, true, true, d == 0)
	Mastery.day_offset = 0
	var whole: Dictionary = (SaveManager.get("_data")["settings"] as Dictionary).duplicate(true)
	var part := OS.get_environment("DC_PART").split("/") if OS.has_environment("DC_PART") else PackedStringArray(["0", "1"])
	var rows: Array[String] = []
	var failed := 0
	var n := 0
	for id in Murakkab.all():
		n += 1
		if n % int(part[1]) != int(part[0]):
			continue
		for s in Murakkab.letters(id).size():
			SaveManager.get("_data")["settings"] = whole.duplicate(true)
			Mastery.forget()
			Positions.note(id, s, false, true, false)
			var kinds := {}
			var tries := 0
			while tries < 12 and kinds.size() < 2:
				tries += 1
				var entry := Daily.build("murakkab")
				for step: String in entry["steps"].slice(0, -1):
					var told: Dictionary = entry["set"][step]
					for one: Array in told.get("just", []):
						if one[1] == id and int(one[2]) == s:
							kinds[one[0]] = true
					if (told.get("items", []) as Array).has(id):
						kinds[step] = true
			var ok := not kinds.is_empty()
			failed += int(not ok)
			if not ok:
				print("FAIL %s letter %d is never asked" % [id, s + 1])
			rows.append("%s,%s,%d,%d,%s,%s,%s" % [id, Murakkab.text(id), s + 1, Murakkab.letters(id).size(), Murakkab.letters(id)[s], " ".join(kinds.keys()), "yes" if Daily.CLEAN.has(id) else "no"])
	if OS.has_environment("DC_OUT"):
		FileAccess.open(OS.get_environment("DC_OUT"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	Past.fresh()
	print("daily_cover: %d passed, %d failed" % [rows.size() - failed, failed])
	get_tree().quit(mini(1, failed))
