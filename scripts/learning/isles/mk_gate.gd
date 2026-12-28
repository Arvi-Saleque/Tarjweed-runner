extends "res://scripts/learning/isles/mk_make.gd"
## মহাজলকপাট (3.12) - up in the daylight before the great gate of the lake. Every murakkab made draws one bolt of the gate; when all are drawn it is ready to be turned.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
var _bolts: Array[Node3D] = []


func _ready() -> void:
	game_title = "মহাজলকপাট"
	first_line = "mk_gate"
	if at.is_empty():
		at = "gate"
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
	TownArea.next_state = {"bed": 1, "wheel": 1, "spokes": 1, "water": 0}
	super._build_scene()
	for k in 3:
		var bolt := place.put("vale_spoke", FallsIsle.GATE + Vector3(-0.6, 0.75 + 0.75 * k, 0.30), 1.5) as Node3D
		bolt.rotation.z = -PI * 0.5
		_bolts.append(bolt)


func _build_board() -> void:
	sheet(Rect2(560, 500, 540, 186))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(400, 706, 860, 180))


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	if _round > _bolts.size():
		return
	var bolt := _bolts[_round - 1]
	var out := create_tween()
	out.tween_property(bolt, "position:x", bolt.position.x - 2.6, 0.8).set_trans(Tween.TRANS_CUBIC)
	out.tween_property(bolt, "scale", Vector3.ONE * 0.01, 0.2)
	AudioManager.play_impact()
	place.sparkle(FallsIsle.GATE + Vector3(0.0, 0.8 + 0.75 * (_round - 1), 0.8), 14)
	await wait(0.9)


func _all_done() -> void:
	joy(Vector2(MID, 420))
	await say("mk_gate_done", 2.6)
