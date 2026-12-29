extends "res://scripts/learning/town/shape_game.gd"
## চলন্ত বইয়ের ট্রলি (2.5) - a little cart with a book stands on the rails before three gates: start, middle, end, from right to left. The child
## touches the gate where the shape belongs; the switch turns, the cart rolls there and is unloaded. At a wrong gate it stops and rolls
## back. No hurry anywhere.

const CART := preload("res://assets/premium/ui/play/T_TownCart.webp")
const Table = preload("res://scripts/learning/town/shape_table.gd")
const RACK := preload("res://assets/premium/ui/play/T_TownRack.webp")
const WHEELS := [44.7, 185.3]
const WHEEL_Y := 103.6
const START := Vector2(830, 800)
const GATE := Vector2(224, 276)

var _gates: Array[Tile] = []
var _rails: Control
var _cart: Control
var _book: Tile
var _wheels: Control
var _turned := 0.0
var _way := 1
var _plan: Array[String] = []


func _ready() -> void:
	game_title = "চলন্ত বইয়ের ট্রলি"
	super._ready()
	var by_form := {"initial": [], "medial": [], "final": []}
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			if by_form.has(form):
				(by_form[form] as Array).append(ListenManager.form_item(letter, form))
	for form: String in by_form:
		(by_form[form] as Array).shuffle()
		_plan.append_array((by_form[form] as Array).slice(0, 3))
	_plan.shuffle()
	_plan = _plan.slice(0, 8)
	rounds_total = _plan.size()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_rails = Control.new()
	_rails.size = BASE_SIZE
	_rails.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rails.draw.connect(_draw_rails)
	board.add_child(_rails)
	for i in 3:
		add_picture(RACK, Rect2(830.0 + 400.0 * (1 - i) - 168.0, 176.0, 336.0, 400.0))      # (the bookcase the cart brings the book to)
		var gate := new_room(FORMS[i + 1], Vector2(830.0 + 400.0 * (1 - i), 236.0), GATE)
		var word := gate.get_node("Name") as Label
		word.add_theme_color_override("font_color", Color.WHITE)
		word.add_theme_color_override("font_outline_color", Color("14532D"))
		word.add_theme_constant_override("outline_size", 14)
		gate.pressed.connect(_go.bind(i))
		_gates.append(gate)
	_cart = Control.new()
	_cart.size = Vector2(230, 128)
	_cart.pivot_offset = Vector2(115, 118)
	_cart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_cart)
	add_picture(CART, Rect2(Vector2.ZERO, _cart.size), _cart)
	_wheels = Control.new()
	_wheels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cart.add_child(_wheels)
	_wheels.draw.connect(func() -> void:
		for x: float in WHEELS:
			for k in 4:
				_wheels.draw_line(Vector2(x, WHEEL_Y), Vector2(x, WHEEL_Y) + Vector2.from_angle(_turned + k * PI * 0.5) * 13.0, Color("4B3A2A"), 4.0, true))


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_retask("ট্রলি কোন ঘরে যাবে?")
	if is_instance_valid(_book):
		_book.queue_free()
	for gate in _gates:
		letter_on(gate, "")
	var item := str(question["correct"])
	_book = Tile.new().setup(Table.COVERS[_round % 4], Vector2(142, 181))
	_book.still = true
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.position = Vector2(44, -146)
	_book.letter = make_letter(letter_text(item), _book.size * Vector2(0.455, 0.555), _book.size * Vector2(0.56, 0.42), Kit.INK)
	_book.add_child(_book.letter)
	_cart.add_child(_book)
	_cart.move_child(_book, 0)
	_roll(0.0)


func _ask_again() -> void:
	ask("sh_trolley" if _round == 1 and not _round_missed else "sh_ask_where", "", 3.0)


## A point of way i (0 at the right) at f, and how large things are there.
func _at_way(i: int, f: float) -> Vector2:
	var to := Vector2(830.0 + 400.0 * (1 - i), 612.0)
	var a := START + Vector2(0, -120)
	var b := to + Vector2(0, 130)
	return START.bezier_interpolate(a, b, to, f)


func _roll(f: float) -> void:
	var at := _at_way(_way, f)
	_turned = f * 26.0 * (1.0 if _way > 0 else -1.0)
	if _wheels:
		_wheels.queue_redraw()
	_cart.scale = Vector2.ONE * lerpf(1.0, 0.62, f)
	_cart.position = at - _cart.pivot_offset + Vector2(0, 6)


func _draw_rails() -> void:
	var order := [0, 1, 2]
	order.erase(_way)
	order.append(_way)
	for i: int in order:
		var on := i == _way
		for k in 17:
			var f := k / 16.0
			var at := _at_way(i, f)
			var wide := lerpf(62.0, 34.0, f)
			var ahead := (_at_way(i, minf(1.0, f + 0.02)) - _at_way(i, maxf(0.0, f - 0.02))).normalized()
			var side := Vector2(-ahead.y, ahead.x)
			_rails.draw_line(at - side * wide * 1.35, at + side * wide * 1.35, Color("5B3318"), lerpf(17.0, 9.0, f), true)
		for s: float in [-1.0, 1.0]:
			var line := PackedVector2Array()
			for k in 33:
				var f := k / 32.0
				var ahead := (_at_way(i, minf(1.0, f + 0.02)) - _at_way(i, maxf(0.0, f - 0.02))).normalized()
				line.append(_at_way(i, f) + Vector2(-ahead.y, ahead.x) * s * lerpf(62.0, 34.0, f))
			_rails.draw_polyline(line, Color("4B5058") if on else Color("6E6A62"), 13.0, true)
			_rails.draw_polyline(line, Color("E8EEF4") if on else Color("A6A196"), 6.0, true)


func _go(i: int) -> void:
	if _busy or _round_locked:
		return
	_busy = true
	if _way != i:
		_way = i
		AudioManager.play_impact()          # (the switch turns)
		_rails.queue_redraw()
	var item := str(_current["correct"])
	var right := ListenManager.form_of(item).get_slice("_", 0) == FORMS[i + 1]
	mark(item, right, "" if right else ListenManager.form_item(ListenManager.base_id(item), FORMS[i + 1]), "place")
	if right:
		_round_locked = true
		_doel.call("hide_help")
	var gate := _gates[i]
	var roll := create_tween()
	roll.tween_interval(0.25)
	roll.tween_method(_roll, 0.0, 1.0 if right else 0.72, 1.3 if right else 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not right:
		roll.tween_callback(func() -> void:
			gate.shake()
			_doel.call("say", "sh_look_arm", "", 2.8))
		roll.tween_interval(0.5)
		roll.tween_method(_roll, 0.72, 0.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		roll.tween_callback(func() -> void:
			_busy = false
			if _round_misses >= help_after():
				_give_hint())
		return
	roll.tween_callback(func() -> void:
		_book.visible = false
		letter_on(gate, item)
		gate.hop()
		name_it(item)
		joy(gate.middle()))
	roll.tween_interval(1.2)
	roll.tween_method(_roll, 1.0, 0.0, 0.8).set_trans(Tween.TRANS_SINE)
	roll.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	return _gates[FORMS.find(ListenManager.form_of(item).get_slice("_", 0)) - 1]


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control(str(_current["correct"])) as Tile).middle(), Vector2.ZERO]
