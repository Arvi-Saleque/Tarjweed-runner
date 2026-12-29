extends "res://scripts/learning/isles/mk_game.gd"
## বইয়ের সংকেত (3.25), বড় মুরাক্কাবের রহস্য (3.28) - a long murakkab, a few letters at a time. The whole stays there all the while, joined as it is written; only the light goes from group to
## group. The letters of a group are named, then the child touches them in their order. A group that is done lies beside it: a touch says it again. At the end the whole: two letters
## of it are hidden, one after the other, and found again. Nothing must be kept in mind that one cannot see, and nothing hurries.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const PALE := Color("C9BCA0")
const CUTS := {5: [3, 2], 6: [3, 3], 7: [4, 3], 9: [3, 3, 3], 10: [3, 3, 4]}
## With more help smaller pieces, with less help larger ones (never fewer than two letters).
const SMALL := {5: [3, 2], 6: [2, 2, 2], 7: [3, 2, 2], 9: [3, 3, 3], 10: [3, 3, 2, 2]}
const LARGE := {5: [5], 6: [3, 3], 7: [4, 3], 9: [5, 4], 10: [5, 5]}
var line := "mk_groups"
var _word: Control
var _tiles: Array[Tile] = []
var _strips: Array[Tile] = []
var _marks: Array = []
var _group := 0
var _next := 0
var _hole := -1
var _holes_left := 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "বইয়ের সংকেত"
	clean_board = true
	super._ready()
	items = Positions.rotate(items, fresh.filter(func(id: String) -> bool: return CUTS.has(Murakkab.letters(id).size()) and not CLEAN.has(id)))
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(300, 232, 1060, 262))


func _ids() -> Array[String]:
	return Murakkab.letters(str(_current["correct"]))


func _cut() -> Array:
	return (CUTS if graded() or _help == 2 else (SMALL if _help < 2 else LARGE)).get(_ids().size(), [_ids().size()])


func _from(g: int) -> int:
	var n := 0
	for i in g:
		n += int(_cut()[i])
	return n


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	clear(_strips)
	clear(_marks)
	if is_instance_valid(_word):
		_word.queue_free()
	_busy = true
	_group = 0
	_hole = -1
	_word = word(str(question["correct"]), Vector2(MID, 363), Vector2(940, 196), 250.0)
	_word.call("hop")
	_play.call_deferred()


func _play() -> void:
	var item := str(_current["correct"])
	if _round == 1:
		task("অনেকগুলো হরফ!")
		await say(line, 3.0)
		await say("mk_groups_bit", 3.0)
	if is_inside_tree() and str(_current["correct"]) == item:
		_show_group()


## The light goes to group g, its letters come out below and say their names.
func _show_group() -> void:
	_busy = true
	clear(_tiles)
	_next = 0
	var ids := _ids()
	var from := _from(_group)
	var many := int(_cut()[_group])
	for i in ids.size():
		_word.call("paint", i, MkWord.INK if i >= from and i < from + many else PALE)
	task(Lang.f("এই %s দেখো", MANY[many]))
	var step := 212.0 if many < 4 else 190.0
	for i in many:
		var tile := new_tile(ids[from + i], Vector2(MID + ((many - 1) * 0.5 - i) * step, 762), step - 24.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	for i in many:
		if not is_inside_tree() or not is_instance_valid(_tiles[i]):
			return
		_word.call("paint", from + i, MkWord.SHINE)
		_tiles[i].hop()
		await hear(ids[from + i])
	if not is_inside_tree():
		return
	for i in many:
		_word.call("paint", from + i, MkWord.INK)
	# (now they change places, and the child finds the order)
	var spots: Array = _tiles.map(func(one: Tile) -> Vector2: return one.middle())
	var other := spots.duplicate()
	other.push_back(other.pop_front())
	if randf() < 0.5 and many > 2:
		other.reverse()
	for i in many:
		_tiles[i].home = (other[i] as Vector2) - _tiles[i].size * 0.5
		_tiles[i].go_home(0.45)
	await wait(0.5)
	task("ডান দিক থেকে, একটা একটা করে ছোঁও")
	if _round == 1 and _group == 0:
		_doel.call("say", "mk_groups_order", "", 3.0)
	_round_started = _clock
	_busy = false


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := _ids()
	if _hole >= 0:
		_pick_hole(tile)
		return
	var want := ids[_from(_group) + _next]
	answered(item, _from(_group) + _next, tile.item == want, true, true, tile.item)      # (its group was named a moment ago)
	if tile.item != want:
		_wrong(tile, item)
		return
	_doel.call("hide_help")
	name_it(tile.item)
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_word.call("paint", _from(_group) + _next, MkWord.SHINE)
	tile.still = true
	tile.modulate = Color(1, 1, 1, 0.45)
	tile.hop()
	tile.item = ""
	_next += 1
	_round_misses = 0
	if _next == int(_cut()[_group]):
		_busy = true
		_group_done.call_deferred()


func _wrong(tile: Tile, item: String) -> void:
	mark(item, false, "")
	tile.shake()
	name_it(tile.item)
	_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
	if _round_misses >= help_after():
		_give_hint()


func _group_done() -> void:
	var ids := _ids()
	var many := int(_cut()[_group])
	var from := _from(_group)
	await wait(0.6)
	if not is_inside_tree():
		return
	joy(Vector2(MID, 600))
	# its letters lie down in a strip that can be heard again
	var one_ := minf(112.0, (1060.0 - 18.0 * (_cut().size() - 1)) / ids.size())      # (every letter gets as much room as there is: all leaves together are as broad as the long one above)
	var wide := one_ * many
	var strip := Tile.new().setup(PAPER, Vector2(wide, 146))
	strip.put(Vector2(MID + (one_ * ids.size() + 18.0 * (_cut().size() - 1)) * 0.5 - one_ * from - 18.0 * _group - wide * 0.5, 578))
	for i in many:
		var step := (wide - 24.0) / many
		strip.add_child(make_letter(letter_text(ids[from + i]), Vector2(wide * 0.5 + ((many - 1) * 0.5 - i) * step, 73), Vector2(step * 0.94, 112), Kit.INK))
	board.add_child(strip)
	strip.hop()
	strip.pressed.connect(_repeat.bind(from, many))
	_strips.append(strip)
	_step_done(float(_round - 1 + float(_group + 1) / _cut().size()) / rounds_total)
	clear(_tiles)
	await wait(0.8)
	_group += 1
	if not is_inside_tree():
		return
	if _group < _cut().size():
		_show_group()
		return
	task("এবার সবগুলো একসাথে")
	for i in ids.size():
		_word.call("paint", i, MkWord.INK)
	await name_all(_word)
	if is_inside_tree():
		_holes_left = 2
		_ask_hole()


## A group that is done is heard once more.
func _repeat(from: int, many: int) -> void:
	if _busy or _round_locked:
		return
	_busy = true
	for i in many:
		if not is_inside_tree():
			return
		await hear(_ids()[from + i])
	_busy = false


## One letter of the whole is gone: which one?
func _ask_hole() -> void:
	clear(_tiles)
	clear(_marks)
	var ids := _ids()
	_hole = Positions.pick(str(_current["correct"]), range(ids.size() / 2, ids.size()) if _holes_left == 1 else range(ids.size() / 2))      # (one in each half; the last one too)
	task("কোন হরফটা নেই?")
	_word.call("show_letter", _hole, false)
	var ask := Kit.label("?", 110, Color("C2571A"))
	ask.size = Vector2(110, 130)
	ask.position = _word.position + (_word.call("middle_of", _hole) as Vector2) - Vector2(55, 78)
	board.add_child(ask)
	_marks.append(ask)
	var bag := Questions.letters_for(ids, _hole, true)
	bag.assign(offered(bag, one_more(ids[_hole], ids, bag)))
	bag.shuffle()
	for i in bag.size():
		var tile := new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * minf(250.0, 880.0 / bag.size()), 762), 184.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_round_started = _clock
	_busy = false


func _pick_hole(tile: Tile) -> void:
	var item := str(_current["correct"])
	answered(item, _hole, tile.item == _ids()[_hole], true, true, tile.item)
	if tile.item != _ids()[_hole]:
		_wrong(tile, item)
		return
	_busy = true
	_doel.call("hide_help")
	_round_misses = 0
	clear(_marks)
	_word.call("show_letter", _hole, true)
	_word.call("paint", _hole, MkWord.SHINE)
	tile.hop()
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await hear(tile.item)
	if not is_inside_tree():
		return
	_word.call("paint", _hole, MkWord.INK)
	_holes_left -= 1
	if _holes_left > 0:
		_ask_hole()
		return
	_hole = -1
	_round_locked = true
	mark(item, true)
	clear(_tiles)
	joy(Vector2(MID, 420))
	await _whole_done()
	_round_done()


## How far the game is (0 .. 1), after every group: something in the place answers.
func _step_done(f: float) -> void:
	if place.own.has("mist") and at == "cloud_dock":
		var arrow := place.own["arrow"] as Node3D
		arrow.create_tween().tween_property(arrow, "rotation:y", 2.4 * (1.0 - f), 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_impact()
	elif at == "cloud_top":
		place.sparkle(CloudIsle.COMPASS + Vector3(0.0, 2.4, 0.6), 14)


func _whole_done() -> void:
	await wait(0.8)
	if _round == rounds_total and is_inside_tree():
		await say(line + "_done", 2.8)


## The sound button: only the letter that is asked for, never all nine or ten.
func _ask_again() -> void:
	if _round >= 1 and not _busy and (_hole >= 0 or _group < _cut().size()):
		name_it(_ids()[_hole if _hole >= 0 else _from(_group) + _next])


func _choice_control(_item: String) -> Control:
	if _current.is_empty() or _hole < 0 and _group >= _cut().size():
		return null
	var want := _ids()[_hole if _hole >= 0 else mini(_ids().size() - 1, _from(_group) + _next)]
	for tile in _tiles:
		if is_instance_valid(tile) and not tile.still and tile.item == want:
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
