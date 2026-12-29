extends Node
## Pictures, a film and checks of "অভিভাবক কর্নার" (P3 scene 12).
##   PAR_DIR=<folder> PAR_WANT=pages|rules|gate|fit|cost|film PAR_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/parents_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const Gate = preload("res://scripts/ui/parent_gate.gd")
const Corner = preload("res://scripts/ui/grown_up_corner.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0
var _asked: Dictionary = {}
var _finger: Control


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level(_env("PAR_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_env("PAR_HERO", "bd_salwar"), 0, "আয়েশা")
	seed(12)
	for want in _env("PAR_WANT", "rules").split(","):
		await call("_" + want)
	if is_instance_valid(_page):
		_page.free()
	await _wait(0.3)
	print("parents_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, more: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("PAR_DIR"), OS.get_environment("PAR_TAG"), shot_name])


# =============================================================================
# Children
# =============================================================================

func _clean() -> void:
	for key in ProgressStore.keys():
		SaveManager.clear_setting(key)
	Mastery.forget()
	Mastery.day_offset = 0


func _answer(id: String, right: bool, chosen: String = "", skill: String = "audio", act: String = "detective") -> void:
	Mastery.record(id, skill, right, false, chosen, true, act)


## How a child has done: new, part, full, mistakes, clean, old.
func _child(kind: String) -> void:
	_clean()
	var missions := Curriculum.missions_of("letters")
	match kind:
		"part", "mistakes", "clean":
			for i in 6:
				for id in missions[i]["new"]:
					for n in 3:
						Mastery.day_offset = n - 2
						_answer(id, true, "", "audio" if n % 2 == 0 else "visual", ["detective", "fishing", "balloon"][n])
				Mastery.day_offset = 0
				Journey.complete(missions[i], 3 if i % 3 else 2)
			if kind != "clean":
				for n in 3:
					_answer("02_ba", false, "03_ta")
				_answer("03_ta", false, "02_ba")
				_answer("25_nun", false, "02_ba")
				_answer("25_nun", true)
			if kind == "mistakes":
				for id in ["23_lam", "10_ra", "12_sin", "26_waw"]:
					for n in 4:
						_answer(id, n == 3, "01_alif" if n < 2 else "20_fa", "audio" if n % 2 else "visual")
			_history([420, 0, 610, 540, 0, 760, 500])
		"full":
			for world: String in Curriculum.MISSION_WORLDS + [Curriculum.WORLD_MURAKKAB]:
				for id in Report.items_of(world):
					for n in 6:
						Mastery.day_offset = [-60, -58, -55, -48, -34, -2][n]
						_answer(id, true, "", "audio" if n % 2 == 0 else "visual", ["detective", "fishing", "balloon"][n % 3])
				Mastery.day_offset = 0
				for one in Curriculum.missions_of(world):
					Journey.complete(one, 3)
			for id in ["wd_1_1", "wd_1_2", "wd_2_1"]:
				if not ListenManager.get_letter(id).is_empty():
					_answer(id, false)
			_history([600, 620, 540, 700, 580, 760, 900])
		"old":
			# A save from before this version: letter counts and missions, no play log, no mastery.
			SaveManager.set_setting("listen_stage_progress", {"letters": {}})
			var counts := {}
			for id in ["01_alif", "02_ba", "24_mim", "23_lam"]:
				counts[id] = {"right": 6, "wrong": 1}
			ListenManager.record_letter_results(counts)
			SaveManager.set_setting(Journey.KEY, {"missions": {"w1_m01": {"best": 3, "stars": 3, "plays": 1}}})
			Mastery.forget()


## Seconds of the last seven days (today last), and a start eight days ago.
func _history(seconds: Array) -> void:
	var today := PlayLog.today()
	var days := {}
	for i in 7:
		if int(seconds[i]) > 0:
			days[str(today - 6 + i)] = {"sec": seconds[i], "right": 18, "wrong": 3}
	for i in 5:
		days[str(today - 12 + i)] = {"sec": 300, "right": 9, "wrong": 5}
	SaveManager.set_setting(PlayLog.KEY, {"since": today - 12, "days": days})


func _open(locked: bool = false) -> void:
	if is_instance_valid(_page):
		_page.free()
		await get_tree().process_frame
	_asked = {}
	_page = Corner.new()
	_page.name = "GrownUpCorner"
	_page.practice_requested.connect(func(entry: Dictionary) -> void: _asked = entry)
	(_frame if _frame else get_tree().root).add_child(_page)
	if not locked:
		_page.get_node("Gate").free()
		var start := Time.get_ticks_msec()
		_page.call("_build")
		await RenderingServer.frame_post_draw
		print("OPEN %d ms" % (Time.get_ticks_msec() - start))


func _top() -> Control:
	return _page.get_child(-1) as Control


func _close_top() -> void:
	_top().call("close")
	await _wait(0.4)


func _text(node: Node) -> String:
	var out := ""
	for label: Label in node.find_children("*", "Label", true, false):
		if label.is_visible_in_tree():
			out += label.text + "\n"
	return out


# =============================================================================
# Pictures
# =============================================================================

func _pages() -> void:
	_child("mistakes")
	await _open()
	await _wait(1.2)
	await _shot("01_corner")
	for page: Array in [["_open_lessons", "02_lessons"], ["_open_trouble", "03_trouble"], ["_open_history", "04_history"], ["_open_tools", "05_tools"]]:
		_page.call(page[0])
		await _wait(0.8)
		await _shot(page[1])
		if page[0] == "_open_lessons":
			for world in ["joined", "muqattaat", "harakat", "mashq_harakat", "madd_leen"]:
				_top().call("show_world", world)
				await _wait(0.3)
				await _shot("02_lessons_" + world)
			_top().call("show_world", "letters")
			(_top().find_child("Item_02_ba", true, false) as Button).pressed.emit()
			await _wait(0.8)
			await _shot("06_item")
			_top().get_child(-1).call("close")
			await _wait(0.4)
		await _close_top()
	for kind in ["new", "part", "clean", "full", "old"]:
		_child(kind)
		await _open()
		await _wait(1.0)
		await _shot("10_%s_corner" % kind)
		for page: Array in [["_open_lessons", "lessons"], ["_open_trouble", "trouble"], ["_open_history", "history"]]:
			if page[1] == "lessons" and kind != "full":
				continue
			_page.call(page[0])
			await _wait(0.8)
			await _shot("10_%s_%s" % [kind, page[1]])
			await _close_top()
	# The practice.
	_page.free()
	_child("mistakes")
	await _practice_pictures()


func _practice_pictures() -> void:
	MissionSession.clear()
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Report.practice_entry())
	get_tree().root.add_child(screen)
	_page = screen
	await _wait(2.0)
	await _shot("20_practice_pair")
	(screen.find_child("Go", true, false) as Button).pressed.emit()
	await _wait(1.5)
	await _shot("21_practice_letters")
	screen.call("_show_step", "practice")
	await _wait(1.0)
	await _shot("22_practice_game")
	MissionSession.results["check"] = {"rounds": 4, "mistakes": 0, "mixed": []}
	screen.call("_show_step", "celebrate")
	await _wait(2.0)
	await _shot("23_practice_thanks")
	MissionSession.clear()


# =============================================================================
# Rules
# =============================================================================

func _rules() -> void:
	# 1 A new child: nothing is made up.
	_child("new")
	var now := Report.overview()
	_check("new: no mission, no letter, no last lesson", now["done"] == 0 and now["letters"] == 0 and now["words"] == 0 and str(now["last"]).is_empty(), now)
	_check("new: no practice, no mistake, no pair", Report.practice_entry().is_empty() and Report.most_missed(5).is_empty() and Report.mixed_pairs(5).is_empty())
	_check("new: every letter is not learnt yet", Report.counts(Report.items_of("letters")) == {"good": 0, "practice": 0, "new": 29}, Report.counts(Report.items_of("letters")))
	_check("new: no history, no comparison", PlayLog.is_empty() and PlayLog.trend(Mastery.today()).is_empty() and Report.harder_sense().is_empty())
	_check("new: one piece of advice, the first mission", Report.advice().size() == 1 and str(Report.advice()[0]["text"]).contains("প্রথম মিশন"))
	await _open()
	_check("new: the page says practice will come, the button leads on", _page.find_child("Nothing", true, false) != null)
	(_page.find_child("Start", true, false) as Button).pressed.emit()
	_check("new: it leads to the first mission", str(_asked.get("id", "")) == str(Journey.recommended()["id"]) and not str(_asked.get("id", "")).is_empty(), _asked.get("id", ""))
	await _walk_pages("new")

	# 2 Part of the way, with mistakes.
	_child("part")
	now = Report.overview()
	_check("part: six of the levels of stage 1", now["done"] == 6 and now["of"] == Curriculum.missions_of("letters").size() and now["world"] == "letters", now)
	_check("part: the last lesson is the sixth", str(now["last"]) == str(Curriculum.missions_of("letters")[5]["title"]), now["last"])
	var pairs := Report.mixed_pairs(3)
	_check("part: ba and ta, four times, both ways added", pairs.size() == 1 and pairs[0]["a"] == "02_ba" and pairs[0]["b"] == "03_ta" and pairs[0]["times"] == 4, pairs)
	_check("part: ba is missed most", Report.most_missed(3)[0]["id"] == "02_ba" and Report.most_missed(3)[0]["wrong"] == 3, Report.most_missed(3))
	_check("part: ba needs practice, alif is known", Report.status("02_ba") == "practice" and Report.status("01_alif") == "good", [Report.status("02_ba"), Report.status("01_alif")])
	var entry := Report.practice_entry()
	var items: Array = entry["review"]
	_check("part: three to five for today, the pair among them", items.size() >= 3 and items.size() <= 5 and items.has("02_ba") and items.has("03_ta"), items)
	_check("part: the pair is shown side by side first", entry.get("pair", []) == ["02_ba", "03_ta"])
	_check("part: the same letters the next time (nothing by chance)", Report.practice_entry()["review"] == items)
	_check("part: a World 1 game for World 1 letters", Curriculum.REVISION_ACTIVITIES.has(str(entry["practice"])) and MissionScreen.ACTIVITIES.has(str(entry["practice"])), entry["practice"])
	var tips := Report.advice()
	_check("part: the first advice names the pair", str(tips[0]["text"]).contains(Report.name_of("02_ba")) and str(tips[0]["text"]).contains(Report.name_of("03_ta")), tips)
	for tip in tips:
		_check("advice never judges the child's own voice", not str(tip["text"]).contains("উচ্চারণ ভুল") and not str(tip["text"]).contains("ভুল উচ্চারণ"), tip["text"])
	_check("part: a week of play is counted", PlayLog.days_played(PlayLog.days(7, PlayLog.today())) == 5)
	_check("part: this week is better than the one before", PlayLog.trend(PlayLog.today()) == "better")
	await _open()
	(_page.find_child("Start", true, false) as Button).pressed.emit()
	await _wait(0.5)
	var things: Array = _top().get("things")
	_check("part: practice together opens, with the pair in it", things.size() >= 3 and things.size() <= 6 and things.has("02_ba") and things.has("03_ta"), things)
	_check("part: each one can be heard", things.all(func(id: String) -> bool: return ListenManager.has_letter_audio(ListenManager.sound_id(id))), things)
	_top().free()
	await _walk_pages("part")

	# 3 No mistakes; everything done; repeated mistakes; an old save.
	_child("clean")
	_check("clean: no pair, no missed one, no advice to repair", Report.mixed_pairs(3).is_empty() and Report.most_missed(3).is_empty() and not str(Report.advice()).contains("গুলিয়ে"))
	_check("clean: still something to keep warm", Report.practice_items().size() >= 3, Report.practice_items())
	await _open()
	await _walk_pages("clean")
	_child("full")
	now = Report.overview()
	_check("full: every open mission is done", now["all_done"] == now["all_of"] and int(now["all_of"]) >= 34, now)
	_check("full: every letter known", now["letters"] == Report.items_of("letters").size(), now)
	await _open()
	await _walk_pages("full")
	_child("mistakes")
	_check("mistakes: five at most, all weak ones", Report.practice_items().size() == 5, Report.practice_items())
	_check("mistakes: the worst first in the list", Report.most_missed(5)[0]["wrong"] >= Report.most_missed(5)[4]["wrong"])
	_child("old")
	_check("old save: what it knows is there", Report.overview()["done"] == 0 and Journey.done_count() == 1 and Mastery.attempts("02_ba") == 7 and str(Report.overview()["last"]).is_empty(), Report.overview())
	_check("old save: no minutes are made up", PlayLog.is_empty() and PlayLog.since() == PlayLog.today())
	await _open()
	await _walk_pages("old")
	# Broken values in a save do not break the page.
	SaveManager.set_setting(PlayLog.KEY, {"days": {"x": 3, "20000": "no"}, "since": "no"})
	_check("a broken play log counts as an empty one", PlayLog.is_empty() and PlayLog.since() == PlayLog.today())

	# 4 Few tries prove nothing.
	_clean()
	_answer("01_alif", true)
	_answer("01_alif", true, "", "visual", "fishing")
	_check("two right answers are not yet \"learnt\"", Report.status("01_alif") == "practice")

	# 5 Practice: no star, no prize, no step; what is learnt is kept.
	_child("part")
	var stars := VehicleCatalog.total_stars()
	var prizes := Rewards.got().duplicate()
	var missions := JSON.stringify(SaveManager.get_setting(Journey.KEY))
	var tries := Mastery.attempts("02_ba")
	await _play_practice()
	_check("practice: no star, no prize, the map stands still", VehicleCatalog.total_stars() == stars and Rewards.got() == prizes and JSON.stringify(SaveManager.get_setting(Journey.KEY)) == missions, [stars, VehicleCatalog.total_stars()])
	_check("practice: its answers count for learning", Mastery.attempts("02_ba") > tries)

	# 6 Time: not while paused, not while nobody plays, once however many screens are open.
	await _time()

	# 7 Wiped and brought back with the rest.
	_child("part")
	var log := str(PlayLog.days(14, PlayLog.today()))
	ProgressStore.wipe()
	_check("wipe: the play log goes too", PlayLog.is_empty())
	ProgressStore.restore()
	_check("restore: and comes back", str(PlayLog.days(14, PlayLog.today())) == log)


## Every page opens, shows its text and closes with Back.
func _walk_pages(kind: String) -> void:
	for page: Array in [["_open_path", "PathPage"], ["_open_care", "CarePage"], ["_open_lessons", "AllLessons"], ["_open_trouble", "TroublePage"], ["_open_history", "HistoryPage"], ["_open_tools", "Tools"]]:
		var before := _page.get_child_count()
		_page.call(page[0])
		await _wait(0.35)
		var top := _page.get_node_or_null(str(page[1]))
		_check("%s: %s opens" % [kind, page[1]], top != null and _page.get_child_count() == before + 1)
		if top == null:
			continue
		if page[1] == "AllLessons":
			for world in Report.worlds():
				top.call("show_world", world)
				await get_tree().process_frame
				await get_tree().process_frame
				var holder: Control = top.get("_page")
				if Curriculum.is_world_available(world) and Journey.world_unlocked(world):
					var counts := Report.counts(Report.items_of(world))
					_check("%s: %s: the numbers add up to its items" % [kind, world], int(counts["good"]) + int(counts["practice"]) + int(counts["new"]) == Report.items_of(world).size() and _text(holder).contains(KidUI.bn(int(counts["new"]))))
					_check("%s: %s: cards to touch" % [kind, world], holder.find_children("Item_*", "Button", true, false).size() >= mini(14, Report.items_of(world).size()))
				else:
					_check("%s: %s: said to be closed, no Arabic of it" % [kind, world], holder.find_child("Closed", true, false) != null and holder.find_children("Item_*", "Button", true, false).is_empty())
		var back := InputEventAction.new()
		back.action = "ui_cancel"
		back.pressed = true
		get_viewport().push_input(back)
		await _wait(0.4)
		_check("%s: Back closes %s only" % [kind, page[1]], is_instance_valid(_page) and _page.get_child_count() == before)


## Goes through the practice as a child does (its game and questions by their results).
func _play_practice() -> void:
	MissionSession.clear()
	if is_instance_valid(_page):
		_page.free()
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Report.practice_entry())
	get_tree().root.add_child(screen)
	_page = screen
	await _wait(0.4)
	_check("practice: no run in it", not (screen.get("_steps") as Array).has("run") and (screen.get("_steps") as Array).size() == 4, screen.get("_steps"))
	_check("practice: the pair stands side by side", screen.find_child("PairLine", true, false) != null and (screen.get("_lesson").get("cards") as Array).size() == 2)
	(screen.find_child("Go", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("practice: then all of today's letters", MissionSession.step == "intro" and (screen.get("_lesson").get("cards") as Array).size() >= 3)
	(screen.get("_lesson").get("go_button") as Button).pressed.emit()
	await _wait(0.4)
	_check("practice: then a game", MissionSession.step == "practice")
	(screen.find_child("Go", true, false) as Button).pressed.emit()
	await _wait(1.0)
	var game: Control = screen.get("_activity")
	_check("practice: the game opens with these letters", game != null and game.get("pool_override") == screen.call("_mission_letters"))
	if game:
		game.emit_signal("finished", {"rounds": 5, "mistakes": 1})
		game.queue_free()
	await _wait(0.5)
	_check("practice: then questions", MissionSession.step == "check")
	Mastery.record("02_ba", "audio", true, false, "", true, "learning_check")
	MissionSession.results["check"] = {"rounds": 4, "mistakes": 1, "mixed": [["02_ba", "03_ta"]]}
	screen.call("_show_step", "celebrate")
	await _wait(0.4)
	_check("practice: what was mixed up once more", screen.find_child("Review", true, false) != null)
	(screen.get("_lesson").get("go_button") as Button).pressed.emit()
	await _wait(0.5)
	_check("practice: thanks at the end, no stars", screen.find_child("Thanks", true, false) != null and (screen.call("get_new_rewards") as Array).is_empty() and int(screen.call("get_stars")) == 0)
	(screen.find_child("Done", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("practice: closed, nothing left running", not is_instance_valid(screen) and not MissionSession.is_active())


func _time() -> void:
	_clean()
	PlayLog._seconds = 0.0
	var a := PlayClock.new()
	var b := PlayClock.new()
	add_child(a)
	add_child(b)
	await _wait(1.5)
	var one: float = PlayLog._seconds
	_check("time: two open screens count once", one > 1.1 and one < 1.9, one)
	get_tree().paused = true
	await get_tree().create_timer(0.6, true).timeout
	get_tree().paused = false
	_check("time: a pause does not count", absf(float(PlayLog._seconds) - one) < 0.15, PlayLog._seconds)
	a.set("_idle", 100.0)
	b.set("_idle", 100.0)
	one = PlayLog._seconds
	await _wait(0.6)
	_check("time: a phone left lying does not count", absf(float(PlayLog._seconds) - one) < 0.05)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	Input.parse_input_event(tap)
	await _wait(0.5)
	_check("time: the next touch counts again", float(PlayLog._seconds) > one + 0.2)
	a.free()
	_check("time: written down when a screen closes", int(PlayLog.day(PlayLog.today())["sec"]) >= 1)
	b.free()


func _gate() -> void:
	_child("part")
	await _open(true)
	await _wait(0.4)
	var gate := _page.get_node("Gate")
	_check("gate: nothing of the corner is there before it", _page.get_node_or_null("Hall") == null)
	for i in 3:
		gate.set("_typed", "11")
		gate.call("_check")
	_check("gate: rests after three wrong answers", Gate.resting())
	gate.set("_typed", str(gate.get("_answer")))
	gate.call("_check")
	await get_tree().process_frame
	_check("gate: even the right answer waits then", is_instance_valid(gate) and _page.get_node_or_null("Hall") == null)
	await _open(true)
	gate = _page.get_node("Gate")
	await _wait(0.2)
	_check("gate: closed and opened again it still rests", Gate.resting() and _text(gate).contains("একটু পরে"))
	if OS.has_environment("PAR_DIR"):
		await _shot("07_gate_rest")
	Engine.set_meta(Gate.REST_UNTIL, 0.0)
	await _wait(0.2)
	gate.set("_typed", str(gate.get("_answer")))
	gate.call("_check")
	await _wait(0.4)
	_check("gate: then the right answer opens", _page.get_node_or_null("Hall") != null)
	_page.call("_ask_wipe")
	await _wait(0.3)
	_check("wipe: asks the sum again", _page.get_node_or_null("Gate") != null and Journey.done_count() == 6)
	gate = _page.get_node("Gate")
	gate.set("_typed", str(gate.get("_answer")))
	gate.call("_check")
	await _wait(0.3)
	_check("wipe: then asks what is to go", _page.get_node_or_null("WipePopup") != null and _page.get_node_or_null("ConfirmPopup") == null)
	(_page.get_node("WipePopup").find_child("Everything", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("wipe: then says what goes and asks once more", _page.get_node_or_null("ConfirmPopup") != null and Journey.done_count() == 6)
	(_page.get_node("ConfirmPopup").find_child("No", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("wipe: \"no\" keeps everything", Journey.done_count() == 6 and PlayLog.days_played(PlayLog.days(7, PlayLog.today())) == 5)


## No text runs out of its place, at three shapes of screen.
func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for box: Vector2i in ([Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)] if _env("PAR_BOX", "").is_empty() else [str_to_var("Vector2i(%s)" % _env("PAR_BOX", ""))]):
		_frame.size = box
		for kind in ["mistakes", "new", "full"]:
			_child(kind)
			await _open()
			await _wait(0.5)
			_look_over("%s %s corner" % [box, kind])
			if kind == "mistakes" and OS.has_environment("PAR_DIR"):
				await _shot("fit_%dx%d" % [box.x, box.y])
			for page in ["_open_path", "_open_care", "_open_lessons", "_open_trouble", "_open_history", "_open_tools", "_ask_wipe", "_open_time"]:
				_page.call(page)
				await _wait(0.45)
				_look_over("%s %s %s" % [box, kind, page])
				if page == "_open_path":
					for world: String in ["joined", "murakkab"]:
						_top().call("show_stage", world)
						await _wait(0.2)
						_look_over("%s %s stage %s" % [box, kind, world])
				_top().free()


func _look_over(where: String) -> void:
	var screen := Rect2(Vector2.ZERO, _frame.size).grow(1.0)
	var bad: Array[String] = []
	for label: Label in _page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.name == "Letter" or label.get_parent().name == "Letter":
			continue
		var font := label.get_theme_font("font")
		var big := label.get_theme_font_size("font_size")
		var scrolled := false
		var up: Node = label
		while up and up != _page:
			scrolled = scrolled or up is ScrollContainer
			up = up.get_parent()
		if not scrolled and not screen.encloses(label.get_global_rect()):
			bad.append("off the screen: " + label.text)
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			if not label.clip_text and font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > label.size.x + 2.0 or label.clip_text and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > label.size.x + 1.0:
				bad.append("too wide: " + label.text)
		elif label.get_minimum_size().y > maxf(label.custom_minimum_size.y, label.size.y) + 2.0:
			bad.append("too tall: " + label.text)
	_check(where, bad.is_empty(), bad)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_child("mistakes")
	await _open()
	await _wait(1.5)
	await _row("corner")
	for page: Array in [["_open_lessons", "lessons"], ["_open_trouble", "trouble"], ["_open_history", "history"]]:
		var start := Time.get_ticks_msec()
		_page.call(page[0])
		await RenderingServer.frame_post_draw
		print("OPEN %s %d ms" % [page[1], Time.get_ticks_msec() - start])
		await _wait(1.0)
		await _row(page[1])
		await _close_top()


func _row(what: String) -> void:
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	while times.size() < 600:
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - last) / 1000.0)
		last = Time.get_ticks_usec()
	times.sort()
	print("COST %-8s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB" % [what, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[300], times[570], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])


# =============================================================================
# The film
# =============================================================================

class Finger extends Control:
	var down: float = 0.0
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 34.0 - 8.0 * down, Color(1, 1, 1, 0.55), true, -1.0, true)
		draw_arc(Vector2.ZERO, 34.0 - 8.0 * down, 0.0, TAU, 32, Color(0.05, 0.3, 0.2, 0.9), 4.0, true)


func _touch(what: Variant, wait: float) -> void:
	var button: Control = what if what is Control else _page.find_child(str(what), true, false)
	if button == null:
		print("CHECK FAIL: film: no ", what)
		return
	var there := button.get_global_rect().get_center()
	var go := create_tween()
	go.tween_property(_finger, "position", there, 0.45).set_trans(Tween.TRANS_SINE)
	go.tween_property(_finger, "down", 1.0, 0.08)
	await go.finished
	if button is Button:
		(button as Button).button_down.emit()
		await _wait(0.08)
		(button as Button).button_up.emit()
		(button as Button).pressed.emit()
	_finger.set("down", 0.0)
	await _wait(wait)


func _film() -> void:
	AudioManager.start_menu_music(0.5)
	_child("mistakes")
	await _open(true)
	_finger = Finger.new()
	_finger.z_index = 200
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	layer.add_child(_finger)
	_finger.position = Vector2(800, 700)
	await _wait(1.0)
	var gate := _page.get_node("Gate")
	for digit in str(gate.get("_answer")):
		await _touch(gate.find_child("Key_%s" % digit, true, false), 0.2)
	await _touch(gate.find_child("Sure", true, false), 2.0)
	for card: Control in (_page.get("_cards") as Array).slice(0, 3):
		await _touch(card.get("speaker"), 1.7)
	await _touch("Way_Lessons", 1.6)
	var top := _top()
	for tab in ["joined", "mashq_harakat", "letters"]:
		await _touch(top.find_child("Tab_" + tab, true, false), 1.3)
	await _touch(top.find_child("Item_02_ba", true, false), 2.2)
	await _touch(top.get_child(-1).find_child("Item_02_ba", true, false), 1.6)
	top.get_child(-1).call("close")
	await _wait(0.6)
	await _touch(top.find_child("Close", true, false), 0.8)
	await _touch("Way_Trouble", 3.6)
	top = _top()
	await _touch(top.find_child("Item_10_ra", true, false), 1.6)
	await _touch(top.find_child("Close", true, false), 0.8)
	await _touch("Way_History", 3.4)
	await _touch(_top().find_child("Close", true, false), 0.8)
	await _touch("ToolsButton", 2.0)
	await _touch(_top().find_child("Close", true, false), 0.8)
	await _touch("Start", 0.3)
	# The practice, played by a bot as a child would.
	_page.free()
	MissionSession.clear()
	var screen := Control.new()
	screen.set_script(MissionScreen)
	var entry := Report.practice_entry()
	entry["practice"] = "fishing"
	screen.set("mission", entry)
	get_tree().root.add_child(screen)
	_page = screen
	await _wait(7.5)
	await _touch(screen.get("_lesson").get("go_button"), 9.0)
	await _touch(screen.get("_lesson").get("go_button"), 2.6)
	await _touch(screen.find_child("Go", true, false), 0.5)
	await _bot(screen, 2)
	await _wait(0.8)
	await _touch(screen.find_child("Go", true, false), 0.5)
	await _bot(screen, 4)
	await _wait(1.0)
	while screen.find_child("Review", true, false):
		await _touch(screen.get("_lesson").get("go_button"), 1.0)
	await _wait(3.0)
	await _touch(screen.find_child("Done", true, false), 1.2)
	layer.queue_free()


## Answers the open game until it has gone, or ends it after `rounds` of them.
func _bot(screen: Control, rounds: int) -> void:
	var game: Control = screen.get("_activity")
	var guard := 0.0
	var last := -1
	while is_instance_valid(game) and screen.get("_activity") == game and guard < 60.0:
		await _wait(0.4)
		guard += 0.4
		if not is_instance_valid(game) or screen.get("_activity") != game:
			return
		if int(game.get("_round")) > rounds and rounds == 2:
			game.call("_finish")
			return
		if game.has_method("task_pending") and bool(game.call("task_pending")):
			await _wait(0.6)
			if is_instance_valid(game) and bool(game.call("task_pending")):
				game.call("task_tap")
			continue
		if bool(game.get("_round_locked")) or int(game.get("_round")) == last or bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) < float(game.get("_sound_at")) + 1.3:
			continue
		last = int(game.get("_round"))
		var right := str((game.get("_current") as Dictionary).get("correct", ""))
		var control: Control = game.call("_choice_control", right)
		if control:
			var go := create_tween()
			go.tween_property(_finger, "position", control.get_global_rect().get_center(), 0.35)
			await go.finished
		if is_instance_valid(game) and game.has_method("_on_item_pressed"):
			game.call("_on_item_pressed", (game.get("_item_ids") as Array).find(right))
