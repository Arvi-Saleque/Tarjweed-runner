extends "res://scripts/learning/activities/tap_activity.gd"
## শেখার যাচাই (the learning check) - the last step of a mission, done by
## the child alone: no help from Doel, no clock. Two kinds of question,
## mixed:
##   listen - a letter is said; find it (Mastery skill "audio")
##   look   - a letter is shown on the card; find the same shape among
##            look-alikes, without a sound (skill "visual")
## A miss is still gentle (the letter is said again, the child tries again),
## but only the first try counts.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")

var _kind_now: String = "listen"
var _right_first: int = 0
var _target_card: Control
var _target_label: Label


func _ready() -> void:
	if game_title.is_empty():
		game_title = "নিজে নিজে"
	assessment = true
	super._ready()


func _build_scene() -> void:
	# In the maktab, calm: here the child shows alone what it can.
	var card := Rect2(660, 330, 280, 216)
	super._build_scene()
	_stand_board(_place_stage("maktab")[0], "letter_board", card.grow(8.0))
	_target_card = Control.new()
	_target_card.position = card.position
	_target_card.size = card.size
	_target_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_target_card)


func _build_header() -> void:
	super._build_header()
	_seat_doel.call_deferred(_scene3d, Vector2(150, 790), 3.2)


func _make_question(count: int) -> Dictionary:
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
		if _fits_choice(other, choices, by_sound) and (_kind_now == "look" or _pool.has(other)):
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
	super._start_round(question)
	if _target_label:
		_target_label.queue_free()
	if _kind_now == "look":
		_target_label = make_letter(letter_text(str(question.get("correct", ""))), _target_card.size * 0.5, _target_card.size * Vector2(0.72, 0.80))
	else:
		_target_label = make_bangla_label("?", 130, Color(Kit.INK, 0.45))
		_target_label.size = _target_card.size
	_target_card.add_child(_target_label)
	_retask("শুনে ঠিকটা ছোঁও" if _kind_now == "listen" else "এমনটা আর কোথায়?")


func _say_current() -> void:
	if _kind_now == "look":
		_name_hint.visible = false
		return
	super._say_current()


func _item_size() -> Vector2:
	return Vector2(212, 212)


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 606.0))
	return out


func _draw_item(ci: Control, _index: int, _letter_id: String, open: float, t: float) -> void:
	GameFrame.medallion(ci, ci.size * 0.5, 97.0, t, open * 0.4)


## A first tap before the sound could finish proves nothing: it is not
## counted as right, and (at most twice) one more question is added so the
## child still gets a fair check.
var _extra: int = 0


func _answer(letter_id: String) -> bool:
	var first := not _round_missed
	var quick := first and _kind_now == "listen" and _clock - _sound_at < QUICK_TAP
	var right := super._answer(letter_id)
	if right and first and not quick:
		_right_first += 1
	elif right and quick and _extra < 2:
		_extra += 1
		rounds_total += 1
	return right


func _finish() -> void:
	_mistakes = rounds_total - _right_first
	super._finish()


## The share of first tries right (0..1), read by the mission.
func accuracy() -> float:
	return float(_right_first) / float(maxi(1, rounds_total))


func _on_right(index: int) -> void:
	_joy_at(_items[index].position + _items[index].size * 0.5)
	super._on_right(index)
