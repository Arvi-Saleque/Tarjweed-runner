extends "res://scripts/learning/activities/sand_trace.gd"
## পানিতে লিখি (level 1.5) - a letter written on calm, shallow water. Under the clear
## water lie sand and pebbles, lotus leaves frame the place; the finger leaves a trail of
## golden light, and small rings run out from it. The water never covers the letter: it
## stays calm where one writes. What counts as written is decided as always (LetterTrace).

const WATER := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform sampler2D bed : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
uniform vec3 rings[8];       // place (0..1) and age in seconds
uniform vec2 shape = vec2(1.0, 0.85);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	// Slow waves and the finger's rings bend what lies below.
	vec2 p = UV * shape;
	vec2 bend = vec2(noise(p * 9.0 + TIME * vec2(0.25, 0.18)) - 0.5, noise(p * 9.0 + 40.0 - TIME * vec2(0.20, 0.27)) - 0.5) * 0.012;
	float crest = 0.0;
	for (int i = 0; i < 8; i++) {
		float age = rings[i].z;
		if (age < 0.0 || age > 1.6) { continue; }
		vec2 away = p - rings[i].xy * shape;
		float r = length(away);
		float wave = exp(-pow((r - 0.02 - age * 0.15) * 46.0, 2.0)) * (1.0 - age / 1.6);
		bend += away / max(r, 0.001) * wave * 0.010;
		crest += wave;
	}
	vec4 ground = texture(bed, UV + bend * smoothstep(0.0, 0.12, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y))));
	vec4 still = texture(bed, UV);
	// In the picture blue-green says water: only there it moves and shines.
	float wet = smoothstep(0.02, 0.16, min(still.g, still.b) - still.r + 0.10) * step(0.5, still.a);
	vec3 c = mix(still.rgb, ground.rgb, wet);
	c = mix(c, c * vec3(0.55, 0.78, 0.84), wet * smoothstep(0.55, 0.15, length((UV - 0.5) * vec2(1.0, 1.1))));   // deeper where the letter stands
	float net = noise(p * 13.0 + TIME * 0.35) + noise(p * 17.0 - TIME * 0.28) - 1.0;
	c += vec3(0.07, 0.09, 0.08) * smoothstep(0.12, 0.0, abs(net)) * wet;
	c += vec3(0.24, 0.28, 0.25) * clamp(crest, 0.0, 1.0) * wet;
	// The trail of light.
	float d = deep(UV);
	float wide = 0.0;
	for (int k = 0; k < 8; k++) {
		float a = 0.7854 * float(k);
		wide += deep(UV + vec2(cos(a), sin(a)) * cell * 7.0) + deep(UV + vec2(cos(a), sin(a)) * cell * 3.4);
	}
	wide /= 16.0;
	c = mix(c, vec3(0.03, 0.30, 0.34), smoothstep(0.0, 0.7, wide) * 0.45 * (1.0 - d));
	c = mix(c, mix(vec3(1.0, 0.80, 0.28), vec3(1.0, 0.98, 0.80), smoothstep(0.75, 1.0, wide)), d * (0.92 + 0.08 * sin(TIME * 3.0)));
	COLOR = vec4(c, still.a);
}
"""
const COL_ON_WATER := Color(0.0, 0.26, 0.30, 0.34)

var _rings: PackedVector3Array = []
var _next_ring: int = 0
var _look: ShaderMaterial


func _ready() -> void:
	_rings.resize(8)
	_rings.fill(Vector3(0, 0, -1))
	super._ready()
	game_title = "পানিতে লিখি"


func _bed_look() -> ShaderMaterial:
	faint = COL_ON_WATER
	_look = _bed_material(WATER)
	_look.set_shader_parameter("bed", preload("res://assets/premium/ui/play/T_WaterBed.webp"))
	return _look


## By the canal, on the bank where the leaves were.
func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var canal: Node3D = load("res://scripts/learning/activities/canal_stage.gd").build(stage)
	stage.call("look", Vector3(0.0, 4.4, 12.2), Vector3(0.0, 0.35, 2.6), 40.0)
	canal.call("_still", 0.0)
	_child3d = canal.call("add_hero", Vector3(-3.45, 0.2, 6.1), 0.9, 1.42, "Squat")
	return stage


func _add_point(point: Vector2) -> void:
	super._add_point(point)
	if _points_total % 6 == 1:
		_rings[_next_ring] = Vector3((point.x + 120.0) / _bed.size.x, (point.y + 70.0) / _bed.size.y, 0.0)
		_next_ring = (_next_ring + 1) % 8


func _process(delta: float) -> void:
	super._process(delta)
	for i in 8:
		if _rings[i].z >= 0.0:
			_rings[i].z += delta
	if _look:
		_look.set_shader_parameter("rings", _rings)
