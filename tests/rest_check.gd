extends Node
## Batch 05: what happens when today's time runs out in the middle of something, in the real screens. The time is written into the book (play_today); nothing waits for real minutes.
## godot --headless --path . res://tests/rest_check.tscn

const Past = preload("res://tests/learn_past.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
var _passed := 0
var _failed := 0
var screen: Control
var _home := 0


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _time(used: float) -> void:
	PlayLog._seconds = 0.0
	SaveManager.set_setting("play_today", {"day": PlayLog.today(), "sec": used, "last": PlayLog.unix(), "extra": 0.0, "told": true})


func _open(level: String, step: String, results: Dictionary = {}) -> void:
	if is_instance_valid(screen):
		screen.queue_free()
		await get_tree().process_frame
	MissionSession.clear()
	Journey.keep_place(level, step, results)
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission(level).duplicate(true))
	_home = 0
	screen.connect("home_requested", func() -> void: _home += 1)
	add_child(screen)
	await get_tree().create_timer(1.2).timeout


func _bye() -> Node:
	return screen.get_node_or_null("Goodbye") if is_instance_valid(screen) else null


func _ready() -> void:
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	PlayTime.set_limit_minutes(15)
	Past.fresh()
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3.slice(0, 9)]:
		for entry: Dictionary in stage:
			Journey.complete(entry, 3)
	var stars := Journey.total_stars()
	# in a lesson: the game is finished, then the goodbye; the level waits at the next part
	_time(890)
	await _open("s3_l10", "mk_open")
	check(_bye() == null, "ten seconds are left: nothing is broken off")
	_time(905)
	await get_tree().create_timer(0.6).timeout
	check(_bye() == null and is_instance_valid(screen.get("_activity")), "over: the game one is in goes on")
	screen.get("_activity").emit_signal("finished", {"stars": 3, "mistakes": 0, "rounds": 3})
	await get_tree().create_timer(0.8).timeout
	check(_bye() != null, "it is finished: the goodbye")
	check(Journey.place("s3_l10").get("step", "") == "mk_scoops", "the level goes on at the next part", Journey.place("s3_l10"))
	check(Journey.total_stars() == stars and not Journey.is_done("s3_l10"), "no star that was not earned")
	# a grown-up gives more
	PlayTime.give_more(5)
	_bye().emit_signal("closed", true)
	_bye().queue_free()
	await get_tree().create_timer(1.2).timeout
	check(MissionSession.step == "mk_scoops" and _bye() == null and is_instance_valid(screen.get("_activity")), "five more minutes: it goes on at once", MissionSession.step)
	# "finished for today"
	_time(5000)
	screen.get("_activity").emit_signal("finished", {"stars": 3, "mistakes": 0, "rounds": 3})
	await get_tree().create_timer(0.8).timeout
	check(_bye() != null, "over again")
	_bye().call("_close", false)
	await get_tree().create_timer(0.6).timeout
	check(_home == 1 and not MissionSession.is_active() and Journey.place("s3_l10").get("step", "") == "mk_open_b", "home; the level waits", [_home, Journey.place("s3_l10")])
	# long over: the game itself stops between two questions, and what was answered stays
	_time(0)
	await _open("s2_l08", "shape_mend")
	var game: Control = screen.get("_activity")
	var asked: String = str(game.get("_current")["correct"])
	Mastery.record(asked, "context", true)
	var had := Mastery.attempts(asked)
	_time(900 + 200)
	game.call("_round_done")
	await get_tree().create_timer(0.8).timeout
	check(_bye() != null and Journey.place("s2_l08").get("step", "") == "shape_mend", "three minutes over: between two questions", Journey.place("s2_l08"))
	check(Mastery.attempts(asked) == had, "what was answered stays, nothing is added")
	# in the check: nothing that was not answered counts as wrong
	_time(0)
	await _open("s3_l09", "mk_check")
	var before := JSON.stringify(Mastery.all_records())
	_time(900 + 200)
	screen.get("_activity").call("_round_done")
	await get_tree().create_timer(0.8).timeout
	check(_bye() != null and JSON.stringify(Mastery.all_records()) == before and Journey.stars("s3_l09") == 3, "in a check: no wrong answers for what was not asked, the old stars stay")
	check(Journey.place("s3_l09").get("step", "") == "mk_check", "the check is taken from its beginning")
	# a told ending is still told
	_time(905)
	await _open("s2_l24", "last_door", {"check": {"rounds": 20, "mistakes": 0, "stars": 3}})
	screen.get("_activity").emit_signal("finished", {"stars": 3, "mistakes": 0, "rounds": 5})
	await get_tree().create_timer(1.0).timeout
	var steps: Array = Curriculum.mission("s2_l24")["steps"]
	check(_bye() == null and MissionSession.step == steps[steps.find("last_door") + 1], "the last question is answered: the story still ends", [MissionSession.step, _bye() != null])
	# the stars are always given
	_time(5000)
	var at: int = steps.find("celebrate")
	await _open("s2_l24", steps[at - 1], {"check": {"rounds": 20, "mistakes": 0, "stars": 3}})
	screen.call("_next_step")
	await get_tree().create_timer(1.0).timeout
	check(MissionSession.step == "celebrate" and _bye() == null, "the feast is not taken away", MissionSession.step)
	# the last pages of 3.32 wait
	await _open("s3_l32", "isle_open_c", {"check": {"rounds": 3, "mistakes": 0}})
	screen.call("_next_step")
	await get_tree().create_timer(0.8).timeout
	check(_bye() != null and Journey.place("s3_l32").get("step", "") == "mk_teach", "3.32 long over: it waits at the next part", Journey.place("s3_l32"))
	# the little adventure
	_time(0)
	Past.give([22, 0, 0], 0.7, [4, 2])
	var entry := Daily.open()
	check(not entry.is_empty(), "there is a little adventure")
	if is_instance_valid(screen):
		screen.queue_free()
	MissionSession.clear()
	if not entry.is_empty():
		screen = Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", entry)
		add_child(screen)
		await get_tree().create_timer(1.0).timeout
		_time(5000)
		(screen.get("_activity") as Control).emit_signal("finished", {"stars": 3})
		await get_tree().create_timer(0.8).timeout
		check(_bye() != null or MissionSession.step == "celebrate", "the little adventure keeps to the time too")
		screen.queue_free()
	await _home_check()
	PlayTime.set_limit_minutes(15)
	SaveManager.clear_setting("play_today")
	Past.fresh()
	print("rest_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _home_check() -> void:
	MissionSession.clear()
	_time(0)
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(home)
	await get_tree().create_timer(2.5).timeout
	var hub := home.find_child("HomeHub", true, false)
	check(hub.get_node_or_null("Goodbye") == null, "Home with time left: Home")
	_time(905)
	await get_tree().create_timer(1.6).timeout
	check(hub.get_node_or_null("Goodbye") != null, "the time runs out on Home: the goodbye comes by itself")
	hub.get_node("Goodbye").call("_close", false)
	await get_tree().create_timer(1.6).timeout
	check(hub.get_node_or_null("Goodbye") == null, "and not again and again")
	for way: Array in [["_open_mission", [Curriculum.mission("s3_l10")], "Mission"], ["_open_village", [], "MyVillage"], ["_open_garage", [], "Garage"], ["_open_play_corner", [], "PlayCorner"]]:
		hub.callv(way[0], way[1])
		await get_tree().create_timer(0.4).timeout
		check(hub.get_node_or_null("Goodbye") != null and hub.get_node_or_null(way[2]) == null, "over: %s does not open" % way[2])
		if hub.get_node_or_null("Goodbye"):
			hub.get_node("Goodbye").call("_close", false)
		await get_tree().create_timer(0.4).timeout
	hub.call("_open_corner")
	await get_tree().create_timer(1.0).timeout
	check(hub.get_node_or_null("GrownUpCorner") != null, "the corner for grown-ups is always open")
	var used := PlayTime.used_seconds()
	await get_tree().create_timer(3.0).timeout
	check(PlayTime.used_seconds() - used < 0.6, "and costs the child no time", PlayTime.used_seconds() - used)
	home.queue_free()
	await get_tree().process_frame
