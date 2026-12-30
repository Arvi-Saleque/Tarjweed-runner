extends Control
## What the age of the child (AgePreset) really changes in the games of a stage: every game is opened for one age, and its rounds, its answers to choose from and the
## seconds until Doel offers help are written down. AGE=4-5|6-7|8-10  AGE_LEVEL=new|some|reads  AGE_STAGE=1|2|3
## godot --headless --path . res://tests/age_table.tscn

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	AgePreset.set_age(OS.get_environment("AGE"))
	AgePreset.set_level(OS.get_environment("AGE_LEVEL") if OS.has_environment("AGE_LEVEL") else "new")
	if OS.has_environment("AGE_STEP"):       # (one step more or less help than the age has, Support)
		var all := {}
		for world in ["letters", "joined", "murakkab"]:
			for kind: String in preload("res://scripts/learning/skills.gd").KINDS:
				all["%s:%s" % [world, kind]] = {"s": int(OS.get_environment("AGE_STEP")), "r": "", "i": [], "up": -1, "d": preload("res://scripts/learning/mastery.gd").today()}
		SaveManager.set_setting("learning_support", all)
	Engine.time_scale = 6.0
	var stage: Array = {"2": Curriculum.STAGE2, "3": Curriculum.STAGE3}.get(OS.get_environment("AGE_STAGE"), Curriculum.STAGE1)
	for n in stage.size():
		var entry: Dictionary = stage[n]
		GameFrame.level = n + 1
		MissionSession.active = entry
		print("AGE|%s|check|%d|-" % [entry["id"], AgePreset.check_questions(int(entry.get("check", 5)))])
		for step: String in entry["steps"]:
			if not MissionScreen.ACTIVITIES.has(step):
				continue
			var game := Control.new()
			game.set_script(load(MissionScreen.ACTIVITIES[step]))
			game.set("pool_override", Curriculum.mission_letters(entry))
			game.set("mission_mode", true)
			game.set("known_only", true)
			game.set("activity_id", step)
			game.set("rounds_total", mini(AgePreset.rounds(), AgePreset.rounds_for(Curriculum.mission_letters(entry).size())))
			var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
			for key: String in told:
				game.set(key, told[key])
			add_child(game)
			await get_tree().create_timer(2.5 if OS.has_environment("AGE_STEP") else 0.5).timeout
			if int(game.get("_round")) == 0:      # (still showing its letters: how much help there is is settled when the first question comes. Batch 04 read 21 games before that and wrote the same 9 s for every age)
				game.call("_next_round")
			var now: Variant = game.get("_current")
			var lie := 0
			for name_ in ["_answers", "_tiles", "_things"]:
				if game.get(name_) is Array and lie == 0:
					lie = (game.get(name_) as Array).filter(func(one: Variant) -> bool: return is_instance_valid(one) and (one as CanvasItem).visible).size() if (game.get(name_) as Array).all(func(one: Variant) -> bool: return not is_instance_valid(one) or one is CanvasItem) else 0
			print("HELP|%s|%s|%d|answers %d|hint %.0f s|misses %d" % [entry["id"], step, int(game.call("support_level")), lie, preload("res://scripts/learning/support.gd").HINTS[int(game.get("_help"))], int(game.call("help_after"))])
			print("AGE|%s|%s|%s|%s" % [entry["id"], step, game.get("rounds_total"), (now.get("choices", []) as Array).size() if now is Dictionary else "-"])
			game.queue_free()
			await get_tree().process_frame
	print("AGE_END")
	get_tree().quit()
