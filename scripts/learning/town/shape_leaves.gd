extends "res://scripts/learning/town/shape_game.gd"
## হারানো পাতা (2.1) - the wind has carried the leaves of the book over the harbour: one hangs at the stall, one lies on the boxes, one at the
## gate, one flies over the water. Doel asks for a face by its room; the leaf that is touched flies back into the book. After every leaf
## the wind plays with the others once more, so a place is never an answer.

const PAPER := preload("res://assets/premium/ui/play/T_PaperBed.webp")
## Where leaves lie: the point in the harbour, and how the leaf leans.
const SPOTS := {
	"port": [[Vector3(-5.9, 3.0, 1.0), 0.06], [Vector3(-3.2, 2.05, 0.4), -0.08], [Vector3(0.3, 2.15, 0.2), 0.05], [Vector3(3.5, 1.9, 1.2), -0.05], [Vector3(6.9, 3.1, 0.0), 0.08], [Vector3(-1.3, 0.75, 2.4), -0.10]],
}
const LEAF := Vector2(190, 164)
const BOOK_SMALL := Rect2(490, 664, 620, 226)

var _leaves: Array[Tile] = []
var _slots: Array[Tile] = []
var _asked: Array[String] = []
var _got: Array[String] = []
var _t := 0.0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "হারানো পাতা"
	super._ready()
	for letter in letters:
		_asked.append_array(all_forms(letter))
	_asked = _asked.slice(0, 6)
	_asked.shuffle()
	rounds_total = _asked.size()


func _build_board() -> void:
	add_picture(BOOK, BOOK_SMALL)
	var wide := minf(132.0, (BOOK_SMALL.size.x - 60.0) / all_forms(letters[0]).size())
	for i in maxi(4, mini(6, letters.size() * 4)):
		var slot := new_tile("", Vector2(BOOK_SMALL.get_center().x + (1.5 - i) * wide, BOOK_SMALL.get_center().y - 4.0), 118.0, CHIP)
		slot.still = true
		slot.modulate.a = 0.7
		_slots.append(slot)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = true
	clear(_leaves)
	var item := str(question["correct"])
	_retask({"isolated": "একা থাকার পাতাটা ছোঁও", "initial": "শুরুর পাতাটা ছোঁও", "medial": "মাঝের পাতাটা ছোঁও", "final": "শেষের পাতাটা ছোঁও"}[ListenManager.form_of(item)])
	var items: Array[String] = [item]
	for one in all_forms(ListenManager.base_id(item)):   # (also the ones already found: the child has to look)
		if one != item:
			items.append(one)
	var strange := others.filter(func(id: String) -> bool: return ListenManager.base_id(id) != ListenManager.base_id(item))
	strange.shuffle()
	for one: String in strange:
		if items.size() < 6 and _fits_choice(one, items, false):
			items.append(one)
	items.shuffle()
	var spots: Array = (SPOTS[area if SPOTS.has(area) else "port"] as Array).duplicate()
	spots.shuffle()
	AudioManager.play_ui_sound(AudioManager.ui_open)
	for i in items.size():
		var leaf := Tile.new().setup(PAPER, LEAF)
		var at := (stage.call("project", spots[i][0]) as Vector2)
		leaf.put(at)
		letter_on(leaf, items[i])
		leaf.set_meta("lean", spots[i][1])
		leaf.set_meta("beat", i * 1.7)
		leaf.pressed.connect(_on_leaf.bind(leaf))
		board.add_child(leaf)
		_leaves.append(leaf)
		# Out of the book, once round, and down onto its place.
		var from := BOOK_SMALL.get_center() - LEAF * 0.5
		leaf.position = from
		leaf.scale = Vector2.ONE * 0.2
		var fly := leaf.create_tween()      # (it ends with its leaf)
		fly.tween_interval(0.05 * i)
		fly.tween_method(func(f: float) -> void:
			leaf.position = from.lerp(leaf.home, f) + Vector2(sin(f * TAU) * 120.0, -sin(f * PI) * 130.0)
			leaf.rotation = sin(f * TAU) * 0.6 * (1.0 - f)
			leaf.scale = Vector2.ONE * lerpf(0.2, 1.0, minf(1.0, f * 1.6)), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var ready_ := create_tween()
	ready_.tween_interval(1.5)
	ready_.tween_callback(func() -> void:
		_busy = false
		_round_started = _clock)


func _ask_again() -> void:
	if _round == 1 and not _round_missed and _got.is_empty() and _clock - _round_started < 1.0:
		_doel.call("say", "sh_leaves", "", 3.2)
		_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(str(_current["correct"]))], "", 2.4)
		return
	ask(ROOM_ASKS[ListenManager.form_of(str(_current.get("correct", "")))], str(_current.get("correct", "")), 2.6)


func _on_leaf(leaf: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if leaf.item != item:
		mark(item, false, leaf.item)
		leaf.shake()
		if ListenManager.base_id(leaf.item) != ListenManager.base_id(item):
			name_it(leaf.item)
		else:
			_doel.call("say", "sh_look_arm", "", 2.8)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	leaf.still = true
	leaf.move_to_front()
	var slot := _slots[mini(_got.size(), _slots.size() - 1)]
	_got.append(item)
	var home := create_tween()
	home.tween_property(leaf, "position", slot.middle() - leaf.size * 0.5, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	home.parallel().tween_property(leaf, "scale", Vector2.ONE * 0.42, 0.7)
	home.tween_callback(func() -> void:
		leaf.visible = false
		letter_on(slot, item)
		slot.modulate.a = 1.0
		slot.hop()
		joy(slot.middle()))
	home.tween_interval(1.5)
	home.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _busy or _round_locked:
		return
	for leaf in _leaves:
		leaf.rotation = float(leaf.get_meta("lean")) + 0.05 * sin(_t * 1.9 + float(leaf.get_meta("beat")))


func _choice_control(item: String) -> Control:
	for leaf in _leaves:
		if leaf.item == item:
			return leaf
	return null


func right_move() -> Array:
	var leaf := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", leaf.middle(), Vector2.ZERO] if leaf and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
