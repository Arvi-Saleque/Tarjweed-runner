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
var _tint_seed: int = randi() % 97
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
	_add_stage(func(stage: Control) -> void: StagePresets.build(stage, "maktab"))
	super._build_scene()
	_target_card = PanelContainer.new()
	_target_card.position = Vector2(640, 150)
	_target_card.size = Vector2(320, 220)
	_target_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_card.add_theme_stylebox_override("panel", make_style(Color("FFFDF3"), Color("E3A41E"), 6, 30))
	_root.add_child(_target_card)
	_target_label = make_arabic_label("", 150, COL_DARK_GREEN)
	_target_card.add_child(_target_label)


func _draw_backdrop(ci: Control, _t: float) -> void:
	var strip := StyleBoxFlat.new()
	strip.bg_color = Color(1.0, 0.99, 0.94, 0.72)
	strip.set_corner_radius_all(24)
	ci.draw_style_box(strip, Rect2(800.0 - 22.0 * float(rounds_total) - 22.0, 836.0, 44.0 * float(rounds_total) + 44.0, 48.0))
	for i in rounds_total:
		var c := Vector2(800.0 - float(rounds_total - 1) * 22.0 + 44.0 * float(i), 860.0)
		ci.draw_circle(c, 13.0, Color("E3A41E") if i < _round - 1 else Color(0.62, 0.56, 0.46, 0.45))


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
	if _kind_now == "look":
		_target_card.visible = true
		_target_label.text = letter_text(str(question.get("correct", "")))
		_target_label.add_theme_font_size_override("font_size", fit_arabic_size(_target_label.text, 150))
	else:
		_target_card.visible = true
		_target_label.text = "?"
		_target_label.add_theme_font_size_override("font_size", 150)


func _say_current() -> void:
	if _kind_now == "look":
		_name_hint.visible = false
		return
	super._say_current()


func _item_size() -> Vector2:
	return Vector2(200, 200)


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 450.0))
	return out


func _letter_size() -> int:
	return 110


## Card colours change every round, so no colour ever stands for a letter.
const CARD_TINTS: Array[Color] = [Color("FFFDF3"), Color("FDF2DC"), Color("EEF7E4"), Color("E8F2FB"), Color("FBEAF0"), Color("F3EEFB")]


func _draw_item(ci: Control, index: int, _letter_id: String, open: float, _t: float) -> void:
	var rect := Rect2(Vector2(8, 8), _item_size() - Vector2(16, 16))
	var card := StyleBoxFlat.new()
	card.bg_color = CARD_TINTS[(index * 7 + _round * 3 + _tint_seed) % CARD_TINTS.size()]
	card.border_color = Color("9B7445")
	card.set_border_width_all(4)
	card.set_corner_radius_all(22)
	card.shadow_color = Color(0, 0, 0, 0.18)
	card.shadow_size = 6
	card.shadow_offset = Vector2(0, 4)
	ci.draw_style_box(card, rect)
	if open > 0.0:
		ci.draw_rect(rect, Color(1, 0.9, 0.4, 0.3 * open))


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
