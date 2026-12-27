extends "res://scripts/learning/activities/sand_trace.gd"
## কাঠে রং করি (level 1.8) - the bamboo maker gives the child a smooth board: a letter is painted on it
## with a brush, in one of four strong colours. The boards will stand beside the bridge.

const PAINT := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform sampler2D board : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
uniform vec3 paint : source_color = vec3(0.05, 0.42, 0.28);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec4 wood = texture(board, UV);
	vec2 rough = vec2(noise(UV * 90.0) - 0.5, noise(UV * 90.0 + 9.0) - 0.5) * 0.006;
	float d = smoothstep(0.35, 0.65, deep(UV + rough));
	float slope = deep(UV + cell * 2.2) - deep(UV - cell * 2.2);
	float hair = noise(UV * vec2(46.0, 190.0)) * 0.6 + noise(UV * vec2(190.0, 60.0)) * 0.4;   // the bristles
	vec3 wet = paint * (0.82 + 0.34 * hair) + vec3(0.30) * clamp(-slope, 0.0, 1.0) - vec3(0.10) * clamp(slope, 0.0, 1.0);
	COLOR = vec4(mix(wood.rgb, wet, d * 0.97), wood.a);
}
"""
const COLOURS: Array[Color] = [Color("0B6B43"), Color("C0302A"), Color("1D5FB0"), Color("6A2F8F")]

var colours: Array[Color] = COLOURS
var _look: ShaderMaterial
var _pots: Array[Button] = []


func _ready() -> void:
	super._ready()
	game_title = "কাঠে রং করি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.30, 0.15, 0.05, 0.30)
	_look = _bed_material(PAINT)
	_look.set_shader_parameter("board", preload("res://assets/premium/ui/play/T_WoodBed.webp"))
	return _look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var canal: Node3D = load("res://scripts/learning/activities/canal_stage.gd").build(stage)
	stage.call("look", Vector3(0.0, 4.4, 12.2), Vector3(0.0, 0.35, 2.6), 40.0)
	canal.call("_still", 0.0)
	var span := Node3D.new()
	var Span := preload("res://scripts/learning/stage/bridge_span.gd")
	span.position = Span.AT + Vector3(-1.6, 0.0, 0.0)
	canal.add_child(span)
	Span.build(canal, span)
	_child3d = canal.call("add_hero", Vector3(-3.45, 0.2, 6.1), 0.9, 1.42, "Squat")
	return stage


## Four pots of paint at the right.
func _build_header() -> void:
	super._build_header()
	for k in colours.size():
		var pot := Button.new()
		pot.name = "Pot%d" % k
		pot.focus_mode = Control.FOCUS_NONE
		pot.size = Vector2(96, 96)
		pot.position = Vector2(1130 + 104 * k, 232)
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			var look := StyleBoxFlat.new()
			look.bg_color = colours[k]
			look.set_corner_radius_all(48)
			look.set_border_width_all(8)
			look.border_color = Kit.GOLD if k == 0 else Kit.CREAM
			pot.add_theme_stylebox_override(state, look)
		pot.pressed.connect(_dip.bind(k))
		_root.add_child(pot)
		_pots.append(pot)


func _dip(k: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_look.set_shader_parameter("paint", colours[k])
	for i in _pots.size():
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			(_pots[i].get_theme_stylebox(state) as StyleBoxFlat).border_color = Kit.GOLD if i == k else Kit.CREAM
