extends Node
## Test only: a bot for the levels of stage 1. As a node of its own it plays whole levels in the
## MissionScreen (see stage1_play.gd); tests/stage1.gd borrows its moves for single scenes.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")

var screen: Control
var alone: bool = true          # false: only its moves are borrowed
var _levels: Array[String] = []
var _next := 0.5
var _t := 0.0
var _seen: Array[String] = []
var _failed := 0
var _pic := 0.0
var _count := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # (the run's end card stops the game)
	if not alone:
		set_process(false)
		return
	if OS.has_environment("S1_SPEED"):
		Engine.time_scale = float(OS.get_environment("S1_SPEED"))
	for entry in Curriculum.STAGE1 + (Curriculum.STAGE2 if Curriculum.stage2_on() else []) + (Curriculum.STAGE3 if Curriculum.stage3_on() else []):
		_levels.append(str(entry["id"]))
	if OS.has_environment("S1_AGE"):         # (S1_AGE=4-5|6-7|8-10: writes down how much help every game gives at its first question)
		preload("res://scripts/learning/age_preset.gd").set_age(OS.get_environment("S1_AGE"))
	if OS.has_environment("S1_FROM"):
		for before in _levels.slice(0, _levels.find(OS.get_environment("S1_FROM"))):
			Journey.complete(Curriculum.mission(before), 3)
			for letter: String in Curriculum.mission(before)["new"]:   # (who has done them has met their letters)
				Mastery.record(letter, "audio", true)
		if OS.get_environment("S1_FROM") in ["s1_l16", "s1_l17", "s1_l22"]:   # (it has built its reading room in 1.19)
			SaveManager.set_setting("my_library", [1, 2, 0])
		_levels = _levels.slice(_levels.find(OS.get_environment("S1_FROM")))
	if OS.has_environment("S1_DONE"):   # a child that has finished the whole stage plays again
		for entry in Curriculum.STAGE1:
			Journey.complete(entry, 3)
	if OS.has_environment("S1_KNOWN"):   # (for a film of an ending: a child who has met every shape on two days, and has made its own book and seal)
		var knows := preload("res://scripts/learning/mastery.gd")
		for day in 2:
			knows.day_offset = day - 1
			for level: Dictionary in Curriculum.STAGE2:
				for item: String in level["new"]:
					for k in 3:
						knows.record(item, "visual", (hash(item) + day + k) % 7 != 0, false, "", true, "film%d" % (k + day))
		knows.day_offset = 0
		SaveManager.set_setting("my_book", {"color": 1})
	if OS.has_environment("S1_ONLY"):
		_levels = _levels.slice(0, maxi(1, int(OS.get_environment("S1_ONLY"))))
	var old := get_tree().current_scene
	if old:
		old.queue_free()
	if OS.has_environment("S1_HOME"):
		_from_home()
	else:
		_open()


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	_failed += int(not ok)


func _open() -> void:
	_seen.clear()
	_t = 0.0
	screen = Control.new()
	screen.set_script(MissionScreen)
	MissionSession.clear()
	screen.set("mission", Curriculum.mission(_levels[0]).duplicate(true))
	screen.connect("run_requested", func(_stage: int, _level: int) -> void:
		# The run itself has its own tests: here the child comes back from it.
		MissionSession.awaiting_run = false
		ListenManager.mission_result = {"stars": 3, "right": 6, "wrong": 0}
		screen.call_deferred("on_run_returned"))
	get_tree().root.add_child(screen)


## The whole game: from the home screen into the first level, the real run in between, "চলো" to the next.
func _from_home() -> void:
	MissionSession.clear()
	_seen.clear()
	_t = 0.0
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await get_tree().create_timer(2.5).timeout
	if OS.has_environment("S1_STEP"):   # begins at this step of the first level (what comes after it is wanted)
		Journey.keep_place(_levels[0], OS.get_environment("S1_STEP"), {"check": {"rounds": 12, "mistakes": 0}})
	screen = _hub().call("_open_mission", Curriculum.mission(_levels[0]))


func _hub() -> Node:
	return get_tree().root.find_child("HomeHub", true, false)


var _asked: Dictionary = {}
var _writing := false
var _wrong_way := false
var _going_on := false
var _map_seen := 0.0
var _ending := 0.0

## In the run it steers to the letter that was heard; at the end card it goes on.
func _run_along() -> void:
	var q: Dictionary = ListenManager.get("_current_question")
	if OS.has_environment("S1_TALK"):
		print("  run %.0f: paused=%s playing=%s q=%s result=%s" % [_t, get_tree().paused, GameManager.is_playing(), q.get("correct_lane"), ListenManager.mission_result])
	if ListenManager.mission_result.is_empty():
		if not q.is_empty() and q != _asked:
			_asked = q
			ListenManager.request_lane(int(q.get("correct_lane", 1)))
		return
	var on := get_tree().root.find_child("MissionContinue", true, false) as Button
	if on and on.is_visible_in_tree():
		_tap_control(on)


func _process(delta: float) -> void:
	if _ending > 0.0:
		_ending += delta
		if _ending > 13.0:
			_over()
			return
	if OS.has_environment("S1_HOME"):
		var hub := _hub()
		screen = hub.get_node_or_null("Mission") if hub else null
		if screen == null:
			_next -= delta
			var map := hub.get_node_or_null("JourneyMap") if hub else null
			if _last_pages and map:
				_last_pages = false
				_passed()
				_going_on = true
				_ending = 0.01
				return
			if map and _going_on:   # the stars land, the lock opens, the hero walks; then "চলো"
				_map_seen += delta
				if OS.has_environment("S1_OUT") and int(_map_seen * 2.0) != int((_map_seen - delta) * 2.0):
					_count += 1
					_picture("flow_%s_%03d_map" % [_levels[0], _count])
				if _next <= 0.0 and not bool(map.call("_show_running")) and _map_seen > 7.0 and _ending == 0.0:
					_next = 1.0
					_tap_control(map.find_child("Go", true, false))
				return
			if _next <= 0.0 and MissionSession.is_active():
				_next = 0.4
				_run_along()
				if OS.has_environment("S1_OUT") and int(_t) % 6 == 0:
					_count += 1
					_picture("flow_%s_%03d_run" % [_levels[0], _count])
			_t += delta
	if not is_instance_valid(screen) or not screen.is_inside_tree():
		return
	if _going_on:   # "চলো" is touched until the next level is there
		_next -= delta
		if MissionSession.step != "celebrate":
			check(_map_seen > 0.0, "the way to %s goes over the map" % _levels[0])
			_map_seen = 0.0
			_going_on = false
		elif _next <= 0.0:
			_next = 0.6
			var on := screen.find_child("Next", true, false) as Button
			if on:
				_tap_control(on)
		return
	_t += delta
	_pic += delta
	if OS.has_environment("S1_OUT") and _pic >= float(OS.get_environment("S1_EVERY")):
		_pic = 0.0
		_count += 1
		_picture("flow_%s_%03d_%s" % [_levels[0], _count, MissionSession.step])
	var step := MissionSession.step
	if _seen.is_empty() or _seen[-1] != step:
		_seen.append(step)
		_step_at = _t
		print("  %s: %s at %.0f s (frame %d)" % [_levels[0], step, _t, Engine.get_process_frames()])
	if _t > (900.0 if OS.has_environment("S1_MISS") else 420.0):
		check(false, "%s goes on (stands still at %s)" % [_levels[0], step])
		_over()
		return
	_next -= delta
	if _next > 0.0:
		return
	_next = 0.9 if OS.has_environment("S1_SLOW") else 0.4
	if step == OS.get_environment("S1_QUIT_AT") and _t - _step_at > 6.0:   # the game is closed in the middle
		print("  closed in ", step)
		get_tree().quit()
		return
	if OS.has_environment("S1_SKIP") and _t - _step_at > 2.5:   # an impatient child: » in every story
		var skip := screen.find_child("Skip", true, false) as Button
		if skip and skip.is_visible_in_tree():
			_tap_control(skip)
			return
	if step == "celebrate":
		_celebrated()
		return
	var game: Control = screen.get("_activity")
	if game and is_instance_valid(game) and game.is_inside_tree():
		if OS.has_environment("S1_AGE") and game.get("_help") != null and int(game.get("_round")) > 0 and not _help_told.has(_levels[0] + step):
			_help_told[_levels[0] + step] = true
			print("HELPAT|%s|%s|%s|%.0f" % [_levels[0], step, OS.get_environment("S1_AGE"), preload("res://scripts/learning/support.gd").HINTS[int(game.get("_help"))]])
		play(step, game)
		return
	var go := screen.find_child("Go", true, false) as Button
	if go and go.is_visible_in_tree():
		_tap_control(go)
	elif screen.get("_lesson") and is_instance_valid(screen.get("_lesson")):
		var on: Button = screen.get("_lesson").get("go_button")
		if on:
			_tap_control(on)


var _help_told := {}
var _party := 0.0
var _touched_letters := 0
var _looked := 0.0
var _reviewed := 0
var _step_at := 0.0


var _last_pages := false


## What must be true when a level is over.
func _passed() -> void:
	var id := _levels[0]
	var steps: Array = Curriculum.mission(id)["steps"]
	if not _seen.has("look_again"):   # (nothing went wrong)
		steps = steps.filter(func(one: String) -> bool: return one != "look_again")
	check(_seen == steps, "%s: every step, in order (%s)" % [id, ", ".join(_seen)])
	check((Journey.is_passed(id) and Journey.stars(id) == 3) or OS.has_environment("S1_MISS"), "%s is saved with %d stars" % [id, Journey.stars(id)])
	var known := 0
	for letter in Curriculum.mission_letters(Curriculum.mission(id)):
		known += int(Mastery.state(letter) != "new")
	check(known == Curriculum.mission_letters(Curriculum.mission(id)).size(), "%s: all its letters are in the book of what is known (%d)" % [id, known])


func _celebrated() -> void:
	var look_back: Variant = screen.get("_lesson")   # what was mixed up, side by side: heard, then on
	if is_instance_valid(look_back) and (look_back as Node).is_inside_tree() and not (look_back as Node).is_queued_for_deletion():
		_reviewed += 1
		if _reviewed % 8 == 0:
			_tap_control(look_back.get("go_button"))
		_party = 0.0
		return
	_party += 0.4
	if _party < 6.0:
		return
	_party = 0.0
	if Curriculum.mission(_levels[0])["steps"][-1] != "celebrate":      # (3.32: the stars come first, then the last pages)
		_tap_control(screen.find_child("Next", true, false))
		_last_pages = true
		return
	_passed()
	var id := _levels[0]
	print("  won: %s" % [screen.call("get_new_rewards")])
	_levels.pop_front()
	if OS.has_environment("S1_HOME") and not _levels.is_empty():
		_seen.clear()
		_t = 0.0
		var on := screen.find_child("Next", true, false) as Button
		check(on != null, "%s: a way to the next level" % id)
		_going_on = on != null
		return
	if OS.has_environment("S1_HOME") and OS.has_environment("S1_MAP_END"):   # (a film of one level ends on the map)
		_levels.append(id)
		_going_on = true
		_ending = 0.01
		return
	MissionSession.clear()
	screen.queue_free()
	screen = null
	if _levels.is_empty():
		_over()
	else:
		_open.call_deferred()


func _over() -> void:
	print("stage1_play: %d failed" % _failed)
	get_tree().quit(mini(_failed, 1))


func _picture(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("S1_OUT").path_join(file + ".png"))


## The pairs game: what lies open gets its twin, else the next card is turned.
func _pair_up(game: Control) -> void:
	var cards: Array = game.get("_cards")
	var ids: Array = game.get("_card_ids")
	var arts: Array = game.get("_arts")
	var open_: Array = game.get("_open")
	if bool(game.get("_busy")):
		return
	for i in cards.size():
		if arts[i].matched or open_.has(i):
			continue
		if open_.is_empty() or ids[i] == ids[open_[0]]:
			_tap_control(cards[i])
			return


## In a film the finger of the child is seen as a ring.
class Finger extends Control:
	var at := Vector2.ZERO
	var left := 0.0
	func _process(delta: float) -> void:
		left = maxf(0.0, left - delta)
		queue_redraw()
	func _draw() -> void:
		if left > 0.0:
			var k := left / 0.5
			draw_circle(at, 24.0, Color(1, 1, 1, 0.45 * k))
			draw_arc(at, 24.0 + 26.0 * (1.0 - k), 0.0, TAU, 40, Color(1.0, 0.75, 0.2, k), 5.0, true)


var _finger: Finger


func _show_finger(at: Vector2) -> void:
	if not OS.has_environment("S1_SLOW"):
		return
	if _finger == null:
		var layer := CanvasLayer.new()
		layer.layer = 120
		add_child(layer)
		_finger = Finger.new()
		_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_finger)
	_finger.at = at
	_finger.left = 0.5


func _tap(at: Vector2) -> void:
	_show_finger(at)
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		_send(event)


## BOT_TOUCH=1: a finger on glass instead of a mouse (as Android and a phone's browser send it; the engine makes of it what it makes there).
func _send(event: InputEventMouse) -> void:
	if not OS.has_environment("BOT_TOUCH"):
		get_viewport().push_input(event, true)
		return
	var at := get_viewport().get_final_transform() * event.position
	if event is InputEventMouseButton:
		var touch := InputEventScreenTouch.new()
		touch.pressed = (event as InputEventMouseButton).pressed
		touch.position = at
		Input.parse_input_event(touch)
	else:
		var drag := InputEventScreenDrag.new()
		drag.position = at
		drag.relative = at - _finger_was
		Input.parse_input_event(drag)
	_finger_was = at
	Input.flush_buffered_events()


var _finger_was := Vector2.ZERO


## A finger along points.
func _stroke(points: PackedVector2Array, from: Vector2, k: float) -> void:
	if OS.has_environment("S1_SLOW"):   # (in a film as fast as a hand)
		var fine := PackedVector2Array()
		for i in points.size() - 1:
			for f in 5:
				fine.append(points[i].lerp(points[i + 1], f / 5.0))
		fine.append(points[-1])
		points = fine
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
		_send(event)
		if OS.has_environment("S1_SLOW"):
			_show_finger(at)
			await get_tree().process_frame


func _tap_control(control: Control) -> void:
	for i in maxi(1, int(OS.get_environment("S1_HASTY"))):   # (S1_HASTY=5: a finger that hammers)
		if is_instance_valid(control) and control.is_inside_tree():
			_tap(control.get_global_transform() * (control.size * 0.5))


## The older games: their own way of a right pick (as tests/learning_world_check.gd plays them).
func old_game(game: Control) -> void:
	if bool(game.get("_round_locked")) or (game.has_method("task_pending") and bool(game.call("task_pending"))):
		if game.has_method("task_tap") and game.has_method("task_pending") and bool(game.call("task_pending")):
			game.call("task_tap")
		return
	if bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) - float(game.get("_sound_at")) < 0.8:
		return
	var i: int = (game.get("_item_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
	if i >= 0:
		game.call("_on_item_pressed", i)


var _missed: Dictionary = {}            # game and round -> wrong answers given so far
var _round_pictures: Dictionary = {}    # step and miss -> its picture is taken

## S1_MISS=2: a child that errs: so many wrong answers first in every round (true: one was given now).
func _err_among(game: Control, list: Array) -> bool:   # (list: what lies there, each with its id and button)
	var right := str((game.get("_current") as Dictionary).get("correct", ""))
	return _err(game, list.filter(func(one: Dictionary) -> bool: return str(one["id"]) != right).map(func(one: Dictionary) -> Control: return one["button"]))


func _err(game: Control, wrong: Array) -> bool:
	var many := int(OS.get_environment("S1_MISS")) if OS.has_environment("S1_MISS") else 0
	if OS.has_environment("S1_MISS_IN") and OS.get_environment("S1_MISS_IN") != MissionSession.step:   # (only there)
		return false
	var key := "%d_%d" % [game.get_instance_id(), int(game.get("_round"))]
	wrong = wrong.filter(func(one: Control) -> bool: return one.is_visible_in_tree())
	if many <= int(_missed.get(key, 0)) or wrong.is_empty() or (OS.has_environment("S1_MISS_ROUNDS") and int(game.get("_round")) >= int(OS.get_environment("S1_MISS_ROUNDS"))):
		return false
	if bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) < 3.0:   # (a touch before the letter was heard is no answer)
		return true
	_missed[key] = int(_missed.get(key, 0)) + 1
	_next = 3.0   # (time to see what follows)
	_tap_control(wrong[0])
	if OS.has_environment("S1_OUT") and alone and _round_pictures.get("%s_%d" % [MissionSession.step, _missed[key]]) == null:
		_round_pictures["%s_%d" % [MissionSession.step, _missed[key]]] = true
		var file := "miss_%s_%s_%d" % [_levels[0], MissionSession.step, _missed[key]]
		get_tree().create_timer(1.0 if _missed[key] == 1 else 2.3).timeout.connect(_picture.bind(file))
		get_tree().create_timer(2.4).timeout.connect(func() -> void:
			if is_instance_valid(game):
				print("  miss %s: %d counted, helped: %s" % [file, int(game.get("_round_misses")), game.get("_round_hinted")]))
	return true


func _still_enough(game: Control) -> bool:
	return float(game.get("_still")) > 0.7


## Every game made from Medals.
func medals(game: Control) -> void:
	if game.get("_part") == "find" and not bool(game.get("_round_locked")) and not bool(game.call("_waiting_for_sound")):
		var right := str((game.get("_current") as Dictionary).get("correct", ""))
		if _err(game, (game.get("_marks") as Array).filter(func(one: Dictionary) -> bool: return str(one["id"]) != right and not one["busy"]).map(func(one: Dictionary) -> Control: return one["button"])):
			return
	for one: Dictionary in game.get("_marks"):
		if one["busy"]:
			return
	for one: Dictionary in game.get("_marks"):
		if (game.get("_part") == "meet" and not one["heard"]) or (game.get("_part") == "find" and not bool(game.get("_round_locked"))
				and str(one["id"]) == str((game.get("_current") as Dictionary).get("correct", ""))):
			_tap_control(one["button"])
			return


## One move in the scene or game `want`, as a child that knows everything would make it.
func play(want: String, game: Control) -> void:
	if game.has_method("touch_here"):      # (a scene of stage 3 that says what wants to be touched)
		if bool(game.get("_can_touch")):
			_tap(game.get("_root").position + (game.call("touch_here") as Vector2) * game.get("_root").scale.x)
		return
	if game.has_method("right_move"):      # (the games of stage 2 say themselves what is right)
		var move: Array = game.call("right_move")
		if move[0] == "":
			return
		var on: Transform2D = (game.get("board") as Control).get_global_transform()
		if move[0] == "drag":
			_stroke(PackedVector2Array([Vector2.ZERO, on.basis_xform((move[2] as Vector2) - (move[1] as Vector2)) * 0.5, on.basis_xform((move[2] as Vector2) - (move[1] as Vector2))]), on * (move[1] as Vector2), 1.0)
		else:
			_tap(on * (move[1] as Vector2))
		return
	if game.has_method("open_book") or want == "town_arrival":
		if game.get("_can_touch") == true:
			_tap(get_viewport().get_visible_rect().size * 0.5)
		return
	if want == "town_certificate":
		_looked += 0.4
		if _looked > 4.0:
			_tap_control(game.find_child("Go", true, false))
		return
	match want:
		"story_book", "story_who", "story_hudhud", "know_hudhud", "story_news", "dot_hunt", "story_birds", "birds_end", "ending", "canal_open", "canal_end", "boat_open", "boat_end", "night_open", "night_end", "bridge_open", "bridge_end", "story_two", "good_deeds", "fifteen", "map_open", "map_end", "gate_open", "kite_found", "kite_make", "sky_view", "story_sun", "story_letter", "train_end", "story_council", "sweet_gift", "story_gift", "letters29", "story_throne", "story_glass", "water_light", "cards_blown", "story_wind", "library_old", "story_aqsa", "fair_eve", "story_farewell", "invite", "feast_fair", "feast_letters", "feast_story", "feast_certificate", "next_land", "story_works", "picture_book", "fair_day", "way_choose", "cart_cross", "fair_lights", "all_letters":
			if want == "way_choose" and bool(game.get("_can_touch")):   # first the wrong way: what happens then is seen too
				_wrong_way = not _wrong_way
				_tap(game.get("_root").position + (game.call("_on_board", game.get("_my"), game.get("LEFT" if _wrong_way else "RIGHT")) as Vector2) * game.get("_root").scale.x)
				return
			if game.get("_gesture") and bool(game.get("_gesture").get("active")):
				game.get("_gesture").call("tap_finish")
				return
			if game.get("_row") is Array and not (game.get("_row") as Array).is_empty():   # the pictures in their order
				for one: Dictionary in game.get("_row"):
					if int(one["place"]) == int(game.get("_next_one")):
						_tap_control(one["button"])
				return
			var go := game.find_child("Go", true, false) as Button
			if want == "feast_letters" and bool(game.get("_free")) and _touched_letters < 6:   # it hears some of them again
				_touched_letters += 1
				_next = 1.5
				_tap(game.get("_root").position + (game.call("_on_board", game.get("_garden_stage"), (game.get("_letters")[(_touched_letters * 9) % 29] as Node3D).position) as Vector2) * game.get("_root").scale.x)
				return
			if want == "feast_certificate" and _looked < 9.0:   # (time to read it)
				_looked += 0.9 if OS.has_environment("S1_SLOW") else 0.4
				return
			if go:
				_tap_control(go)
			elif bool(game.get("_can_touch")) and game.has_method("_book_at"):
				_tap(game.get("_root").position + (game.call("_book_at") as Vector2) * game.get("_root").scale.x)
			elif bool(game.get("_can_touch")) and game.has_method("_paddle_at"):
				_tap(game.get("_root").position + (game.call("_paddle_at") as Vector2) * game.get("_root").scale.x)
			elif bool(game.get("_can_touch")) and game.has_method("_fly_at"):
				_tap(game.get("_root").position + (game.call("_fly_at") as Vector2) * game.get("_root").scale.x)
			elif game.get("_cards") != null and not (game.get("_cards") as Array).is_empty() and game.get("_asking") == true:
				# The first question is missed twice on purpose: what follows a miss is seen too.
				var wrong := int(game.get("_question")) == 0 and int(game.get("_misses")) < 2
				for card: Dictionary in game.get("_cards"):
					if bool(card["right"]) != wrong:
						_tap_control(card["button"])
						return
		"ant_path":
			var i: int = (game.get("_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
			if not bool(game.get("_round_locked")) and i >= 0 and i < (game.get("_buttons_") as Array).size():
				_tap_control(game.get("_buttons_")[i])
		"ant_food":
			if bool(game.get("gesture").get("active")):
				game.get("gesture").call("tap_finish")
				return
			var i: int = (game.get("_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
			if not bool(game.get("_round_locked")) and i >= 0:
				_tap_control(game.get("_buttons_")[i])
		"opening":
			var go := game.find_child("Go", true, false) as Button
			if go:
				_tap_control(go)
			elif want == "town_album" and OS.has_environment("S1_SLOW"):
				pass                             # (in a film the leaves turn by themselves)
			elif bool(game.get("_can_touch")):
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
				if _err(game, (game.get("_boards") as Array).filter(func(b: Control) -> bool: return b != game.get("_boards")[k])):
					return
				_tap_control(game.get("_boards")[k])
		"sand_trace", "ant_letters", "water_trace", "clay_trace", "light_trace", "wood_trace", "ink_trace", "leaf_trace", "sky_trace", "window_trace", "sugar_trace", "shape_ink", "shape_carve":
			if bool(game.get("_round_locked")) or float(game.get("_showing")) >= 0.0 or not bool(game.get("_mask_ready")):
				return
			var from: Vector2 = game.get("_root").position + (game.SLATE_RECT.position) * game.get("_root").scale.x
			var k: float = game.get("_root").scale.x
			if _writing:
				return
			_writing = true
			var dots: Array = (game.get("_dots_at") as Array).duplicate()
			var way: PackedVector2Array = (game.get("_way") as PackedVector2Array).duplicate()
			var begin := 0
			for end: int in (game.get("_lifts") as Array) + [way.size()]:
				await _stroke(way.slice(begin, end), from, k)
				begin = end
			for dot: Vector2 in dots:
				await _stroke(PackedVector2Array([dot, dot + Vector2(3, 3)]), from, k)
			_writing = false
		"sugar_dots":
			if game.get("_part") == "turn" or bool(game.get("_round_locked")) or float(game.get("_still")) < 1.2:
				return
			_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", "x1"))))
		"page_dots", "page_tan", "page_six", "page_find", "page_fill", "page_read", "page_hard":
			if want == "page_read":
				if not bool(game.get("_heard")) and not bool(game.get("_round_locked")):
					_tap_control(game.get("_cells")[int(game.get("_at"))]["button"])
				return
			if game.get("_free") == true:   # the whole sheet: one box, then on
				var on := game.find_child("Go", true, false) as Button
				if on and on.visible:
					_tap_control(on)
				return
			if bool(game.get("_round_locked")) or bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) < 1.5:
				return
			var one: Control = game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", "")))
			if one:
				_tap_control(one)
		"ant_store":
			if not bool(game.get("_round_locked")) and not (game.get("_marks") as Array).is_empty():
				_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary)["correct"])))
		"dew_dots", "dot_make", "bubble_dots":
			if bool(game.get("_round_locked")) or (game.get("_gems") as Array).is_empty() or float(game.get("_look_at") if want != "dew_dots" else -1.0) > 0.0:
				return
			var goal := str((game.get("_current") as Dictionary).get("correct", ""))
			if want != "dew_dots":
				goal = str(game.call("_pick_correct"))
				goal = "%d%s" % [preload("res://scripts/learning/stages/letters3d.gd").parts(game.call("_text", goal))["dots"].size(), game.call("_zone_of", goal)]
			elif str(game.call("_made")) == goal:
				_tap_control(game.get("_ok"))
				return
			if int(game.get("_held")) >= 0:
				var spot: Vector3 = (game.get("_board") as Node3D).transform * (game.call("_places", goal.right(1), 1)[0] as Vector3)
				_tap(game.get("_root").position + (game.get("stage").call("project", spot) as Vector2) * game.get("_root").scale.x)
				return
			for gem: Dictionary in game.get("_gems"):   # what lies on the other side comes back first
				if str(gem["zone"]) != "" and str(gem["zone"]) != goal.right(1):
					_tap_control(gem["button"])
					return
			for gem: Dictionary in game.get("_gems"):
				if str(gem["zone"]) == "":
					_tap_control(gem["button"])
					return
		"dot_wheel":
			if bool(game.get("_round_locked")) or (game.get("_gems") as Array).is_empty() or bool(game.get("_riding")) or bool(game.call("_waiting_for_sound")):
				return
			var goal := str((game.get("_current") as Dictionary).get("correct", ""))
			if str(game.call("_made")) == goal:
				_tap_control(game.get("_ok"))
				return
			if int(game.get("_held")) >= 0:
				var spot: Vector3 = (game.get("_board") as Node3D).transform * (game.call("_places", goal.right(1), 1)[0] as Vector3)
				_tap(game.get("_root").position + (game.get("stage").call("project", spot) as Vector2) * game.get("_root").scale.x)
				return
			for gem: Dictionary in game.get("_gems"):
				if str(gem["zone"]) != "" and (str(gem["zone"]) != goal.right(1) or (game.call("_in_zone", gem["zone"]) as Array).size() > int(goal.left(1))):
					_tap_control(gem["button"])
					return
			for gem: Dictionary in game.get("_gems"):
				if str(gem["zone"]) == "":
					_tap_control(gem["button"])
					return
		"dot_board", "dot_fix", "dot_works":
			if want == "dot_fix" and bool(game.get("_judging")):
				if not bool(game.get("_round_locked")) and not bool(game.call("_waiting_for_sound")):
					_tap_control(game.get("_yes") if game.get("_shown") == str((game.get("_current") as Dictionary)["correct"]) else game.get("_no"))
				return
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
			for gem: Dictionary in game.get("_gems"):   # (Doel's wrong dots go back into the tray)
				if want != "dot_board" and str(gem["zone"]) != "" and (str(gem["zone"]) != str(game.call("_zone_of", id)) or
						(game.call("_in_zone", gem["zone"]) as Array).size() > preload("res://scripts/learning/stages/letters3d.gd").parts(game.call("_text", id))["dots"].size()):
					_tap_control(gem["button"])
					return
			for gem: Dictionary in game.get("_gems"):
				if str(gem["zone"]) == "":
					_tap_control(gem["button"])
					return
		"cloud", "train", "shop", "puzzle", "balloon", "fruit", "treasure", "detective":
			old_game(game)
		"rope_bind":
			if bool(game.get("_binding")):
				game.get("gesture").call("tap_finish")
			else:
				medals(game)
		"teacher":
			if bool(game.get("_round_locked")) or float(game.get("_clock")) < float(game.get("_open_at")):
				return
			var right := str((game.get("_current") as Dictionary).get("correct", ""))
			if bool(game.get("_fixing")):
				game.call("_place_card", (game.get("_card_ids") as Array).find(right))
			else:
				game.call("_judge", str(game.get("_shown_id")) == right)
		"glow_find", "garden_walk", "lamps", "light_final", "look_again", "deck_find", "bridge_build", "families", "bridge_cross", "map_draw", "mango_tags", "basket_sort", "kite_letters", "kite_fly", "coach_letters", "sweet_letters", "sweet_make", "sweet_shop", "flag_make", "cart_ride", "glow_ways", "flag_letters", "fair_lamps", "duck_cross", "odd_one", "missing_one", "lantern_find":
			if want in ["sweet_make", "sweet_shop", "flag_make"]:
				if game.get("_rolling") == true:   # the finger with the pin, up and down
					var at: Vector2 = game.get("_root").position + Vector2(700, 640) * game.get("_root").scale.x
					await _stroke(PackedVector2Array([Vector2.ZERO, Vector2(0, -160), Vector2(0, 0), Vector2(0, -160)]), at, game.get("_root").scale.x)
					return   # (the game may be gone by now)
				if bool(game.get("_gesture").get("active")):
					if float(game.get("_still")) > 0.5:
						game.get("_gesture").call("tap_finish")
					return
			if want == "cart_ride" and bool(game.get("_busy")):
				return
			if want == "lantern_find":   # first the light, then the touch
				for one: Dictionary in game.get("_marks"):
					if str(one["id"]) == str((game.get("_current") as Dictionary).get("correct", "")):
						var at: Vector2 = (one["button"] as Control).position + (one["button"] as Control).size * 0.5
						if (game.get("_light") as Vector2).distance_to(at) > 60.0:
							game.set("_to", at)
							game.set("_touched_once", true)
							return
			medals(game)
		"ant_ways":   # (stones, a leaf, sugar; then the safe way is drawn)
			if bool(game.get("_drawing")):
				var points := PackedVector2Array()
				for dot: Vector3 in game.get("_dots"):
					points.append(game.call("_spot", dot))
				var root: Control = game.get("_root")
				await _stroke(points, root.position, root.scale.x)
				return
			if bool(game.get("_round_locked")) or (game.get("_stones") as Array).is_empty() or bool(game.call("_waiting_for_sound")):
				return
			var list: Array = []
			for i in (game.get("_ids") as Array).size():
				list.append({"id": game.get("_ids")[i], "button": game.get("_buttons_")[i]})
			if not _err_among(game, list):
				_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))))
		"be_teacher":   # (yes or no, a card, the dots, a pupil)
			if bool(game.get("_busy")) or bool(game.get("_round_locked")) or float(game.get("_still")) < 1.2:
				return
			if (game.get("_picks") as Array).size() > 1 and _err_among(game, game.get("_picks")):
				return
			if not (game.get("_buttons") as Array).is_empty() and _err(game, [game.get("_buttons")[1 if str((game.get("_current") as Dictionary).get("correct", "")) == "yes" else 0]]):
				return
			_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))))
		"letter_detective":   # (the glass first, leaves aside, then the card or the spot)
			if bool(game.get("_busy")) or bool(game.get("_round_locked")):
				return
			for one: Dictionary in game.get("_cards"):
				if one["leaf"] != null:
					_tap_control(one["button"])
					return
			if game.call("_kind") != "spot" and _err_among(game, game.get("_cards")):
				return
			_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))))
		"wood_puzzle":   # (piece by piece; with S1_MISS first those of the other letter)
			if bool(game.get("_busy")) or bool(game.get("_round_locked")):
				return
			if OS.has_environment("S1_MISS") and int(game.get("_round_misses")) < int(OS.get_environment("S1_MISS")):
				for one: Dictionary in game.get("_pieces"):
					if not one["right"]:
						_tap_control(one["button"])
						return
			var next: Control = game.call("_choice_control", "")
			if next:
				_tap_control(next)
		"library_make":   # (pieces by their letters, then the child's own choice)
			if bool(game.get("_busy")) or (game.get("_pieces") as Array).is_empty():
				return
			if int(game.get("_wish")) >= 0:
				_tap_control(game.get("_pieces")[(int(game.get("_wish")) + 1) % 3]["button"])
			elif not bool(game.get("_round_locked")) and not _err_among(game, game.get("_pieces")):
				_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))))
		"wind_maze":   # (the arrows; with S1_MISS first to a wrong sign)
			if bool(game.get("_round_locked")) or bool(game.get("_flying")) or bool(game.call("_waiting_for_sound")):
				return
			var goal := str((game.get("_current") as Dictionary).get("correct", ""))
			if OS.has_environment("S1_MISS") and int(game.get("_round_misses")) < int(OS.get_environment("S1_MISS")):
				for one: Dictionary in game.get("_signs"):
					if str(one["id"]) != str((game.get("_current") as Dictionary).get("correct", "")):
						goal = str(one["id"])
			var dir: Vector2i = game.call("next_dir", goal)
			_tap_control(game.find_child("Wind%d%d" % [dir.x, dir.y], true, false))
		"letter_search":   # (the hero walks to the card that is touched)
			if bool(game.get("_round_locked")) or bool(game.get("_moving_on")) or int(game.get("_fetch")) >= 0 or _err_among(game, game.get("_here")):
				return
			_tap_control(game.call("_choice_control", str((game.get("_current") as Dictionary).get("correct", ""))))
		"boat_ghats", "bamboo_load", "boat_row", "light_boat":
			if want in ["boat_row", "light_boat"] and not bool(game.get("_waiting")):
				_tap_control(game.get("_paddle"))
				return
			if bool(game.get("_round_locked")) or game.get("_boat_busy") == true:
				return
			if _err_among(game, game.get({"boat_ghats": "_marks", "bamboo_load": "_heaps"}.get(want, "_gate"))):
				return
			for one: Dictionary in game.get({"boat_ghats": "_marks", "bamboo_load": "_heaps"}.get(want, "_gate")):
				if str(one["id"]) == str((game.get("_current") as Dictionary).get("correct", "")):
					_tap_control(one["button"])
					return
		"water_leaves":
			var leaves: Array = game.get("_leaves")
			for one: Dictionary in leaves:
				if one["busy"]:
					return
			if game.get("_part") == "pick" and not bool(game.get("_round_locked")) and _err_among(game, leaves):
				return
			for one: Dictionary in leaves:
				if (game.get("_part") == "meet" and not one["heard"] and float(game.get("_clock")) > 2.6) or (game.get("_part") == "pick" and not bool(game.get("_round_locked"))
						and str(one["id"]) == str((game.get("_current") as Dictionary).get("correct", ""))):
					_tap_control(one["button"])
					return
		"signs", "lost_signs":
			if bool(game.get("_round_locked")) and game.get("_part") != "meet":
				return
			var right := str((game.get("_current") as Dictionary).get("correct", ""))
			for plate: Dictionary in game.get("_plates"):
				if plate["busy"]:
					return
			if game.get("_part") != "meet" and _err_among(game, game.get("_plates")):
				return
			for plate: Dictionary in game.get("_plates"):
				if (game.get("_part") == "meet" and not plate["heard"]) or (game.get("_part") != "meet" and str(plate["id"]) == right):
					_tap_control(plate["button"])
					return
		"post_man":
			if bool(game.get("_posting")):
				if _still_enough(game):
					_tap_control((game.get("_boxes") as Array).filter(func(one: Dictionary) -> bool: return str(one["id"]) == str(game.get("_seal")))[0]["button"])
				return
			medals(game)
		"rail_ways":   # the board of the letter lays the way, then the train is let go
			if not bool(game.call("_free")) or bool(game.call("_waiting_for_sound")):
				return
			var marks: Array = game.get("_marks")
			var goal := str((game.get("_current") as Dictionary).get("correct", ""))
			var many := int(OS.get_environment("S1_MISS")) if OS.has_environment("S1_MISS") else 0
			var aim: int = marks.find_custom(func(one: Dictionary) -> bool: return (str(one["id"]) == goal) != (int(game.get("_round_misses")) < many))
			if int(game.get("_way")) != int(game.get("_ways")[aim]):
				_tap_control(marks[aim]["button"])
			elif float(game.get("_still")) > 0.8:
				_tap_control(game.get("_go_"))
		"memory":
			_pair_up(game)
		"check":
			if bool(game.get("_round_locked")) or (game.get("_items") as Array).is_empty():
				return
			# An answer before the sound has ended is a guess, and the game counts it as one.
			if str(game.get("_kind_now")) == "listen" and float(game.get("_clock")) - float(game.get("_sound_at")) < 2.0:
				return
			var k: int = (game.get("_item_ids") as Array).find(str((game.get("_current") as Dictionary).get("correct", "")))
			if _err(game, range((game.get("_items") as Array).size()).filter(func(n: int) -> bool: return n != k).map(func(n: int) -> Control: return game.get("_items")[n])):
				return
			if k >= 0:
				_tap_control(game.get("_items")[k])
