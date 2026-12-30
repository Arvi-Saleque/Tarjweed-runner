extends "res://tests/run_way.gd"
## The owner's skip bar (TesterBar, only with "--open"): through whole levels with nothing but "পরেরটা", over stories, games, checks and runs, into the next level; one step back; and any part from the list.
##   TB_PART=0/6  TB_LEVELS=s1_l01,s3_l05  RW_DIR=<pictures>      godot --headless --path . res://tests/tester_bar_check.tscn -- --stage3 --open


func _bar() -> Node:
	var bars := get_tree().root.find_children("TesterBar", "CanvasLayer", true, false).filter(func(b: Node) -> bool: return not b.is_queued_for_deletion())
	return bars[-1] if not bars.is_empty() else null


func _tap(name_: String) -> void:
	await _until(func() -> bool: return _bar() != null and not SceneManager.is_transitioning(), 9.0)
	var button := _bar().find_child(name_, true, false) as BaseButton if _bar() else null
	if button:
		button.pressed.emit()


func _run() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	SaveManager.set_setting("letters_tutorial_done", true)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	get_tree().current_scene = null
	check(Curriculum.stage3_open(), "started with -- --stage3 --open")
	var part := OS.get_environment("TB_PART").split("/") if OS.has_environment("TB_PART") else PackedStringArray(["0", "1"])
	var want := OS.get_environment("TB_LEVELS").split(",", false)
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	for i in all.size():
		if want.has(str(all[i]["id"])) or want.is_empty() and i % int(part[1]) == int(part[0]):
			await _through(all[i], all[i + 1] if i + 1 < all.size() else {})
	print("tester_bar_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))


func _through(entry: Dictionary, next: Dictionary) -> void:
	var id := str(entry["id"])
	Past.fresh()
	MissionSession.clear()
	await _home()
	_hub().call("_open_mission", entry)
	var steps: Array = entry["steps"]
	await _until(func() -> bool: return _bar() != null, 9.0)
	await _wait(2.2)                       # (the card with the level's number)
	for i in steps.size():
		var step := str(steps[i])
		if not check(await _until(func() -> bool: return MissionSession.step == step and (step != "run" or not SceneManager.is_transitioning()), 9.0), "%s: part %d is %s, not %s" % [id, i + 1, step, MissionSession.step]):
			await _shot(id + "_STUCK")
			return
		if step == "run":
			await _comes("%s: the run comes" % id)
		await _wait(0.5)
		if i in [0, 3] or step == "run":
			await _shot("%s_%02d_%s" % [id, i, step])
		if i == 3 and step != "run" and steps[2] != "run":
			await _tap("Before")
			await _wait(0.4)
			check(MissionSession.step == steps[2], "%s: one back" % id)
			await _tap("Number")
			await _wait(0.2)
			await _shot(id + "_list")
			check(_bar().find_child("List", true, false) != null and _bar().find_child("List", true, false).find_children("*", "BaseButton", true, false).size() == steps.size(), "%s: the list shows every part" % id)
			_bar().find_child("List", true, false).find_children("*", "BaseButton", true, false)[3].pressed.emit()
			await _wait(0.4)
			check(MissionSession.step == step, "%s: a part from the list" % id)
		await _tap("Next")
	await _wait(3.0)
	check(Journey.is_done(id) and (next.is_empty() or str(MissionSession.active.get("id", "")) in [str(next["id"]), ""]), "%s: over, done, and on to %s (%s)" % [id, next.get("id", "-"), MissionSession.active.get("id", "")])
