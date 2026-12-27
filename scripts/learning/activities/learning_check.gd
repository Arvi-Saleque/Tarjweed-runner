extends "res://scripts/learning/activities/tap_activity.gd"
## শেখার যাচাই (the learning check) - the last step of a mission, done by
## the child alone: no help from Doel, no clock. Two kinds of question,
## mixed:
##   listen - a letter is said; find it (Mastery skill "audio")
##   look   - a letter is shown on top; find the same shape among
##            look-alikes, without a sound (skill "visual")
##   dots   - Doel asks for a letter by its dots ("two dots above"); only in levels that say so (dot_asks)
## A miss is still gentle (the letter is said again, the child tries again),
## but only the first try counts.
##
## The place is the lesson's own: large cards between the imam and the child, who
## both take part in what happens and never look at one card more than another.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
## Where the answers lie, and the shape to look for.
const HEAR_TABLE := Rect2(352, 326, 896, 410)
const LOOK_TABLE := Rect2(352, 552, 896, 270)
const TARGET := Rect2(672, 322, 256, 200)

## What was mixed up here, each pair once: [the letter asked for, the one touched].
var mixed: Array = []
## The last questions of a level about dots: [Doel's line, the right letter, the others...].
var dot_asks: Array = []
var _dot_ask: Array = []
var _kind_now: String = "listen"
var _right_first: int = 0
var _target_card: Control
var _target_label: Label
var _places: Array[Rect2] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "নিজে নিজে"
	assessment = true
	super._ready()


func _build_scene() -> void:
	super._build_scene()
	_place_stage("maktab_near")
	_target_card = Control.new()
	_target_card.name = "Target"
	_target_card.position = TARGET.position
	_target_card.size = TARGET.size
	_target_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_card.add_child(Kit.patch("panel", TARGET.size + Vector2(30, 34), Vector2(-15, -12)))
	_root.add_child(_target_card)


func _build_header() -> void:
	super._build_header()
	_name_hint.position.y = 752.0
	var room := MaktabStage.of(_scene3d)
	room.call("seat_doel")
	_doel3d = room.get("doel")


func _layout() -> void:
	super._layout()
	_place_words.call_deferred()


## Doel's words stand over her, at the free wall (as in the lesson).
func _place_words() -> void:
	if not is_inside_tree():
		return
	var at: Vector2 = MaktabStage.of(_scene3d).call("doel_spot")
	_doel.call("set_home", at)
	_doel.set("bubble_offset", Vector2(22.0 - spare.x, 222.0) - at)
	_doel.call("set_bubble_width", 270.0)


func _make_question(count: int) -> Dictionary:
	if not dot_asks.is_empty() and rounds_total - _round < dot_asks.size():
		_kind_now = "dots"
		skill = Mastery.SKILL_VISUAL
		_dot_ask = dot_asks.pop_front()
		var those: Array[String] = []
		those.assign(_dot_ask.slice(1))
		those.shuffle()
		return {"correct": str(_dot_ask[1]), "choices": those}
	# Every other question looks instead of listens (the first one listens).
	_kind_now = "look" if _round % 2 == 0 else "listen"
	skill = Mastery.SKILL_VISUAL if _kind_now == "look" else Mastery.SKILL_AUDIO
	var correct_id := _pick_correct()
	var choices: Array[String] = [correct_id]
	var alike := Mastery.confusable(correct_id)
	var by_sound := _kind_now == "listen"
	for other in alike:
		if choices.size() >= count:
			break
		if _fits_choice(other, choices, by_sound) and ((_kind_now == "look" and not known_only) or _pool.has(other)):
			choices.append(other)
	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for other in others:
		if choices.size() >= count:
			break
		if _fits_choice(other, choices, by_sound):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _start_round(question: Dictionary) -> void:
	var looks := _kind_now == "look"
	var correct := str(question.get("correct", ""))
	var choices: Array = question.get("choices", [])
	var shape: float = {"word": 1.30, "muqattaat": 1.10}.get(ListenManager.item_kind(correct), LessonPage.SHAPE)
	_places = LessonPage.layout(choices.size(), shape, LOOK_TABLE if looks else HEAR_TABLE)
	super._start_round(question)
	for i in _items.size():
		_arts[i].set_process(false)   # nothing on a card moves
		_dress(i, "card")
	if _target_label:
		_target_label.queue_free()
		_target_label = null
	_target_card.visible = looks
	if looks:
		_target_label = make_letter(letter_text(correct), TARGET.size * 0.5, TARGET.size * Vector2(0.72, 0.76))
		_target_card.add_child(_target_label)
	_retask("এমনটা আর কোথায়?" if looks else ("নুকতা দেখে ছোঁও" if _kind_now == "dots" else "শুনে ঠিকটা ছোঁও"))
	_again.call("mute", looks)


## The card under a letter: "card", or the mint one.
func _dress(index: int, look: String) -> void:
	var item := _items[index]
	var old := item.get_node_or_null("Card")
	if old:
		old.free()
	var card := Kit.patch(look, item.size + Vector2(24, 24), Vector2(-12, -8))
	card.name = "Card"
	item.add_child(card)
	item.move_child(card, 0)


func _say_current() -> void:
	if _kind_now == "look":
		_name_hint.visible = false
		return
	if _kind_now == "dots":   # (the letter's name would be the answer)
		_name_hint.visible = false
		_doel.call("say_next", str(_dot_ask[0]), "", 3.0)
		return
	super._say_current()


## ("আরেকবার শোনো" makes no sense where nothing was said.)
func _miss_line() -> String:
	return "try_again_2" if _kind_now != "listen" else super._miss_line()


func _item_size() -> Vector2:
	return _places[0].size


func _item_positions(_count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for place in _places:
		out.append(place.position)
	return out


func _letter_room() -> Vector2:
	return _item_size() * Vector2(0.76, 0.70)


## A first tap before the sound could finish proves nothing: it is not
## counted as right, and (at most twice) one more question is added so the
## child still gets a fair check.
var _extra: int = 0


func _answer(letter_id: String) -> bool:
	var first := not _round_missed
	var quick := first and _kind_now == "listen" and _clock - _sound_at < QUICK_TAP
	var correct := str(_current.get("correct", ""))
	var right := super._answer(letter_id)
	if right and first and not quick:
		_right_first += 1
	elif right and quick and _extra < 2:
		_extra += 1
		rounds_total += 1
	elif not right and not mixed.has([correct, letter_id]) and not mixed.has([letter_id, correct]):
		mixed.append([correct, letter_id])
	return right


func _finish() -> void:
	_mistakes = rounds_total - _right_first
	super._finish()


## The share of first tries right (0..1), read by the mission.
func accuracy() -> float:
	return float(_right_first) / float(maxi(1, rounds_total))


## The card turns mint with a tick, small golden stars fly, and everybody is glad.
func _on_right(index: int) -> void:
	var item := _items[index]
	_dress(index, "card_on")
	var tick: Control = Kit.RoundButton.new().setup("green", 66.0, "s_check", 0.74)
	tick.name = "Tick"
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tick.position = Vector2(item.size.x - 52.0, -14.0)
	item.add_child(tick)
	KidUI.pop_in(tick)
	item.z_index = 1
	var tween := create_tween()
	tween.tween_property(item, "scale", Vector2.ONE * 1.08, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for other in _items:
		if other != item:
			tween.parallel().tween_property(other, "modulate", Color(0.87, 0.88, 0.85), 0.30)
	tween.tween_interval(1.5)
	tween.tween_callback(_round_done)
	_joy_at(item.position + item.size * 0.5)
	MaktabStage.of(_scene3d).call("cheer")


## The card steps back for a moment, no more; the imam shows the cards again.
func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	var card := _items[index].get_node("Card") as Control
	var rest := card.create_tween()
	rest.tween_property(card, "modulate", Color(0.80, 0.81, 0.78), 0.15)
	rest.tween_interval(0.7)
	rest.tween_property(card, "modulate", Color.WHITE, 0.35)
	MaktabStage.of(_scene3d).call("invite")
