extends "res://scripts/learning/town/shape_build.gd"
## আলোর গোলক (2.14) - glass balls glow, in each a face of a letter. The child looks, the light goes out, and Doel asks where one of them was. Two balls first, then three,
## then four. To forget is not the same as not to know: a wrong ball only shows what is in it, nothing is written down against the letter, and the eye button lights all again.

const GLASS := preload("res://assets/premium/ui/play/T_TownBubble.webp")
const FOOT := preload("res://assets/premium/ui/play/T_TownOrbbase.webp")
const PLATE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const HOW_MANY := [2, 2, 3, 3, 4, 4]

var _feet: Array[TextureRect] = []
var _eye: Button
var _sparks: Control
var _shown := false
var _t := 0.0


func _ready() -> void:
	game_title = "আলোর গোলক"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_orbs"
	fixed_places = true
	super._ready()


func _build_board() -> void:
	_eye = Kit.PillButton.new().setup("আবার দেখি", "green", Vector2(330, 100), 42, "s_again_white")
	_eye.name = "Again"
	_eye.position = Vector2(665, 778)
	_eye.pressed.connect(func() -> void:
		if not _busy and not _round_locked:
			_look())
	board.add_child(_eye)
	_sparks = Control.new()
	_sparks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sparks.draw.connect(func() -> void:
		for one in _answers:               # every ball the same: a soft light within, a bright rim of glass
			if is_instance_valid(one):
				var r := one.size.x * 0.5
				for k in 3:
					_sparks.draw_circle(one.middle(), r * (0.78 - 0.16 * k), Color(0.62, 0.86, 1.0, 0.07 if _shown else 0.11), true, -1.0, true)
				_sparks.draw_arc(one.middle(), r * 0.90, -2.7, -1.5, 24, Color(1, 1, 1, 0.65), 7.0, true)
				_sparks.draw_arc(one.middle(), r * 0.90, 0.5, 1.3, 18, Color(0.70, 0.92, 1.0, 0.45), 6.0, true)
		for one in _answers:
			if is_instance_valid(one):
				for k in 9:
					var a := _t * (0.5 + 0.09 * k) + k * 2.1
					_sparks.draw_circle(one.middle() + Vector2(cos(a), 0.62 * sin(a * 1.3)) * ((86.0 if _shown else 30.0) + 4.0 * k), 3.0 + k % 3, Color(1.0, 0.88, 0.5, 0.8 if not _shown else 0.45), true, -1.0, true))
	board.add_child(_sparks)


func _start_round(question: Dictionary) -> void:
	clear(_answers)
	clear(_feet)
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	var items: Array[String] = [item]
	var more: Array[String] = []
	for other in brothers(letter):
		if ListenManager.real_forms(other).has(form):
			more.append(ListenManager.form_item(other, form))
	more = more.slice(0, 2)
	for f in ListenManager.real_forms(letter):
		if f != form:
			more.append(ListenManager.form_item(letter, f))
	more.shuffle()
	items.append_array(more.slice(0, HOW_MANY[_round - 1] - 1))
	items.shuffle()
	var wide := 250.0 if items.size() < 4 else 222.0
	var step := 330.0 if items.size() < 4 else 246.0
	for i in items.size():
		var at := Vector2(830.0 + step * ((items.size() - 1) * 0.5 - i), 470.0)
		_feet.append(add_picture(FOOT, Rect2(at + Vector2(-wide * 0.46, wide * 0.40), Vector2(wide * 0.92, wide * 0.44))))
		var orb := Tile.new().setup(GLASS, Vector2(wide, wide))
		orb.item = items[i]
		var plate := add_picture(PLATE, Rect2(Vector2(wide, wide) * 0.20, Vector2(wide, wide) * 0.60), orb)
		orb.letter = make_letter(letter_text(items[i]), Vector2(wide, wide) * 0.5, Vector2(wide * 0.40, wide * 0.34), Kit.INK)
		orb.add_child(orb.letter)
		orb.move_child(orb.picture, 1)       # (plate, glass, letter: the letter stands clear)
		orb.set_meta("plate", plate)
		orb.put(at)
		orb.pressed.connect(_answer_tile.bind(orb))
		board.add_child(orb)
		_answers.append(orb)
	_sparks.move_to_front()
	_look()


## All light up, long enough to read them, and go out again.
func _look() -> void:
	_busy = true
	_shown = true
	_eye.disabled = true
	_retask("ভালো করে দেখে রাখো")
	for orb in _answers:
		_light(orb, 1.0)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var on := create_tween()
	on.tween_interval(1.6 + 0.8 * _answers.size())
	on.tween_callback(func() -> void:
		for orb in _answers:
			_light(orb, 0.0)
		_shown = false
		_busy = false
		_eye.disabled = false
		var form := ListenManager.form_of(str(_current["correct"]))
		_retask({"initial": "শুরুর চেহারাটা কোথায় ছিল?", "medial": "মাঝের চেহারাটা কোথায় ছিল?", "final": "শেষের চেহারাটা কোথায় ছিল?"}.get(form.get_slice("_", 0), "কোথায় ছিল?"))
		_question())


func _light(orb: Tile, much: float) -> void:
	for one: CanvasItem in [orb.letter, orb.get_meta("plate")]:
		create_tween().tween_property(one, "modulate:a", much, 0.35)


func _question() -> void:
	var item := str(_current["correct"])
	_doel.call("say", ROOM_ASKS[ListenManager.form_of(item).get_slice("_", 0)], "", 2.6)
	name_it(item)


func _ask_again() -> void:
	if _busy:
		_doel.call("say", first_line if _round == 1 else "sh_orbs_look", "", 3.0)
	else:
		_question()


func _answer_tile(orb: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if orb.item != item:
		_busy = true
		orb.shake()
		_light(orb, 1.0)
		_doel.call("say", "sh_orbs_other", "", 2.8)
		var on := create_tween()
		on.tween_interval(1.7)
		on.tween_callback(_look)
		return
	_round_locked = true
	mark(item, true)
	name_it(item)
	_doel.call("hide_help")
	for one in _answers:
		_light(one, 1.0)
	_shown = true
	orb.glow = 1.0
	orb.queue_redraw()
	orb.hop()
	joy(orb.middle())
	var on := create_tween()
	on.tween_interval(1.9)
	on.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _sparks:
		_sparks.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return super()
