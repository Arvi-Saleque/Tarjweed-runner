extends "res://scripts/learning/town/shape_build.gd"
## বইয়ের লিফট (2.17) - a book stands in the cage of the lift, a face on its cover. It belongs to one of three floors: the lowest for the start, the middle one for the middle, the
## top for the end (each button shows the hands of its place). The right button: the gear turns, the cage goes up and the book slides onto its shelf.

const FLOORS := preload("res://assets/premium/ui/play/T_TownFloors.webp")
const CAGE := preload("res://assets/premium/ui/play/T_TownCage.webp")
const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const COVERS := [preload("res://assets/premium/ui/play/T_TownCoverA.webp"), preload("res://assets/premium/ui/play/T_TownCoverB.webp"), preload("res://assets/premium/ui/play/T_TownCoverC.webp"), preload("res://assets/premium/ui/play/T_TownCoverD.webp")]
const HOUSE := Rect2(322, 218, 560, 670)
const SHAFT := 980.0
const LEVELS := {"initial": 780.0, "medial": 565.0, "final": 350.0}      # the middle of the cage at each floor

var _cage: Control
var _book: Tile
var _cog: TextureRect
var _wheels: Array[TextureRect] = []
var _on_floor := {"initial": 0, "medial": 0, "final": 0}
var _y := 0.0                          # where the cage is


func _ready() -> void:
	game_title = "বইয়ের লিফট"
	kinds = ["where"]
	first_line = "sh_lift"
	show_at = Vector2(-900, 0)
	letters.erase("29_hamza")            # (which seat hamza takes at which place is no question of this book)
	fixed_places = true
	super._ready()
	_plan = _plan.filter(func(one: Array) -> bool: return one[0] == "where")
	rounds_total = mini(rounds, _plan.size())


func _build_board() -> void:              # (no tray: the answers are the buttons of the three floors)
	add_picture(FLOORS, HOUSE)
	var shaft := Control.new()
	shaft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shaft.draw.connect(func() -> void:
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("4A3328")
		wood.border_color = Color("D89B2B")
		wood.set_border_width_all(6)
		wood.set_corner_radius_all(12)
		shaft.draw_style_box(wood, Rect2(SHAFT - 108, 220, 216, 668))
		for x: float in [-60.0, 60.0]:
			shaft.draw_line(Vector2(SHAFT + x, 226), Vector2(SHAFT + x, 882), Color("8A5A14"), 7.0)
		for x: float in [-9.0, 9.0]:
			shaft.draw_line(Vector2(SHAFT + x, 246), Vector2(SHAFT + x, _y - 104.0), Color("5A3A1C"), 7.0, true)
			shaft.draw_line(Vector2(SHAFT + x, 246), Vector2(SHAFT + x, _y - 104.0), Color("D8B074"), 4.0, true)
		# The weight goes down on its own rope when the cage goes up.
		var low := 1130.0 - _y
		shaft.draw_line(Vector2(SHAFT + 88, 246), Vector2(SHAFT + 88, low - 34.0), Color("D8B074"), 4.0, true)
		shaft.draw_style_box(KidUI.make_style(Color("8E99A6"), Color("4B5058"), 4, 8, 0), Rect2(SHAFT + 72, low - 36.0, 32, 72)))
	shaft.name = "Shaft"
	board.add_child(shaft)
	_cage = Control.new()
	_cage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_cage)
	add_picture(CAGE, Rect2(-96, -112, 192, 226), _cage)
	for x: float in [-9.0, 88.0]:          # the two wheels the ropes run over
		var wheel := add_picture(COG, Rect2(SHAFT + x - 34.0, 212, 68, 68))
		wheel.pivot_offset = Vector2(34, 34)
		_wheels.append(wheel)
	_cog = add_picture(COG, Rect2(SHAFT + 66, 806, 92, 92))
	_cog.pivot_offset = Vector2(46, 46)
	_y = LEVELS["initial"]
	_place_cage(_y)


func _place_cage(y: float) -> void:
	_cog.rotation += (y - _y) * 0.03
	for wheel in _wheels:
		wheel.rotation -= (y - _y) * 0.029
	_y = y
	_cage.position = Vector2(SHAFT, y)
	board.get_node("Shaft").queue_redraw()


func _start_round(question: Dictionary) -> void:
	super(question)
	_face.visible = false
	var item := str(question["correct"])
	_book = _covered(item, Vector2(122, 158))
	_book.position = Vector2(-61, -66)
	_cage.add_child(_book)
	_book.modulate.a = 0.0                 # (it slides in from the side)
	var into := create_tween().set_parallel()
	into.tween_property(_book, "position:x", -61.0, 0.45).from(-230.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	into.tween_property(_book, "modulate:a", 1.0, 0.2)
	for i in 3:
		var room := _answers[i]
		room.position = Vector2(1150.0 - 68.0, float(LEVELS[FORMS[i + 1]]) - 84.0)
		room.home = room.position


func _covered(item: String, box: Vector2) -> Tile:
	var book := Tile.new().setup(COVERS[_round % 4], box)
	book.still = true
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.item = item
	book.letter = make_letter(letter_text(item), box * Vector2(0.455, 0.555), box * Vector2(0.62, 0.52), Kit.INK)
	book.add_child(book.letter)
	return book


func _keeps_tile() -> bool:
	return true


func _grow(i: int, _from: Vector2) -> void:
	hold = true
	var item := str(_current["correct"])
	var form := ListenManager.form_of(item).get_slice("_", 0)
	var y: float = LEVELS[form]
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	go.tween_method(_place_cage, _y, y, 0.35 + absf(_y - y) / 330.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.tween_callback(func() -> void:
		_book.visible = false
		var out := _covered(item, Vector2(122, 158))
		out.put(Vector2(SHAFT, y + 12.0))
		board.add_child(out)
		var n: int = _on_floor[form]
		_on_floor[form] = n + 1
		var to := Vector2(720.0 + 50.0 * (n % 3), y + 44.0)       # (the free place of the lower board)
		var slide := create_tween()
		slide.tween_property(out, "position", to - out.size * 0.5, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		slide.parallel().tween_property(out, "scale", Vector2.ONE * 0.42, 0.6)
		slide.tween_callback(func() -> void:
			AudioManager.play_impact()
			joy(to)))
	go.tween_interval(1.5)
	if i == rounds_total - 1:
		go.tween_callback(func() -> void: _doel.call("say", "sh_lift_done", "", 2.8))
		go.tween_interval(2.6)
	go.tween_callback(func() -> void:
		_book.queue_free()
		_round_done())
