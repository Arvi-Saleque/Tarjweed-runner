extends "res://scripts/learning/activities/medals.gd"
## নিজের বানানো সাঁকো পার (level 1.9) - the child walks over the bridge it built. The eye goes with it: from
## behind, from the side, from above. Three times a letter is asked on the way; then the other
## bank, and out of the mango trees an old paper comes flying.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const PaperMap = preload("res://scripts/learning/stage/paper_map.gd")
const STOPS: Array[float] = [2.2, -1.6, -5.4]
## Seen from the child: [the eye, what it looks at, angle].
const EYES := [[Vector3(-1.1, 2.3, 4.6), Vector3(0.2, 1.1, -3.4), 44.0], [Vector3(-6.4, 1.9, 1.6), Vector3(0.0, 0.7, -0.8), 42.0], [Vector3(1.3, 2.9, 4.4), Vector3(-0.1, 0.9, -3.0), 46.0], [Vector3(-2.5, 1.75, -2.4), Vector3(0.25, 1.05, 0.8), 46.0]]

var _bird: Node3D
var _paper: Node3D
var _eye_: Array = []
var _leg: int = 0
var _over_: bool = false


func _ready() -> void:
	game_title = "নিজের সাঁকো পার"
	many = STOPS.size()
	choices = 2
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("dusk", 0.05)
	place.call("bend")
	place.call("_still", 0.0)
	place.call("send_away", "butterfly")
	var span := Node3D.new()
	span.position = BridgeSpan.AT
	place.add_child(span)
	BridgeSpan.build(place, span)
	_hero = place.call("add_hero", Vector3(BridgeSpan.AT.x, 0.2, 5.6), PI, 1.15)
	_bird = stage.call("add_doel", Vector3(-1.0, 1.8, 4.2), 1.9, PI * 0.5)
	_paper = PaperMap.build(place, place, 0.9)
	_paper.position = Vector3(3.5, 6.0, -14.0)
	_paper.visible = false
	_eye_ = _want()
	stage.callv("look", _eye_)


func _seat() -> void:
	_doel.set("show_bird", false)
	_doel3d = _bird
	_doel.call("set_home", Vector2(1290, 760))
	_doel.set("bubble_offset", Vector2(-40, -190))


func _want() -> Array:
	var eye: Array = EYES[mini(_leg, EYES.size() - 1)]
	var at := Vector3(_hero.position.x, _hero.position.y, _hero.position.z)
	return [at + (eye[0] as Vector3), at + (eye[1] as Vector3), eye[2]]


## The child walks on to the next stop before the letter is asked.
func _next_round() -> void:
	if _round >= rounds_total:
		super._next_round()
		return
	_set_marks([])
	_retask("সাঁকোয় হেঁটে চলো")
	await _walk_to(STOPS[_round], 2.6)
	if is_inside_tree():
		_retask(task_find)
		super._next_round()


func _walk_to(z: float, seconds: float) -> void:
	stage.call("play_anim", _hero, ["Walk"] as Array[String])
	var from := _hero.position.z
	var step := [0.0]
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		var now := lerpf(from, z, f)
		_hero.position = Vector3(BridgeSpan.AT.x, maxf(0.2, BridgeSpan.height(now) if absf(now - BridgeSpan.AT.z) < BridgeSpan.HALF else 0.2), now)
		if absf(now - float(step[0])) > 0.75:
			step[0] = now
			AudioManager.play_sfx(load("res://assets/Audio/Gameplay/impact_sounds/footstep_grass_00%d.ogg" % (absi(int(now * 3.0)) % 5)), 0.2), 0.0, 1.0, seconds)
	await go.finished
	if is_inside_tree():
		stage.call("play_anim", _hero, ["Idle"] as Array[String])


func _medal_size() -> float:
	return 0.98


## Beside the way, as the eye of this leg sees it best.
func _spot(i: int, n: int) -> Transform3D:
	var eye := _want()
	var ahead := ((eye[1] as Vector3) - (eye[0] as Vector3)).normalized()
	var side := ahead.cross(Vector3.UP).normalized()
	var up := side.cross(ahead)
	return Transform3D(Basis(side, up, -ahead), (eye[0] as Vector3) + ahead * 4.6 + up * 0.62 + side * (1.0 if i == 0 else -1.0) * 1.62)


func _good(_i: int) -> void:
	stage.call("act", _bird, "WingCelebrate", 1.4)
	await get_tree().create_timer(1.3).timeout
	if is_inside_tree():
		_leg += 1
		_round_done()


func _finish() -> void:
	if _over_ or not mission_mode:
		super._finish()
		return
	_over_ = true
	_set_marks([])
	await _walk_to(-9.2, 3.2)
	if not is_inside_tree():
		return
	_hero.rotation.y = atan2(-2.5, -2.4)
	stage.call("act", _hero, "Celebrate", 1.6)
	_paper.visible = true
	var from := _paper.position
	var to := _hero.position + Vector3(-0.45, 1.25, -1.15)
	var face := Vector3(-2.5, 1.0, -2.4).normalized()   # its painted side to the eye
	var down := (-Vector3.UP + face * face.y).normalized()
	var held := Basis(face.cross(down), face, down).get_rotation_quaternion()
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		_paper.position = from.lerp(to, f) + Vector3(1.5 * sin(f * 8.0) * (1.0 - f), 0.6 * sin(f * 6.0) * (1.0 - f), 0.0)
		_paper.quaternion = Quaternion.from_euler(Vector3(2.0 + 0.5 * sin(f * 9.0), 1.8, 0.5 * sin(f * 11.0))).slerp(held, f)
		_paper.scale = Vector3.ONE * 0.8, 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(2.2).timeout
	if not is_inside_tree():
		return
	_doel.call("say", "s19_map", "", 5.0)
	await get_tree().create_timer(5.4).timeout
	if is_inside_tree():
		_finish()


func _process(delta: float) -> void:
	super._process(delta)
	if _hero == null:
		return
	var want := _want()
	var k := minf(1.0, delta * 2.0)
	_eye_ = [(_eye_[0] as Vector3).lerp(want[0], k), (_eye_[1] as Vector3).lerp(want[1], k), lerpf(_eye_[2], want[2], k)]
	stage.callv("look", _eye_)
	var by := _hero.position + Vector3(1.35, 1.75 + 0.12 * sin(_clock * 2.0), -1.1)
	_bird.position = _bird.position.lerp(by, minf(1.0, delta * 2.2))
