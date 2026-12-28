extends "res://scripts/learning/town/shape_build.gd"
## চার বন্ধুর চার সমস্যা (2.23) - four pupils at their desks, each stuck on something else: one mixes up the dots, one the start and the middle, one cannot tell whose a face
## is, one looks for the six friends. The child goes to whom it likes first and helps with two questions; then that pupil beams.

const Hide = preload("res://scripts/learning/town/shape_hide.gd")
const SIGNS := ["dot_box", "rope", "magnifier", "ribbon"]
const LINES := ["sh_desk_dots", "sh_desk_place", "sh_desk_who", "sh_desk_six"]
const DOTTED := ["02_ba", "03_ta", "04_tha", "25_nun", "05_jim", "07_kha", "20_fa", "21_qaf", "12_sin", "13_shin"]
const X := [1250.0, 970.0, 690.0, 410.0]

var _desks: Array[Tile] = []
var _helped: Array[int] = []
var _at := -1                          # whose desk (-1: the child is choosing)
var _left := 0
var _sets: Array = []
var _t := 0.0


func _ready() -> void:
	game_title = "চার বন্ধুর চার সমস্যা"
	rounds = 8
	show_at = Vector2(830, 508)
	show_size = 170.0
	super._ready()
	var weak := func(pool: Array, form_ok: Callable) -> Array:
		var items: Array = []
		for letter: String in pool:
			for form in ListenManager.real_forms(letter):
				if form_ok.call(form):
					items.append(ListenManager.form_item(letter, form))
		items.shuffle()
		items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		return items
	var plain := letters.filter(func(l: String) -> bool: return ListenManager.is_connector(l) and l != "29_hamza")
	var dots: Array = weak.call(DOTTED.filter(func(l: String) -> bool: return letters.has(l)), func(_f: String) -> bool: return true)
	var where: Array = weak.call(plain, func(f: String) -> bool: return f != "final")
	var who: Array = weak.call(plain, func(f: String) -> bool: return f != "initial")
	var six := Hide.SIX.duplicate()
	six.shuffle()
	_sets = [[["room", dots[0]], ["room", dots[1]]], [["where", where[0]], ["where", where[1]]], [["who", who[0]], ["who", who[1]]], [["room", ListenManager.form_item(six[0], "final")], ["room", six[1]]]]
	_plan = _sets[0] + _sets[1] + _sets[2] + _sets[3]      # (put in the order of the child's choosing, _go_to)


func _build_board() -> void:
	for one: Array in [["student_girl", 3.55], ["maktab_boy", 1.35], ["maktab_girl", -0.9], ["student_boy", -3.1]]:       # (each stands under its sign)
		preload("res://scripts/learning/stage/stage_life.gd").add(place.life, [one[0], Vector3(one[1], 0.0, 3.4), "stay", {"face": 0, "size": 1.35, "clips": ["look", "idle"]}, false])
	super._build_board()
	_tray.visible = false
	for i in 4:
		var desk := new_tile("", Vector2(X[i], 330), 172.0)
		var sign_ := add_picture(load("res://assets/premium/ui/rewards/R_%s.png" % SIGNS[i]), Rect2(28, 28, 116, 116), desk)
		sign_.name = "Sign"
		desk.pressed.connect(_go_to.bind(i))
		_desks.append(desk)


func _start_round(question: Dictionary) -> void:
	if _left == 0:                           # nobody is being helped: whom next?
		_at = -1
		_busy = false
		clear(_answers)
		if is_instance_valid(_face):
			_face.queue_free()
		_tray.visible = false
		_retask("কাকে আগে সাহায্য করবে?")
		return
	super(question)


func _ask_again() -> void:
	if _at < 0:
		ask("sh_desks" if _helped.is_empty() else "sh_desks_next", "", 3.4)
	elif _left == 2 and not _round_missed and _clock - _round_started < 1.0:
		_doel.call("say", LINES[_at], "", 3.4)
		if kind_now() == "room":
			_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(str(_current["correct"])).get_slice("_", 0)], "", 2.4)
			name_it(str(_current["correct"]))
	else:
		super()


func _go_to(i: int) -> void:
	if _busy or _round_locked or _at >= 0 or _helped.has(i):
		return
	_at = i
	_left = 2
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_plan[_round - 1] = _sets[i][0]
	_plan[_round] = _sets[i][1]
	_current = {"correct": _plan[_round - 1][1], "choices": []}
	_tray.visible = true
	_round_started = _clock
	super._start_round(_current)
	_ask_again()


func _grow(_i: int, from: Vector2) -> void:
	joy(from)
	send(str(_current["correct"]), from, _desks[_at].middle(), 0.5, func(tile: Tile) -> void: tile.queue_free())
	_left -= 1
	if _left == 0:
		_helped.append(_at)
		var desk := _desks[_at]
		var on := create_tween()
		on.tween_interval(0.7)
		on.tween_callback(func() -> void:
			desk.picture.modulate = Color(0.74, 1.0, 0.78)
			(desk.get_node("Sign") as TextureRect).texture = load("res://assets/premium/ui/rewards/R_star.png")
			desk.hop()
			place.act(["student_girl", "maktab_boy", "maktab_girl", "student_boy"][_helped[-1]], "wave")
			AudioManager.play_coin_sound())


func _all_done() -> float:
	_doel.call("say_next", "sh_desks_done", "", 3.0)
	return 2.4


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for i in _desks.size():
		_desks[i].glow = 0.9 if i == _at and _left > 0 else (0.45 + 0.35 * sin(_t * 3.0 + i) if _at < 0 and not _helped.has(i) else 0.0)
		_desks[i].queue_redraw()


func _choice_control(item: String) -> Control:
	if _at < 0:
		for i in 4:
			if not _helped.has(i) and _desks.size() == 4:
				return _desks[i]
	return super(item)
