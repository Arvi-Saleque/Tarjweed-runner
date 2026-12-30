extends Node
## Batch 08.5: the time of the day once more, by a stopwatch of its own. Nothing waits and no clock runs by itself: the PlayClock of the real screens is stopped and moved by hand, frame by frame, and beside it
## the test adds up what really went by. So 600 seconds are 600.0, and what is missing can be told to the tenth.
## godot --headless --path . res://tests/clock_check.tscn          CLOCK_CSV=<file>

const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

var _passed := 0
var _failed := 0
var _rows: Array[String] = ["what,really_went_by,counted,difference,allowed,ok"]


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


## `went`: the stopwatch; `counted`: the game. They may differ by `most` seconds.
func same(what: String, went: float, counted: float, most: float) -> void:
	var ok := absf(went - counted) <= most
	_rows.append("%s,%.1f,%.1f,%.1f,%.1f,%s" % [what.replace(",", ";"), went, counted, counted - went, most, ok])
	check(ok, what, "%.1f instead of %.1f" % [counted, went])


func _fresh(minutes: int = 15) -> void:
	PlayLog._seconds = 0.0
	PlayLog._learned = 0.0
	SaveManager.clear_setting("play_today")
	SaveManager.clear_setting("play_log")
	PlayTime.set_limit_minutes(minutes)


## All clocks under `node` are moved by hand for so many seconds: 25 frames in a second. Gives back what went by.
func _run(node: Node, seconds: float, touched: bool = true) -> float:
	var clocks := _clocks(node)
	var went := 0.0
	while went < seconds - 0.001:
		PlayLog._frame = -1
		PlayLog._frame_learned = -1
		for k in clocks.size():
			if k > 0:                          # (the same frame for all of them)
				PlayLog._frame = Engine.get_process_frames()
				PlayLog._frame_learned = Engine.get_process_frames()
			if touched:
				clocks[k].set("_idle", 0.0)
			if clocks[k].can_process():
				clocks[k]._process(0.04)
		went += 0.04
	return went


func _clocks(node: Node) -> Array[Node]:
	var out: Array[Node] = []
	for one in [node] + node.find_children("*", "", true, false):
		if one.get_script() == PlayClock:
			one.set_process(false)
			out.append(one)
	return out


## The app is killed: only what stands on the disk is left.
func _killed() -> void:
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	PlayLog._seconds = 0.0
	PlayLog._learned = 0.0


func _ready() -> void:
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	Past.fresh()
	var clock := PlayClock.new()
	add_child(clock)
	# the 590 of Batch 05
	_fresh()
	var went := _run(clock, 600.0)
	same("ten minutes in one go", went, PlayTime.used_seconds(), 0.1)
	_fresh()
	went = 0.0
	for k in 30:
		went += _run(clock, 20.0)
		clock.notification(NOTIFICATION_APPLICATION_PAUSED)
		clock.notification(NOTIFICATION_APPLICATION_RESUMED)
	same("thirty short visits, the app only goes to the background", went, PlayTime.used_seconds(), 0.1)
	for visits: int in [10, 30]:
		for long: float in [20.0, 20.5]:
			_fresh()
			went = 0.0
			for k in visits:
				went += _run(clock, long)
				clock.notification(NOTIFICATION_APPLICATION_PAUSED)
				_killed()
				clock.notification(NOTIFICATION_APPLICATION_RESUMED)
			same("%d visits of %.1f s, the app is killed after each: less than a second is lost each time" % [visits, long], went, PlayTime.used_seconds(), float(visits))
			check(PlayTime.used_seconds() <= went + 0.1, "and never is anything added")
	_fresh()
	went = _run(clock, 100.0)
	_killed()                                  # (no word from the phone before: a crash)
	same("a crash without a warning: at most what was gathered since the last writing", went, PlayTime.used_seconds(), 15.0)
	# away, paused, idle
	_fresh()
	went = _run(clock, 60.0)
	clock.notification(NOTIFICATION_APPLICATION_PAUSED)
	_run(clock, 300.0)
	clock.notification(NOTIFICATION_APPLICATION_RESUMED)
	went += _run(clock, 60.0)
	same("five minutes in the background do not count", went, PlayTime.used_seconds(), 0.1)
	get_tree().paused = true
	_run(clock, 120.0)
	get_tree().paused = false
	went += _run(clock, 30.0)
	same("two minutes of pause do not count", went, PlayTime.used_seconds(), 0.1)
	_fresh()
	clock.set("_idle", 0.0)
	_run(clock, 200.0, false)
	same("nobody there: it stops after 45 seconds", 45.0, PlayTime.used_seconds(), 0.1)
	# midnight, clocks
	_fresh()
	var now := fposmod(float(Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())), 86400.0)
	PlayLog.shift = int(86400.0 - 120.0 - now)      # 23:58
	went = _run(clock, 100.0)
	PlayLog.flush()
	PlayLog.shift += 240                       # 00:02
	went += _run(clock, 100.0)
	PlayLog.flush()
	same("over midnight: one day of play", went, PlayTime.used_seconds(), 0.1)
	var book: int = PlayLog.day(PlayLog.today())["all"] + PlayLog.day(PlayLog.today() - 1)["all"]
	same("and the two dates in the book of the grown-ups give the same sum", went, book, 2.0)
	PlayLog.shift += 5 * 3600
	same("after a night: a new day", 0.0, PlayTime.used_seconds(), 1.0)
	PlayLog.shift = 0
	_fresh()
	went = _run(clock, 300.0)
	PlayLog.flush()
	for hours: int in [3, -3, -26]:
		PlayLog.shift = hours * 3600 if absi(hours) < 24 and posmod(int(now / 3600.0) + hours, 24) == int(now / 3600.0) + hours else (-26 * 3600 if hours == -26 else 0)
		same("the clock is set %d hours: nothing is given, nothing taken" % hours, went, PlayTime.used_seconds(), 0.1)
	PlayLog.shift = 0
	# more time from a grown-up
	_fresh(10)
	went = _run(clock, 640.0)
	PlayTime.give_more(5)
	same("five minutes more are five minutes from now", 300.0, PlayTime.left_seconds(), 0.1)
	_run(clock, 299.0)
	check(not PlayTime.is_time_up(), "a second before: not over")
	_run(clock, 1.1)
	check(PlayTime.is_time_up(), "and then it is")
	clock.free()
	await _screens()
	if OS.has_environment("CLOCK_CSV"):
		FileAccess.open(OS.get_environment("CLOCK_CSV"), FileAccess.WRITE).store_string("\n".join(_rows) + "\n")
	print("clock_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


## The real screens: each has its clock, one minute in it is one minute.
func _screens() -> void:
	Past.give([22, 24, 3], 0.8, [4])
	for one: Array in [["a story (1.1, the opening)", "s1_l01", "opening"], ["a game (1.1)", "s1_l01", "sugar_dots"], ["a tale of stage 2", "s2_l02", "tale_open"], ["a level of stage 3", "s3_l02", ""], ["the little adventure", "daily", ""]]:
		_fresh()
		var entry: Dictionary = Daily.build("letters") if one[1] == "daily" else Curriculum.mission(one[1]).duplicate(true)
		if not str(one[2]).is_empty():
			entry["steps"] = (entry["steps"] as Array).slice((entry["steps"] as Array).find(one[2]))
		var screen := Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", entry)
		add_child(screen)
		await get_tree().process_frame
		var from := PlayTime.used_seconds()
		var went := _run(screen, 60.0)
		same("%s: one minute" % one[0], went, PlayTime.used_seconds() - from, 0.1)
		screen.free()                            # left in the middle
		PlayLog.flush()
		_killed()
		same("%s: left in the middle, the minute is kept" % one[0], went, PlayTime.used_seconds() - from, 1.0)
		check(PlayLog.day(PlayLog.today())["sec"] >= 59, "%s: and it is learning" % one[0], PlayLog.day(PlayLog.today()))
		MissionSession.clear()
	# grown-ups
	_fresh()
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(home)
	await get_tree().create_timer(0.5).timeout
	var hub := home.find_child("HomeHub", true, false)
	_clocks(home)
	var before := PlayTime.used_seconds()
	var out := _run(home, 60.0)
	same("Home: play, a minute is a minute", out, PlayTime.used_seconds() - before, 0.1)
	check(PlayLog.day(PlayLog.today())["sec"] <= 1, "but no learning", PlayLog.day(PlayLog.today()))
	hub.call("_open_corner")
	await get_tree().create_timer(0.3).timeout
	before = PlayTime.used_seconds()
	_run(home, 120.0)
	same("the pages of the grown-ups are not the child's time", 0.0, PlayTime.used_seconds() - before, 0.1)
	home.free()
	_fresh()
	var page: Control = load("res://scripts/ui/parents/together_page.gd").new()
	add_child(page)
	await get_tree().process_frame
	before = PlayTime.used_seconds()
	out = _run(page, 60.0)
	same("practising together with a grown-up counts", out, PlayTime.used_seconds() - before, 0.1)
	page.free()
