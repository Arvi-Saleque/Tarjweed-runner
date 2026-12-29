extends Control
## Test only: one game or scene of stage 2 by itself, played by a bot that asks the game what the next right move is.
##   P_WANT=shape_rooms|book_gift|...  P_LEVEL=s2_l01  P_OUT=<folder>  P_EVERY=<seconds between pictures>  P_SPEED=2  P_GFX=low|high  P_WRONG=1 (first a wrong move in every round)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
var game: Control
var _t := 0.0
var _next := 0.5
var _wait := 1.0
var _shots := 0
var _moves := 0
var _want := ""


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level(OS.get_environment("P_GFX") if OS.has_environment("P_GFX") else "high")
	preload("res://scripts/story/hero_profile.gd").save_profile(OS.get_environment("P_WEAR") if OS.has_environment("P_WEAR") else "bd_salwar", 0, "")
	if OS.has_environment("P_DONE"):         # as if the levels of the stage were done with three stars (only to see the last pages)
		for one in Curriculum.STAGE2 + Curriculum.STAGE3:
			preload("res://scripts/learning/journey.gd").complete(one, 3)
	Engine.time_scale = float(OS.get_environment("P_SPEED")) if OS.has_environment("P_SPEED") else 1.0
	_want = OS.get_environment("P_WANT")
	var level := {}
	for one in Curriculum.STAGE2 + Curriculum.STAGE3:
		if one["id"] == (OS.get_environment("P_LEVEL") if OS.has_environment("P_LEVEL") else "s2_l01"):
			level = one
	preload("res://scripts/learning/premium/game_frame.gd").level = int(str(level["id"]).get_slice("_l", 1))
	preload("res://scripts/learning/mission_session.gd").active = level
	game = Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES.get(_want, MissionScreen.SCENES.get(_want, "")))))
	if MissionScreen.ACTIVITIES.has(_want):
		var pool: Array[String] = []
		pool.assign(level["new"] + level["review"])
		game.set("pool_override", pool)
		game.set("mission_mode", true)
		game.set("known_only", true)
		game.set("activity_id", _want)
		game.set("frame_title", str(level["title"]))     # (the head of a level is taller: what stands under it is seen here too)
		var steps: Array[String] = []
		steps.assign(level["steps"])
		game.set("frame_steps", steps)
		game.set("frame_step", _want)
	var told: Dictionary = (level.get("set", {}) as Dictionary).get(_want, {})
	for key: String in told:
		game.set(key, told[key])
	game.connect("finished", func(result: Variant = null) -> void:
		print("FINISHED %s after %.0f s, %d moves, %s" % [_want, _t, _moves, result])
		get_tree().quit())
	add_child(game)


func _process(delta: float) -> void:
	_t += delta
	if OS.has_environment("P_OUT") and _t >= _next:
		_next += float(OS.get_environment("P_EVERY")) if OS.has_environment("P_EVERY") else 3.0
		_shots += 1
		var stage: Variant = game.get("stage") if is_instance_valid(game) else null
		if stage is Control:
			if OS.has_environment("P_MEASURE"):
				print("MEASURE %.1f s: %d draws, %d triangles, %d MB of pictures, %d MB in all" % [_t, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576])
			print("DRAWS %d" % (stage.get("viewport") as SubViewport).get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [OS.get_environment("P_OUT"), _want, _shots])
	if _t > 240.0:
		print("STUCK %s after %d moves" % [_want, _moves])
		get_tree().quit(1)
	_wait -= delta
	if _wait > 0.0 or not is_instance_valid(game):
		return
	if game.has_method("right_move"):
		var move: Array = game.call("right_move")
		if move[0] == "":
			_wait = 0.1
			return
		_moves += 1
		_wait = 0.8
		_do(move)
	elif game.get("_can_touch") == true:
		_wait = 1.0
		_moves += 1
		game.call("_try_touch", game.call("touch_here") if game.has_method("touch_here") else Vector2(800, 450))


func _do(move: Array) -> void:
	var board: Control = game.get("board")
	var at: Vector2 = board.get_global_transform() * (move[1] as Vector2)
	var to: Vector2 = board.get_global_transform() * (move[2] as Vector2)
	_press(at, true)
	if move[0] == "drag":
		for i in 8:
			await get_tree().process_frame
			var motion := InputEventMouseMotion.new()
			motion.position = at.lerp(to, (i + 1) / 8.0)
			motion.global_position = motion.position
			motion.relative = (to - at) / 8.0
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			get_viewport().push_input(motion, true)
	await get_tree().process_frame
	_press(to if move[0] == "drag" else at, false)


func _press(at: Vector2, down: bool) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = down
	click.position = at
	click.global_position = at
	get_viewport().push_input(click, true)
