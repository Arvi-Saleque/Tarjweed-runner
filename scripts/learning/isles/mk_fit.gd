extends "res://scripts/learning/isles/mk_make.gd"
## গিয়ার মেলাও (3.15) - every murakkab made brings a toothed wheel out of the toolbox. Then: which of the three fits on the empty axle? One tries; what is too small or too large does not
## reach or does not go on. The right one snaps in, and the child turns the works: one wheel goes round, and the other goes round the other way.

const GearsIsle = preload("res://scripts/learning/isles/gears_isle.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 8
const SIZES := [["gear_small", 1.35], ["gear_mid", 1.0], ["gear_big", 0.72]]      # one of them is right: its size is that of the empty place
var _cogs: Array[Node3D] = []
var _home: Array[Vector3] = []
var _choosing := false
var _handle: Control
var _left := 0
var _angle := 0.0
signal _fits
signal _turned


func _ready() -> void:
	game_title = "গিয়ার মেলাও"
	first_line = "mk_fit"
	if at.is_empty():
		at = "giant"
	slots_at = Vector2(MID, 640.0)
	place_size = 140.0
	chips_y = 806.0
	chip_size = 134.0
	show_model = 0
	slots_room = 640.0
	chips_room = 880.0
	done_wait = 0.4
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"gate": 1, "giant": 0, "tower": 0}
	super._build_scene()
	place.own["held"] = true
	for k in SIZES.size():
		_home.append(Vector3(10.0 + 2.6 * k, 0.95 + 0.30 * k, 0.6))
		var cog := place.put(SIZES[k][0], _home[k], SIZES[k][1]) as Node3D
		cog.visible = false
		_cogs.append(cog)


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166)).name = "Tray"


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	AudioManager.play_impact()
	place.sparkle(GearsIsle.BOX + Vector3(0.0, 1.2, 0.4), 14)
	if _round <= _cogs.size():
		var cog := _cogs[_round - 1]
		var full := cog.scale
		cog.visible = true
		cog.position = GearsIsle.BOX + Vector3(0.0, 1.0, 0.5)
		cog.scale = full * 0.1
		var out := cog.create_tween().set_parallel()
		out.tween_property(cog, "position", _home[_round - 1], 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		out.tween_property(cog, "scale", full, 0.8)
	await wait(1.0)


func _all_done() -> void:
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	task("কোনটা এখানে বসবে?")
	_doel.call("say", "mk_fit_which", "", 3.0)
	_choosing = true
	await _fits
	_choosing = false
	AudioManager.play_impact()
	joy(Vector2(MID, 420))
	await wait(1.0)
	task("হাতল ঘোরাও!")
	_doel.call("say", "mk_turn", "", 2.2)
	_left = TURNS
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(MID - 105.0, 650)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _turned
	_handle.queue_free()
	_handle = null
	joy(Vector2(MID, 420))
	await say("c15_both", 3.6)


func _place_of(k: int) -> Vector2:
	return stage.camera.unproject_position(_cogs[k].position)


func _input(event: InputEvent) -> void:
	if not _choosing or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	var best := -1
	for k in _cogs.size():
		if _place_of(k).distance_to(at_) < 130.0 and (best < 0 or _place_of(k).distance_to(at_) < _place_of(best).distance_to(at_)):
			best = k
	if best >= 0:
		_try(best)


## The wheel goes to the axle; only the right one stays there.
func _try(k: int) -> void:
	_choosing = false
	var cog := _cogs[k]
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var go := cog.create_tween()
	go.tween_property(cog, "position", GearsIsle.AXLE_MID + Vector3(0.0, 0.0, 1.0), 0.6).set_trans(Tween.TRANS_CUBIC)
	go.tween_property(cog, "position", GearsIsle.AXLE_MID + Vector3(0.0, 0.0, 0.0 if k == 1 else 0.5), 0.25).set_trans(Tween.TRANS_BACK)
	await go.finished
	if not is_inside_tree():
		return
	if k == 1:
		cog.visible = false
		(place.own["mid"] as Node3D).visible = true
		place.sparkle(GearsIsle.AXLE_MID + Vector3(0.0, 0.0, 0.8), 20)
		_fits.emit()
		return
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_doel.call("say", "mk_fit_small" if k == 0 else "mk_fit_large", "", 2.4)
	var back := cog.create_tween()
	back.tween_property(cog, "rotation:z", cog.rotation.z + 0.3, 0.15)
	back.tween_property(cog, "position", _home[k], 0.6).set_trans(Tween.TRANS_CUBIC)
	await back.finished
	_choosing = true


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	create_tween().tween_property(self, "_angle", _angle + 0.55, 0.5)
	if _left == 0:
		get_tree().create_timer(0.8).timeout.connect(func() -> void: _turned.emit())


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("big"):
		if _handle == null and _left == 0 and (place.own["mid"] as Node3D).visible and _angle > 0.0:
			_angle += delta * 0.6
		GearsIsle.turn(place, _angle)


func right_move() -> Array:
	if _choosing:
		return ["tap", _place_of(1), Vector2.ZERO]
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
