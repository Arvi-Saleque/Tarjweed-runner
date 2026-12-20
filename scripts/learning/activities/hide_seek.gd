extends "res://scripts/learning/activities/stage_activity.gd"
## লুকোচুরি (letter hide and seek) - a courtyard in the golden evening.
## Friends hide behind a bush, the haystack, a basket... each hiding place
## shows only a leafy "?". Doel calls a letter; the child explores: a tap on
## a hiding place makes it rustle and the friend peeks out holding a letter
## (looking is free, never a mistake). When the child finds the friend with
## the right letter, a tap on that letter catches them: they jump out
## laughing. Tapping a found friend with another letter only makes them
## giggle and wait. The places move every round.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const SPOTS: Array = [[-5.0, 0.2], [-1.8, 2.0], [1.6, 0.6], [4.8, 1.8], [0.0, -1.2]]

var _found: int = 0
var _revealed: Array[bool] = []
var _friends: Array[Node3D] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "লুকোচুরি"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "yard")
	stage.call("set_mood", "evening")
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


func _start_round(question: Dictionary) -> void:
	_friends.clear()
	super._start_round(question)
	_revealed.clear()
	for item in _items:
		_revealed.append(false)
		var label := item.get_node_or_null("Letter") as Control
		if label:
			label.visible = false
	for i in _things.size():
		_friends.append(null)


func _draw_item(ci: Control, index: int, letter_id: String, open: float, t: float) -> void:
	if index < _revealed.size() and not _revealed[index]:
		# A leafy "?" until the child looks there.
		var c := ci.size * 0.5
		ci.draw_circle(c, ci.size.x * 0.40, Color(0.25, 0.55, 0.25, 0.85))
		ci.draw_arc(c, ci.size.x * 0.40, 0.0, TAU, 28, Color(1, 1, 1, 0.8), 4.0)
		StoryArt.draw_text(ci, "?", c + Vector2(-14, -34 + 3.0 * sin(t * 3.0 + float(index))), 64.0, Color.WHITE)
		return
	super._draw_item(ci, index, letter_id, open, t)


func _on_item_pressed(index: int) -> void:
	if index < _revealed.size() and not _revealed[index] and not _round_locked:
		_peek(index)
		return
	super._on_item_pressed(index)


## Looking is free: the place rustles and the friend peeks out with a letter.
func _peek(index: int) -> void:
	_revealed[index] = true
	var spot := _things[index]
	var shake := create_tween()
	for k in 2:
		shake.tween_property(spot, "rotation:z", 0.08, 0.06)
		shake.tween_property(spot, "rotation:z", -0.08, 0.06)
	shake.tween_property(spot, "rotation:z", 0.0, 0.05)
	var meshes := [Props3D.duck(), Props3D.hen(), Props3D.doel()]
	var friend := stage.call("add_mesh", meshes[(index + _round) % meshes.size()], Vector3(0.7, 0.1, 0.6), 1.6, 0.4, spot) as Node3D
	_friends[index] = friend
	create_tween().tween_property(friend, "position:y", 0.6, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var label := _items[index].get_node_or_null("Letter") as Control
	if label:
		label.visible = true
	_items[index].scale = Vector2(0.7, 0.7)
	create_tween().tween_property(_items[index], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_right(index: int) -> void:
	var spot := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	var shake := create_tween()
	for k in 3:
		shake.tween_property(spot, "rotation:z", 0.1, 0.06)
		shake.tween_property(spot, "rotation:z", -0.1, 0.06)
	shake.tween_property(spot, "rotation:z", 0.0, 0.05)
	shake.tween_callback(func() -> void:
		var friend: Node3D = _friends[index] if index < _friends.size() else null
		if friend and is_instance_valid(friend):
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
	# The friend giggles and waits.
	var friend: Node3D = _friends[index] if index < _friends.size() else null
	if friend and is_instance_valid(friend):
		var hop := create_tween()
		hop.tween_property(friend, "position:y", 1.0, 0.12)
		hop.tween_property(friend, "position:y", 0.6, 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _restart() -> void:
	_found = 0
	super._restart()
