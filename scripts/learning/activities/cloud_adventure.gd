extends "res://scripts/learning/activities/stage_activity.gd"
## বিমান দিয়ে মেঘ সরাও (cloud adventure) - the child's little plane flies
## over the land, but thick clouds hide everything, the letters too. First
## the child swipes the clouds away with a finger (or taps them a few
## times); the letters appear on little signs over what was hidden (a hill
## village, a river boat, a palm island...). A letter plays; the child taps
## the right sign and the plane swoops down to it. A wrong sign only
## wobbles.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const PlaneRigScript = preload("res://scripts/adventure/plane_rig.gd")
const SIGHTS: Array[String] = ["house_tin", "boat", "coconut", "mango", "haystack", "krishnachura", "house_mud"]

var _plane: Node3D
var _plane_home := Vector3(-7.0, 5.6, 1.0)
var _shown: int = 0
var _revealed: bool = false


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মেঘ সরাও"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "sky")
	_plane = PlaneRigScript.build_model(PlaneRigScript.get_plane(), PlaneRigScript.get_paint())
	if _plane:
		stage.world.add_child(_plane)
		_plane.position = _plane_home
		_plane.rotation.y = -PI * 0.5
		_plane.scale = Vector3.ONE * 0.8
		stage.call("bob", _plane, 0.2, 1.2)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := (float(index) - float(count - 1) * 0.5) * 3.6 + 1.5
	var root := Node3D.new()
	root.position = Vector3(x, 3.6 + 0.6 * float(index % 2), -1.0)
	stage.world.add_child(root)
	# What the cloud hides, sitting on a little green hill below it.
	var hill := MeshInstance3D.new()
	var dome := SphereMesh.new()
	dome.radius = 1.2
	dome.height = 1.2
	dome.is_hemisphere = true
	hill.mesh = dome
	hill.material_override = stage.call("plain", Color("6DB34A"))
	hill.position = Vector3(0, -1.4, 0)
	root.add_child(hill)
	stage.call("add_village", SIGHTS[(index + _round * 2) % SIGHTS.size()], Vector3(0, -0.95, -0.2), 0.25, 0.0, root)
	var cloud := stage.call("add_mesh", Props3D.puff(), Vector3(0, -0.55, 0.6), 1.9, 0.0, root) as Node3D
	cloud.name = "Cloud"
	return root


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 0.6, 1.4)


func _start_round(question: Dictionary) -> void:
	_revealed = false
	super._start_round(question)
	for item in _items:
		item.modulate.a = 0.0
	_arm_clouds.call_deferred()


## Swipe the clouds away (or tap them) to see what they hide.
func _arm_clouds() -> void:
	if not is_inside_tree() or _things.is_empty():
		return
	var area := Rect2()
	for i in _things.size():
		var r := rect_at(_things[i].position + Vector3(0, -0.4, 0.6), 230.0)
		area = r if i == 0 else area.merge(r)
	gesture.call("start_rub", area, _cleared, _clearing, 1100.0)


func _clearing(f: float) -> void:
	for i in _things.size():
		var cloud := _things[i].get_node_or_null("Cloud") as Node3D if _things[i] else null
		if cloud:
			cloud.scale = Vector3.ONE * 1.9 * maxf(0.05, 1.0 - f)
			cloud.position.x = 1.6 * f * (1.0 if i % 2 == 0 else -1.0)
		if i < _items.size():
			_items[i].modulate.a = clampf((f - 0.5) * 2.0, 0.0, 1.0)


func _cleared() -> void:
	_revealed = true
	_clearing(1.0)
	for i in _things.size():
		var cloud := _things[i].get_node_or_null("Cloud") as Node3D if _things[i] else null
		if cloud:
			cloud.visible = false
	_say_current()


func _on_item_pressed(index: int) -> void:
	if not _revealed:
		_cleared()
		gesture.call("stop")
	super._on_item_pressed(index)


func _on_right(index: int) -> void:
	var root := _things[index]
	var cloud := root.get_node_or_null("Cloud") as Node3D
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.3)
	var target := root.position + Vector3(0, 0.0, 1.2)
	var tween := create_tween()
	if _plane:
		stage.call("unbob", _plane)
		tween.tween_property(_plane, "position", target, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		if cloud:
			cloud.visible = false
		sparkle(target, Color("FFFFFF"), 14)
		AudioManager.play_coin_sound()
		_shown += 1)
	if _plane:
		tween.tween_property(_plane, "position", target + Vector3(4.0, 1.2, -1.0), 0.6).set_trans(Tween.TRANS_SINE)
		tween.tween_property(_plane, "position", _plane_home, 0.9).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func() -> void: stage.call("bob", _plane, 0.2, 1.2))
	tween.tween_interval(0.3)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_shown = 0
	super._restart()
