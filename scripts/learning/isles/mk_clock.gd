extends "res://scripts/learning/isles/mk_make.gd"
## নিজের হাতে ঘড়ি বানাই, and পানির ঘড়ি (3.14) - on the bench of the workshop a small water clock grows: for every murakkab made one part of it comes to its place (the bowl above, its
## outlet and the bowl below, the float, the pointer). Then the child turns the tap: the water goes down drop by drop, the float comes up, and the pointer moves. It is a simple model
## for children, not a copy of an old clock.

const Crank = preload("res://scripts/learning/isles/crank.gd")
const AT := Vector3(-3.3, 0.98, -2.3)
const BIG := 1.15
const TURNS := 8
const PARTS := ["mk_clock_top", "mk_clock_low", "mk_clock_float", "mk_clock_hand"]
var _rig: Node3D
var _parts: Array = []                    # what comes with each round
var _high: Node3D                          # the water above and below
var _low: Node3D
var _float: Node3D
var _hand: Node3D
var _drops: Array[MeshInstance3D] = []
var _handle: Control
var _left := 0
var _gone := 0.0                           # how much of the water has gone down
signal _full


func _ready() -> void:
	game_title = "নিজের হাতে ঘড়ি বানাই"
	first_line = "mk_clock"
	clean_board = true
	at = "shop_table"
	slots_at = Vector2(MID, 640.0)
	place_size = 140.0
	chips_y = 806.0
	chip_size = 134.0
	show_model = 0
	slots_room = 640.0
	chips_room = 880.0
	done_wait = 0.4
	super._ready()


func _build_scene() -> void:
	super._build_scene()
	place.put("low_table", Vector3(AT.x, 0.0, AT.z), 1.75)
	_rig = Node3D.new()
	_rig.position = AT
	_rig.scale = Vector3.ONE * BIG
	place.add_child(_rig)
	place.put("gear_stand", Vector3.ZERO, 1.0, 0.0, _rig)
	var top := place.put("gear_bowl", Vector3(0.0, 1.42, 0.0), 1.0, 0.0, _rig) as Node3D
	var low := place.put("gear_bowl", Vector3(0.0, 0.62, 0.0), 1.0, 0.0, _rig) as Node3D
	_high = place.put("gear_water", Vector3(0.0, 1.38, 0.0), 1.0, 0.0, _rig)
	_low = place.put("gear_water", Vector3(0.0, 0.30, 0.0), 0.6, 0.0, _rig)
	_float = place.put("gear_float", Vector3(0.0, 0.36, 0.0), 1.0, 0.0, _rig)
	_hand = place.put("gear_hand_h", Vector3(0.98, 1.0, 0.13), 0.42, 0.0, _rig)
	_hand.rotation.z = 2.2
	_parts = [[top, _high], [low], [_float], [_hand]]
	for part: Array in _parts:
		for one: Node3D in part:
			one.visible = false
	_low.visible = false
	var ball := SphereMesh.new()
	ball.radius = 0.03
	ball.height = 0.07
	ball.radial_segments = 8
	ball.rings = 4
	for k in 4:
		var drop := MeshInstance3D.new()
		drop.mesh = ball
		drop.material_override = stage.call("plain", Color("56C2EA"))
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop.visible = false
		_rig.add_child(drop)
		_drops.append(drop)


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166)).name = "Tray"


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	_put_away(false, 0.0)
	for one: Node3D in _parts[mini(_round, _parts.size()) - 1]:
		var home := one.position
		one.visible = true
		one.position = home + Vector3(-1.1, 0.5, 0.5)
		one.create_tween().tween_property(one, "position", home, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_impact()
	place.sparkle(AT + Vector3(0.0, 1.3, 0.3), 14)
	await say(PARTS[mini(_round, PARTS.size()) - 1], 2.4)


func _all_done() -> void:
	task("কল ঘোরাও!")
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	stage.call("look", Vector3(-2.7, 2.7, 1.9), Vector3(-2.9, 1.95, -2.3), 40.0)
	_doel.call("say", "mk_clock_tap", "", 2.8)
	_low.visible = true
	_left = TURNS
	_handle = Crank.new().setup(200.0)
	_handle.position = Vector2(MID + 230.0, 640)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _full
	_handle.queue_free()
	_handle = null
	joy(Vector2(MID, 420))
	await say("c14_moves", 3.0)
	await say("c14_time", 3.6)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	create_tween().tween_property(self, "_gone", 1.0 - float(_left) / TURNS, 0.8)
	if _left == 0:
		get_tree().create_timer(1.1).timeout.connect(func() -> void: _full.emit())


func _process(delta: float) -> void:
	super._process(delta)
	if _low == null or not _low.visible:
		return
	_high.position.y = lerpf(1.38, 1.14, _gone)
	_high.scale = Vector3.ONE * lerpf(1.0, 0.55, _gone)
	_low.position.y = lerpf(0.30, 0.56, _gone)
	_low.scale = Vector3.ONE * lerpf(0.35, 0.96, _gone)
	_float.position.y = lerpf(0.34, 0.60, _gone) + 0.006 * sin(_clock * 3.0)
	_hand.rotation.z = lerpf(2.2, -1.3, _gone)
	for k in _drops.size():
		var f := fmod(_clock * 0.9 + float(k) / _drops.size(), 1.0)
		_drops[k].visible = _gone > 0.0 and _gone < 0.99
		_drops[k].position = Vector3(0.0, lerpf(1.0, _low.position.y, f * f), 0.0)


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
