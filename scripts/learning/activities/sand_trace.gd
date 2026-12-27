extends "res://scripts/ui/mini_games/letter_trace.gd"
## বালিতে লিখি - writing in wet sand with a finger (stage 1). First a shell runs
## along the letter and shows how the hand goes; then the child writes over the
## faint letter, and the sand gives way under the finger: a dark furrow with a
## bright rim on its two sides. What counts as written is decided as on the
## slate (LetterTrace): most of the letter covered, not much beside it.
##
## STROKES: the way of the hand, in the letter's own box (0,0 upper left .. 1,1
## lower right), the body first and the dots last. The owner, a hafez, checks them.

const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const FURROW := 40.0
const ALIF := [[0.5, 0.0], [0.5, 0.35], [0.5, 0.7], [0.5, 1.0]]
const BA := [[0.93, 0.06], [0.955, 0.35], [0.93, 0.62], [0.82, 0.80], [0.62, 0.88], [0.40, 0.87], [0.20, 0.76], [0.075, 0.55], [0.045, 0.28]]
const HHA := [[0.10, 0.16], [0.26, 0.055], [0.50, 0.075], [0.72, 0.105], [0.90, 0.06], [0.66, 0.19], [0.42, 0.31], [0.22, 0.47], [0.085, 0.66], [0.10, 0.83], [0.29, 0.945], [0.56, 0.96], [0.80, 0.91], [0.97, 0.82]]
const DAL := [[0.30, 0.02], [0.52, 0.20], [0.74, 0.44], [0.90, 0.68], [0.88, 0.85], [0.66, 0.93], [0.36, 0.95], [0.05, 0.88]]
const RA := [[0.80, 0.03], [0.90, 0.22], [0.93, 0.42], [0.86, 0.62], [0.68, 0.79], [0.42, 0.90], [0.05, 0.95]]
const STROKES := {"01_alif": ALIF, "02_ba": BA, "03_ta": BA, "04_tha": BA, "05_jim": HHA, "06_hha": HHA, "07_kha": HHA,
	"08_dal": DAL, "09_dhal": DAL, "10_ra": RA, "11_zay": RA}

const SAND := """
shader_type canvas_item;
uniform sampler2D furrow : filter_linear, repeat_disable;
uniform sampler2D sand : filter_linear, repeat_disable;
uniform vec2 cell = vec2(0.0025);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float deep(vec2 uv) { return texture(furrow, uv).r; }
void fragment() {
	vec4 bed = texture(sand, UV);   // (tools/blender/places/sand_bed.py)
	vec3 c = bed.rgb;
	float grain = hash(floor(UV * 480.0));
	// The furrow: how deep, and which way its walls look (the light comes from the upper left).
	float d = deep(UV);
	float wide = deep(UV + cell * 2.4) + deep(UV - cell * 2.4) + deep(UV + vec2(cell.x, -cell.y) * 2.4) + deep(UV + vec2(-cell.x, cell.y) * 2.4);
	float slope = deep(UV + cell * 1.6) - deep(UV - cell * 1.6);
	c = mix(c, vec3(0.55, 0.38, 0.22) * (0.9 + 0.2 * grain), d * 0.80);
	c += vec3(0.30, 0.26, 0.18) * clamp(-slope, 0.0, 1.0) * 0.9;
	c -= vec3(0.30, 0.26, 0.20) * clamp(slope, 0.0, 1.0) * 0.9;
	c += vec3(0.13, 0.11, 0.07) * smoothstep(0.15, 1.6, wide * 0.6) * (1.0 - d);
	COLOR = vec4(c, bed.a);
}
"""

var only: Array = []            # only these letters of the level
var faint: Color = COL_SAND     # the letter to write over
var _bed: ColorRect
var _dig: SubViewport          # white where the finger has been
var _shell: Control
var _showing: float = -1.0     # 0..1 while the shell shows the way
var _way := PackedVector2Array()
var _dots_at: Array[Vector2] = []
var _box := Rect2()


## The shell that shows the way of the hand, and the dots at the end.
class Shell extends Control:
	var game: Object
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_shell", self)


func _ready() -> void:
	if not only.is_empty():
		pool_override.assign(only)
	super._ready()
	game_title = "বালিতে লিখি"
	rounds_total = clampi(_pool.size(), 2, 4)


func _build_scene() -> void:
	super._build_scene()
	# Out of the maktab, to the sand by the pond.
	for child in _root.get_children():
		if child is SubViewportContainer:
			child.queue_free()
	var pond := _place_stage_of_pond()
	_scene3d = pond
	_dig = SubViewport.new()
	_dig.size = Vector2i(int(SLATE_RECT.size.x), int(SLATE_RECT.size.y))
	_dig.disable_3d = true
	_dig.transparent_bg = false
	_dig.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_dig)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = SLATE_RECT.size
	_dig.add_child(black)
	_bed = ColorRect.new()
	_bed.position = SLATE_RECT.position - Vector2(120, 70)
	_bed.size = SLATE_RECT.size + Vector2(240, 140)
	_bed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bed.material = _bed_look()
	_root.add_child(_bed)
	_root.move_child(_bed, _slate.get_index())
	_shell = Shell.new()
	_shell.set("game", self)
	_shell.size = SLATE_RECT.size
	_shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slate.add_child(_shell)


func _bed_look() -> ShaderMaterial:
	var look := _bed_material(SAND)
	look.set_shader_parameter("sand", preload("res://assets/premium/ui/play/T_SandBed.webp"))
	return look


## What lies under the finger: `code` finds the furrow (deep(uv)) where the finger has been.
func _bed_material(code: String) -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = code.replace("deep(vec2 uv) { return", "deep(vec2 uv) { uv = (uv * vec2(%f, %f) - vec2(120.0, 70.0)) / vec2(%f, %f); if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) { return 0.0; } return" % [_bed.size.x, _bed.size.y, SLATE_RECT.size.x, SLATE_RECT.size.y])
	look.set_shader_parameter("furrow", _dig.get_texture())
	return look


## The shore of the pond, seen from above the sand; the child on its knees beside it.
func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var pond: Node3D = load("res://scripts/learning/activities/pond_stage.gd").build(stage)
	stage.call("look", Vector3(0.0, 4.4, 12.2), Vector3(0.0, 0.35, 2.6), 40.0)
	pond.call("_still", 0.0)
	_child3d = pond.call("add_hero", Vector3(-3.45, 0.12, 6.1), 0.9, 1.42, "Squat")
	return stage


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		for name_: String in ["Wipe", "Skip"]:
			var button := _root.get_node(name_) as Control
			button.position.y = 752.0
		_done_label.position.y = 400.0   # (over Doel, not on her)
		_ghost.modulate = faint).call_deferred()


const COL_SAND := Color(0.42, 0.27, 0.13, 0.30)


func _seat_doel(stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel3d = stage.call("add_doel", Vector3(3.6, 0.12, 6.2), 2.7, 2.75)
	_doel.call("set_home", Vector2(1330, 560))
	_doel.set("bubble_offset", Vector2(-60, -300))
	return _doel3d


# =============================================================================
# A round: the shell shows, the child writes
# =============================================================================

func _start_round(question: Dictionary) -> void:
	_showing = 0.0   # (nothing can be written before the letter lies there)
	_way = PackedVector2Array()
	super._start_round(question)
	_ghost.modulate = faint


## The letter lies on the sand now: the shell may show the way over it.
func _read_mask(token: int) -> void:
	await super._read_mask(token)
	if not is_inside_tree() or token != _round_token:
		return
	var id := str(_current.get("correct", ""))
	var image: Image = _viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		_find_way(id, Rect2(image.get_used_rect()))
	if _way.size() < 2 or int(_shown_times.get(id, 0)) > 0:
		_showing = -1.0
		return
	_shown_times[id] = 1
	var show := create_tween()
	show.tween_interval(0.4)
	show.tween_method(func(f: float) -> void: _showing = f, 0.0, 1.0, 1.4 + 0.5 * _dots_at.size() + _long(_way) / 520.0)
	show.tween_interval(0.35)
	show.tween_callback(func() -> void: _showing = -1.0)


var _shown_times: Dictionary = {}


## ink: where the whole letter lies on the sand. In it the hand's way over the body, and the dots.
func _find_way(id: String, ink: Rect2) -> void:
	_way = PackedVector2Array()
	_dots_at.clear()
	if not STROKES.has(id) or not ink.has_area():
		return
	var part := Letters3D.parts(letter_text(id))
	var all: AABB = Letters3D.mesh(letter_text(id)).get_aabb()
	var body: AABB = part["box"]
	var at := func(p: Vector3) -> Vector2: return ink.position + Vector2((p.x - all.position.x) / all.size.x, (all.end.y - p.y) / all.size.y) * ink.size
	_box = Rect2(at.call(Vector3(body.position.x, body.end.y, 0.0)), Vector2.ZERO).expand(at.call(Vector3(body.end.x, body.position.y, 0.0)))
	var points := PackedVector2Array()
	for p: Array in STROKES[id]:
		points.append(_box.position + Vector2(p[0], p[1]) * _box.size)
	# Soft through the points.
	for i in points.size() - 1:
		var a := points[maxi(i - 1, 0)]
		var d := points[mini(i + 2, points.size() - 1)]
		for k in 8:
			_way.append(points[i].cubic_interpolate(points[i + 1], a, d, k / 8.0))
	_way.append(points[-1])
	for dot: Array in part["dots"]:
		_dots_at.append(at.call(dot[0]))


static func _long(way: PackedVector2Array) -> float:
	var sum := 0.0
	for i in way.size() - 1:
		sum += way[i].distance_to(way[i + 1])
	return sum


func _draw_shell(ci: Control) -> void:
	if _showing < 0.0 or _way.size() < 2:
		return
	var body := 1.0 if _dots_at.is_empty() else 0.78
	var f := clampf(_showing / body, 0.0, 1.0)
	var upto := clampi(int(f * float(_way.size() - 1)), 0, _way.size() - 1)
	if upto >= 1:
		ci.draw_polyline(_way.slice(0, upto + 1), Color(0.45, 0.28, 0.12, 0.75), 30.0, true)
		ci.draw_polyline(_way.slice(0, upto + 1), Color(1.0, 0.93, 0.70, 0.9), 7.0, true)
	var tip := _way[upto]
	if _showing > body and not _dots_at.is_empty():
		var k := clampi(int((_showing - body) / (1.0 - body) * _dots_at.size()), 0, _dots_at.size() - 1)
		for i in k + 1:
			ci.draw_circle(_dots_at[i], 17.0, Color(0.45, 0.28, 0.12, 0.8))
		tip = _dots_at[k]
	preload("res://scripts/ui/hand_art.gd").draw(ci, tip, 0.95, 1.0, 0.2)


func _on_canvas_input(event: InputEvent) -> void:
	if _showing >= 0.0:
		return
	super._on_canvas_input(event)


func _add_point(point: Vector2) -> void:
	super._add_point(point)
	# The finger's line goes into the sand, not on top of it.
	if _drawing and _drawing.get_parent() != _dig:
		_drawing.reparent(_dig, false)
		_drawing.width = FURROW
		_drawing.default_color = Color.WHITE
	if _points_total % 9 == 1:
		AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/nibble.ogg"), 0.3)


func _check_done() -> void:
	super._check_done()
	if _round_locked:
		for line in _lines:
			line.default_color = Color.WHITE
		_ghost.modulate = Color(0, 0, 0, 0)
		if _child3d and _scene3d:
			_scene3d.call("act", _child3d, "Celebrate", 1.4)
