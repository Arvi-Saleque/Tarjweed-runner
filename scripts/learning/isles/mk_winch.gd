extends "res://scripts/learning/isles/mk_make.gd"
## একসঙ্গে কাজ করি (3.8) - two winches on the cliff: the child stands at one, Rayhan at the other. Every murakkab made turns both, the ropes grow tight and the fallen part of the
## bridge comes up a piece. The last piece they do by hand, together. Nothing is timed: Rayhan always turns when the child does.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 6
const MINE := Vector3(13.2, 2.55, -4.9)
const HIS := Vector3(14.3, 2.5, -3.2)
var _drums: Array[Node3D] = []
var _handle: Control
var _left := 0
var _f := 0.0
signal _up


func _ready() -> void:
	game_title = "একসঙ্গে কাজ করি"
	first_line = "mk_winch"
	if at.is_empty():
		at = "cliff"
	slots_at = Vector2(MID, 590.0)
	slot_gap = 176.0
	place_size = 150.0
	chips_y = 798.0
	chip_size = 142.0
	show_model = 0
	slots_room = 520.0
	chips_room = 830.0
	done_wait = 0.3
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"cable": 1, "bridge": 0}
	super._build_scene()
	BambooIsle.raise_deck(place, 0.0, 4)
	for at_: Vector3 in [MINE, HIS]:
		place.put("wood_winch", at_, 0.85, -0.5)
		_drums.append(place.put("isle_crank", at_ + Vector3(0.0, 0.81, 0.0), 0.62, -0.5))
	preload("res://scripts/learning/stage/stage_life.gd").add(place.life, ["rayhan", HIS + Vector3(0.9, 0.0, 0.7), "stay", {"face": -130, "size": 1.42, "clips": ["look", "talk", "look"]}, true])


func _build_board() -> void:
	sheet(Rect2(560, 500, 540, 186)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(400, 706, 860, 180)).name = "Tray"


## Both winches turn, the deck comes up to `f`.
func _wind(f: float, seconds: float) -> void:
	var from := _f
	_f = f
	AudioManager.play_impact()
	for drum in _drums:
		drum.create_tween().tween_property(drum, "rotation:x", drum.rotation.x + PI, seconds)
	create_tween().tween_method(func(k: float) -> void: BambooIsle.raise_deck(place, k, 4), from, f, seconds).set_trans(Tween.TRANS_SINE)


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	place.act("rayhan", "talk")
	_wind(0.7 * _round / rounds_total, 1.2)
	await wait(1.4)


func _all_done() -> void:
	task("একসাথে হাতল ঘোরাও!")
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	_doel.call("say", "mk_winch_turn", "", 2.6)
	_left = TURNS
	_handle = Crank.new().setup(210.0)
	_handle.position = Vector2(MID - 105.0, 650)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter)
	await _up
	_handle.queue_free()
	_handle = null
	place.sparkle(BambooIsle.HANG + Vector3(5.0, 0.4, -0.6), 24)
	joy(Vector2(MID, 420))
	place.act("rayhan", "wave")
	await say("mk_winch_done", 2.8)


func _on_quarter() -> void:
	if _left <= 0:
		return
	_left -= 1
	_wind(1.0 - 0.3 * _left / TURNS, 0.45)
	if _left == 0:
		get_tree().create_timer(0.7).timeout.connect(func() -> void: _up.emit())


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
