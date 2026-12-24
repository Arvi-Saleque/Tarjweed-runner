extends Node
## Learning input check (not part of the game; left out of every export).
## Plays the 12 hands-on activities with real input events (mouse presses,
## moves and releases pushed into the game's viewport, as a finger would):
##   round 1: a hand slip (a drag let go in the wrong place: counted apart,
##            never as a mistake), a wrong answer (counted once), then the
##            right answer with the real gesture (cast, drag, rub, trace,
##            steer, walking the maze with the arrow pad)
##   round 2: the plain tap alternative for small hands, start to end
## and checks the result (mistakes, slips, rounds). Then it lays each game
## out on other screen shapes (20:9 phone, 4:3 tablet, small 960x540) and
## checks that everything to tap is on screen, big enough, and that Doel's
## speech bubble never covers it.
## Prints one "CHECK" line per item and "learning_input_check: N passed, M failed".
## Run (needs a window; buttons only take a tap the mouse is over):
##   xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-method gl_compatibility --path . --resolution 1600x900 res://tests/learning_input_check.tscn
## Env INPUT_ONLY="fishing,home" picks games; INPUT_SHOTS=<dir> saves
## screenshots and INPUT_DEMO=1 plays slower for a video (need a window).

const AgePreset = preload("res://scripts/learning/age_preset.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")

const GAMES: Array[String] = ["fishing", "treasure", "train", "fruit", "balloon", "rainbow", "nest", "shop", "cloud", "home", "hideseek", "teacher"]
const POOL: Array[String] = ["01_alif", "02_ba", "03_ta", "04_tha", "24_mim", "23_lam", "25_nun", "10_ra"]
const SIZES: Array[Vector2i] = [Vector2i(2400, 1080), Vector2i(1440, 1080), Vector2i(960, 540)]
## The smallest tap target on a 960x540 screen, in screen pixels.
const MIN_TARGET := 60.0

var _passed: int = 0
var _failed: int = 0
var _shots_dir: String = ""
var _shot_n: int = 0
var _demo: bool = false
var _container: SubViewportContainer
var _vp: SubViewport
var _game: Node
var _result: Dictionary = {}


func _ready() -> void:
	_shots_dir = OS.get_environment("INPUT_SHOTS")
	_demo = OS.get_environment("INPUT_DEMO") == "1"
	if not _shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots_dir)
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t * (1.6 if _demo else 1.0), true, false, true).timeout


func shot(tag: String) -> void:
	if _shots_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := _vp.get_texture().get_image()
	_shot_n += 1
	var path := "%s/%02d_%s.png" % [_shots_dir, _shot_n, tag]
	image.save_png(path)
	print("SHOT %s" % path)


func _run() -> void:
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	PlayDifficulty.set_id("easy")
	PlayTime.set_limit_minutes(0)
	if not HeroProfile.is_created():
		HeroProfile.save_profile("", 0, "আয়েশা")
	var only := OS.get_environment("INPUT_ONLY")
	var games: Array[String] = []
	for id in GAMES:
		if only.is_empty() or id in only.split(","):
			games.append(id)
	if OS.get_environment("INPUT_PLAY") != "0":
		for id in games:
			await _play(id, Vector2i(1920, 1080))
	if OS.get_environment("INPUT_LAYOUT") != "0":
		for size in SIZES:
			for id in games:
				await _layout_check(id, size)
		# The whole game once on the small screen, to be sure input maps right.
		for id in ["fishing", "home", "teacher"]:
			if id in games:
				await _play(id, Vector2i(960, 540))
	print("learning_input_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


# =============================================================================
# The game in a screen of a given size
# =============================================================================

func _open(id: String, size: Vector2i, rounds: int = 2) -> Node:
	if _container:
		_container.queue_free()
		await get_tree().process_frame
	_container = SubViewportContainer.new()
	_container.stretch = true
	_container.size = Vector2(size)
	get_tree().root.add_child(_container)
	_vp = SubViewport.new()
	_vp.size = size
	_vp.handle_input_locally = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_container.add_child(_vp)
	var script: Script = load(str(MissionScreen.ACTIVITIES[id]))
	var game: Control = script.new()
	game.set("mission_mode", true)
	game.set("rounds_total", rounds)
	game.set("intro_line", "act_%s" % id if id != "teacher" else "act_teacher")
	var pool: Array[String] = []
	pool.assign(POOL)
	game.set("pool_override", pool)
	game.set("activity_id", id)
	_result = {}
	game.connect("finished", func(r: Dictionary) -> void: _result = r)
	# How long the game takes to build and draw its first frame (the
	# real wait a child sees between steps; the test's own gaps are not).
	var t0 := Time.get_ticks_usec()
	_vp.add_child(game)
	_game = game
	await RenderingServer.frame_post_draw
	print("LOAD %s %dx%d %.0f ms" % [id, size.x, size.y, float(Time.get_ticks_usec() - t0) / 1000.0])
	await _seconds(0.8)
	return game


func _to_screen(p: Vector2) -> Vector2:
	var root: Control = _game.get("_root")
	return root.get_global_transform() * p


## Events go in through the window, like a real finger, so hover and
## buttons work as on a device (needs a window: xvfb-run on Linux).
func _push(event: InputEvent) -> void:
	get_tree().root.push_input(event, true)


func _press(board: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.position = _to_screen(board)
	event.global_position = event.position
	_push(event)


func _move(from: Vector2, to: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	event.position = _to_screen(to)
	event.global_position = event.position
	event.relative = _to_screen(to) - _to_screen(from)
	_push(event)


func _hover(board: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = _to_screen(board)
	event.global_position = event.position
	_push(event)


func tap(board: Vector2) -> void:
	_hover(board)
	await get_tree().process_frame
	_press(board, true)
	await get_tree().process_frame
	_press(board, false)
	await _seconds(0.12)


func drag(from: Vector2, to: Vector2, steps: int = 12) -> void:
	_hover(from)
	await get_tree().process_frame
	_press(from, true)
	await get_tree().process_frame
	var last := from
	for k in range(1, steps + 1):
		var p := from.lerp(to, float(k) / float(steps))
		_move(last, p)
		last = p
		await get_tree().process_frame
	_press(to, false)
	await _seconds(0.15)


func rub(area: Rect2, strokes: int = 10) -> void:
	var a := area.get_center() + Vector2(-area.size.x * 0.4, 0)
	var b := area.get_center() + Vector2(area.size.x * 0.4, 0)
	_press(a, true)
	await get_tree().process_frame
	var last := a
	for k in strokes * 6:
		var f := float(k % 12) / 6.0
		var p := a.lerp(b, f if f <= 1.0 else 2.0 - f) + Vector2(0, 20.0 * sin(float(k)))
		_move(last, p)
		last = p
		await get_tree().process_frame
		if not bool(_gesture().get("active")):
			break
	_press(last, false)
	await _seconds(0.15)


func trace(points: PackedVector2Array) -> void:
	_press(points[0], true)
	await get_tree().process_frame
	var last := points[0]
	for k in range(1, points.size()):
		_move(last, points[k])
		last = points[k]
		await get_tree().process_frame
	_press(last, false)
	await _seconds(0.15)


func _gesture() -> Control:
	if not is_instance_valid(_game):
		return null
	var g: Variant = _game.get("gesture")
	return g as Control if g else null


func _wait_kind(kinds: Array, limit: float = 4.0) -> bool:
	var waited := 0.0
	while waited < limit:
		var g := _gesture()
		if g and bool(g.get("active")) and str(g.get("kind")) in kinds:
			await _seconds(0.1)
			return true
		await _seconds(0.1)
		waited += 0.1
	return false


func _wait_round(n: int, limit: float = 8.0) -> bool:
	var waited := 0.0
	while waited < limit:
		if not is_instance_valid(_game) or int(_game.get("_round")) >= n:
			return true
		await _seconds(0.1)
		waited += 0.1
	return false


func _correct_index() -> int:
	var current: Dictionary = _game.get("_current")
	var ids: Array = _game.get("_item_ids")
	return ids.find(str(current.get("correct", "")))


func _wrong_index() -> int:
	var right := _correct_index()
	var ids: Array = _game.get("_item_ids")
	return (right + 1) % maxi(1, ids.size())


func _bubble_center(index: int) -> Vector2:
	var items: Array = _game.get("_items")
	var item: Control = items[index]
	return item.position + item.size * 0.5


# =============================================================================
# One game: round 1 with real gestures, round 2 with taps
# =============================================================================

func _play(id: String, size: Vector2i) -> void:
	var tag := "%s@%dx%d" % [id, size.x, size.y]
	await _open(id, size)
	await shot("%s_start" % id)
	# Round 1: a slip, a wrong answer, the right answer with real gestures.
	await _wait_ready(id)
	var slipped: bool = await _make_slip(id)
	if slipped:
		_check("%s: a hand slip is counted apart, not as a mistake" % tag, int(_game.get("_slips")) >= 1 and int(_game.get("_mistakes")) == 0,
			"slips=%d mistakes=%d" % [int(_game.get("_slips")), int(_game.get("_mistakes"))])
	await _wait_ready(id)
	await _choose(id, _wrong_index() if id != "teacher" else -1, true, false)
	await _seconds(1.0)
	# A ride that travels to its answer (the balloon, the fishing boat)
	# counts it on arrival; that can take longer than the second above.
	var fly_wait := 0.0
	while is_instance_valid(_game) and (_game.get("_flying") == true or _game.get("_rowing") == true) and fly_wait < 4.0:
		await _seconds(0.2)
		fly_wait += 0.2
	_check("%s: a wrong answer counts once" % tag, int(_game.get("_mistakes")) == 1, "mistakes=%d" % int(_game.get("_mistakes")))
	await _wait_ready(id)
	await shot("%s_choose" % id)
	await _choose(id, _correct_index() if id != "teacher" else -1, true, true)
	await _finish_tasks(id, true)
	var advanced: bool = await _wait_round(2)
	_check("%s: the right answer with the real gesture finishes round 1" % tag, advanced, "round=%d" % (int(_game.get("_round")) if is_instance_valid(_game) else -1))
	# Round 2: the tap alternative only.
	await _wait_ready(id)
	await _choose(id, _correct_index() if id != "teacher" else -1, false, true)
	await _finish_tasks(id, false)
	var waited := 0.0
	while _result.is_empty() and waited < 10.0:
		if is_instance_valid(_game) and _gesture() and bool(_gesture().get("active")):
			await _finish_tasks(id, false)
		await _seconds(0.2)
		waited += 0.2
	_check("%s: taps alone play to the end" % tag, not _result.is_empty() and int(_result.get("rounds", 0)) == 2, str(_result))
	if not _result.is_empty():
		_check("%s: the result keeps mistakes and slips apart" % tag, int(_result.get("mistakes", -1)) == 1 and int(_result.get("slips", -1)) >= (1 if slipped else 0), str(_result))


## Waits until the round's choice can be made (and the letter has played).
func _wait_ready(id: String) -> void:
	var waited := 0.0
	while waited < 9.0 and is_instance_valid(_game):
		var locked := bool(_game.get("_round_locked")) or bool(_game.call("_waiting_for_sound"))
		var current: Dictionary = _game.get("_current")
		var g := _gesture()
		var busy: bool = g != null and bool(g.get("active")) and str(g.get("kind")) in ["drag", "rub", "trace"] and not (id == "cloud" and not bool(_game.get("_revealed")))
		if not locked and not current.is_empty() and not busy and not bool(_game.get("_walking") if id == "home" else false):
			break
		await _seconds(0.1)
		waited += 0.1
	await _seconds(0.5)


## A hand slip: something dragged and let go where it does nothing.
func _make_slip(id: String) -> bool:
	var g := _gesture()
	match id:
		"fishing", "treasure":
			await _wait_kind(["aim"])
			await drag(g.get("handle_pos"), Vector2(1450, 860))
			return true
		"train", "nest", "shop":
			await drag(_bubble_center(_correct_index()), Vector2(120, 860))
			await _seconds(0.5)
			return true
		"home":
			# Walk into a hedge with the arrow pad.
			for dir: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var cell: Vector2i = _game.get("_cell")
				if not bool(_game.call("_is_cell", cell + dir)) or not bool(_game.call("is_open", cell, cell + dir)):
					await tap(_pad_center(dir))
					await _seconds(0.3)
					return true
			return false
	return false


func _pad_center(dir: Vector2i) -> Vector2:
	for button: Button in _game.get("_pad"):
		var art: Control = button.get_child(0)
		if art.get("dir") == dir:
			return button.position + button.size * 0.5
	return Vector2.ZERO


## The learning choice, with the real gesture (real) or the tap alternative.
func _choose(id: String, index: int, real: bool, right: bool = true) -> void:
	if not is_instance_valid(_game):
		return
	match id:
		"fishing", "treasure":
			await _wait_kind(["aim"])
			if real:
				await drag(_gesture().get("handle_pos"), _bubble_center(index))
			else:
				await tap(_bubble_center(index))
		"balloon":
			await _wait_kind(["steer"])
			if real:
				var from: Vector2 = _gesture().get("handle_pos")
				# Down a little first: a letter at the balloon's own height would
				# otherwise need no move at all, and that is only a touch.
				var to := Vector2(from.x, _bubble_center(index).y)
				await trace(PackedVector2Array([from, from + Vector2(0, 40), from + Vector2(0, 80), from.lerp(to, 0.5), to, to]))
			else:
				await tap(_bubble_center(index))
		"train", "nest", "shop":
			var target: Rect2 = _game.get("drag_target")
			if real:
				await drag(_bubble_center(index), target.get_center(), 16)
			else:
				await tap(_bubble_center(index))
		"cloud":
			if not bool(_game.get("_revealed")):
				await _wait_kind(["rub"])
				if real:
					await rub(_gesture().get("area"))
				else:
					for k in 4:
						await tap((_gesture().get("area") as Rect2).get_center())
				await _seconds(0.6)
			await tap(_bubble_center(index))
		"hideseek":
			await tap(_bubble_center(index))
			await _seconds(0.5)
			await tap(_bubble_center(index))
		"home":
			if real:
				var gates: Array = _game.get("_gates")
				var route: Array = _game.call("_route", _game.get("_cell"), gates[index])
				for k in range(1, route.size()):
					# (The game keeps two steps waiting; a slow PC walks slower than this taps.)
					while is_instance_valid(_game) and (_game.get("_queue") as Array).size() >= 1:
						await get_tree().process_frame
					await tap(_pad_center(route[k] - route[k - 1]))
					await _seconds(0.28)
			else:
				await tap(_bubble_center(index))
		"teacher":
			await _teacher(right, real)
		_:
			await tap(_bubble_center(index))


## Teacher: judge Doel's card rightly (and show the fix) or wrongly.
func _teacher(judge_right: bool, real: bool) -> void:
	var correct := str((_game.get("_current") as Dictionary).get("correct", ""))
	var doel_right := str(_game.get("_shown_id")) == correct
	var says_right := doel_right if judge_right else not doel_right
	var button: Button = _game.get("_yes") if says_right else _game.get("_no")
	await tap(button.position + button.size * 0.5)
	await _seconds(0.6)
	if judge_right and bool(_game.get("_fixing")):
		var ids: Array = _game.get("_card_ids")
		var cards: Array = _game.get("_cards")
		var card: Button = cards[ids.find(correct)]
		var c := card.position + card.size * 0.5
		if real:
			await drag(c, (_game.get("SLATE") as Rect2).get_center(), 14)
		else:
			await tap(c)


## The hands-on steps after a right choice (reel, dig, key, trace, weave...).
func _finish_tasks(_id: String, real: bool) -> void:
	for step in 4:
		var ok: bool = await _wait_kind(["drag", "rub", "trace"], 3.0)
		if not ok or not is_instance_valid(_game):
			return
		var g := _gesture()
		await shot("%s_task_%s" % [_id, str(g.get("kind"))])
		match str(g.get("kind")):
			"drag":
				var target: Rect2 = g.get("target")
				if real:
					await drag(g.get("handle_pos"), target.get_center(), 14)
				else:
					await tap(target.get_center())
			"rub":
				var area: Rect2 = g.get("area")
				if real:
					await rub(area)
				else:
					for k in 4:
						await tap(area.get_center())
			"trace":
				var path: PackedVector2Array = g.get("path")
				if real:
					await trace(path)
				else:
					await tap(path[0])
		await _seconds(0.9)


# =============================================================================
# Layout on other screens
# =============================================================================

func _layout_check(id: String, size: Vector2i) -> void:
	var tag := "%s@%dx%d" % [id, size.x, size.y]
	await _open(id, size)
	await _wait_ready(id)
	await shot("%s_layout_%dx%d" % [id, size.x, size.y])
	var screen := Rect2(Vector2.ZERO, Vector2(size))
	var controls: Array[Control] = _game.call("_avoid_controls")
	var off: Array[String] = []
	var small: Array[String] = []
	for control in controls:
		if not is_instance_valid(control) or not control.visible or control.modulate.a < 0.5:
			continue
		var r := control.get_global_rect()
		if not screen.grow(2.0).encloses(r):
			off.append("%s %s" % [control.name, r])
		var scale := float(size.y) / 540.0
		if minf(r.size.x, r.size.y) < MIN_TARGET * minf(1.0, scale) and size.y <= 540:
			small.append("%s %s" % [control.name, r.size])
	_check("%s: everything to tap is on screen" % tag, off.is_empty(), str(off))
	_check("%s: tap targets are big enough" % tag, small.is_empty(), str(small))
	# Doel speaks (the opening line): the bubble keeps clear of the answers.
	var doel: Control = _game.get("_doel")
	doel.call("say", "hint_offer", "", 3.0)
	await _seconds(0.3)
	var bubble: Control = doel.get("_bubble")
	var covered: Array[String] = []
	var br := bubble.get_global_rect()
	for control in controls:
		if is_instance_valid(control) and control.visible and control.modulate.a >= 0.5 and br.intersects(control.get_global_rect().grow(-6.0)):
			covered.append(str(control.name))
	_check("%s: Doel's speech bubble covers no answer" % tag, covered.is_empty(), str(covered))
	# Nor the letter on a board or slate the game keeps clear.
	var root: Control = _game.get("_root")
	var xf := root.get_global_transform()
	var hidden_glyph := false
	for r: Rect2 in _game.call("_avoid_rects"):
		var g := Rect2(xf * r.position, xf.basis_xform(r.size))
		if br.intersects(g.grow(-6.0)):
			hidden_glyph = true
	_check("%s: Doel's speech bubble covers no board or slate" % tag, not hidden_glyph)
	# The answers do not sit on top of each other.
	var crowded: Array[String] = []
	var shown: Array[Control] = []
	for control in controls:
		if is_instance_valid(control) and control.visible and control.modulate.a >= 0.5:
			shown.append(control)
	for i in shown.size():
		for j in range(i + 1, shown.size()):
			var a := shown[i].get_global_rect()
			var b := shown[j].get_global_rect()
			var cut := a.intersection(b).get_area()
			if cut > 0.08 * minf(a.get_area(), b.get_area()):
				crowded.append("%s/%s" % [shown[i].name, shown[j].name])
	_check("%s: answers do not overlap each other" % tag, crowded.is_empty(), str(crowded))
	# A hint: Doel flies over to point; her bubble still covers no answer
	# and no letter on the board.
	_game.call("_give_hint")
	await _seconds(1.2)
	if bubble.visible:
		br = bubble.get_global_rect()
		var under: Array[String] = []
		for control in shown:
			if br.intersects(control.get_global_rect().grow(-6.0)):
				under.append(str(control.name))
		for r: Rect2 in _game.call("_avoid_rects"):
			if br.intersects(Rect2(xf * r.position, xf.basis_xform(r.size)).grow(-6.0)):
				under.append("board")
		_check("%s: the hint bubble covers no answer or letter" % tag, under.is_empty(), str(under))
	_check_perch(tag, _game)


## Doel's body, perched to point, sits on no board, slate or answer.
func _check_perch(tag: String, game: Node) -> void:
	var doel: Node = game.get("_doel")
	if doel == null or not bool(doel.get("_pointing")):
		return
	var body: Rect2 = game.call("bird_rect", doel.get("_target"))
	var under: Array[String] = []
	for r: Rect2 in game.call("_avoid_rects"):
		if body.intersects(r.grow(-6.0)):
			under.append(str(r))
	_check("%s: Doel perches off the board" % tag, under.is_empty(), str(under))
