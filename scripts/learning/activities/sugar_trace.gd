extends "res://scripts/learning/activities/sand_trace.gd"
## চিনিতে লিখি (level 1.14) - a tray full of white sugar at the sweet stall; the finger writes down to the wood.

const Shop = preload("res://scripts/learning/activities/shop_stage.gd")


func _ready() -> void:
	super._ready()
	game_title = "চিনিতে লিখি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.42, 0.36, 0.46, 0.30)
	var look := _bed_material(SAND.replace("vec3 c = bed.rgb;", "float lum = dot(bed.rgb, vec3(0.34)); vec3 c = mix(vec3(lum * 1.18), vec3(1.0, 0.99, 0.98), 0.45); c += vec3(0.35) * step(0.985, hash(floor(UV * 420.0) + floor(TIME * 1.5)));")
		.replace("vec3(0.55, 0.38, 0.22) * (0.9 + 0.2 * grain), d * 0.80", "vec3(0.62, 0.36, 0.17) * (0.9 + 0.2 * grain), d * 0.88"))
	look.set_shader_parameter("sand", preload("res://assets/premium/ui/play/T_SandBed.webp"))
	return look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var shop := Shop.build(stage)
	stage.call("look", Vector3(0.0, 3.4, 12.0), Vector3(0.0, 1.5, 2.0), 42.0)
	_child3d = shop.call("add_hero", Vector3(-3.4, 0.0, 6.0), 0.9, 1.40)
	return stage


func _seat_doel(stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel3d = stage.call("add_doel", Vector3(3.6, 0.0, 6.0), 2.5, 2.75)
	_doel.call("set_home", Vector2(1330, 560))
	_doel.set("bubble_offset", Vector2(-60, -300))
	return _doel3d
