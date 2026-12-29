extends "res://scripts/learning/isles/mk_check.gd"
## ভুল থেকে শিখি - after a check of stage 3, when the stars are given already: at most two of its mistakes. First each is looked at (what stood there, what was taken instead, the letter shines and says
## its name), then each is asked in another way: the same letter in another murakkab, or another question about the same place. Nothing here changes the stars, and what is right now was shown
## a moment ago: it is kept as found with help. Whether it is known shows later, when it is asked again by itself.

## Told by the screen: [{kind, item, spot, taken}, ...]
var errors: Array = []
var right_now := 0
signal _seen


func _ready() -> void:
	game_title = "ভুল থেকে শিখি"
	super._ready()


func choose_questions() -> void:
	_asked.clear()
	for one: Dictionary in errors:
		_asked.append(["show", one["item"], int(one.get("spot", 0)), one])
	for one: Dictionary in errors:
		_asked.append(another(one))
	rounds_total = _asked.size()


## The same thing asked in another way.
func another(error: Dictionary) -> Array:
	var item: String = error["item"]
	var ids := Murakkab.letters(item)
	var spot := clampi(int(error.get("spot", 0)), 0, ids.size() - 1)
	match str(error["kind"]):
		"whole", "parts", "order", "chunk":
			spot = _parting(error)
		"twice":
			spot = ids.rfind(twins(item)[0])
		"gap":
			var other := Questions.gap_word(met_words().filter(func(id: String) -> bool: return not CLEAN.has(id)), "", [item])
			return ["gap", other if not other.is_empty() else item, 0]
		_:
			var brother := _brother(item, spot)
			if not brother.is_empty():
				return brother
	if error["kind"] != "missing" and not CLEAN.has(item):
		return ["missing", item, spot]
	return ["first" if spot == 0 else ("last" if spot == ids.size() - 1 else "middle"), item, spot]


## The letter that was missed, in another murakkab that was met already (in the same shape, if there is one).
func _brother(item: String, spot: int) -> Array:
	var ids := Murakkab.letters(item)
	var form: String = Murakkab.forms(item)[spot]
	var best: Array = []
	var most := 0
	var those := met_words().filter(func(id: String) -> bool: return id != item and not CLEAN.has(id) and Murakkab.letters(id).size() > 2)
	those.shuffle()
	for id: String in those:
		var theirs := Murakkab.letters(id)
		var at_ := theirs.find(ids[spot])
		if at_ < 0:
			continue
		var fit := 1 + 2 * int(Murakkab.forms(id)[at_] == form) + int(absi(theirs.size() - ids.size()) < 2)
		if fit > most:
			most = fit
			best = ["missing", id, at_]
	return best


## Where the right one and the one that was taken part from each other.
func _parting(error: Dictionary) -> int:
	var ids := Murakkab.letters(error["item"])
	var from := int(error["spot"]) if error["kind"] == "chunk" else 0
	var taken := str(error["taken"])
	var theirs: Array = Murakkab.letters(taken) if Murakkab.is_item(taken) else Array(taken.split(","))
	for i in theirs.size():
		if from + i >= ids.size() or ids[from + i] != theirs[i]:
			return mini(from + i, ids.size() - 1)
	return mini(from + theirs.size(), ids.size() - 1)


func _start_round(question: Dictionary) -> void:
	_round_hinted = true                   # (the answer was shown: nothing here counts as found alone)
	if _asked[_round - 1][0] != "show":
		super._start_round(question)
		_pointed = true
		if _asked[_round - 2][0] == "show":
			_doel.call("say", "mend_try", "", 2.2)
		return
	clear(_tiles)
	clear(_show)
	_busy = true
	_paper.visible = true
	_paper.size.y = 390.0
	_look_at(_asked[_round - 1][3])


## One mistake is looked at.
func _look_at(error: Dictionary) -> void:
	var kind: String = error["kind"]
	var item: String = error["item"]
	var taken: String = error["taken"]
	var ids := Murakkab.letters(item)
	var spot := int(error.get("spot", 0))
	var lit: Array = [spot]
	var right: Tile
	var other: Tile
	var rows := kind in ["parts", "order", "chunk"]
	task("দেখো, কোথায় আলাদা" if rows or kind in ["whole", "gap"] else "দেখো, এখানে কোন হরফ")
	if _round == 1:
		_doel.call("say", "mend_start", "", 2.6)
	var long := ids.size() > 4
	var face := word(item, Vector2(MID, 384 if rows and long and kind != "chunk" else 424), Vector2(860 if ids.size() > 6 else 620, 230), 250.0)
	_show.append(face)
	match kind:
		"whole":
			lit = [_parting(error)]
			face.queue_free()
			_show.clear()
			right = word_tile(item, Vector2(MID + 235, 440), Vector2(430, 260), PAPER, Vector2(0.80, 0.70))
			other = word_tile(taken, Vector2(MID - 235, 440), Vector2(430, 260), PAPER, Vector2(0.80, 0.70))
			face = right.get_node("Word")
			if lit[0] < Murakkab.letters(taken).size():
				other.get_node("Word").call("paint", lit[0], WARM)
		"parts", "order", "chunk":
			var from := spot if kind == "chunk" else 0
			var theirs: Array = Array(taken.split(","))
			lit = range(theirs.size()).filter(func(i: int) -> bool: return theirs[i] != ids[from + i]).map(func(i: int) -> int: return from + i)
			var broad := long and kind != "chunk"
			right = _row_tile(ids.slice(from, from + theirs.size()), Vector2(MID, 640) if broad else Vector2(MID + 190, 760))
			other = _row_tile(theirs, Vector2(MID, 772) if broad else Vector2(MID - 190, 760))
			for i: int in lit:
				for one: Tile in [right, other]:
					_tint(one, i - from)
		"gap":
			lit = []
			var last := ids.size() - 1
			var fits: int = (Murakkab.gaps(item) + [last])[0]
			right = _hands_tile(ids, fits, Vector2(MID, 640) if long else Vector2(MID + 190, 760))
			other = _hands_tile(ids, int(taken), Vector2(MID, 772) if long else Vector2(MID - 190, 760))
			lit = [fits] if fits < last else []
		_:
			if kind == "twice":
				lit = range(ids.size()).filter(func(i: int) -> bool: return ids[i] == twins(item)[0])
			right = new_tile(ids[lit[0]], Vector2(MID + 130, 766), 200.0)
			if kind != "wrong":                # (there a place was touched, not a letter)
				other = new_tile(taken, Vector2(MID - 130, 766), 160.0)
			else:
				right.put(Vector2(MID, 766))
	_show.append(right)
	right.still = true
	right.glow = 1.0 if right.size.x < 400.0 else 0.0      # (the light of a broad row would lie over the writing)
	right.queue_redraw()
	if other:
		_show.append(other)
		other.still = true
		other.modulate = Color(1, 1, 1, 0.55)
	await wait(1.2 if _round > 1 else 2.8)
	if not is_inside_tree() or not is_instance_valid(right):
		return
	for i: int in lit:
		face.call("paint", i, WARM)
	right.hop()
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if kind == "gap":
		await say("mk_no_hand" if not lit.is_empty() else "mk_hold_here", 3.0)
	elif not lit.is_empty():
		await hear(ids[lit[0]])
	if not is_inside_tree():
		return
	var go: Button = Kit.PillButton.new().setup("বুঝেছি", "green", Vector2(270, 104), 44, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(1290, 716)
	go.pressed.connect(func() -> void: _seen.emit())
	board.add_child(go)
	KidUI.pop_in(go)
	_show.append(go)
	_busy = false
	await _seen
	if is_inside_tree() and not _round_locked:
		_round_locked = true
		_doel.call("hush")
		_round_done()


const WARM := Color("C2571A")


## Letter i of a row stands out.
func _tint(row_: Tile, i: int) -> void:
	var signs := row_.get_children().filter(func(one: Node) -> bool: return one is Label)
	if i >= 0 and i < signs.size():
		(signs[i] as Label).add_theme_color_override("font_color", WARM)


func skill_now() -> String:
	return Skills.OF_KIND.get(_asked[_round - 1][0], Skills.VISUAL)


## Touched once: right or not, the right one is seen and heard, and on.
func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_round_locked = true
	_pointed = true
	var item: String = _asked[_round - 1][1]
	var taken := str(tile.get_meta("answer"))
	var good := taken == _answer_now()
	_note(taken, good)
	mark(item, good, taken if Murakkab.is_item(taken) else "")
	var right := _choice_control("") as Tile
	if good:
		right_now += 1
		AudioManager.play_coin_sound()
		_joy_at(board.get_transform() * tile.middle())
		cheer(1.2)
		_doel.call("say", "mend_right", "", 1.8)
	else:
		tile.shake()
		tile.modulate = Color(1, 1, 1, 0.55)
		if right:
			right.glow = 1.0
			right.queue_redraw()
			right.hop()
		_doel.call("say", "mend_wrong", "", 2.4)
	if _asked[_round - 1][0] in ["first", "middle", "last", "missing"]:
		var face := _show[0] as Control
		for one: Variant in _show.slice(1):      # (the question mark goes, the letter is there)
			(one as Control).visible = false
		face.call("show_letter", _hole, true)
		face.call("paint", _hole, WARM)
		await wait(0.5)
		await hear(Murakkab.letters(item)[_hole])
	await wait(1.4 if good else 2.0)
	if is_inside_tree():
		_round_done()


func _ask_again() -> void:
	if _round >= 1 and _asked[_round - 1][0] == "show":
		if not _busy:
			name_it(str(_asked[_round - 1][1]))
		return
	super._ask_again()


func right_move() -> Array:
	if _round >= 1 and _asked[_round - 1][0] == "show":
		var go := board.get_node_or_null("Go") as Control
		return ["tap", go.position + go.size * 0.5, Vector2.ZERO] if go and not _busy and not go.is_queued_for_deletion() else ["", Vector2.ZERO, Vector2.ZERO]
	return super.right_move()


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": _mistakes, "hints": 0, "rounds": errors.size(), "right": right_now})
	queue_free()
