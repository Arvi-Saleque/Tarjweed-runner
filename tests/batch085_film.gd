extends Control
## Test only: what is new in Batch 08.5, in one minute, for a film. B85_ONLY=1|2|3|4  B85_SHOTS=<folder>
##   1 a line said again   2 the keys of 2.21, touched beside them   3 a made-up stage played   4 the grown-ups' page with five stages

const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Book = preload("res://scripts/learning/stage_book.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
var _sign: Label
var _hand: Control
var _at := Vector2(-100, -100)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	preload("res://tests/learn_past.gd").give([22, 24, 32], 0.9, [4])
	var over := CanvasLayer.new()
	over.layer = 90
	add_child(over)
	_hand = Control.new()
	_hand.draw.connect(func() -> void:
		_hand.draw_circle(_at, 20.0, Color(1.0, 0.55, 0.1, 0.55))
		_hand.draw_arc(_at, 24.0, 0.0, TAU, 32, Color.WHITE, 3.0, true))
	over.add_child(_hand)
	_sign = Kit.label("", 34, Color.WHITE, Color("123A2A"))
	_sign.position = Vector2(20, 142)
	_sign.size = Vector2(1560, 50)
	over.add_child(_sign)
	await get_tree().create_timer(0.3).timeout
	if OS.has_environment("B85_SCENES"):       # (pictures of the button in told parts: B85_SCENES=s1_l04:story_book,s3_l05:isle_open)
		for one: String in OS.get_environment("B85_SCENES").split(","):
			var screen := _level(one.get_slice(":", 0), one.get_slice(":", 1))
			for k in 160:
				await _wait(0.1)
				var again := screen.find_child("SayAgain", true, false) as Control
				if again and again.visible:
					break
			await _wait(1.2)
			await _shot(one.replace(":", "_"))
			screen.free()
			MissionSession.clear()
		get_tree().quit()
		return
	for part: String in ["1", "2", "3", "4"]:
		if not OS.has_environment("B85_ONLY") or OS.get_environment("B85_ONLY") == part:
			await call("_part" + part)
			_at = Vector2(-100, -100)
			_hand.queue_redraw()
	get_tree().quit()


func _tap(at: Vector2) -> void:
	_at = at
	_hand.queue_redraw()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		get_viewport().push_input(event, true)
		await get_tree().create_timer(0.12).timeout


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name_: String) -> void:
	if OS.has_environment("B85_SHOTS"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("B85_SHOTS").path_join(name_ + ".jpg"), 0.9)


func _level(id: String, from: String) -> Control:
	var entry := Curriculum.mission(id).duplicate(true)
	entry["steps"] = (entry["steps"] as Array).slice((entry["steps"] as Array).find(from))
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry)
	add_child(screen)
	return screen


func _part1() -> void:
	_sign.text = "১. গল্পের কথা আবার শোনা: ডানের গোল বোতাম"
	var screen := _level("s2_l05", "tale_open")
	var again: Control = null
	for k in 200:
		await _wait(0.1)
		again = screen.find_child("SayAgain", true, false)
		if again and again.visible:
			break
	await _wait(1.8)
	await _shot("1_say_again")
	if again and again.is_visible_in_tree():
		await _tap(again.get_global_rect().get_center())
	await _wait(7.0)
	screen.free()
	MissionSession.clear()


func _part2() -> void:
	_sign.text = "২. ২.২১-এর চাবি: একটু পাশে ছুঁলেও ধরে"
	var screen := _level("s2_l21", "shape_chest")
	await _wait(5.0)
	await _shot("2_keys")
	var game: Control = screen.get("_activity")
	if game:
		for key: Control in (game.get("_keys") as Array).duplicate():
			var room := key.get_global_rect()
			await _tap(Vector2(room.position.x - room.size.x * 0.3, room.get_center().y))
			await _wait(1.0)
	await _wait(3.0)
	screen.free()
	MissionSession.clear()


func _part3() -> void:
	_sign.text = "৩. শুধু পরীক্ষার জন্য: নকল স্টেজ আসল গেমের পর্দায় (গেমে নেই)"
	Book.use_for_test([load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new()])
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission("zzb_l03").duplicate(true))
	screen.set("show_level", true)
	add_child(screen)
	for k in 60:
		await _wait(0.7)
		if MissionSession.step == "celebrate":
			break
		var game: Variant = screen.get("_activity")
		if is_instance_valid(game) and (game as Node).is_inside_tree() and (game as Node).has_method("_choice_control") and not (game.get("_current") as Dictionary).is_empty():
			var control: Control = game.call("_choice_control", str(game.get("_current")["correct"]))
			if k % 9 == 4:
				await _shot("3_made_up_stage")
			if control and control.is_visible_in_tree():
				await _tap(control.get_global_rect().get_center())
		else:
			var go := screen.find_child("Go", true, false) as BaseButton
			if go and go.is_visible_in_tree():
				await _tap(go.get_global_rect().get_center())
	await _wait(4.0)
	screen.free()
	MissionSession.clear()


func _part4() -> void:
	_sign.text = "৪. অভিভাবকের পাতা পাঁচটা স্টেজও ধরে"
	Book.use_for_test([load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new()])
	var corner: Control = load("res://scripts/ui/grown_up_corner.gd").new()
	corner.set("sum_done", true)
	add_child(corner)
	await _wait(2.5)
	corner.call("_open_path")
	await _wait(1.5)
	var page := corner.find_child("PathPage", true, false)
	for id: String in Book.ids():
		page.call("show_stage", id)
		await _wait(1.3)
	corner.free()
	Book.use_for_test([])
