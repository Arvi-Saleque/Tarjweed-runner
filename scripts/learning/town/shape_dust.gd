extends "res://scripts/learning/town/shape_blot.gd"
## চাঁদের ধুলায় কী আছে? (2.15) - as the ink of the scribe, but grey dust: a brush takes it off, a tablet comes out, and then: whose is it, and where does it sit?

const DUST := """
shader_type canvas_item;
uniform sampler2D wiped : filter_linear, repeat_disable;
uniform float seed = 0.0;
uniform float gone = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float hills(vec2 p) { return noise(p * vec2(9.0, 4.5) + seed) * 0.6 + noise(p * vec2(26.0, 13.0) + seed) * 0.28 + noise(p * vec2(84.0, 42.0)) * 0.12; }
void fragment() {
	vec2 q = abs(UV - 0.5) * vec2(2.1, 1.0);
	float edge = length(max(q - vec2(0.88, 0.33), 0.0)) + 0.05 * noise(UV * vec2(18.0, 9.0) + seed);
	float heap = smoothstep(0.165, 0.150, edge);
	float left = 1.0 - smoothstep(0.35, 0.65, texture(wiped, UV).r + (noise(UV * vec2(60.0, 30.0)) - 0.5) * 0.7);
	float cover = heap * left * (1.0 - gone);
	float light = (hills(UV) - hills(UV + vec2(0.010, 0.018))) * 1.5;
	vec3 dust = vec3(0.60, 0.60, 0.67) + light + 0.08 * (hills(UV) - 0.5);
	vec2 cell = floor(UV * vec2(24.0, 12.0));
	vec2 in_cell = fract(UV * vec2(24.0, 12.0)) - 0.5 - 0.25 * (vec2(hash(cell), hash(cell + 7.0)) - 0.5);
	float stone = step(0.86, hash(cell + seed)) * smoothstep(0.30, 0.24, length(in_cell));
	dust = mix(dust, vec3(0.74, 0.74, 0.80) - 0.5 * (in_cell.x + in_cell.y), stone);
	COLOR = vec4(dust, cover);
}
"""


func _ready() -> void:
	paper = preload("res://assets/premium/ui/play/T_SandBed.webp")
	paper_tint = Color(0.66, 0.74, 1.0)
	cloth = preload("res://assets/premium/ui/play/T_TownBrush.webp")
	cloth_size = Vector2(210, 210)
	cover_code = DUST
	wipe_task = "আঙুল ঘষে ধুলা সরাও"
	wipe_line = "sh_dust"
	most = 4
	super._ready()
	game_title = "চাঁদের ধুলা"
	_puffs = CPUParticles2D.new()
	_puffs.emitting = false
	_puffs.amount = 34
	_puffs.lifetime = 0.9
	_puffs.spread = 70.0
	_puffs.direction = Vector2(0, -1)
	_puffs.gravity = Vector2(0, 260)
	_puffs.initial_velocity_min = 60.0
	_puffs.initial_velocity_max = 230.0
	_puffs.scale_amount_min = 4.0
	_puffs.scale_amount_max = 13.0
	_puffs.color = Color(0.78, 0.78, 0.86, 0.75)
	board.add_child(_puffs)


var _puffs: CPUParticles2D
var _still := 0.0


func _start_round(question: Dictionary) -> void:
	super(question)
	# Cut into the stone: a dark edge above, a bright one below.
	_leaf.letter.add_theme_color_override("font_color", Color("1C3F33"))
	_leaf.letter.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.75))
	_leaf.letter.add_theme_constant_override("shadow_offset_x", 2)
	_leaf.letter.add_theme_constant_override("shadow_offset_y", 5)


func _ask_where() -> void:
	super()
	for room in _tiles:                    # (the names stand on grey ground here)
		if room.has_node("Name"):
			(room.get_node("Name") as Label).add_theme_color_override("font_color", Color("143F2C"))
			(room.get_node("Name") as Label).add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.9))
			(room.get_node("Name") as Label).add_theme_constant_override("outline_size", 9)


func _wipe(at: Vector2) -> void:
	var before := _rag.position
	super(at)
	if _puffs and _rag.position != before:
		_puffs.position = at
		_puffs.direction = Vector2((_rag.position - before).normalized().x, -0.8)
		_puffs.emitting = _wet
		_puffs.move_to_front()
		_rag.rotation = clampf((_rag.position - before).x * 0.02, -0.35, 0.35)
		_still = 0.12


func _process(delta: float) -> void:
	super(delta)
	_still -= delta
	if _puffs and _still < 0.0:
		_puffs.emitting = false
