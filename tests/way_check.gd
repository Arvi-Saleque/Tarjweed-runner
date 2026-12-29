extends Node
## Batch 05: the way of a child through stage 1, 2 and 3 as the game is given to children: NO flags on the command line. First only the books (Journey), then the real Home: its Play button, what comes
## after the last level of a stage, and a game that was closed in the middle. WAY_PICS=<folder> takes pictures.
## godot --headless --path . res://tests/way_check.tscn

const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const JourneyMap = preload("res://scripts/learning/journey_map.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Bot = preload("res://tests/stage1_bot.gd")
var _passed := 0
var _failed := 0
var _home: Node
var hand: Node


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _done(stage: Array, many: int = 99, stars: int = 3) -> void:
	for entry: Dictionary in stage.slice(0, many):
		Journey.complete(entry, stars)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	check(not OS.get_cmdline_user_args().has("--stage2") and not OS.get_cmdline_user_args().has("--stage3") and not OS.has_environment("STAGE2") and not OS.has_environment("STAGE3"), "run without any flag")
	check(Curriculum.stage2_on() and Curriculum.stage3_on() and not Curriculum.stage2_open() and not Curriculum.stage3_open(), "stages 2 and 3 are in the game, and nothing is open by itself")
	_books()
	_old_children()
	await _in_the_game()
	Past.fresh()
	print("way_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _books() -> void:
	Past.fresh()
	check(Journey.worlds() == (["letters", "joined", "murakkab"] as Array[String]), "three stages, no older World", Journey.worlds())
	check(Journey.current_world() == "letters" and Journey.recommended()["id"] == "s1_l01", "a new child begins with 1.1")
	check(not Journey.world_unlocked("joined") and not Journey.world_unlocked("murakkab") and not Journey.world_unlocked("harakat"), "the others are shut")
	check(Journey.why_shut("joined").contains("হরফের রাজ্য") and Journey.why_shut("murakkab").contains("জ্ঞানের নগরী"), "and it is said what opens them", Journey.why_shut("murakkab"))
	check(Journey.is_unlocked("s1_l01") and not Journey.is_unlocked("s1_l02") and not Journey.is_unlocked("s2_l01") and not Journey.is_unlocked("s3_l01"), "only the first level is open")
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3]:
		var world := Curriculum.world_of(stage[0])
		for i in stage.size():
			var id := str(stage[i]["id"])
			check(Journey.current_world() == world and Journey.recommended()["id"] == id, "level %d of %s is the next one" % [i + 1, world], Journey.recommended()["id"])
			check(Journey.is_unlocked(id) and (i + 1 >= stage.size() or not Journey.is_unlocked(str(stage[i + 1]["id"]))), "%s is open, the one after it is not" % id)
			if not bool(stage[i].get("feast", false)) and i % 5 == 0:
				Journey.complete(stage[i], 1)
				check(i + 1 >= stage.size() or not Journey.is_unlocked(str(stage[i + 1]["id"])), "%s with one star: the next one stays shut" % id)
			Journey.complete(stage[i], 3)
			Mastery.record("02_ba", "audio", false)      # (something is always due: it must not push itself before the story)
			check(not bool(Journey.recommended().get("revision", false)), "%s: a revision never stands in the way" % id)
	check(Journey.current_world() == "murakkab" and Journey.world_done("murakkab") and not Journey.world_unlocked("harakat"), "after 3.32: the islands stay, harakat is not opened")
	check(str(Journey.recommended()["id"]) == "s3_l32", "Play leads to the islands, not to an old revision", Journey.recommended()["id"])
	check(Journey.total_stars() == 78 * 3, "78 levels, 234 stars", Journey.total_stars())
	Past.fresh()
	ListenManager.set_all_unlocked(true)
	check(Journey.world_unlocked("joined") and Journey.world_unlocked("murakkab") and Journey.is_unlocked("s3_l20") and Journey.current_world() == "letters", "the grown-ups' switch opens all, and the way still begins at the beginning")
	ListenManager.set_all_unlocked(false)


func _old_children() -> void:
	# World 1 as it was, finished; World 2 as it was, half done; harakat looked into
	Past.fresh()
	_done(Curriculum.MISSIONS)
	check(Journey.world_done("letters") and Journey.world_unlocked("joined") and Journey.current_world() == "joined", "who had finished World 1 goes on with stage 2")
	_done(Curriculum.W4_MISSIONS, 2)
	check(Journey.worlds().has("harakat") and Journey.world_unlocked("harakat") and Journey.stars(str(Curriculum.W4_MISSIONS[0]["id"])) == 3, "who has played in harakat keeps it")
	check(Journey.current_world() == "joined", "but the way on is stage 2", Journey.current_world())
	_done(Curriculum.STAGE2)
	check(Journey.current_world() == "murakkab", "and then stage 3", Journey.current_world())
	# a child from the previews: in stage 3 without stage 2
	Past.fresh()
	_done(Curriculum.STAGE1)
	_done(Curriculum.STAGE3, 5)
	check(Journey.world_unlocked("murakkab") and Journey.is_unlocked("s3_l06") and Journey.current_world() == "joined", "who was on the islands already keeps them, the way on is stage 2")
	Past.fresh()


# The real Home -----------------------------------------------------------------------------------------------------------

func _open_home() -> void:
	MissionSession.clear()
	JourneyMap.return_to = ""
	preload("res://scripts/learning/isles/isle_home.gd").shown = false
	preload("res://scripts/learning/town/town_home.gd").shown = false
	_home = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(_home)
	await get_tree().create_timer(3.0).timeout


func _hub() -> Node:
	return get_tree().root.find_child("HomeHub", true, false)


func _close_home() -> void:
	_home.queue_free()
	MissionSession.clear()
	await get_tree().process_frame
	await get_tree().process_frame


func _shot(file: String) -> void:
	if OS.has_environment("WAY_PICS"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("WAY_PICS").path_join(file + ".jpg"), 0.88)


func _map_kind() -> String:
	var map := _hub().get_node_or_null("JourneyMap")
	return "" if map == null else (map.get_script() as Script).resource_path.get_file().get_basename()


func _in_the_game() -> void:
	await get_tree().process_frame
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	# [levels done, what Play opens, the first mission id when it is one]
	for row: Array in [[[0, 0, 0], "", "s1_l01"], [[5, 0, 0], "journey_map", ""], [[22, 0, 0], "", "s2_l01"], [[22, 7, 0], "town_home", ""], [[22, 24, 0], "", "s3_l01"], [[22, 24, 9], "isle_home", ""], [[22, 24, 32], "isle_home", ""]]:
		Past.fresh()
		for s in 3:
			_done([Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3][s], row[0][s])
		await _open_home()
		check(_map_kind() == "" and _hub().get_node_or_null("Mission") == null, "%s: Home opens as Home" % [row[0]], _map_kind())
		await _shot("home_%d_%d_%d" % row[0])
		hand.call("_tap_control", _hub().find_child("Play", true, false))
		await get_tree().create_timer(3.5).timeout
		var mission := _hub().get_node_or_null("Mission")
		if str(row[2]).is_empty():
			check(_map_kind() == row[1], "%s: Play opens %s" % [row[0], row[1]], _map_kind())
		else:
			check(mission != null and str(mission.get("mission").get("id", "")) == row[2] or _map_kind() == {"s2_l01": "town_home", "s3_l01": "isle_home"}.get(row[2], "-"), "%s: Play begins %s" % [row[0], row[2]], [_map_kind(), mission.get("mission").get("id", "") if mission else ""])
		await _shot("play_%d_%d_%d" % row[0])
		await _close_home()
	# the little adventure from Home and from the map of every stage
	for row: Array in [[[8, 0, 0], ""], [[8, 0, 0], "letters"], [[22, 9, 0], "joined"], [[22, 24, 9], "murakkab"]]:
		Past.fresh()
		Past.give(row[0], 0.7, [5, 2])
		await _open_home()
		var from: Node = _hub()
		if not str(row[1]).is_empty():
			_hub().call("_open_map", false, row[1])
			await get_tree().create_timer(2.5).timeout
			from = _hub().get_node("JourneyMap")
			if row[1] == "joined":      # (the whole town first, then a quarter of it)
				from.call("open_area", preload("res://scripts/learning/town/town_plan.gd").area_now())
				await get_tree().create_timer(2.0).timeout
		var daily := from.find_children("Daily", "Button", true, false).filter(func(one: Button) -> bool: return one.is_visible_in_tree())
		check(daily.size() == 1, "one button of the little adventure on %s" % [row[1]], daily.size())
		if not daily.is_empty():
			(daily[0] as Button).pressed.emit()
			await get_tree().create_timer(2.5).timeout
			var opened := _hub().get_node_or_null("Mission")
			check(opened != null and MissionSession.active.get("id", "") == "daily" and (str(row[1]).is_empty() or MissionSession.active.get("world", "") == row[1]) and is_instance_valid(opened.get("_activity")), "it opens from '%s', with a game in it" % row[1], [MissionSession.active.get("id", ""), MissionSession.step])
		await _close_home()
	# after the last level of a stage
	for row: Array in [["s1_l22", [22, 0, 0], "Worlds"], ["s2_l24", [22, 24, 0], "JourneyMap"], ["s3_l32", [22, 24, 32], "JourneyMap"]]:
		Past.fresh()
		for s in 3:
			_done([Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3][s], row[1][s])
		await _open_home()
		_hub().call("_go_on", Curriculum.mission(row[0]))
		await get_tree().create_timer(3.0).timeout
		check(_hub().get_node_or_null(row[2]) != null, "after %s comes %s" % [row[0], row[2]])
		if row[0] == "s2_l24":
			var now := _hub().get_node_or_null("Mission")
			check(now != null and str(now.get("mission").get("id", "")) == "s3_l01", "and the boat sails straight to 3.1")
		await _shot("after_" + str(row[0]))
		await _close_home()
	# closed in the middle of 3.10
	Past.fresh()
	_done(Curriculum.STAGE1)
	_done(Curriculum.STAGE2)
	_done(Curriculum.STAGE3, 9)
	Journey.keep_place("s3_l10", "mk_whirl", {"kept": 1})
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	await _open_home()
	hand.call("_tap_control", _hub().find_child("Play", true, false))
	await get_tree().create_timer(3.0).timeout
	hand.call("_tap_control", (_hub().get_node("JourneyMap") as Node).find_child("Go", true, false))
	await get_tree().create_timer(3.0).timeout
	check(MissionSession.step == "mk_whirl" and str(MissionSession.active.get("id", "")) == "s3_l10", "closed in 3.10: Play, চলো, and it goes on in the same game", [MissionSession.active.get("id", ""), MissionSession.step])
	await _shot("resume_3_10")
	await _close_home()
