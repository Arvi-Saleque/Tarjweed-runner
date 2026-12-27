extends Node
## Test only: does the game understand a child that really learns (Batch A8)? The answers that the 22 levels of stage 1 ask for,
## one after the other as a bot met them (A8_LOG: a file, "level<TAB>[id, skill, right, hinted, chosen, first, activity, quick]"),
## are given again by a child that is right so often and plays so many levels a day; then its letters are counted.

const Mastery = preload("res://scripts/learning/mastery.gd")


func _ready() -> void:
	var rows: Array = []
	for line in FileAccess.get_file_as_string(OS.get_environment("A8_LOG")).split("\n", false):
		rows.append([line.get_slice("\t", 0), JSON.parse_string(line.get_slice("\t", 1))])
	var levels: Array = []
	for row: Array in rows:
		if not levels.has(row[0]):
			levels.append(row[0])
	print("answers %d, levels %d" % [rows.size(), levels.size()])
	for right: float in [1.0, 0.9, 0.8, 0.6, 0.34]:
		for a_day: int in [22, 4, 2, 1]:
			var sums := {}
			for child in 6:
				seed(1000 + child)
				SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
				Mastery.reload()
				for row: Array in rows:
					Mastery.day_offset = levels.find(row[0]) / a_day
					var q: Array = row[1]
					var ok: bool = bool(q[2]) and (q[1] == "practice" or randf() < right)
					Mastery.record(q[0], q[1], ok, false, "" if ok else "02_ba", bool(q[5]), q[6], false)
				for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
					var st := Mastery.state(str(letter["id"]))
					sums[st] = int(sums.get(st, 0)) + 1
			var out := ""
			for st: String in ["new", "learning", "weak", "good", "mastered"]:
				out += "%s %.1f  " % [st, sums.get(st, 0) / 6.0]
			print("right %3d%%, %2d levels a day (%2d days): %s" % [int(right * 100), a_day, ceili(levels.size() / float(a_day)), out])
	get_tree().quit()
