extends "res://scripts/learning/isles/mk_make.gd"
## ছোট্ট ক্রেন অপারেটর (3.4) - the child makes the murakkab out of its letters; that makes a section of the bridge ready, and with the handle the crane carries it to its place.
## Six sections, and the bridge is whole.

const Crank = preload("res://scripts/learning/isles/crank.gd")
const TURNS := 3
var _handle: Control
var _drum: Node3D
var _rope: MeshInstance3D
var _deck: Node3D
var _left := 0
signal _landed


func _ready() -> void:
	game_title = "ছোট্ট ক্রেন অপারেটর"
	first_line = "mk_bridge"
	eye = [Vector3(14.2, 6.6, 8.6), Vector3(19.8, 0.7, -5.2), 42.0]
	hero_at = Vector3(14.4, 0.0, -1.4)
	hero_turn = 1.3
	doel_at = Vector3(13.4, 0.0, -0.6)
	slots_at = Vector2(MID, 590.0)
	slot_gap = 176.0
	place_size = 150.0
	chips_y = 798.0
	chip_size = 142.0
	show_model = 0
	done_wait = 0.3
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_decks = 0
	super._build_scene()
	CoralIsle.crane(place, true)
	_drum = place.get_meta("crank")
	_rope = CoralIsle.rope(place)
	_rope.visible = false
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == "hakim":
			who["pos"] = Vector3(15.6, 0.0, -2.6)
			who["home"] = who["pos"]
			who["yaw"] = 0.6


func _build_board() -> void:
	sheet(Rect2(560, 500, 540, 186))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(400, 706, 860, 180))


func _done(_item: String) -> void:
	var k := _round - 1
	var hook := CoralIsle.BRIDGE_HOOK
	_deck = place.put("isle_deck", hook + Vector3(0.0, -1.9, 0.0), 1.0, CoralIsle.BRIDGE_TURN)
	_rope.visible = true
	_carry(hook + Vector3(0.0, -1.9, 0.0))
	for one: Control in [_made]:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	task("হাতল ঘোরাও!")
	if k == 0:
		_doel.call("say", "mk_turn", "", 2.2)
	_left = TURNS
	_handle = Crank.new().setup(200.0)
	_handle.position = Vector2(MID - 100.0, 690)
	board.add_child(_handle)
	_handle.connect("quarter", _on_quarter.bind(k))
	_round_started = _clock
	await _landed
	if is_instance_valid(_handle):
		_handle.queue_free()
	_handle = null


func _carry(at: Vector3) -> void:
	_deck.position = at
	CoralIsle.stretch(_rope, CoralIsle.BRIDGE_HOOK, at + Vector3(0.0, 0.7, 0.0))


func _on_quarter(k: int) -> void:
	if _left <= 0:
		return
	_left -= 1
	var from := _deck.position
	var start := CoralIsle.BRIDGE_HOOK + Vector3(0.0, -1.9, 0.0)
	var to := CoralIsle.deck_at(k)
	var f := 1.0 - float(_left) / TURNS
	var next := start.lerp(to + Vector3(0.0, 0.9 * (1.0 - f), 0.0), f)
	var go := create_tween()
	go.tween_method(_carry, from, next, 0.45).set_trans(Tween.TRANS_SINE)
	_drum.create_tween().tween_property(_drum, "rotation:x", _drum.rotation.x + PI * 0.5, 0.4)
	if _left == 0:
		go.tween_callback(func() -> void:
			AudioManager.play_impact()
			place.sparkle(to + Vector3(0.0, 0.4, 0.0), 12)
			place.act("hakim", "wave")
			stage.call("act", place.hero, "Celebrate", 1.2)
			_rope.visible = false
			_landed.emit())


func _all_done() -> void:
	await say("mk_bridge_done", 2.8)


func right_move() -> Array:
	if is_instance_valid(_handle) and _left > 0:
		return ["tap", _handle.position + _handle.size * 0.5, Vector2.ZERO]
	return super.right_move()
