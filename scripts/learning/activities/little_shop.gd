extends "res://scripts/learning/activities/stage_activity.gd"
## আমার ছোট্ট দোকান (little shop) - the child keeps a little stall at the
## village market. Friendly customers (a duck, a hen, Doel) come one by one
## and ask, by sound, for a letter card. Letter cards stand on the counter
## in bubbles. The child packs the order: drags the right card into the
## paper bag on the counter (or taps it), then hands the bag over (drag it
## to the customer, or tap the customer), who hops with joy and goes home.
## A wrong card only wobbles and goes back on the shelf; a card dropped
## beside the bag just slides back (a hand slip). (No money changes hands:
## it is a gift shop of letters.)

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const CUSTOMER_AT := Vector3(4.6, 0.0, 2.0)
const BAG_AT := Vector3(1.8, 1.12, 1.0)

var _customer: Node3D
var _served: int = 0
var _bag: Node3D


func _ready() -> void:
	if game_title.is_empty():
		game_title = "ছোট্ট দোকান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "market")
	# The counter.
	var counter := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(8.0, 1.0, 1.4)
	counter.mesh = box
	counter.position = Vector3(-1.2, 0.5, 0.6)
	counter.material_override = stage.call("plain", Color("A8743F"))
	stage.world.add_child(counter)
	var top := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(8.3, 0.12, 1.6)
	top.mesh = slab
	top.position = Vector3(-1.2, 1.06, 0.6)
	top.material_override = stage.call("plain", Color("C98E52"))
	stage.world.add_child(top)
	stage.call("add_place", "stall", Vector3(-1.2, 0, -1.4), 0.6, 0.0)
	_bag = _make_bag()


func _make_bag() -> Node3D:
	var bag := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.9, 0.8, 0.6)
	bag.mesh = box
	bag.position = BAG_AT + Vector3(0, 0.4, 0)
	bag.material_override = stage.call("plain", Color("C9A066"))
	stage.world.add_child(bag)
	var rim := MeshInstance3D.new()
	var lip := BoxMesh.new()
	lip.size = Vector3(0.95, 0.08, 0.65)
	rim.mesh = lip
	rim.position = Vector3(0, 0.42, 0)
	rim.material_override = stage.call("plain", Color("A9844A"))
	bag.add_child(rim)
	return bag


func _process(delta: float) -> void:
	super._process(delta)
	if _dragging >= 0:
		follow_bubble(_dragging, 1.1, 70.0)


func _drag_returned(index: int) -> void:
	if index < _things.size() and _things[index] and is_instance_valid(_things[index]):
		var card := _things[index]
		create_tween().tween_property(card, "position", card.get_meta("home", card.position), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_backdrop(ci: Control, t: float) -> void:
	if _round_locked or _bag == null:
		return
	var c := screen_at(_bag.position)
	ci.draw_arc(c, 64.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 32, Color(1, 0.95, 0.5, 0.8), 6.0)

func _start_round(question: Dictionary) -> void:
	drag_target = rect_at(BAG_AT + Vector3(0, 0.4, 0), 190.0)
	if _bag:
		_bag.position = BAG_AT + Vector3(0, 0.4, 0)
		_bag.visible = true
	super._start_round(question)
	_new_customer()


func _new_customer() -> void:
	if _customer and is_instance_valid(_customer):
		_customer.queue_free()
	var meshes := [Props3D.duck(), Props3D.hen(), Props3D.doel()]
	_customer = stage.call("add_mesh", meshes[_round % meshes.size()], CUSTOMER_AT + Vector3(6.0, 0, 0), 2.6, -PI * 0.5) as Node3D
	create_tween().tween_property(_customer, "position", CUSTOMER_AT, 0.6).set_trans(Tween.TRANS_SINE)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := -4.8 + (float(index) * 4.8 / float(maxi(1, count - 1)) if count > 1 else 2.4)
	var card := stage.call("add_mesh", Props3D.board(), Vector3(x, 1.1, 0.6), 0.6) as Node3D
	card.set_meta("home", card.position)
	return card


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 0.75, 0.3)


func _on_right(index: int) -> void:
	var card := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	# Into the bag.
	var tween := create_tween()
	tween.tween_property(card, "position", BAG_AT + Vector3(0, 0.9, 0), 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_property(card, "position", BAG_AT + Vector3(0, 0.3, 0), 0.2)
	tween.tween_callback(func() -> void:
		card.visible = false
		sparkle(_bag.position + Vector3(0, 0.5, 0), Color("FFE27A"), 8))
	tween.tween_callback(_arm_hand_over)


## Hand the bag over: drag it to the customer (or tap the customer).
func _arm_hand_over() -> void:
	gesture.call("start_drag", func() -> Vector2: return screen_at(_bag.position), rect_at(CUSTOMER_AT + Vector3(0, 1.0, 0), 220.0),
		_handed, func(pos: Vector2) -> void: _bag.position = _bag.position.lerp(stage.call("ground_point", pos, 1.4), 0.6), "bag")


func _handed() -> void:
	_served += 1
	_bag.visible = false
	sparkle(CUSTOMER_AT + Vector3(0, 1.2, 0))
	AudioManager.play_coin_sound()
	var tween := create_tween()
	if _customer:
		tween.tween_property(_customer, "position:y", 0.8, 0.18).set_ease(Tween.EASE_OUT)
		tween.tween_property(_customer, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tween.tween_property(_customer, "position:x", CUSTOMER_AT.x + 7.0, 0.6).set_trans(Tween.TRANS_SINE)
	else:
		tween.tween_interval(0.5)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_served = 0
	super._restart()
