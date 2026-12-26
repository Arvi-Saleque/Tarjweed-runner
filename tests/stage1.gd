extends Control
## Test only: the scenes and games of stage 1, played by a bot, in pictures or as a film.
##   S1_WANT=opening|signs|dot_board|...   which one
##   S1_OUT=<folder> S1_SHOTS=2,5,9        pictures after so many seconds
##   S1_LEVEL=low|medium|high              the graphics
##   S1_SLOW=1                             the bot waits between its moves (for a film)

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const PATHS := {"opening": "res://scripts/learning/stages/opening.gd", "signs": "res://scripts/learning/activities/signs.gd",
	"dot_board": "res://scripts/learning/activities/dot_board.gd",
	"sand_trace": "res://scripts/learning/activities/sand_trace.gd",
	"three_fish": "res://scripts/learning/activities/three_fish.gd", "three_ghats": "res://scripts/learning/activities/three_ghats.gd"}

var game: Control
var want: String = ""
var t := 0.0
var _shots: Array[float] = []
var _next := 1.2
var _done := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level(OS.get_environment("S1_LEVEL") if OS.has_environment("S1_LEVEL") else "high")
	HeroProfile.save_profile(OS.get_environment("S1_HERO") if OS.has_environment("S1_HERO") else "bd_salwar", 1, "")
	want = OS.get_environment("S1_WANT")
	if OS.has_environment("S1_SPEED"):   # (pictures at the same moments, only sooner)
		Engine.time_scale = float(OS.get_environment("S1_SPEED"))
	for s in OS.get_environment("S1_SHOTS").split(",", false):
		_shots.append(float(s))
	game = Control.new()
	game.set_script(load(PATHS[want]))
	if want != "opening":
		var letters: Array[String] = []
		letters.assign(Array((OS.get_environment("S1_LETTERS") if OS.has_environment("S1_LETTERS") else "01_alif,02_ba").split(",")))
		game.set("pool_override", letters)
		game.set("mission_mode", true)
		game.set("activity_id", want)
		if OS.has_environment("S1_WHERE"):
			game.set("where", OS.get_environment("S1_WHERE"))
		game.set("frame_title", "রহস্যময় চিনির দানা")
		Tutorial.mark("game_" + want)
	game.connect("finished", func(result: Variant = null) -> void:
		print("FINISHED %s after %.1f s: %s" % [want, t, result])
		_done = true
		await get_tree().create_timer(0.3).timeout
		get_tree().quit())
	add_child(game)


func _process(delta: float) -> void:
	t += delta
	if not _shots.is_empty() and t >= _shots[0]:
		var at: float = _shots.pop_front()
		_picture("%s_%03d" % [want, int(at * 10)])
	if t > 170.0 and not _done:
		print("STUCK %s" % want)
		get_tree().quit(1)
	_next -= delta
	if _next <= 0.0 and not _done and is_instance_valid(game):
		_next = 0.9 if OS.has_environment("S1_SLOW") else 0.35
		_play()


func _picture(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("S1_OUT").path_join(file + ".png"))


func _tap(at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		get_viewport().push_input(event, true)


## A finger along points.
func _stroke(points: PackedVector2Array, from: Vector2, k: float) -> void:
	for i in points.size() + 1:
		var event: InputEventMouse
		var at := from + points[mini(i, points.size() - 1)] * k
		if i == 0 or i == points.size():
			event = InputEventMouseButton.new()
			(event as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
			(event as InputEventMouseButton).pressed = i == 0
		else:
			event = InputEventMouseMotion.new()
		event.position = at
		event.global_position = at
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if i < points.size() else 0
		get_viewport().push_input(event, true)


func _tap_control(control: Control) -> void:
	_tap(control.get_global_rect().get_center())


func _play() -> void:
	match want:
		"opening":
			var go := game.find_child("Go", true, false) as Button
			if go:
				_tap_control(go)
			elif bool(game.get("_ready_to_touch")):
				_tap(game.get("_root").position + game.call("_on_board", game.get("_yard_stage"), (game.get("_grain") as Node3D).position) * game.get("_root").scale.x)
			elif bool(game.get("_gesture").get("active")):
				game.get("_gesture").call("tap_finish")
		"three_fish":
			if bool(game.get("_meeting")):
				for i in (game.get("_met") as Array).size():
					if int(game.get("_busy")) < 0 and not game.get("_met")[i]:
						_tap_control(game.get("_items")[i])
						return
			elif not bool(game.get("_round_locked")) and not bool(game.get("_casting")) and bool(game.get("gesture").get("active")):
				var i: int = (game.get("_item_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
				if i >= 0:
					_tap_control(game.get("_items")[i])
		"three_ghats":
			var k: int = (game.get("_board_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
			if not bool(game.get("_round_locked")) and k >= 0:
				_tap_control(game.get("_boards")[k])
		"sand_trace":
			if bool(game.get("_round_locked")) or float(game.get("_showing")) >= 0.0 or not bool(game.get("_mask_ready")):
				return
			var from: Vector2 = game.get("_root").position + (game.SLATE_RECT.position) * game.get("_root").scale.x
			var k: float = game.get("_root").scale.x
			_stroke(game.get("_way"), from, k)
			for dot: Vector2 in game.get("_dots_at"):
				_stroke(PackedVector2Array([dot, dot + Vector2(3, 3)]), from, k)
		"dot_board":
			if bool(game.get("_round_locked")) or (game.get("_gems") as Array).is_empty():
				return
			var id := str((game.get("_current") as Dictionary).get("correct", ""))
			if str(game.call("_made")) == id:
				_tap_control(game.get("_ok"))
				return
			if int(game.get("_held")) >= 0:
				var spot: Vector3 = (game.get("_board") as Node3D).transform * (game.call("_places", game.call("_zone_of", id), 1)[0] as Vector3)
				_tap(game.get("_root").position + (game.get("stage").call("project", spot) as Vector2) * game.get("_root").scale.x)
				return
			for gem: Dictionary in game.get("_gems"):
				if str(gem["zone"]) == "":
					_tap_control(gem["button"])
					return
		"signs":
			if bool(game.get("_round_locked")) and game.get("_part") != "meet":
				return
			var right := str((game.get("_current") as Dictionary).get("correct", ""))
			for plate: Dictionary in game.get("_plates"):
				if plate["busy"]:
					return
			for plate: Dictionary in game.get("_plates"):
				if (game.get("_part") == "meet" and not plate["heard"]) or (game.get("_part") != "meet" and str(plate["id"]) == right):
					_tap_control(plate["button"])
					return
