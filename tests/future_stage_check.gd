extends Node
## Batch 08.5: can the game take in a stage it does not know yet? Two made-up stages (tests/future: another number of levels, another kind of question each) and one that is switched off are put into the running
## game, and all that a stage touches is looked at: the way, its levels in the real screen, what is known, help, the little adventure, the pages for grown-ups, the clock, the save, both languages, the voices,
## what stays in memory. Then they are taken out again, and the game has to be the one it was: 78 levels, none of them a test.
##   godot --headless --path . res://tests/future_stage_check.tscn        FS_SHOTS=<folder> (a window)

const Book = preload("res://scripts/learning/stage_book.gd")
const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Support = preload("res://scripts/learning/support.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Facts = preload("res://scripts/learning/parent_facts.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

var _passed := 0
var _failed := 0
var _part := ""


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL [%s] %s%s" % [_part, what, "" if str(got).is_empty() else " got %s" % [got]])


func _ready() -> void:
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	PlayTime.set_limit_minutes(0)
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	Lang.use("bn")
	await get_tree().process_frame
	var before := _picture_of_the_game()
	Past.fresh()
	Past.give([22, 24, 32], 0.9, [4])
	Book.use_for_test([load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new(), load("res://tests/future/stage_off.gd").new()])
	for part: String in ["registration", "way", "levels", "played", "known", "help", "adventure", "grown_ups", "clock", "save", "languages", "voices", "done", "whole", "memory", "switched_off"]:
		_part = part
		await call("_" + part)
		print("PART %s: %d passed, %d failed so far" % [part, _passed, _failed])
	_part = "taken out again"
	Lang.use("bn")
	Book.use_for_test([])
	Past.fresh()
	check(_picture_of_the_game() == before, "the game is the one it was")
	check(not Mastery.world_of("zza:1") == "test_a" and ListenManager.get_letter("zza:1").is_empty(), "nothing knows the made-up things any more")
	print("future_stage_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


## What the game is made of: its stages, their levels, all they teach.
func _picture_of_the_game() -> Array:
	var n := 0
	for id in Book.ids():
		n += Curriculum.missions_of(id).size()
	check(Book.ids() == (["letters", "joined", "murakkab"] as Array[String]) and n == 78 and Book.LATER.is_empty(), "three stages, 78 levels, none more", [Book.ids(), n])
	check(not FileAccess.get_file_as_string("res://scripts/learning/stage_book.gd").contains("res://tests"), "no test stage is written into the game")
	return [Book.ids(), n, Report.items_of("letters").size(), Report.items_of("joined").size(), Report.items_of("murakkab").size(), Rewards.collection_ids().size(), VoiceLines.all_lines().size(), Journey.worlds()]


func _registration() -> void:
	check(Book.ids() == (["letters", "joined", "murakkab", "test_a", "test_b"] as Array[String]), "they stand behind the three, in their order", Book.ids())
	check(Curriculum.is_stage("test_a") and Curriculum.world("test_b")["name"] == "পরীক্ষার ধাপ খ" and Curriculum.chapter(920)["name"] == "পরীক্ষার অধ্যায়", "stage, name and chapter are found")
	check(Curriculum.missions_of("test_a").size() == 3 and Curriculum.missions_of("test_b").size() == 5, "each has its own number of levels")
	check(Curriculum.mission("zzb_l04").get("world") == "test_b" and Curriculum.mission_index("zzb_l04") == 3 and Curriculum.world_of_id("zzb_l04") == "test_b", "a level is found by its id")
	check(ListenManager.get_letter("zza:2")["letter"] == "A2" and ListenManager.get_letter("zzb:3")["parts"] == ["B1", "B2", "B3"] and ListenManager.item_kind("zzb:3") == "row" and ListenManager.get_letter("zza:77").is_empty(), "things of any kind, not only letters or murakkab")
	check(Mastery.world_of("zza:1") == "test_a" and Mastery.world_of("zzb:whole") == "test_b" and Mastery.world_of("02_ba") == "letters" and Mastery.world_of("mk_15_1_1") == "murakkab", "whose is this thing")


func _way() -> void:
	check(Journey.worlds().slice(0, 5) == Book.ids(), "the child's way goes on behind stage 3", Journey.worlds())
	check(Journey.world_unlocked("test_a") and not Journey.world_unlocked("test_b"), "stage 3 is done: the next is open, the one after it is not")
	check(Journey.current_world() == "test_a" and Journey.next_mission_id("test_a") == "zza_l01" and Journey.recommended()["id"] == "zza_l01", "Home's Play leads there")
	check(Journey.is_unlocked("zza_l01") and not Journey.is_unlocked("zza_l02") and not Journey.is_unlocked("zzb_l01"), "level by level")
	check(Journey.why_shut("test_b").contains("পরীক্ষার ধাপ ক"), "a shut stage says what comes first", Journey.why_shut("test_b"))
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(home)
	await get_tree().create_timer(0.6).timeout
	var hub := home.find_child("HomeHub", true, false)
	hub.call("_open_map", false, "test_b")
	check(hub.get_node("JourneyMap").get_script().resource_path == "res://tests/future/test_map.gd" and hub.get_node("JourneyMap").world_id == "test_b", "a stage has a map of its own")
	home.free()


func _levels() -> void:
	for id in ["test_a", "test_b"]:
		for entry in Curriculum.missions_of(id):
			for step: String in entry["steps"]:
				check(step in ["check", "celebrate"] or not MissionScreen.scene_of(step).is_empty() or MissionScreen.path_of(step) != MissionScreen.ACTIVITIES["firefly"] or step == "firefly", "%s: the step %s has a script" % [entry["id"], step])
			check(not str(Book.of(id).aims().get(entry["id"], "")).is_empty(), "%s says what it is for" % entry["id"])


## Both kinds of level in the real screen, to their stars. The hand takes what the game itself would point at (so this shows that a level can be played, not that somebody learns); in the first question it is wrong on purpose.
func _played() -> void:
	Engine.time_scale = 5.0
	for id: String in ["zza_l01", "zzb_l01"]:
		var screen := Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", Curriculum.mission(id).duplicate(true))
		screen.set("show_level", true)
		add_child(screen)
		var seen: Array[String] = []
		var missed := false
		var limit := Time.get_ticks_msec() + 40000
		while Time.get_ticks_msec() < limit and MissionSession.step != "celebrate" or seen.is_empty():
			await get_tree().create_timer(0.5).timeout
			if seen.is_empty() or seen[-1] != MissionSession.step:
				seen.append(MissionSession.step)
			var game: Variant = screen.get("_activity")
			if is_instance_valid(game) and (game as Node).is_inside_tree() and (game as Node).has_method("_choice_control") and not game.get("_round_locked") and not (game.get("_current") as Dictionary).is_empty():
				if float(game.get("_clock")) - maxf(float(game.get("_sound_at")), float(game.get("_round_started"))) < 2.0 or game.call("_waiting_for_sound"):
					continue                        # (a tap before one can have listened is not counted: the hand waits like a child)
				if MissionSession.step == "check" and not missed:      # (once wrong on purpose: then the level lets one look at it again)
					missed = true
					game.call("_answer", str((game.get("_current")["choices"] as Array).filter(func(one: Variant) -> bool: return str(one) != str(game.get("_current")["correct"]))[0]))
					continue
				var control: Control = game.call("_choice_control", str(game.get("_current")["correct"]))
				if control is BaseButton:
					(control as BaseButton).pressed.emit()
				elif control:
					game.call("_answer", str(game.get("_current")["correct"]))
			else:
				var go := screen.find_child("Go", true, false) as BaseButton
				if go and go.is_visible_in_tree():
					go.pressed.emit()
		check(seen.has("celebrate"), "%s is played to its stars" % id, seen)
		if missed:
			check(int((MissionSession.results.get("check", {}) as Dictionary).get("mistakes", 0)) >= 1, "%s: what was missed on purpose stands in its result" % id, [seen, MissionSession.results.get("check")])
			print("   after a miss: ", seen)
		await get_tree().create_timer(1.0).timeout
		check(Journey.is_passed(id), "%s is passed" % id, [Journey.stars(id), MissionSession.results])
		if id == "zzb_l01":
			var result: Dictionary = MissionSession.results.get("check", {})
			check(int(result.get("rounds", 0)) == 4, "two steps ask for the stars: their questions are added up", result)
			check(seen.has("zzb_told") and seen.has("zzb_watch") and seen.has("zzb_order"), "its own told part, its own games", seen)
		if OS.has_environment("FS_SHOTS"):
			get_viewport().get_texture().get_image().save_jpg(OS.get_environment("FS_SHOTS").path_join(id + ".jpg"), 0.9)
		screen.free()
		MissionSession.clear()
	Engine.time_scale = 1.0
	check(Journey.is_unlocked("zza_l02"), "the next level is open now")
	check(Rewards.has("c_zza_l01") and Rewards.name_of("c_zza_l01") == "পরীক্ষার পাথর", "its prize is in the bag")
	check(Skills.of_script(load("res://tests/future/test_order.gd")) == "sequence" and Skills.of_script(load("res://tests/future/test_watch.gd")) == Skills.PRACTICE, "a game says itself what it asks; one that asks nothing proves nothing")
	check(Mastery.by_kind("zzb:1", "sequence").x > 0, "an answer of the game of its own stands in the book under its kind", Mastery.all_records().get("zzb:1"))
	check(Mastery.attempts("zza:1") + Mastery.attempts("zza:2") + Mastery.attempts("zza:3") > 0, "so do the answers of the games that were there")


func _known() -> void:
	Mastery.record("zza:5", "audio", true, true, "", true, "t")
	check(Mastery.alone_and_helped("zza:5") == Vector2i(0, 1) and Mastery.standing("zza:5") != "steady", "with help is not alone")
	Mastery.record("zza:6", "shown", true)
	check(Mastery.standing("zza:6") == "introduced" and Mastery.attempts("zza:6") == 0, "seen is not known")
	Mastery.record("zza:4", "audio", false, false, "zza:5", true, "t")
	check(Mastery.top_confusion("zza:4") == "zza:5" and Mastery.confusable("zza:4")[0] == "zza:5", "what is taken for what is kept")
	for d in 5:
		Mastery.day_offset = d * 8
		Mastery.record("zza:4", ["audio", "visual"][d % 2], true, false, "", true, "game%d" % (d % 2))
	Mastery.day_offset = 40
	check(Mastery.standing("zza:4") in ["recognised", "steady"], "found alone on several days in two games: known", Mastery.standing("zza:4"))
	Mastery.day_offset = 400
	check(Mastery.due_letters(-999999, "test_a").has("zza:4") and Mastery.standing("zza:4") == "revise", "and after a long time it wants to be seen again")
	Mastery.day_offset = 0
	check(Mastery.due_letters(-999999, "letters").all(func(id: String) -> bool: return not id.begins_with("zz")), "it does not get among the letters")


func _help() -> void:
	SaveManager.clear_setting("learning_support")
	check(Support.level("test_b", "sequence") == Support.level("letters", "audio"), "a new kind of thing begins with the help of the child's age")
	for k in 6:
		Mastery.record("zzb:%d" % (1 + k % 5), "sequence", false, false, "", true, "t")
	check(Support.step("test_b", "sequence") == -1 and Support.step("letters", "audio") == 0, "it goes wrong: more help, only there")


func _adventure() -> void:
	for id in ["zza:1", "zza:2", "zza:3"]:
		Mastery.record(id, "audio", false, false, "", true, "t")
	check(Daily.can("test_a") and not Daily.can("test_b"), "a stage with games for it takes part, one without does not")
	var entry := Daily.build("test_a")
	check(entry["world"] == "test_a" and entry["steps"][0] in ["firefly", "fishing"] and (entry["set"][entry["steps"][0]]["just"] as Array).all(func(id: String) -> bool: return id.begins_with("zza:")), "a little adventure is made of its things", entry.get("steps"))
	var seen := {}
	for k in 60:
		Mastery.day_offset = k
		var one := Daily.build()
		seen[one["world"]] = int(seen.get(one["world"], 0)) + 1
		Daily.finish(one)
	Mastery.day_offset = 0
	check(seen.size() == 4 and seen.values().min() >= 5, "all stages take turns, the old ones too", seen)


func _grown_ups() -> void:
	check(Report.items_of("test_a").size() == 6 and Report.items_of("test_b").size() == 5 and Report.worlds().has("test_b"), "what each stage teaches is counted")
	check(Facts.today()["stage"] >= 4, "the page of today knows the stage", Facts.today()["stage"])
	check(not Book.of("test_b").facts().filter(func(line: Array) -> bool: return line[0] == "সাজানো").is_empty(), "its kind of question has a line")
	for width: Vector2i in [Vector2i(1600, 900)]:
		var corner: Control = load("res://scripts/ui/grown_up_corner.gd").new()
		corner.set("sum_done", true)
		add_child(corner)
		await get_tree().create_timer(0.4).timeout
		check(corner.find_child("Fact_2", true, false) != null and corner.find_child("Fact_3", true, false) == null, "the first page shows three stages, those around the child")
		var page: Control = load("res://scripts/ui/parents/path_page.gd").new()
		corner.add_child(page)
		await get_tree().create_timer(0.4).timeout
		var tabs := page.find_children("Tab_*", "Button", true, false)
		check(tabs.size() == 5 and tabs.all(func(one: Button) -> bool: return one.position.x >= 0.0 and one.position.x + one.size.x <= 1500.0), "a tab for every stage, all inside the page", tabs.size())
		for id in ["test_a", "test_b", "murakkab"]:
			page.call("show_stage", id)
			await get_tree().process_frame
			check(page.find_child("Steps", true, false) != null or page.find_child("Closed", true, false) != null, "%s has its page" % id)
		page.call("show_stage", "test_a")
		await get_tree().process_frame
		if OS.has_environment("FS_SHOTS"):
			await get_tree().create_timer(0.5).timeout
			get_viewport().get_texture().get_image().save_jpg(OS.get_environment("FS_SHOTS").path_join("path_page.jpg"), 0.9)
		var history: Control = load("res://scripts/ui/parents/history_page.gd").new()
		corner.add_child(history)
		await get_tree().process_frame
		corner.free()


func _clock() -> void:
	PlayTime.set_limit_minutes(10)
	SaveManager.clear_setting("play_today")
	var was := float(PlayLog.day(PlayLog.today())["all"])
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission("zzb_l02").duplicate(true))
	add_child(screen)
	check(not screen.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() == preload("res://scripts/learning/play_clock.gd")).is_empty(), "the clock runs in its levels")
	for k in 40:
		PlayLog.tick(0.25, true)
		await get_tree().process_frame      # (one frame counts once, however many clocks run)
	PlayLog.flush()
	check(is_equal_approx(snappedf(float(PlayLog.day(PlayLog.today())["all"]) - was, 1.0), 10.0) or float(PlayLog.day(PlayLog.today())["all"]) - was >= 10.0, "its minutes count like all others", float(PlayLog.day(PlayLog.today())["all"]) - was)
	screen.free()
	MissionSession.clear()
	PlayTime.set_limit_minutes(0)


func _save() -> void:
	Journey.keep_place("zzb_l02", "zzb_order", {})
	SaveManager.set_setting("zzb_book", {"x": 1})
	SaveManager.save_now()
	var stars := Journey.stars("zzb_l01")
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	check(Journey.stars("zzb_l01") == stars and stars > 0 and Journey.place("zzb_l02").get("step") == "zzb_order" and Mastery.attempts("zza:4") > 0, "closed and opened: stars, place and what is known are there")
	check(ProgressStore.keys().has("zzb_book"), "its own key stands in the lists of the wipe")
	# the same save in a game that does not know these stages
	var kept: Dictionary = (SaveManager.get_setting("learning_mastery") as Dictionary).duplicate(true)
	Book.use_for_test([])
	Mastery.forget()
	check(Journey.done_count("letters") == 22 and Journey.current_world() == "murakkab", "a game that does not know them goes on as ever", Journey.current_world())
	check(Mastery.due_letters(-999999, "*").all(func(id: String) -> bool: return not id.begins_with("zz")) and Mastery.weak_letters(50, "*").all(func(id: String) -> bool: return not id.begins_with("zz")) and Facts.waiting() >= 0, "asks nothing it does not know")
	Mastery.record("02_ba", "audio", true, false, "", true, "t")
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	check(((SaveManager.get_setting("learning_mastery") as Dictionary)["letters"] as Dictionary).has("zza:4") and (SaveManager.get_setting("learning_mastery") as Dictionary)["letters"]["zza:4"].size() == kept["letters"]["zza:4"].size() and SaveManager.get_setting("zzb_book") != null, "and throws nothing of theirs away")
	Book.use_for_test([load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new(), load("res://tests/future/stage_off.gd").new()])
	Mastery.forget()
	check(Journey.stars("zzb_l01") == stars and Mastery.attempts("zza:4") > 0, "when they are there again, so is all of it")


func _languages() -> void:
	Lang.use("en")
	check(Lang.t("পরীক্ষার ধাপ ক") == "Test stage A" and Lang.t("হরফের রাজ্য") == "The Kingdom of Letters" and Lang.t("পরীক্ষার সারি") == "test rows", "a stage may bring its words along; the others stay", Lang.t("পরীক্ষার ধাপ ক"))
	check(str(TranslationServer.translate("পরীক্ষার ধাপ ক")) == "Test stage A" and str(TranslationServer.translate("নতুন দেখেছে")) != "নতুন দেখেছে", "the engine knows them as well (labels translate themselves)", [TranslationServer.get_locale(), TranslationServer.translate("পরীক্ষার ধাপ ক"), TranslationServer.translate("নতুন দেখেছে"), Lang.t("নতুন দেখেছে")])
	Lang.use("bn")
	check(Lang.t("পরীক্ষার ধাপ ক") == "পরীক্ষার ধাপ ক", "Bangla is the text itself")


func _voices() -> void:
	VoiceLines._index = {}
	check(VoiceLines.text("zzb_hello") == "পরীক্ষার কথা।" and not VoiceLines.has_audio("zzb_hello") and VoiceLines.play("zzb_hello") == 0.0, "its lines are known; without a recording the words stand there")
	Lang.use("en")
	check(VoiceLines.play("zzb_hello") > 1.0, "in English they stand there as long as one reads them")
	VoiceLines.stop()
	Lang.use("bn")
	check(not ListenManager.play_letter_sound("zzb:1") and ListenManager.play_letter_sound("zza:1"), "a thing without a recording stays silent and nothing breaks")
	VoiceLines._index = {}


func _done() -> void:
	for entry in Curriculum.missions_of("test_a"):
		Journey.complete(entry, 3)
	check(Journey.world_done("test_a") and Journey.world_unlocked("test_b") and Journey.done_count("test_a") == 3, "all levels passed: the stage is done and the next opens")
	for entry in Curriculum.missions_of("test_b"):
		Journey.complete(entry, 3)
	check(Journey.world_done("test_b") and Journey.recommended()["id"] == "zzb_l05", "after the last stage its levels can be played again", Journey.recommended().get("id"))
	check(Journey.done_count("") == 78 + 8, "all levels are counted", Journey.done_count(""))
	check(Rewards.collection_ids().has("c_zza_l01"), "its prize stands among the others")
	check(Book.is_protected("zzb:whole") and not Book.is_protected("zzb:1") and Book.is_protected("mk_17_1_1"), "what must stay whole is known for all stages in one place")


func _whole() -> void:
	for one: Array in [["future/test_order.gd", false], ["future/test_wrong_skill.gd", true]]:
		var game := Control.new()
		game.set_script(load("res://tests/%s" % one[0]))
		game.set("pool_override", ["zzb:1", "zzb:2", "zzb:whole"] as Array[String])
		add_child(game)
		check((game.get("_pool") as Array).has("zzb:whole") == one[1], "%s: what is protected %s" % [one[0], "may be looked at" if one[1] else "never gets into a game that takes things apart"], game.get("_pool"))
		game.free()


func _memory() -> void:
	var paths: Array = Book.of("test_b").games().values() + Book.of("test_b").scenes().values()
	check(paths.size() == 4, "")
	var nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for k in 6:
		var screen := Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", Curriculum.mission("zzb_l0%d" % (1 + k % 5)).duplicate(true))
		add_child(screen)
		await get_tree().create_timer(0.3).timeout
		screen.free()
		MissionSession.clear()
		await get_tree().process_frame
	check(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) <= nodes + 2 and Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= orphans, "six levels opened and left: nothing of them stays", [Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nodes, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) - orphans])
	for path in ["res://scripts/learning/stages/scene.gd", "res://scripts/ui/mini_games/mini_game.gd"]:      # (Batch 08.5: one preload here made a ring of scripts, and 6.6 MB never came back)
		check(not FileAccess.get_file_as_string(path).contains("preload(\"res://scripts/learning/curriculum.gd\")") and not FileAccess.get_file_as_string(path).contains("preload(\"res://scripts/learning/stage_book.gd\")"), "%s does not hold the whole curriculum" % path.get_file())
	for path in Book.MADE:
		check(not FileAccess.get_file_as_string(path).contains("preload("), "%s loads nothing for being listed" % path.get_file())


func _switched_off() -> void:
	check(Book.of("test_off") != null and not Book.ids().has("test_off") and not Curriculum.is_stage("test_off") and not Journey.worlds().has("test_off") and not Journey.world_unlocked("test_off"), "a stage that is not ready is nowhere to be seen")
	check(Curriculum.mission("zzo_l01").is_empty() and ListenManager.get_letter("zzo:1").is_empty() and Daily.build("test_off").get("world", "") != "test_off", "nor are its levels and things")
