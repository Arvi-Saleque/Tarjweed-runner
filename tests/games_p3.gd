extends Node
## Pictures, films and checks of the learning games (P3 scene 06).
##   GAMES_DIR=<folder> GAMES_WANT=pages GAMES_ONLY=fishing,train GAMES_LEVEL=low|medium|high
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
			target = _own_target(id, not wrong)
		if target == Vector2.INF:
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
func _own_target(_id: String, _right: bool) -> Vector2:
	return Vector2.INF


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
	MaktabStage.ways_in = OS.get_environment("GAMES_WAY_IN") == "1"
	for id: String in OS.get_environment("GAMES_ONLY").split(","):
		_over = false
		_open(id)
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
