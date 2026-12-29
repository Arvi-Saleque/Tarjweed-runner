extends "res://scripts/learning/town/shape_build.gd"
## বলয়ের যন্ত্র (2.16) - a great dial with eight plates. In its middle stands what is looked for: first a face to match, then a letter whose other face is on the ring, at last
## hamza on one of its seats. The child turns the ring with a finger (or touches a plate and it comes up), and when the right one stands under the golden hand presses the
## green button. The plates always stay upright.

const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const DIAL := preload("res://assets/premium/ui/play/T_TownDial.webp")
const HAND := preload("res://assets/premium/ui/play/T_TownPointer.webp")
const PLATE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const AT := Vector2(830, 566)
const FAR := 253.0

var _dial: TextureRect
var _middle: Tile
var _ok: Button
var _turn := 0.0
var _held := false
var _last := 0.0
var _moved := 0.0
var _glide: Tween
var _over: Control
var _t := 0.0


func _ready() -> void:
	game_title = "বলয়ের যন্ত্র"
	rounds = 6
	kinds = ["room"]
	done_wait = 1.8
	fixed_places = true
	super._ready()
	var hamza: Array = []
	var plain: Array = []
	for one: Array in _plan:
		(hamza if ListenManager.base_id(one[1]) == "29_hamza" else plain).append(one)
	for form in ListenManager.real_forms("29_hamza"):
		if hamza.size() < 2:
			hamza.append(["room", ListenManager.form_item("29_hamza", form)])
	while plain.size() < 4:
		plain.append(["room", ListenManager.form_item("28_ya", ["initial", "final"][plain.size() % 2])])
	_plan = plain.slice(0, 4) + hamza.slice(0, 2)


func _build_board() -> void:
	_dial = add_picture(DIAL, Rect2(AT - Vector2(327, 327), Vector2(654, 654)))
	_dial.pivot_offset = Vector2(327, 327)
	var hold_ := Control.new()
	hold_.position = AT - Vector2(330, 330)
	hold_.size = Vector2(660, 660)
	hold_.gui_input.connect(_on_dial.bind(hold_))
	board.add_child(hold_)
	_over = Control.new()
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(func() -> void:
		for k in 24:                       # brass studs and a bright edge
			var a := TAU * k / 24.0 + _turn
			_over.draw_circle(AT + Vector2.from_angle(a) * 318.0, 6.5, Color("8A5A14"), true, -1.0, true)
			_over.draw_circle(AT + Vector2.from_angle(a) * 318.0 - Vector2(1.5, 2.0), 4.0, Color("FFE9A8"), true, -1.0, true)
		_over.draw_arc(AT, 306.0, -2.5, -0.9, 40, Color(1.0, 0.97, 0.80, 0.55), 8.0, true)
		_draw_lights())
	board.add_child(_over)
	add_picture(HAND, Rect2(AT.x - 46, 208, 92, 84))
	_ok = Kit.RoundButton.new().setup("green", 150.0, "s_check", 0.62)
	_ok.name = "Ok"
	_ok.position = Vector2(1230, 650)
	_ok.pressed.connect(_press_ok)
	board.add_child(_ok)


func _draw_lights() -> void:
	for k in 6:                            # a light on the inner ring for every round that is done
		var at := AT + Vector2.from_angle(-PI * 0.5 + TAU * k / 6.0 + _t * 0.15) * 155.0
		if k < _built:
			_over.draw_circle(at, 22.0, Color(1.0, 0.86, 0.4, 0.35), true, -1.0, true)
		Lamp.star_at(_over, at, 15.0, Color("FFD75A") if k < _built else Color(0.45, 0.52, 0.80))


func _part() -> int:                       # 0 the same face, 1 the letter's other face, 2 hamza
	return (_round - 1) / 2


func _start_round(question: Dictionary) -> void:
	clear(_answers)
	if is_instance_valid(_middle):
		_middle.queue_free()
	_busy = false
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	_retask(["একই রকম চেহারাটা আনো", "এই হরফের চেহারাটা আনো", "হামযা যেটায় আছে, সেটা আনো"][_part()])
	_middle = new_tile(item if _part() == 0 else letter, AT, 168.0, PLATE)
	_middle.still = true
	_middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_middle.hop()
	var items: Array[String] = [item]
	var more: Array[String] = []
	for other in letters:
		for form in ListenManager.real_forms(other):
			var one := ListenManager.form_item(other, form)
			if one != item and (other != letter or _part() == 0) and not (_part() == 0 and letter_text(one) == letter_text(item)):
				more.append(one)
	more.shuffle()
	more.sort_custom(func(a: String, b: String) -> bool: return int(ListenManager.base_id(a) == letter) > int(ListenManager.base_id(b) == letter))
	items.append_array(more.slice(0, 7))
	items.shuffle()
	if items[0] == item:                   # (it never stands ready under the hand)
		items.reverse()
	for i in items.size():
		var tile := new_tile(items[i], AT, 112.0, PLATE)
		tile.letter.queue_free()
		tile.letter = make_letter(letter_text(items[i]), tile.size * 0.5, tile.size * Vector2(0.62, 0.52), Kit.INK)
		tile.add_child(tile.letter)
		tile.pressed.connect(_bring.bind(i))
		tile.gui_input.connect(_on_dial.bind(tile))
		_answers.append(tile)
	_turn = 0.0
	_hang()


func _ask_again() -> void:
	ask(["sh_rings", "sh_rings_letter", "sh_rings_hamza"][_part()], "" if _part() == 0 else ListenManager.base_id(str(_current["correct"])), 3.2)


func _angle(i: int) -> float:
	return -PI * 0.5 + _turn + TAU * i / 8.0


func _hang() -> void:
	for i in _answers.size():
		if is_instance_valid(_answers[i]):
			_answers[i].position = AT + Vector2.from_angle(_angle(i)) * FAR - _answers[i].size * 0.5
	_dial.rotation = _turn


## The plate that stands under the hand now.
func _top() -> int:
	return posmod(-roundi(_turn / (TAU / 8.0)), 8)


func _bring(i: int) -> void:
	if _busy or _round_locked or _moved > 18.0:
		return
	var to := _turn + wrapf(-PI * 0.5 - _angle(i), -PI, PI)
	_go_to(to, 0.5)


func _go_to(to: float, seconds: float) -> void:
	if _glide:
		_glide.kill()
	_glide = create_tween()
	_glide.tween_property(self, "_turn", to, seconds + 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)      # (it falls into its notch)
	_glide.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_click))


func _on_dial(event: InputEvent, _on: Control) -> void:
	if _busy or _round_locked or not (event is InputEventMouse):
		return
	var at := board.get_global_transform().affine_inverse() * (event as InputEventMouse).global_position - AT
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_held = true
			_moved = 0.0
			_last = at.angle()
			if _glide:
				_glide.kill()
		elif _held:
			_held = false
			if _moved > 18.0:
				_go_to(roundf(_turn / (TAU / 8.0)) * TAU / 8.0, 0.25)
	elif event is InputEventMouseMotion and _held and at.length() > 60.0:
		var way := wrapf(at.angle() - _last, -PI, PI)
		_last = at.angle()
		_moved += absf(way) * FAR
		_turn += way


func _press_ok() -> void:
	if _busy or _round_locked or _answers.is_empty() or (_glide and _glide.is_running()):
		return
	var tile := _answers[_top()]
	if _right(tile):
		_answer_tile(tile)
		return
	mark(str(_current["correct"]), false, tile.item, "name")
	tile.shake()
	name_it(tile.item)
	_doel.call("say", dots_line(), "", 2.4)
	if _round_misses >= help_after():
		_give_hint()


func _keeps_tile() -> bool:
	return true


func _grow(_i: int, from: Vector2) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	joy(from)
	# The great machine behind answers: a light runs over to it.
	place.sparkle(Vector3(0.3, 2.7, -2.0), 20)
	var light: MeshInstance3D = place.add_glow(Vector3(0.3, 2.6, -1.6), Vector2(7.0, 7.0), Color("FFD98A"), false, null, 0.8)
	create_tween().tween_callback(light.queue_free).set_delay(1.3)
	send(str(_current["correct"]), from, AT, 1.0)
	create_tween().tween_property(self, "_turn", _turn + TAU * 0.5, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func send(item: String, from: Vector2, to: Vector2, big: float, then: Callable = Callable(), seconds: float = 0.55) -> Tile:
	var tile := new_tile(item, from, 168.0, PLATE)
	tile.still = true
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(tile, "position", to - tile.size * 0.5, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(_middle):
		_middle.queue_free()
	_middle = tile
	return tile


func _all_done() -> float:
	_doel.call("say_next", "sh_rings_done", "", 3.0)
	return 2.0


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _dial:
		_hang()
		_over.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _glide and _glide.is_running():
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _right(_answers[_top()]):
		return ["tap", _ok.position + _ok.size * 0.5, Vector2.ZERO]
	return super()
