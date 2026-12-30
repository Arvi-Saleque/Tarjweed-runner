extends "res://scripts/learning/activities/medals.gd"
## লণ্ঠনের আলোয় খুঁজি (level 1.7) - night in the garden, hardly anything to be seen. The lantern's light goes
## where the finger goes; in the dark hang letters. The one that is heard is looked for with the light and
## touched. Nothing sudden comes out of the dark, and the light never goes out.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const VIEW := [Vector3(0.0, 2.9, 17.6), Vector3(0.0, 1.75, 6.0), 42.0]
## Where they hang (x, y, z): spread over the whole picture, some near and some far.
const PLACES := [Vector3(-2.7, 1.05, 10.2), Vector3(-1.5, 2.55, 8.0), Vector3(1.5, 0.95, 11.0), Vector3(3.7, 2.35, 9.4), Vector3(0.6, 2.35, 5.6)]
const DARK := """
shader_type canvas_item;
uniform vec2 at = vec2(0.5);
uniform float wide = 0.108;
uniform float shape = 1.778;
void fragment() {
	float r = length((UV - at) * vec2(1.0, 1.0 / shape)) / wide;
	float flicker = 1.0 + 0.015 * sin(TIME * 7.0) + 0.01 * sin(TIME * 11.3);
	float dark = smoothstep(0.72, 1.25, r * flicker);
	vec3 warm = vec3(1.0, 0.72, 0.30);
	float glow = smoothstep(1.15, 0.0, r) * 0.16;
	COLOR = vec4(mix(warm, vec3(0.01, 0.02, 0.07), dark), mix(glow, 0.93, dark));
}
"""

var _dark: ColorRect
var _light := Vector2(800, 520)
var _to := Vector2(800, 520)
var _touched_once: bool = false
var _ids: Array[String] = []


func _ready() -> void:
	game_title = "লণ্ঠনের আলোয় খুঁজি"
	lit = true
	many = 4
	line_find = ""
	task_find = "আলো নিয়ে হরফ খোঁজো"
	super._ready()


func _make_place() -> void:
	place = Garden.build(stage, true, false)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_dark = ColorRect.new()
	_dark.position = Vector2(-600, -400)   # (over a wider or taller screen too)
	_dark.size = BASE_SIZE + Vector2(1200, 800)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = DARK
	look.set_shader_parameter("shape", _dark.size.x / _dark.size.y)
	_dark.material = look
	_root.add_child(_dark)


func _seat() -> void:
	_doel.call("set_home", Vector2(130, 770))


## The new letters first; what hangs there stays the same, only the places change.
func _start_round(_question: Dictionary) -> void:
	_still = 0.0
	if _ids.is_empty():
		_ids = _pool.duplicate()
		_ids.shuffle()
		_ids.resize(mini(_ids.size(), PLACES.size() if _help > 1 else 3))
		if not _ids.has(str(_current["correct"])):
			_ids[0] = str(_current["correct"])
	elif not _ids.has(str(_current["correct"])):
		_ids[randi() % _ids.size()] = str(_current["correct"])
	var before := _ids.duplicate()
	while _ids == before and _ids.size() > 1:
		_ids.shuffle()
	_set_marks(_ids)


func _spot(i: int, _n: int) -> Transform3D:
	return Transform3D(Basis(), PLACES[i])


func _medal_size() -> float:
	return 1.25


func _good(i: int) -> void:
	_to = _spot_of(i)
	var node: Node3D = _marks[i]["node"]
	var near := create_tween()
	near.tween_property(node, "scale", Vector3.ONE * 1.35, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	near.tween_property(_dark, "modulate:a", 0.35, 0.5)   # for a moment the garden is seen
	near.tween_interval(1.1)
	near.tween_property(_dark, "modulate:a", 1.0, 0.4)
	near.tween_callback(_round_done)


func _spot_of(i: int) -> Vector2:
	return stage.call("project", (_marks[i]["node"] as Node3D).position)


## The light runs to the finger, wherever it is on the screen.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed):
		_to = _to_board((event as InputEventMouse).position)
		_touched_once = true
		_still = 0.0


func _process(delta: float) -> void:
	super._process(delta)
	if not _touched_once and _round == 1:   # at first it wanders by itself: this is how one looks
		_to = Vector2(800.0 + 520.0 * sin(_clock * 0.7), 560.0 + 170.0 * sin(_clock * 1.3))
	_light = _light.lerp(_to, 1.0 - exp(-9.0 * delta))
	(_dark.material as ShaderMaterial).set_shader_parameter("at", (_light - _dark.position) / _dark.size)
	_root.move_child(_dark, stage.get_index() + 1)


## A letter that lies in the dark cannot be picked by chance: the light must have reached it.
func _pick(i: int) -> void:
	if i < _marks.size() and _light.distance_to(_spot_of(i)) > 260.0:
		return
	super._pick(i)


func _give_hint() -> void:
	super._give_hint()
	for i in _marks.size():
		if str(_marks[i]["id"]) == str(_current.get("correct", "")):
			_to = _spot_of(i)


func _draw_hand(ci: Control, t: float) -> void:
	if _round == 1 and not _touched_once and _clock > 3.0:
		HandArt.draw(ci, _light + Vector2(0, 30.0 + 6.0 * sin(t * 3.0)), 1.0, 1.0, 0.0)


func _teaches_itself() -> bool:
	return true   # (its own hand carries the light)
