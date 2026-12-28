extends "res://scripts/learning/town/shape_build.gd"
## হামযা কোথায় বসেছে? (2.16; Qaida page 12) - three round frames, one of the faces carries a hamza, the others are its seats without it, or a letter with dots there. The child
## finds the hamza; then it is shown large, and the hamza itself glows. (Which seat it takes in a word is no matter of this book.)

const LessonCard2 = preload("res://scripts/learning/premium/lesson_card.gd")
const FRAME := preload("res://assets/premium/ui/play/T_TownMirror.webp")
const PLATE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const FOOT := preload("res://assets/premium/ui/play/T_TownOrbbase.webp")
const LIKE := {"29_hamza@initial_alif": ["01_alif", "23_lam@initial"], "29_hamza@initial": ["28_ya@initial", "25_nun@initial"], "29_hamza@medial": ["28_ya@medial", "25_nun@medial"],
	"29_hamza@final_alif": ["01_alif@final", "23_lam@final"], "29_hamza@final_waw": ["26_waw@final", "10_ra@final"], "29_hamza@final": ["28_ya@final", "24_mim@final"]}

var _feet: Array[TextureRect] = []
var _big: Tile


func _ready() -> void:
	game_title = "হামযা কোথায়?"
	rounds = 6
	kinds = ["room"]
	done_wait = 2.5
	super._ready()
	_plan.clear()
	var items := LIKE.keys()
	items.shuffle()
	for item: String in items:
		_plan.append(["room", item])


func _build_board() -> void:
	for i in 3:
		var foot := add_picture(FOOT, Rect2(1190.0 - 360.0 * i - 122.0, 634, 244, 116))
		_feet.append(foot)


func _start_round(question: Dictionary) -> void:
	clear(_answers)
	if is_instance_valid(_big):
		_big.queue_free()
	_busy = false
	_retask("হামযা কোনটায়?")
	var item := str(question["correct"])
	var items: Array = [item] + (LIKE[item] as Array)
	items.shuffle()
	for i in 3:
		var tile := _framed(items[i], 280.0)
		tile.put(Vector2(1190.0 - 360.0 * i, 520.0))
		tile.pressed.connect(_answer_tile.bind(tile))
		board.add_child(tile)
		tile.hop()
		_answers.append(tile)


func _framed(item: String, wide: float) -> Tile:
	var tile := Tile.new().setup(FRAME, Vector2(wide, wide))
	tile.item = item
	add_picture(PLATE, Rect2(tile.size * 0.09, tile.size * 0.82), tile)
	tile.letter = make_letter(letter_text(item), tile.size * 0.5, tile.size * 0.46, Kit.INK)
	tile.add_child(tile.letter)
	return tile


## Where the hamza of a face lies, when the face is written round `at` in `room`: [middle, how wide]. It always sits on top.
static func hamza_in(text: String, at: Vector2, room: Vector2) -> Array:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard2.ink_of(font, text, 100)
	var little := LessonCard2.ink_of(font, "ء", 100).size * 0.62
	var k := minf(room.x / ink.size.x, room.y / ink.size.y)
	if text == "ء":
		return [at, ink.size.x * k * 0.8]
	var aside: float = {"ـئ": -0.30, "ـؤ": -0.06}.get(text, 0.0)       # (over the bowl of ya it stands left of the middle)
	return [Vector2(at.x + ink.size.x * k * aside, at.y - ink.size.y * k * 0.5 + little.y * k * 0.5), maxf(26.0, little.x * k * 0.95)]


func _ask_again() -> void:
	ask("sh_seat" if _round == 1 and not _round_missed else "sh_seat_where", "", 3.0)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	var item := str(_current["correct"])
	_big = _framed(item, 400.0)
	_big.still = true
	_big.put(from)
	_big.scale = Vector2.ONE * 0.7
	var spot := hamza_in(letter_text(item), Vector2(200, 200), Vector2(184, 184))
	var halo := Control.new()
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halo.draw.connect(func() -> void:
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
		halo.draw_circle(spot[0], float(spot[1]) * (1.0 + 0.12 * beat), Color(1.0, 0.82, 0.25, 0.42), true, -1.0, true)
		halo.draw_arc(spot[0], float(spot[1]) * (1.05 + 0.12 * beat), 0.0, TAU, 48, Color(0.93, 0.60, 0.10, 0.95), 7.0, true))
	_big.add_child(halo)
	_big.move_child(halo, _big.letter.get_index())
	board.add_child(_big)
	var go := create_tween().set_parallel()
	go.tween_property(_big, "position", Vector2(830, 500) - _big.size * 0.5, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_property(_big, "scale", Vector2.ONE, 0.5)
	var shine := create_tween().set_loops(40)
	shine.bind_node(halo)
	shine.tween_callback(halo.queue_redraw).set_delay(0.04)
	joy(Vector2(830, 420))
	if i == 0:
		_doel.call("say", "sh_seat_there", "", 3.0)
	if i == rounds_total - 1:
		_doel.call("say", "sh_seat_done", "", 3.4)


func _all_done() -> float:
	return 1.6
