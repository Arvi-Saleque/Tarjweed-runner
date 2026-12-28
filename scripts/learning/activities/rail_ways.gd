extends "res://scripts/learning/activities/medals.gd"
## রেললাইনের তিন পথ (level 1.13) - the village railway from above: one line comes in, three ways go out, each to a
## little halt with a letter; between them the rails are missing. A letter is heard; the child works the lever (up and
## down, or a touch) and the rails join to one way after the other, then lets the train go. So the answer is the way
## that was laid, not a button with a letter. On a wrong way a red signal stops the train before anything happens; it
## rolls back, and the lever is the child's again. On the right one the postman's bag is set down at the halt.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const VIEW := [Vector3(-0.6, 12.6, 15.8), Vector3(-0.6, 0.0, 0.7), 40.0]
# The railway as built in tools/blender/village/post.py (FROM, LONG, TO).
const FROM := -5.5
const LONG := 10.0
const TO: Array[float] = [-5.2, 0.0, 5.2]
const NAMES: Array[String] = ["a", "b", "c"]
const START := -8.4                    # where the engine waits
const SIGNAL := 1.6                    # its nose before a red signal
const HALT := 6.4                      # and at a halt
const BOARDS: Array[float] = [9.0, 8.3, 7.3]   # where their letters stand
const LEVER := Vector3(-6.7, 0.0, 4.5)
const COACH := 1.57

## Letters that join in the third round; `hard`: the last round asks for the weakest of the letters met before.
var beside: Array = []
var _train: Node3D
var _x: float = START
var _way: int = -1                     # the way that is laid (-1: none)
var _ways: Array[int] = []             # the ways that have a letter now
var _tongues: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _handle: Node3D
var _bag: Node3D
var _runs: bool = false
var _lever_box: Control
var _go_: Button
var _press := Vector2.ZERO
var _pressed: bool = false


func _ready() -> void:
	game_title = "রেললাইনের তিন পথ"
	many = 4
	task_find = "শুনে পথ জোড়া দাও"
	super._ready()


func _make_place() -> void:
	place = Preset.build(stage, "rails")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("put", "rail_main", Vector3.ZERO, 1.0, 0.0, place)
	for k in 3:
		place.call("put", "rail_way_" + NAMES[k], Vector3.ZERO, 1.0, 0.0, place)
		var tongue := place.call("put", "rail_tongue_" + NAMES[k], Vector3.ZERO, 1.0, 0.0, place) as Node3D
		tongue.visible = false
		_tongues.append(tongue)
		var foot := Vector3(3.3, 0.0, TO[k] - 1.55)
		place.call("put", "signal_post", foot, 0.72, 0.0, place)
		_arms.append(place.call("put", "signal_arm", foot + Vector3(0.0, 1.95, 0.05), 0.95, 0.0, place))
	place.call("put", "points_post", LEVER, 2.6, 0.0, place)
	_handle = place.call("put", "points_handle", LEVER + Vector3(0.0, 0.55, 0.0), 1.9, 0.0, place)
	_train = TrainSet.build(place, Vector3(START, 0.0, 0.0), ["car_coach_red", "car_coach_blue"])
	_bag = place.call("put", "post_bag", Vector3.ZERO, 0.9, 0.0, place)
	_bag.visible = false
	_run_on(START, 0)
	_lever_box = Control.new()
	_lever_box.size = Vector2(230, 300)
	_lever_box.gui_input.connect(_on_lever)
	_root.add_child(_lever_box)


func _build_header() -> void:
	super._build_header()
	_go_ = Kit.PillButton.new().setup("ছাড়ো", "green", Vector2(300, 112), 56, "s_arrow", true)
	_go_.name = "Start"
	_go_.position = Vector2(300, 742)
	_go_.pressed.connect(_start)
	_go_.visible = false
	_root.add_child(_go_)
	KidUI.breathe(_go_, 0.03, 1.6)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(-3.2, 0.0, 6.4), 3.0, 1.2)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(690, 800))
	_doel.set("bubble_offset", Vector2(-40, -60))


## How far a way has left the middle at x, as the rails are bent.
static func bend(way: int, x: float) -> float:
	var t := clampf((x - FROM) / LONG, 0.0, 1.0)
	return TO[way] * t * t * (3.0 - 2.0 * t)


static func heading(way: int, x: float) -> float:
	return -atan2(bend(way, x + 0.05) - bend(way, x - 0.05), 0.10)


## Engine and coaches stand on the rails of `way`, the engine at x.
func _run_on(x: float, way: int) -> void:
	_x = x
	_train.position = Vector3(x, TrainSet.RAIL, bend(way, x))
	_train.rotation.y = heading(way, x)
	var at := x
	for k in _train.coaches.size():
		var far: float = -TrainSet.FIRST if k == 0 else COACH
		at -= far * cos(heading(way, at - far * 0.5))
		var car: Node3D = _train.coaches[k]
		car.global_position = place.to_global(Vector3(at, TrainSet.RAIL, bend(way, at)))
		car.global_rotation.y = heading(way, at)


# The letters stand at the ends of the ways ------------------------------------

func _medal_size() -> float:
	return 1.62


func _spot(i: int, _n: int) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(-0.46, 0.0, 0.0)), Vector3(BOARDS[_ways[i]], 2.15, TO[_ways[i]] - 1.2))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	var pole := place.call("put", "sign_pole", Vector3(BOARDS[_ways[i]], 0.0, TO[_ways[i]] - 1.5), 1.05, 0.0, place) as Node3D
	node.tree_exiting.connect(pole.queue_free)
	return node


func _make_question(_count: int) -> Dictionary:
	var asked := super._make_question(2)
	if _round == rounds_total:   # one from before: the one that went worst
		var old := review_letters()
		if old.size() >= 3:
			asked["correct"] = old[0]
			asked["choices"] = [old[0]] as Array[String]
			(asked["choices"] as Array).append_array(Mastery.confusable(old[0], old).slice(0, 2))
			for one: String in old:
				if (asked["choices"] as Array).size() < 3 and not (asked["choices"] as Array).has(one):
					(asked["choices"] as Array).append(one)
	elif _round >= 3:
		asked["choices"] = _pool + beside
	(asked["choices"] as Array).shuffle()
	return asked


## Letters of earlier levels the child has met, the weakest first.
var hard: Array = []
func review_letters() -> Array[String]:
	var out: Array[String] = []
	out.assign(hard.filter(func(id: String) -> bool: return not _pool.has(id)))
	out.shuffle()
	out.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	return out


func _start_round(question: Dictionary) -> void:
	_ways.assign([0, 2] if (question["choices"] as Array).size() == 2 else [0, 1, 2])
	_lay(-1)
	super._start_round(question)


## The rails join to this way.
func _lay(way: int) -> void:
	if way == _way and way >= 0:
		return
	_way = way
	for k in 3:
		_tongues[k].visible = k == way
	if way >= 0:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		TrainSet.sound("clank")
		_tongues[way].position.y = 0.25
		create_tween().tween_property(_tongues[way], "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(_handle, "rotation:x", 0.0 if way < 0 else [-0.6, 0.0, 0.5][way], 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _go_:
		_go_.visible = way >= 0 and not _runs


func _free() -> bool:
	return _part == "find" and not _runs and not _round_locked


func _next_way(by: int) -> void:
	if not _free():
		return
	_still = 0.0
	var k := _ways.find(_way)
	if k < 0:
		_lay(_ways[0] if by <= 0 else _ways[-1])
	else:
		_lay(_ways[posmod(k + (by if by != 0 else 1), _ways.size())] if by == 0 else _ways[clampi(k + by, 0, _ways.size() - 1)])


func _on_lever(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed:
			_pressed = true
			_press = button.position
		elif _pressed:
			_pressed = false
			if button.position.distance_to(_press) < 24.0:
				_next_way(0)
	elif event is InputEventMouseMotion and _pressed:
		var way := (event as InputEventMouseMotion).position.y - _press.y
		if absf(way) > 62.0:
			_press.y += way
			_next_way(-1 if way < 0.0 else 1)


## A touch on a letter's board lays its way (it does not answer).
func _pick(i: int) -> void:
	if _free() and i < _marks.size():
		_still = 0.0
		_lay(_ways[i])


## The train goes the way that was laid: that is the answer.
func _start() -> void:
	if not _free() or _way < 0 or _too_early():
		return
	_still = 0.0
	_runs = true
	_go_.visible = false
	var i := _ways.find(_way)
	var way := _way
	var right := _answer(str(_marks[i]["id"]))
	TrainSet.sound("whistle", 0.02)
	TrainSet.sound("steam")
	if right:
		_signal(way, true)
		var go := create_tween()
		go.tween_method(_run_on.bind(way), _x, HALT, 3.4).set_trans(Tween.TRANS_SINE)
		go.parallel().tween_method(_watch.bind(way), 0.0, 1.0, 3.0).set_trans(Tween.TRANS_SINE)
		go.tween_callback(_arrived.bind(i, way))
		return
	var no := create_tween()
	no.tween_method(_run_on.bind(way), _x, SIGNAL, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	no.tween_callback(func() -> void:
		TrainSet.sound("steam")
		_bad(i)
		var red := create_tween()
		for a: float in [1.25, 0.95, 1.25, 0.95]:
			red.tween_property(_arms[way], "scale", Vector3.ONE * a, 0.12)
		if _round_misses < 2:
			_doel.call("say", "rail_red", "", 3.4))
	no.tween_interval(1.1)
	no.tween_method(_run_on.bind(way), SIGNAL, START, 1.6).set_trans(Tween.TRANS_SINE)
	no.tween_callback(func() -> void:
		_runs = false
		_lay(-1)
		if _round_misses < 2:
			_say_current())


func _signal(way: int, on: bool) -> void:
	create_tween().tween_property(_arms[way], "rotation:z", -0.75 if on else 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The eye goes along with the train, and back.
func _watch(f: float, way: int) -> void:
	var at := Vector3(BOARDS[way] - 4.8, 0.6, TO[way] - 0.2)
	stage.call("look", (VIEW[0] as Vector3).lerp(at + Vector3(-0.8, 5.6, 8.4), f), (VIEW[1] as Vector3).lerp(at, f), VIEW[2])


func _arrived(i: int, way: int) -> void:
	TrainSet.sound("steam")
	ListenManager.play_letter_sound(str(_marks[i]["id"]))
	var from := Vector3(HALT - 2.2, 1.1, TO[way] - 0.4)
	var to := Vector3(HALT - 1.3, 0.0, TO[way] + 1.75)
	_bag.visible = true
	create_tween().tween_method(func(f: float) -> void: _bag.position = from.lerp(to, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	place.call("sparkle", (_marks[i]["node"] as Node3D).position + Vector3(0.0, 0.3, 0.3), 24)
	AudioManager.play_coin_sound()
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	for kind: String in ["visitor_child", "student_girl"]:
		place.call("act", kind, "wave")
	var on := create_tween()
	on.tween_interval(1.7)
	on.tween_method(_run_on.bind(way), HALT, 21.0, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	on.parallel().tween_method(func(f: float) -> void: _watch(1.0 - f, way), 0.0, 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	on.tween_callback(func() -> void:
		_bag.visible = false
		_signal(way, false)
		if _round >= rounds_total:
			_round_done()
			return
		var again := create_tween()
		again.tween_method(_run_on.bind(0), -22.0, START, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		again.tween_callback(func() -> void:
			_runs = false
			_round_done()))


func _process(delta: float) -> void:
	super._process(delta)
	if _lever_box:
		_lever_box.position = (stage.call("project", LEVER + Vector3(0.0, 1.5, 0.0)) as Vector2) - _lever_box.size * 0.5
	if _runs and _go_:
		_go_.visible = false


func _teaches_itself() -> bool:
	return true


## The laid way in golden light, from the train to its halt; before that the lever asks for the finger.
func _draw_hand(ci: Control, t: float) -> void:
	if not _free():
		return
	if _way >= 0:
		for k in 15:
			var x := lerpf(FROM - 0.6, HALT + 0.6, fmod((k + t * 1.6) / 15.0, 1.0))
			var at: Vector2 = stage.call("project", Vector3(x, 0.32, bend(_way, x)))
			ci.draw_circle(at, 9.0, Color(1.0, 0.84, 0.25, 0.95))
			ci.draw_arc(at, 9.0, 0.0, TAU, 16, Color(0.45, 0.26, 0.05, 0.8), 2.5, true)
	var lever: Vector2 = stage.call("project", LEVER + Vector3(0.0, 1.9, 0.0))
	if _way < 0:
		var f := fmod(t * 0.7, 1.0)
		ci.draw_arc(lever, 52.0 + 44.0 * f, 0.0, TAU, 40, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 8.0, true)
		if _still > 2.2:
			HandArt.draw(ci, lever + Vector2(10, 26 + 46.0 * sin(t * 2.4)), 1.0, 1.0, 0.0)
	elif _still > 3.0 and _go_.visible:
		HandArt.draw(ci, _go_.position + _go_.size * Vector2(0.6, 0.7) + Vector2(0.0, 14.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
