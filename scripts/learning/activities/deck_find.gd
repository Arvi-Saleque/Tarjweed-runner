extends "res://scripts/learning/activities/medals.gd"
## বাঁশের দুই বন্ধু (level 1.8) - in the morning two new letters stand on pieces of the bridge's deck in
## the grass. First they are met, then found by their sound, among letters from yesterday.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const VIEW := [Vector3(0.0, 2.6, 11.6), Vector3(0.0, 1.5, 0.0), 38.0]


func _ready() -> void:
	game_title = "বাঁশের দুই বন্ধু"
	meet = true
	line_meet = "deck_meet"
	line_find = "deck_find"
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("dusk", 0.22)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	_hero = place.call("add_hero", Vector3(-3.5, 0.2, 5.0), 0.7, 1.34)
	place.call("add_maker", Vector3(3.6, 0.2, 3.4), -25.0, ["idle", "talk", "wave"])


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.35, 0.2, 5.5), 2.1, 2.75)
	_doel.call("set_home", Vector2(1330, 640))
	_doel.set("bubble_offset", Vector2(-70, -260))


func _medal_size() -> float:
	return 1.42 if _marks.size() < 3 and _part != "find" else 1.34


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * (2.9 if n == 2 else 2.15), 0.2, 4.3))


## A tied piece of deck, the frame stands on it.
func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	var deck := place.call("put", "bamboo_deck", Vector3(0.0, -0.02, 0.0), 0.52, 0.0, node) as Node3D
	deck.scale = Vector3(0.50, 0.52, 0.52)
	deck.rotation.y = 0.10 * sin(i * 2.0 + _round)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.62, 0.0)
	node.add_child(on)
	return on


func _good(i: int) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var node: Node3D = _marks[i]["node"]
	var hop := create_tween()
	hop.tween_property(node, "position:y", 0.55, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hop.tween_property(node, "position:y", 0.2, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	hop.tween_interval(1.1)
	hop.tween_callback(_round_done)
