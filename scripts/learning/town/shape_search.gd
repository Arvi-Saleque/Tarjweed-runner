extends "res://scripts/learning/town/shape_build.gd"
## লণ্ঠনের আলোয় (2.18) - the hidden room lies in the dark (a soft blue dark, nothing to be afraid of). Where the finger goes the light of the lantern goes; on a sign, a book, a
## box there are faces. The one that is asked for is touched in the light, and a lamp stays lit there: bit by bit the whole room is bright.

const LAMP := preload("res://assets/premium/ui/play/T_TownBluelamp.webp")
const GOLD_LAMP := preload("res://assets/premium/ui/play/T_TownStarlamp.webp")
## [picture, size, middle, where its letter stands, how much room the letter has]
const THINGS := [
	[preload("res://assets/premium/ui/play/T_TownSign.webp"), Vector2(236, 148), Vector2(1190, 350), Vector2(0.5, 0.5), Vector2(0.58, 0.62)],
	[preload("res://assets/premium/ui/play/T_TownCoverC.webp"), Vector2(150, 192), Vector2(930, 380), Vector2(0.455, 0.555), Vector2(0.62, 0.52)],
	[preload("res://assets/premium/ui/play/T_TownBox.webp"), Vector2(232, 203), Vector2(1110, 730), Vector2(0.5, 0.72), Vector2(0.38, 0.30)],
	[preload("res://assets/premium/ui/play/T_TownSign.webp"), Vector2(236, 148), Vector2(640, 350), Vector2(0.5, 0.5), Vector2(0.58, 0.62)],
	[preload("res://assets/premium/ui/play/T_TownCoverA.webp"), Vector2(150, 192), Vector2(790, 710), Vector2(0.455, 0.555), Vector2(0.62, 0.52)],
	[preload("res://assets/premium/ui/play/T_TownBox.webp"), Vector2(232, 203), Vector2(470, 730), Vector2(0.5, 0.72), Vector2(0.38, 0.30)],
]
const LAMPS := [Vector2(1300, 560), Vector2(400, 540), Vector2(830, 540), Vector2(1040, 250), Vector2(610, 560), Vector2(780, 250)]
const DARK := """
shader_type canvas_item;
uniform vec4 lights[7];
uniform vec2 from;
uniform vec2 size;
uniform float dark = 0.93;
void fragment() {
	vec2 at = from + UV * size;
	float left = 1.0;
	float warm = 0.0;
	for (int i = 0; i < 7; i++) {
		float near = smoothstep(lights[i].z * 1.12, lights[i].z * 0.36, distance(at, lights[i].xy)) * lights[i].w;
		left *= 1.0 - near;
		warm += near;
	}
	COLOR = vec4(mix(vec3(0.03, 0.05, 0.17), vec3(0.95, 0.72, 0.32), 0.10 * min(warm, 1.0)), max(left * dark, 0.06 * min(warm, 1.0) * dark));
}
"""

var _night: ColorRect
var _lamp: TextureRect
var _at := Vector2(830, 540)
var _aim := Vector2(830, 540)
var _held := false
var _lit: Array[Vector4] = []
var _t := 0.0


func _ready() -> void:
	game_title = "লণ্ঠনের আলোয়"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_search"
	done_wait = 1.8
	super._ready()


func _build_board() -> void:
	var floor_ := Control.new()
	floor_.position = Vector2(-120, 200)
	floor_.size = Vector2(1840, 740)
	floor_.gui_input.connect(_on_dark.bind(floor_))
	board.add_child(floor_)
	_night = ColorRect.new()
	_night.position = Vector2(-600, -400)
	_night.size = Vector2(2800, 1800)
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = DARK
	look.set_shader_parameter("from", _night.position)
	look.set_shader_parameter("size", _night.size)
	_night.material = look
	board.add_child(_night)
	_lamp = add_picture(LAMP, Rect2(0, 0, 92, 127))
	_shine()


func _thing_with(item: String, i: int) -> Tile:
	var one: Array = THINGS[i]
	var tile := Tile.new().setup(one[0], one[1])
	tile.item = item
	tile.letter = make_letter(letter_text(item), (one[1] as Vector2) * (one[3] as Vector2), (one[1] as Vector2) * (one[4] as Vector2), Kit.INK)
	tile.add_child(tile.letter)
	return tile


func _start_round(question: Dictionary) -> void:
	super(question)
	# The same three answers, each on a thing of the room.
	var items: Array[String] = []
	for tile in _answers:
		items.append(tile.item)
	clear(_answers)
	var spots := range(6)
	spots.shuffle()
	for i in items.size():
		var tile := _thing_with(items[i], spots[i])
		tile.put(THINGS[spots[i]][2])
		tile.pressed.connect(_answer_tile.bind(tile))
		tile.gui_input.connect(_on_dark.bind(tile))
		board.add_child(tile)
		_answers.append(tile)
	_night.move_to_front()
	_lamp.move_to_front()


func _on_dark(event: InputEvent, on: Control) -> void:
	if not (event is InputEventMouse):
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
		_night.move_to_front()
		_lamp.move_to_front()
	if _held:
		_aim = on.position + (event as InputEventMouse).position


func _is_lit(at: Vector2) -> bool:
	if _at.distance_to(at) < 150.0:
		return true
	return _lit.any(func(one: Vector4) -> bool: return Vector2(one.x, one.y).distance_to(at) < one.z * 0.6)


## In the dark a touch only brings the light; what is seen can be chosen.
func _answer_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	if not _is_lit(tile.middle()):
		_aim = tile.middle()
		return
	super(tile)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, _from: Vector2) -> void:
	var at: Vector2 = LAMPS[i]
	var k := _lit.size()
	_lit.append(Vector4(at.x, at.y, 330.0, 0.0))
	var stand := add_picture(GOLD_LAMP, Rect2(at - Vector2(34, 44), Vector2(68, 88)))
	stand.pivot_offset = Vector2(34, 88)
	stand.scale = Vector2.ZERO
	var go := create_tween()
	go.tween_property(stand, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		joy(at))
	go.tween_method(func(f: float) -> void: _lit[k] = Vector4(at.x, at.y, 330.0, f), 0.0, 1.0, 0.6)


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.5)
	on.tween_method(func(f: float) -> void: (_night.material as ShaderMaterial).set_shader_parameter("dark", f), 0.93, 0.0, 1.2)
	on.parallel().tween_property(_lamp, "modulate:a", 0.0, 0.6)
	on.tween_callback(func() -> void: _doel.call("say", "sh_search_done", "", 2.8))
	return 4.0


func _shine() -> void:
	var lights: Array[Vector4] = [Vector4(_at.x, _at.y, 235.0 + 8.0 * sin(_t * 5.0), 1.0)]
	lights.append_array(_lit)
	while lights.size() < 7:
		lights.append(Vector4(-9999.0, -9999.0, 1.0, 0.0))
	(_night.material as ShaderMaterial).set_shader_parameter("lights", lights)
	_lamp.position = _at + Vector2(62, 40 + 5.0 * sin(_t * 1.7))
	_lamp.rotation = clampf((_aim - _at).x * 0.0016, -0.28, 0.28)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _night:
		_at = _at.lerp(_aim, 1.0 - exp(-6.0 * delta))
		_shine()
