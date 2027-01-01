extends "res://tests/audit_questions.gd"
## Batch 06: the list of everything in the 78 levels, made anew from the game as it runs now: every step is opened in the real screen and asked what it is.
## LL_OUT=<file .csv> LL_PART=0/5     godot --headless --path . res://tests/level_list.tscn

const Skills = preload("res://scripts/learning/skills.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const COLS := ["stage", "level", "id", "level_title", "step_no", "step", "script", "kind", "what_it_is", "title_on_screen", "task_on_screen", "arabic_new", "arabic_asked_here", "how_it_is_done", "sound", "rounds", "answers_from_to", "graded", "shows_skill", "written_down_as",
	"help_after_5_6", "help_after_7_8", "help_after_9_10", "reward_of_level", "replay"]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	var part := OS.get_environment("LL_PART").split("/") if OS.has_environment("LL_PART") else PackedStringArray(["0", "1"])
	var out: Array[String] = []
	var n := -1
	var number := 0
	var later: Array = []                        # (a stage of LATER, when it is switched on: its switch=1)
	for id: String in preload("res://scripts/learning/stage_book.gd").ids().slice(3):
		later.append_array(Curriculum.missions_of(id))
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3 + later:
		number += 1
		var stage := int(str(entry["id"]).substr(1, 1))
		var steps: Array = entry["steps"]
		for k in steps.size():
			n += 1
			if n % int(part[1]) != int(part[0]):
				continue
			seed(n)
			out.append(await _row(entry, stage, k, str(steps[k])))
	FileAccess.open(OS.get_environment("LL_OUT"), FileAccess.WRITE).store_string("\n".join(out) + "\n")
	print("level_list: %d passed, 0 failed" % out.size())
	get_tree().quit()


func _row(entry: Dictionary, stage: int, k: int, step: String) -> String:
	var id := str(entry["id"])
	var row := {"stage": stage, "level": "%d.%02d" % [stage, Curriculum.mission_index(id) + 1], "id": id, "level_title": entry["title"], "step_no": k + 1, "step": step, "replay": "as often as one likes; the best stars stay",
		"arabic_new": _written(entry["new"]), "reward_of_level": " ".join([Rewards.name_of(Rewards.keepsake(id))])}
	if step == "run":
		row.merge({"kind": "run", "what_it_is": "a run on the way: letters of the level are gathered by ear", "graded": "no"})
		return _line(row)
	if step == "celebrate":
		row.merge({"kind": "stars and thanks", "graded": "no"})
		return _line(row)
	Past.fresh()
	var game := await _open(entry, step)
	if game == null:
		row["kind"] = "a page"
		return _line(row)
	var script := game.get_script() as Script
	row["script"] = script.resource_path.trim_prefix("res://")
	row["what_it_is"] = _about(script)
	row["title_on_screen"] = str(game.get("game_title")) if "game_title" in game else ""
	if not game is MiniGame:
		row.merge({"kind": "story", "graded": "no"})
		return _line(row)
	for _i in 6:
		await get_tree().process_frame
	var asks_ := bool(game.get("assessment")) or bool(game.call("graded"))
	row["kind"] = "check" if asks_ else "game"
	row["graded"] = "stars" if asks_ and step in ["check", "shape_check", "mk_check", "light_final", "last_door"] or step.begins_with("mk_exam") or step.begins_with("mk_key") else ("counts for knowing" if asks_ else "practice")
	row["rounds"] = game.get("rounds_total")
	var current: Dictionary = game.get("_current")
	row["arabic_asked_here"] = _written(game.get("items") if game.get("items") is Array and not (game.get("items") as Array).is_empty() else game.get("pool_override"))
	var task := ""
	for label: Label in game.find_children("*", "Label", true, false):
		if label.is_visible_in_tree() and label.text.length() > 6 and task.is_empty() and label.text != row["title_on_screen"] and label.text != entry["title"]:
			task = label.text
	row["task_on_screen"] = task
	var move: Array = game.call("right_move") if game.has_method("right_move") else [""]
	var path := script.resource_path
	row["how_it_is_done"] = "writing with the finger" if path.contains("trace") or path.contains("_ink") or path.contains("carve") else ("carry" if move[0] == "drag" else "touch")
	var skill := str(game.call("skill_now")) if game.has_method("skill_now") else str(game.get("skill"))
	row["shows_skill"] = skill
	row["sound"] = "the name is heard" if skill == "audio" or Skills.by_ear(skill) else ("heard when touched" if ListenManager.has_letter_audio(ListenManager.sound_id(str(current.get("correct", "")))) else "")
	row["written_down_as"] = "practice only" if not Skills.proves(skill) else ("found alone / with help / wrong, by letter%s" % (" and place in the murakkab" if stage == 3 else ""))
	for age: Array in [["5-6", "help_after_5_6"], ["7-8", "help_after_7_8"], ["9-10", "help_after_9_10"]]:
		preload("res://scripts/learning/age_preset.gd").set_age(age[0])
		game.set("_help", game.call("support_level"))
		row[age[1]] = "none" if bool(game.call("graded")) else "%s s or %s misses" % [preload("res://scripts/learning/support.gd").HINTS[int(game.get("_help"))], game.call("help_after")]
	return _line(row)


func _written(ids: Variant) -> String:
	if not ids is Array:
		return ""
	var out: Array[String] = []
	for id: Variant in ids:
		if id is String and not ListenManager.get_letter(id).is_empty():
			out.append(str(ListenManager.get_letter(id).get("letter", "")))
	return " ".join(out)


func _about(script: Script) -> String:
	var out := ""
	for line in FileAccess.get_file_as_string(script.resource_path).split("\n").slice(0, 8):
		if line.begins_with("##"):
			out += line.trim_prefix("##").strip_edges() + " "
	return out.left(300)


func _line(row: Dictionary) -> String:
	return ",".join(COLS.map(func(c: String) -> String: return "\"%s\"" % str(row.get(c, "")).replace("\"", "'").replace("\n", " ")))
