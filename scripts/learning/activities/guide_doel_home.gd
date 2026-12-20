extends "res://scripts/learning/activities/stage_activity.gd"
## দোয়েলকে বাড়ি পৌঁছে দাও (guide Doel home) - a hedge garden seen from
## above. Doel stands at a fork in the path; each way ends at a stepping
## stone with a letter bubble. A letter plays; the right way is the one to
## take: Doel hops along it to the next fork. After the last fork Doel
## reaches the nest at the top of the garden. A wrong stone only wobbles
## (Doel waits, nothing is lost).

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const STEP := 3.0

var _bird: Node3D
var _at := Vector3(0, 0, 6.0)
var _paths: Array[MeshInstance3D] = []
var _home: Node3D


func _ready() -> void:
	if game_title.is_empty():
		game_title = "দোয়েলের বাড়ি"
	if not mission_mode:
		rounds_total = 5
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "maze")
	_bird = stage.call("add_mesh", Props3D.doel(), _at, 5.0, PI) as Node3D
	_home = Node3D.new()
	stage.world.add_child(_home)
	_place_home()
	# Hedges on both sides of the garden.
	for k in 14:
		for side: float in [-1.0, 1.0]:
			stage.call("add_bush", Vector3(side * 8.5, 0, 7.0 - 2.0 * float(k)), 1.5, Color("2F7D3B"))


func _place_home() -> void:
	for child in _home.get_children():
		child.queue_free()
	_home.position = Vector3(0, 0, _at.z - STEP * float(rounds_total - _round + 1))
	stage.call("add_village", "mango", Vector3.ZERO, 0.6, 0.0, _home)
	stage.call("add_mesh", Props3D.nest(6), Vector3(0, 2.4, 0.4), 1.2, 0.0, _home)


func _start_round(question: Dictionary) -> void:
	for path in _paths:
		if is_instance_valid(path):
			path.queue_free()
	_paths.clear()
	super._start_round(question)
	# Follow Doel up the garden.
	var cam_from := Vector3(0.0, 15.0, _at.z + 7.0)
	var cam_at := Vector3(0.0, 0.0, _at.z - 1.0)
	var cam: Camera3D = stage.camera
	create_tween().tween_method(func(f: float) -> void:
		cam.position = cam.position.lerp(cam_from, f)
		cam.look_at(cam_at, Vector3.UP), 0.0, 1.0, 0.6)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var end := Vector3((float(index) - float(count - 1) * 0.5) * 4.0, 0, _at.z - STEP)
	var path := MeshInstance3D.new()
	var strip := PlaneMesh.new()
	var length := _at.distance_to(end)
	strip.size = Vector2(1.0, length)
	path.mesh = strip
	path.position = (_at + end) * 0.5 + Vector3(0, 0.02, 0)
	path.rotation.y = atan2(end.x - _at.x, end.z - _at.z)
	path.material_override = stage.call("plain", Color("D2B886"))
	stage.world.add_child(path)
	_paths.append(path)
	var stone := stage.call("add_kit", "kit_rock_flat", end, 1.2) as MeshInstance3D
	if stone:
		stone.material_override = stage.call("plain", Color("C8C2B4"))
		return stone
	return Node3D.new()


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.2, 0.0)


func _on_right(index: int) -> void:
	var stone := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -50), 0.3)
	var from := _at
	var to := stone.position
	_at = to
	var tween := create_tween()
	_bird.rotation.y = atan2(to.x - from.x, to.z - from.z) - PI * 0.5
	for k in 3:
		var a := from.lerp(to, float(k) / 3.0)
		var b := from.lerp(to, float(k + 1) / 3.0)
		tween.tween_property(_bird, "position", a.lerp(b, 0.5) + Vector3(0, 0.6, 0), 0.14)
		tween.tween_property(_bird, "position", b, 0.14)
	tween.tween_callback(func() -> void:
		sparkle(to + Vector3(0, 0.6, 0), Color("FFE27A"), 8)
		AudioManager.play_coin_sound())
	tween.tween_interval(0.4)
	tween.tween_callback(_round_done)


func _finish() -> void:
	# The last hop: home to the nest.
	var nest := _home.position + Vector3(0, 2.6, 0.4)
	var tween := create_tween()
	tween.tween_property(_bird, "position", nest, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void: sparkle(nest, Color("FFD54A"), 18))
	tween.tween_interval(0.8)
	tween.tween_callback(_finish_now)


func _restart() -> void:
	_at = Vector3(0, 0, 6.0)
	_bird.position = _at
	super._restart()
	_place_home()


func _finish_now() -> void:
	super._finish()
