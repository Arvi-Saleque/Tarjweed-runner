extends "res://scripts/learning/isles/mk_make.gd"
## দড়ি টানটান করি (3.19) - the hanging bridge swings, for one of its ropes is slack. Every murakkab made frees a part of the winch; then the child turns it, the rope winds up, and the
## bridge grows quiet.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 8
var _handle: Control
var _left := 0
signal _firm


func _ready() -> void:
	game_title = "দড়ি টানটান করি"
	first_line = "mk_tight"
	if at.is_empty():
		at = "bridge_foot"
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
	TownArea.next_state = {"dial": 1, "toy": 1, "tight": 0, "mill": 0}
	super._build_scene()
	for k in 4:
		SailsIsle.lantern(place, k)


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166)).name = "Tray"


func _wind(by: float, seconds: float) -> void:
	var drum: Node3D = place.own["drum"]
	drum.create_tween().tween_property(drum, "rotation:x", drum.rotation.x + by, seconds)
	AudioManager.play_impact()


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	_wind(PI, 0.8)
	place.sparkle(SailsIsle.FRAME + Vector3(0.2, 1.4, -2.2), 14)
	await wait(1.0)


func _all_done() -> void:
	task("হাতল ঘোরাও!")
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	_doel.call("say", "mk_turn", "", 2.2)
	_left = TURNS
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(MID - 105.0, 650)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _firm
	_handle.queue_free()
	_handle = null
	joy(Vector2(MID, 420))
	await say("c19_tight", 3.0)
	await say("c19_go", 2.2)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	_wind(PI * 0.5, 0.4)
	place.own["tight"] = 1.0 - float(_left) / TURNS
	if _left == 0:
		get_tree().create_timer(0.8).timeout.connect(func() -> void: _firm.emit())


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
