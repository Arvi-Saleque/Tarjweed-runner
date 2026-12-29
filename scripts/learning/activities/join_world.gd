extends "res://scripts/learning/activities/place_activity.gd"
## World 2 workshop (হরফের বন্ধুত্ব): six hands-on games about letters that
## join, one script with a mode per game (activity_id picks it):
##
##   join      হরফের বন্ধুত্ব  drag the second letter next to the first: they
##                            hold hands (the font joins them); then pick how
##                            the letter looks inside the joined group.
##   morph     রূপ বদল       a word with one empty place: put the letter's
##                            right shape in (drag or tap); the plain letter
##                            turns into that shape.
##   jtrain    জোড়া হরফের ট্রেন  hitch the carriages right to left in the order
##                            the sign shows; the train reads as one group.
##   missing   হারানো হরফ     a joined group with a gap: hear the lost letter,
##                            put its shape in the gap.
##   separate  বিচ্ছিন্ন করো   rub the joined group apart on its raft, then
##                            find the letter you hear among the pieces.
##   bridge    সঠিক সেতু      which letter can hold the next one's hand?
##                            Only a joining letter crosses the bridge; ا د ذ
##                            ر ز و never join the next letter.
##
## Answers are World 2 items, a letter in one shape ("02_ba@initial", see
## ListenManager form items). Every shape on screen comes from the font's
## own Arabic joining of real letters and kashidas (never drawn by hand,
## never stretched), and words go right to left in logical order. The
## sound is always the letter's own approved recording. Hand slips (a drop
## in the wrong place) are counted apart from wrong answers (note_slip).

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const TRACK_Y := 0.22
const INK := Color("1E5128")
## The sign as it is reckoned and painted; it is shown a little smaller, under the
## mission's steps (see _seen), with the pill hanging on its lower edge.
const BOARD := Rect2(330, 128, 940, 270)
const SHOWN := 0.84
const SHOWN_AT := Vector2(405, 240)
const PRESETS := {"join": "yard", "morph": "lane", "jtrain": "station", "missing": "night",
	"separate": "valley", "bridge": "riverbank"}
const HELPERS: Array[String] = ["02_ba", "24_mim", "23_lam", "25_nun", "03_ta", "12_sin", "20_fa", "22_kaf"]

var mode: String = "join"


static func _seen(r: Rect2) -> Rect2:
	return Rect2(SHOWN_AT + (r.position - BOARD.position) * SHOWN, r.size * SHOWN)


static func _seen_at(p: Vector2) -> Vector2:
	return SHOWN_AT + (p - BOARD.position) * SHOWN


static func _reckoned(p: Vector2) -> Vector2:
	return BOARD.position + (p - SHOWN_AT) / SHOWN


## Painting on the sign goes on in its own measure.
static func _on_the_sign(ci: Control) -> void:
	ci.draw_set_transform(SHOWN_AT - BOARD.position * SHOWN, 0.0, Vector2.ONE * SHOWN)


func _pill_size() -> float:
	return 0.82


func _pill_hangs() -> bool:
	return true


func _pill_place(box: Vector2) -> Vector2:
	return Vector2(800.0 - box.x * 0.5, 456.0)


func _clear_top() -> float:
	return 536.0


func _item_size() -> Vector2:
	return Vector2(172, 172)


func _letter_spot() -> Vector2:
	return Vector2(86, 85)


## The joined group of this round (letter ids, reading order) and the place
## asked about (index into it).
var _word: Array[String] = []
var _spot: int = 0
## "act": the hands-on step comes first (answers wait); "pick": answering.
var _phase: String = "pick"
var _joined: float = 0.0          # 0 apart .. 1 joined (join, separate)
var _drag_at: Vector2 = Vector2.ZERO
var _filled: float = 0.0          # the gap filling in (morph, missing)
var _train_done: Array[String] = []   # jtrain: letters hitched so far
var _bridge_next: String = ""        # bridge: the letter on the far bank
var _crossed: float = 0.0
var _wobble: float = 0.0
## The book's own words to practise with (letter ids, reading order; set by
## the mission, see Curriculum.mission_words). Empty: groups are made up
## from the child's letters.
var word_bank: Array = []


func _ready() -> void:
	var presets := _presets()
	mode = activity_id if presets.has(activity_id) else str(presets.keys()[0])
	if game_title.is_empty():
		game_title = str(Curriculum.ACTIVITY_NAMES.get(mode, "হরফের বন্ধুত্ব"))
	if not mission_mode:
		rounds_total = 6
	skill = _skill_for_mode()
	_prepare_pool()
	super._ready()


## Modes this workshop knows -> their 3D place (StagePresets).
func _presets() -> Dictionary:
	return PRESETS


func _skill_for_mode() -> String:
	return Mastery.SKILL_VISUAL if mode in ["join", "morph", "bridge"] else Mastery.SKILL_AUDIO


func _prepare_pool() -> void:
	if _pool_is_letters():
		_pool_to_shapes()


## A book word with this letter in it (letters all different), [] if none.
func _bank_word_with(base: String, min_len: int = 2) -> Array[String]:
	var options: Array = []
	for word: Array in word_bank:
		var unique := {}
		for id in word:
			unique[str(id)] = true
		if word.size() >= min_len and unique.size() == word.size() and word.has(base):
			options.append(word)
	if options.is_empty():
		return []
	var out: Array[String] = []
	out.assign(options[randi() % options.size()])
	return out


## Outside a mission (or with plain letters) play with their start shapes.
func _pool_is_letters() -> bool:
	for id in pool_override:
		if id.contains("@"):
			return false
	return true


func _pool_to_shapes() -> void:
	var shapes: Array[String] = []
	var source: Array[String] = pool_override if not pool_override.is_empty() else HELPERS
	for id in source:
		var base := ListenManager.base_id(id)
		shapes.append(ListenManager.form_item(base, "initial" if ListenManager.is_connector(base) else "final"))
	pool_override = shapes


func _setup_stage() -> void:
	place = StagePresets.build(stage, str(_presets().get(mode, "yard")))
	_dress()


func _build_header() -> void:
	super._build_header()
	# (Doel's words fit beside the sign.)
	(func() -> void: _doel.call("set_bubble_width", 288.0)).call_deferred()
	if place == null:
		_scene3d = stage
		_seat_doel.call_deferred(stage, Vector2(140, 800), 3.2)


## The child looks on from the right; a train waits where one is needed.
func _dress() -> void:
	if place == null:
		return   # the maktab has the hero already
	# The sign is there from the start: the camera only drifts in a little behind it.
	# The picture lies lower, so that the things stand free under the sign.
	var foot: float = (stage.call("project", Vector3(0.0, 0.0, 4.2 if mode in ["jtrain", "mqtrain"] else 1.8)) as Vector2).y
	var view: Array = lowered(place.get("view"), maxf(0.0, 812.0 - foot))
	place.call("set_view", view[0], view[1], view[2])
	place.set("view_in", [(view[0] as Vector3) + Vector3(-0.9, -0.5, -1.2), (view[1] as Vector3) + Vector3(-0.6, 0.0, -0.5), view[2]])
	add_watcher((stage.call("ground_point", Vector2(1420, 760)) as Vector3), 1.2, -0.45)
	if mode in ["jtrain", "mqtrain"]:
		place.call("part", "engine", place.call("plain"), Vector3(5.6, 0.22, 0.0), place, "res://assets/premium/train/")
		for one: Array in [["wheel_big", -0.051, 0.194], ["wheel_big", -0.467, 0.194], ["wheel_big", -0.883, 0.194], ["wheel_small", 0.716, 0.134], ["wheel_small", 0.294, 0.134]]:
			place.call("part", one[0], place.call("plain"), Vector3(5.6 + float(one[1]), 0.22 + float(one[2]), 0.0), place, "res://assets/premium/train/")


# =============================================================================
# Questions
# =============================================================================

func _make_question(count: int) -> Dictionary:
	_phase = "pick"
	_joined = 0.0
	_filled = 0.0
	_crossed = 0.0
	match mode:
		"jtrain":
			return _q_train(count)
		"separate":
			return _q_separate()
		"bridge":
			return _q_bridge()
		_:
			return _q_place(count)


## join / morph / missing: a group where one letter (the answer's letter)
## sits in the answer's shape.
func _q_place(count: int) -> Dictionary:
	var correct_id := _pick_correct()
	var base := ListenManager.base_id(correct_id)
	var form := ListenManager.form_of(correct_id)
	_build_word_around(base, form)
	if mode == "join" and not word_bank.is_empty():
		# The book's own pair with this letter in the same place, if any.
		for word: Array in word_bank:
			if word.size() == 2 and str(word[0 if form == "initial" else 1]) == base and form in ["initial", "final"]:
				_word.assign(word)
				_spot = 0 if form == "initial" else 1
				break
	var choices: Array[String] = [correct_id]
	if mode == "missing":
		# By ear: the same shape of other letters (look-alikes first).
		for other in Mastery.confusable(correct_id) + _same_shape_others(form):
			if choices.size() >= count:
				break
			if _fits_choice(other, choices):
				choices.append(other)
	else:
		# By look: the letter's own other shapes (and its plain look).
		for f in ["initial", "medial", "final", "isolated"]:
			var id := ListenManager.form_item(base, f)
			if choices.size() >= maxi(3, count) or id == correct_id:
				continue
			if not ListenManager.get_letter(id).is_empty() and _fits_choice(id, choices, false):
				choices.append(id)
	choices.shuffle()
	if mode == "join":
		_phase = "act"
	return {"correct": correct_id, "choices": choices}


## A short group in which `base` takes shape `form`: [helper, base] for an
## end shape, [base, helper] for a start, [helper, base, helper] for a middle.
func _build_word_around(base: String, form: String) -> void:
	var before := _helper([base])
	var after := _helper([base, before])
	match form:
		"initial":
			_word = [base, after]
			_spot = 0
		"medial":
			_word = [before, base, after]
			_spot = 1
		"final":
			_word = [before, base]
			_spot = 1
		_:
			_word = [base]
			_spot = 0


## A joining letter the child knows (from the pool, else a first letter).
func _helper(not_these: Array) -> String:
	var options: Array[String] = []
	for id in _pool:
		var b := ListenManager.base_id(id)
		if ListenManager.is_connector(b) and not not_these.has(b) and not options.has(b):
			options.append(b)
	if options.is_empty():
		for b in HELPERS:
			if not not_these.has(b):
				options.append(b)
	return options[randi() % options.size()]


func _same_shape_others(form: String) -> Array[String]:
	var out: Array[String] = []
	for id in _pool:
		var other := ListenManager.form_item(ListenManager.base_id(id), form)
		if not ListenManager.get_letter(other).is_empty() and not out.has(other):
			out.append(other)
	for b in HELPERS:
		var other := ListenManager.form_item(b, form)
		if not out.has(other):
			out.append(other)
	return out


## jtrain: a group of 2-3 different letters, one carriage per round in
## reading order (right to left); the answer is the next letter's shape.
func _q_train(count: int) -> Dictionary:
	if _word.is_empty() or _train_done.size() >= _word.size():
		_new_train_word()
	var forms := ListenManager.forms_in_word(_word)
	_spot = _train_done.size()
	var correct_id := ListenManager.form_item(_word[_spot], forms[_spot])
	var choices: Array[String] = [correct_id]
	for i in range(_spot + 1, _word.size()):
		var id := ListenManager.form_item(_word[i], forms[i])
		if _fits_choice(id, choices):
			choices.append(id)
	for other in _same_shape_others(forms[_spot]):
		if choices.size() >= mini(count, 3):
			break
		if _fits_choice(other, choices):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _new_train_word() -> void:
	_train_done.clear()
	var first := ListenManager.base_id(_pick_correct())
	var from_book := _bank_word_with(first)
	if not from_book.is_empty():
		_word = from_book
		return
	if not ListenManager.is_connector(first):
		_word = [_helper([first]), first]
	else:
		_word = [first, _helper([first])]
		if _pool.size() >= 3 and randf() < 0.5:
			var third := ""
			for id in _pool:
				var b := ListenManager.base_id(id)
				if not _word.has(b):
					third = b
					break
			if not third.is_empty() and ListenManager.is_connector(_word[1]):
				_word.append(third)


## separate: a group of 3 different letters; after it comes apart, the
## answer is the piece (in its shape there) of the letter heard.
func _q_separate() -> Dictionary:
	var correct_seed := _pick_correct()
	var base := ListenManager.base_id(correct_seed)
	# [joining letter, the asked letter, another letter]: the asked letter
	# always holds a hand on its right, so its shape shows.
	var first := _helper([base])
	var last := _helper([base, first])
	_word = [first, base, last]
	_spot = 1
	var from_book := _bank_word_with(base, 3)
	if not from_book.is_empty():
		_word = from_book
		_spot = _word.find(base)
	var forms := ListenManager.forms_in_word(_word)
	var correct_id := ListenManager.form_item(base, forms[_spot])
	var choices: Array[String] = []
	for i in _word.size():
		choices.append(ListenManager.form_item(_word[i], forms[i]))
	_phase = "act"
	return {"correct": correct_id, "choices": choices}


## bridge: one joining letter and two that never join the next letter.
func _q_bridge() -> Dictionary:
	var correct_seed := _pick_correct()
	var base := ListenManager.base_id(correct_seed)
	if not ListenManager.is_connector(base):
		base = _helper([])
	_bridge_next = _helper([base])
	var correct_id := ListenManager.form_item(base, "initial")
	var loners: Array[String] = ListenManager.NON_CONNECTORS.duplicate()
	loners.shuffle()
	var choices: Array[String] = [correct_id, loners[0], loners[1]]
	choices.shuffle()
	_word = [base, _bridge_next]
	_spot = 0
	return {"correct": correct_id, "choices": choices}


## What a bubble shows: the bridge asks about the plain letters themselves.
func letter_text(letter_id: String) -> String:
	if mode == "bridge":
		return str(ListenManager.get_letter(ListenManager.base_id(letter_id)).get("letter", ""))
	return super.letter_text(letter_id)


# =============================================================================
# Rounds
# =============================================================================

func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	drag_target = Rect2()
	if _phase == "act":
		_show_answers(false)
		match mode:
			"join":
				_arm_join.call_deferred()
			"separate":
				_arm_separate.call_deferred()
	else:
		_arm_drop()


func _show_answers(on: bool) -> void:
	for item in _items:
		if is_instance_valid(item):
			item.visible = on
			if on:
				item.scale = Vector2(0.5, 0.5)
				create_tween().tween_property(item, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The answers can be dragged where they belong (or just tapped).
func _arm_drop() -> void:
	var target := _drop_rect()
	if target.has_area():
		target = _seen(target)
		drag_target = target
		for i in _items.size():
			var item := _items[i]
			if not item.gui_input.is_connected(_on_item_gui):
				item.gui_input.connect(_on_item_gui.bind(i))


func _drop_rect() -> Rect2:
	match mode:
		"morph", "missing":
			return _gap_rect()
		"jtrain":
			return _hook_rect()
		"bridge":
			return Rect2(BOARD.position + Vector2(40, 60), Vector2(300, 170))
	return Rect2()


## join: the letter on the left is dragged over to hold the first one's hand.
func _arm_join() -> void:
	if _round_locked or not is_inside_tree():
		return
	var from := _word_center() + Vector2(-360, 30)
	var to := Rect2(_word_center() + Vector2(-150, -70), Vector2(160, 140))
	_drag_at = from
	gesture.call("start_drag", _seen_at(from), _seen(to), _on_joined, func(p: Vector2) -> void: _drag_at = _reckoned(p), "grab", Color("F2C94C"))
	_doel.call("say", "order_rtl", "", 2.6)


func _on_joined() -> void:
	var tween := create_tween()
	tween.tween_property(self, "_joined", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_doel.call("say", "join_done", "", 1.8)
		sparkle(Vector3(0, 2.5, 0))
		_phase = "pick"
		_show_answers(true)
		_say_current())


## separate: rub the joined group to loosen it; the pieces drift apart and
## become the answers.
func _arm_separate() -> void:
	if _round_locked or not is_inside_tree():
		return
	_joined = 1.0
	gesture.call("start_rub", _seen(BOARD.grow(-40)), _on_separated, func(f: float) -> void: _joined = 1.0 - 0.6 * f, 700.0)


func _on_separated() -> void:
	var tween := create_tween()
	tween.tween_property(self, "_joined", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_phase = "pick"
		_show_answers(true)
		_say_current())


func _say_current() -> void:
	if mode == "bridge":
		# The question is about joining, not a sound: no letter is played.
		_name_hint.visible = false
		_sound_at = _clock
		_doel.call("say", "act_bridge", "", 3.0)
		return
	if _phase == "act":
		_name_hint.visible = false
		return
	super._say_current()


func _choice_control(letter_id: String) -> Control:
	if _phase == "act":
		return null
	var index := _item_ids.find(letter_id)
	return _items[index] if index >= 0 else null


func _on_right(index: int) -> void:
	_release_bubble(index, _items[index].position + Vector2(0, -40), 0.4)
	var tween := create_tween()
	match mode:
		"morph", "missing":
			tween.tween_property(self, "_filled", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
		"jtrain":
			_train_done.append(_word[_spot])
			tween.tween_interval(0.5)
		"bridge":
			tween.tween_property(self, "_crossed", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(func() -> void: _doel.call("say", "join_done", "", 1.6))
		_:
			tween.tween_interval(0.4)
	_thing_joy(index)
	tween.tween_interval(0.9 if mode != "jtrain" or _train_done.size() >= _word.size() else 0.3)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	if mode == "bridge":
		# A letter that never joins the next one: the plank wobbles.
		_wobble = 1.0
		create_tween().tween_property(self, "_wobble", 0.0, 0.8)
		_doel.call("say", "nojoin", "", 3.2)


func _avoid_rects() -> Array[Rect2]:
	var out := super._avoid_rects()
	out.append(_seen(BOARD.grow(38.0)))
	return out


# =============================================================================
# Things in the 3D place (the bubbles float over them)
# =============================================================================

func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var span := 3.4 if count <= 3 else 4.4
	var x := lerpf(-span, span, float(index) / float(maxi(1, count - 1))) if count > 1 else 0.0
	var at := Vector3(x, 0.0, 1.4)
	var thing: Node3D
	match mode:
		"jtrain":
			thing = _carriage(index, Vector3(x, TRACK_Y, 4.2))
		"missing":
			thing = place.call("put", "letter_jar", at, 1.55)
		"separate":
			thing = place.call("put", "card_stand", at, 1.35)
		"bridge":
			thing = place.call("put", "step_stone", Vector3(x, 0.0, 2.6), 1.0, float(index))
		_:
			thing = place.call("put", "fruit_basket", at, 1.3)
	if thing and mode != "jtrain":
		place.call("shade", thing, 1.9)
		stage.call("bob", thing, 0.05, 1.2 + 0.2 * float(index), float(index))
	return thing


## A carriage on the side track; which one brings which letter changes every round.
func _carriage(index: int, at: Vector3) -> Node3D:
	var car := Node3D.new()
	car.position = at
	stage.world.add_child(car)
	place.call("put", ["car_coach_red", "car_mango", "car_coach_blue", "car_flowers", "car_summer", "car_pots"][(index + _round * 2) % 6], Vector3.ZERO, 1.0, 0.0, car)
	for x: float in [-0.42, 0.42]:
		place.call("part", "wheel_small", place.call("plain"), Vector3(x, 0.134, 0.0), car, "res://assets/premium/train/")
	return car


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.6, 0) if mode != "jtrain" else Vector3(0, 1.72, 0)


func _bubble_root(_index: int) -> Vector3:
	return Vector3(0.0, 0.6, 0.0)


## What the answer's thing does: it hops, its lid or door opens (see the subclass).
func _thing_joy(index: int) -> void:
	var thing := _things[index] if index < _things.size() else null
	if thing == null or not is_instance_valid(thing):
		return
	stage.call("unbob", thing)
	var y := thing.position.y
	var hop := create_tween()
	hop.tween_property(thing, "position:y", y + 0.45, 0.18).set_ease(Tween.EASE_OUT)
	hop.tween_property(thing, "position:y", y, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	cheer(thing.position + Vector3(0.0, 0.8, 0.3), 20)


# =============================================================================
# The sign board: the joined group, its gap, the train, the bridge
# =============================================================================

func _word_center() -> Vector2:
	return BOARD.get_center() + Vector2(0, 10)


func _gap_rect() -> Rect2:
	var c := _word_center()
	return Rect2(c - Vector2(80, 75), Vector2(160, 150))


func _hook_rect() -> Rect2:
	# Carriages join on the left of the ones already hitched (right to left).
	var x := BOARD.end.x - 150.0 - 150.0 * float(_train_done.size())
	return Rect2(Vector2(x - 75.0, BOARD.position.y + 70.0), Vector2(150, 150))


func _draw_backdrop(ci: Control, t: float) -> void:
	if _current.is_empty() or _word.is_empty():
		return
	_on_the_sign(ci)
	draw_sign(ci, BOARD, false)
	match mode:
		"join":
			_draw_join(ci, t)
		"morph", "missing":
			_draw_gap(ci, t)
		"jtrain":
			_draw_train(ci, t)
		"separate":
			_draw_separate(ci, t)
		"bridge":
			_draw_bridge(ci, t)
	# Which way to read: a small arrow from the right.
	var y := BOARD.end.y - 26.0
	var x0 := BOARD.end.x - 60.0
	ci.draw_line(Vector2(x0, y), Vector2(x0 - 90.0, y), Color(0.6, 0.45, 0.25, 0.8), 5.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 104.0, y), Vector2(x0 - 86.0, y - 10.0), Vector2(x0 - 86.0, y + 10.0)]), Color(0.6, 0.45, 0.25, 0.8))


## Kept while the game runs: a picture nobody holds is gone before it is drawn.
static func sprite(what: String) -> Texture2D:
	if not MaktabStage.sprites.has(what):
		MaktabStage.sprites[what] = load("res://assets/premium/games/S_%s.png" % what)
	return MaktabStage.sprites[what]


## A little picture of one of the game's models on the sign, standing at foot.
static func draw_sprite(ci: CanvasItem, what: String, foot: Vector2, wide: float, tint: Color = Color.WHITE) -> void:
	var picture := sprite(what)
	var tall := wide * picture.get_height() / picture.get_width()
	ci.draw_texture_rect(picture, Rect2(foot - Vector2(wide * 0.5, tall), Vector2(wide, tall)), false, tint)


## The painted wooden sign all these games are played on (tools/blender/games/sign.py).
static func draw_sign(ci: CanvasItem, r: Rect2, dark: bool) -> void:
	ci.draw_texture_rect(preload("res://assets/premium/games/T_SignNight.png") if dark else preload("res://assets/premium/games/T_Sign.png"), Rect2(r.position - Vector2(34, 42), r.size + Vector2(68, 72)), false)


func _font() -> Font:
	return UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font


## Arabic text centred on a point, scaled evenly to fit `max_w`.
func _text(ci: CanvasItem, text: String, center: Vector2, size: int, color: Color, max_w: float = 800.0) -> float:
	var font := _font()
	var fs := size
	var ts := font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	if ts.x > max_w:
		fs = int(float(fs) * max_w / ts.x)
		ts = font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	ci.draw_string(font, center + Vector2(-ts.x * 0.5, font.get_ascent(fs) - ts.y * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
	return ts.x


func _draw_join(ci: Control, t: float) -> void:
	var c := _word_center()
	if _joined >= 1.0:
		_text(ci, ListenManager.joined_text(_word), c, 150, INK)
		return
	# Apart: the first letter (right) waits, the second comes from the left.
	var first := str(ListenManager.get_letter(_word[0]).get("letter", ""))
	var right_at := c + Vector2(110, 0)
	var left_from := _drag_at if gesture.get("active") else c + Vector2(-360, 30)
	var left_at := left_from.lerp(c + Vector2(-110, 0), _joined)
	var alpha := 1.0 - _joined
	_text(ci, first, right_at.lerp(c, _joined), 140, Color(INK, alpha))
	var rest: Array[String] = []
	for i in range(1, _word.size()):
		rest.append(_word[i])
	_text(ci, ListenManager.joined_text(rest), left_at, 140, Color(INK, alpha))
	if _joined > 0.0:
		_text(ci, ListenManager.joined_text(_word), c, 150, Color(INK, _joined))
	# A dashed place where the second letter will hold hands.
	if gesture.get("active"):
		var r := Rect2(c + Vector2(-190, -70), Vector2(160, 140))
		_dash_rect(ci, r, Color(0.85, 0.6, 0.2, 0.6 + 0.3 * sin(t * 4.0)))


## A group with the asked letter missing: the parts before and after keep
## their joining strokes (kashidas) towards the gap.
func _draw_gap(ci: Control, t: float) -> void:
	var gap := _gap_rect()
	var forms := ListenManager.forms_in_word(_word)
	var before: Array[String] = []
	var after: Array[String] = []
	for i in _word.size():
		if i < _spot:
			before.append(_word[i])
		elif i > _spot:
			after.append(_word[i])
	var font := _font()
	var fs := 130
	var tw := ListenManager.TATWEEL
	if _filled >= 1.0:
		_text(ci, ListenManager.joined_text(_word), gap.get_center(), 150, INK)
		return
	if not before.is_empty():
		var right_text := ListenManager.joined_text(before) + (tw if ListenManager.is_connector(before[before.size() - 1]) else "")
		ci.draw_string(font, Vector2(gap.end.x + 6.0, gap.get_center().y + font.get_ascent(fs) * 0.5 - 20.0), right_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	if not after.is_empty():
		var left_text := (tw if ListenManager.is_connector(_word[_spot]) else "") + ListenManager.joined_text(after)
		var w2 := font.get_string_size(Lang.t(left_text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		ci.draw_string(font, Vector2(gap.position.x - 6.0 - w2, gap.get_center().y + font.get_ascent(fs) * 0.5 - 20.0), left_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	# The gap: a glowing dashed box; morph shows the plain letter above it,
	# turning into its shape as it drops in.
	_dash_rect(ci, gap, Color(0.9, 0.62, 0.15, 0.55 + 0.35 * sin(t * 4.0)))
	if _filled > 0.0:
		var shaped := str(ListenManager.get_letter(ListenManager.form_item(_word[_spot], forms[_spot])).get("letter", ""))
		_text(ci, shaped, gap.get_center(), 120, Color(INK, _filled), gap.size.x * 1.4)
	if mode == "morph":
		var plain := str(ListenManager.get_letter(_word[_spot]).get("letter", ""))
		_text(ci, plain, Vector2(gap.get_center().x, BOARD.position.y + 40.0), 64, Color(INK, 0.8 * (1.0 - _filled)))


func _draw_train(ci: Control, t: float) -> void:
	var forms := ListenManager.forms_in_word(_word)
	# The sign: the whole group, small, as the goal.
	_text(ci, ListenManager.joined_text(_word), Vector2(BOARD.position.x + 140.0, BOARD.position.y + 70.0), 70, Color(INK, 0.85), 220.0)
	# Hitched so far, from the engine on the right.
	var x := BOARD.end.x - 75.0
	var rail := BOARD.position.y + 236.0
	for y: float in [rail - 4.0, rail + 3.0]:
		ci.draw_line(Vector2(BOARD.position.x + 60.0, y), Vector2(BOARD.end.x - 14.0, y), Color(0.55, 0.45, 0.36, 0.55), 3.0)
	draw_sprite(ci, "Engine", Vector2(x + 2.0, rail), 118.0)
	for i in _train_done.size():
		var cx := BOARD.end.x - 225.0 - 150.0 * float(i)
		draw_sprite(ci, "Car%d" % (i % 6), Vector2(cx, rail), 132.0)
		var shaped := str(ListenManager.get_letter(ListenManager.form_item(_word[i], forms[i])).get("letter", ""))
		_text(ci, shaped, Vector2(cx, BOARD.position.y + 70.0), 90, INK, 140.0)
	if _train_done.size() < _word.size() and not _round_locked:
		_dash_rect(ci, _hook_rect(), Color(0.9, 0.62, 0.15, 0.5 + 0.35 * sin(t * 4.0)))


func _draw_separate(ci: Control, _t: float) -> void:
	var c := _word_center()
	var forms := ListenManager.forms_in_word(_word)
	if _joined >= 0.99:
		_text(ci, ListenManager.joined_text(_word), c, 150, INK)
		return
	# Coming apart: each letter keeps the shape it had in the group and the
	# pieces drift apart, the first one to the right.
	var spread := (1.0 - _joined) * 260.0
	var n := _word.size()
	for i in n:
		var shaped := str(ListenManager.get_letter(ListenManager.form_item(_word[i], forms[i])).get("letter", ""))
		var x := c.x + (float(n - 1) * 0.5 - float(i)) * (90.0 + spread * 0.9)
		_text(ci, shaped, Vector2(x, c.y), 120, INK, 220.0)
	if _joined > 0.4:
		_text(ci, ListenManager.joined_text(_word), c, 150, Color(INK, (_joined - 0.4) / 0.6))


func _draw_bridge(ci: Control, t: float) -> void:
	# Left: the letter on the far bank. Middle: a plank bridge. When a
	# joining letter crosses, the two stand joined.
	var next_glyph := str(ListenManager.get_letter(_bridge_next).get("letter", ""))
	var bank := Vector2(BOARD.position.x + 190.0, _word_center().y)
	var plank_y := _word_center().y + 50.0 + 8.0 * sin(t * 30.0) * _wobble
	draw_sprite(ci, "Bridge", Vector2(BOARD.position.x + 540.0, plank_y + 52.0), 300.0)
	if _crossed >= 1.0:
		_text(ci, ListenManager.joined_text(_word), bank + Vector2(10, 0), 130, INK, 290.0)
	else:
		_text(ci, next_glyph, bank, 130, INK)
		_text(ci, "?", Vector2(BOARD.end.x - 190.0, bank.y), 90, Color(0.6, 0.45, 0.25, 0.7))


func _dash_rect(ci: CanvasItem, r: Rect2, color: Color) -> void:
	var pts := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for k in 4:
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		var length := a.distance_to(b)
		var steps := int(length / 22.0)
		for s in steps:
			if s % 2 == 0:
				ci.draw_line(a.lerp(b, float(s) / float(steps)), a.lerp(b, float(s + 1) / float(steps)), color, 5.0)


func _restart() -> void:
	_word.clear()
	_train_done.clear()
	super._restart()
