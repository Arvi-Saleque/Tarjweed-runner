extends "res://tests/monkey_check.gd"
## Batch 08.6: how much help the 21 games of stage 1 that show their letters first really give when their first question stands there. Each is opened in the real level, a hand goes through "touch and hear", and at the
## first question everything is read off the game itself. Five of them (MEET_ONLY) have no question at all in their level: they only show their letters, and that is what is looked at. Six names of ages: the three that are shown now, and the three of before 2026-12-30 as an old save has them.
##   AF_PART=0/6  AF_OUT=<file .csv>      godot --headless --path . res://tests/age_first.tscn

const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Support = preload("res://scripts/learning/support.gd")
const GAMES := ["s1_l01:signs", "s1_l02:signs", "s1_l03:three_fish", "s1_l04:ant_food", "s1_l05:water_leaves", "s1_l06:water_leaves", "s1_l06:boat_row", "s1_l07:glow_find", "s1_l08:deck_find", "s1_l08:rope_bind", "s1_l09:bridge_cross",
	"s1_l10:map_draw", "s1_l11:mango_tags", "s1_l12:kite_letters", "s1_l13:coach_letters", "s1_l14:sweet_letters", "s1_l15:flag_letters", "s1_l15:flag_make", "s1_l17:look_again", "s1_l19:glow_ways", "s1_l19:light_boat"]
const MEET_ONLY := ["s1_l06:water_leaves", "s1_l12:kite_letters", "s1_l13:coach_letters", "s1_l14:sweet_letters", "s1_l15:flag_letters"]
## [as the save has it, what is shown, seconds until Doel offers help]
const AGES := [["4-5", "5-6", 6.0], ["5-6", "5-6", 6.0], ["6-7", "7-8", 9.0], ["7-8", "7-8", 9.0], ["8-10", "9-10", 14.0], ["9-10", "9-10", 14.0]]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	Engine.time_scale = 8.0
	var part := OS.get_environment("AF_PART").split("/") if OS.has_environment("AF_PART") else PackedStringArray(["0", "1"])
	var out: Array[String] = []
	for i in GAMES.size():
		if i % int(part[1]) != int(part[0]):
			continue
		var level: String = GAMES[i].get_slice(":", 0)
		var step: String = GAMES[i].get_slice(":", 1)
		var before: Array = Curriculum.STAGE1.map(func(e: Dictionary) -> String: return e["id"])
		var rounds := []
		for age: Array in AGES:
			seed(11)
			Past.fresh()
			for one: Dictionary in Curriculum.STAGE1.slice(0, before.find(level)):
				Journey.complete(one, 3)
			SaveManager.set_setting("learning_age", age[0])      # (as it lies in an old save: not through set_age)
			var name_ := "%s, age %s" % [GAMES[i], age[0]]
			if step == "look_again":
				MissionSession.results = {"lights": {"missed": ["02_ba", "03_ta"]}}
			var game := await _open(Curriculum.mission(level), step)
			check(game != null, name_ + ": opens")
			if game == null:
				continue
			var at_start: float = Support.HINTS[int(game.get("_help"))]
			var t := 0.0
			while is_instance_valid(game) and not game.is_queued_for_deletion() and MissionSession.step == step and int(game.get("_round")) == 0 and t < 90.0:
				hand.call("play", step, game)
				await _wait(0.4)
				t += 0.4
			if GAMES[i] in MEET_ONLY:
				check(t < 90.0 and MissionSession.step != step, name_ + ": shows its letters and goes on without a question")
				check(AgePreset.shown_age() == age[1] and SaveManager.get_setting("learning_age") == age[0], name_ + ": the save keeps the word it had")
				out.append("%s,%s,%s,%s,,asks nothing (meet_only),,,,%.0f" % [level, step, age[0], age[1], t])
				continue
			check(is_instance_valid(game) and int(game.get("_round")) == 1, name_ + ": comes to its first question")
			if not is_instance_valid(game) or int(game.get("_round")) != 1:
				continue
			var hint: float = Support.HINTS[int(game.get("_help"))]
			var asked: Dictionary = game.get("_current")
			var answers := (asked.get("choices", []) as Array).size()
			check(hint == age[2], "%s: help after %.0f s, not %.0f" % [name_, age[2], hint])
			check(int(game.get("_help")) == int(game.call("support_level")), name_ + ": the level that belongs to the child")
			check(AgePreset.shown_age() == age[1], "%s: shown as %s" % [name_, AgePreset.shown_age()])
			check(SaveManager.get_setting("learning_age") == age[0], name_ + ": the save keeps the word it had")
			rounds.append([hint, answers, int(game.call("help_after")), game.get("rounds_total")])
			out.append("%s,%s,%s,%s,%.0f,%.0f,%d,%d,%s,%.0f" % [level, step, age[0], age[1], at_start, hint, game.call("help_after"), answers, game.get("rounds_total"), t])
		if rounds.size() == 6:
			for k: int in [0, 2, 4]:
				check(rounds[k] == rounds[k + 1], "%s: the old name %s does just what %s does %s" % [GAMES[i], AGES[k][0], AGES[k + 1][0], [rounds[k], rounds[k + 1]]])
			check(rounds[0][0] < rounds[2][0] and rounds[2][0] < rounds[4][0], GAMES[i] + ": three ages, three helps")
	if OS.has_environment("AF_OUT"):
		FileAccess.open(OS.get_environment("AF_OUT"), FileAccess.WRITE).store_string("\n".join(out) + "\n")
	if is_instance_valid(screen):
		screen.free()
	print("age_first: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))
