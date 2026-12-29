extends "res://scripts/learning/town/shape_game.gd"
## রূপের যাচাই - what the child knows alone, about every shape: Doel is silent, nothing is pointed at. Three kinds of question in
## turn: which face has the letter in this room; whose face is this; and where does this face sit (the book asks both on pages 9 to 14).

var mixed: Array = []                  # [asked, taken] for the look back, as in LearningCheck
## Told by the level: the letters are pairs of brothers, and every pair is asked equally often.
var by_pair := false
## Every miss with its kind of question, for what comes after the check: {kind, item, taken}.
var errors_made: Array = []
var _tiles: Array[Tile] = []
var _show: Array = []
var _asked: Array = []                 # [kind, item]
var _missed: Array[String] = []


func _ready() -> void:
	game_title = "নিজে নিজে"
	assessment = true
	super._ready()
	var items: Array[String] = []
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			items.append(ListenManager.form_item(letter, form))
	items.shuffle()
	items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	if by_pair:
		var heaps: Array = []
		for k in range(0, letters.size(), 2):
			heaps.append(items.filter(func(it: String) -> bool: return ListenManager.base_id(it) in letters.slice(k, k + 2)))
		items.clear()
		for i in rounds_total:
			items.append(heaps[i % heaps.size()][i / heaps.size()])
	var kinds := ["room", "where", "who"] if letters.size() > 1 else ["room", "where", "room"]
	for i in rounds_total:
		var item: String = items[i % items.size()]
		var side := Mastery.weaker_side(item)      # (what is known less of this shape: whose it is, or where it sits)
		if letters.size() > 1 and not side.is_empty() and i % 3 != 0:
			_asked.append(["where" if side == "place" else "who", item] if ListenManager.is_connector(item) else ["who", item])
			continue
		_asked.append([kinds[i % 3] if ListenManager.is_connector(item) else "who", item])


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1][1], "choices": []}


func _start_round(_question: Dictionary) -> void:
	clear(_tiles)
	clear(_show)
	_busy = false
	var kind: String = _asked[_round - 1][0]
	var item: String = _asked[_round - 1][1]
	var letter := ListenManager.base_id(item)
	if kind == "where":
		_retask("এটা কোন ঘরে বসে?")
		var face := new_tile(item, Vector2(MID, 408), 200.0)
		face.still = true
		_show.append(face)
		_show.append(rope(706.0, MID - 300.0, MID + 300.0))
		for i in 3:
			var room := new_room(FORMS[i + 1], Vector2(MID + 300.0 - 300.0 * i, 540.0), Vector2(200, 246))
			room.pressed.connect(_on_pick.bind(ListenManager.form_item(letter, FORMS[i + 1]), room))
			_tiles.append(room)
		return
	var choices: Array[String] = [item]
	if kind == "room":
		_retask("কোন চেহারাটা এই ঘরের?")
		var form := ListenManager.form_of(item)
		_show.append(rope(ROOM_Y + 175.0, MID - 350.0, MID + 350.0))
		for i in 3:
			var room := new_room(FORMS[i + 1], Vector2(MID + 350.0 - 350.0 * i, ROOM_Y))
			room.still = true
			room.modulate = Color.WHITE if FORMS[i + 1] == form else Color(1, 1, 1, 0.55)
			room.glow = 1.0 if FORMS[i + 1] == form else 0.0
			_show.append(room)
		for f in ["initial", "medial", "final"]:
			if f != form:
				choices.append(ListenManager.form_item(letter, f))
	else:
		_retask("নাম শুনে চেহারাটা ছোঁও")
		var form := ListenManager.form_of(item)
		if not _beside(item).is_empty():
			choices.append(_beside(item))
		for other in letters + others:
			if ListenManager.base_id(other) != letter and choices.size() < 4:
				var same := ListenManager.form_item(ListenManager.base_id(other), form)
				choices.append(same if letters.has(ListenManager.base_id(other)) and ListenManager.real_forms(other).has(form) else other)
				if choices.count(choices[-1]) > 1:
					choices.pop_back()
	choices.shuffle()
	for i in choices.size():
		var tile := new_tile(choices[i], Vector2(MID + (i - (choices.size() - 1) * 0.5) * 250.0, 760.0 if kind == "room" else 580.0), 180.0 if kind == "room" else 224.0)
		tile.pressed.connect(_on_pick.bind(choices[i], tile))
		_tiles.append(tile)


## A shape that has to stand beside this one ("": none).
func _beside(_item: String) -> String:
	return ""


func _ask_again() -> void:
	var kind: String = _asked[_round - 1][0]
	var item: String = _asked[_round - 1][1]
	var line: String = {"where": "sh_ask_where", "who": "sh_ask_who"}.get(kind, ROOM_ASKS[ListenManager.form_of(item)])
	ask(line, item, 2.6)


## (Here "who" is asked by the name one hears.)
func skill_now() -> String:
	return {"where": Skills.PLACE, "who": Skills.AUDIO}.get(_asked[_round - 1][0], Skills.CONTEXT)


func _on_pick(taken: String, tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_round_locked = true
	var item: String = _asked[_round - 1][1]
	var right := taken == item
	mark(item, right, "" if right else taken, {"where": "place", "who": "name"}.get(_asked[_round - 1][0], ""))
	if right:
		AudioManager.play_coin_sound()
		_joy_at(tile.middle())
		stage.call("act", _child3d, "Celebrate", 1.2)
	else:
		_missed.append(item)
		mixed.append([item, taken])
		errors_made.append({"kind": _asked[_round - 1][0], "item": item, "taken": taken})
		AudioManager.play_ui_sound(AudioManager.ui_release)
	tile.hop()
	var on := create_tween()
	on.tween_interval(1.1)
	on.tween_callback(_round_done)


func _finish() -> void:
	ListenManager.record_letter_results(_results)
	_results = {}
	SaveManager.save_now()
	finished.emit({"stars": 3 if _mistakes == 0 else (2 if _mistakes < 3 else 1), "mistakes": _mistakes, "hints": 0, "rounds": rounds_total, "slips": _slips, "missed": _missed, "mixed": mixed, "errors": errors_made})
	queue_free()


func right_move() -> Array:
	if _busy or _round_locked or _round < 1:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var item: String = _asked[_round - 1][1]
	for tile in _tiles:
		if tile.item == item or tile.item.is_empty() and str(tile.get_meta("form", "")) == ListenManager.form_of(item):
			return ["tap", tile.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
