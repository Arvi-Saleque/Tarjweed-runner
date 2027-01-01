extends "res://tests/audit_questions.gd"
## Batch 06: strange moments. (1) every level: the game is closed while the stars are given, opened again, and the level is played once more at once: nothing is given twice, nothing is lost. (2) the levels that made
## trouble before: Back in the middle of every step, then the level again: it goes on at that step, with no star that was not earned. (3) a scene that is watched: skipped again and again.
##   EC_PART=0/4     godot --headless --path . res://tests/edge_check.tscn

const Rewards = preload("res://scripts/learning/rewards.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const HARD := ["s2_l13", "s2_l19", "s2_l24", "s3_l07", "s3_l11", "s3_l14", "s3_l15", "s3_l23", "s3_l28", "s3_l29", "s3_l31", "s3_l32", "s1_l16", "s1_l22", "s2_l06"]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	Engine.time_scale = 6.0
	var part := OS.get_environment("EC_PART").split("/") if OS.has_environment("EC_PART") else PackedStringArray(["0", "1"])
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	for i in all.size():
		if i % int(part[1]) == int(part[0]) and not OS.has_environment("EC_LATER"):
			await _stars_once(all[i])
	for i in HARD.size():
		if i % int(part[1]) == int(part[0]) and not OS.has_environment("EC_LATER"):
			await _back_everywhere(Curriculum.mission(HARD[i]))
	# A stage of LATER, when it is switched on (its switch=1): every level of it gets both. EC_LATER=1: only that one.
	for i in _later().size():
		if i % int(part[1]) == int(part[0]):
			await _stars_once(_later()[i])
			await _back_everywhere(_later()[i])
	if int(part[0]) == 0 and not _later().is_empty():
	print("edge_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _later() -> Array:
	var out: Array = []
	for id: String in preload("res://scripts/learning/stage_book.gd").ids().slice(3):
		out.append_array(Curriculum.missions_of(id))
	return out


func _until(entry: Dictionary) -> void:
	Past.fresh()
	SaveManager.clear_setting(Rewards.KEY)
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3, _later()]:
		for one: Dictionary in stage:
			if one["id"] == entry["id"]:
				return
			Journey.complete(one, 3)


func _screen(entry: Dictionary, step: String, results: Dictionary) -> void:
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
	Journey.keep_place(str(entry["id"]), step, results)
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	add_child(screen)
	await get_tree().create_timer(3.0).timeout


func _stars_once(entry: Dictionary) -> void:
	var id := str(entry["id"])
	_until(entry)
	var had := Journey.total_stars()
	var good := {"check": {"rounds": 6, "mistakes": 0, "stars": 3}, "last_door": {"rounds": 5, "mistakes": 0, "stars": 3}, "light_final": {"rounds": 10, "mistakes": 0, "stars": 3}}
	await _screen(entry, "celebrate", good)
	var got := Rewards.got().duplicate()
	check(Journey.total_stars() == had + Journey.stars(id) and Journey.stars(id) >= 2, "%s: its stars are there as soon as they are shown" % id)
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")      # (the phone went dark here)
	Mastery.forget()
	var stars := Journey.total_stars()
	await _screen(entry, "celebrate", good)
	check(Journey.total_stars() == stars, "%s: opened again at the stars: no star twice" % id)
	check(Rewards.got() == got, "%s: and no prize twice" % id)
	if is_instance_valid(screen):
		screen.free()
	Journey.complete(entry, 1)               # (played at once again, badly)
	check(Journey.total_stars() == stars, "%s: a worse play takes nothing away" % id)
	MissionSession.clear()


func _back_everywhere(entry: Dictionary) -> void:
	var id := str(entry["id"])
	_until(entry)
	var stars := Journey.total_stars()
	var saved := false
	for step: String in entry["steps"]:
		if step in ["run", "celebrate"]:
			continue
		await _screen(entry, step, {"check": {"rounds": 6, "mistakes": 0, "stars": 3}})      # (the ends of 2.24 and 3.32 are for whoever has passed)
		if not is_instance_valid(screen) or MissionSession.step != step:
			check(false, "%s:%s opens" % [id, step])
			continue
		for k in 3:                          # (a scene is skipped again and again)
			var on := screen.find_child("Skip", true, false) as BaseButton
			if on and on.is_visible_in_tree() and k > 0:
				break
		var back := InputEventAction.new()
		back.action = "ui_cancel"
		back.pressed = true
		get_viewport().push_input(back)
		await get_tree().create_timer(1.5).timeout
		saved = saved or MissionScreen.SAVE_FIRST.has(step)      # (the long endings of 2.24 and 3.32 come after the questions: there the stars are written down before)
		check(saved or Journey.total_stars() == stars and not Journey.is_done(id), "%s:%s: Back gives no star" % [id, step])
		var place := Journey.place(id)
		check(place.is_empty() or (entry["steps"] as Array).has(place.get("step", "")), "%s:%s: the place that is kept is one of the level" % [id, step], place)
		await _screen(entry, step, {"check": {"rounds": 6, "mistakes": 0, "stars": 3}})      # (the ends of 2.24 and 3.32 are for whoever has passed)
		var game: Variant = screen.get("_activity")
		check(MissionSession.step == step and (is_instance_valid(game) or screen.find_child("Go", true, false) != null), "%s:%s: opened again, and there is something to do" % [id, step], MissionSession.step)
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
