extends "res://scripts/learning/town/shape_game.gd"
## নুকতার কারখানা (2.2, 2.3) - a bare body is carved in a board of wood, and a bowl of wooden dots stands under it. Doel says the name; the
## child counts the dots out itself, above the body or below it, and says "done". What it has made says its own name when it is
## another letter: so nobody is told "wrong", the child hears whom it has made. A dot that lies there goes back when it is touched.

const Dots = preload("res://scripts/learning/town/shape_dots.gd")
const WOOD := preload("res://assets/premium/ui/play/T_WoodBed.webp")
const BOARD_AT := Rect2(430, 236, 740, 480)
const HEART := Vector2(800, 476)
const MOST := 3
const INK_WOOD := Color("4A2511")

var _body: Label
var _zones: Array[Tile] = []           # above, below
var _count_in: Array[int] = [0, 0]
var _pegs: Array[Tile] = []            # the wooden dots in the bowl, to be carried
var _done: Button
var _dots: Control
var _plan: Array[String] = []


func _ready() -> void:
	game_title = "নুকতার কারখানা"
	super._ready()
	for letter in letters:
		for form in (["isolated"] + Array(ListenManager.real_forms(letter))):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	# (No two neighbours with the same dots; six are enough.)
	var way: Array[String] = []
	while not _plan.is_empty() and way.size() < 6:
		var next := 0
		for i in _plan.size():
			if way.is_empty() or ListenManager.base_id(_plan[i]) != ListenManager.base_id(way[-1]):
				next = i
				break
		way.append(_plan.pop_at(next))
	_plan = way
	rounds_total = _plan.size()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	add_picture(WOOD, BOARD_AT)
	for i in 2:
		var zone := Tile.new().setup(CHIP, Vector2(520, 116))
		zone.picture.visible = false
		zone.put(Vector2(HEART.x, 330 if i == 0 else 622))
		zone.draw.connect(func() -> void:
			var box := Rect2(Vector2(4, 4), zone.size - Vector2(8, 8))
			zone.draw_style_box(_frame(), box))
		zone.pressed.connect(_add.bind(i))
		board.add_child(zone)
		_zones.append(zone)
	_dots = Control.new()
	_dots.size = BASE_SIZE
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	board.add_child(_dots)
	for i in MOST:
		var peg := Tile.new().setup(CHIP, Vector2(104, 104))
		peg.put(Vector2(566.0 + 118.0 * i, 808))
		peg.carries = true
		var gem := Control.new()
		gem.size = peg.size
		gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gem.draw.connect(func() -> void: _gem(gem, peg.size * 0.5, 24.0))
		peg.add_child(gem)
		peg.pressed.connect(func() -> void: peg.hop())
		peg.dropped.connect(func(at: Vector2) -> void:
			peg.go_home()
			if BOARD_AT.has_point(at):
				_add(0 if at.y < HEART.y else 1))
		board.add_child(peg)
		_pegs.append(peg)
	_done = Kit.PillButton.new().setup("হয়েছে", "green", Vector2(250, 104), 46, "s_check", true)
	_done.name = "Done"
	_done.position = Vector2(900, 756)
	_done.pressed.connect(_check)
	board.add_child(_done)


func _frame() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.97, 0.86, 0.42)
	style.border_color = Color("B9782F")
	style.set_border_width_all(4)
	style.set_corner_radius_all(30)
	return style


func _gem(ci: Control, at: Vector2, r: float, color: Color = INK_WOOD) -> void:
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), color)


func _draw_dots() -> void:
	for i in 2:
		var many := _count_in[i]
		var side := 1.0 if i == 0 else -1.0
		var mid := Vector2(HEART.x, _zones[i].middle().y)
		var at: Array = {0: [], 1: [Vector2.ZERO], 2: [Vector2(-1.2, 0), Vector2(1.2, 0)], 3: [Vector2(-1.2, 0.55 * side), Vector2(1.2, 0.55 * side), Vector2(0, -0.75 * side)]}[many]
		for n in at.size():
			var c: Vector2 = mid + (at[n] as Vector2) * 27.0
			if n == at.size() - 1 and _star < 1.0:      # (in the tower a dot comes as a little star, then it is a dot like any other)
				var points := PackedVector2Array()
				for k in 10:
					points.append(c + Vector2(0, -90.0 * (1.0 - _star)) + Vector2.from_angle(-PI * 0.5 + PI * k / 5.0 + 3.0 * (1.0 - _star)) * (34.0 if k % 2 == 0 else 16.0))
				_dots.draw_colored_polygon(points, Color("F2B63C"))
			else:
				_gem(_dots, c, 25.0)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_count_in = [0, 0]
	_dots.queue_redraw()
	_dots.visible = true
	_retask("গুনে নুকতা বসাও")
	for zone in _zones:
		zone.visible = true
	_carve(Dots.bare_of(str(question["correct"])) if ListenManager.form_of(str(question["correct"])) != "isolated" else Dots.DOTS[ListenManager.base_id(str(question["correct"]))][0], INK_WOOD)


func _carve(text: String, color: Color, tall: float = 160.0) -> void:
	if is_instance_valid(_body):
		_body.queue_free()
	_body = make_letter(text, HEART, Vector2(400, tall), color)
	# (A bare body is flat: it may be larger than a letter with all its marks.)
	var font := _body.get_theme_font("font")
	var ink := LessonCard.ink_of(font, text, 100)
	var big := floorf(minf(minf(400.0 / ink.size.x, tall / ink.size.y), 3.9) * 100.0 / 6.0) * 6.0
	_body.add_theme_font_size_override("font_size", int(big))
	_body.position = HEART - ink.get_center() * big / 100.0
	_body.add_theme_constant_override("shadow_offset_x", 2)
	_body.add_theme_constant_override("shadow_offset_y", 4)
	_body.add_theme_color_override("font_shadow_color", Color(1.0, 0.93, 0.76, 0.85))
	board.add_child(_body)


func _ask_again() -> void:
	ask("sh_count", str(_current.get("correct", "")), 2.8)


var _star := 1.0


func _add(i: int) -> void:
	if _busy or _round_locked:
		return
	_count_in[i] = (_count_in[i] + 1) % (MOST + 1)      # (after three it is empty again)
	AudioManager.play_impact()
	_dots.move_to_front()
	_dots.queue_redraw()
	if preload("res://scripts/learning/town/town_plan.gd").area_now() == "stars" and _count_in[i] > 0:
		_star = 0.0
		create_tween().tween_method(func(f: float) -> void:
			_star = f
			_dots.queue_redraw(), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## [dots, side] as they lie now; {} when they lie on both sides.
func _made() -> Array:
	if _count_in[0] > 0 and _count_in[1] > 0:
		return [-1, 0]
	return [_count_in[0], 1 if _count_in[0] > 0 else 0] if _count_in[1] == 0 else [_count_in[1], -1]


func _check() -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var letter := ListenManager.base_id(item)
	var made := _made()
	var want: Array = Dots.DOTS[letter]
	if made[0] == want[1] and made[1] == want[2]:
		mark(item, true)
		_round_locked = true
		_doel.call("hide_help")
		_dots.visible = false
		for zone in _zones:
			zone.visible = false
		_carve(letter_text(item), Color("14532D"), 280.0)
		name_it(item)
		joy(HEART)
		var on := create_tween()
		on.tween_interval(2.0)
		on.tween_callback(_round_done)
		return
	# Whom has the child made? It says its name; then the dots roll back.
	var other := ""
	for id: String in Dots.DOTS:
		var one: Array = Dots.DOTS[id]
		if one[0] == want[0] and one[1] == made[0] and one[2] == made[1]:
			other = id
	mark(item, false, ListenManager.form_item(other, ListenManager.form_of(item)) if not other.is_empty() else "")
	_busy = true
	var back := create_tween()
	if not other.is_empty():
		name_it(other)
		back.tween_interval(1.3)
	else:
		back.tween_interval(0.3)
	back.tween_callback(func() -> void:
		_count_in = [0, 0]
		_dots.queue_redraw()
		_busy = false
		_doel.call("say", dots_line(), "", 2.4)
		name_it(item)
		if _round_misses >= help_after():
			_give_hint())


## The next thing to touch: a zone that wants a dot, one that has too many, or "done".
func _next() -> Control:
	var want: Array = Dots.DOTS[ListenManager.base_id(str(_current.get("correct", "02_ba")))]
	for i in 2:
		var there: int = want[1] if (want[2] == 1 and i == 0) or (want[2] == -1 and i == 1) else 0
		if _count_in[i] != there:
			return _zones[i]
	return _done


func _choice_control(_item: String) -> Control:
	return _next() if _done else null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to := _next()
	return ["tap", to.position + to.size * 0.5, Vector2.ZERO]
