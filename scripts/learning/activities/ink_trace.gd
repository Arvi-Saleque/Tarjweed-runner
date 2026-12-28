extends "res://scripts/learning/activities/wood_trace.gd"
## তুলির টানে হরফ (level 1.10) - at the map maker's place under the mango trees: a brush, old paper, dark ink.

const INKS: Array[Color] = [Color("2A1A12"), Color("0B4F6B"), Color("7A1F1A"), Color("0B6B43")]


func _ready() -> void:
	if colours == COLOURS:
		colours = INKS
	super._ready()
	game_title = "তুলির টানে হরফ"


func _bed_look() -> ShaderMaterial:
	var look := super._bed_look()
	look.set_shader_parameter("board", preload("res://assets/premium/ui/play/T_PaperBed.webp"))
	look.set_shader_parameter("paint", INKS[0])
	return look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var garden: Node3D = load("res://scripts/learning/activities/garden_stage.gd").build(stage, false, true)
	stage.call("look", Vector3(0.0, 3.6, 18.4), Vector3(0.0, 1.1, 8.0), 42.0)
	_child3d = garden.call("add_hero", Vector3(-3.3, 0.0, 12.6), 0.9, 1.35, "Squat")
	return stage


func _seat_doel(stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel3d = stage.call("add_doel", Vector3(3.5, 0.0, 12.8), 2.5, 2.75)
	_doel.call("set_home", Vector2(1330, 560))
	_doel.set("bubble_offset", Vector2(-60, -215))
	return _doel3d
