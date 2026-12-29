extends "res://scripts/learning/activities/medals.gd"
## ছোট্ট ডাকপিয়ন (level 1.13) - the post counter beside the station. An empty envelope lies on the table and big
## wooden stamps stand behind it, each with a letter: the one that is heard is touched, it comes down, thump, and its
## letter stands on the envelope. Then the envelope goes with the finger into the red box of the same letter. The last
## envelope is stamped already and nothing is said: only looking finds its box. A wrong box after a right stamp is a
## slip, not a mistake; in the last round it is an answer. The letters of this post are the village's own play and have
## nothing to do with the letter of the true story.

const Train = preload("res://scripts/learning/activities/train_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VIEW := [Vector3(-0.35, 3.7, 16.0), Vector3(-0.35, 1.0, 8.6), 42.0]
const TOP := 0.72
const TABLE := Vector3(-2.25, 0.0, 9.3)
const PAPER := Vector3(-2.25, TOP + 0.02, 10.0)
const BOXES: Array[float] = [0.95, 2.35, 3.75]
const BOX_Z := 9.0

## Letters that join in the third round.
var beside: Array = []
var _boxes: Array[Dictionary] = []     # {id, node, button}
var _paper: Node3D                     # the envelope of this round
var _flap: Node3D
var _gesture: Control
var _posting: bool = false             # the envelope waits for its box
var _seal: String = ""                 # the letter on it


func _ready() -> void:
	game_title = "ছোট্ট ডাকপিয়ন"
	many = 4
	task_find = "শুনে সিল বসাও"
	super._ready()


func _make_place() -> void:
	Train.bare = Rect2(-6.4, 5.0, 13.0, 9.0)
	place = Train.build(stage)
	Train.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	TrainSet.build(place, Vector3(3.4, 0.0, 0.0), ["car_coach_red", "car_coach_blue", "car_coach_red", "car_flowers"])
	var table := place.call("put", "low_table", TABLE, 1.0, 0.0, place) as Node3D
	table.scale = Vector3(2.75, TOP / 0.81, 2.75)
	Train.tint(table, Color(0.66, 0.90, 0.84))
	place.call("shade", table, 1.9)
	place.call("put", "post_rack", Vector3(-5.9, 0.0, 6.9), 1.0, 0.35, place)
	place.call("put", "post_bag", Vector3(4.75, 0.0, 10.3), 0.8, -0.4, place)
	_hero = place.call("add_hero", Vector3(-4.85, 0.0, 8.7), 0.55, 1.20)
	for k in 3:
		_boxes.append(_make_box(BOXES[k]))
	_gesture = GestureLayer.new()
	_gesture.size = BASE_SIZE


func _build_header() -> void:
	super._build_header()
	_root.add_child(_gesture)


func _make_box(x: float) -> Dictionary:
	var node := Node3D.new()
	node.position = Vector3(x, 0.0, BOX_Z)
	place.add_child(node)
	place.call("put", "post_box", Vector3.ZERO, 1.04, 0.0, node)
	place.call("shade", node, 1.5)
	node.visible = false
	return {"id": "", "node": node, "face": null, "button": null}


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(-0.35, TOP, 9.9), 1.7, 2.7)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 800))
	_doel.set("bubble_offset", Vector2(-160, -20))


func _medal_size() -> float:
	return 0.72


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3(TABLE.x + (i - 0.5 * (n - 1)) * (1.75 if n == 2 else 1.34), TOP, 8.95))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "post_stamp", Vector3.ZERO, 1.05, 0.0, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 0.42, 0.28)
	node.add_child(on)
	return on


func _is_last() -> bool:
	return _round == rounds_total


## Two letters, then a third joins them; the last envelope brings one of all three.
func _make_question(_count: int) -> Dictionary:
	var asked := super._make_question(2)
	var all: Array[String] = _pool.duplicate()
	if _round >= 3:
		all.append_array(beside)
	all.shuffle()
	asked["choices"] = all
	return asked


func _start_round(question: Dictionary) -> void:
	_still = 0.0
	_posting = false
	_seal = ""
	var ids: Array = question["choices"]
	skill = Mastery.SKILL_VISUAL if _is_last() else Mastery.SKILL_AUDIO
	_set_boxes(ids)
	_new_paper()
	if not _is_last():
		_set_marks(ids)
		_retask(task_find)
		return
	_set_marks([])
	_retask("একই হরফের বাক্স খোঁজো")
	_seal = str(question["correct"])
	_print_seal(_seal)
	(_flap.get_parent() as Node3D).position.x -= 4.0
	create_tween().tween_property(_paper, "position:x", PAPER.x, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flap.rotation.x = 0.0
	_doel.call("say", "post_same", "", 4.0)
	get_tree().create_timer(0.8).timeout.connect(_wait_for_box)


## (The last envelope: its letter is seen, not said.)
func _say_current() -> void:
	if _is_last():
		_name_hint.visible = false
		_sound_at = _clock
		_open_at = _clock + 0.6
		return
	super._say_current()


func _set_boxes(ids: Array) -> void:
	var sorted := ids.duplicate()
	sorted.sort()
	for k in _boxes.size():
		var box := _boxes[k]
		if k >= sorted.size() or str(box["id"]) == str(sorted[k]):
			continue
		if box["face"]:
			(box["face"] as Node3D).queue_free()
		if box["button"]:
			(box["button"] as Button).queue_free()
		var node: Node3D = box["node"]
		var on := Node3D.new()
		on.position = Vector3(0.0, 0.78, 0.44)
		node.add_child(on)
		box["id"] = str(sorted[k])
		box["face"] = on
		medal(str(sorted[k]), 0.78, on)
		box["button"] = clear_button(_drop_in.bind(k))
		if not node.visible:
			node.visible = true
			node.scale = Vector3.ONE * 0.1
			create_tween().tween_property(node, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A fresh envelope, open.
func _new_paper() -> void:
	if is_instance_valid(_paper):
		_paper.queue_free()
	_paper = Node3D.new()
	_paper.position = PAPER
	_paper.rotation.x = 0.16
	place.add_child(_paper)
	place.call("put", "envelope", Vector3.ZERO, 1.25, 0.0, _paper)
	_flap = Node3D.new()
	_flap.position = Vector3(0.0, 0.035, -0.5)
	_flap.rotation.x = -PI * 0.86
	_paper.add_child(_flap)
	place.call("put", "envelope_flap", Vector3.ZERO, 1.25, 0.0, _flap)
	_paper.scale = Vector3.ONE * 0.3
	create_tween().tween_property(_paper, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The letter on the envelope: a golden ring with the print in it, lying.
func _print_seal(id: String) -> void:
	var lay := Node3D.new()
	lay.position = Vector3(0.0, 0.052, 0.10)
	lay.rotation.x = -PI * 0.5
	_paper.add_child(lay)
	var face := Node3D.new()
	face.rotation.x = PI * 0.5
	lay.add_child(face)
	(place.call("put", "leaf_medal", Vector3.ZERO, 0.62, 0.0, face) as Node3D).scale = Vector3(0.62, 0.16, 0.62)
	var print_ := Letters3D.letter(letter_text(id), Vector2(0.54, 0.48))
	print_.scale.z = 0.16
	print_.position.z = 0.028
	lay.add_child(print_)


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	_seal = str(_marks[i]["id"])
	for k in _marks.size():
		_marks[k]["busy"] = true
	var from := node.position
	var over := PAPER + Vector3(0.0, 1.15, 0.10)
	var press := create_tween()
	press.tween_method(func(f: float) -> void: node.position = from.lerp(over, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	press.parallel().tween_property(_flap, "rotation:x", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	press.tween_property(node, "position:y", PAPER.y + 0.05, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	press.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		TrainSet.sound("clank")
		_print_seal(_seal)
		place.call("puff", PAPER + Vector3(0.5, 0.05, 0.3), Vector3(0.8, 0.2, 0.3), 0.3, 0.7, Color(1, 0.96, 0.86, 0.7))
		place.call("puff", PAPER + Vector3(-0.5, 0.05, 0.3), Vector3(-0.8, 0.2, 0.3), 0.3, 0.7, Color(1, 0.96, 0.86, 0.7))
		stage.call("act", _hero, "Clap", 1.0))
	press.tween_interval(0.16)
	press.tween_property(node, "position", over, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	press.tween_method(func(f: float) -> void: node.position = over.lerp(from, f) + Vector3(0.0, 0.3 * sin(PI * f), 0.0), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	press.tween_interval(0.25)
	press.tween_callback(func() -> void:
		_doel.call("say", "post_box", "", 2.6)
		_retask("একই হরফের বাক্সে দাও")
		_wait_for_box())


func _paper_at() -> Vector2:
	return stage.call("project", _paper.position + Vector3(0.0, 0.1, 0.0))


## The envelope goes with the finger; a touch on a box posts it too.
func _wait_for_box() -> void:
	if not is_inside_tree():
		return
	_posting = true
	_still = 0.0
	_root.move_child(_gesture, -1)
	_gesture.call("start_aim", _paper_at, _box_rects, func(k: int) -> void:
		if k >= 0:
			_drop_in(k)
		else:
			_glide_home(), func(at: Vector2) -> void:
			_still = 0.0
			var p: Vector3 = stage.call("before", at, 7.0)
			_paper.position = p
			_paper.rotation.x = 0.9)


func _box_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for box in _boxes:
		if box["button"]:
			out.append(Rect2((box["button"] as Button).position, (box["button"] as Button).size))
	return out


func _glide_home() -> void:
	var back := create_tween()
	back.tween_property(_paper, "position", PAPER, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	back.parallel().tween_property(_paper, "rotation:x", 0.16, 0.35)
	back.tween_callback(_wait_for_box)


func _drop_in(k: int) -> void:
	if not _posting:
		if not _is_last() and not _round_locked:   # (a box before the stamp: hear once more what is wanted)
			_still = 0.0
		return
	var box := _boxes[k]
	var right := str(box["id"]) == _seal
	_posting = false
	_gesture.call("stop")
	if _is_last() and not _round_locked:
		right = _answer(str(box["id"]))
	if not right:
		var node: Node3D = box["node"]
		var no := create_tween()
		for a: float in [0.09, -0.08, 0.05, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.1)
		if not _is_last():
			_doel.call("say", "post_box", "", 2.6)
		_glide_home()
		return
	var from := _paper.position
	var slot := (box["node"] as Node3D).position + Vector3(0.0, 1.30, 0.50)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void: _paper.position = from.lerp(slot, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.4 * sin(PI * f)), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	fly.parallel().tween_property(_paper, "scale", Vector3.ONE * 0.36, 0.55)
	fly.parallel().tween_property(_paper, "rotation:x", 0.1, 0.55)
	fly.tween_property(_paper, "position:z", BOX_Z, 0.25)
	fly.tween_callback(func() -> void:
		_paper.visible = false
		AudioManager.play_coin_sound()
		ListenManager.play_letter_sound(_seal)
		place.call("sparkle", slot + Vector3(0.0, 0.2, 0.2), 20)
		stage.call("act", _hero, "Celebrate", 1.4)
		stage.call("act", _doel3d, "WingCelebrate", 1.2))
	var node: Node3D = box["node"]
	fly.tween_property(node, "scale", Vector3(1.08, 0.92, 1.08), 0.12)
	fly.tween_property(node, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fly.tween_interval(1.0)
	fly.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	for box in _boxes:
		if box["button"]:
			var c: Vector2 = stage.call("project", (box["node"] as Node3D).position + Vector3(0.0, 0.9, 0.3))
			(box["button"] as Button).size = Vector2(196, 300)
			(box["button"] as Button).position = c - Vector2(98, 160)


func _choice_control(letter_id: String) -> Control:
	if _is_last():
		for box in _boxes:
			if str(box["id"]) == letter_id:
				return box["button"]
	return super._choice_control(letter_id)


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _posting:
		var at: Vector2 = _paper_at()
		var f := fmod(t * 0.7, 1.0)
		ci.draw_arc(at, 60.0 + 40.0 * f, 0.0, TAU, 40, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 7.0, true)
		if _still > 2.6 and not _is_last():
			for box in _boxes:
				if str(box["id"]) == _seal:
					var to: Vector2 = (box["button"] as Button).position + (box["button"] as Button).size * 0.5
					HandArt.draw(ci, at.lerp(to, smoothstep(0.0, 0.8, fmod(t * 0.5, 1.0))) + Vector2(8, 20), 1.0, 1.0, 0.0)
	elif _round == 1 and not _round_locked and _still > 3.4 and not _marks.is_empty() and not _marks[0]["busy"]:
		for k in _marks.size():
			var b: Button = _marks[k]["button"]
			HandArt.draw_ripple(ci, b.position + b.size * 0.5, fmod(t * 0.9, 1.0), 1.4)
