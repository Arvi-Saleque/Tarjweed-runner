extends "res://scripts/learning/town/shape_ink.gd"
## কাঠ খোদাই (2.7) - a smooth board, and a chisel under the finger: where it goes the letter is cut into the wood, pale curls spring away. The way of the
## hand is that of writing, from the right to the left. The child chooses its wood.

const CARVE := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform sampler2D board : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
uniform vec3 paint : source_color = vec3(1.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec4 wood = texture(board, UV);
	vec3 skin = wood.rgb * paint;
	float d = smoothstep(0.25, 0.75, deep(UV));
	float up = deep(UV - vec2(0.0, cell.y * 3.2)) - deep(UV + vec2(0.0, cell.y * 3.2));
	float side = deep(UV - vec2(cell.x * 3.2, 0.0)) - deep(UV + vec2(cell.x * 3.2, 0.0));
	vec3 cut = skin * (0.34 + 0.12 * noise(UV * vec2(24.0, 160.0)));
	vec3 c = mix(skin, cut, d);
	c -= vec3(0.42) * clamp(-up - side * 0.4, 0.0, 1.0);
	c += vec3(0.42, 0.36, 0.26) * clamp(up + side * 0.4, 0.0, 1.0);
	COLOR = vec4(c, wood.a);
}
"""
const WOODS: Array[Color] = [Color("FFFFFF"), Color("E8A878"), Color("B77B56"), Color("F2D49A")]
const CHISEL := preload("res://assets/premium/ui/play/T_TownChisel.webp")

var _curls: CPUParticles2D
var _tool: TextureRect


func _ready() -> void:
	colours = WOODS
	super._ready()
	game_title = "কাঠ খোদাই"
	_curls = CPUParticles2D.new()
	_curls.emitting = false
	_curls.amount = 18
	_curls.lifetime = 0.7
	_curls.spread = 60.0
	_curls.direction = Vector2(0.4, -1.0)
	_curls.gravity = Vector2(0, 900)
	_curls.initial_velocity_min = 160.0
	_curls.initial_velocity_max = 340.0
	_curls.angular_velocity_min = -400.0
	_curls.angular_velocity_max = 400.0
	_curls.scale_amount_min = 6.0
	_curls.scale_amount_max = 15.0
	_curls.color = Color("F3CE92")
	_slate.add_child(_curls)
	_tool = TextureRect.new()
	_tool.texture = CHISEL
	_tool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tool.size = Vector2(230, 230)
	_tool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tool.visible = false
	_slate.add_child(_tool)


## (No ink here: the chisel lies beside the board.)
func _rest() -> void:
	_pen.visible = false
	_pot.visible = false


func _bed_look() -> ShaderMaterial:
	faint = Color(0.30, 0.15, 0.05, 0.30)
	_look = _bed_material(CARVE)
	_look.set_shader_parameter("board", preload("res://assets/premium/ui/play/T_WoodBed.webp"))
	_look.set_shader_parameter("paint", WOODS[0])
	return _look


func _on_canvas_input(event: InputEvent) -> void:
	super._on_canvas_input(event)
	if _tool == null or not event is InputEventMouse:
		return
	var on := _pen.visible
	_pen.visible = false
	_tool.visible = on
	_tool.position = (event as InputEventMouse).position + Vector2(-8, -222)
	_tool.move_to_front()
	_curls.position = (event as InputEventMouse).position
	_curls.emitting = on and event is InputEventMouseMotion


func _process(delta: float) -> void:
	super(delta)
	if _tool and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not _tool.visible:
		_curls.emitting = false
