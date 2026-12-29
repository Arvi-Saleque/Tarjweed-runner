extends Node
## Every step of all 78 levels that asks something: what does an answer show (Skills), and how is it written down? A game of stage 2 or 3 that Skills does not know fails the test.
## godot --headless --path . res://tests/skill_list.tscn -- --stage2 --stage3      SL_OUT=<file .csv>

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Skills = preload("res://scripts/learning/skills.gd")
## Nothing is asked in these (looking, writing with the finger, playing, building something of one's own).
const NOTHING := ["shape_ink", "shape_carve", "shape_tinker", "shape_mybook", "shape_chest", "shape_prize", "shape_potter", "shape_hands", "shape_shake", "mk_meet", "mk_install", "mk_teach"]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	var rows: Array[String] = ["level,step,script,question,shows,ear_needed,column,proves_alone"]
	var failed := 0
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		var id := str(entry["id"])
		for step: String in entry["steps"]:
			var path := str(MissionScreen.ACTIVITIES.get(step, "res://scripts/learning/activities/learning_check.gd" if step == "check" else ""))
			if path.is_empty() or not ResourceLoader.exists(path):
				continue
			var file := path.get_file().get_basename()
			if id.begins_with("s1_"):
				var text := FileAccess.get_file_as_string(path)
				var asks := "listen / look / dots" if step == "check" else ("hear / look / dots / tan" if step == "light_final" else "")
				var skill := "audio / visual" if not asks.is_empty() or text.contains("SKILL_VISUAL if") or text.contains("SKILL_AUDIO if") else ("practice" if text.contains("skill = Mastery.SKILL_PRACTICE") else ("visual" if text.contains("skill = \"visual\"") or text.contains("skill = Mastery.SKILL_VISUAL") else "audio"))
				rows.append("%s,%s,%s,%s,%s,,%s,%s" % [id, step, file, asks, skill, {"audio": "heard", "visual": "seen"}.get(skill, "by the question"), skill != "practice"])
				continue
			if file in NOTHING:
				rows.append("%s,%s,%s,,nothing is asked,,,false" % [id, step, file])
				continue
			var told: Array = ((entry.get("set", {}) as Dictionary).get(step, {}) as Dictionary).get("kinds", [])
			if step == "shape_check":
				told = ["room", "where", "who (heard)"]
			for kind: String in told if not told.is_empty() else [""]:
				if kind == "read":
					rows.append("%s,%s,%s,read,self (nobody hears it),,,false" % [id, step, file])
					continue
				var skill := Skills.of_script(load(path)) if kind.is_empty() else ("audio" if kind == "who (heard)" else str(Skills.OF_KIND.get(kind, "?")))
				if skill == "?" or not Skills.proves(skill) and skill not in ["practice", "self", "shown"]:
					failed += 1
					print("FAIL %s %s %s: %s" % [id, step, kind, skill])
				rows.append("%s,%s,%s,%s,%s,%s,%s,%s" % [id, step, file, kind, Skills.kind(skill), Skills.by_ear(skill), "heard" if Skills.by_ear(skill) else ("seen" if Skills.proves(skill) else "practice"), Skills.proves(skill)])
	if OS.has_environment("SL_OUT"):
		FileAccess.open(OS.get_environment("SL_OUT"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	print("skill_list: %d passed, %d failed" % [rows.size() - 1, failed])
	get_tree().quit(mini(failed, 1))
