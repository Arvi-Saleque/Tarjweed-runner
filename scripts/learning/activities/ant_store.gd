extends "res://scripts/learning/activities/medals.gd"
## দুই গুদাম (level 1.4; the Qaida's page of letters with and without nukta) - the ants have two store-houses.
## Over one hangs a sign with a nukta, over the other a bare one. An ant brings a crumb with a letter; the
## child touches the house it belongs to (or carries it there). Then the ant takes it in.

const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const VIEW := [Vector3(0.0, 3.3, 8.6), Vector3(0.0, 1.62, 0.0), 40.0]
## The fifteen with a nukta, from the Qaida's own list. (Not read from the font: the small mark inside kaf is a
## piece of its own there, and it is no nukta.)
const DOTTED: Array[String] = ["02_ba", "03_ta", "04_tha", "05_jim", "07_kha", "09_dhal", "11_zay", "13_shin", "15_dad", "17_zaa", "19_ghain", "20_fa", "21_qaf", "25_nun", "28_ya"]
const DOORS := {"dots": 2.15, "bare": -2.15}

var _ant: Dictionary = {}
var _crumb: Node3D
var _crumb_id: String = ""
var _letters: Array[String] = []
var _come_list: Array[String] = []
var _drag_from := Vector2.INF
var _done_all: bool = false


func _ready() -> void:
	_letters = pool_override.duplicate()
	asks = {"dots": "", "bare": ""}
	pool_override.assign(["dots", "bare"])
	game_title = "দুই গুদাম"
	many = 6
	line_find = ""
	super._ready()
	many = 6
	rounds_total = 6


func _make_place() -> void:
	var ants := AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage, 0)
	ants.clear_front(0.6)
	place = Helper.new()
	place.set("ants", ants)
	place.set("stage", stage)
	stage.world.add_child(place)
	stage.callv("look", VIEW)
	for id: String in DOORS:
		var mound := stage.call("add_village", "pop_mound", ants.on_ground(DOORS[id], -0.4) - Vector3(0.0, 0.08, 0.0), 3.1, 0.1 * signf(DOORS[id]), place) as MeshInstance3D
		mound.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ant = ants.add_ant(Vector3(-8.0, 0.0, 2.3), 1.35, PI * 0.5, "hold")
	for k in 4:
		ants.add_ant(Vector3([-4.6, -3.9, 4.2, 4.9][k], 0.0, [1.6, 0.7, 0.8, 1.7][k]), 0.9, [0.8, 0.4, -0.5, -0.9][k], "idle")
	ants.animals.ready_up()


## What PlaceStage gives the other games, for the ants' world.
class Helper extends Node3D:
	var ants: Node3D
	var stage: Control
	func put(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0, parent: Node3D = null) -> Node3D:
		var node := stage.call("add_village", kind, at, size, turn, parent if parent else self) as MeshInstance3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return node
	func sparkle(_at: Vector3, _count: int = 0) -> void:
		pass


func _seat() -> void:
	_doel.call("set_home", Vector2(130, 330))


func _make_question(_count: int) -> Dictionary:
	if _come_list.is_empty():
		_come_list = _letters.duplicate()
		_come_list.shuffle()
		# Both kinds come, and the first is one of each: a bare one among the first three.
		var bare := _come_list.filter(func(id: String) -> bool: return not _dotted(id))
		for k in bare.size():
			_come_list.erase(bare[k])
			_come_list.insert(mini(1 + 3 * k, _come_list.size()), bare[k])
	_crumb_id = _come_list.pop_front()
	return {"correct": "dots" if _dotted(_crumb_id) else "bare", "choices": ["dots", "bare"]}


static func _dotted(id: String) -> bool:
	return DOTTED.has(id)


func _start_round(question: Dictionary) -> void:
	if _marks.is_empty():
		super._start_round(question)
	_still = 0.0
	_retask("নুকতা আছে, না নেই?")
	if _crumb and is_instance_valid(_crumb):
		_crumb.queue_free()
	_crumb = Node3D.new()
	place.add_child(_crumb)
	place.call("put", "sign_plate", Vector3.ZERO, 1.28, 0.0, _crumb)
	var glyph := Node3D.new()
	glyph.position.z = 0.08
	glyph.add_child(Letters3D.letter(letter_text(_crumb_id), Vector2(0.88, 0.82)))
	_crumb.add_child(glyph)
	_crumb.rotation.x = -0.12
	_round_locked = true
	var ants: Node3D = place.get("ants")
	_ant["pos"] = ants.call("on_ground", -7.6, 2.3)
	ants.call("walk", _ant, [Vector2(0.0, 2.3)], 5.2, func() -> void:
		_round_locked = false
		if is_inside_tree():
			ListenManager.play_letter_sound(_crumb_id))


## The houses stand always; only their signs are the answers.
func _spot(i: int, _n: int) -> Transform3D:
	var id: String = ["dots", "bare"][i]
	return Transform3D(Basis(), Vector3(DOORS[id], 0.0, -0.4))


func _set_marks(_ids: Array) -> void:
	super._set_marks(["dots", "bare"])


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sign_pole", Vector3(1.15, 1.0, -0.3), 0.9, 0.0, node).visible = false
	var on := Node3D.new()
	on.position = Vector3(0.0, 2.02, 0.2)
	node.add_child(on)
	return on


func _medal_size() -> float:
	return 1.05


## One sign shows a nukta, the other nothing at all.
func medal(id: String, size_: float, on: Node3D) -> Node3D:
	var face := Node3D.new()
	on.add_child(face)
	place.call("put", "sign_plate", Vector3.ZERO, size_, 0.0, face)
	if id == "dots":
		place.call("put", "dot_gem", Vector3(0.0, 0.0, 0.10), 1.15 * size_, 0.0, face)
	return face


func _say_current() -> void:
	_name_hint.visible = false
	if not _crumb_id.is_empty() and not _round_locked:
		ListenManager.play_letter_sound(_crumb_id)


func _heard_of(_i: int) -> String:
	return _crumb_id


func _good(i: int) -> void:
	var x: float = DOORS[str(_marks[i]["id"])]
	var ants: Node3D = place.get("ants")
	# Its dots shine once (or its bare body), then it goes in.
	var glyph := _crumb.find_child("Letter", true, false) as Node3D
	var beat := create_tween()
	beat.tween_property(_crumb, "scale", Vector3.ONE * 1.18, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	beat.tween_property(_crumb, "scale", Vector3.ONE, 0.2)
	if glyph:
		_joy_at(_to_board(stage.get_global_transform() * (stage.call("project", _crumb.position) as Vector2)))
	beat.tween_interval(0.5)
	beat.tween_callback(func() -> void:
		ants.call("walk", _ant, [Vector2(x * 0.8, 1.6), Vector2(x + 0.05, 0.75)], 3.6, func() -> void:
			var into := create_tween()
			into.tween_property(_crumb, "scale", Vector3.ONE * 0.05, 0.35)
			into.tween_callback(func() -> void:
				_ant["pos"] = Vector3(0.0, -60.0, 0.0)
				AudioManager.play_coin_sound()
				_round_done())))


func _process(delta: float) -> void:
	super._process(delta)
	if _crumb and is_instance_valid(_crumb) and _drag_from == Vector2.INF:
		_crumb.position = (_ant["pos"] as Vector3) + Vector3(0.0, 1.32 + 0.03 * sin(_clock * 5.0), 0.1)


func _finish() -> void:
	if _done_all:
		super._finish()
		return
	_done_all = true
	_doel.call("say", "store_done", "", 3.2)
	for one: Dictionary in place.get("ants").animals.list:
		place.get("ants").animals.play(one, "cheer")
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		_finish()


func _draw_hand(ci: Control, t: float) -> void:
	if _round != 1 or _round_locked or _still < 5.0 or _marks.size() < 2 or is_instance_valid(_first_hand):   # (one hand at a time)
		return
	var button: Button = _marks[int(t * 0.6) % 2]["button"]   # (either house: which is for the child to find)
	var at := button.position + button.size * 0.5
	HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
	HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
