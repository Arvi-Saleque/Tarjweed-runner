extends Node
## Pictures of the corner for grown-ups (Batch 05) for three children: one in the middle of stage 3, one that has done nothing, one that has done everything. OUT=<folder> PS_WHO=middle|none|all|early
## godot --path . res://tests/parents_shots.tscn

const Past = preload("res://tests/learn_past.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const Corner = preload("res://scripts/ui/grown_up_corner.gd")
const Report = preload("res://scripts/learning/learning_report.gd")


func _ready() -> void:
	var who := OS.get_environment("PS_WHO") if OS.has_environment("PS_WHO") else "middle"
	seed(12)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar" if who != "all" else "panjabi", 0, "আয়েশা" if who != "all" else "ইউসুফ")
	PlayTime.set_limit_minutes(15)
	match who:
		"early":
			Past.give([4, 0, 0], 0.8, [1, 0])
		"middle", "all":
			Past.give([22, 24, 14] if who == "middle" else [22, 24, 32], 0.78 if who == "middle" else 0.92, [20, 12, 8, 5, 3, 1] if who == "middle" else [30, 16, 8, 4, 1])
			for day in 13:
				var on := Mastery.today() - 12 + day
				if day in [2, 7]:
					continue
				PlayLog.add("sec", 300 + (day * 97) % 420, on)
				PlayLog.add("all", 420 + (day * 131) % 500, on)
			(SaveManager.get_setting(PlayLog.KEY) as Dictionary)["since"] = Mastery.today() - 21
			for k in 4:                          # (two letters that are taken for each other)
				Mastery.record("02_ba", "audio", false, false, "03_ta", true, "x")
			for id in Murakkab.all().slice(40, 70):
				if Mastery.attempts(id) > 0:
					Positions.note(id, Murakkab.letters(id).size() / 2, randf() < 0.35, true, false)
			for id in Report.items_of("letters").slice(3, 11):
				Mastery.record(id, "audio", randf() < 0.8, false, "", true, "today")
				Mastery.record(id, "audio", true, true, "", true, "today")
			SaveManager.set_setting("play_today", {"day": PlayLog.today(), "sec": 742, "last": PlayLog.unix(), "extra": 0, "told": true})
	if OS.has_environment("PS_STAGES"):        # (two made-up stages behind the three: does the page hold more of them?)
		preload("res://scripts/learning/stage_book.gd").use_for_test([load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new()])
	var corner := Corner.new()
	corner.sum_done = true
	add_child(corner)
	await _shot(who + "_1_overview", 2.5)
	if who == "none" or who == "early":
		for page: Array in [["_open_path", "2_path"], ["_open_care", "3_care"], ["_open_history", "4_week"]]:
			await _page(corner, page[0], who + "_" + page[1])
		get_tree().quit()
		return
	corner.call("_open_path")
	await get_tree().create_timer(0.8).timeout
	var path := corner.find_child("PathPage", true, false)
	for world: String in preload("res://scripts/learning/stage_book.gd").ids():
		path.call("show_stage", world)
		await _shot(who + "_2_path_" + world, 0.8)
	path.call("close")
	await get_tree().create_timer(0.6).timeout
	await _page(corner, "_open_care", who + "_3_care")
	await _page(corner, "_open_history", who + "_4_week")
	(corner.find_child("Start", true, false) as Button).pressed.emit()
	await _shot(who + "_5_together", 1.8)
	var together := corner.find_child("TogetherPage", true, false)
	if together:
		for k in 8:
			var right := together.find_child("Right", true, false) as Button
			if right == null or not right.is_visible_in_tree():
				break
			together.call("_mark", ["ok", "ok", "more", "ok", "later", "ok"][k % 6])
			await get_tree().create_timer(2.7).timeout
			if k in [1, 3]:
				await _shot(who + "_5_together_%d" % k, 0.1)
		await _shot(who + "_5_together_end", 1.0)
		together.call("_close")
		await get_tree().create_timer(0.8).timeout
	corner.call("_open_time")
	await _shot(who + "_6_time", 1.0)
	corner.find_child("Choice", true, false).call("close")
	await get_tree().create_timer(0.6).timeout
	var wipe: Control = load("res://scripts/ui/parents/wipe_popup.gd").new()
	corner.call("over", wipe)
	await _shot(who + "_7_wipe", 1.0)
	wipe.queue_free()
	corner.call("_ask_sure", false)
	await _shot(who + "_7_wipe_sure", 1.0)
	corner.find_child("ConfirmPopup", true, false).call("close")
	await get_tree().create_timer(0.5).timeout
	corner.queue_free()
	# the word before the end, and the goodbye
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(home)
	await get_tree().create_timer(3.0).timeout
	add_child(load("res://scripts/ui/time_note.gd").new())
	await _shot(who + "_8_word", 1.6)
	SaveManager.set_setting("play_today", {"day": PlayLog.today(), "sec": 905, "last": PlayLog.unix(), "extra": 0, "told": true})
	await _shot(who + "_9_goodbye", 3.5)
	var hub := home.find_child("HomeHub", true, false)
	var bye := hub.get_node_or_null("Goodbye")
	if bye:
		(bye.find_child("More", true, false) as Button).pressed.emit()
		await get_tree().create_timer(0.8).timeout
		bye.get_node("Gate").emit_signal("passed")
		bye.get_node("Gate").queue_free()
		await _shot(who + "_9_more_time", 1.0)
	else:
		print("FAIL no goodbye on Home")
	get_tree().quit()


func _page(corner: Control, open: String, file: String) -> void:
	corner.call(open)
	await _shot(file, 1.2)
	for one in corner.get_children():
		if one.name in ["PathPage", "CarePage", "HistoryPage"]:
			one.call("close")
	await get_tree().create_timer(0.6).timeout


func _shot(file: String, after: float) -> void:
	after += float(OS.get_environment("PS_HOLD"))      # (PS_HOLD=2: so many seconds longer on every page, for a film)
	await get_tree().create_timer(after).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join(file + ".jpg"), 0.9)
