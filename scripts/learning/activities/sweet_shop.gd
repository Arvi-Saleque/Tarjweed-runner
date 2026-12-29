extends "res://scripts/learning/activities/medals.gd"
## নিজের দোকান চালাই (level 1.14) - the child stands behind the counter of the sweet stall and looks out at the fair. A
## customer comes with a card: the letter on it is matched by sight, or there is no card and it is heard. The jar
## with that letter fills the box, and the child hands the box over. No money and no prices.
##
## `turns`: for each customer [who, the letters it may ask for, all the jars, "see" or "hear"].

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VIEW := [Vector3(0.0, 2.75, 10.4), Vector3(0.0, 1.35, 2.0), 40.0]
const STALL := Vector3(0.0, 0.0, 3.0)
const SHELF := 0.44                    # the low shelf before the child
const JARS_Z := 5.35
const BOX := Vector3(2.15, SHELF, 5.5)
const STAND := Vector3(0.75, 0.0, 1.25)
const SWEETS: Array[Color] = [Color("FF9E29"), Color("F54D61"), Color("6BC266"), Color("FFF6E0")]

var turns: Array = []
const HIGH := {"visitor_child": 0.62, "student_girl": 0.50}   # (a small one stands on a step: the sweets must not hide it)
var _floor: float = 0.2
var _life: Node3D
var _guest: Dictionary = {}
var _card: Node3D
var _box: Node3D
var _lid: Node3D
var _gesture: Control
var _giving: bool = false


func _ready() -> void:
	game_title = "নিজের দোকান"
	many = 4
	choices = 3
	task_find = "শুনে বয়াম ছোঁও"
	super._ready()


func _turn() -> Array:
	return turns[_round - 1] if _round >= 1 and _round <= turns.size() else []


func _by_sight() -> bool:
	return _turn().size() > 3 and str(_turn()[3]) == "see"


func _make_place() -> void:
	Fair.bare = Rect2(-6.0, -2.4, 12.0, 11.0)
	place = Fair.build(stage)
	Fair.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("put", "sweet_stall", STALL, 1.0, PI, place)
	var shelf := place.call("put", "low_table", Vector3(0.0, 0.0, 5.45), 1.0, 0.0, place) as Node3D
	shelf.scale = Vector3(4.4, SHELF / 0.81, 1.5)
	Fair.tint(shelf, Color(1.0, 0.84, 0.76))
	_life = place.get("life")
	_gesture = GestureLayer.new()
	_gesture.size = BASE_SIZE


func _build_header() -> void:
	super._build_header()
	_root.add_child(_gesture)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.15, SHELF, 5.6), 1.6, 2.7)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1390, 650))
	_doel.set("bubble_offset", Vector2(-120, -120))


func _medal_size() -> float:
	return 0.58


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3(-0.95 + (0.5 * (n - 1) - i) * 1.18, SHELF, JARS_Z))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	place.call("put", "sweet_jar", Vector3.ZERO, 1.28, 0.5 * i + _round, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 0.40, 0.37)
	node.add_child(on)
	return on


func _make_question(count: int) -> Dictionary:
	var turn := _turn()
	if turn.is_empty():
		return super._make_question(count)
	var ids: Array[String] = []
	ids.assign(turn[2])
	ids.shuffle()
	return {"correct": str((turn[1] as Array).pick_random()), "choices": ids}


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_giving = false
	_new_box()
	_guest_comes(str(question["correct"]))
	var sight := _by_sight()
	skill = Mastery.SKILL_VISUAL if sight else Mastery.SKILL_AUDIO
	_retask("কার্ড দেখে বয়াম ছোঁও" if sight else task_find)
	if _round > 1:
		_doel.call("say", "ss_see" if sight else "ss_hear", "", 3.4)


## (Matching by sight: the name would be the answer; it is heard when it was right.)
func _say_current() -> void:
	if _by_sight():
		_name_hint.visible = false
		_sound_at = _clock
		_open_at = _clock + 0.8
		return
	super._say_current()


func _guest_comes(id: String) -> void:
	var who := str(_turn()[0]) if not _turn().is_empty() else "visitor_child"
	_floor = HIGH.get(who, 0.2)
	_guest = _life.call("add", who, Vector3(7.5, _floor, STAND.z), "stay", {"yaw": -PI * 0.5, "size": 1.40, "clips": ["look", "idle"], "near": 0.0})
	_life.call("ready_up")
	_walk(7.5, STAND.x, 1.7, func() -> void:
		_guest["yaw"] = 0.0
		_life.call("play", _guest, "wave")
		_guest["wait"] = 1.6)
	if _by_sight():
		_card = Letters3D.sign(stage, letter_text(id), 0.1)
		_card.position = STAND + Vector3(1.35, 1.75, 0.35)
		place.add_child(_card)
		create_tween().tween_property(_card, "scale", Vector3.ONE * 1.15, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(1.5)


func _walk(from: float, to: float, seconds: float, then: Callable) -> void:
	var one := _guest
	var high := _floor
	one["yaw"] = PI * 0.5 if to > from else -PI * 0.5
	_life.call("play", one, "walk")
	one["wait"] = 99.0
	var go := create_tween()
	go.tween_method(func(x: float) -> void: one["pos"] = Vector3(x, high, STAND.z), from, to, seconds)
	go.tween_callback(then)


func _new_box() -> void:
	if is_instance_valid(_box):
		_box.queue_free()
	_box = Node3D.new()
	_box.position = BOX
	place.add_child(_box)
	place.call("put", "sweet_box", Vector3.ZERO, 0.78, 0.0, _box)
	_lid = Node3D.new()
	_lid.position = Vector3(0.0, 0.18, -0.62)
	_lid.rotation.x = 1.15
	_box.add_child(_lid)
	place.call("put", "sweet_lid", Vector3.ZERO, 0.78, 0.0, _lid)
	_box.scale = Vector3.ONE * 0.2
	create_tween().tween_property(_box, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The jar leans over the box, sweets fall in, the lid closes with the letter as its seal.
func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var id := str(_marks[i]["id"])
	for one in _marks:
		one["busy"] = true
	var from := node.position
	var over := BOX + Vector3(-0.62, 0.95, 0.0)
	var pour := create_tween()
	pour.tween_method(func(f: float) -> void:
		node.position = from.lerp(over, f) + Vector3(0.0, 0.3 * sin(PI * f), 0.0)
		node.rotation.z = -1.1 * smoothstep(0.6, 1.0, f), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	for k in 7:
		pour.tween_callback(func() -> void: place.call("_drop", over + Vector3(0.45, 0.25, 0.1), Vector3(0.5 + 0.2 * randf(), 0.2, 0.0), 0.45, 0.085, SWEETS[(k + i) % 4]))
		pour.tween_interval(0.07)
	pour.tween_method(func(f: float) -> void:
		node.position = over.lerp(from, f)
		node.rotation.z = -1.1 * (1.0 - smoothstep(0.0, 0.5, f)), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	pour.tween_callback(func() -> void:
		var on := Node3D.new()
		on.position.y = 0.09
		on.rotation.x = -PI * 0.5
		_lid.add_child(on)
		medal(id, 0.52, on))
	pour.tween_property(_lid, "position", Vector3(0.0, 0.34, 0.0), 0.35).set_trans(Tween.TRANS_SINE)
	pour.parallel().tween_property(_lid, "rotation:x", 0.0, 0.35)
	pour.tween_callback(func() -> void:
		AudioManager.play_coin_sound()
		_doel.call("say", "ss_give", "", 2.0)
		_retask("বাক্সটা দাও")
		_hand_over())


func _hand_over() -> void:
	if not is_inside_tree():
		return
	_giving = true
	_still = 0.0
	_root.move_child(_gesture, -1)
	var goal := func() -> Rect2:
		var c: Vector2 = stage.call("project", STAND + Vector3(0.0, 1.0, 0.0))
		return Rect2(c - Vector2(150, 190), Vector2(300, 380))
	var follow := func(at: Vector2) -> void:
		_still = 0.0
		_box.position = stage.call("before", at, 5.6)
	_gesture.call("start_drag", func() -> Vector2: return stage.call("project", _box.position + Vector3(0.0, 0.2, 0.0)), goal, _given, follow)


func _given() -> void:
	_giving = false
	var from := _box.position
	var to := STAND + Vector3(0.0, 0.98, 0.42)
	var box := _box
	var guest := _guest
	var give := create_tween()
	give.tween_method(func(f: float) -> void: box.position = from.lerp(to, f) + Vector3(0.0, 0.4 * sin(PI * f), 0.0), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	give.parallel().tween_property(box, "scale", Vector3.ONE * 0.62, 0.45)
	give.tween_callback(func() -> void:
		AudioManager.play_coin_sound()
		place.call("sparkle", to + Vector3(0.0, 0.5, 0.2), 20)
		_life.call("play", guest, "wave")
		guest["wait"] = 1.4
		stage.call("act", _doel3d, "WingCelebrate", 1.2)
		if is_instance_valid(_card):
			_card.queue_free()
		_star())
	give.tween_interval(1.1)
	give.tween_callback(func() -> void:
		_walk(STAND.x, -7.6, 1.8, func() -> void:
			guest["pos"] = Vector3(-60.0, 0.0, 0.0)
			box.queue_free())
		create_tween().tween_property(box, "position:x", -7.6, 1.8).from(STAND.x))
	give.tween_interval(0.9)
	give.tween_callback(func() -> void:
		_box = null
		_round_done())


## One golden star more over the counter.
func _star() -> void:
	var star := place.call("put", "gold_star", Vector3(-2.0 + 0.62 * _round, 2.36, 4.5), 0.1, 0.0, place) as Node3D
	Fair.bright(star, 1.0)
	create_tween().tween_property(star, "scale", Vector3.ONE * 0.85, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _giving:
		return   # (the gesture layer shows its own hand)
	if _round == 1 and not _round_locked and _still > 3.6 and not _marks.is_empty() and not _marks[0]["busy"]:
		for one in _marks:
			var button: Button = one["button"]
			HandArt.draw_ripple(ci, button.position + button.size * 0.5, fmod(t * 0.9, 1.0), 1.3)
