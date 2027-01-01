extends "res://scripts/learning/activities/boat_row.gd"
## আলোর নৌকা (level 1.16) - the child rows down the canal by night, a lantern on its boat. Four times three letters float
## before it, and what is asked is not a name but how it is said: with much pull, with a little, with none (the Qaida's
## page 5). The right one opens the way, a stroke of the paddle pushes the boat on, and one firefly more comes along,
## until they all bring it to the landing of lights.

const Page = preload("res://scripts/learning/activities/qaida_page.gd")
const Lamps = preload("res://scripts/learning/activities/lamps.gd")
const ORDER: Array[int] = [2, 0, 1, 2]     # what is asked, one after the other

var _friends: Node3D
var _friend_spots: Array[Vector3] = []
var _used: Array[String] = []


func _ready() -> void:
	gates = [-12.0, -7.2, -2.4, 2.2]
	dusk = 1.0
	high = 3.2
	aim = 1.55
	asks = {"pull": ""}
	super._ready()
	game_title = "আলোর নৌকা"


func _build_scene() -> void:
	super._build_scene()
	place.call("night", 1.0)
	place.call("send_away", "butterfly")
	# The landing of lights, lanterns on the banks, a lamp on the bow.
	for at: Vector3 in [Vector3(2.2, 0.2, 4.0), Vector3(5.4, 0.2, 4.0), Vector3(-6.4, 0.2, 4.2), Vector3(-1.6, 0.2, -6.6), Vector3(7.8, 0.2, -6.4)]:
		Lamps.burn(Lamps.lantern(place, at, 1.25), 1.0)
	place.call("put", "lamp_glass", Vector3(0.0, 0.62, -1.62), 0.62, 0.0, _boat)
	place.call("add_glow", Vector3(0.0, 0.95, -1.62), Vector2(2.4, 2.4), Color(1.0, 0.76, 0.36, 0.9), false, _boat)
	place.call("add_glows", [Vector3(-14.0, 1.6, 2.8), Vector3(-9.0, 2.2, -5.6), Vector3(-4.6, 1.4, 3.2), Vector3(0.6, 2.0, -5.8), Vector3(4.6, 1.8, 2.8)], 0.34)
	_friends = Node3D.new()
	_boat.add_child(_friends)


func _build_header() -> void:
	super._build_header()
	(func() -> void: _doel.call("set_home", Vector2(300, 945))).call_deferred()   # (its words under the left letter)


func _medal_metres() -> float:
	return 1.08


func _make_question(_count: int) -> Dictionary:
	var how := ORDER[(_round - 1) % ORDER.size()]
	var out: Array[String] = []
	for k in 3:
		var some: Array = (Page.TABLES["tan"][k][2] as Array).filter(func(id: String) -> bool: return not _used.has(id) or k == 0)
		if some.is_empty():                  # (all were asked already)
			some = (Page.TABLES["tan"][k][2] as Array).duplicate()
		some.shuffle()
		out.append(str(some[0]))
		_used.append(str(some[0]))
	return {"correct": out[how], "choices": out}


## By night they shine by themselves.
func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	for one in _gate:
		place.call("bright", one["node"], 0.95)


func _task_now() -> String:
	return ["কোনটার নামে টান নেই?", "কোনটার নামে সামান্য টান?", "কোনটার নামে বেশি টান?"][ORDER[(_round - 1) % ORDER.size()]]


func _say_current() -> void:
	_name_hint.visible = false
	_doel.call("say_next", "lb_%d" % ORDER[(_round - 1) % ORDER.size()], "", 3.2)
	_sound_at = _clock
	_open_at = _clock + 0.8


## A touch on the wrong one lets its name be heard: so the difference is in the ear.
func _pick(i: int) -> void:
	var id := str(_gate[i]["id"]) if i < _gate.size() else ""
	var was := _round_misses
	super._pick(i)
	if _round_misses > was:
		ListenManager.play_letter_sound(id)
	elif _round_locked and not id.is_empty() and _gate.is_empty():
		_one_more()


## A firefly joins the boat.
func _one_more() -> void:
	_friend_spots.append([Vector3(-0.9, 1.5, -0.6), Vector3(0.9, 1.7, -0.9), Vector3(-0.7, 2.0, 0.6), Vector3(0.8, 1.4, 0.8)][_friend_spots.size() % 4])
	var one := place.call("add_glows", [Vector3.ZERO], 0.6) as Node3D
	one.reparent(_friends, false)
	var to: Vector3 = _friend_spots[-1]
	one.position = to + Vector3(2.0, 1.6, -3.0)
	create_tween().tween_property(one, "position", to, 1.2).set_trans(Tween.TRANS_SINE)


func _there_line() -> String:
	return "lb_there"


func _process(delta: float) -> void:
	super._process(delta)
	if _friends:
		for k in _friends.get_child_count():
			(_friends.get_child(k) as Node3D).position.y += 0.25 * cos(_clock * 1.7 + k * 1.9) * delta
