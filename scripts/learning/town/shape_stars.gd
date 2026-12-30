extends "res://scripts/learning/town/shape_game.gd"
## তারায় আঁকা হরফ - stars stand in the night sky along the way of the pen. The child touches them one after the other, or draws through them,
## from the right to the left, and a golden line joins them; at the last star the letter itself lights up and says its name.
## (Only letters are seen in these stars: no signs, no fortunes.)

const Ways = preload("res://scripts/learning/town/shape_ways.gd")
const Dots = preload("res://scripts/learning/town/shape_dots.gd")
const SKY := Rect2(400, 300, 800, 440)

## Told by the level: when the letter shines, the child also says where this face sits.
var ask_room := false
var _plan: Array[String] = []
var _rooms: Array[Tile] = []
var _stars: Array = []                 # [place, begins a new line]
var _got := 0
var _pic: Control
var _letter: Label
var _k := 1.0                          # how large the font is here (1: size 100), and where its text begins
var _from := Vector2.ZERO
var _t := 0.0


func _ready() -> void:
	game_title = "তারায় আঁকা হরফ"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			if not Ways.of(ListenManager.form_item(letter, form)).is_empty():
				_plan.append(ListenManager.form_item(letter, form))
	_plan = _plan.slice(0, 6)
	rounds_total = mini(4, _plan.size())
	_plan.shuffle()


func _build_board() -> void:
	var night := ColorRect.new()
	night.color = Color(0.03, 0.06, 0.20, 0.62)
	night.position = Vector2(-600, -400)
	night.size = Vector2(2800, 1800)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(night)
	if area == "stars":                    # the eye goes up over the wall: a clear sky behind the stars
		stage.call("look", Vector3(0.0, 4.2, 13.6), Vector3(0.0, 9.0, -8.0), 44.0)
		night.color = Color(0.03, 0.06, 0.20, 0.30)
	_pic = Control.new()
	_pic.size = BASE_SIZE
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.draw.connect(_paint)
	board.add_child(_pic)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_got = 0
	_stars.clear()
	clear(_rooms)
	if is_instance_valid(_letter):
		_letter.queue_free()
	_letter = null
	_retask("ডান থেকে তারা জুড়ে দাও")
	var item := str(question["correct"])
	var base := ListenManager.base_id(item)
	var text := letter_text(item)
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	# The body as the font draws it, without its dots, as large as the sky allows.
	var bare: String = text if not Dots.DOTS.has(base) else str(Dots.bare_of(item))
	var ink := LessonCard.ink_of(font, bare, 100)
	var k := minf(SKY.size.x / ink.size.x, SKY.size.y / ink.size.y)
	var box := Rect2(SKY.get_center() - ink.size * k * 0.5, ink.size * k)
	_k = k
	_from = box.position - ink.position * k
	var fresh := true
	for p: Array in Ways.of(item):
		if p.is_empty():
			fresh = true
			continue
		_stars.append([box.position + Vector2(p[0], p[1]) * box.size, fresh])
		fresh = false
	# Not more stars than small fingers have patience for: those that stand very near to the last one are left out.
	var few: Array = []
	for one: Array in _stars:
		if few.is_empty() or one[1] or (one[0] as Vector2).distance_to(few[-1][0]) > 62.0:
			few.append(one)
	_stars = few


func _ask_again() -> void:
	ask("sh_stars", str(_current.get("correct", "")), 3.0)


func _paint() -> void:
	for i in range(1, _got):
		if not _stars[i][1]:
			_pic.draw_line(_stars[i - 1][0], _stars[i][0], Color(1.0, 0.80, 0.30, 0.30), 26.0, true)
			_pic.draw_line(_stars[i - 1][0], _stars[i][0], Color(1.0, 0.92, 0.60), 10.0, true)
	for i in _stars.size():
		var at: Vector2 = _stars[i][0]
		var next := i == _got and not _round_locked
		var r := 20.0 if i < _got else (24.0 + 6.0 * sin(_t * 5.0) if next else 15.0)
		var c := Color("FFD75A") if i < _got else (Color("FFF3B8") if next else Color(0.80, 0.87, 1.0, 0.85))
		if next:
			_pic.draw_circle(at, 48.0 + 8.0 * sin(_t * 5.0), Color(1.0, 0.90, 0.50, 0.22))
		var points := PackedVector2Array()
		for k in 10:
			points.append(at + Vector2.from_angle(-PI * 0.5 + PI * k / 5.0) * (r if k % 2 == 0 else r * 0.48))
		_pic.draw_colored_polygon(points, c)
	if _got == 0 and not _stars.is_empty() and _clock - _round_started > 2.0:
		HandArt.draw(_pic, (_stars[0][0] as Vector2) + Vector2(12, 26 + 12.0 * absf(sin(_t * 3.0))), 1.0, 1.0, 0.0)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _pic:
		_pic.queue_redraw()


func _input(event: InputEvent) -> void:
	if _busy or _round_locked or _stars.is_empty() or _got >= _stars.size():
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed or event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var at := board.get_global_transform().affine_inverse() * (event as InputEventMouse).position
		if at.distance_to(_stars[_got][0]) < 62.0:
			_light()


func _light() -> void:
	_got += 1
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if _got < _stars.size():
		return
	var item := str(_current["correct"])
	_round_locked = true
	mark(item, true)
	_doel.call("hide_help")
	_letter = make_letter(letter_text(item), SKY.get_center(), SKY.size * Vector2(0.86, 0.86), Color("FFE27A"))
	_letter.add_theme_font_size_override("font_size", int(100.0 * _k))   # (exactly over its stars)
	_letter.position = _from
	_letter.modulate.a = 0.0
	board.add_child(_letter)
	create_tween().tween_property(_letter, "modulate:a", 1.0, 0.5)
	name_it(item)
	joy(SKY.get_center())
	var on := create_tween()
	on.tween_interval(2.4)
	on.tween_callback(_ask_rooms if ask_room else _round_done)


func _ask_rooms() -> void:
	_round_locked = false
	_retask("এটা কোন ঘরে বসে?")
	_doel.call("say", "sh_ask_where", "", 2.6)
	for i in 3:
		var form := FORMS[i + 1]
		var room := new_room(form, Vector2(1040.0 - 240.0 * i, 726.0), Vector2(136, 160), false)
		var word := Kit.label(ROOM_NAMES[form], 28, Kit.GREEN)
		word.position = Vector2(4, 74)
		word.size = Vector2(128, 44)
		room.add_child(word)
		room.pressed.connect(_on_room.bind(room))
		room.hop()
		_rooms.append(room)


func _on_room(room: Tile) -> void:
	if _round_locked:
		return
	var item := str(_current["correct"])
	if str(room.get_meta("form")) != ListenManager.form_of(item):
		mark(item, false, ListenManager.form_item(ListenManager.base_id(item), str(room.get_meta("form"))), "place", Skills.PLACE)
		room.shake()
		_doel.call("say", "sh_look_arm", "", 2.6)
		return
	_round_locked = true
	mark(item, true, "", "place", Skills.PLACE)
	room.glow = 1.0
	room.queue_redraw()
	joy(room.middle())
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_callback(_round_done)


func right_move() -> Array:
	if not _rooms.is_empty() and not _busy and not _round_locked:
		for room in _rooms:
			if str(room.get_meta("form")) == ListenManager.form_of(str(_current["correct"])):
				return ["tap", room.middle(), Vector2.ZERO]
	return ["tap", _stars[_got][0], Vector2.ZERO] if not _busy and not _round_locked and _got < _stars.size() else ["", Vector2.ZERO, Vector2.ZERO]


func _teaches_itself() -> bool:
	return true   # (its own hand goes to the first star)
