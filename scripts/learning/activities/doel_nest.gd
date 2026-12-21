extends "res://scripts/learning/activities/stage_activity.gd"
## দোয়েলের বাসা বানাও (build Doel's nest) - under the big mango tree, twigs,
## leaves and soft feathers lie on the grass, each with a letter bubble.
## Doel waits on a branch beside an empty nest. A letter plays; the child
## carries the right bundle up to the nest (drag it to the glowing nest, or
## tap it) and then weaves it in: a few rubs over the nest (or taps). The
## nest grows a little each time (twigs, then leaves, then a soft lining, at
## last two blue eggs). A wrong bundle only rustles and drops back; a bundle
## let go away from the nest falls back too (a hand slip, not a mistake).

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const NEST_AT := Vector3(-0.9, 2.5, 0.2)

var _built: int = 0
var _nest: MeshInstance3D
var _bird: Node3D


func _ready() -> void:
	if game_title.is_empty():
		game_title = "দোয়েলের বাসা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "yard")
	stage.call("look", Vector3(0.0, 3.6, 10.5), Vector3(0.0, 1.8, -1.0), 46.0)
	stage.call("add_village", "mango", Vector3(3.4, 0, -3.5), 0.85, 0.4)
	# A branch for the nest.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	Props3D.VM._stick(st, Vector3(3.2, 1.9, -3.2), Vector3(-0.2, 2.45, 0.1), 0.13, Color("6E4A2A"))
	Props3D.VM._stick(st, Vector3(-0.2, 2.45, 0.1), Vector3(-1.9, 2.55, 0.3), 0.08, Color("6E4A2A"))
	st.generate_normals()
	stage.call("add_mesh", st.commit(), Vector3.ZERO, 1.0)
	_nest = stage.call("add_mesh", Props3D.nest(0), NEST_AT, 1.6) as MeshInstance3D
	_bird = stage.call("add_mesh", Props3D.doel(), NEST_AT + Vector3(-1.0, 0.1, 0.1), 3.2, 0.3) as Node3D


func _start_round(question: Dictionary) -> void:
	drag_target = rect_at(NEST_AT + Vector3(0, 0.2, 0), 220.0)
	super._start_round(question)


func _process(delta: float) -> void:
	super._process(delta)
	if _dragging >= 0:
		var center := _items[_dragging].position + _items[_dragging].size * 0.5 + Vector2(0, 90)
		var thing := _things[_dragging]
		if thing and is_instance_valid(thing):
			var near: Vector3 = stage.call("ground_point", center, 0.0)
			# Lift with the finger: the higher on screen, the higher in the tree.
			var lift := clampf((640.0 - center.y) / 300.0, 0.0, 1.0) * 2.4
			thing.position = thing.position.lerp(Vector3(near.x, lift, clampf(near.z, 0.0, 3.2)), 0.5)


func _drag_returned(index: int) -> void:
	if index < _things.size() and _things[index] and is_instance_valid(_things[index]):
		var thing := _things[index]
		create_tween().tween_property(thing, "position", thing.get_meta("home", thing.position), 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _draw_backdrop(ci: Control, t: float) -> void:
	if _round_locked or _nest == null:
		return
	var c := screen_at(NEST_AT + Vector3(0, 0.2, 0))
	ci.draw_arc(c, 70.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 32, Color(1, 0.95, 0.5, 0.8), 6.0)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := (float(index) - float(count - 1) * 0.5) * 3.0
	var root := Node3D.new()
	root.position = Vector3(x, 0, 2.6 + 0.6 * float(index % 2))
	root.scale = Vector3.ONE * 1.8
	root.set_meta("home", root.position)
	stage.world.add_child(root)
	match (index + _round) % 3:
		0:
			for k in 4:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				st.set_smooth_group(-1)
				Props3D.VM._stick(st, Vector3(-0.4, 0.06, -0.1 + 0.07 * float(k)), Vector3(0.4, 0.08, 0.1 - 0.05 * float(k)), 0.035, Color("8A5E36").lightened(0.08 * float(k)))
				st.generate_normals()
				stage.call("add_mesh", st.commit(), Vector3.ZERO, 1.0, float(k) * 0.4, root)
		1:
			stage.call("add_kit", "kit_grass", Vector3.ZERO, 0.8, 0.0, root)
			stage.call("add_bush", Vector3(0.2, 0, 0), 0.35, Color("4E9A3A"), root)
		_:
			stage.call("add_mesh", Props3D.round_bush(Color("F4E6C8"), 2), Vector3.ZERO, 0.35, 0.0, root)
	return root


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.5, 0)


func _on_right(index: int) -> void:
	var thing := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	var start := thing.position
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		if is_instance_valid(thing):
			var p := start.lerp(NEST_AT, f)
			p.y += sin(f * PI) * 1.5
			thing.position = p
			thing.scale = Vector3.ONE * lerpf(1.0, 0.4, f), 0.0, 1.0, 0.8)
	tween.tween_callback(_arm_weave.bind(thing))


## Weave it in: rub over the nest (or tap it) a few times.
func _arm_weave(thing: Node3D) -> void:
	if is_instance_valid(thing):
		thing.visible = false
	gesture.call("start_rub", rect_at(NEST_AT + Vector3(0, 0.2, 0), 240.0), _woven.bind(thing), _weaving, 500.0)


func _weaving(f: float) -> void:
	if _nest:
		_nest.rotation.y = 0.15 * sin(f * 12.0)
	if randf() < 0.4:
		sparkle(NEST_AT + Vector3(randf_range(-0.4, 0.4), 0.3, 0.3), Color("C9A066"), 2)


func _woven(thing: Node3D) -> void:
	_nest.rotation.y = 0.0
	_add_to_nest(thing)
	get_tree().create_timer(0.8).timeout.connect(_round_done)


func _add_to_nest(thing: Node3D) -> void:
	if is_instance_valid(thing):
		thing.visible = false
	_built += 1
	var stage_n := clampi(int(round(6.0 * float(_built) / float(maxi(1, rounds_total)))), 1, 6)
	_nest.mesh = Props3D.nest(stage_n)
	sparkle(NEST_AT + Vector3(0, 0.3, 0), Color("FFE27A"), 10)
	AudioManager.play_coin_sound()
	if _bird:
		var hop := create_tween()
		hop.tween_property(_bird, "position:y", _bird.position.y + 0.4, 0.15)
		hop.tween_property(_bird, "position:y", _bird.position.y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _restart() -> void:
	_built = 0
	_nest.mesh = Props3D.nest(0)
	super._restart()
