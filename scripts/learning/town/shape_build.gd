extends "res://scripts/learning/town/shape_game.gd"
## ShapeBuild - what the building games of stage 2 share: in every round one question, three answers on a tray, and for every right answer
## something grows by one part (a machine, a door, a fountain ...). A game of its own only says how its thing looks (_build_thing)
## and what happens (_grow). Questions take turns between the kinds the level names:
##   room   Doel says the room and the letter: which face is it?      (a brother in the same room and the letter in another room are beside it)
##   who    a face is shown: whose is it?                             (the brothers are beside it)
##   where  a face is shown: where does it sit?                       (three rooms)

const Table = preload("res://scripts/learning/town/shape_table.gd")
const TRAY := preload("res://assets/premium/ui/play/T_TownTray.webp")
const ASKS := {"room": "", "who": "sh_ask_who_is", "where": "sh_ask_where"}

## Told by the level: letters that stand beside one although they are no brothers of its body (ق beside ك, ا beside ل).
var beside: Dictionary = {}
## Told by the level.
var kinds: Array = ["room", "who", "where"]
var rounds: int = 8
var tray_at := Rect2(420, 688, 820, 200)
var show_at := Vector2(830, 330)       # where a face that is asked about is shown
var show_size: float = 190.0
var answer_art: Texture2D = TILE
var answer_size := Vector2(150, 150)
var letter_at := Vector2(0.5, 0.5)     # where the letter stands on an answer, and its room
var letter_room := Vector2(0.66, 0.56)
var gap: float = 236.0
var first_line: String = ""
var done_wait: float = 1.6

var _answers: Array[Tile] = []
var _face: Tile
var _tray: TextureRect
var _plan: Array = []                  # [kind, item]
var _built := 0
## Set by _grow when the child has something to do before it goes on (turn a wheel); the game itself then calls _round_done.
var hold := false
## The answers stand at three places of the thing itself (gates, pipes): never a fourth.
var fixed_places := false


func _ready() -> void:
	super._ready()
	var items: Array[String] = []
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			items.append(ListenManager.form_item(letter, form))
	if not kinds.has("who") and letters.size() > 1:      # (hamza sits on several seats at one place: it is only asked whose it is)
		items = items.filter(func(item: String) -> bool: return ListenManager.base_id(item) != "29_hamza")
	items.shuffle()
	items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	if not just.is_empty():                # (the little adventure of the day: these, in this order)
		_plan = just.duplicate(true)
		rounds = just.size()
	for i in rounds - _plan.size():
		var item := items[i % items.size()]
		var kind: String = kinds[i % kinds.size()]
		if kind != "who" and (not ListenManager.is_connector(item) or letters.size() > 1 and ListenManager.base_id(item) == "29_hamza"):
			kind = "who"
		_plan.append([kind, item])
	rounds_total = rounds


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_build_thing()
	_tray = add_picture(TRAY, tray_at)


## The thing that is built, with nothing done yet.
func _build_thing() -> void:
	pass


## Part i of the thing comes (0 the first). `from`: the middle of the answer that was right.
func _grow(_i: int, _from: Vector2) -> void:
	pass


## All is built: what is seen then, and how long it takes.
func _all_done() -> float:
	return 0.0


func kind_now() -> String:
	return str(_plan[_round - 1][0])


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1][1], "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_answers)
	if is_instance_valid(_face):
		_face.queue_free()
	_busy = false
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	var kind := kind_now()
	if kind != "room":
		_face = new_tile(item, show_at, show_size)
		_face.still = true
		_face.hop()
	var choices: Array[String] = []
	var want := 3 if graded() else Support.choices(_help, _round * 2 > rounds_total, 4 if not fixed_places and tray_at.size.x / 4.0 >= answer_size.x + 8.0 else 3)
	match kind:
		"where":
			_retask("এটা কোন ঘরে বসে?")
			for i in 3:
				var room := new_room(FORMS[i + 1], Vector2(tray_at.get_center().x + gap * (1 - i), tray_at.get_center().y - 84.0), Vector2(136, 160), false)
				var word := Kit.label(ROOM_NAMES[FORMS[i + 1]], 28, Kit.GREEN)
				word.position = Vector2(4, 74)
				word.size = Vector2(128, 44)
				room.add_child(word)
				room.item = FORMS[i + 1]
				room.pressed.connect(_answer_tile.bind(room))
				_answers.append(room)
			return
		"who":
			_retask("এটা কার চেহারা?")
			choices = [letter]
			for other in brothers(letter):
				if choices.size() < want:
					choices.append(other)
		_:
			_retask({"initial": "শুরুর চেহারাটা দাও", "medial": "মাঝের চেহারাটা দাও", "final": "শেষের চেহারাটা দাও"}.get(form.get_slice("_", 0), "ঠিক চেহারাটা দাও"))
			choices = [item]
			for other in brothers(letter):
				if choices.size() < (2 if want > 2 or _round % 2 else 1) and (form == "isolated" or ListenManager.real_forms(other).has(form)):
					choices.append(ListenManager.form_item(other, form))
			var elsewhere := ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != form)
			elsewhere.shuffle()
			for f: String in elsewhere:
				if choices.size() < want:
					choices.append(ListenManager.form_item(letter, f))
			for other in brothers(letter):       # (a friend of the six has no other faces: one more letter stands there)
				if choices.size() < want and (form == "isolated" or ListenManager.real_forms(other).has(form)) and not choices.has(ListenManager.form_item(other, form)):
					choices.append(ListenManager.form_item(other, form))
	_few = choices.size() < 3 and want < 3
	choices.shuffle()
	var apart := minf(gap, tray_at.size.x / choices.size())
	for i in choices.size():
		var tile := _thing_with(choices[i], i)
		tile.put(tray_at.get_center() + Vector2(apart * ((choices.size() - 1) * 0.5 - i), 0.0))
		tile.carries = true
		tile.pressed.connect(_answer_tile.bind(tile))
		tile.dropped.connect(func(at: Vector2) -> void:
			if not tray_at.grow(20.0).has_point(at):
				_answer_tile(tile)
			else:
				tile.go_home())
		board.add_child(tile)
		_answers.append(tile)


## The answers stand at fixed places (gates, pipes): the right one at a place that still needs it, so that all are filled in turn.
func stand_where_needed(xs: Array, y: float, filled: Array[int], cap: int) -> void:
	var needy := range(xs.size()).filter(func(i: int) -> bool: return filled[i] < cap)
	needy.sort_custom(func(a: int, b: int) -> bool: return filled[a] < filled[b])
	var at: int = needy[0] if filled[needy[0]] < filled[needy[-1]] else needy.pick_random()
	var right := 0
	for k in _answers.size():
		if _right(_answers[k]):
			right = k
	var free := range(xs.size())
	free.erase(at)
	if _answers.size() < xs.size():
		free.shuffle()
	for k in _answers.size():
		var tile := _answers[k]
		tile.carries = false
		tile.put(Vector2(xs[at if k == right else free.pop_front()], y))


static func nearest(xs: Array, x: float) -> int:
	return xs.find(xs.reduce(func(a: float, b: float) -> float: return a if absf(a - x) < absf(b - x) else b))


## One answer: a thing of the game with the letter on it.
func _thing_with(item: String, _i: int) -> Tile:
	var tile := Tile.new().setup(answer_art, answer_size)
	tile.item = item
	tile.letter = make_letter(letter_text(item), answer_size * letter_at, answer_size * letter_room, Kit.INK)
	tile.add_child(tile.letter)
	return tile


## Whether the child has met the faces of this letter: what a later level teaches does not stand among the answers before.
static func shapes_met(letter: String) -> bool:
	var now: int = preload("res://scripts/learning/premium/game_frame.gd").level
	var levels: Array = preload("res://scripts/learning/curriculum.gd").STAGE2
	for i in levels.size():
		if (levels[i]["new"] as Array).any(func(item: String) -> bool: return ListenManager.base_id(item) == letter):
			return now <= 0 or i + 1 <= now
	return true


## The letters that are easily taken for this one, those of the level first.
func brothers(letter: String) -> Array[String]:
	var out: Array[String] = []
	for one: String in beside.get(letter, []):
		out.append(one)
	if not out.is_empty():
		out.append_array(letters.filter(func(l: String) -> bool: return l != letter))
		return out
	for family: Array in Table.FAMILIES:
		if family.has(letter):
			for other: String in family:
				if other != letter and shapes_met(other):
					out.append(other)
	out.shuffle()
	out.sort_custom(func(a: String, b: String) -> bool: return int(letters.has(a)) > int(letters.has(b)))
	var more := letters.filter(func(l: String) -> bool: return l != letter and not out.has(l))
	more.shuffle()
	out.append_array(more)
	for one in others:
		var base := ListenManager.base_id(one)
		if base != letter and not out.has(base):
			out.append(base)
	return out


func _ask_again() -> void:
	if _round < 1:
		return
	var item := str(_current.get("correct", ""))
	if _round == 1 and not _round_missed and not first_line.is_empty() and _clock - _round_started < 1.0:
		_doel.call("say", first_line, "", 3.4)
		if kind_now() == "room":
			_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(item).get_slice("_", 0)], "", 2.4)
			name_it(item)
		return
	if kind_now() == "room":
		ask(ROOM_ASKS[ListenManager.form_of(item).get_slice("_", 0)], item, 2.6)
	else:
		ask(ASKS[kind_now()], "", 2.6)


func _right(tile: Tile) -> bool:
	var item := str(_current["correct"])
	match kind_now():
		"where": return tile.item == ListenManager.form_of(item).get_slice("_", 0)
		"who": return tile.item == ListenManager.base_id(item)
	return tile.item == item


func skill_now() -> String:
	return Skills.OF_KIND.get(kind_now(), super())


func _answer_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var side: String = {"where": "place", "who": "name"}.get(kind_now(), "")
	if not _right(tile):
		mark(item, false, tile.item if kind_now() != "where" else ListenManager.form_item(ListenManager.base_id(item), tile.item), side)
		tile.go_home()
		tile.shake()
		if kind_now() == "where" or kind_now() == "room" and ListenManager.base_id(tile.item) == ListenManager.base_id(item):
			_doel.call("say", "sh_look_arm", "", 2.6)
		else:
			name_it(tile.item)
			_doel.call("say", dots_line(), "", 2.4)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true, "", side)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	for other in _answers:
		if other != tile:
			create_tween().tween_property(other, "modulate:a", 0.0, 0.25)
	if is_instance_valid(_face):
		create_tween().tween_property(_face, "modulate:a", 0.0, 0.35)
	var i := _built
	_built += 1
	_grow(i, tile.middle())
	if kind_now() == "where" or _keeps_tile():
		create_tween().tween_property(tile, "modulate:a", 0.0, 0.4)
	else:
		tile.visible = false
	if hold:
		hold = false
		return
	var wait := done_wait
	if _built == rounds_total:
		wait += _all_done()
	var on := create_tween()
	on.tween_interval(wait)
	on.tween_callback(_round_done)


## Whether the answer fades where it lies (else the thing takes it along, see _grow).
func _keeps_tile() -> bool:
	return false


## The right answer flies (as a picture with its letter) from `from` to `to`, and then `then` is called.
func send(item: String, from: Vector2, to: Vector2, big: float, then: Callable = Callable(), seconds: float = 0.55) -> Tile:
	var tile := _thing_with(item, 0)
	tile.put(from)
	tile.still = true
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(tile)
	var go := create_tween()
	go.tween_property(tile, "position", to - tile.size * 0.5, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(tile, "scale", Vector2.ONE * big, seconds)
	if then.is_valid():
		go.tween_callback(then.bind(tile))
	return tile


func _choice_control(_item: String) -> Control:
	for tile in _answers:
		if is_instance_valid(tile) and _right(tile):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
