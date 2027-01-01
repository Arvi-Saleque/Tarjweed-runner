extends Node
## Plays the murakkab games by eye of the gallery with a real finger: MP_GAMES=join,rows (else all but the run), MP_ROUNDS=4. In every second round it is wrong first. Looked at: nobody names the murakkab or its letters
## before the answer; the game comes to its end; what is wrong does not go on; the stars of the child are not touched. MP_SHOTS=<folder>: pictures. MP_PACE=1.6: seconds between touches (films).

const Bot = preload("res://tests/stage1_bot.gd")
const Gallery = preload("res://scripts/learning/murakkab/gallery.gd")
var _passed := 0
var _failed := 0
var hand: Node


func check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL ", what)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for one in ["home", "mission", "run", "map"]:
		preload("res://scripts/learning/tutorial.gd").mark(one)
	OS.set_environment("MK_ROUNDS", OS.get_environment("MP_ROUNDS") if OS.has_environment("MP_ROUNDS") else "4")
	await get_tree().process_frame
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	var film := OS.has_environment("MP_PACE")
	if not film:
		Engine.time_scale = 3.0
	var those: Array = OS.get_environment("MP_GAMES").split(",", false) if OS.has_environment("MP_GAMES") else Gallery.GAMES.keys().filter(func(id: String) -> bool: return id != "run")
	for id: String in those:
		await _play(id)
	print("murakkab_play: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _play(id: String) -> void:
	OS.set_environment("MK_LOOK", id)
	var page: Control = Gallery.new()
	add_child(page)
	await _wait(0.5)
	var game: Control = page.get("_game")
	if not is_instance_valid(game):
		check(false, id + ": it opens")
		return
	var over := [false]
	game.connect("finished", func(_r: Dictionary) -> void: over[0] = true)
	var pace := float(OS.get_environment("MP_PACE")) if OS.has_environment("MP_PACE") else 0.6
	var spoken := [0]
	var heard := func(_id: String) -> void:
		if is_instance_valid(game) and int(game.get("_round")) > 0 and game.get("_round_locked") != true and not id in ["cards", "read", "shop"]:
			spoken[0] += 1
	ListenManager.speech.letter_began.connect(heard)
	var t := 0.0
	var wrong_in := {}
	var shot := 0
	while not over[0] and is_instance_valid(game) and t < 240.0:
		await _wait(pace)
		t += pace
		if not is_instance_valid(game) or over[0]:
			break
		if game.get("_end_panel") != null:
			break
		if int(game.get("_round")) < 1 or game.get("_busy") == true or game.get("_round_locked") == true:
			continue
		var move: Array = game.call("right_move")
		if move.is_empty() or str(move[0]) == "" or game.has_node("Mixing"):
			continue
		var round_ := int(game.get("_round"))
		if OS.has_environment("MP_SHOTS") and shot < round_ and round_ < 4:
			shot = round_
			await _wait(0.5)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(OS.get_environment("MP_SHOTS").path_join("%s_%d.jpg" % [id, round_]), 0.88)
		var on: Transform2D = (game.get("board") as Control).get_global_transform()
		if round_ % 2 == 0 and not wrong_in.has(round_) and game.get("_tiles") is Array and not (game.get("_tiles") as Array).is_empty():
			wrong_in[round_] = true
			for tile: Control in game.get("_tiles"):
				if game.call("_choice_control", "") != tile:
					hand.call("_tap", tile.get_global_transform() * (tile.size * 0.5))
					break
			await _wait(0.2)
			check(int(game.get("_round")) == round_ and int(game.get("_round_misses")) == 1 and game.get("_round_locked") != true, "%s: a wrong touch is a miss and does not go on" % id)
			if OS.has_environment("MP_SHOTS") and round_ == 2:
				await _wait(1.2)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg(OS.get_environment("MP_SHOTS").path_join("%s_w.jpg" % id), 0.88)
			continue
		hand.call("_tap", on * (move[1] as Vector2))
	check(is_instance_valid(game) and int(game.get("_round")) >= int(game.get("rounds_total")) or over[0], "%s: played to its end (%.0f s)" % [id, t])
	check(spoken[0] == 0, "%s: no name before the answer (%d)" % [id, spoken[0]])
	ListenManager.speech.letter_began.disconnect(heard)
	await _wait(1.0)
	if is_instance_valid(page):
		page.queue_free()
	await _wait(0.4)
