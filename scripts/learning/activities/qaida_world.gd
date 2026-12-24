extends "res://scripts/learning/activities/join_world.gd"
## Worlds 3-7 workshop: the Noorani Qaida's lesson 3 (হুরূফে মুকাত্তাআত),
## lesson 4 (যবর, যের, পেশ), lesson 5 (তানবীন), lesson 6 (words) and
## lesson 7 (খাড়া যবর, খাড়া যের, উল্টা পেশ) as hands-on games, built on the World 2
## workshop (its sign board, drops and 3D places). activity_id picks:
##
## World 3 (items "mq_05", see QaidaBook.MUQATTAAT)
##   door        রহস্যের দরজা     hear an opening, open the door that has it
##   path        আলোর পথ         hear it, step on the stone that lights it
##   stars       আকাশের তারা      join the opening's letters, star by star, in
##                               reading order (right to left)
##   mqtrain     হরফের ট্রেন      the same as carriages on a train
##   mqseparate  হরফ আলাদা করো    rub the opening apart, find the letter heard
## World 4 (items "02_ba^fatha")
##   factory     হরকতের কারখানা   hear it, drag the right mark onto the letter
##   compare     একই হরফ, তিন ধ্বনি one letter, its marks side by side: which one?
##   road        ধ্বনির রাস্তা     hear it, drive to the lane that shows it
##   missingh    হারানো হরকত      a row like the book's with one mark missing
##   selfread    নিজে পড়ো         no help, no choices: read it yourself first,
##                               then touch it to hear it
## Worlds 5 and 7 (items "02_ba^fathatan", "02_ba^khari_fatha") use the
## World 4 games with their own three marks, and:
##   pair        দুই ধ্বনির তফাত   the lesson 4 sound next to its tanween or
##                               standing partner (بَ / بًا, بَ / بٰ): which?
## World 6 (items "wd_07", the book's words): door, path, road and selfread
## with whole words; stars, mqtrain and mqseparate spell a word (হিজ্জে)
## from its marked letters, right to left.
##
## The letters inside an opening are the 28 letters with their approved
## recordings. An opening or a marked letter plays only its own teacher
## recording (never made up from letter names); until those are signed off
## these Worlds are development previews (see QaidaBook).

const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const Q_PRESETS := {"door": "cave", "path": "night", "stars": "night", "mqtrain": "station",
	"mqseparate": "valley", "factory": "market", "compare": "yard", "road": "lane",
	"missingh": "orchard", "selfread": "maktab", "pair": "yard"}
const LETTER_MODES: Array[String] = ["stars", "mqtrain", "mqseparate"]

## stars / mqtrain / mqseparate: the opening of this round and its letters.
var _mq: String = ""
var _mq_letters: Array[String] = []
var _mq_done: int = 0
var _opened: float = 0.0       # door / path / road / factory: the answer's moment
var _lane: int = -1            # road: the lane driven to


func _presets() -> Dictionary:
	return Q_PRESETS


func _skill_for_mode() -> String:
	if mode == "selfread":
		return Mastery.SKILL_PRACTICE
	if mode in ["stars", "mqtrain"]:
		return Mastery.SKILL_VISUAL
	return Mastery.SKILL_AUDIO


func _prepare_pool() -> void:
	pass   # the mission's own items, as they are


func _ready() -> void:
	super._ready()
	# Without a recording yet (development preview) the item's Bangla name
	# shows instead: a small plate on the sign's lower edge, never over the
	# Arabic nor over a letter bubble.
	_name_hint.add_theme_font_size_override("font_size", 29)
	_name_hint.position = Vector2(610, 374)
	_name_hint.size = Vector2(380, 50)
	_name_hint.add_theme_stylebox_override("normal", make_style(Color("FFF8E2"), Color("9B7445"), 3, 18))


# =============================================================================
# Questions
# =============================================================================

func _make_question(count: int) -> Dictionary:
	_phase = "pick"
	_opened = 0.0
	_joined = 0.0
	_filled = 0.0
	_lane = -1
	match mode:
		"stars", "mqtrain":
			return _q_sequence(count)
		"mqseparate":
			return _q_mq_separate()
		"factory":
			return _q_factory()
		"compare":
			return _q_siblings(3)
		"pair":
			return _q_pair()
		"missingh":
			return _q_missing_mark(count)
		"selfread":
			var item := _pick_correct()
			return {"correct": item, "choices": [item]}
	return _q_listen(count)


## door / path / road: hear one, pick it among its look- and sound-alikes.
func _q_listen(count: int) -> Dictionary:
	var correct_id := _pick_correct()
	var choices: Array[String] = [correct_id]
	for other in Mastery.confusable(correct_id, _pool):
		if choices.size() >= mini(count, 3):
			break
		if _fits_choice(other, choices):
			choices.append(other)
	var rest := _pool.duplicate()
	rest.shuffle()
	for other in rest:
		if choices.size() >= mini(count, 3):
			break
		if _fits_choice(other, choices):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


## The letter's marks the child has met (at least two: else the same mark
## on look-alike letters fills in).
func _q_siblings(want: int) -> Dictionary:
	var correct_id := _pick_correct()
	var base := ListenManager.base_id(correct_id)
	var choices: Array[String] = [correct_id]
	for mark in QaidaBook.family_of(ListenManager.mark_of(correct_id)):
		var id := QaidaBook.harakat_id(base, mark)
		if choices.size() < want and _pool.has(id) and _fits_choice(id, choices):
			choices.append(id)
	if choices.size() < 2:
		for other in Mastery.confusable(correct_id) + _pool:
			if choices.size() >= want:
				break
			if _fits_choice(other, choices) and not ListenManager.get_letter(other).is_empty():
				choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


## factory: the marks the child has met for this letter, as marks alone.
func _q_factory() -> Dictionary:
	var correct_id := _pick_correct()
	var base := ListenManager.base_id(correct_id)
	var choices: Array[String] = [correct_id]
	for mark in QaidaBook.family_of(ListenManager.mark_of(correct_id)):
		var id := QaidaBook.harakat_id(base, mark)
		if id != correct_id and _pool.has(id):
			choices.append(id)
	choices.shuffle()
	_word = [base]
	return {"correct": correct_id, "choices": choices}


## pair: one letter, a lesson 4 mark and its tanween or standing partner
## (بَ and بًا, or بَ and بٰ): the book's own "compare with lesson 4".
func _q_pair() -> Dictionary:
	var correct_id := _pick_correct()
	var base := ListenManager.base_id(correct_id)
	var mark := ListenManager.mark_of(correct_id)
	var choices: Array[String] = [correct_id]
	var partners: Array[String] = []
	var short := QaidaBook.partner_mark(mark)
	if not short.is_empty():
		partners.append(QaidaBook.harakat_id(base, short))
	else:
		# A lesson 4 mark: its partner is the long or tanween one the pool has.
		var at := QaidaBook.MARK_ORDER.find(mark)
		for family in [QaidaBook.TANWEEN_ORDER, QaidaBook.KHARI_ORDER]:
			var id := QaidaBook.harakat_id(base, str(family[maxi(0, at)]))
			if _pool.has(id):
				partners.append(id)
		if partners.is_empty():
			partners.append(QaidaBook.harakat_id(base, QaidaBook.TANWEEN_ORDER[maxi(0, at)]))
	for id in partners:
		if _fits_choice(id, choices) and not ListenManager.get_letter(id).is_empty():
			choices.append(id)
	if choices.size() < 2:
		return _q_siblings(2)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


## missingh: a row of three marked letters, one mark missing.
func _q_missing_mark(count: int) -> Dictionary:
	var q := _q_siblings(mini(count, 3))
	var correct_id := str(q["correct"])
	var row: Array[String] = []
	for id in _pool:
		if row.size() >= 2:
			break
		if ListenManager.base_id(id) != ListenManager.base_id(correct_id):
			row.append(id)
	row.insert(1 if row.size() >= 1 else 0, correct_id)
	_word = row
	_spot = row.find(correct_id)
	return q


## stars / mqtrain: one letter of the opening per round, in reading order.
func _q_sequence(count: int) -> Dictionary:
	if _mq.is_empty() or _mq_done >= _mq_letters.size():
		_new_opening()
	var correct_id := _mq_letters[_mq_done]
	var choices: Array[String] = [correct_id]
	for i in range(_mq_done + 1, _mq_letters.size()):
		if choices.size() < mini(count, 3) and _fits_choice(_mq_letters[i], choices):
			choices.append(_mq_letters[i])
	for other in Mastery.confusable(correct_id):
		if choices.size() >= mini(count, 3):
			break
		if _fits_choice(other, choices):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


## The opening (World 3) or the word (World 6) to build: one that has at
## least two pieces to put in order.
func _new_opening() -> void:
	var options: Array[String] = []
	for id in _pool:
		if (id.begins_with("mq_") or id.begins_with("wd_")) and (ListenManager.get_letter(id).get("letters", []) as Array).size() >= 2:
			options.append(id)
	if options.is_empty():
		for id in QaidaBook.word_items() if _pool.any(func(x: String) -> bool: return x.begins_with("wd_")) else ["mq_01", "mq_06"]:
			if (ListenManager.get_letter(id).get("letters", []) as Array).size() >= 2:
				options.append(id)
				if options.size() >= 3:
					break
	_mq = options[randi() % options.size()]
	_mq_letters.assign(ListenManager.get_letter(_mq).get("letters", []))
	_mq_done = 0


## mqseparate: the opening comes apart into its letters; find the one heard.
func _q_mq_separate() -> Dictionary:
	_new_opening()
	var unique: Array[String] = []
	for id in _mq_letters:
		if not unique.has(id):
			unique.append(id)
	var correct_id := unique[randi() % unique.size()]
	var choices: Array[String] = unique.slice(0, 4)
	if not choices.has(correct_id):
		choices[0] = correct_id
	choices.shuffle()
	_phase = "act"
	return {"correct": correct_id, "choices": choices}


## A bubble's face: the factory shows the marks alone (on a short stroke).
func letter_text(letter_id: String) -> String:
	if mode == "factory" and letter_id.contains("^"):
		return ListenManager.TATWEEL + str(QaidaBook.MARKS.get(ListenManager.mark_of(letter_id), ""))
	return str(ListenManager.get_letter(letter_id).get("letter", ""))


# =============================================================================
# Rounds
# =============================================================================

func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	if mode == "mqseparate" and _phase == "act":
		_show_answers(false)
		_arm_mq_separate.call_deferred()


func _arm_mq_separate() -> void:
	if _round_locked or not is_inside_tree():
		return
	_joined = 1.0
	gesture.call("start_rub", _seen(BOARD.grow(-40)), _on_separated, func(f: float) -> void: _joined = 1.0 - 0.6 * f, 700.0)


func _drop_rect() -> Rect2:
	match mode:
		"factory":
			return Rect2(_word_center() - Vector2(130, 130), Vector2(260, 260))
		"missingh":
			return _cell_rect(_spot).grow(10.0)
		"stars", "mqtrain":
			return Rect2(BOARD.position + Vector2(40, 40), BOARD.size - Vector2(80, 80))
	return Rect2()


func _say_current() -> void:
	if mode == "selfread":
		# Read it first, alone: the sound comes only when touched.
		_name_hint.visible = false
		_sound_at = _clock
		_doel.call("say", "selfread_first", "", 3.0)
		return
	if mode in ["stars", "mqtrain"]:
		# The goal is on the board; the letter to find next is said by name.
		super._say_current()
		return
	super._say_current()


func _on_right(index: int) -> void:
	_release_bubble(index, _items[index].position + Vector2(0, -40), 0.4)
	var tween := create_tween()
	match mode:
		"stars", "mqtrain":
			_mq_done += 1
			tween.tween_interval(0.4)
		"selfread":
			ListenManager.play_letter_sound(str(_current.get("correct", "")))
			tween.tween_property(self, "_opened", 1.0, 0.5)
			tween.tween_interval(1.4)
		"road":
			_lane = index
			tween.tween_property(self, "_opened", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
		_:
			tween.tween_property(self, "_opened", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(func() -> void:
				if mode in ["factory", "missingh"]:
					ListenManager.play_letter_sound(str(_current.get("correct", ""))))
	if place:
		_thing_joy(index)
	else:
		_joy_at(_items[index].position + _items[index].size * 0.5)
	tween.tween_interval(0.9)
	tween.tween_callback(_round_done)


## door: the answer's own door swings open.
func _thing_joy(index: int) -> void:
	super._thing_joy(index)
	if mode == "door" and index < _things.size():
		var door := _things[index].get_node_or_null("Door") as Node3D
		if door:
			create_tween().tween_property(door, "rotation:y", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_wrong(index: int) -> void:
	if mode == "selfread":
		return
	super._on_wrong(index)


# =============================================================================
# 3D things under the bubbles
# =============================================================================

func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var span := 3.4 if count <= 3 else 4.4
	var x := lerpf(-span, span, float(index) / float(maxi(1, count - 1))) if count > 1 else 0.0
	var thing: Node3D
	match mode:
		"door":
			thing = Node3D.new()
			thing.position = Vector3(x, 0.0, 2.5)
			stage.world.add_child(thing)
			place.call("put", "secret_door", Vector3.ZERO, 0.95, 0.0, thing)
			var hinge := place.call("put", ["leaf_violet", "leaf_teal", "leaf_gold", "leaf_blue"][(index + _round) % 4], Vector3(-0.46, 0.06, 0.12), 0.92, 0.0, thing) as Node3D
			hinge.name = "Door"
		"path":
			thing = place.call("put", "step_stone", Vector3(x, 0.0, 2.4), 1.05, float(index))
		"road":
			thing = place.call("put", "lantern_post", Vector3(x - 0.5, 0.0, 2.3), 0.75)
		"stars":
			thing = place.call("part", "star", place.call("golden_look"), Vector3(x, 0.55, 2.3), stage.world, "res://assets/premium/places/")
			thing.scale = Vector3.ONE * 1.7
		"mqtrain":
			thing = _carriage(index, Vector3(x, TRACK_Y, 4.2))
		"mqseparate", "compare", "pair":
			thing = place.call("put", "card_stand", Vector3(x, 0.0, 1.4), 1.35)
		"factory":
			thing = place.call("put", "paint_tray", Vector3(x, 0.0, 1.95), 1.4)
		"selfread":
			thing = stage.call("add_village", "card_stand", Vector3(0, 0.0, 1.4), 1.3) as Node3D
		_:
			thing = place.call("put", "clay_pots", Vector3(x, 0.0, 1.4), 1.0)
	if thing and mode not in ["mqtrain", "door", "road"]:
		if place and mode != "stars":
			place.call("shade", thing, 1.9)
		stage.call("bob", thing, 0.05, 1.2 + 0.2 * float(index), float(index))
	return thing


# =============================================================================
# The sign board
# =============================================================================

func _cell_rect(i: int) -> Rect2:
	var w := 200.0
	var n := maxi(1, _word.size())
	var right := BOARD.get_center().x + w * float(n) * 0.5
	return Rect2(Vector2(right - w * float(i + 1) + 10.0, BOARD.position.y + 40.0), Vector2(w - 20.0, 190.0))


func _draw_backdrop(ci: Control, t: float) -> void:
	if _current.is_empty():
		return
	_on_the_sign(ci)
	draw_sign(ci, BOARD, mode in ["path", "stars"])
	var c := _word_center()
	var correct := str(_current.get("correct", ""))
	match mode:
		"door", "path", "road":
			_draw_listen(ci, t, correct)
		"stars":
			_draw_stars(ci, t)
		"mqtrain":
			_draw_mq_train(ci, t)
		"mqseparate":
			_draw_mq_separate(ci)
		"factory":
			var base := ListenManager.base_id(correct)
			var plain := str(ListenManager.get_letter(base).get("letter", ""))
			if _opened >= 1.0:
				_text(ci, letter_text_full(correct), c, 170, INK)
			else:
				_text(ci, plain, c, 170, INK)
				# The letter waits for its mark: drop it on the glowing letter.
				_dash_rect(ci, Rect2(c - Vector2(120, 120), Vector2(240, 240)), Color(0.9, 0.62, 0.15, 0.5 + 0.35 * sin(t * 4.0)))
		"compare", "pair":
			var base := ListenManager.base_id(correct)
			_text(ci, str(ListenManager.get_letter(base).get("letter", "")), c + Vector2(0, -10), 150, Color(INK, 0.35 + 0.65 * _opened))
			if _opened >= 1.0:
				_text(ci, letter_text_full(correct), c, 170, INK)
		"missingh":
			for i in _word.size():
				var r := _cell_rect(i)
				var cell := StyleBoxFlat.new()
				cell.bg_color = Color(1, 1, 1, 0.9)
				cell.border_color = Color("C9B28A")
				cell.set_border_width_all(3)
				cell.set_corner_radius_all(14)
				ci.draw_style_box(cell, r)
				if i == _spot and _opened < 1.0:
					var base := ListenManager.base_id(_word[i])
					_text(ci, str(ListenManager.get_letter(base).get("letter", "")), r.get_center(), 110, INK, r.size.x)
					_dash_rect(ci, r.grow(-8.0), Color(0.9, 0.62, 0.15, 0.5 + 0.35 * sin(t * 4.0)))
				else:
					_text(ci, letter_text_full(_word[i]), r.get_center(), 110, INK, r.size.x)
		"selfread":
			_text(ci, letter_text_full(correct), c, 190, INK, BOARD.size.x - 80.0)
	if mode not in ["path", "stars"]:
		var y := BOARD.end.y - 26.0
		var x0 := BOARD.end.x - 60.0
		ci.draw_line(Vector2(x0, y), Vector2(x0 - 90.0, y), Color(0.6, 0.45, 0.25, 0.8), 5.0)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 104.0, y), Vector2(x0 - 86.0, y - 10.0), Vector2(x0 - 86.0, y + 10.0)]), Color(0.6, 0.45, 0.25, 0.8))


func letter_text_full(item_id: String) -> String:
	return str(ListenManager.get_letter(item_id).get("letter", ""))


## door / path / road: the answer shows on the board once it is found.
func _draw_listen(ci: Control, t: float, correct: String) -> void:
	var c := _word_center()
	match mode:
		"door":
			# A closed door with a keyhole; it swings open on the right answer.
			draw_sprite(ci, "Door", Vector2(c.x - 330.0, BOARD.end.y - 24.0), 158.0)
			var leaf := sprite("DoorLeaf")
			ci.draw_texture_rect(leaf, Rect2(Vector2(c.x - 374.0, BOARD.end.y - 192.0), Vector2(96.0 * maxf(0.12, 1.0 - 0.88 * _opened), 160.0)), false, Color.WHITE.darkened(0.25 * _opened))
			if _opened <= 0.0:
				_text(ci, "?", c + Vector2(60, 0), 110, Color(0.6, 0.45, 0.25, 0.55))
			if _opened > 0.0:
				_text(ci, letter_text_full(correct), c + Vector2(60, 0), 130, Color(INK, _opened), 520.0)
		"path":
			for k in 5:
				var p := Vector2(BOARD.position.x + 120.0 + 170.0 * float(k), BOARD.end.y - 70.0 - 20.0 * sin(float(k)))
				draw_sprite(ci, "Stone", p + Vector2(0, 26), 96.0, Color(0.72, 0.74, 0.95) if float(k) >= _opened * 5.0 or _opened <= 0.0 else Color(1.25, 1.12, 0.72))
				ci.draw_circle(p, 34.0, Color(1, 0.9, 0.5, 0.25 + 0.6 * _opened * float(k <= int(_opened * 5.0))))
			if _opened > 0.0:
				_text(ci, letter_text_full(correct), c + Vector2(0, -30), 110, Color("FFE27A", _opened), 520.0)
			else:
				for k in 9:
					ci.draw_circle(Vector2(BOARD.position.x + 80.0 + 100.0 * float(k), BOARD.position.y + 40.0 + 30.0 * fmod(float(k) * 1.7, 2.0)), 3.0 + sin(t * 3.0 + k), Color(1, 1, 0.8, 0.7))
		"road":
			for k in 3:
				var y := BOARD.position.y + 60.0 + 70.0 * float(k)
				ci.draw_line(Vector2(BOARD.position.x + 40.0, y + 35.0), Vector2(BOARD.end.x - 40.0, y + 35.0), Color(0.6, 0.6, 0.6, 0.5), 3.0)
			var car_x := lerpf(BOARD.end.x - 120.0, BOARD.position.x + 120.0, _opened)
			var car_y := BOARD.position.y + 80.0 + 70.0 * float(maxi(0, _lane) if _lane >= 0 else 1)
			draw_sprite(ci, "Rider", Vector2(car_x, car_y + 38.0), 112.0, Color(1.0, 0.50, 0.38))
			if _opened >= 1.0:
				_text(ci, letter_text_full(correct), c, 120, INK)


## stars: the opening above, its letters as stars joined right to left.
func _draw_stars(ci: Control, t: float) -> void:
	var goal := letter_text_full(_mq)
	_text(ci, goal, Vector2(BOARD.get_center().x, BOARD.position.y + 60.0), 70, Color("FFE27A"), 600.0)
	var n := _mq_letters.size()
	var pts: Array[Vector2] = []
	for i in n:
		var x := BOARD.end.x - 110.0 - (BOARD.size.x - 220.0) * float(i) / float(maxi(1, n - 1)) if n > 1 else BOARD.get_center().x
		pts.append(Vector2(x, BOARD.position.y + 170.0 + 26.0 * sin(float(i) * 1.7)))
	for i in range(1, mini(_mq_done, n)):
		ci.draw_line(pts[i - 1], pts[i], Color(1, 0.95, 0.6, 0.9), 4.0)
	for i in n:
		var lit := i < _mq_done
		var r := 30.0 + (4.0 * sin(t * 5.0) if i == _mq_done else 0.0)
		ci.draw_circle(pts[i], r, Color("FFD54A") if lit else Color(1, 1, 1, 0.18))
		if lit:
			_text(ci, str(ListenManager.get_letter(_mq_letters[i]).get("letter", "")), pts[i], 44, Color("1A1A40"), 56.0)


func _draw_mq_train(ci: Control, _t: float) -> void:
	_text(ci, letter_text_full(_mq), Vector2(BOARD.position.x + 160.0, BOARD.position.y + 70.0), 64, Color(INK, 0.85), 260.0)
	var x := BOARD.end.x - 75.0
	var rail := BOARD.position.y + 236.0
	for y: float in [rail - 4.0, rail + 3.0]:
		ci.draw_line(Vector2(BOARD.position.x + 60.0, y), Vector2(BOARD.end.x - 14.0, y), Color(0.55, 0.45, 0.36, 0.55), 3.0)
	draw_sprite(ci, "Engine", Vector2(x + 2.0, rail), 118.0)
	for i in _mq_done:
		var cx := BOARD.end.x - 200.0 - 130.0 * float(i)
		draw_sprite(ci, "Car%d" % (i % 6), Vector2(cx, rail), 116.0)
		_text(ci, str(ListenManager.get_letter(_mq_letters[i]).get("letter", "")), Vector2(cx, BOARD.position.y + 76.0), 80, INK, 120.0)


func _draw_mq_separate(ci: Control) -> void:
	var c := _word_center()
	if _joined >= 0.99:
		_text(ci, letter_text_full(_mq), c, 140, INK, BOARD.size.x - 80.0)
		return
	var n := _mq_letters.size()
	var step := minf(110.0 + (1.0 - _joined) * 120.0, (BOARD.size.x - 200.0) / float(maxi(1, n - 1)))
	for i in n:
		var x := c.x + (float(n - 1) * 0.5 - float(i)) * step
		_text(ci, str(ListenManager.get_letter(_mq_letters[i]).get("letter", "")), Vector2(x, c.y), 110, INK, 140.0)


func _restart() -> void:
	_mq = ""
	_mq_letters.clear()
	_mq_done = 0
	super._restart()
