extends "res://scripts/learning/activities/sand_trace.gd"
## পিঁপড়ার সারি দিয়ে হরফ (level 1.4) - seen from above, on the ants' own ground. The child writes a letter with
## a finger; then the ants come running, stand along the line, one or two or three of them as the nuktas,
## and the letter is made of ants. For the next letter they run off and come again.

const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const BODY := 17               # so many ants make a body, three more the dots
const EARTH := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
uniform float shown = 1.0;
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float rim = pow(pow(q.x, 6.0) + pow(q.y, 6.0), 1.0 / 6.0);
	float d = deep(UV);
	float lip = clamp(deep(UV - cell * 5.0) - d, 0.0, 1.0);
	// A patch of light on the earth, the finger's line dark in it.
	vec3 c = mix(vec3(0.98, 0.92, 0.72), vec3(0.24, 0.12, 0.05), d);
	c = mix(c, vec3(1.0, 0.96, 0.82), lip);
	COLOR = vec4(c, max(0.30 * smoothstep(1.0, 0.72, rim), max(d * 0.62, lip * 0.8) * shown));
}
"""

var ants: Node3D
var _row: Array[Dictionary] = []
var _look: ShaderMaterial
var _busy: bool = false


func _ready() -> void:
	super._ready()
	game_title = "পিঁপড়ার সারি দিয়ে হরফ"
	rounds_total = mini(3, _pool.size())


func _bed_look() -> ShaderMaterial:
	faint = Color(0.35, 0.18, 0.06, 0.34)
	_look = _bed_material(EARTH)
	return _look


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	ants = AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage, 0)
	ants.clear_front(-0.6)
	stage.call("look", Vector3(-2.7, 9.6, 7.5), Vector3(-2.7, 0.0, 2.6), 36.0)
	for k in BODY + 3:
		var home := _home_of(k)
		_row.append(ants.add_ant(Vector3(home.x, 0.0, home.y), 0.62, randf() * TAU, "idle"))
	ants.animals.ready_up()
	return stage


## Where they wait: at both sides of the clearing.
func _home_of(k: int) -> Vector2:
	var side := -1.0 if k % 2 == 0 else 1.0
	return Vector2(-2.7 + side * (3.3 + 0.55 * (k % 3)), 0.7 + 0.40 * (k / 2))


func _seat_doel(_stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel.call("set_home", Vector2(1370, 640))
	_doel.set("bubble_offset", Vector2(-90, -230))
	return null


func _start_round(question: Dictionary) -> void:
	for k in _row.size():
		if _round > 1:
			ants.walk(_row[k], [_home_of(k)], 3.4)
	_look.set_shader_parameter("shown", 1.0)
	_ghost.visible = true
	super._start_round(question)


func _check_done() -> void:
	var before := _round_locked
	super._check_done()
	if _round_locked and not before:
		_form()


## Along the line, evenly; what is left over goes on the dots.
func _form() -> void:
	_busy = true
	_ghost.visible = false   # (the letter is the ants now)
	_done_label.modulate.a = 0.0
	var long := 0.0
	var parts: Array = []
	var from := 0
	for end: int in _lifts + [_way.size()]:
		var line := _way.slice(from, end)
		parts.append(line)
		long += _long(line)
		from = end
	var spots: Array[Vector2] = []
	var turns: Array[Vector2] = []
	for i in BODY:
		var at := long * (float(i) + 0.5) / BODY
		for line: PackedVector2Array in parts:
			var own := _long(line)
			if at > own:
				at -= own
				continue
			for k in line.size() - 1:
				var step := line[k].distance_to(line[k + 1])
				if at <= step or k == line.size() - 2:
					spots.append(line[k].lerp(line[k + 1], clampf(at / maxf(step, 0.01), 0.0, 1.0)))
					turns.append((line[k + 1] - line[k]).normalized())
					break
				at -= step
			break
	for dot in _dots_at:
		spots.append(dot)
		turns.append(Vector2.LEFT)
	var free := range(_row.size())
	for i in spots.size():   # whoever is nearest goes there
		var to: Vector3 = _scene3d.call("ground_point", SLATE_RECT.position + spots[i], 0.12)
		var ahead: Vector3 = _scene3d.call("ground_point", SLATE_RECT.position + spots[i] + turns[i] * 12.0, 0.12)
		free.sort_custom(func(a: int, b: int) -> bool: return (_row[a]["pos"] as Vector3).distance_to(to) < (_row[b]["pos"] as Vector3).distance_to(to))
		var ant := _row[free.pop_front()]
		var back := (to - ahead).normalized() * 0.25
		ants.walk(ant, [Vector2(to.x + back.x, to.z + back.z), Vector2(to.x, to.z)], 4.2)
	create_tween().tween_method(func(f: float) -> void: _look.set_shader_parameter("shown", f), 1.0, 0.0, 1.6)
	await get_tree().create_timer(2.6).timeout
	if not is_inside_tree():
		return
	for i in _row.size():
		if not free.has(i):
			ants.animals.play(_row[i], "cheer")
	ListenManager.play_letter_sound(str(_current.get("correct", "")))
	if _round == 1:
		_doel.call("say_next", "ants_done", "", 2.6)
	await get_tree().create_timer(2.4).timeout
	_busy = false


func _round_done() -> void:
	while _busy and is_inside_tree():
		await get_tree().process_frame
	if is_inside_tree():
		super._round_done()
