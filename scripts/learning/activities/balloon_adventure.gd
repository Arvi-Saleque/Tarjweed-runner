extends "res://scripts/learning/activities/stage_activity.gd"
## বেলুনের অভিযান (balloon adventure) - high over green hills the child's
## hot-air balloon floats; colourful balloons drift nearby, each with a
## letter bubble. A letter plays; the right balloon sails over and ties on
## to the basket, and the big balloon rises a little higher toward the
## clouds. A wrong balloon only bobs. Balloon colours change every round.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50"), Color("2EC4B6")]

var _ship: Node3D
var _tied: Array[Node3D] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "বেলুনের অভিযান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "sky")
	# The child's own hot-air balloon: a big striped envelope over a basket.
	_ship = Node3D.new()
	_ship.position = Vector3(-6.0, 3.0, -2.0)
	stage.world.add_child(_ship)
	stage.call("add_mesh", Props3D.balloon(Color("E2373E")), Vector3(0, 0.6, 0), 4.2, 0.0, _ship)
	stage.call("add_mesh", Props3D.balloon(Color("F2B233")), Vector3(0, 0.75, 0.02), 3.6, 0.6, _ship)
	stage.call("add_mesh", Props3D.basket(), Vector3(0, -0.9, 0), 1.2, 0.0, _ship)
	stage.call("bob", _ship, 0.25, 0.8)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var palette := COLORS.duplicate()
	palette.shuffle()
	var x := -0.5 + (float(index) - float(count - 1) * 0.5) * 3.0 + 2.5
	var balloon := stage.call("add_mesh", Props3D.balloon(palette[index % palette.size()]), Vector3(x, 5.0 + 0.8 * float(index % 2), 0.0), 1.8) as Node3D
	stage.call("bob", balloon, 0.3, 1.1 + 0.2 * float(index), float(index))
	return balloon


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, -0.3, 1.2)


func _on_right(index: int) -> void:
	var balloon := _things[index]
	stage.call("unbob", balloon)
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.3)
	var target := _ship.position + Vector3(1.0 + 0.4 * float(_tied.size() % 3), 2.0 + 0.5 * float(_tied.size() / 3), 0.4)
	var tween := create_tween()
	tween.tween_property(balloon, "position", target, 0.8).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(balloon, "scale", Vector3.ONE * 0.9, 0.8)
	tween.tween_callback(func() -> void:
		var idx := _things.find(balloon)
		if idx >= 0:
			_things[idx] = null
		balloon.reparent(_ship)
		_tied.append(balloon)
		sparkle(target)
		AudioManager.play_coin_sound()
		stage.call("unbob", _ship)
		var rise := create_tween()
		rise.tween_property(_ship, "position:y", _ship.position.y + 0.35, 0.6).set_trans(Tween.TRANS_SINE)
		rise.tween_callback(func() -> void: stage.call("bob", _ship, 0.25, 0.8)))
	tween.tween_interval(0.9)
	tween.tween_callback(_round_done)


func _restart() -> void:
	for balloon in _tied:
		if is_instance_valid(balloon):
			balloon.queue_free()
	_tied.clear()
	super._restart()
