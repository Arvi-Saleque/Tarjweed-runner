extends "res://scripts/learning/activities/stage_activity.gd"
## ফলের বাগান (fruit garden) - a mango and jackfruit garden in the morning.
## Ripe fruit hang on the big tree, each with a letter bubble. A letter
## plays; the child picks the right fruit (tap its letter) and it drops into
## their hands. Then the child sorts it: three baskets stand on the grass,
## each marked with its fruit (mango, jackfruit, lichi), and the fruit goes
## into the matching basket (drag, or tap that basket). A wrong fruit only
## swings on its stalk; a fruit put by the wrong basket rolls back (a
## sorting slip, not a letter mistake).

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const BASKET := Vector3(-3.6, 0.0, 2.6)
const FRUITS: Array[String] = ["mango", "jackfruit", "lichi"]
const BASKETS: Array[Vector3] = [Vector3(-4.6, 0.0, 2.4), Vector3(-0.6, 0.0, 2.9), Vector3(3.4, 0.0, 2.4)]
const HAND := Vector3(1.4, 1.6, 3.2)

var _picked: int = 0
var _in_basket: Array[Node3D] = []
var _baskets: Dictionary = {}   # fruit kind -> basket node


func _ready() -> void:
	if game_title.is_empty():
		game_title = "ফলের বাগান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "orchard")
	stage.call("add_village", "mango", Vector3(0.6, 0, -2.2), 1.15, 0.2)
	# Three baskets, each marked with its fruit.
	var order := FRUITS.duplicate()
	order.shuffle()
	for k in BASKETS.size():
		var b := Node3D.new()
		b.position = BASKETS[k]
		stage.world.add_child(b)
		stage.call("add_mesh", Props3D.basket(), Vector3.ZERO, 1.2, 0.0, b)
		stage.call("add_mesh", Props3D.fruit(str(order[k])), Vector3(0.0, 0.75, 0.0), 2.0, 0.0, b)
		# A little sign post with the fruit on it, so the basket's fruit is clear.
		var post := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.08, 1.3, 0.08)
		post.mesh = box
		post.position = Vector3(0.75, 0.65, -0.2)
		post.material_override = stage.call("plain", Color("8A5E36"))
		b.add_child(post)
		stage.call("add_mesh", Props3D.fruit(str(order[k])), Vector3(0.75, 1.45, -0.2), 2.2, 0.0, b)
		_baskets[str(order[k])] = b


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var spread := 5.6 / float(maxi(1, count - 1)) if count > 1 else 0.0
	var x := -2.4 + spread * float(index)
	var y := 2.6 + 0.7 * float((index + 1) % 2)
	var kind := FRUITS[randi() % FRUITS.size()]
	var fruit := stage.call("add_mesh", Props3D.fruit(kind), Vector3(x + 0.6, y, 0.6), 3.2) as Node3D
	fruit.set_meta("hang", fruit.position)
	fruit.set_meta("kind", kind)
	stage.call("bob", fruit, 0.05, 1.5, float(index))
	return fruit


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.0, 0.6)


func _on_right(index: int) -> void:
	var fruit := _things[index]
	stage.call("unbob", fruit)
	_release_bubble(index, _items[index].position + Vector2(0, -50), 0.3)
	_picked += 1
	# The fruit drops into the child's hands.
	var tween := create_tween()
	tween.tween_property(fruit, "position", HAND, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(fruit, "rotation:z", -TAU, 0.55)
	tween.tween_callback(_arm_sort.bind(fruit))


## Sort: the fruit goes into the basket with the same fruit.
func _arm_sort(fruit: Node3D) -> void:
	var basket: Node3D = _baskets.get(str(fruit.get_meta("kind", "mango")), _baskets.values()[0])
	gesture.call("start_drag", func() -> Vector2: return screen_at(fruit.position), rect_at(basket.position + Vector3(0, 0.6, 0), 190.0),
		_sorted.bind(fruit, basket), _carry.bind(fruit), "dot", Color(1, 1, 1, 0.0))


func _carry(pos: Vector2, fruit: Node3D) -> void:
	if is_instance_valid(fruit):
		fruit.position = fruit.position.lerp(stage.call("ground_point", pos, 1.0), 0.6)


func _sorted(fruit: Node3D, basket: Node3D) -> void:
	var land := basket.position + Vector3(randf_range(-0.2, 0.2), 0.6 + 0.06 * float(_picked % 4), randf_range(-0.15, 0.15))
	var tween := create_tween()
	tween.tween_property(fruit, "position", land, 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		sparkle(land + Vector3(0, 0.3, 0))
		AudioManager.play_coin_sound()
		var hop := create_tween()
		hop.tween_property(basket, "scale", Vector3.ONE * 1.12, 0.1)
		hop.tween_property(basket, "scale", Vector3.ONE, 0.15)
		var idx := _things.find(fruit)
		if idx >= 0:
			_things[idx] = null
		_in_basket.append(fruit))
	tween.tween_interval(0.5)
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
