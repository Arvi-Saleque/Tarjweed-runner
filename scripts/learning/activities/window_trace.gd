extends "res://scripts/learning/activities/sand_trace.gd"
## কুয়াশার জানালায় লিখি (level 1.13) - the train rolls through the morning; its window is misted over, and the
## finger writes in the mist: where it goes, the country outside is clear.

const MIST := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform sampler2D outside : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 cell = vec2(0.0025);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float rim = pow(pow(q.x, 9.0) + pow(q.y, 9.0), 1.0 / 9.0);
	vec3 clear = textureLod(outside, SCREEN_UV, 0.0).rgb;
	vec3 far = vec3(0.0);
	for (int k = 0; k < 8; k++) {
		float a = 0.7854 * float(k);
		far += textureLod(outside, SCREEN_UV + vec2(cos(a), sin(a) * 1.6) * 0.022, 0.0).rgb;
	}
	far /= 8.0;
	float beads = smoothstep(0.62, 0.80, noise(UV * 160.0)) * 0.035;
	vec3 mist = mix(far, vec3(0.90, 0.95, 0.98), 0.66 + 0.10 * noise(UV * 5.0)) + beads;
	float d = smoothstep(0.30, 0.65, deep(UV + (vec2(noise(UV * 70.0), noise(UV * 70.0 + 5.0)) - 0.5) * 0.006));
	float slope = deep(UV + cell * 2.0) - deep(UV - cell * 2.0);
	vec3 c = mix(mist, clear * 0.80 * vec3(0.72, 0.86, 0.90), d);
	c += vec3(0.35) * clamp(-slope, 0.0, 1.0) * (1.0 - d * 0.5) - vec3(0.12) * clamp(slope, 0.0, 1.0);
	// The wooden frame with its golden line.
	float frame = smoothstep(0.905, 0.915, rim);
	float grain = noise(vec2(UV.x * 6.0 + UV.y * 90.0, UV.y * 6.0)) * 0.16;
	vec3 wood = vec3(0.52, 0.18, 0.11) * (0.92 + grain) * (1.15 - 0.3 * smoothstep(0.92, 1.0, rim));
	c = mix(c, wood, frame);
	c = mix(c, vec3(0.95, 0.74, 0.30), smoothstep(0.012, 0.006, abs(rim - 0.918)));
	COLOR = vec4(c, smoothstep(1.0, 0.990, rim));
}
"""
const Train = preload("res://scripts/learning/activities/train_stage.gd")

var _far: Control


func _ready() -> void:
	super._ready()
	game_title = "কুয়াশার জানালায় লিখি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.10, 0.26, 0.34, 0.42)
	return _bed_material(MIST)


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	Train.build(stage)
	_far = stage
	_pass_by()
	return stage


## The country goes by, slowly, to and fro.
func _pass_by() -> void:
	var x := 7.0 * sin(_clock * 0.11)
	_far.call("look", Vector3(x, 2.6, 6.6), Vector3(x + 0.6, 1.9, -8.0), 46.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _far:
		_pass_by()


func _seat_doel(stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel3d = null
	_doel.set("show_bird", true)
	_doel.call("set_home", Vector2(1330, 600))
	_doel.set("bubble_offset", Vector2(-80, -255))
	return _doel3d


func _build_header() -> void:
	super._build_header()
	(func() -> void: _done_label.position.y = 424.0).call_deferred()   # (Doel sits higher here)
