extends "res://scripts/learning/town/shape_build.gd"
## হারানো মানচিত্র (2.13) - the wind has blown eight pieces out of the round map of the sky: the two rows of the Qaida, four faces and four faces. All pieces have one form;
## the letters stand upright on the map. When it is whole it becomes a globe, and the child may turn it with a finger.

const MAP := preload("res://assets/premium/ui/play/T_TownSkymap.webp")
const SLICE := preload("res://assets/premium/ui/play/T_TownSkyslice.webp")
const FACE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const AT := Vector2(830, 450)
const PIECE := Vector2(160.3, 197.7)
const TIP := Vector2(80.0, 190.4)

var _map: Array[Control] = []
var _hint: Control
var _globe: Node3D
var _grip := false
var _spin := 0.5
var _go_on: Button
var _t := 0.0


func _ready() -> void:
	game_title = "হারানো মানচিত্র"
	first_line = "sh_skymap"
	kinds = ["room"]
	answer_size = Vector2(150, 185)
	super._ready()
	_plan.clear()
	for letter in letters.slice(0, 2):
		for item in all_forms(letter):
			_plan.append(["room", item])


func _thing_with(item: String, _i: int) -> Tile:
	var tile := Tile.new().setup(SLICE, answer_size)
	tile.item = item
	add_picture(FACE, Rect2(12, 14, 126, 126), tile)
	tile.letter = make_letter(letter_text(item), Vector2(75, 77), Vector2(88, 76), Kit.INK)
	tile.add_child(tile.letter)
	return tile


func _build_thing() -> void:
	_map.append(add_picture(MAP, Rect2(AT - Vector2(230, 230), Vector2(460, 460))))
	_hint = Control.new()
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.draw.connect(func() -> void:
		if _built < 8 and _map.size() < 18:
			_hint.draw_circle(AT + ray(_built) * 116.0, 30.0 + 5.0 * sin(_t * 4.0), Color(1.0, 0.85, 0.35, 0.55), true, -1.0, true))
	board.add_child(_hint)


## The middle line of piece i, round from the top to the right.
static func ray(i: int) -> Vector2:
	return Vector2.from_angle(-PI * 0.5 + (i + 0.5) * TAU / 8.0)


func _grow(i: int, from: Vector2) -> void:
	var item := str(_current["correct"])
	send(item, from, AT + ray(i) * 110.0, 0.7, func(tile: Tile) -> void:
		tile.queue_free()
		var piece := add_picture(SLICE, Rect2(AT - TIP, PIECE))
		piece.pivot_offset = TIP
		piece.rotation = (i + 0.5) * TAU / 8.0
		_map.append(piece)
		piece.modulate = Color(2.2, 2.0, 1.5)      # (it lights up, and keeps a little of the light)
		create_tween().tween_property(piece, "modulate", Color(1.28, 1.24, 1.12), 1.4)
		var set_ := new_tile("", AT + ray(i) * 130.0, 94.0, FACE)
		set_.still = true
		set_.item = item
		set_.letter = make_letter(letter_text(item), set_.size * 0.5, Vector2(66, 56), Kit.INK)
		set_.add_child(set_.letter)
		_map.append(set_)
		AudioManager.play_impact()
		joy(set_.middle()))
	if i == rounds_total - 1:
		hold = true
		var on := create_tween()
		on.tween_interval(2.0)
		on.tween_callback(_make_globe)


func _make_globe() -> void:
	_retask("আঙুলে গোলকটা ঘোরাও")
	_doel.call("say", "sh_skymap_done", "", 4.0)
	_hint.visible = false
	for one: Control in _map + [_tray]:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.6)
	_globe = place.put("town_star_globe", Vector3(0.0, 0.0, 4.4), 1.5, 0.0, stage.world)
	_globe.scale *= 0.2
	create_tween().tween_property(_globe, "scale", _globe.scale * 5.0, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	place.sparkle(Vector3(0.0, 2.4, 5.4), 30)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var hold_ := Control.new()
	hold_.position = Vector2(440, 215)
	hold_.size = Vector2(780, 520)
	hold_.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			_grip = event.pressed
		elif event is InputEventMouseMotion and _grip:
			_globe.rotation.y += (event as InputEventMouseMotion).relative.x * 0.012
			_spin = clampf((event as InputEventMouseMotion).relative.x * 0.3, -5.0, 5.0))
	board.add_child(hold_)
	_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
	_go_on.name = "Go"
	_go_on.position = Vector2(1080, 770)
	_go_on.pressed.connect(func() -> void:
		if _go_on.visible:
			_go_on.visible = false
			_round_done())
	board.add_child(_go_on)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _hint:
		_hint.queue_redraw()
	if _globe and not _grip:
		_globe.rotation.y += _spin * delta
		_spin = lerpf(_spin, 0.4 * signf(_spin) if _spin != 0.0 else 0.4, 1.0 - exp(-1.2 * delta))


func right_move() -> Array:
	if _go_on:
		return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO] if _go_on.visible else ["", Vector2.ZERO, Vector2.ZERO]
	return super()
