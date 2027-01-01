extends Node
## Pictures, films and checks of the learning games (P3 scene 06).
##   GAMES_DIR=<folder> GAMES_WANT=pages GAMES_ONLY=fishing,train GAMES_LEVEL=low|medium|high
##   fit: every game on 16:9, 20:9 and 4:3; use: the frame's buttons and the rules; fish: the pond; cost: draw calls and time
##   film: each game is played with a finger, one wrong answer first; GAMES_ROUNDS=2, GAMES_EVERY=0.3 also
##         saves a picture that often      (with --write-movie it is a film with the game's own sound)
##   GAMES_BOX=2400x1080: on a canvas of just that size (a window never gets larger than the PC's screen)
##   godot --path . --resolution 1600x900 res://tests/games_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

var _dir: String
var _game: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_dir = OS.get_environment("GAMES_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("GAMES_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	MaktabStage.ways_in = false
	var box := OS.get_environment("GAMES_BOX")
	if not box.is_empty():
		_frame = SubViewport.new()
		_frame.size = Vector2i(int(box.get_slice("x", 0)), int(box.get_slice("x", 1)))
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_frame)
	for want in OS.get_environment("GAMES_WANT").split(","):
		match want:
			"pages":
				await _pages()
			"film":
				await _film()
			"fit":
				await _fit()
			"use":
				await _use()
			"fish":
				await _fish()
			"cost":
				await _cost()
	print("games_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Every activity with a mission of the curriculum that plays it.
static func every() -> Dictionary:
	var out := {}
	for world: String in Curriculum.MISSION_WORLDS:
		for entry: Dictionary in Curriculum.missions_of(world):
			for step in ["practice", "special"]:
				var id := str(entry.get(step, ""))
				if not id.is_empty() and not out.has(id):
					out[id] = [entry, step]
	return out


func _open(id: String) -> void:
	if _game and is_instance_valid(_game):
		_game.free()
		await get_tree().process_frame
	Tutorial.mark("game_" + id)
	var found: Array = every().get(id, [])
	_game = Control.new()
	_game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
	if not found.is_empty():
		var letters: Array[String] = []
		letters.assign(Curriculum.mission_letters(found[0]))
		_game.set("pool_override", letters)
		_game.set("word_bank", Curriculum.mission_words(found[0]))
	if not found.is_empty():
		_game.set("frame_title", str(found[0].get("title", "")))
	else:
		_game.set("frame_title", "নিজে নিজে")
	_game.set("frame_steps", ["intro", "practice", "run", "special", "check", "celebrate"] as Array[String])
	_game.set("frame_step", str(found[1]) if not found.is_empty() else "check")
	_game.set("mission_mode", true)
	_game.set("rounds_total", int(OS.get_environment("GAMES_ROUNDS")) if OS.has_environment("GAMES_ROUNDS") else 5)
	_game.set("activity_id", id)
	(_frame if _frame else get_tree().root).add_child(_game)


func _pages() -> void:
	var only := OS.get_environment("GAMES_ONLY")
	for id: String in (only.split(",") if not only.is_empty() else PackedStringArray(MissionScreen.ACTIVITIES.keys())):
		await _open(id)
		await _wait(2.2)
		await _shot(id)


# =============================================================================
# Checks
# =============================================================================

func _only() -> PackedStringArray:
	var only := OS.get_environment("GAMES_ONLY")
	return only.split(",") if not only.is_empty() else PackedStringArray(MissionScreen.ACTIVITIES.keys())


func _on_screen(node: Control) -> Rect2:
	var way := node.get_global_transform()
	return Rect2(way * Vector2.ZERO, node.size * way.get_scale())


## The letters a child can touch now: [button, label].
func _letters() -> Array:
	var out := []
	for list: String in ["_items", "_flies", "_boards", "_cards"]:
		if _game.get(list) != null:
			for one: Control in _game.get(list):
				if is_instance_valid(one) and one.is_visible_in_tree() and one.modulate.a > 0.3:
					out.append([one, one.get_node_or_null("Letter")])
	return out


## Every game on three screens: no empty edges, the frame in its place, every letter whole
## on its medallion, no letter over another or under the frame.
func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		for id in _only():
			await _open(id)
			await _wait(1.3)
			var full := Rect2(Vector2.ZERO, Vector2(box))
			var tag := "%s %dx%d" % [id, box.x, box.y]
			var stage: Control
			for child in _game.get("_root").get_children():
				if child.has_method("fill_board"):
					stage = child
			_check("%s: the place fills the screen" % tag, stage != null and _on_screen(stage).grow(1.5).encloses(full))
			var back := _on_screen(_game.find_child("Back", true, false))
			var close := _on_screen(_game.find_child("Close", true, false))
			var pill := _on_screen(_game.find_child("Again", true, false))
			var steps := _on_screen(_game.find_child("Steps", true, false))
			var k: float = (_game.get("_root") as Control).scale.x
			_check("%s: back at the left edge, home at the right, both large" % tag, back.position.x < 40.0 * k and close.end.x > full.end.x - 40.0 * k and back.size.x >= 90.0 * k and back.position.y < 30.0 * k)
			_check("%s: the pill is on the screen and clear of the steps" % tag, full.encloses(pill) and not pill.intersects(steps) and pill.size.y > 56.0 * k)
			var whole := true
			var free := true
			var places: Array[Rect2] = [back, close, pill, steps]
			for one: Array in _letters():
				var button := one[0] as Control
				var at := _on_screen(button).grow(-12.0 * k)
				whole = whole and full.encloses(at)
				for other in places:
					if other.grow(-4.0 * k).intersects(at):
						free = false
						print("OVER ", tag, " ", at, " ", other)
				places.append(at)
				var label := one[1] as Label
				if label and label.visible and label.has_meta("ink"):
					var ink: Rect2 = label.get_meta("ink")
					var middle := button.size * 0.5
					var reach := 0.0
					for corner: Vector2 in [ink.position, ink.end, Vector2(ink.end.x, ink.position.y), Vector2(ink.position.x, ink.end.y)]:
						reach = maxf(reach, corner.distance_to(middle))
					whole = whole and reach < button.size.x * 0.46 and maxf(ink.size.x, ink.size.y) > 26.0 and absf(button.get_global_transform().get_rotation() + label.rotation) < 0.3
			if not id in ["trace", "puzzle", "teacher", "wrongjoin", "wrongmark", "join", "separate", "mqseparate", "cloud"]:   # these begin with something else
				_check("%s: there are letters to touch" % tag, places.size() > (4 if id in ["factory", "selfread"] else 5))
			_check("%s: every letter is whole on its medallion and on the screen" % tag, whole)
			_check("%s: no letter over another, the pill, the steps or the buttons" % tag, free)
			if _game.get("_flies") == null and _game.get("_swim") == null:   # those never stand still
				var doel := _game.get("_doel") as Control
				doel.call("say", "try_again_2")
				await _wait(0.3)
				var words := _on_screen(doel.get("_bubble") as Control)
				var clear := (doel.get("_bubble") as Control).visible
				for one: Control in _game.call("_avoid_controls"):
					if one.is_visible_in_tree() and _on_screen(one).grow(-14.0 * k).intersects(words):
						clear = false
						print("WORDS ", tag, " ", words, " ", _on_screen(one))
				_check("%s: Doel's words cover nothing to touch" % tag, clear)


## The frame's buttons, hearing again, and the old rules.
func _use() -> void:
	for id in _only():
		await _open(id)
		var out := {"closed": 0, "home": 0}
		_game.connect("closed", func() -> void: out["closed"] += 1)
		_game.connect("home_requested", func() -> void: out["home"] += 1)
		await _wait(0.6)
		(_game.find_child("Again", true, false) as Button).pressed.emit()
		await _wait(0.2)
		_check("%s: hearing again is no answer" % id, int(_game.get("_mistakes")) == 0 and not bool(_game.get("_round_missed")) and not bool(_game.get("_round_hinted")))
		(_game.find_child("Close", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		_check("%s: the red cross goes home" % id, out["home"] == 1 and out["closed"] == 0 and not _alive())
		await _open(id)
		_game.connect("closed", func() -> void: out["closed"] += 1)
		await _wait(0.3)
		(_game.find_child("Back", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		_check("%s: the arrow goes one step back" % id, out["closed"] == 1 and out["home"] == 1 and not _alive())


## The pond: letters upright and free while the fish turn, no hint before two mistakes, one catch.
func _fish() -> void:
	await _open("fishing")
	await _wait(1.6)
	var upright := true
	var free := true
	var turned := false
	var ways := {}
	for step in 90:
		await _wait(0.1)
		var letters := _letters()
		for i in letters.size():
			var a := letters[i][0] as Control
			upright = upright and is_zero_approx(a.get_global_transform().get_rotation()) and is_zero_approx((letters[i][1] as Control).rotation)
			for j in range(i + 1, letters.size()):
				var b := letters[j][0] as Control
				free = free and (a.position + a.size * 0.5).distance_to(b.position + b.size * 0.5) > a.size.x * 0.92
		for one: Dictionary in _game.get("_swim"):
			var key := str(one["phase"])
			turned = turned or ways.has(key) and ways[key] != one["way"]
			ways[key] = one["way"]
	_check("the fish turn round", turned)
	_check("the letters stand upright while the fish turn", upright)
	_check("no letter lies over another while the fish swim", free)
	for miss in 2:
		var ids: Array = _game.get("_item_ids")
		var wrong := 0
		while str(ids[wrong]) == str(_game.get("_current")["correct"]):
			wrong += 1
		while _game.get("_casting") or bool(_game.call("_waiting_for_sound")) or not bool((_game.get("gesture") as Control).get("active")):
			await _wait(0.1)
		_check("mistake %d: no help before" % (miss + 1), not bool(_game.get("_round_hinted")))
		_game.call("_on_row_release", wrong)
		await _wait(1.6)
	var unasked: bool = bool(_game.get("_round_hinted"))      # (help is shown only when it is asked for: docs/VOICE-AND-HELP.md)
	_game.call("_on_help_pressed")
	await _wait(0.3)
	_check("two mistakes show nothing, the help button does", not unasked and bool(_game.get("_round_hinted")) and int(_game.get("_round_misses")) == 2 and int(_game.get("_mistakes")) == 1)
	while _game.get("_casting") or not bool((_game.get("gesture") as Control).get("active")):
		await _wait(0.1)
	_game.call("_on_row_release", (_game.get("_item_ids") as Array).find(str(_game.get("_current")["correct"])))
	await _wait(6.5)
	_check("the right fish is caught and the next round begins", int(_game.get("_caught")) == 1 and int(_game.get("_round")) == 2 and (_game.get("_basket_fish") as Array).size() == 1)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var info := func(what: RenderingServer.RenderingInfo) -> int: return RenderingServer.get_rendering_info(what)
	for id in _only():
		var start := Time.get_ticks_usec()
		await _open(id)
		await RenderingServer.frame_post_draw
		var opening := (Time.get_ticks_usec() - start) / 1000.0
		await _wait(1.5)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		for k in 240:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
		times.sort()
		print("COST %-10s draws %3d tris %6d median %.2f p95 %.2f ms textures %3.0f MB open %4.0f ms" % [id, info.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), info.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[120], times[228], info.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, opening])


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("GAMES_TAG"), shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


# =============================================================================
# A child's finger
# =============================================================================

## A soft white dot, so that a film shows where the finger is.
class Finger extends Control:
	var at := Vector2(-200, -200)
	var down := false
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(at, 30.0 if down else 22.0, Color(1, 1, 1, 0.55 if down else 0.28))
		draw_arc(at, 30.0 if down else 22.0, 0, TAU, 32, Color(0.1, 0.3, 0.25, 0.7 if down else 0.3), 3.0, true)


var _finger: Finger
var _filming: bool = false
var _over: bool = false


func _screen(board: Vector2) -> Vector2:
	return (_game.get("_root") as Control).get_global_transform() * board


func _event(event: InputEventMouse, board: Vector2) -> void:
	event.position = _screen(board)
	event.global_position = event.position
	_finger.at = event.position
	(_frame if _frame else get_viewport()).push_input(event, true)


func _press(board: Vector2, down: bool) -> void:
	_finger.down = down
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	_event(event, board)


func _move(from: Vector2, to: Vector2, down: bool = true) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = _screen(to) - _screen(from)
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	_event(event, to)


func _tap(board: Vector2) -> void:
	if not _alive():
		return
	_move(board, board, false)
	await _wait(0.12)
	if not _alive():
		return
	_press(board, true)
	await _wait(0.10)
	if _alive():
		_press(board, false)
	await _wait(0.1)


## Along points with the finger down.
func _stroke(points: PackedVector2Array, seconds: float = 0.7) -> void:
	_press(points[0], true)
	await get_tree().process_frame
	var last := points[0]
	var steps := maxi(points.size(), int(seconds * 30.0))
	for k in range(1, steps + 1):
		if not _alive():
			return
		var f := float(k) / float(steps) * float(points.size() - 1)
		var i := mini(int(f), points.size() - 2)
		var p := points[i].lerp(points[i + 1], f - float(i))
		_move(last, p)
		last = p
		await get_tree().process_frame
	if _alive():
		_press(last, false)
	await _wait(0.1)


func _alive() -> bool:
	return is_instance_valid(_game) and not _game.is_queued_for_deletion() and _game.is_inside_tree()


func _hand() -> Control:
	return _game.get("gesture") as Control if _alive() and _game.get("gesture") is Control else null


func _item(want_right: bool) -> Vector2:
	var ids: Array = _game.get("_item_ids") if _game.get("_item_ids") != null else []
	var correct := str((_game.get("_current") as Dictionary).get("correct", ""))
	for i in ids.size():
		if (str(ids[i]) == correct) == want_right:
			var item: Control = (_game.get("_items") as Array)[i]
			if item.is_visible_in_tree():
				return item.position + item.size * 0.5
	return Vector2.INF


## Plays by hand until the game is over (or `seconds` have gone); the first answer is wrong.
func _play(id: String, seconds: float) -> void:
	var clock := 0.0
	var wrong := OS.get_environment("GAMES_WRONG") != "0"
	while _alive() and clock < seconds and not _over:
		await _wait(0.2)
		clock += 0.2
		if not _alive() or _over:
			break
		var hand := _hand()
		var kind := str(hand.get("kind")) if hand and bool(hand.get("active")) else ""
		if kind in ["drag", "rub", "trace"]:
			await _wait(0.5)
			clock += 0.5
			match kind:
				"drag":
					await _stroke(PackedVector2Array([hand.get("handle_pos"), (hand.get("target") as Rect2).get_center()]))
				"rub":
					var area: Rect2 = hand.get("area")
					var c := area.get_center()
					var w := Vector2(area.size.x * 0.32, 0)
					await _stroke(PackedVector2Array([c - w, c + w, c - w, c + w, c - w, c + w]), 1.6)
				"trace":
					await _stroke(hand.get("path"), 1.4)
			clock += 1.0
			await _wait(0.4)
			continue
		if OS.has_environment("GAMES_TALK"):
			print("PLAY ", clock, " kind=", kind, " locked=", _game.get("_round_locked"), " wait=", _game.call("_waiting_for_sound"), " casting=", _game.get("_casting"))
		if bool(_game.get("_round_locked")) or bool(_game.call("_waiting_for_sound")) or (_game.get("_current") as Dictionary).is_empty() and _game.get("_cards") == null:
			continue
		if _game.get("_casting") == true or _game.get("_flying") == true or _game.get("_walking") == true:
			continue
		await _wait(0.9)
		clock += 0.9
		if not _alive() or _over:
			break
		var target := _item(not wrong)
		if target == Vector2.INF:
			target = await _own_target(id, not wrong)
		if target == Vector2.INF:
			wrong = false   # nothing here can be answered wrongly
			continue
		if wrong:
			wrong = false
			await _tap(target)
			await _wait(2.4)
			clock += 2.6
			continue
		print("TAP ", id, " ", target)
		await _tap(target)
		await _wait(0.5)
		clock += 0.7


## Games without letter bubbles: where to touch next.
func _own_target(id: String, right: bool) -> Vector2:
	if id in ["memory", "family"]:
		var open: Array = _game.get("_open")
		var arts: Array = _game.get("_arts")
		var ids: Array = _game.get("_card_ids")
		if bool(_game.get("_busy")):
			return Vector2.INF
		for i in arts.size():
			if open.has(i) or arts[i].get("matched"):
				continue
			var fits: bool = open.is_empty() or (str(ids[i]) == str(ids[open[0]]) and arts[i].get("is_sound") != arts[open[0]].get("is_sound"))
			if fits == (right or open.is_empty()):
				return _middle((_game.get("_cards") as Array)[i])
		return Vector2.INF
	var correct := str((_game.get("_current") as Dictionary).get("correct", ""))
	if id == "trace":
		if right:
			await _write_letter()
		return Vector2.INF
	var control: Control = _game.call("_choice_control", correct)
	if right or id == "home":
		return _middle(control) if control else Vector2.INF
	for list: String in ["_flies", "_boards", "_pieces"]:
		if _game.get(list) != null:
			for one: Control in _game.get(list):
				if one != control and (list != "_pieces" or str((_game.get("_piece_info") as Array)[(_game.get("_pieces") as Array).find(one)]["letter"]) != correct):
					return _middle(one)
	if _game.get("_yes") != null:
		return _middle(_game.get("_no") if control == _game.get("_yes") else _game.get("_yes"))
	return Vector2.INF


func _middle(control: Control) -> Vector2:
	return control.position + control.size * 0.5


## Rows of small strokes over the faint letter, as a child fills it in.
func _write_letter() -> void:
	var cells: int = _game.get("MASK_CELLS")
	var ink: PackedByteArray = _game.get("_ink")
	var slate: Rect2 = _game.get("SLATE_RECT")
	if ink.size() != cells * cells:
		return
	for x in range(cells - 1, -1, -3):
		var y := 0
		while y < cells:
			if ink[y * cells + x] == 1:
				var from := y
				while y < cells and ink[y * cells + x] == 1:
					y += 1
				var at := func(row: int) -> Vector2: return slate.position + Vector2((float(x) + 0.5) / float(cells), (float(row) + 0.5) / float(cells)) * slate.size
				await _stroke(PackedVector2Array([at.call(from), at.call(maxi(from, y - 1))]), 0.10)
				if not _alive() or bool(_game.get("_round_locked")):
					return
			y += 1


func _film() -> void:
	_finger = Finger.new()
	_finger.z_index = 100
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var over := CanvasLayer.new()
	over.layer = 50
	(_frame if _frame else get_tree().root).add_child(over)
	over.add_child(_finger)
	_filming = true
	RenderingServer.set_default_clear_color(Color("FFF7E3"))   # between two games
	MaktabStage.ways_in = OS.get_environment("GAMES_WAY_IN") == "1"
	for id: String in OS.get_environment("GAMES_ONLY").split(","):
		_over = false
		await _open(id)
		_game.connect("finished", func(_r: Dictionary) -> void: _over = true)
		if OS.has_environment("GAMES_EVERY"):
			_keep_shooting(id)
		await _play(id, float(OS.get_environment("GAMES_SECONDS")) if OS.has_environment("GAMES_SECONDS") else 40.0)
		_filming = false
		await _wait(0.4)
		_filming = true


func _keep_shooting(id: String) -> void:
	var n := 0
	while _filming and _alive() and not _over:
		await _shot("%s_%03d" % [id, n])
		n += 1
		await _wait(float(OS.get_environment("GAMES_EVERY")))
