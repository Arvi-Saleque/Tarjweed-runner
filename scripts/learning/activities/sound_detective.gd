extends "res://scripts/learning/activities/place_activity.gd"
## শব্দ গোয়েন্দা (sound detective) - a 3D village lane with a row of huts,
## a letter bubble over every door. Doel plays a sound: which house is it?
## The child knocks (taps): the door shakes with a knock-knock; the right
## door swings open and a friend hops out (a duck, a hen, a doel) with a
## sparkle. A wrong door
## only knocks and stays shut. The houses are picked from letters that look
## or sound alike (and the ones this child mixes up), so the child really
## has to listen.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const FRONTS: Array[String] = ["front_mud", "front_blue", "front_pink", "front_green"]
const DOORS: Array[String] = ["leaf_blue", "leaf_red", "leaf_green", "leaf_violet", "leaf_gold", "leaf_teal"]



func _ready() -> void:
	if game_title.is_empty():
		game_title = "শব্দ গোয়েন্দা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	place = StagePresets.build(stage, "lane")
	_lower(60.0)
	add_watcher(stage.call("ground_point", Vector2(1450, 790)), 1.0, -0.6)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var house := Node3D.new()
	var spread := 3.6 if count <= 3 else 2.9
	house.position = Vector3((float(index) - float(count - 1) * 0.5) * spread, 0, -1.2)
	stage.world.add_child(house)
	var palette := DOORS.duplicate()
	palette.shuffle()
	stage.call("add_village", FRONTS[(index + _round) % FRONTS.size()], Vector3.ZERO, 1.0, 0.0, house)
	place.call("shade", house, 3.6)
	var hinge := Node3D.new()
	hinge.name = "Door"
	hinge.position = Vector3(-0.5, 0.02, 0.06)
	house.add_child(hinge)
	stage.call("add_village", palette[index % palette.size()], Vector3.ZERO, 1.0, 0.0, hinge)
	stage.call("add_nature", ["flower_red", "flower_yellow", "flower_purple"][index % 3], Vector3(-1.05, 0, 0.55), 1.0, 0.0, house)
	house.scale = Vector3.ONE * 0.05
	create_tween().tween_property(house, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06 * float(index))
	return house


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 3.35, 0)


func _knock(index: int) -> void:
	var house := _things[index]
	var door := house.get_node_or_null("Door") as Node3D
	if door == null:
		return
	var tween := create_tween()
	for k in 2:
		tween.tween_property(door, "position:z", 0.12, 0.06)
		tween.tween_property(door, "position:z", 0.06, 0.08)
		tween.tween_callback(AudioManager.play_ui_sound.bind(AudioManager.ui_click))


## Look-alike and sound-alike letters (and this child's own mix-ups) first.
func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var choices: Array[String] = [correct_id]
	for other in Mastery.confusable(correct_id, _pool):
		if choices.size() >= count:
			break
		if _fits_choice(other, choices):
			choices.append(other)
	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for other in others:
		if choices.size() >= count:
			break
		if _fits_choice(other, choices):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _on_right(index: int) -> void:
	_knock(index)
	var house := _things[index]
	var door := house.get_node_or_null("Door") as Node3D
	_release_bubble(index, _items[index].position + Vector2(0, -70), 0.4)
	var tween := create_tween()
	tween.tween_interval(0.35)
	if door:
		tween.tween_property(door, "rotation:y", -1.9, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_friend_hops_out.bind(house))
	tween.tween_interval(1.1)
	tween.tween_interval(0.3)
	tween.tween_callback(_round_done)


func _friend_hops_out(house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	var friend := place.call("critter", ["kid", "cat", "hen", "duckling"][randi() % 4], Vector3(0, 0.05, -0.1), 1.6, house) as Node3D
	var hop := create_tween()
	hop.tween_property(friend, "position", Vector3(0.1, 0.9, 1.1), 0.25).set_ease(Tween.EASE_OUT)
	hop.tween_property(friend, "position", Vector3(0.2, 0.0, 1.6), 0.25).set_ease(Tween.EASE_IN)
	hop.tween_property(friend, "rotation:y", TAU, 0.5)
	cheer(house.global_position + Vector3(0, 1.0, 0.8))
	AudioManager.play_coin_sound()


func _on_wrong(index: int) -> void:
	_knock(index)
	super._on_wrong(index)
