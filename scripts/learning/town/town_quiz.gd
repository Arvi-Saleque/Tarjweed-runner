extends "res://scripts/learning/stages/scene.gd"
## মনে আছে? - a true story of stage 1 is asked for again: three things stand on boxes, one of them is the answer. A wrong touch
## costs nothing. No prophet is ever shown, only what belongs to the story.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const Critter = preload("res://scripts/world/critter.gd")
const SEATS := [-2.5, 0.0, 2.5]
## Question -> [line, praise, [the three things], the right one]. Things: an animal, "hudhud", or a village model.
const ASKS := {
	"ant": ["quiz_ant", "quiz_ant_yes", ["cat", "ant", "duck"], "ant"],
	"letter": ["quiz_letter", "quiz_letter_yes", ["letter_roll", "gift_jar", "hall_lamp"], "letter_roll"],
	"gift": ["quiz_gift", "quiz_gift_yes", ["gift_chest", "town_book_pile", "word_tawila"], "gift_chest"],
	"hudhud": ["quiz_hudhud", "quiz_hudhud_yes", ["hen", "egret", "hudhud"], "hudhud"],
}
const SIZES := {"ant": 2.6, "cat": 2.0, "duck": 2.2, "hen": 2.2, "egret": 1.6}
## Models of the village -> size.
const MODELS := {"letter_roll": 2.6, "gift_jar": 1.5, "hall_lamp": 1.2, "gift_chest": 1.1, "town_book_pile": 0.8, "word_tawila": 0.9}

var questions: Array = ["ant", "hudhud"]
var area: String = ""
var stage: Control
var place: Node3D
var _things: Array[Node3D] = []
var _names: Array = []
var _right: String = ""
var _misses := 0
signal _found


func _build() -> void:
	stage = _stage()
	place = TownArea.new()
	place.hide_things = ["town_box", "town_book_pile"]
	place.setup(stage, area if not area.is_empty() else preload("res://scripts/learning/town/town_plan.gd").area_now())
	place.hero.position = Vector3(-5.0, 0.0, 2.4)
	place.hero.rotation.y = 0.7
	place.doel.position = Vector3(4.9, 0.0, 2.6)
	place.doel.rotation.y = PI
	for x: float in SEATS:
		place.put("town_box", Vector3(x, 0.0, 0.8), 1.25, 0.0, stage.world)
	stage.call("look", Vector3(0.0, 3.7, 11.0), Vector3(0.0, 1.55, 0.4), 40.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 300))
	_doel.set("bubble_offset", Vector2(-205, -150))
	_doel.call("set_bubble_width", 520.0)
	await _wait(0.4)
	await _say("quiz_start", 3.0)
	for q: String in questions:
		if _over:
			return
		_set_out(ASKS[q][2])
		_right = ASKS[q][3]
		_misses = 0
		_doel.call("say", ASKS[q][0], "", 4.6)
		_can_touch = true
		_touch.mouse_filter = Control.MOUSE_FILTER_STOP
		await _found
		_can_touch = false
		_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _over:
			return
		place.cheer("Celebrate", 1.6)
		await _say(ASKS[q][1], 4.2)
	_end(finished)


func _set_out(names: Array) -> void:
	for one in _things:
		one.queue_free()
	_things.clear()
	_names = names.duplicate()
	_names.shuffle()
	for i in 3:
		var at := Vector3(SEATS[i], 1.02, 0.8)
		var node: Node3D
		if _names[i] == "hudhud":
			node = stage.call("add_hudhud", at, 3.0, -PI * 0.5 + 0.5)
		elif MODELS.has(_names[i]):
			node = place.put(_names[i], at + Vector3(0.0, 0.25 if _names[i] == "letter_roll" else 0.0, 0.0), MODELS[_names[i]], 0.2, stage.world)
		else:
			node = Critter.new().setup(_names[i], ["idle", "look"], SIZES[_names[i]])
			node.position = at
			node.rotation.y = 0.45
			stage.world.add_child(node)
		_things.append(node)


func _try_touch(at: Vector2) -> void:
	for i in 3:
		if absf(_on_board(stage, Vector3(SEATS[i], 1.0, 0.8)).x - at.x) < 170.0:
			_pick(i)
			return


func _pick(i: int) -> void:
	if _names[i] == _right:
		AudioManager.play_coin_sound()
		place.sparkle(Vector3(SEATS[i], 1.8, 1.0), 22)
		_right = ""
		_found.emit()
		return
	_misses += 1
	var node := _things[i]
	var no := create_tween()
	for a: float in [0.25, -0.25, 0.12, 0.0]:
		no.tween_property(node, "rotation:z", a, 0.09)
	_doel.call("say", "try_again_2", "", 1.8)
	no.tween_callback(_change_seats)


## After a miss the three things hop to other boxes: whoever only touches one after the other gets nowhere.
func _change_seats() -> void:
	if _right.is_empty():
		return
	var things := _things.duplicate()
	var names := _names.duplicate()
	var new_ := preload("res://scripts/ui/mini_games/mini_game.gd").mix_order(3)
	_can_touch = false
	for i in 3:
		_things[new_[i]] = things[i]
		_names[new_[i]] = names[i]
		var node: Node3D = things[i]
		var from := node.position
		create_tween().tween_method(func(f: float) -> void: node.position = Vector3(lerpf(from.x, SEATS[new_[i]], f), from.y + 0.7 * sin(PI * f), from.z + 0.5 * (i - 1) * sin(PI * f)), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	get_tree().create_timer(0.5).timeout.connect(func() -> void: _can_touch = not _right.is_empty())


## (For the bot of the tests: where the right one stands, on the board.)
func right_move() -> Array:
	if not _can_touch or not _names.has(_right):
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _on_board(stage, Vector3(SEATS[_names.find(_right)], 1.4, 0.8)), Vector2.ZERO]


var board: Control:
	get:
		return _root
