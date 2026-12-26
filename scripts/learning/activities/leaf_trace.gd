extends "res://scripts/learning/activities/ink_trace.gd"
## পাতায় লিখি (level 1.11) - on a large green leaf the finger writes with the golden juice of a mango.

const JUICE: Array[Color] = [Color("F6B21B"), Color("F26B21"), Color("FFF2C4"), Color("8E1B2A")]


func _ready() -> void:
	super._ready()
	game_title = "পাতায় লিখি"


func _bed_look() -> ShaderMaterial:
	colours = JUICE
	var look := super._bed_look()
	faint = Color(0.02, 0.16, 0.03, 0.40)
	look.set_shader_parameter("board", preload("res://assets/premium/ui/play/T_LeafBed.webp"))
	look.set_shader_parameter("paint", JUICE[0])
	return look
