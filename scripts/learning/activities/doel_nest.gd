extends "res://scripts/learning/activities/stage_activity.gd"
## দোয়েলের বাসা বানাও (build Doel's nest) - under the big mango tree, twigs,
## leaves and soft feathers lie on the grass, each with a letter bubble.
## Doel waits on a branch beside an empty nest. A letter plays; the right
## bundle flies up into the nest, which grows a little (twigs, then leaves,
## then a soft lining, at last two blue eggs). A wrong bundle only rustles.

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


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := (float(index) - float(count - 1) * 0.5) * 3.0
	var root := Node3D.new()
	root.position = Vector3(x, 0, 2.6 + 0.6 * float(index % 2))
	root.scale = Vector3.ONE * 1.8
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
	tween.tween_callback(_add_to_nest.bind(thing))
	tween.tween_interval(0.8)
	tween.tween_callback(_round_done)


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
