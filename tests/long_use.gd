extends Node
## Batch 05: half a year of use, in the game's own books: how big the save gets, how long the grown-ups' page works on it, how often the file is written. The page is worked out, not drawn; this computer, no phone.
## LU_OUT=<csv>  godot --headless --path . res://tests/long_use.tscn

const Past = preload("res://tests/learn_past.gd")
const Facts = preload("res://scripts/learning/parent_facts.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Daily = preload("res://scripts/learning/daily.gd")
var _bad := 0


func _ready() -> void:
	seed(5)
	Past.fresh()
	var levels: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	var rows: Array[String] = ["day,save_kb,records,answers,page_ms,daily_ms,one_answer_us,memory_mb"]
	var answers := 0
	for day in range(1, 181):
		PlayLog.shift = day * 86400
		Mastery.day_offset = 0
		if day % 2 == 1 and day / 2 < levels.size():
			var entry: Dictionary = levels[day / 2]
			Journey.complete(entry, 2 + randi() % 2)
			for id: String in entry["new"]:
				Past.answer(id, randf() < 0.8, day)
				answers += 1
		var a := Time.get_ticks_usec()
		var entry := Daily.build()
		var daily := (Time.get_ticks_usec() - a) / 1000.0
		var due: Array = entry.get("review", []) + Mastery.due_letters(-999999, "*").slice(0, 20)
		a = Time.get_ticks_usec()
		for id: String in due:
			Past.answer(id, randf() < 0.85, day)
		answers += due.size()
		var each := (Time.get_ticks_usec() - a) / float(maxi(1, due.size()))
		PlayLog.add("all", 700, PlayLog.today())
		PlayLog.add("sec", 500, PlayLog.today())
		if day in [7, 30, 90, 180]:
			a = Time.get_ticks_usec()
			Facts.today(); Facts.attention(); Facts.week(); Facts.together(); Facts.positions(); Report.practice_entry()
			var page := (Time.get_ticks_usec() - a) / 1000.0
			SaveManager.save_now()
			var file := FileAccess.open("user://save_data.json", FileAccess.READ) if FileAccess.file_exists("user://save_data.json") else null
			var size := file.get_length() / 1024.0 if file else JSON.stringify(SaveManager.get("_data")).length() / 1024.0
			rows.append("%d,%.0f,%d,%d,%.0f,%.0f,%.0f,%.1f" % [day, size, Mastery.all_records().size(), answers, page, daily, each, OS.get_static_memory_usage() / 1048576.0])
			if size > 600.0 or page > 400.0:
				_bad += 1
				print("FAIL day %d: %.0f KB, %.0f ms" % [day, size, page])
	# how often the file is written while a child answers for twenty seconds
	var before: int = SaveManager.writes
	for k in 40:
		Past.answer("02_ba", true, k)
		PlayLog.tick(0.5, true)
		await get_tree().create_timer(0.5).timeout
	var n: int = SaveManager.writes - before
	if n > 11:
		_bad += 1
		print("FAIL written %d times in 20 s" % n)
	print("\n".join(rows))
	print("the file was written %d times in twenty seconds of forty answers" % n)
	if OS.has_environment("LU_OUT"):
		FileAccess.open(OS.get_environment("LU_OUT"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	PlayLog.shift = 0
	Past.fresh()
	print("long_use: %d passed, %d failed" % [5 - _bad, _bad])
	get_tree().quit(mini(1, _bad))
