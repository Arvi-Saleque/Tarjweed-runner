extends Node
## The films of Batch 05, played in the real screens with a visible finger. CF=language|first_start|dashboard|together|time_up|more_time|one_two|two_three|resume|all_done|wipe
## Real minutes are not waited for: the time that is used up is written into the book, and the foot of the picture says so.
## godot --path . res://tests/care_film.tscn

const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
var _finger: Panel
var _foot: Label
var _home: Node


func _ready() -> void:
	seed(12)
	await get_tree().process_frame
	var layer := CanvasLayer.new()
	layer.layer = 130
	add_child(layer)
	_foot = Label.new()
	_foot.add_theme_font_override("font", preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf"))
	_foot.add_theme_font_size_override("font_size", 38)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.05, 0.12, 0.2, 0.86)
	back.set_content_margin_all(2)
	_foot.add_theme_stylebox_override("normal", back)
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(_foot)
	_finger = Panel.new()
	var round_ := StyleBoxFlat.new()
	round_.bg_color = Color(1, 1, 1, 0.55)
	round_.border_color = Color(0.1, 0.3, 0.6, 0.9)
	round_.set_border_width_all(5)
	round_.set_corner_radius_all(40)
	_finger.add_theme_stylebox_override("panel", round_)
	_finger.size = Vector2(64, 64)
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = Vector2(700, 460)
	layer.add_child(_finger)
	Past.fresh()
	SaveManager.clear_setting("play_today")
	PlayTime.set_limit_minutes(15)
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	HeroProfile.save_profile("bd_salwar", 0, "Aisha" if Lang.is_en() else "আয়েশা")
	await call("_" + OS.get_environment("CF"))
	print("care_film: 0 failed")
	get_tree().quit()


func _say(text: String) -> void:
	_foot.text = "Example: the record of a child in the middle of stage 3" if Lang.is_en() else text
	_foot.reset_size()
	_foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)
	_foot.modulate.a = 1.0
	if not OS.get_environment("CF") in ["time_up", "more_time"]:      # (quickened time is labelled all the while)
		create_tween().tween_property(_foot, "modulate:a", 0.0, 0.4).set_delay(4.5)


func _rest(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _find(name_: String) -> Control:
	for node in get_tree().root.find_children(name_, "Control", true, false):
		if (node as Control).is_visible_in_tree() and not node.is_queued_for_deletion():
			return node
	return null


func _tap(name_: String, after: float = 1.5) -> void:
	var node := _find(name_)
	if node == null:
		print("FAIL no ", name_)
		return
	var at := node.get_global_transform_with_canvas() * (node.size * 0.5)
	var move := create_tween()
	move.tween_property(_finger, "position", at - _finger.size * 0.5, 0.55).set_trans(Tween.TRANS_SINE)
	await move.finished
	_finger.modulate = Color(1.0, 0.8, 0.3)
	await _rest(0.12)
	if node is BaseButton:
		(node as BaseButton).button_down.emit()
		(node as BaseButton).pressed.emit()
	await _rest(0.15)
	_finger.modulate = Color.WHITE
	await _rest(after)


func _sum() -> void:
	var gate := get_tree().root.find_child("Gate", true, false)
	for digit in str(gate.get("_answer")):
		await _tap("Key_%s" % digit, 0.15)
	await _tap("Sure", 1.6)


func _go_home() -> void:
	MissionSession.clear()
	preload("res://scripts/learning/journey_map.gd").return_to = ""
	preload("res://scripts/learning/isles/isle_home.gd").shown = false
	preload("res://scripts/learning/town/town_home.gd").shown = false
	_home = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(_home)
	get_tree().current_scene = _home
	await _rest(3.0)


func _middle() -> void:
	Past.give([22, 24, 14], 0.78, [20, 12, 8, 5, 3, 1])
	for day in 13:
		if not day in [2, 7]:
			PlayLog.add("sec", 300 + (day * 97) % 420, Mastery.today() - 12 + day)
			PlayLog.add("all", 420 + (day * 131) % 500, Mastery.today() - 12 + day)
	var book: Dictionary = SaveManager.get_setting(PlayLog.KEY)
	book["since"] = Mastery.today() - 21
	for k in 4:
		Mastery.record("02_ba", "audio", false, false, "03_ta", true, "x")
	for id: String in ["05_jim", "06_hha", "07_kha", "08_dal", "10_ra"]:
		Mastery.record(id, "audio", true, false, "", true, "today")
	_used(float(PlayLog.day(PlayLog.today())["all"]))


func _used(seconds: float) -> void:
	PlayLog._seconds = 0.0
	SaveManager.set_setting("play_today", {"day": PlayLog.today(), "sec": seconds, "last": PlayLog.unix(), "extra": 0.0, "told": false})


func _dashboard() -> void:
	_middle()
	_say("অভিভাবক কর্নার: স্টেজ ৩-এর মাঝামাঝি একটি শিশুর নমুনা হিসাব")
	await _go_home()
	_home.find_child("HomeHub", true, false).call("_open_corner")
	await _rest(1.5)
	if get_tree().root.find_child("Gate", true, false):
		await _sum()
	await _rest(3.5)
	await _tap("Way_Path", 2.5)
	var path := _find("PathPage")
	for world: String in ["letters", "joined", "murakkab"]:
		path.call("show_stage", world)
		await _rest(3.0)
	path.call("close")
	await _rest(0.8)
	await _tap("Way_Care", 4.0)
	_find("CarePage").call("close")
	await _rest(0.8)
	await _tap("Way_History", 4.0)
	_find("HistoryPage").call("close")
	await _rest(1.2)


func _together() -> void:
	_middle()
	_say("সন্তানের সাথে অনুশীলন: অভিভাবকের মার্ক আলাদা থাকে, তারা বা গেমের হিসাব বদলায় না")
	await _go_home()
	_home.find_child("HomeHub", true, false).call("_open_corner")
	await _rest(1.5)
	if get_tree().root.find_child("Gate", true, false):
		await _sum()
	await _tap("Start", 2.5)
	var page := _find("TogetherPage")
	for k in 6:
		if page == null or bool(page.get("_finished")):
			break
		await _tap("Right" if k % 3 != 2 else ("More" if _find("More") else "Right"), 3.0)
	await _rest(3.0)


func _open_level(id: String, step: String) -> void:
	Journey.keep_place(id, step, {})
	_home.find_child("HomeHub", true, false).call("_open_mission", Curriculum.mission(id))
	await _rest(4.0)


func _time_up() -> void:
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3.slice(0, 9)]:
		for entry: Dictionary in stage:
			Journey.complete(entry, 3)
	_say("সময় দ্রুত করে দেখানো: ১৫ মিনিটের মধ্যে ১৩ মিনিট খেলা হয়ে গেছে")
	_used(778)
	await _go_home()
	await _open_level("s3_l10", "mk_open")
	await _rest(5.0)
	_say("সময় দ্রুত করে দেখানো: ১৫ মিনিট পার হলো, খেলা মাঝপথে থামে না")
	_used(905)
	await _rest(5.0)
	_say("এই ছোট কাজটা শেষ হলে তবেই বিদায়")
	var hub := _home.find_child("HomeHub", true, false)
	hub.get_node("Mission").get("_activity").emit_signal("finished", {"stars": 3, "mistakes": 0, "rounds": 3})
	await _rest(7.0)
	await _tap("Ok", 3.5)
	_say("কাল লেভেল ৩.১০ ঠিক এই জায়গা থেকে শুরু হবে")
	await _rest(3.0)


func _more_time() -> void:
	for entry: Dictionary in Curriculum.STAGE1:
		Journey.complete(entry, 3)
	_say("সময় শেষ (দ্রুত করে দেখানো): বড়রা চাইলে শুধু আজকের জন্য সময় বাড়াতে পারেন")
	_used(905)
	await _go_home()
	await _rest(3.0)
	await _tap("More", 1.0)
	await _sum()
	await _tap("Pick_10", 1.2)
	await _tap("Done", 2.5)
	_say("আজ আরও ১০ মিনিট, কাল আবার আগের মতো ১৫")
	await _tap("Play", 5.0)


func _stage_over(level: String, says: String) -> void:
	_say(says)
	await _go_home()
	await _tap("Play", 6.0)
	await _rest(4.0)


func _one_two() -> void:
	PlayTime.set_limit_minutes(0)
	for entry: Dictionary in Curriculum.STAGE1:
		Journey.complete(entry, 3)
	_say("স্টেজ ১ শেষ: হরফের রাজ্য থেকে নতুন অভিযানে")
	await _go_home()
	_home.find_child("HomeHub", true, false).call("_go_on", Curriculum.mission("s1_l22"))
	await _rest(7.0)
	_say("পরের দিন: হোমের “খেলি” সোজা স্টেজ ২-এর প্রথম লেভেলে নিয়ে যায়")
	_home.queue_free()
	await _rest(0.3)
	await _go_home()
	await _tap("Play", 9.0)


func _two_three() -> void:
	PlayTime.set_limit_minutes(0)
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2]:
		for entry: Dictionary in stage:
			Journey.complete(entry, 3)
	_say("স্টেজ ২-এর শেষ লেভেলের পর: নৌকা চলে হারানো দ্বীপপুঞ্জে, লেভেল ৩.১")
	await _go_home()
	_home.find_child("HomeHub", true, false).call("_go_on", Curriculum.mission("s2_l24"))
	await _rest(16.0)


func _resume() -> void:
	PlayTime.set_limit_minutes(0)
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3.slice(0, 9)]:
		for entry: Dictionary in stage:
			Journey.complete(entry, 3)
	_say("লেভেল ৩.১০-এর মাঝখানে গেম বন্ধ হয়ে গেল")
	await _go_home()
	await _open_level("s3_l10", "mk_whirl")
	await _rest(4.0)
	SaveManager.save_now()
	_home.queue_free()
	MissionSession.clear()
	await _rest(0.5)
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	_say("গেম আবার খোলা হলো: সেভ ফাইল থেকে পড়া")
	await _go_home()
	await _tap("Play", 3.5)
	_say("“চলো” চাপলে একই খেলা থেকেই আবার শুরু")
	await _tap("Go", 7.0)


func _all_done() -> void:
	PlayTime.set_limit_minutes(0)
	HeroProfile.save_profile("panjabi", 0, "ইউসুফ")
	Past.give([22, 24, 32], 0.92, [30, 16, 8, 4, 1])
	_say("তিন স্টেজ শেষ: “খেলি” যায় জীবন্ত দ্বীপপুঞ্জে, যেকোনো লেভেল আবার খেলা যায়")
	await _go_home()
	await _tap("Play", 8.0)
	_say("প্রতিদিনের ছোট্ট অভিযানে ঝালাই চলতেই থাকে")
	if _find("Daily"):
		await _tap("Daily", 11.0)
	else:
		print("FAIL no Daily")


func _wipe() -> void:
	Past.give([22, 6, 0], 0.8, [5, 2])
	_say("পরীক্ষার নকল প্রোফাইল: অগ্রগতি মোছার আগে অঙ্ক, বাছাই, আর শেষ প্রশ্ন")
	await _go_home()
	_home.find_child("HomeHub", true, false).call("_open_corner")
	await _rest(1.5)
	if get_tree().root.find_child("Gate", true, false):
		await _sum()
	await _tap("ToolsButton", 1.5)
	await _tap("Tile_more", 1.5)
	await _tap("Wipe", 1.2)
	await _sum()
	await _rest(2.0)
	await _tap("Everything", 2.5)
	await _tap("Yes", 5.0)
	_say("সব নতুন: তারা ০, নাম আর সেটিংস আছে। ভুল হলে “অগ্রগতি ফেরান” আছে")
	await _rest(5.0)


## Bangla - English - Bangla, by the way a player takes; the stars and the hero stay.
func _language() -> void:
	Lang.choose("bn")
	_middle()
	await _go_home()
	await _tap("Settings", 1.6)
	await _tap("Language", 1.6)
	await _tap("Lang_en", 3.4)
	await _tap("Place_road", 4.0)
	await _tap("Back", 2.0)
	await _tap("Settings", 2.0)
	await _tap("Language", 1.4)
	await _tap("Lang_bn", 3.4)


## The first start: which language, then the hero.
func _first_start() -> void:
	SaveManager.get("_data")["settings"].erase("language")
	SaveManager.set_setting("hero_profile", {})
	Lang.start()
	await _go_home()
	await _tap("Lang_en", 3.0)
	await _tap("Girl", 1.5)
	await _rest(3.0)
