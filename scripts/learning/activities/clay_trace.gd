extends "res://scripts/learning/activities/sand_trace.gd"
## কাদামাটিতে লিখি (level 1.6) - a letter pressed into soft wet clay in a bamboo frame, by the canal
## in the evening light. As in sand (SandTrace), only the groove is deeper and its rim shines wet.

var dusk: float = 0.5


func _ready() -> void:
	super._ready()
	game_title = "কাদামাটিতে লিখি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.20, 0.08, 0.03, 0.34)
	var look := _bed_material(SAND.replace("vec3 c = bed.rgb;", "vec3 c = bed.rgb * mix(vec3(1.0), vec3(0.74, 0.62, 0.55), step(bed.g, bed.r * 0.86));")
		.replace("vec3(0.55, 0.38, 0.22) * (0.9 + 0.2 * grain), d * 0.80", "vec3(0.24, 0.10, 0.05), d * 0.86")
		.replace("vec3(0.30, 0.26, 0.18) * clamp(-slope", "vec3(0.55, 0.40, 0.30) * clamp(-slope"))
	look.set_shader_parameter("sand", preload("res://assets/premium/ui/play/T_ClayBed.webp"))
	return look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var canal: Node3D = load("res://scripts/learning/activities/canal_stage.gd").build(stage)
	canal.call("dusk", dusk)
	stage.call("look", Vector3(0.0, 4.4, 12.2), Vector3(0.0, 0.35, 2.6), 40.0)
	canal.call("_still", 0.0)
	_child3d = canal.call("add_hero", Vector3(-3.45, 0.2, 6.1), 0.9, 1.42, "Squat")
	return stage
