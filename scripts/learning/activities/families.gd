extends "res://scripts/learning/activities/medals.gd"
## হরফের পরিবার (level 1.9) - letters of one shape belong together: ب ت ث, ج ح خ, د ذ, ر ز, س ش, ص ض. On
## three signs stand the bare shapes; a letter comes down with its dots and wants to go home.
## Touched, it flies there, and its brothers and sisters show their dots beside it.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const LetterDots = preload("res://scripts/learning/activities/letter_dots.gd")
const HEADS := {"02_ba": ["02_ba", "03_ta", "04_tha"], "06_hha": ["05_jim", "06_hha", "07_kha"], "08_dal": ["08_dal", "09_dhal"], "10_ra": ["10_ra", "11_zay"], "12_sin": ["12_sin", "13_shin"], "14_sad": ["14_sad", "15_dad"]}
const VIEW := [Vector3(0.0, 2.7, 11.8), Vector3(0.0, 1.95, 0.0), 38.0]

## Level 1.16: the families of taa and ain too.
var wide: bool = false
var _heads: Dictionary = HEADS
var _guest: Node3D
var _guest_id: String = ""
var _come_list: Array[String] = []


func _ready() -> void:
	game_title = "হরফের পরিবার"
	if wide:
		_heads = HEADS.merged({"16_taa": ["16_taa", "17_zaa"], "18_ain": ["18_ain", "19_ghain"]})
	pool_override.assign(_heads.keys())
	many = 6
	choices = 3
	task_find = "হরফটা কোন পরিবারের?"
	skill = "visual"
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("dusk", 0.06)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	var span := Node3D.new()
	span.position = BridgeSpan.AT + Vector3(-1.4, 0.0, 0.0)
	place.add_child(span)
	BridgeSpan.build(place, span)
	_hero = place.call("add_hero", Vector3(-3.6, 0.2, 5.0), 0.7, 1.34)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.55, 0.2, 5.4), 2.1, 2.75)
	_doel.call("set_home", Vector2(1370, 640))
	_doel.set("bubble_offset", Vector2(-560, 165))   # (below: over her stand the letters)


func _make_question(count: int) -> Dictionary:
	if _come_list.is_empty():
		for head: String in _heads:
			_come_list.append_array(_heads[head])
		_come_list.shuffle()
	_guest_id = _come_list.pop_front()
	var right := ""
	for head: String in _heads:
		if (_heads[head] as Array).has(_guest_id):
			right = head
	var all := [right]
	var rest := _heads.keys()
	rest.shuffle()
	for head: String in rest:
		if all.size() < count and not all.has(head):
			all.append(head)
	all.shuffle()
	return {"correct": right, "choices": all}


## The letter itself is seen, not said: its name belongs to it, not to the family.
func _say_current() -> void:
	var wait: float = ListenManager.doel_voice_left()
	_sound_at = _clock + wait
	if ListenManager.play_letter_sound(_guest_id) and wait > 0.0 and not _letter_said:
		_open_at = _sound_at + QUICK_TAP
	_letter_said = true


func _heard_of(_i: int) -> String:
	return _guest_id


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	if not MissionSession.asked.is_empty():
		MissionSession.asked.pop_back()   # (a family was asked, not that letter)
	_retask(task_find)
	if _guest and is_instance_valid(_guest):
		_guest.queue_free()
	_guest = Node3D.new()
	_guest.position = Vector3(0.0, 5.4, 4.6)
	place.add_child(_guest)
	_guest.add_child(Letters3D.sign(stage, letter_text(_guest_id), 0.94))   # (on a plate: green on a green village is hard to see)
	create_tween().tween_property(_guest, "position:y", 2.52, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


## The bare shape.
func _glyph(id: String) -> String:
	return str((LetterDots.SHAPES[id] as Array)[0])


func _medal_size() -> float:
	return 1.20


func _spot(i: int, n: int) -> Transform3D:
	# (small and low enough that the letter which is asked, with its dots, has the room between them and the task)
	return Transform3D(Basis().scaled(Vector3.ONE * 0.86), Vector3((0.5 * (n - 1) - i) * 2.1 - 0.15, 0.06, 4.4))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sign_pole", Vector3.ZERO, 0.86, 0.0, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.18, 0.14)
	node.add_child(on)
	return on


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Clap", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var from := _guest.position
	var to := node.position + Vector3(0.0, 1.02, 0.5)
	var home := create_tween()
	home.tween_method(func(f: float) -> void:
		_guest.position = from.lerp(to, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)
		_guest.scale = Vector3.ONE * lerpf(1.0, 0.25, f), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	home.tween_callback(func() -> void:
		_guest.visible = false
		_show_family(str(_marks[i]["id"]), node)
		place.call("sparkle", to, 18))
	home.tween_interval(2.0)
	home.tween_callback(_round_done)


## The whole family with its dots over the sign.
func _show_family(head: String, node: Node3D) -> void:
	var all: Array = _heads[head]
	for k in all.size():
		var one := Node3D.new()
		one.position = Vector3((0.5 * (all.size() - 1) - k) * 0.98 + (0.55 if node.position.x < -1.0 else 0.0), 2.62, 0.3)   # (not before the face of the hero)
		node.add_child(one)
		one.add_child(Letters3D.sign(stage, letter_text(all[k]), 0.98 if all[k] == _guest_id else 0.76))   # (the one that came home is the largest)
		one.scale = Vector3.ONE * 0.05
		create_tween().tween_property(one, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.15 * k)
