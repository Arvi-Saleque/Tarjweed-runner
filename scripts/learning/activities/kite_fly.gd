extends "res://scripts/learning/activities/medals.gd"
## ঘুড়ি ওড়াই (level 1.12) - the child stands in the field with the spool, the kite is on the finger: where the
## finger goes, the kite sails, banking in the wind. Two golden rings hang in the sky, each round a
## letter; the kite is flown through the one that is heard. Beside a ring is no mistake: only a
## ring that was flown through counts. A touch on a ring lets the kite find the way itself.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const VIEW := [Vector3(0.6, 1.9, 10.8), Vector3(0.3, 3.9, -2.0), 50.0]
const DEEP := -1.6                    # the kite's own plane (z)

var _kite: Node3D
var _line: MeshInstance3D
var _want := Vector3(-0.6, 4.2, DEEP)
var _speed := Vector3.ZERO
var _spool: Node3D
var _free_at: float = 0.0             # after a wrong ring the kite is blown out of it first


func _ready() -> void:
	game_title = "ঘুড়ি ওড়াই"
	many = 5
	choices = 2
	task_find = "শুনে ঠিক চাকতিতে ওড়াও"
	super._ready()


func _make_place() -> void:
	place = Preset.build(stage, "field")
	place.call("add_effects")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-1.5, 0.0, 6.2), PI - 0.25, 1.25)
	_spool = place.call("put", "kite_spool", Vector3(-1.25, 0.72, 5.75), 1.0, 0.2, place)
	_kite = Kite.build(place, 1.35)
	_kite.position = _want
	_line = Kite.string(place)
	var sky := Control.new()
	sky.size = BASE_SIZE
	sky.gui_input.connect(_on_sky)
	_root.add_child(sky)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(0.6, 0.0, 6.4), 1.8, 1.9)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1290, 800))
	_doel.set("bubble_offset", Vector2(-40, -190))


func _on_sky(event: InputEvent) -> void:
	var at := Vector2.ZERO
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		at = (event as InputEventMouseButton).position
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		at = (event as InputEventMouseMotion).position
	else:
		return
	_still = 0.0
	_aim_at(at)


## Where the finger's line meets the kite's plane.
func _aim_at(at: Vector2) -> void:
	var eye: Vector3 = stage.camera.position
	var way: Vector3 = (stage.call("before", at, 5.0) as Vector3) - eye
	var hit := eye + way * ((DEEP - eye.z) / minf(-0.01, way.z))
	_want = Vector3(clampf(hit.x, -6.4, 7.0), clampf(hit.y, 1.6, 7.9), DEEP)


func _medal_size() -> float:
	return 1.12


func _spot(i: int, _n: int) -> Transform3D:
	var side := 1.0 if i == 0 else -1.0
	return Transform3D(Basis.from_euler(Vector3(0.12, 0.0, 0.0)), Vector3(0.4 + side * (3.4 + 0.5 * sin(_round * 2.0)), 3.75 + 0.8 * sin(_round * 1.7 + i * 2.4), DEEP - 0.25))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sky_ring", Vector3.ZERO, 1.02, 0.0, node)
	return node


## A touch on a ring: the kite sails there by itself.
func _pick(i: int) -> void:
	if i < _marks.size() and not _round_locked:
		_want = (_marks[i]["node"] as Node3D).position + Vector3(0.0, 0.0, 0.25)
		_still = 0.0


func _bad(i: int) -> void:
	super._bad(i)
	_free_at = _clock + 1.6
	_want = Vector3(0.4, 2.7, DEEP)


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	AudioManager.play_coin_sound()
	for k in 3:
		place.call("sparkle", node.position + Vector3(cos(k * 2.1), sin(k * 2.1), 0.2) * 1.0, 10)
	_want = Vector3(clampf(node.position.x * 0.5, -3.0, 3.0), 6.6, DEEP)
	var spin := create_tween()
	spin.tween_property(node, "scale", Vector3.ONE * 1.2, 0.2)
	spin.tween_property(node, "scale", Vector3.ONE, 0.2)
	spin.tween_interval(1.2)
	spin.tween_callback(func() -> void:
		_want = Vector3(0.4, 3.0, DEEP)
		_round_done())


func _process(delta: float) -> void:
	super._process(delta)
	if _kite == null:
		return
	# Light and a little late, as a kite is: a spring, and the wind.
	var wind := Vector3(0.35 * sin(_clock * 0.9), 0.22 * sin(_clock * 1.7), 0.0)
	_speed += ((_want + wind - _kite.position) * 5.2 - _speed * 3.1) * delta
	_kite.position += _speed * delta
	_kite.rotation = Vector3(-0.10 - clampf(_speed.y * 0.05, -0.3, 0.3), 0.0, clampf(-_speed.x * 0.13, -0.7, 0.7) + 0.05 * sin(_clock * 2.3))
	_spool.rotation.x += delta * _speed.length() * 1.5
	Kite.draw_string(_line, _spool.position + Vector3(0.0, 0.15, 0.0), _kite.position + Vector3(0.0, -0.1, 0.05), stage.camera.position, 0.7)
	if _part != "find" or _round_locked or _clock < _free_at:
		return
	for i in _marks.size():
		var ring: Vector3 = (_marks[i]["node"] as Node3D).position
		if Vector2(_kite.position.x - ring.x, _kite.position.y - ring.y).length() < 0.72:
			if _too_early():
				return
			super._pick(i)
			return


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _round != 1 or _round_locked or _still < 2.6:
		return
	var from: Vector2 = stage.call("project", _kite.position)
	HandArt.draw(ci, from + Vector2(150.0 * sin(t * 1.7), 60.0 * cos(t * 1.7)), 1.0, 1.0, 0.0)
