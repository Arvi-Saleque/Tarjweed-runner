extends "res://scripts/learning/activities/medals.gd"
## বাগানের পথ (levels 1.7, 1.10, 1.16) - from behind the child: the path parts, on either side stands a
## sign with a letter. The one that is heard is touched and the child walks that way
## itself, Doel ahead, to the next parting. There is no clock and nothing to fall over.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")

var by_night: bool = false
var fair: bool = false
var _fork: int = 0
var _bird: Node3D
var _lead: Node3D                 # the fireflies that fly ahead at night
var _eye := Vector3.ZERO
var _walking: bool = false


func _ready() -> void:
	game_title = "বাগানের পথ"
	many = Garden.FORKS.size()
	choices = 2
	lit = by_night
	super._ready()


func _make_place() -> void:
	place = Garden.build(stage, by_night, fair)
	_hero = place.call("add_hero", Vector3(0.0, 0.0, 15.4), PI, 1.25)
	_bird = stage.call("add_doel", Vector3(0.9, 1.1, 13.6), 1.9, 1.9)
	if by_night:
		_lead = place.call("add_glows", [Vector3(-0.3, 1.5, 0.0), Vector3(0.4, 1.9, -0.6), Vector3(0.0, 1.2, -1.2), Vector3(-0.7, 2.1, -0.9)], 0.42)
		_lead.position = Vector3(0.0, 0.0, 11.8)
		word_at("nur", Vector3(-4.2, 2.0, 5.4))
	else:
		word_at("shajara", Vector3(8.8, 2.6, 8.0))
	_eye = _hero.position
	_aim(1.0)
	_walk([Vector3(0.0, 0.0, Garden.FORKS[0] + 0.7)], 2.2)


func _seat() -> void:
	_doel.set("show_bird", false)
	_doel3d = _bird
	_doel.call("set_home", Vector2(1290, 760))
	_doel.set("bubble_offset", Vector2(-40, -190))


func _medal_size() -> float:
	return 1.45


func _spot(i: int, _n: int) -> Transform3D:
	var side := 1.0 if i == 0 else -1.0
	var z: float = Garden.FORKS[_fork] - 2.4
	return Transform3D(Basis(Vector3.UP, -side * 0.22), Vector3(side * 3.85, float(place.call("ground", 0.0, z)), z))


## A wooden post holds the frame.
func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sign_pole", Vector3.ZERO, 1.22, 0.0, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.85, 0.16)
	node.add_child(on)
	return on


func _good(i: int) -> void:
	var side := 1.0 if i == 0 else -1.0
	var points: Array = []
	for k in 8:
		points.append(Garden.way(_fork, side, 0.10 + 0.78 * k / 7.0))
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	for one in _marks:
		(one["button"] as Button).queue_free()
		_go(one)
	_marks.clear()
	_fork = mini(_fork + 1, Garden.FORKS.size() - 1)
	points.append(Vector3(0.0, 0.0, Garden.FORKS[_fork] + 0.7 if _round < rounds_total else -21.6))
	await _walk(points, 4.4)
	if is_inside_tree():
		_round_done()


func _walk(points: Array, seconds: float) -> void:
	_walking = true
	var curve := Curve3D.new()
	curve.add_point(Vector3(_hero.position.x, 0.0, _hero.position.z))
	for i in points.size():
		var before: Vector3 = _hero.position if i == 0 else points[i - 1]
		var after: Vector3 = points[mini(i + 1, points.size() - 1)]
		var way := (after - before) * 0.2 if i < points.size() - 1 else Vector3.ZERO
		way.y = 0.0
		curve.add_point(points[i], -way, way)
	var long := curve.get_baked_length()
	stage.call("play_anim", _hero, ["Walk"] as Array[String])
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		var at := curve.sample_baked(f * long, true)
		var next := curve.sample_baked(minf(long, f * long + 0.4), true) - at
		_hero.position = Vector3(at.x, float(place.call("ground", at.x, at.z)), at.z)
		if Vector2(next.x, next.z).length() > 0.05:
			_hero.rotation.y = lerp_angle(_hero.rotation.y, atan2(next.x, next.z), 0.16), 0.0, 1.0, seconds)
	await go.finished
	if is_inside_tree():
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
		create_tween().tween_property(_hero, "rotation:y", _near_turn(_hero.rotation.y, PI), 0.4)
	_walking = false


static func _near_turn(from: float, to: float) -> float:
	return from + wrapf(to - from, -PI, PI)


func _aim(k: float) -> void:
	_eye = _eye.lerp(_hero.position, k)
	stage.call("look", Vector3(_eye.x * 0.72, _eye.y + 2.55, _eye.z + 5.0), Vector3(_eye.x * 0.86, _eye.y + 1.25, _eye.z - 4.0), 46.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _hero == null:
		return
	_aim(minf(1.0, delta * 3.2))
	# Doel flies a little ahead; she never looks to the right side of a question.
	var to := _hero.position + Vector3(0.95 if _walking else 1.15, 1.25 + 0.10 * sin(_clock * 2.2), -1.5)
	_bird.position = _bird.position.lerp(to, minf(1.0, delta * 2.4))
	if _lead:
		_lead.position = _lead.position.lerp(Vector3(_hero.position.x, _hero.position.y, _hero.position.z - 3.0), minf(1.0, delta * 1.6))
