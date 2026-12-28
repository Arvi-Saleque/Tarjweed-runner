extends "res://scripts/learning/town/shape_build.gd"
## বাঁধাইয়ের যন্ত্র (2.6) - a pile of loose leaves lies in the binder's press. For every book two things are to be known, as the Qaida asks: whose is
## this face, and where does it sit? Then the child turns the wheel itself, the plate goes down, and a bound book comes out.

const PRESS := preload("res://assets/premium/ui/play/T_TownPress.webp")
const PLATE := preload("res://assets/premium/ui/play/T_TownPressPlate.webp")
const CRANK := preload("res://assets/premium/ui/play/T_TownCrank.webp")
const AT := Rect2(560, 196, 480, 510)

var _plate: TextureRect
var _wheel: Tile
var _leaves: Control
var _ready_books: Array[Tile] = []
var _wait_wheel := false
var _t := 0.0


func _ready() -> void:
	game_title = "বাঁধাইয়ের যন্ত্র"
	kinds = ["who"]
	rounds = 8
	show_at = Vector2(370, 420)
	show_size = 210.0
	first_line = "sh_press"
	super._ready()
	# Both questions about the same shape, one after the other.
	var items: Array = []
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			items.append(ListenManager.form_item(letter, form))
	items.shuffle()
	for i in 4:
		_plan[i * 2] = ["who", items[i]]
		_plan[i * 2 + 1] = ["where", items[i]]


func _build_thing() -> void:
	_plate = add_picture(PLATE, Rect2(642, 230, 316, 235))
	_leaves = Control.new()
	_leaves.size = BASE_SIZE
	_leaves.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leaves.draw.connect(_draw_leaves)
	board.add_child(_leaves)
	add_picture(PRESS, AT)
	_wheel = Tile.new().setup(CRANK, Vector2(214, 214))
	_wheel.put(Vector2(1120, 420))
	_wheel.pressed.connect(_turn)
	board.add_child(_wheel)


var _thick := 0.0     # how much of the pile lies there (0..1)
var _bound := 0.0


func _draw_leaves() -> void:
	var foot := 636.0
	for k in int(14 * _thick):
		var y := foot - k * 7.0
		_leaves.draw_rect(Rect2(690 + (k % 3) * 3.0, y - 6.0, 220, 6), Color("FFF6DC") if k % 2 else Color("E9D7A8"))
	if _bound > 0.0:
		_leaves.draw_rect(Rect2(680, foot - 104.0 * _thick - 8.0, 240, 12), Color(0.12, 0.46, 0.48, _bound))
		_leaves.draw_rect(Rect2(680, foot - 4.0, 240, 12), Color(0.12, 0.46, 0.48, _bound))


func _start_round(question: Dictionary) -> void:
	super(question)
	_wait_wheel = false
	if _round % 2 == 1:
		_thick = 0.5
		_bound = 0.0
	_leaves.queue_redraw()


func _grow(i: int, _from: Vector2) -> void:
	if i % 2 == 0:                     # (the first answer: the pile is whole)
		create_tween().tween_method(func(f: float) -> void:
			_thick = f
			_leaves.queue_redraw(), 0.5, 1.0, 0.5)
		joy(Vector2(800, 520))
		return
	hold = true
	_wait_wheel = true
	_retask("হাতলটা ঘোরাও")
	_doel.call("say", "sh_press_turn", "", 2.6)


func _turn() -> void:
	if not _wait_wheel:
		_wheel.hop()
		return
	_wait_wheel = false
	AudioManager.play_impact()
	var item := str(_current["correct"])
	var go := create_tween()
	go.tween_property(_wheel, "rotation", _wheel.rotation + TAU * 1.5, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(_plate, "position:y", 300.0, 1.2).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_method(func(f: float) -> void:
		_thick = f
		_leaves.queue_redraw(), 1.0, 0.72, 1.3)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		_bound = 1.0
		_leaves.queue_redraw())
	go.tween_property(_plate, "position:y", 230.0, 0.6).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void:
		_thick = 0.0
		_bound = 0.0
		_leaves.queue_redraw()
		var made := Tile.new().setup(Table.COVERS[_ready_books.size() % 4], Vector2(150, 191))
		made.put(Vector2(800, 560))
		made.still = true
		made.letter = make_letter(letter_text(item), made.size * Vector2(0.455, 0.555), made.size * Vector2(0.56, 0.42), Color("14532D"))
		made.add_child(made.letter)
		board.add_child(made)
		var out := create_tween()
		out.tween_interval(0.6)
		out.tween_property(made, "position", Vector2(1290, 300 + 84 * _ready_books.size()) - made.size * 0.5, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		_ready_books.append(made)
		made.hop()
		name_it(item)
		joy(Vector2(800, 520)))
	go.tween_interval(1.9)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _wheel:
		_wheel.glow = 0.6 + 0.4 * sin(_t * 4.0) if _wait_wheel else 0.0
		_wheel.queue_redraw()


func right_move() -> Array:
	if _wait_wheel:
		return ["tap", _wheel.middle(), Vector2.ZERO]
	return super()
