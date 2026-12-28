extends "res://scripts/learning/stages/scene.gd"
## IsleLifter - the blue book opens and a small machine stands up out of it (3.10): a wheel with yellow pots that takes water from a basin and pours it into a gutter higher up. The
## child turns the handle. It is our own simple model of how water is lifted, not a drawing of al-Jazari's; he himself is never shown.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const AT := Vector3(-3.6, 1.12, 1.5)
const BIG := 1.12
const TURNS := 10
var stage: Control
var place: Node3D
var _machine: Node3D
var _pots: Node3D
var _drops: Array[MeshInstance3D] = []
var _handle: Control
var _turned := 0
var _flow := 0.0
var _time := 0.0


func _build() -> void:
	stage = _stage()
	TownArea.next_state = {"bed": 1, "wheel": 0, "water": 0}
	place = TownArea.new()
	place.setup(stage, "falls")
	stage.call("look", Vector3(-2.4, 3.4, 6.4), Vector3(-3.6, 1.8, 0.6), 41.0)
	place.hero.position = Vector3(-6.0, 0.0, 1.9)
	place.hero.rotation.y = 0.9
	place.doel.position = Vector3(-5.2, 0.0, 3.0)
	place.put("low_table", Vector3(AT.x, 0.0, AT.z), 2.0)
	place.put("town_open_book", AT + Vector3(0.55, 0.0, -0.45), 0.78, 0.25)
	_machine = Node3D.new()
	_machine.position = AT + Vector3(-0.62, 0.0, 0.16)
	place.add_child(_machine)
	place.put("vale_trough", Vector3.ZERO, 0.62, 0.0, _machine)
	_pots = Node3D.new()
	_pots.position = Vector3(0.0, 0.72, 0.0)
	_machine.add_child(_pots)
	place.put("vale_pots", Vector3.ZERO, 0.62, 0.0, _pots)
	var ball := SphereMesh.new()
	ball.radius = 0.065
	ball.height = 0.13
	ball.radial_segments = 8
	ball.rings = 4
	for k in 14:
		var drop := MeshInstance3D.new()
		drop.mesh = ball
		drop.material_override = stage.call("plain", Color("5CC8EA"))
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop.visible = false
		_machine.add_child(drop)
		_drops.append(drop)
	_machine.scale = Vector3.ONE * 0.02


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	await _wait(0.8)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	place.sparkle(AT + Vector3(0.0, 0.8, 0.0), 18)
	create_tween().tween_property(_machine, "scale", Vector3.ONE * BIG, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _say("c10_remember", 3.0)
	await _say("c10_lift", 4.8)
	if _over or not is_inside_tree():
		return
	_doel.call("say", "c10_try", "", 2.6)
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(1250, 600)
	_root.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	_can_touch = true
	while _turned < TURNS and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over or not is_inside_tree():
		return
	_can_touch = false
	await _wait(0.6)
	stage.call("act", place.hero, "Celebrate", 1.8)
	await _say("c10_up", 3.6)
	_end(finished)


func _on_quarter() -> void:
	_turned += 1
	_flow = minf(1.0, _flow + 0.16)
	_pots.create_tween().tween_property(_pots, "rotation:z", _pots.rotation.z + PI * 0.25, 0.4)
	AudioManager.play_ui_sound(AudioManager.ui_click)


## The water: up in the pots at the left, down the gutter at the right, as much of it as the handle was turned.
func _process(delta: float) -> void:
	_time += delta * (0.25 + 0.35 * _flow)
	for k in _drops.size():
		var f := fmod(_time * 0.5 + float(k) / _drops.size(), 1.0)
		_drops[k].visible = _flow > 0.3 and float(k) / _drops.size() < _flow
		if f < 0.45:                          # up with the wheel
			var a := PI * 1.25 - f / 0.45 * PI * 0.85
			_drops[k].position = Vector3(cos(a) * 0.52, 0.72 + sin(a) * 0.52, 0.0)
		else:
			var g := (f - 0.45) / 0.55
			_drops[k].position = Vector3(lerpf(0.42, 1.56, g), lerpf(1.02, 0.34, pow(g, 1.25)), 0.02 * sin(k * 2.0))


## (For the bot of the tests: what it should touch now.)
func touch_here() -> Vector2:
	return _handle.position + _handle.size * 0.5 if is_instance_valid(_handle) else Vector2(800, 450)


func _try_touch(_at: Vector2) -> void:
	if is_instance_valid(_handle):
		_handle.emit_signal("quarter")
