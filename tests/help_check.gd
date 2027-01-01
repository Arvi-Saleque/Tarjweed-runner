extends "res://tests/mix_check.gd"
## Help that was asked for shows something (docs/VOICE-AND-HELP.md): every game of every level is opened, a question comes, the child does nothing and presses the help button. Then Doel must point at something, or the hand
## must show the way; that the question is only said again is written down ("said"). And before the button is pressed nobody may have shown anything.      HE_... as MI_... : MI_PART, MI_ONLY, MI_STAGE, MI_OUT, MI_SHOTS


func _try(entry: Dictionary, step: String, path: String) -> void:
	Past.fresh()
	var game := await _open(entry, step)
	if game == null or not game is MiniGame or game.get("assessment") == true or game.call("graded"):
		return
	var name_ := "%s:%s" % [entry["id"], step]
	var t := 0.0
	while t < 60.0 and is_instance_valid(game) and MissionSession.step == step and (int(game.get("_round")) < 1 or game.get("_round_locked") == true or game.call("_waiting_for_sound")):
		await _wait(0.3)
		t += 0.3
		if is_instance_valid(game) and int(game.get("_round")) < 1:
			hand.call("play", step, game)
	if not is_instance_valid(game) or MissionSession.step != step or t >= 60.0:
		told_rows.append("%s,%s,%s,,,,,,no question" % [entry["id"], step, path.get_file().get_basename()])
		return
	var doel: Object = game.get("_doel")
	var button: Variant = doel.get("_help_button") if doel else null
	check(doel == null or doel.get("_pointing") != true, name_ + ": nobody shows anything before it is asked for")
	if OS.has_environment("MI_SHOTS"):
		await _picture("%s_%s_a" % [entry["id"], step])
	game.call("_on_help_pressed")
	var points := false
	for k in 12:
		await _wait(0.2)
		points = points or is_instance_valid(game) and doel != null and doel.get("_pointing") == true
		if k == 6 and OS.has_environment("MI_SHOTS"):
			await _picture("%s_%s_b" % [entry["id"], step])
	told_rows.append("%s,%s,%s,%s,,%s,%s,%s," % [entry["id"], step, path.get_file().get_basename(), game.call("kind_of_game") if is_instance_valid(game) else "", points, game.get("_round_hinted") if is_instance_valid(game) else "", button is Control])
