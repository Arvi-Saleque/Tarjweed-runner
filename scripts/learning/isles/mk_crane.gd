extends "res://scripts/learning/isles/mk_pick.gd"
## কাঠ উদ্ধার (3.3) - boards swim in the cove. Doel says the letters, the child chooses the board that has them, and the net goes down to it; then the child turns
## the handle, turn by turn the wet board comes up, and it lies in the cart.

const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 4
var _handle: Control
var _drum: Node3D
var _net: Node3D
var _load: Node3D
var _rope: MeshInstance3D
var _left := 0
var _sea := Vector3.ZERO
signal _up


func _ready() -> void:
	game_title = "কাঠ উদ্ধার"
	first_line = "mk_crane"
	task_text = "শুনে কাঠটা বাছো"
	eye = [Vector3(3.0, 4.9, 16.4), Vector3(5.7, 1.9, 4.8), 42.0]
	hero_at = Vector3(4.9, -0.04, 5.0)
	hero_turn = 0.9
	doel_at = Vector3(1.9, 0.0, 5.3)
	super._ready()
	var second := items.duplicate()        # every board twice: six boards for the cart
	second.shuffle()
	items = items + second
	rounds_total = items.size()


func _build_scene() -> void:
	super._build_scene()
	CoralIsle.crane(place, false)
	_drum = place.get_meta("crank")
	_net = place.put("isle_net", CoralIsle.HOOK, 1.0)
	_rope = CoralIsle.rope(place)
	_hang(CoralIsle.HOOK)
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == "hakim":
			who["pos"] = Vector3(7.7, 0.0, 3.6)
			who["home"] = who["pos"]
			who["yaw"] = 0.2


func _hang(at: Vector3) -> void:
	_net.position = at
	CoralIsle.stretch(_rope, CoralIsle.HOOK, at)
	if _load:
		_load.position = at + Vector3(0.0, -1.42, 0.0)


func _taken(id: String, tile: Tile) -> void:
	for one in _things:
		one.still = true
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	_sea = CoralIsle.HOOK + Vector3(0.0, CoralIsle.WATER - CoralIsle.HOOK.y + 1.35, 0.0)
	var down := create_tween()
	down.tween_method(_hang, CoralIsle.HOOK, _sea, 0.9).set_trans(Tween.TRANS_SINE)
	await down.finished
	if not is_inside_tree():
		return
	place.splash(Vector3(_sea.x, CoralIsle.WATER, _sea.z))
	_load = place.put("isle_plank", _sea, 0.72)
	_hang(_sea)
	task("হাতল ঘোরাও!")
	_doel.call("say", "mk_turn", "", 2.2)
	_left = TURNS
	_handle = Crank.new().setup(230.0)
	_handle.position = Vector2(715, 640)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	_round_started = _clock
	await _up
	_handle.queue_free()
	_handle = null
	await hear(id)
	var to := CoralIsle.CART + Vector3(-0.1, 0.72 + 0.12 * (_round / 2), 0.28 if _round % 2 else -0.28)
	var from := _load.position
	var over := create_tween()
	over.tween_method(func(f: float) -> void:
		_load.position = from.lerp(to, f) + Vector3(0.0, 1.0 * sin(PI * f), 0.0)
		_load.rotation.y = 0.12 * f, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	await over.finished
	if not is_inside_tree():
		return
	AudioManager.play_impact()
	_load = null
	stage.call("act", place.hero, "Celebrate", 1.2)
	await wait(0.5)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	var from := _net.position
	var to := CoralIsle.HOOK.lerp(_sea, float(_left) / TURNS)
	create_tween().tween_method(_hang, from, to, 0.35)
	_drum.create_tween().tween_property(_drum, "rotation:x", _drum.rotation.x + PI * 0.5, 0.35)
	place.act("hakim", "wave" if _left == 0 else "look")
	for k in 3:
		place.call("_drop", _load.position + Vector3(randf_range(-0.7, 0.7), 0.0, randf_range(-0.3, 0.3)), Vector3(0.0, -0.4, 0.0), 0.7, 0.09, Color("BFEFFF"))
	if _left == 0:
		get_tree().create_timer(0.4).timeout.connect(func() -> void: _up.emit())


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
