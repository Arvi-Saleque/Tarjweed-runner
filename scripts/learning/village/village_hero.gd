extends Node3D
## VillageHero - the child's own hero in "আমার গ্রাম": walks where the finger points (runs when it is far),
## goes round houses, trees and water, and over the bamboo bridge. Doel hops along beside it, flies after it
## when it runs, and can lead the way to something new.

signal arrived
signal guided(id: String)

const Map = preload("res://scripts/learning/village/village_map.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const SIZE := 1.22
const WALK_SPEED := 2.1
const RUN_SPEED := 4.6
## A way longer than this is run.
const RUN_FROM := 7.0
const DOEL_SIZE := 1.9

var world: Node
var model: Node3D
var doel: Node3D
var speed: float = 0.0
var running: bool = false
var _way := PackedVector3Array()
var _clip: String = ""
var _rest: float = 3.0
var _step: float = 0.0
var _goal := Vector3.INF
var _face: float = 0.0
var _doel_at := Vector3.ZERO
var _doel_side: float = -1.0
var _doel_wait: float = 4.0
var _doel_turn: float = 0.0
var _hop: float = 0.0
var _flying: bool = false
var _dance: float = 0.0
var _guide: String = ""
var _guide_way := PackedVector3Array()
var _spark: float = 0.0


func setup(village: Node) -> void:
	world = village
	position = Map.START
	_face = PI + 0.45
	dress()
	doel = world.stage.call("add_doel", position + Vector3(-1.2, 0.0, 0.3), DOEL_SIZE, 0.0) as Node3D
	doel.name = "VillageDoel"
	_doel_at = doel.position


## The hero in the clothes the child has picked.
func dress() -> void:
	if model:
		model.queue_free()
	model = world.stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], SIZE) as Node3D
	if model:
		model.reparent(self, false)
		model.name = "Model"
		model.rotation.y = _face
	_clip = "Idle"


func is_walking() -> bool:
	return not _way.is_empty()


## The place to go to on foot; false when there is no way (then the hero looks there and shakes its head).
## look: what it turns to when it is there.
func go_to(at: Vector3, look: Vector3 = Vector3.INF) -> bool:
	_goal = look
	var way: PackedVector3Array = world.walk.call("way", position, at, true)
	if way.is_empty() or way.size() == 1 and way[0].distance_to(Vector3(position.x, 0.0, position.z)) < 0.3:
		var there := at - position
		if Vector2(there.x, there.z).length() > 0.3:
			_face = atan2(there.x, there.z)
		if _way.is_empty():
			_play("Think", 1.8)
		return false
	_way = way
	var long := 0.0
	var last := position
	for point in way:
		long += last.distance_to(point)
		last = point
	running = long > RUN_FROM
	return true


func stop() -> void:
	_way.clear()


## Where the hero stands at once (a test, or the place the child has put it).
func stand(at: Vector3) -> void:
	var free: Vector3 = world.walk.call("nearest_free", at)
	stop()
	speed = 0.0
	position = free if free != Vector3.INF else Map.START
	position.y = world.walk.call("height_at", position)
	doel.position = position + Vector3(-1.2, 0.0, 0.2)
	_doel_at = doel.position


func wave() -> void:
	if _way.is_empty():
		_play(["Wave", "Celebrate", "Clap"][randi() % 3], 2.0)


## Doel flies a round of joy.
func doel_plays() -> void:
	_dance = 2.2
	world.fx.call("sparkle", doel.position + Vector3(0, 0.6, 0), 8)


## Doel shows the way to something new; golden sparks lie on it. "" ends it.
func guide_to(id: String) -> void:
	_guide = id
	_guide_way = PackedVector3Array()
	if not id.is_empty():
		_guide_way = world.walk.call("way", position, Map.SPOTS[id][0])


func guiding() -> String:
	return _guide


func _play(clip: String, seconds: float = 0.0) -> void:
	if model == null or _clip == clip:
		return
	_clip = clip
	if seconds > 0.0:
		_rest = seconds
	world.stage.call("play_anim", model, [clip, "Idle"] as Array[String])


func _process(delta: float) -> void:
	delta = minf(delta, 0.1)
	if model == null:
		return
	_walk(delta)
	_doel_lives(delta)
	if not _guide.is_empty():
		_lead(delta)


func _walk(delta: float) -> void:
	var goal := 0.0
	if not _way.is_empty():
		var to := _way[0] - position
		to.y = 0.0
		var left := to.length()
		for k in range(1, _way.size()):
			left += _way[k - 1].distance_to(_way[k])
		if left < 3.0:
			running = false
		goal = RUN_SPEED if running else WALK_SPEED
		if left < 0.7:
			goal *= 0.55 + left * 0.6
		# (One turns a little before a corner when nothing is in between: no waiting on the spot.)
		if to.length() < (0.12 if _way.size() == 1 else 0.02) or (_way.size() > 1 and to.length() < 0.40 and world.walk.call("clear", position, _way[1])):
			_way.remove_at(0)
			if _way.is_empty():
				if _goal != Vector3.INF:
					_face = atan2(_goal.x - position.x, _goal.z - position.z)
				arrived.emit()
		else:
			_face = atan2(to.x, to.z)
	speed = move_toward(speed, goal, delta * (9.0 if goal > speed else 14.0))
	var turned := absf(angle_difference(model.rotation.y, _face))
	model.rotation.y = lerp_angle(model.rotation.y, _face, 1.0 - exp(-9.0 * delta))
	if speed > 0.02 and not _way.is_empty():
		var way := _way[0] - position
		way.y = 0.0
		# In a sharp turn it slows down.
		var step := way.normalized() * minf(way.length(), speed * delta * clampf(1.25 - turned * 0.5, 0.35, 1.0))
		position += step
		position.y = lerpf(position.y, world.walk.call("height_at", position), 1.0 - exp(-14.0 * delta))
		_step -= step.length()
		if _step <= 0.0:
			_step = 1.35 if running else 0.85
			AudioManager.play_footstep()
			if running:
				world.fx.call("puff", position + Vector3(0, 0.08, 0), Vector3(0, 0.35, 0) - way.normalized() * 0.5, 0.18, 0.5, Color(0.86, 0.76, 0.60, 0.45))
	if speed > 3.0:
		_play("Run")
		_rest = 3.0
	elif speed > 0.25:
		_play("Walk")
		_rest = 3.0
	else:
		_rest -= delta
		if _clip in ["Walk", "Run"]:
			_play("Idle")
			_rest = randf_range(3.0, 6.0)
		elif _rest <= 0.0:
			_play("Idle" if _clip != "Idle" else ["LookAround", "Wave", "LookAround", "Think"][randi() % 4])
			_rest = 2.6 if _clip != "Idle" else randf_range(4.0, 8.0)


func _doel_lives(delta: float) -> void:
	var side := Vector3(cos(_face), 0.0, -sin(_face))
	var ahead := Vector3(sin(_face), 0.0, cos(_face))
	_doel_wait -= delta
	if _doel_wait <= 0.0:
		_doel_wait = randf_range(6.0, 12.0)
		_doel_side = -_doel_side
	var goal := position + side * 1.15 * _doel_side - ahead * (0.35 if speed < 3.0 else 0.9)
	var high := 0.0
	if not _guide.is_empty() and not _guide_way.is_empty():
		goal = _guide_way[0].lerp(_guide_way[mini(1, _guide_way.size() - 1)], 0.5) if position.distance_to(_guide_way[0]) > 1.5 else _guide_way[mini(1, _guide_way.size() - 1)]
		goal = position + (goal - position).limit_length(3.4)
		high = 1.5 + 0.2 * sin(world.t * 3.0)
	if _dance > 0.0:
		_dance -= delta
		var a := _dance * 5.4
		goal = position + Vector3(cos(a) * 1.5, 0.0, sin(a) * 1.5)
		high = 1.7 + 0.4 * sin(a * 0.7)
	elif running and speed > 2.6:
		high = 1.35 + 0.15 * sin(world.t * 4.0)
	var gap := Vector2(goal.x - doel.position.x, goal.z - doel.position.z).length()
	_flying = high > 0.0 or gap > 2.4 or (_flying and gap > 0.5) or not world.walk.call("is_free", doel.position)
	if _flying and high <= 0.0:
		high = 1.0
	var pace := (6.4 if _flying else 2.5) * (1.6 if _dance > 0.0 else 1.0)
	if gap > (0.12 if _flying else 0.45):
		var way := Vector3(goal.x - doel.position.x, 0.0, goal.z - doel.position.z)
		var step := way.normalized() * minf(way.length(), minf(pace, 1.2 + gap * 2.4) * delta)
		doel.position.x += step.x
		doel.position.z += step.z
		_doel_turn = atan2(-way.z, way.x)
		_hop += delta * 9.0
	else:
		_hop = 0.0
		if not _flying:
			_doel_turn = atan2(-ahead.z, ahead.x) + 0.7 * _doel_side
	var ground: float = world.walk.call("height_at", doel.position)
	doel.position.y = lerpf(doel.position.y, ground + high, 1.0 - exp(-5.0 * delta)) if _flying else lerpf(doel.position.y, ground + 0.16 * absf(sin(_hop)), 1.0 - exp(-16.0 * delta))
	doel.rotation.y = lerp_angle(doel.rotation.y, _doel_turn, 1.0 - exp(-8.0 * delta))


## Golden sparks along the first metres of the way; there it ends.
func _lead(delta: float) -> void:
	var goal: Vector3 = Map.SPOTS[_guide][0]
	if Vector2(goal.x - position.x, goal.z - position.z).length() < 5.6:
		var id := _guide
		guide_to("")
		doel_plays()
		guided.emit(id)
		return
	while _guide_way.size() > 1 and position.distance_to(_guide_way[0]) < 1.6:
		_guide_way.remove_at(0)
	_spark -= delta
	if _spark > 0.0:
		return
	_spark = 0.35
	var last := position
	var far := 1.6 + fmod(world.t * 3.0, 6.0)
	for point in _guide_way:
		var piece := last.distance_to(point)
		if far <= piece:
			world.fx.call("_drop", last.move_toward(point, far) + Vector3(0, 0.15, 0), Vector3(0, 1.5, 0), 0.9, 0.16, Color("FFD54A"), true)
			return
		far -= piece
		last = point
