extends "res://scripts/learning/activities/stage_activity.gd"
## ফলের বাগান (fruit garden) - a mango and jackfruit garden in the morning.
## Ripe fruit hang on the big tree, each with a letter bubble. A letter
## plays; the right fruit drops with a bounce and rolls into the basket. A
## wrong fruit only swings on its stalk.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const BASKET := Vector3(-3.6, 0.0, 2.6)
const FRUITS: Array[String] = ["mango", "jackfruit", "lichi", "apple"]

var _picked: int = 0
var _in_basket: Array[Node3D] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "ফলের বাগান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "orchard")
	stage.call("add_village", "mango", Vector3(0.6, 0, -2.2), 1.15, 0.2)
	stage.call("add_mesh", Props3D.basket(), BASKET, 1.2)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var spread := 5.6 / float(maxi(1, count - 1)) if count > 1 else 0.0
	var x := -2.4 + spread * float(index)
	var y := 2.6 + 0.7 * float((index + 1) % 2)
	var fruit := stage.call("add_mesh", Props3D.fruit(FRUITS[(index + _round) % FRUITS.size()]), Vector3(x + 0.6, y, 0.6), 3.2) as Node3D
	fruit.set_meta("hang", fruit.position)
	stage.call("bob", fruit, 0.05, 1.5, float(index))
	return fruit


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.0, 0.6)


func _on_right(index: int) -> void:
	var fruit := _things[index]
	stage.call("unbob", fruit)
	_release_bubble(index, _items[index].position + Vector2(0, -50), 0.3)
	_picked += 1
	var land := BASKET + Vector3(randf_range(-0.2, 0.2), 0.55 + 0.06 * float(_picked % 4), randf_range(-0.15, 0.15))
	var tween := create_tween()
	tween.tween_property(fruit, "position:y", 0.3, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(fruit, "position", land, 0.5).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(fruit, "rotation:z", -TAU, 0.5)
	tween.tween_callback(func() -> void:
		sparkle(BASKET + Vector3(0, 0.8, 0))
		AudioManager.play_coin_sound()
		var idx := _things.find(fruit)
		if idx >= 0:
			_things[idx] = null
		_in_basket.append(fruit))
	tween.tween_interval(0.6)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)


func _restart() -> void:
	for fruit in _in_basket:
		if is_instance_valid(fruit):
			fruit.queue_free()
	_in_basket.clear()
	_picked = 0
	super._restart()
