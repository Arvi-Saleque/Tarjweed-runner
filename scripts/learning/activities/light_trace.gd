extends "res://scripts/learning/activities/sand_trace.gd"
## আলো দিয়ে লিখি (level 1.7) - in the dark over the grass a firefly follows the finger, and where it
## flew a golden line of light stays. Nothing flashes; the letter glows and is done.

const NIGHT := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
uniform vec2 tip = vec2(-1.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float rim = pow(pow(q.x, 6.0) + pow(q.y, 6.0), 1.0 / 6.0);
	vec3 c = mix(vec3(0.05, 0.10, 0.24), vec3(0.02, 0.05, 0.14), rim);
	// Small quiet stars.
	vec2 g = floor(UV * vec2(17.0, 14.0));
	vec2 f = fract(UV * vec2(17.0, 14.0)) - 0.5;
	float star = step(0.80, hash(g)) * smoothstep(0.09, 0.02, length(f - 0.6 * (vec2(hash(g + 3.0), hash(g + 7.0)) - 0.5)));
	c += vec3(0.5, 0.6, 0.8) * star * (0.6 + 0.4 * sin(TIME * 0.9 + hash(g) * 30.0));
	float d = deep(UV);
	float wide = 0.0;
	float wider = 0.0;
	for (int k = 0; k < 8; k++) {
		float a = 0.7854 * float(k);
		vec2 way = vec2(cos(a), sin(a)) * cell;
		wide += deep(UV + way * 5.0) + deep(UV + way * 10.0);
		wider += deep(UV + way * 17.0);
	}
	c += vec3(1.0, 0.62, 0.16) * (wide / 16.0 * 0.55 + wider / 8.0 * 0.28);
	c = mix(c, mix(vec3(1.0, 0.80, 0.30), vec3(1.0, 0.98, 0.82), smoothstep(0.8, 1.0, wide / 16.0)), d);
	// The firefly at the finger.
	float r = length((UV - tip) * vec2(1.18, 1.0));
	c += vec3(1.0, 0.85, 0.40) * (pow(max(0.0, 1.0 - r / 0.13), 2.0) * 0.8 + smoothstep(0.020, 0.010, r));
	float edge = smoothstep(1.0, 0.97, rim);
	float frame = smoothstep(0.955, 0.965, rim) * edge;
	c = mix(c, vec3(0.93, 0.72, 0.28), frame * 0.85);
	COLOR = vec4(c, edge * mix(0.88, 1.0, frame));
}
"""

var _look: ShaderMaterial
var _tip := Vector2(-1, -1)


func _ready() -> void:
	super._ready()
	game_title = "আলো দিয়ে লিখি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.62, 0.74, 1.0, 0.26)
	_look = _bed_material(NIGHT)
	return _look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var canal: Node3D = load("res://scripts/learning/activities/canal_stage.gd").build(stage)
	canal.call("night", 1.0)
	canal.call("send_away", "butterfly")
	stage.call("look", Vector3(0.0, 4.4, 12.2), Vector3(0.0, 0.35, 2.6), 40.0)
	canal.call("_still", 0.0)
	_child3d = canal.call("add_hero", Vector3(-3.45, 0.2, 6.1), 0.9, 1.42, "Squat")
	canal.call("add_glows", [Vector3(-5.0, 1.4, 5.0), Vector3(4.6, 1.6, 4.8), Vector3(-4.6, 2.6, 3.0), Vector3(5.2, 2.4, 3.0), Vector3(3.4, 0.8, 6.6)], 0.3)
	return stage


func _add_point(point: Vector2) -> void:
	super._add_point(point)
	_tip = Vector2((point.x + 120.0) / _bed.size.x, (point.y + 70.0) / _bed.size.y)


func _process(delta: float) -> void:
	super._process(delta)
	if _look:
		_look.set_shader_parameter("tip", _tip + Vector2(0.004 * sin(_clock * 9.0), 0.004 * cos(_clock * 7.0)))
