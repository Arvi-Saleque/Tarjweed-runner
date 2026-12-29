extends "res://scripts/learning/town/shape_game.gd"
## ছোট্ট লাইব্রেরিয়ান (2.5) - today the child minds the stall. People of the town come one by one and ask for a book: a letter and its room.
## Three books lie on the table; the right one is handed over, and who has got it goes on his way glad. So both are asked at once.

const Table = preload("res://scripts/learning/town/shape_table.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const COUNTER := preload("res://assets/premium/ui/play/T_TownCounter.webp")
const WHO := ["visitor_man", "student_girl", "mother", "student_boy", "visitor_woman", "farmer"]
const FROM := Vector3(9.0, 0.0, 0.2)
const STAND := Vector3(0.0, 0.0, 0.9)

var _books: Array[Tile] = []
var _buyer: Dictionary = {}
var _asked: Array[String] = []
var _carried: Array = []               # [book, who]


func _ready() -> void:
	game_title = "ছোট্ট লাইব্রেরিয়ান"
	super._ready()
	for letter in letters:
		var form: String = ["initial", "medial", "final"][_asked.size() % 3]
		_asked.append(ListenManager.form_item(letter, form if ListenManager.real_forms(letter).has(form) else "final"))
	_asked.shuffle()
	_asked = _asked.slice(0, 6)
	rounds_total = _asked.size()


func _build_board() -> void:
	stage.call("look", Vector3(0.0, 3.5, 10.6), Vector3(0.0, 1.45, 0.0), 40.0)
	place.hero.position = Vector3(-3.7, 0.0, 3.4)
	place.doel.position = Vector3(3.9, 0.0, 3.8)
	add_picture(COUNTER, Rect2(-240, 628, 2080, 416))      # the counter of the shop, near to the child


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = true
	clear(_books)
	_retask("যেটা চায়, সেই বইটা দাও")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	var items: Array[String] = [item]
	items.append(ListenManager.form_item(letter, ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != form).pick_random()))
	for family: Array in Table.FAMILIES:
		if family.has(letter):
			var brothers := family.filter(func(l: String) -> bool: return l != letter and letters.has(l) and ListenManager.real_forms(l).has(form))
			if not brothers.is_empty():
				items.append(ListenManager.form_item(brothers.pick_random(), form))
	while items.size() < 3:
		var other: String = letters.pick_random()
		if other != letter:
			items.append(ListenManager.form_item(other, form if ListenManager.real_forms(other).has(form) else "final"))
	items.shuffle()
	for i in 3:
		var book := Tile.new().setup(Table.COVERS[(i + _round) % 4], Vector2(170, 217))
		book.put(Vector2(800.0 + (1 - i) * 262.0, 776))
		book.item = items[i]
		book.letter = make_letter(letter_text(items[i]), book.size * Vector2(0.455, 0.555), book.size * Vector2(0.56, 0.42), Kit.INK)
		book.add_child(book.letter)
		book.pressed.connect(_give.bind(book))
		board.add_child(book)
		_books.append(book)
	# Somebody comes up to the table.
	_buyer = StageLife.add(place.life, [WHO[(_round - 1) % WHO.size()], FROM, "stay", {"face": 0, "size": 1.6 if not WHO[(_round - 1) % WHO.size()].begins_with("student") else 2.0, "clips": ["look", "talk", "idle"]}, true])
	_walk(_buyer, FROM, STAND, 2.0, func() -> void:
		_busy = false
		_round_started = _clock
		place.life.call("play", _buyer, "talk")
		_ask_again())


func _walk(who: Dictionary, from: Vector3, to: Vector3, seconds: float, then: Callable) -> void:
	who["wait"] = 99.0
	place.life.call("play", who, "walk")
	who["yaw"] = atan2(to.x - from.x, to.z - from.z)
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		who["pos"] = from.lerp(to, f)
		who["home"] = who["pos"], 0.0, 1.0, seconds)
	go.tween_callback(func() -> void:
		who["yaw"] = 0.0
		who["wait"] = 3.0
		if then.is_valid():
			then.call())


func _ask_again() -> void:
	if _busy:
		return
	var item := str(_current.get("correct", ""))
	ask({"initial": "sh_buy_start", "medial": "sh_buy_middle", "final": "sh_buy_end"}.get(ListenManager.form_of(item), "sh_buy_end"), item, 3.0)


func _give(book: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if book.item != item:
		mark(item, false, book.item)
		book.shake()
		if ListenManager.base_id(book.item) != ListenManager.base_id(item):
			name_it(book.item)
			_doel.call("say", dots_line(), "", 2.4)
		else:
			_doel.call("say", "sh_look_arm", "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	var who := _buyer
	var to: Vector2 = stage.call("project", STAND + Vector3(0.0, 0.95, 0.35))
	var go := create_tween()
	go.tween_property(book, "position", to - book.size * 0.5, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(book, "scale", Vector2.ONE * 0.45, 0.6)
	go.tween_callback(func() -> void:
		_carried = [book, who]
		place.life.call("play", who, "wave")
		joy(to))
	go.tween_interval(1.3)
	go.tween_callback(func() -> void:
		_walk(who, STAND, Vector3(-9.5, 0.0, 0.0), 2.2, func() -> void:
			who["pos"] = Vector3(0, -50, 0)
			if is_instance_valid(book):
				book.queue_free())
		_books.erase(book)
		_round_done())


## The book goes with whoever has got it.
func _process(delta: float) -> void:
	super(delta)
	if not _carried.is_empty() and is_instance_valid(_carried[0]):
		var book: Tile = _carried[0]
		book.scale = Vector2.ONE * 0.34
		book.position = (stage.call("project", (_carried[1]["pos"] as Vector3) + Vector3(0.0, 1.05, 0.35)) as Vector2) - book.size * 0.5


func _choice_control(item: String) -> Control:
	for book in _books:
		if book.item == item:
			return book
	return null


func right_move() -> Array:
	var book := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", book.middle(), Vector2.ZERO] if book and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
