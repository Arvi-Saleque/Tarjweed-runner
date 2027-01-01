extends Node
## Batch 04, the real thing: a child with a past opens "আজকের ছোট্ট অভিযান" in the real screen and plays it to the end with real taps. What was written down, what was left alone, and (DP_QUIT=1) whether it goes on
## after the game was closed in the middle.
## godot --headless --path . res://tests/daily_play.tscn -- --stage2 --stage3
##   DP_WORLD=letters|joined|murakkab  DP_AGE=5-6|7-8|9-10  DP_SEED=1  DP_LEVELS=22,24,32  DP_MISS=<chance of a wrong first answer>  DP_TIMES=3 (one after the other)  DP_QUIT=1
##   DP_DAY=1 (every one so many days after the one before)  DP_LEAVE=1 (goes away from the first one and on in the story)  DP_SAY=<what the film is about>
##   DP_SPEED=8  DP_PICS=<folder>  DP_HOME=1 (from Home, by its button)  DP_CAPTION=1  DP_AGO=6,3  DP_STEP=-1|1 (Support before)

const Past = preload("res://tests/learn_past.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Support = preload("res://scripts/learning/support.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Bot = preload("res://tests/stage1_bot.gd")

var world := "murakkab"
var screen: Control
var hand: Node
var entry := {}
var _t := 0.0
var _wait := 1.0
var _pic := 0.0
var _failed := 0
var _times := 1
var _quit := false
var _before := {}
var _stars := 0
var _choices := {}
var _missed := {}
var _done_at := -1.0
var _began := 0.0
var _seen: Array[String] = []
var _prizes := 0
var _turn := 0
var _judging := false
var _words: Label


## In a film a line at the foot says what is going on.
func _caption(text: String) -> void:
	if not OS.has_environment("DP_CAPTION"):
		return
	if _words == null:
		var layer := CanvasLayer.new()
		layer.layer = 130
		add_child(layer)
		_words = Label.new()
		_words.add_theme_font_override("font", preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf"))
		_words.add_theme_font_size_override("font_size", 40)
		_words.add_theme_color_override("font_color", Color.WHITE)
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.05, 0.12, 0.2, 0.86)
		back.set_content_margin_all(5)
		_words.add_theme_stylebox_override("normal", back)
		_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		layer.add_child(_words)
	_words.text = text
	_words.visible = not text.is_empty()
	_words.size = Vector2.ZERO
	_words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)


func _bn(n: int) -> String:
	return preload("res://scripts/ui/kid_ui.gd").bn(n)


## Why these ones came, for the film.
func _tell_why() -> void:
	const WHY := {1: "গতবার ভুল হয়েছিল", 2: "কদিন ধরে কঠিন লাগছে", 3: "আবার দেখার দিন এসেছে", 4: "আরেকটার সাথে গুলিয়ে যায়", 5: "মাঝের বা শেষের হরফ, নিজে পারেনি এখনো", 6: "এখনো সাহায্যে পেরেছে", 7: "পাকা, অনেক দিন পরে দেখা", 8: "এমনি অনুশীলন"}
	var seen := {}
	for one: Dictionary in entry["asked"]:
		seen[WHY[int(one["why"])]] = int(seen.get(WHY[int(one["why"])], 0)) + 1
	_caption("%sআজ %sটা প্রশ্ন। কেন এগুলো? %s" % [env("DP_SAY", "") + (" | " if OS.has_environment("DP_SAY") else ""), _bn(entry["asked"].size()), ", ".join(seen.keys().map(func(k: String) -> String: return "%s (%s)" % [k, _bn(seen[k])]))])


func env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func check(ok: bool, what: String) -> void:
	_failed += int(not ok)
	print(("PASS " if ok else "FAIL ") + what)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = env("DP_WORLD", "murakkab")
	seed(int(env("DP_SEED", "1")))
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	var levels := Array(env("DP_LEVELS", "22,24,32").split(",")).map(func(n: String) -> int: return int(n))
	Past.give(levels, float(env("DP_RIGHT", "0.8")), Array(env("DP_AGO", "6,3").split(",")).map(func(n: String) -> int: return int(n)))
	AgePreset.set_age(env("DP_AGE", "7-8"))
	SaveManager.clear_setting("learning_support")
	if OS.has_environment("DP_STEP"):
		var all := {}
		for kind: String in ["audio", "visual", "context", "place", "sequence", "joining", "error"]:
			all["%s:%s" % [world, kind]] = {"s": int(env("DP_STEP", "0")), "d": Mastery.today(), "r": "", "i": [], "up": -1}
		SaveManager.set_setting("learning_support", all)
	_times = int(env("DP_TIMES", "1"))
	if OS.has_environment("DP_CAPTION"):
		OS.set_environment("S1_SLOW", "1")
	_quit = OS.has_environment("DP_QUIT")
	Engine.time_scale = float(env("DP_SPEED", "8"))
	Journey.keep_place("s1_l05", "three_ghats", {"kept": true})
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	if OS.has_environment("DP_HOME"):
		_from_home.call_deferred()
	else:
		_open.call_deferred()


func _remember() -> void:
	_judging = false
	_before = Mastery.all_records().duplicate(true)
	_stars = Journey.total_stars()
	_prizes = JSON.stringify(SaveManager.get_setting("learning_rewards", {})).length()
	_t = 0.0
	_began = _t
	_done_at = -1.0
	_choices.clear()
	_missed.clear()
	_seen.clear()


func _open() -> void:
	Mastery.day_offset = _turn * int(env("DP_DAY", "0"))
	_turn += 1
	entry = Daily.open(world)
	_tell_why()
	check(not entry.is_empty(), "%s: there is a little adventure" % world)
	print("DAILY|%s|%s|%s|%s" % [world, env("DP_AGE", "7-8"), ", ".join(entry["steps"]), JSON.stringify(entry["asked"])])
	_remember()
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry)
	screen.set("show_level", true)
	get_tree().root.add_child(screen)


func _from_home() -> void:
	preload("res://scripts/learning/isles/isle_home.gd").shown = true      # (Home itself, not the preview of a stage)
	preload("res://scripts/learning/town/town_home.gd").shown = true
	get_tree().root.add_child(load("res://scenes/main_menu.tscn").instantiate())
	await get_tree().create_timer(4.0).timeout
	var hub := get_tree().root.find_child("HomeHub", true, false)
	var button := hub.find_child("Daily", true, false) as Button
	check(button != null, "Home has the button")
	hand.call("_tap_control", button)
	await get_tree().create_timer(1.0).timeout
	screen = hub.get_node_or_null("Mission")
	check(screen != null, "a tap opens it")
	entry = screen.get("mission")
	world = entry["world"]
	_tell_why()
	_remember()
	if OS.has_environment("DP_LEAVE"):
		await get_tree().create_timer(7.0).timeout
		_caption("শিশু এখন খেলতে চায় না: পেছনের তীর। কোনো প্রশ্ন, কোনো ক্ষতি নেই")
		await get_tree().create_timer(2.5).timeout
		hand.call("_tap_control", (screen.get("_activity") as Control).find_child("Back", true, false))
		screen = null
		await get_tree().create_timer(3.0).timeout
		check(hub.get_node_or_null("Mission") == null and Journey.place("s1_l05").get("step", "") == "three_ghats", "left at once, nothing lost")
		_caption("আবার Home-এ। \"খেলি\" চাপলে গল্প যেখানে ছিল সেখান থেকেই চলে")
		await get_tree().create_timer(2.5).timeout
		hand.call("_tap_control", hub.find_child("Play", true, false))
		await get_tree().create_timer(9.0).timeout
		check(hub.get_node_or_null("Mission") != null or hub.get_node_or_null("JourneyMap") != null, "and the story goes on")
		_end()


func _process(delta: float) -> void:
	_t += delta
	_wait -= delta
	_pic += delta
	if OS.has_environment("DP_PICS") and _pic > float(env("DP_EVERY", "2.0")):
		_pic = 0.0
		_picture("%s_%s_%04d" % [world, env("DP_AGE", "7-8"), int(_t * 10.0)])
	if not is_instance_valid(screen) or not screen.is_inside_tree() or _wait > 0.0:
		return
	_wait = 0.45 if Engine.time_scale > 1.0 else 1.5
	if _t > 300.0:
		check(false, "%s goes on (stands still at %s)" % [world, MissionSession.step])
		_end()
		return
	if _seen.is_empty() or _seen[-1] != MissionSession.step:
		_seen.append(MissionSession.step)
	if MissionSession.step == "celebrate":
		if _done_at < 0.0:
			_done_at = _t
		elif _t - _done_at > (6.0 if Engine.time_scale == 1.0 else 2.0) and not _judging:
			_judging = true
			_judge()
		return
	var game: Variant = screen.get("_activity")
	if not is_instance_valid(game) or not (game as Node).is_inside_tree() or (game as Node).is_queued_for_deletion():
		return
	if (game as Node).get("_round") == null:
		return
	var round_ := int((game as Node).get("_round"))
	if round_ > 0:
		var lie: Variant = game.get("_answers") if game.get("_answers") is Array else (game.get("_tiles") if game.get("_tiles") is Array else game.get("_marks"))
		if lie is Array and not (lie as Array).is_empty():
			_choices["%s %d" % [MissionSession.step, round_]] = (lie as Array).size()
	if _quit and int(game.call("rounds_played")) >= 1:
		_close_and_come_back(game)
		return
	if _err(game, round_):
		return
	hand.call("play", MissionSession.step, game)


## A wrong first answer now and then (DP_MISS).
func _err(game: Control, round_: int) -> bool:
	var chance := float(env("DP_MISS", "0"))
	var key := "%s %d" % [MissionSession.step, round_]
	if chance <= 0.0 or _missed.has(key) or round_ < 1 or game.get("_busy") == true or game.get("_round_locked") == true:
		return false
	var right := game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))) as Control
	var lie: Variant = game.get("_answers") if game.get("_answers") is Array else game.get("_tiles")
	if right == null or not lie is Array:
		return false
	if float(game.get("_clock")) - float(game.get("_round_started")) < 1.0:
		return true                            # (it looks first)
	_missed[key] = true
	if randf() > chance:
		_caption("")
		return false
	_caption("এবার ভুল উত্তর")
	for one: Control in lie:
		if is_instance_valid(one) and one != right and one.is_visible_in_tree():
			hand.call("_tap_control", one)
			_wait = 1.4 if Engine.time_scale > 1.0 else 3.0
			return true
	return false


## The battery is empty: nothing says goodbye. What is saved is read again, and the adventure goes on.
func _close_and_come_back(game: Control) -> void:
	_quit = false
	var done := int(game.call("rounds_played"))
	var step := MissionSession.step
	var asked: Array = entry["asked"]
	_wait = 99.0
	SaveManager.save_now()
	_caption("%sটা উত্তরের পর অ্যাপ বন্ধ হয়ে গেল (ফোনের চার্জ শেষ)" % _bn(done))
	if OS.has_environment("DP_CAPTION"):
		await get_tree().create_timer(3.0).timeout
	screen.queue_free()
	MissionSession.clear()
	Mastery.forget()
	await get_tree().process_frame
	var again := Daily.open(world)
	check(again["asked"] == asked, "%s: after a restart it is the same adventure" % world)
	var told: Dictionary = again["set"].get(again["steps"][0], {})
	check(again["steps"][0] != step or (told.get("just", told.get("items", [])) as Array).size() + done == (entry["set"][step].get("just", entry["set"][step].get("items", [])) as Array).size(), "%s: it goes on behind the %d answers given" % [world, done])
	entry = again
	if OS.has_environment("DP_CAPTION"):
		await get_tree().create_timer(2.0).timeout
	_caption("আবার খোলা হলো: একই অভিযান, আগের উত্তরগুলো আর জিজ্ঞেস করে না")
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry)
	get_tree().root.add_child(screen)
	_wait = 1.0


func _judge() -> void:
	var now := Mastery.all_records()
	var changed: Array = []
	for id: String in now:
		var was: Dictionary = (_before.get(id, {}) as Dictionary).duplicate()      # ("in": it was only seen inside a murakkab today; that is no answer, Mastery.found_inside)
		was.erase("in")
		var is_: Dictionary = (now[id] as Dictionary).duplicate()
		is_.erase("in")
		if is_ != was:
			changed.append(id)
	var asked: Array = entry["asked"].map(func(one: Dictionary) -> String: return one["id"])
	for id: String in asked:
		check(changed.has(id), "%s: %s was asked and is written down" % [world, id])
	for id: String in changed:
		check(asked.has(id), "%s: %s changed though it was not asked" % [world, id])
	check(Journey.total_stars() == _stars and Journey.place("s1_l05").get("step", "") == "three_ghats", "no star, and the level that was left is still there")
	check(JSON.stringify(SaveManager.get_setting("learning_rewards", {})).length() == _prizes, "no prize")
	check(Daily.done_today() and Daily.sign_for("") == "calm", "done for today")
	check(screen.find_child("Story", true, false) != null and screen.find_child("Done", true, false) != null, "a way on in the story, and a way out")
	if OS.has_environment("DP_CAPTION"):
		var level := Support.level(world, "place" if world == "murakkab" else ("audio" if world == "letters" else "context"))
		_caption("শেষ। তারা বা পুরস্কার নেই। সাহায্যের ধাপ এখন: %s" % ["সবচেয়ে বেশি সাহায্য", "বেশি সাহায্য", "সাধারণ", "কম সাহায্য", "সবচেয়ে কম সাহায্য"][level])
		await get_tree().create_timer(4.0).timeout
	print("HELP|", JSON.stringify(SaveManager.get_setting("learning_support", {})))
	print("PLAYED|%s|%s|%d things|%.0f s of play|answers %s" % [world, env("DP_AGE", "7-8"), asked.size(), _done_at, JSON.stringify(_choices)])
	_times -= 1
	screen.queue_free()
	screen = null
	MissionSession.clear()
	if _times > 0:
		_open.call_deferred()
	else:
		_end()


func _end() -> void:
	print("daily_play: %d failed" % _failed)
	get_tree().quit(mini(_failed, 1))


func _picture(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(env("DP_PICS", "").path_join(file + ".jpg"), 0.86)
