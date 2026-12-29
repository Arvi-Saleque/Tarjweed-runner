extends Node
## Batch 05: the time of the day. Made-up minutes go through the real clock (PlayLog.tick, PlayTime); the date is moved by PlayLog.shift, never the clock of the computer. TIME_CSV=<file> writes what was measured.
## godot --headless --path . res://tests/time_check.tscn -- --stage2 --stage3

const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const DAY := 86400
var _passed := 0
var _failed := 0
var _rows: Array[String] = ["what,wanted,measured,ok"]


func check(ok: bool, what: String, wanted: Variant = "", got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	_rows.append("%s,%s,%s,%s" % [what.replace(",", ";"), wanted, got, ok])
	if not ok:
		print("FAIL ", what, " wanted ", wanted, " got ", got)


func _fresh(minutes: int) -> void:
	PlayLog._seconds = 0.0
	PlayLog._learned = 0.0
	SaveManager.clear_setting("play_today")
	SaveManager.clear_setting("play_log")
	PlayTime.set_limit_minutes(minutes)


## So many seconds of play, frame by frame (each a tenth of a second, as if every one were a frame of its own).
func _play(seconds: float, learning: bool = true) -> void:
	for i in int(round(seconds * 10.0)):
		PlayLog._frame = -1
		PlayLog._frame_learned = -1
		PlayLog.tick(0.1, learning)
		if i % 600 == 599:
			PlayLog.shift += 60
	PlayLog.shift += int(seconds) % 60


## From noon on (the tests of midnight set their own hour).
func _hour(hour: float) -> void:
	PlayLog.shift = 0
	var now := fposmod(float(Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())), DAY)
	PlayLog.shift = int(hour * 3600.0 - now)


func _ready() -> void:
	_hour(12)
	for minutes in [10, 15, 20, 30]:
		_fresh(minutes)
		_play(minutes * 60 - 130)
		check(not PlayTime.wants_word() and not PlayTime.is_time_up(), "%d minutes: nothing is said too early" % minutes, 130, PlayTime.left_seconds())
		_play(15)
		check(PlayTime.wants_word(), "%d minutes: a word near the last two" % minutes, "<=120", PlayTime.left_seconds())
		PlayTime.word_was_said()
		check(not PlayTime.wants_word(), "%d minutes: it is said once" % minutes)
		_play(120)
		check(PlayTime.is_time_up() and not PlayTime.is_long_over(), "%d minutes: over, and the small thing may be finished" % minutes, minutes * 60, roundf(PlayTime.used_seconds()))
		_play(180)
		check(PlayTime.is_long_over(), "%d minutes: three minutes later the game stops between two questions" % minutes)
		SaveManager.save_now()
		check(absf(PlayTime.used_seconds() - (minutes * 60 + 185)) < 3.0, "%d minutes: every second is counted once" % minutes, minutes * 60 + 185, roundf(PlayTime.used_seconds()))
	_fresh(0)
	_play(3 * 3600)
	check(PlayTime.left_seconds() == -1.0 and not PlayTime.is_time_up() and not PlayTime.wants_word(), "no limit: never over")
	_hour(12)
	_fresh(15)
	SaveManager.set_setting("play_limit_minutes", 20)
	check(PlayTime.get_limit_minutes() == 20, "a choice from before stays")
	SaveManager.set_setting("play_limit_minutes", 17)
	check(PlayTime.get_limit_minutes() == 15, "something unreadable: 15")
	SaveManager.clear_setting("play_limit_minutes")
	check(PlayTime.get_limit_minutes() == 15, "nobody has chosen: 15, as it was")
	# more time by a grown-up: today only
	_fresh(10)
	_play(660)
	PlayTime.give_more(5)
	check(absf(PlayTime.left_seconds() - 300.0) < 2.0, "5 more: five minutes from now", 300, PlayTime.left_seconds())
	_play(200)
	check(PlayTime.wants_word(), "and the word comes again before these are over")
	_play(101)
	check(PlayTime.is_time_up(), "over again")
	PlayTime.give_more(15)
	check(absf(PlayTime.left_seconds() - 900.0) < 2.0, "15 more", 900, PlayTime.left_seconds())
	PlayLog.flush()
	PlayLog.shift += DAY
	check(absf(PlayTime.left_seconds() - 600.0) < 1.0, "the next day has its own ten minutes, nothing extra", 600, PlayTime.left_seconds())
	check(PlayLog.day(PlayLog.today() - 1)["all"] >= 955, "and yesterday is kept in the book", 960, PlayLog.day(PlayLog.today() - 1)["all"])
	# closed and opened again
	_hour(12)
	_fresh(15)
	_play(400)
	PlayLog.flush()
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	check(absf(PlayTime.used_seconds() - 400.0) < 2.0, "closed and opened: what was played stays", 400, PlayTime.used_seconds())
	for k in 10:                               # ten short visits
		_play(20)
		PlayLog.flush()
		SaveManager.save_now()
		SaveManager.call("_load_from_disk")
		PlayLog._seconds = 0.0                   # (what is under a second is gone with the app)
	check(absf(PlayTime.used_seconds() - 600.0) < 11.0, "ten short visits are counted too", 600, PlayTime.used_seconds())
	# midnight
	_hour(23.9)
	_fresh(15)
	_play(300)                                 # 23:54 .. 23:59
	PlayLog.flush()
	PlayLog.shift += 120                       # 00:01, still playing
	check(absf(PlayTime.used_seconds() - 300.0) < 2.0, "midnight in the middle: no second allowance at once", 300, PlayTime.used_seconds())
	_play(300)
	check(absf(PlayTime.used_seconds() - 600.0) < 2.0, "it goes on counting", 600, PlayTime.used_seconds())
	PlayLog.flush()
	PlayLog.shift += 8 * 3600                  # after a night's sleep
	check(PlayTime.used_seconds() < 1.0, "in the morning a new day has begun", 0, PlayTime.used_seconds())
	# clocks and journeys
	_hour(12)
	_fresh(15)
	_play(600)
	PlayLog.flush()
	PlayLog.shift += 2 * 3600                  # (a time zone further east)
	check(absf(PlayTime.used_seconds() - 600.0) < 2.0, "two hours forward: the same day", 600, PlayTime.used_seconds())
	PlayLog.shift -= DAY                       # the date set back
	check(absf(PlayTime.used_seconds() - 600.0) < 2.0, "the date set back a day: nothing is given back", 600, PlayTime.used_seconds())
	_hour(12)
	_fresh(15)
	PlayLog.shift += 400 * DAY                 # the clock ran a year ahead ...
	_play(900)
	PlayLog.flush()
	PlayLog.shift -= 400 * DAY                 # ... and was set right
	check(not PlayTime.is_time_up(), "a clock that ran a year ahead does not shut the game for a year")
	# two screens at once
	_hour(12)
	_fresh(15)
	for i in 600:
		PlayLog._frame = -1
		PlayLog._frame_learned = -1
		PlayLog.tick(0.1, false)                 # Home under it
		PlayLog.tick(0.1, true)                  # the level
		PlayLog.tick(0.1, true)                  # the game in the level
	PlayLog.flush()
	var day := PlayLog.day(PlayLog.today())
	check(absi(day["all"] - 60) <= 2 and absi(day["sec"] - 60) <= 2, "three screens over each other: one minute is one minute", 60, day["all"])
	_play(120, false)
	PlayLog.flush()
	day = PlayLog.day(PlayLog.today())
	check(absi(day["all"] - 180) <= 2 and absi(day["sec"] - 60) <= 2, "the village is play, but no learning", "180/60", "%d/%d" % [day["all"], day["sec"]])
	PlayLog._frame = -1
	PlayLog.tick(9.0, true)
	check(PlayLog.waiting_seconds() <= 1.3, "a frame that took nine seconds (loading) counts a quarter of one", 0.25, PlayLog.waiting_seconds())
	# the clock of a screen: idle, listening, away, paused
	_fresh(15)
	await _clock_of_a_screen()
	# old books
	SaveManager.set_setting("play_log", {"since": PlayLog.today() - 3, "days": {str(PlayLog.today() - 1): {"sec": 540, "right": 12, "wrong": 3}, "x": 4, "77": "y"}})
	day = PlayLog.day(PlayLog.today() - 1)
	check(day["sec"] == 540 and day["all"] == 540 and day["right"] == 12, "a book from before: its minutes stay", 540, day["all"])
	for broken: Variant in ["x", 4, {"sec": "a"}, {"day": 3}, [], {"sec": -5, "day": PlayLog.today()}]:
		SaveManager.set_setting("play_today", broken)
		check(PlayTime.used_seconds() < 20.0 and PlayTime.left_seconds() > 0.0, "an unreadable day is a new one (%s)" % str(broken))
	# how often the disk is written
	_fresh(15)
	SaveManager.save_now()
	var before: int = SaveManager.writes
	_play(600)
	check(SaveManager.writes - before <= 2, "ten minutes in one go: the disk is not written in every frame", "<=2", SaveManager.writes - before)
	PlayLog.shift = 0
	_fresh(15)
	if OS.has_environment("TIME_CSV"):
		FileAccess.open(OS.get_environment("TIME_CSV"), FileAccess.WRITE).store_string("\n".join(_rows) + "\n")
	print("time_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _measure(seconds: float) -> float:
	var from := PlayTime.used_seconds()
	await get_tree().create_timer(seconds).timeout
	return PlayTime.used_seconds() - from


func _clock_of_a_screen() -> void:
	Engine.time_scale = 10.0
	Engine.max_fps = 120
	var clock := PlayClock.new()
	add_child(clock)
	await get_tree().create_timer(1.0).timeout
	var got: float = await _measure(20.0)
	check(absf(got - 20.0) < 3.0, "a screen that is open counts", 20, got)
	got = await _measure(60.0)
	check(got > 15.0 and got < 32.0, "nobody touches it for 45 seconds: it stops", "about 24", got)
	got = await _measure(20.0)
	check(got < 0.5, "and stays still", 0, got)
	clock.set("_idle", 0.0)
	clock.patience = func() -> float: return 150.0
	got = await _measure(100.0)
	check(absf(got - 100.0) < 8.0, "a story is watched without a touch", 100, got)
	clock.set("_idle", 0.0)
	clock.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	got = await _measure(20.0)
	check(got < 0.5, "the app is in the background: nothing", 0, got)
	clock.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	got = await _measure(10.0)
	check(absf(got - 10.0) < 2.0, "back again: it goes on, and what lay between is not added", 10, got)
	clock.counts = func() -> bool: return false
	got = await _measure(10.0)
	check(got < 0.5, "a page for grown-ups lies over it: nothing", 0, got)
	clock.counts = Callable()
	clock.set("_idle", 0.0)
	get_tree().paused = true
	var from := PlayTime.used_seconds()
	await get_tree().create_timer(10.0, true).timeout
	get_tree().paused = false
	check(PlayTime.used_seconds() - from < 0.5, "paused: nothing", 0, PlayTime.used_seconds() - from)
	clock.queue_free()
	Engine.time_scale = 1.0
	await get_tree().process_frame
