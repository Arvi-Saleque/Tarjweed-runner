extends "res://scripts/learning/activities/dot_board.gd"
## নুকতার নাগরদোলা (level 1.17) - a board with a line on it stands before the great wheel of the fair. What is said is set:
## two dots above the line, one below ...; twice something is to be put right (one too many, one in the wrong place).
## Every right board lights up and the wheel turns one cabin on. At the end the child rides: the whole village from above.
## Only the patterns of the Qaida's page 3 are asked for: 1a 2a 3a 1b 2b.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const WHEEL_AT := Vector3(0.2, 0.0, -4.6)
const HUB := 6.55
## [what must stand there, what stands there already ("" nothing), Doel's line]
const TASKS := [["2a", "", "dw_2a"], ["1b", "", "dw_1b"], ["3a", "", "dw_3a"], ["2a", "3a", "dw_less"], ["2b", "", "dw_2b"], ["1b", "1a", "dw_down"]]

var _wheel: Node3D
var _turn: float = 0.0
var _riding: bool = false
var _lamps: Array[Node3D] = []


func _ready() -> void:
	where = "fair"
	asks = {"dots": ""}                    # (no letter is asked: nothing is written down for one)
	super._ready()
	game_title = "নুকতার নাগরদোলা"
	rounds_total = TASKS.size()


func _place_of(_where: String) -> Array:
	Fair.bare = Rect2(-5.0, -3.0, 10.4, 9.0)
	var fair := Fair.build(stage)
	Fair.bare = Rect2()
	fair.call("put", "ferris_stand", WHEEL_AT, 1.0, 0.0, fair)
	_wheel = fair.call("put", "ferris_wheel", WHEEL_AT + Vector3(0.0, HUB, 0.0), 1.0, 0.0, fair)
	fair.set("view", [Vector3(0.0, 2.55, 10.6), Vector3(0.0, 2.15, 1.0), 42.0])
	return [fair, Vector3(0.45, 0.0, 2.2)]


func _pick_correct() -> String:
	return str(TASKS[(_round - 1) % TASKS.size()][0])


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": []}


func _start_round(question: Dictionary) -> void:
	_clear_board()
	var task: Array = TASKS[(_round - 1) % TASKS.size()]
	if _body.mesh == null or not _body.mesh is CapsuleMesh:
		var bar := CapsuleMesh.new()       # the line of the book's boxes
		bar.radius = 0.035
		bar.height = 1.7
		_body.mesh = bar
		_body.rotation.z = PI * 0.5
	_shift = Vector3.ZERO
	_body.scale = Vector3.ONE
	_body.position = Vector3(0.0, 0.0, 0.03)
	_fill_tray(3)
	_retask("যেমন শোনো, তেমন বসাও")
	if str(task[1]).is_empty():
		return
	for i in 3:                            # something stands there already
		_gems[i]["zone"] = str(task[1]).right(1) if i < int(str(task[1]).left(1)) else ""
	_settle()


func _say_current() -> void:
	_name_hint.visible = false
	_doel.call("say_next", str(TASKS[(_round - 1) % TASKS.size()][2]), "", 3.0)
	_sound_at = _clock
	_open_at = _clock + 0.4


## As the book draws them: one, two side by side, or one over two.
func _places(zone: String, count: int) -> Array[Vector3]:
	var up := 1.0 if zone == "a" else -1.0
	var y := 0.40 * up
	var out: Array[Vector3] = []
	match count:
		1:
			out = [Vector3(0.0, y, 0.055)]
		2:
			out = [Vector3(0.19, y, 0.055), Vector3(-0.19, y, 0.055)]
		_:
			out = [Vector3(0.19, y - 0.10, 0.055), Vector3(-0.19, y - 0.10, 0.055), Vector3(0.0, y + 0.22, 0.055)]
	return out


func _gem_scale() -> float:
	return 0.72


func _middle_line() -> float:
	return 0.0


func _made() -> String:
	var a := _in_zone("a").size()
	var b := _in_zone("b").size()
	return "%da" % a if b == 0 and a > 0 else ("%db" % b if a == 0 and b > 0 else "dots:%da%db" % [a, b])


func _lay(id: String) -> void:
	for i in _gems.size():
		_gems[i]["zone"] = id.right(1) if i < int(id.left(1)) else ""
	_settle()


## The board shines, the wheel goes one cabin on.
func _complete() -> void:
	AudioManager.play_coin_sound()
	place.call("sparkle", _board.position + Vector3(0.0, 0.2, 0.4), 26)
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var glow := place.call("add_glow", WHEEL_AT + Vector3(5.2 * sin(_round * TAU / 6.0), HUB + 5.2 * cos(_round * TAU / 6.0), 0.8), Vector2(2.6, 2.6), Color(1.0, 0.82, 0.36, 0.9)) as Node3D
	_lamps.append(glow)
	var from := _turn
	var on := create_tween()
	on.tween_interval(0.3)
	on.tween_method(func(f: float) -> void:
		_turn = from + f * TAU / 12.0
		_wheel.rotation.z = -_turn, 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE)
	on.tween_interval(0.3)
	on.tween_callback(_round_done)


# The ride ----------------------------------------------------------------------

func _finish() -> void:
	if _riding:
		super._finish()
		return
	_riding = true
	_ok.visible = false
	_doel.call("say", "dw_ride", "", 3.0)
	create_tween().tween_method(func(f: float) -> void: _wheel.rotation.z = -_turn - f * TAU, 0.0, 1.0, 9.0)
	var eye: Array = place.get("view")
	var rise := create_tween()
	rise.tween_method(func(f: float) -> void: stage.call("look", (eye[0] as Vector3).lerp(Vector3(0.0, 7.4, 13.0), f), (eye[1] as Vector3).lerp(Vector3(0.0, HUB, -4.0), f), lerpf(eye[2], 50.0, f)), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE)
	await rise.finished
	if is_inside_tree():
		await _over_the_village()
	if is_inside_tree():
		super._finish()


## In the cabin, high up: the village of the first fifteen levels lies below.
func _over_the_village() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.92, 0.97, 1.0, 0.0)
	veil.size = BASE_SIZE * 1.6
	veil.position = -BASE_SIZE * 0.3
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(veil)
	var close := create_tween()
	close.tween_property(veil, "color:a", 1.0, 0.35)
	await close.finished
	if not is_inside_tree():
		return
	var high: Control = Stage3D.new()
	high.size = BASE_SIZE
	_root.add_child(high)
	_root.move_child(high, stage.get_index() + 1)
	var sky := Preset.build(high, "sky")
	Preset.whole_village(sky, false)
	var cabin := Node3D.new()
	sky.add_child(cabin)
	sky.call("put", "ferris_cabin", Vector3.ZERO, 1.0, PI, cabin)
	var child := sky.call("add_hero", Vector3.ZERO, 0.0, 1.0, "Sit") as Node3D
	child.reparent(cabin, false)
	child.position = Vector3(-0.75, 0.42, 0.25)
	child.rotation.y = PI
	for one: Node in [_press, _hand]:
		(one as CanvasItem).visible = false
	for gem in _gems:
		(gem["button"] as Control).visible = false
	stage.call("freeze", true)
	_retask("উপর থেকে আমাদের গ্রাম!")
	_doel.call("say", "dw_top", "", 4.0)
	create_tween().tween_property(veil, "color:a", 0.0, 0.5)
	var ride := create_tween()
	ride.tween_method(func(f: float) -> void:
		var at := Vector3(lerpf(-2.4, 2.4, f), 2.6 + 3.0 * sin(PI * lerpf(0.12, 0.62, f)), 11.0)   # (over the rail one sees down to the houses)
		var turn := lerpf(-0.22, 0.26, f)
		cabin.position = at
		cabin.rotation = Vector3(0.0, turn, 0.05 * sin(f * 9.0))
		var way := Basis(Vector3.UP, turn)
		high.call("look", at + way * Vector3(0.45, 2.15, 1.9), at + way * Vector3(0.35, 0.05, -6.0), 56.0), 0.0, 1.0, 7.0).set_trans(Tween.TRANS_SINE)
	await ride.finished
