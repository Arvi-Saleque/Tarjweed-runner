extends "res://tests/monkey_check.gd"
## Films (Batch 07, 08): steps of the levels as they are, one after the other, played by a hand that knows the answers; a ring shows where a finger touches.
##   SF_PLAYS=s3_l28:mk_groups:40,s3_l28:isle_finale   level:step[:at most so many seconds]     SF_LEVEL=low|medium|high     SF_SPEED=1     SF_DONE=22,24,10 (levels done before)
##   SF_TITLE="..." (a line at the foot for the first seconds)    TAJWEED_LANG=en (the language, every test scene knows it)
## godot --write-movie out.avi --fixed-fps 30 --path . res://tests/show_film.tscn

var _ring := Control.new()
var _down := 0.0
var _t := 0.0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	preload("res://scripts/settings/graphics_settings.gd").set_level(OS.get_environment("SF_LEVEL") if OS.has_environment("SF_LEVEL") else "high")
	preload("res://scripts/settings/graphics_settings.gd").apply_rendering(get_tree().root)
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	var over := CanvasLayer.new()
	over.layer = 120
	add_child(over)
	_ring.size = Vector2(80, 80)
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.modulate.a = 0.0
	_ring.draw.connect(func() -> void:
		_ring.draw_arc(Vector2(40, 40), 26.0, 0.0, TAU, 40, Color(1, 1, 1, 0.95), 7.0, true)
		_ring.draw_arc(Vector2(40, 40), 31.0, 0.0, TAU, 40, Color(0.05, 0.3, 0.2, 0.9), 3.0, true))
	over.add_child(_ring)
	if OS.has_environment("SF_TITLE"):
		var foot := preload("res://scripts/ui/kit/kit.gd").label(OS.get_environment("SF_TITLE").replace("_", " "), 22, Color.WHITE, Color(0, 0, 0, 0.9))
		foot.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)
		over.add_child(foot)
		create_tween().tween_property(foot, "modulate:a", 0.0, 0.6).set_delay(5.0)
	Engine.time_scale = float(OS.get_environment("SF_SPEED")) if OS.has_environment("SF_SPEED") else 1.0
	seed(7)
	Past.fresh()
	var done := (OS.get_environment("SF_DONE") if OS.has_environment("SF_DONE") else "0,0,0").split(",")
	Past.give([int(done[0]), int(done[1]), int(done[2])], 0.85, [5])
	for one in OS.get_environment("SF_PLAYS").split(","):
		var part := one.split(":")
		await _one(Curriculum.mission(part[0]), part[1], float(part[2]) if part.size() > 2 else 60.0)
	print("show_film: 1 passed, 0 failed")
	get_tree().quit()


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_ring.position = (event as InputEventMouse).position - Vector2(40, 40)
		_down = 0.7
		if event is InputEventMouseButton:
			_ring.scale = Vector2.ONE * (0.8 if event.pressed else 1.0)


func _process(delta: float) -> void:
	_down -= delta
	_t += delta
	_ring.modulate.a = clampf(_down * 3.0, 0.0, 1.0)


func _one(entry: Dictionary, step: String, most: float) -> void:
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
	Journey.keep_place(str(entry["id"]), step, {"check": {"rounds": 6, "mistakes": 0, "stars": 3}})
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	screen.set("show_level", true)
	add_child(screen)
	var until := _t + most
	while _t < until and is_instance_valid(screen) and MissionSession.is_active() and MissionSession.step == step:
		await get_tree().create_timer(0.7).timeout
		if not is_instance_valid(screen) or MissionSession.step != step:
			break
		var now: Variant = screen.get("_activity")
		if is_instance_valid(now) and (now as Node).is_inside_tree() and not (now as Node).is_queued_for_deletion():
			if not OS.has_environment("SF_WATCH"):      # (a tale by itself: nobody touches)
				hand.call("play", step, now)
		elif step != "celebrate":
			var go := screen.find_child("Go", true, false) as BaseButton
			if go and go.is_visible_in_tree():
				await get_tree().create_timer(1.6).timeout
				go.pressed.emit()
	await get_tree().create_timer(0.4).timeout
