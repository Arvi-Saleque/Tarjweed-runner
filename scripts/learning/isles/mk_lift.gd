extends "res://scripts/learning/isles/mk_make.gd"
## বাঁশের লিফট মেরামত (3.6) - for every murakkab the child makes, one part of the lift is right again: the wheel sits fast, the rope lies on it, the handle is on. Then it turns
## the handle itself, and the fruit comes up from the ground to the village.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 6
const GROUND := 1.95
const PARTS := ["mk_lift_wheel", "mk_lift_rope", "mk_lift_handle"]
var _handle: Control
var _drum: Node3D
var _left := 0
signal _up


func _ready() -> void:
	game_title = "বাঁশের লিফট মেরামত"
	first_line = "mk_lift"
	if at.is_empty():
		at = "lift"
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
	TownArea.next_lift = 0
	super._build_scene()
	place.basket_held = true
	BambooIsle.hang(place, GROUND)
	place.basket_rope.visible = false
	place.put("wood_fruit", Vector3(0.0, -1.36, 0.0), 1.15, 0.0, place.basket)
	preload("res://scripts/learning/stage/stage_life.gd").add(place.life, ["rayhan", BambooIsle.ARM + Vector3(-1.0, 0.0, 0.9), "stay", {"face": 40, "size": 1.42, "clips": ["look", "wave", "talk"]}, true])


func _build_board() -> void:
	sheet(Rect2(560, 500, 540, 186)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(400, 706, 860, 180)).name = "Tray"


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	var wheel := BambooIsle.ARM + Vector3(1.6, 2.28, 0.7)
	AudioManager.play_impact()
	match _round:
		2:
			place.basket_rope.visible = true
			BambooIsle.hang(place, GROUND)
		3:
			var pivot := Node3D.new()
			pivot.position = BambooIsle.ARM + Vector3(-0.1, 0.95, 0.75)
			pivot.rotation.y = -0.5
			place.add_child(pivot)
			_drum = place.put("isle_crank", Vector3.ZERO, 0.62, 0.0, pivot)
	place.sparkle(wheel if _round < 3 else BambooIsle.ARM + Vector3(0.0, 1.0, 0.7), 16)
	place.act("rayhan", "wave")
	await say(PARTS[_round - 1], 2.4)


func _all_done() -> void:
	task("হাতল ঘোরাও!")
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	stage.call("look", Vector3(5.0, 7.0, 7.4), Vector3(-1.1, 4.9, -2.8), 50.0)
	_doel.call("say", "mk_turn", "", 2.2)
	_left = TURNS
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(MID + 210.0, 620)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _up
	_handle.queue_free()
	_handle = null
	joy(Vector2(MID, 420))
	place.act("rayhan", "wave")
	await say("mk_lift_done", 2.8)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	var from: float = place.basket.position.y
	var to := lerpf(BambooIsle.ROPE_AT.y - 0.35, GROUND, float(_left) / TURNS)
	create_tween().tween_method(func(y: float) -> void: BambooIsle.hang(place, y, 0.05 * sin(y * 5.0)), from, to, 0.45)
	_drum.create_tween().tween_property(_drum, "rotation:x", _drum.rotation.x + PI * 0.5, 0.4)
	if _left == 0:
		get_tree().create_timer(0.6).timeout.connect(func() -> void: _up.emit())


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
