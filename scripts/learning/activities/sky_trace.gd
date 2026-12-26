extends "res://scripts/learning/activities/sand_trace.gd"
## আকাশে লিখি (level 1.12) - the kite follows the finger over the blue sky and leaves a white trail of cloud.

const SKY := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float fbm(vec2 p) { return noise(p) * 0.5 + noise(p * 2.1 + 3.0) * 0.27 + noise(p * 4.3 + 7.0) * 0.15 + noise(p * 8.7) * 0.08; }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float rim = pow(pow(q.x, 5.0) + pow(q.y, 5.0), 0.2);
	vec3 c = mix(vec3(0.20, 0.52, 0.90), vec3(0.56, 0.82, 0.98), UV.y);
	float veil = smoothstep(0.52, 0.80, fbm(UV * vec2(3.0, 5.0) + vec2(TIME * 0.02, 0.0)));
	c = mix(c, vec3(0.86, 0.94, 1.0), veil * 0.35);
	// The trail swells into little balls of cloud, lit from above.
	vec2 puff = (vec2(fbm(UV * 26.0 + TIME * 0.05), fbm(UV * 26.0 + 9.0)) - 0.5) * 0.042;
	float d = smoothstep(0.30, 0.62, deep(UV + puff));
	float above = smoothstep(0.30, 0.62, deep(UV + puff - vec2(0.0, cell.y * 5.0)));
	float under = smoothstep(0.30, 0.62, deep(UV + puff + vec2(0.0, cell.y * 7.0)));
	vec3 cloud = mix(vec3(1.0), vec3(0.74, 0.82, 0.93), clamp(above * 0.55 - under * 0.15 + (0.5 - fbm(UV * 34.0)) * 0.9, 0.0, 1.0));
	c = mix(c, vec3(0.16, 0.42, 0.78), smoothstep(0.30, 0.62, deep(UV + puff - cell * 5.0)) * (1.0 - d) * 0.35);
	c = mix(c, cloud, d);
	float edge = smoothstep(1.0, 0.965, rim + (fbm(UV * 9.0) - 0.5) * 0.05);
	c = mix(c, vec3(0.98, 0.99, 1.0), smoothstep(0.86, 0.96, rim + (fbm(UV * 9.0) - 0.5) * 0.10) * 0.95);
	COLOR = vec4(c, edge);
}
"""
const Kite = preload("res://scripts/learning/stage/kite.gd")
const Preset = preload("res://scripts/learning/activities/preset_stage.gd")

var _place: Node3D
var _kite: Node3D
var _tip := Vector2.ZERO


func _ready() -> void:
	super._ready()
	game_title = "আকাশে লিখি"


func _bed_look() -> ShaderMaterial:
	faint = Color(0.05, 0.22, 0.52, 0.34)
	return _bed_material(SKY)


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	_place = Preset.build(stage, "field")
	_place.call("add_effects")
	stage.call("look", Vector3(0.0, 3.6, 12.6), Vector3(0.0, 1.6, 2.6), 42.0)
	_child3d = _place.call("add_hero", Vector3(-3.4, 0.0, 6.2), 0.9, 1.40)
	return stage


func _seat_doel(stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel3d = stage.call("add_doel", Vector3(3.6, 0.0, 6.4), 2.6, 2.75)
	_doel.call("set_home", Vector2(1330, 560))
	_doel.set("bubble_offset", Vector2(-60, -215))
	return _doel3d
