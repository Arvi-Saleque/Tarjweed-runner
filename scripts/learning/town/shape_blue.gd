extends "res://scripts/learning/town/shape_blot.gd"
## অদৃশ্য কালি (2.18) - the old sheet looks empty. Where the blue lantern has passed the hidden face comes out; then: whose is it, and where does it sit?

const HIDDEN := """
shader_type canvas_item;
uniform sampler2D wiped : filter_linear, repeat_disable;
uniform float seed = 0.0;
uniform float gone = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment() {
	vec2 q = abs(UV - 0.5) * vec2(2.1, 1.0);
	float edge = length(max(q - vec2(0.86, 0.31), 0.0)) + 0.05 * noise(UV * vec2(14.0, 7.0) + seed);
	float leaf = smoothstep(0.165, 0.145, edge);
	float seen = smoothstep(0.30, 0.70, texture(wiped, UV).r);
	float rim = seen * (1.0 - seen) * 4.0;
	vec3 sheet = vec3(0.93, 0.86, 0.70) - 0.07 * noise(UV * vec2(40.0, 20.0)) - 0.05 * noise(UV * vec2(9.0, 5.0) + seed);
	vec2 cell = floor(UV * vec2(18.0, 9.0));
	float spark = step(0.86, hash(cell + seed)) * smoothstep(0.35, 0.0, length(fract(UV * vec2(18.0, 9.0)) - 0.5)) * (0.5 + 0.5 * sin(TIME * 2.4 + 20.0 * hash(cell)));
	sheet = mix(sheet, vec3(0.45, 0.82, 1.0), 0.55 * spark);
	vec3 blue = vec3(0.42, 0.80, 1.0);
	float cover = leaf * (1.0 - seen);
	float glow = leaf * (0.24 * seen + 0.7 * rim);
	COLOR = vec4(mix(blue, sheet, cover / max(cover + glow, 0.001)), max(cover, glow) * (1.0 - gone));
}
"""


func _ready() -> void:
	cloth = preload("res://assets/premium/ui/play/T_TownBluelamp.webp")
	cloth_size = Vector2(150, 208)
	cover_code = HIDDEN
	wipe_task = "নীল আলো বুলিয়ে দেখো"
	wipe_line = "sh_blue"
	most = 4
	super._ready()
	game_title = "অদৃশ্য কালি"


## The next sheet: the old one is turned over like a page.
func _start_round(question: Dictionary) -> void:
	super(question)
	var sheet := board.get_child(0) as TextureRect
	if _round < 2 or sheet == null:
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var old := add_picture(paper, PAPER_AT)
	old.pivot_offset = Vector2(0, PAPER_AT.size.y * 0.5)
	var turn := create_tween()
	turn.tween_property(old, "scale", Vector2(0.02, 1.05), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	turn.parallel().tween_property(old, "modulate", Color(0.78, 0.70, 0.56), 0.45)
	turn.tween_callback(old.queue_free)


## A soft blue light lies round the lantern.
func _build_board() -> void:
	super()
	var glow := Control.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.show_behind_parent = true
	glow.draw.connect(func() -> void:
		for k in 6:
			glow.draw_circle(_rag.size * 0.5, 60.0 + 22.0 * k, Color(0.45, 0.82, 1.0, 0.09), true, -1.0, true))
	_rag.add_child(glow)
