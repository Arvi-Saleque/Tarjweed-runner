extends "res://scripts/learning/activities/stage_activity.gd"
## আমার ছোট্ট দোকান (little shop) - the child keeps a little stall at the
## village market. Friendly customers (a duck, a hen, Doel) come one by one
## and ask, by sound, for a letter card. Letter cards stand on the counter
## in bubbles; the right card slides over to the customer, who hops with
## joy and goes home with it. A wrong card only wobbles. (No money changes
## hands: it is a gift shop of letters.)

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const CUSTOMER_AT := Vector3(4.6, 0.0, 2.0)

var _customer: Node3D
var _served: int = 0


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


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_new_customer()


func _new_customer() -> void:
	if _customer and is_instance_valid(_customer):
		_customer.queue_free()
	var meshes := [Props3D.duck(), Props3D.hen(), Props3D.doel()]
	_customer = stage.call("add_mesh", meshes[_round % meshes.size()], CUSTOMER_AT + Vector3(6.0, 0, 0), 2.6, -PI * 0.5) as Node3D
	create_tween().tween_property(_customer, "position", CUSTOMER_AT, 0.6).set_trans(Tween.TRANS_SINE)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := -4.6 + (float(index) * 6.4 / float(maxi(1, count - 1)) if count > 1 else 0.0)
	var card := stage.call("add_mesh", Props3D.board(), Vector3(x, 1.1, 0.6), 0.6) as Node3D
	return card


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 0.75, 0.3)


func _on_right(index: int) -> void:
	var card := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	var tween := create_tween()
	tween.tween_property(card, "position", CUSTOMER_AT + Vector3(-0.5, 1.3, 0.2), 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		card.visible = false
		_served += 1
		sparkle(CUSTOMER_AT + Vector3(0, 1.2, 0))
		AudioManager.play_coin_sound())
	if _customer:
		tween.tween_property(_customer, "position:y", 0.8, 0.18).set_ease(Tween.EASE_OUT)
		tween.tween_property(_customer, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tween.tween_property(_customer, "position:x", CUSTOMER_AT.x + 7.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_served = 0
	super._restart()
