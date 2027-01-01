extends "res://scripts/learning/activities/medals.gd"
## জোনাকির আলোর পথ (level 1.16) - on the canal by night three lily leaves float, before each a way of light: a dot, a short
## line, a long one. A letter's name is heard; how far it is drawn out says which way the firefly goes. The child takes
## it there with the finger (or touches the way). First three are shown; then the child does it; at the end two
## letters stand side by side and the one with the longer name is touched. What differs is the shape and the length of
## the ways, never only a colour. By the Qaida's page 5 (qaida_page.gd TABLES).

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Page = preload("res://scripts/learning/activities/qaida_page.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const Throne = preload("res://scripts/learning/stages/story_throne.gd")
const VIEW := [Vector3(0.0, 4.5, 9.8), Vector3(0.0, 2.05, -1.2), 45.0]
const PADS := [Vector3(2.55, 0.0, 0.2), Vector3(0.05, 0.0, 0.2), Vector3(-2.95, 0.0, 0.2)]   # from the right: no pull, a little, much
const LONG := [0.0, 0.95, 2.35]
const WAITS := Vector3(0.0, 1.9, 4.0)      # where the firefly waits for the finger
const SHOWN: Array[String] = ["01_alif", "02_ba", "24_mim"]
const COMPARE := [["01_alif", "24_mim"], ["02_ba", "05_jim"], ["29_hamza", "21_qaf"], ["03_ta", "12_sin"]]
const WAYS := 5                            # rounds with the firefly; the others compare

var _fly: Node3D
var _gesture: Control
var _guest: String = ""
var _guests: Array[String] = []
var _pairs: Array = []
var _card: Node3D
var _lit: Array[float] = [0.0, 0.0, 0.0]   # how much of each way shines
var _showing: bool = true
var _busy: bool = false


func _ready() -> void:
	game_title = "জোনাকির আলোর পথ"
	lit = true
	many = WAYS + 3
	task_find = "শুনে আলোর পথ বাছো"
	asks = {"pull": ""}                    # (nothing here is a mark for knowing the letter)
	for how in 3:
		var some: Array = (Page.TABLES["tan"][how][2] as Array).filter(func(id: String) -> bool: return not SHOWN.has(id))
		some.shuffle()
		some.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		_guests.append_array(some.slice(0, [1, 2, 2][how]))
	_guests.shuffle()
	_pairs = COMPARE.duplicate(true)
	_pairs.shuffle()
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("night", 1.0)
	place.call("send_away", "butterfly")
	place.get("boat").visible = false
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-4.2, 0.2, 4.4), 0.9, 1.30)
	for pad: Vector3 in PADS:
		place.call("put", "lotus_leaf", pad + Vector3(0.0, Canal.WATER_Y + 0.02, 0.0), 0.95, pad.x, place)
	place.call("add_glows", [Vector3(-5.4, 1.4, 2.6), Vector3(5.6, 1.8, 2.2), Vector3(-6.2, 2.4, -2.0), Vector3(6.4, 2.6, -2.6), Vector3(2.0, 2.8, -3.6)], 0.34)
	_fly = place.call("add_glows", [Vector3.ZERO], 0.85)
	_fly.position = WAITS
	_gesture = GestureLayer.new()
	_gesture.size = BASE_SIZE


func _build_header() -> void:
	super._build_header()
	_root.add_child(_gesture)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(5.0, 0.2, 4.5), 2.1, 2.75)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1370, 790))
	_doel.set("bubble_offset", Vector2(-190, -200))


func _medal_size() -> float:
	return 1.25


# The three ways ----------------------------------------------------------------

## Where a way begins and ends (it runs from the right to the left, as one reads).
func _way(k: int, f: float) -> Vector3:
	var middle: Vector3 = PADS[k]
	return middle + Vector3(float(LONG[k]) * (0.5 - f), 0.62, 0.35)


func _compares() -> bool:
	return _round > WAYS


func _spot(i: int, _n: int) -> Transform3D:
	if _compares():
		return Transform3D(Basis.from_euler(Vector3(-0.28, 0.0, 0.0)), Vector3(1.75 if i == 0 else -1.75, 1.95, 0.8))
	return Transform3D(Basis(), PADS[i] + Vector3(0.0, 0.62, 0.35))


## A way is no letter: only its place, for the finger.
func medal(id: String, size_: float, on: Node3D) -> Node3D:
	if _compares():
		return super.medal(id, size_, on)
	var face := Node3D.new()
	face.name = "Face"
	on.add_child(face)
	return face


func _come(i: int) -> void:
	if _compares():
		super._come(i)


## First it is shown, once for each way.
func _next_round() -> void:
	if not _showing:
		super._next_round()
		return
	_retask("দেখো আর শোনো")
	_doel.call("say", "gw_show", "", 7.0)
	await get_tree().create_timer(1.2).timeout
	for k in 3:
		if not is_inside_tree():
			return
		_stand_card(SHOWN[k])
		await get_tree().create_timer(0.7).timeout
		while is_inside_tree() and VoiceLinesScript.is_playing() and k == 0:
			await get_tree().process_frame
		if not is_inside_tree():
			return
		ListenManager.play_letter_sound(SHOWN[k])
		await _fly_along(k)
	if not is_inside_tree():
		return
	_showing = false
	_doel.call("say", "gw_start", "", 4.0)
	_retask(task_find)
	super._next_round()


func _fly_along(k: int) -> void:
	var from := _fly.position
	var to := create_tween()
	to.tween_method(func(f: float) -> void: _fly.position = from.lerp(_way(k, 0.0), f) + Vector3(0.0, 0.7 * sin(PI * f), 0.0), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	to.tween_method(func(f: float) -> void:
		_lit[k] = maxf(0.02, f)
		_fly.position = _way(k, f), 0.0, 1.0, [0.25, 0.6, 1.4][k])
	to.tween_interval(0.7)
	to.tween_method(func(f: float) -> void:
		_lit[k] = f
		_fly.position = _way(k, 1.0).lerp(WAITS, 1.0 - f), 1.0, 0.0, 0.5)
	await to.finished


## The letter whose name is heard.
func _stand_card(id: String) -> void:
	if is_instance_valid(_card):
		_card.queue_free()
	_card = null
	if id.is_empty():
		return
	_card = Node3D.new()
	_card.position = Vector3(0.0, 2.75, -0.8)
	_card.rotation.x = -0.24
	place.add_child(_card)
	super.medal(id, 1.42, _card)
	_card.scale = Vector3.ONE * 0.1
	create_tween().tween_property(_card, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_question(_count: int) -> Dictionary:
	if _compares():
		var two: Array = (_pairs[(_round - WAYS - 1) % _pairs.size()] as Array).duplicate()
		var longer := str(two[1])
		two.shuffle()
		return {"correct": longer, "choices": two}
	_guest = _guests[(_round - 1) % _guests.size()]
	return {"correct": str(Page._pull_of(_guest)), "choices": ["0", "1", "2"]}


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_busy = false
	_lit = [0.0, 0.0, 0.0]
	if _compares():
		_stand_card("")
		_fly.position = Vector3(0.0, 3.0, 0.4)
		_retask("কোনটার নাম বেশি টেনে বলে?")
		_doel.call("say", "gw_more", "", 4.2)
		return
	_stand_card(_guest)
	_take_it()


func _say_current() -> void:
	_name_hint.visible = false
	var wait: float = ListenManager.doel_voice_left()
	_sound_at = _clock + wait
	if not _compares():
		if ListenManager.play_letter_sound(_guest):
			_open_at = _sound_at + QUICK_TAP
		return
	_open_at = _sound_at + 2.6             # (both names first)
	_say_both(_round)


func _say_both(round_: int) -> void:
	await ListenManager.speech.quiet()
	for i in 2:
		if not is_inside_tree() or _round != round_ or _round_locked or i >= _marks.size():
			return
		ListenManager.play_letter_sound(str(_marks[i]["id"]))
		var node: Node3D = _marks[i]["node"]
		var beat := create_tween()
		beat.tween_property(node, "scale", Vector3.ONE * 1.14, 0.2)
		beat.tween_property(node, "scale", Vector3.ONE, 0.4)
		while is_inside_tree() and ListenManager.is_letter_playing():
			await get_tree().process_frame
		if is_inside_tree():
			await get_tree().create_timer(0.3).timeout


func _too_early() -> bool:
	return _waiting_for_sound()


## The firefly waits for the finger.
func _take_it() -> void:
	_fly.position = WAITS
	_root.move_child(_gesture, -1)
	var goals := func() -> Array[Rect2]:
		var out: Array[Rect2] = []
		for one in _marks:
			out.append(Rect2((one["button"] as Button).position, (one["button"] as Button).size))
		return out
	_gesture.call("start_aim", func() -> Vector2: return stage.call("project", _fly.position), goals, func(k: int) -> void:
		if k < 0:
			create_tween().tween_property(_fly, "position", WAITS, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_take_it.call_deferred()
		elif _busy or _round_locked or _too_early():
			_take_it.call_deferred()
		else:
			_pick(k), func(at: Vector2) -> void:
			_still = 0.0
			_fly.position = stage.call("before", at, 7.4))


func _good(i: int) -> void:
	_busy = true
	_gesture.call("stop")
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	if _compares():
		var node: Node3D = _marks[i]["node"]
		var beat := create_tween()
		beat.tween_property(node, "scale", Vector3.ONE * 1.2, 0.2)
		beat.tween_property(node, "scale", Vector3.ONE, 0.3)
		beat.tween_interval(1.4)
		beat.tween_callback(_round_done)
		return
	ListenManager.play_letter_sound(_guest)
	var from := _fly.position
	var go := create_tween()
	go.tween_method(func(f: float) -> void: _fly.position = from.lerp(_way(i, 0.0), f), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_SINE)
	go.tween_method(func(f: float) -> void:
		_lit[i] = maxf(0.02, f)
		_fly.position = _way(i, f), 0.0, 1.0, [0.25, 0.6, 1.4][i])
	go.tween_callback(func() -> void:
		var bloom := place.call("part", "lotus", place.call("plain"), PADS[i] + Vector3(-0.9 + 0.45 * _round, Canal.WATER_Y + 0.03, 0.95), place, "res://assets/premium/fishing/") as Node3D
		bloom.scale = Vector3.ONE * 0.1
		create_tween().tween_property(bloom, "scale", Vector3.ONE * 0.62, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		place.call("sparkle", PADS[i] + Vector3(0.0, 0.8, 0.5), 18)
		place.call("ring", PADS[i], 1.8, 1.4))
	go.tween_interval(1.2)
	go.tween_callback(_round_done)


## What is heard once more when it was right (medals does it for a letter's own mark).
func _heard_of(i: int) -> String:
	return _guest if not _compares() else str(_marks[i]["id"])


## Back it flies; after two misses the right way is drawn before the child's eyes.
func _bad(i: int) -> void:
	if _compares():
		super._bad(i)
		return
	create_tween().tween_property(_fly, "position", WAITS, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _round_misses >= help_after():
		var k := int(str(_current["correct"]))
		var show := create_tween()
		show.tween_interval(0.8)
		show.tween_method(func(f: float) -> void: _lit[k] = maxf(0.02, f), 0.0, 1.0, [0.3, 0.7, 1.6][k])
	_take_it.call_deferred()


func _process(delta: float) -> void:
	super._process(delta)
	if _compares():
		return
	for i in _marks.size():
		if i >= 3:
			return
		var a: Vector2 = stage.call("project", _way(i, 0.0))
		var b: Vector2 = stage.call("project", _way(i, 1.0))
		var button: Button = _marks[i]["button"]
		button.size = Vector2(maxf(230.0, absf(a.x - b.x) + 90.0), 210.0)
		button.position = (a + b) * 0.5 - button.size * 0.5 + Vector2(0.0, 24.0)


func _teaches_itself() -> bool:
	return true


## The ways lie pale over the leaves; what the firefly has drawn shines.
func _draw_hand(ci: Control, t: float) -> void:
	if _compares():
		return
	for k in 3:
		var a: Vector2 = stage.call("project", _way(k, 0.0))
		var b: Vector2 = stage.call("project", _way(k, 1.0))
		if k == 0:
			SmallShapes.circle(ci, a, 15.0, Color(1.0, 0.93, 0.62, 0.55))
			ci.draw_arc(a, 24.0, 0.0, TAU, 40, Color(1.0, 0.93, 0.62, 0.7), 4.0, true)
		else:
			ci.draw_dashed_line(a, b, Color(1.0, 0.93, 0.62, 0.95), 12.0, 20.0, true, true)
			for p: Vector2 in [a, b]:
				SmallShapes.circle(ci, p, 11.0, Color(1.0, 0.93, 0.62, 0.9))
		if _lit[k] > 0.0:
			Throne.light_line(ci, a, a.lerp(b, _lit[k]), t)
