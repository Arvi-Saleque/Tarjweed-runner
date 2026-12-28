extends "res://scripts/learning/isles/mk_make.gd"
## দড়ির চাকা মেরামত (3.7) - at the station with the red roof. For every murakkab made one thing is right again: the wheel is on its axle, the cable lies on it, the pin holds it.
## Then the child turns the handle, the wheel goes round, and the cabin comes along the cable.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 6
const PARTS := ["mk_cable_wheel", "mk_cable_rope", "mk_cable_pin"]
var _handle: Control
var _left := 0
signal _here


func _ready() -> void:
	game_title = "দড়ির চাকা মেরামত"
	first_line = "mk_cable"
	if at.is_empty():
		at = "station"
	slots_at = Vector2(MID, 590.0)
	slot_gap = 176.0
	place_size = 150.0
	chips_y = 798.0
	chip_size = 142.0
	show_model = 0
	slots_room = 520.0
	chips_room = 830.0
	done_wait = 0.4
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"cable": 0}
	super._build_scene()
	place.own["held"] = true
	preload("res://scripts/learning/stage/stage_life.gd").add(place.life, ["rayhan", BambooIsle.STATION + Vector3(1.0, 0.0, 2.2), "stay", {"face": -50, "size": 1.42, "clips": ["look", "talk", "wave"]}, true])


func _build_board() -> void:
	sheet(Rect2(560, 500, 540, 186)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(400, 706, 860, 180)).name = "Tray"


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	AudioManager.play_impact()
	var wheel: Node3D = place.own["wheel"]
	match _round:
		1:
			wheel.visible = true
			var full := wheel.position
			wheel.position = full + Vector3(-2.2, 0.0, 1.8)
			create_tween().tween_property(wheel, "position", full, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		2:
			(place.own["line"] as Node3D).visible = true
	place.sparkle(BambooIsle.STATION + Vector3(0.0, 2.0, 0.8), 16)
	place.act("rayhan", "wave")
	await say(PARTS[_round - 1], 2.4)


func _all_done() -> void:
	task("হাতল ঘোরাও!")
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	stage.call("look", Vector3(10.4, 4.9, 13.4), Vector3(7.8, 1.9, 1.4), 48.0)
	_doel.call("say", "mk_turn", "", 2.2)
	(place.own["cabin"] as Node3D).visible = true
	BambooIsle.ride(place, 0.42)
	_left = TURNS
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(MID - 105.0, 650)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _here
	_handle.queue_free()
	_handle = null
	joy(Vector2(MID, 420))
	place.act("rayhan", "wave")
	await say("mk_cable_done", 2.8)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	create_tween().tween_method(func(f: float) -> void: BambooIsle.ride(place, f, 0.05 * sin(f * 60.0)), lerpf(0.10, 0.42, float(_left + 1) / TURNS), lerpf(0.10, 0.42, float(_left) / TURNS), 0.55)
	var wheel: Node3D = place.own["wheel"]
	wheel.create_tween().tween_property(wheel, "rotation:z", wheel.rotation.z + PI * 0.5, 0.5)
	if _left == 0:
		get_tree().create_timer(0.8).timeout.connect(func() -> void: _here.emit())


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
