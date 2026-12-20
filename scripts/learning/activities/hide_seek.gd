extends "res://scripts/learning/activities/stage_activity.gd"
## লুকোচুরি (letter hide and seek) - friends hide round the courtyard:
## behind a bush, the haystack, a clay pot, a basket. Each hiding place has
## a letter bubble peeking out. Doel calls a letter; tapping the right place
## makes it shake and a friend jumps out laughing. A wrong place only
## rustles (and nobody is there yet). The places move every round.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const SPOTS: Array = [[-5.0, 0.2], [-1.8, 2.0], [1.6, 0.6], [4.8, 1.8], [0.0, -1.2]]

var _found: int = 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "লুকোচুরি"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "yard")
	stage.call("look", Vector3(0.0, 5.0, 11.5), Vector3(0.0, 1.0, -1.0), 46.0)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var order: Array = range(SPOTS.size())
	seed(_round * 31 + 7)
	order.shuffle()
	randomize()
	var spot: Array = SPOTS[int(order[index % order.size()])] if count <= SPOTS.size() else SPOTS[index % SPOTS.size()]
	var root := Node3D.new()
	root.position = Vector3(float(spot[0]), 0, float(spot[1]))
	stage.world.add_child(root)
	match (index + _round) % 4:
		0:
			stage.call("add_bush", Vector3.ZERO, 1.6, Color("3E8E41"), root)
		1:
			stage.call("add_village", "haystack", Vector3.ZERO, 0.55, 0.0, root)
		2:
			stage.call("add_mesh", Props3D.basket(), Vector3.ZERO, 1.6, 0.0, root)
		_:
			stage.call("add_bush", Vector3.ZERO, 1.4, Color("2F7D3B"), root)
			stage.call("add_kit", "kit_flower_red", Vector3(0.6, 0, 0.5), 0.7, 0.0, root)
	return root


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0.5, 1.9, 0)


func _on_right(index: int) -> void:
	var spot := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	var shake := create_tween()
	for k in 3:
		shake.tween_property(spot, "rotation:z", 0.1, 0.06)
		shake.tween_property(spot, "rotation:z", -0.1, 0.06)
	shake.tween_property(spot, "rotation:z", 0.0, 0.05)
	shake.tween_callback(func() -> void:
		var meshes := [Props3D.duck(), Props3D.hen(), Props3D.doel()]
		var friend := stage.call("add_mesh", meshes[(_found + index) % meshes.size()], Vector3(0, 0.3, 0.2), 1.8, 0.0, spot) as Node3D
		var jump := create_tween()
		jump.tween_property(friend, "position", Vector3(0.6, 1.6, 1.0), 0.25).set_ease(Tween.EASE_OUT)
		jump.tween_property(friend, "position", Vector3(1.0, 0.0, 1.4), 0.25).set_ease(Tween.EASE_IN)
		jump.tween_property(friend, "rotation:y", TAU, 0.4)
		sparkle(spot.position + Vector3(0, 1.0, 0.5))
		AudioManager.play_coin_sound()
		_found += 1)
	shake.tween_interval(1.0)
	shake.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)


func _restart() -> void:
	_found = 0
	super._restart()
