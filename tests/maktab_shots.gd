extends Node
## Test only: a picture of every screen that plays in the maktab, and of the pond.
##   SHOT_DIR=<folder>  SHOT_TAG=before|after  SHOT_LEVEL=low|medium|high
##   SHOT_ONLY=intro,teacher,...  SHOT_WAIT=<seconds before the picture>
##   SHOT_CLOSE=hero|imam|left|right|window|room  looks at that from near by, without cards and buttons
##   SHOT_CLOSE=tour  goes from one of these to the next
##   SHOT_PLAY=1  plays the game: taps the right answer every few seconds
##   SHOT_PLAY=wrong  the same, with one wrong answer at the start of every round
##   SHOT_WAY_IN=1  with the camera's way in
## With --write-movie and one screen it is a film of that screen.

const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const LETTERS: Array[String] = ["02_ba", "03_ta", "24_mim", "23_lam", "05_jim"]
const MARKED: Array[String] = ["02_ba^fatha", "02_ba^kasra", "02_ba^damma", "03_ta^fatha"]
## screen -> mission (an intro) or pool (a game)
const JOINED: Array[String] = ["02_ba@initial", "24_mim@initial", "23_lam@initial", "03_ta@initial"]
const OPENINGS: Array[String] = ["mq_01", "mq_03", "mq_08", "mq_11"]
const TWICE: Array[String] = ["02_ba^fatha", "02_ba^fathatan", "03_ta^fatha", "03_ta^fathatan"]
const SCREENS := {"intro": 0, "intro_many": 3, "intro_joined": "w2_m01", "intro_marks": "w4_m01",
	"dots": LETTERS, "puzzle": LETTERS, "teacher": LETTERS, "wrongjoin": LETTERS, "wrongmark": MARKED, "selfread": MARKED,
	"fishing": LETTERS, "treasure": LETTERS, "train": LETTERS, "balloon": LETTERS, "shop": LETTERS, "fishing_joined": JOINED,
	"nest": LETTERS, "fruit": LETTERS, "rainbow": LETTERS, "hideseek": LETTERS, "cloud": LETTERS, "detective": LETTERS, "home": LETTERS,
	"firefly": LETTERS, "boat-race": LETTERS, "butterfly": LETTERS, "trace": LETTERS, "memory": LETTERS, "family": JOINED,
	"join": JOINED, "morph": JOINED, "jtrain": JOINED, "missing": JOINED, "separate": JOINED, "bridge": JOINED,
	"door": OPENINGS, "path": OPENINGS, "stars": OPENINGS, "mqtrain": OPENINGS, "mqseparate": OPENINGS,
	"factory": MARKED, "compare": MARKED, "road": MARKED, "missingh": MARKED, "pair": TWICE, "check": LETTERS}


func _arg(name: String, fallback: String) -> String:
	var value := OS.get_environment(name)
	return fallback if value.is_empty() else value


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_run.call_deferred()


func _run() -> void:
	seed(20261224)
	GraphicsSettings.set_level(_arg("SHOT_LEVEL", "medium"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile(_arg("SHOT_OUTFIT", "bd_salwar"), 1, "আয়েশা")
	preload("res://scripts/learning/tutorial.gd").mark("mission")
	MaktabStage.ways_in = not _arg("SHOT_WAY_IN", "").is_empty()
	var only := _arg("SHOT_ONLY", "")
	var dir := _arg("SHOT_DIR", "user://shots")
	DirAccess.make_dir_recursive_absolute(dir)
	for name: String in SCREENS:
		if not only.is_empty() and not (name in only.split(",")):
			continue
		var page := open(name)
		_come_near(page)
		if not _arg("SHOT_PLAY", "").is_empty():
			_play(page)
		await get_tree().create_timer(float(_arg("SHOT_WAIT", "5"))).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s.png" % [dir, _arg("SHOT_TAG", "now"), name + _arg("SHOT_CLOSE", ""), _arg("SHOT_LEVEL", "medium")])
		if is_instance_valid(page):   # a finished game has gone by itself
			page.queue_free()
		MissionSession.clear()
		await get_tree().process_frame
	print("maktab_shots: done")
	get_tree().quit()


const NEAR := {"hero": [Vector3(4.6, 1.75, 3.2), Vector3(6.25, 0.85, 0.3), 40.0], "imam": [Vector3(3.9, 2.0, -0.6), Vector3(5.4, 1.2, -4.4), 38.0],
	"left": [Vector3(-3.2, 2.0, -0.6), Vector3(-6.6, 0.9, -3.5), 42.0], "right": [Vector3(4.3, 2.1, 1.0), Vector3(6.4, 0.9, -2.6), 44.0],
	"window": [Vector3(-2.6, 3.2, -1.2), Vector3(-6.0, 3.6, -7.0), 48.0], "room": [Vector3(0.0, 4.6, 9.4), Vector3(0.0, 3.0, -3.0), 54.0]}


func _come_near(page: Control) -> void:
	var near := _arg("SHOT_CLOSE", "")
	if near.is_empty():
		return
	for found in page.find_children("*", "SubViewportContainer", true, false):
		found.get_parent().remove_child(found)
		get_tree().root.add_child(found)
		if near == "tour":
			_go_round(found)
		else:
			found.call("look", NEAR[near][0], NEAR[near][1], NEAR[near][2])
		found.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.hide()


func _go_round(stage: Control) -> void:
	var stops: Array = ["hero", "imam", "right", "window", "left", "room"]
	stage.call("look", NEAR["hero"][0] + Vector3(-0.8, 0.2, 0.5), NEAR["hero"][1], 40.0)
	var last: Array = [NEAR["hero"][0] + Vector3(-0.8, 0.2, 0.5), NEAR["hero"][1], 40.0]
	for stop: String in stops:
		var from := last
		var to: Array = NEAR[stop]
		var glide := create_tween()
		glide.tween_method(func(k: float) -> void: stage.call("look", (from[0] as Vector3).lerp(to[0], k), (from[1] as Vector3).lerp(to[1], k), lerpf(from[2], to[2], k)), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE)
		last = to
		await get_tree().create_timer(4.4).timeout


func _play(page: Control) -> void:
	while is_instance_valid(page):
		await get_tree().create_timer(3.2).timeout
		if not is_instance_valid(page) or not page.has_method("_choice_control"):
			return
		var task: Variant = page.get("gesture")
		if task is Control and bool(task.get("active")) and str(task.get("kind")) == "rub":
			await _rub(task)
			continue
		if task is Control and bool(task.get("active")) and str(task.get("kind")) == "trace":
			task.call("tap_finish")   # the line draws itself
			continue
		var correct := str((page.get("_current") as Dictionary).get("correct", ""))
		var pick := correct
		if _arg("SHOT_PLAY", "") == "wrong" and int(page.get("_round_misses")) == 0:
			for id in (page.get("_current") as Dictionary).get("choices", []):
				if str(id) != correct:
					pick = str(id)
		var target: Control = page.call("_choice_control", pick)
		if target == null or not target.is_visible_in_tree():
			continue
		var at := target.size * 0.5
		var hand: Variant = page.get("gesture")
		if hand is Control and str(hand.get("kind")) == "drag" and bool(hand.get("active")):
			target = hand   # the hands-on part: a tap on the handle does it
			at = hand.get("handle_pos")
		elif bool(page.get("_round_locked")):
			continue
		for down in [true, false]:
			var tap := InputEventMouseButton.new()
			tap.button_index = MOUSE_BUTTON_LEFT
			tap.pressed = down
			tap.position = get_viewport().get_screen_transform() * target.get_global_transform_with_canvas() * at
			tap.global_position = tap.position
			Input.parse_input_event(tap)
			await get_tree().process_frame


func open(name: String) -> Control:
	var page := Control.new()
	var what: Variant = SCREENS[name]
	if name.begins_with("intro"):
		var mission: Dictionary = Curriculum.MISSIONS[what] if what is int else Curriculum.mission(str(what))
		if name == "intro_many":
			# Seven cards at once: the fullest a lesson's start can be.
			mission = mission.duplicate(true)
			mission["new"] = []
			mission["review"] = ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha"]
		MissionSession.clear()
		MissionSession.start(mission, [])
		page.set_script(MissionScreen)
		page.set("mission", mission)
	else:
		var pool: Array[String] = []
		pool.assign(what)
		var game := name.get_slice("_", 0).replace("-", "_")
		page.set_script(load(str(MissionScreen.ACTIVITIES.get(game, "res://scripts/learning/activities/learning_check.gd"))))
		for pair in [["pool_override", pool], ["mission_mode", true], ["rounds_total", 3], ["activity_id", game], ["intro_line", "act_%s" % game]]:
			page.set(pair[0], pair[1])
	get_tree().root.add_child(page)
	return page


## A finger rubs over the area of a rub task until it is done.
func _rub(task: Control) -> void:
	var area: Rect2 = task.get("area")
	var last := area.get_center()
	for k in 90:
		if not is_instance_valid(task) or not bool(task.get("active")) or str(task.get("kind")) != "rub":
			break
		var at := area.get_center() + Vector2(sin(float(k) * 0.42) * 80.0, cos(float(k) * 0.23) * 30.0)
		var event: InputEvent
		if k == 0:
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = true
		else:
			event = InputEventMouseMotion.new()
			event.relative = at - last
			event.button_mask = MOUSE_BUTTON_MASK_LEFT
		event.position = at
		task.call("_gui_input", event)
		last = at
		await get_tree().process_frame
	if is_instance_valid(task):
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.position = last
		task.call("_gui_input", up)
