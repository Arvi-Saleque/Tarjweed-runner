extends "res://scripts/learning/activities/tap_activity.gd"
## শব্দ গোয়েন্দা (sound detective) - a village lane with a row of houses,
## a letter on every door. Doel, with a magnifying glass, plays a sound:
## which house is it? The right door opens and a friend waves; a clue star
## goes into the detective's notebook. The houses are picked from letters
## that look or sound alike (and the ones this child mixes up), so the
## child really has to listen.

var _clues: int = 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "শব্দ গোয়েন্দা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _item_size() -> Vector2:
	return Vector2(260, 360)


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 400.0))
	return out


func _letter_spot() -> Vector2:
	return Vector2(130, 174)


func _letter_size() -> int:
	return 60


## Look-alike and sound-alike letters (and this child's own mix-ups) first.
func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var choices: Array[String] = [correct_id]
	for other in Mastery.confusable(correct_id, _pool):
		if choices.size() >= count:
			break
		if not choices.has(other):
			choices.append(other)
	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for other in others:
		if choices.size() >= count:
			break
		if not choices.has(other):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _draw_backdrop(ci: Control, t: float) -> void:
	ci.draw_rect(Rect2(Vector2.ZERO, BASE_SIZE), StoryArt.SKY_EVENING_LOW)
	ci.draw_rect(Rect2(0, 0, BASE_SIZE.x, 300), StoryArt.SKY_EVENING_TOP)
	StoryArt.cloud(ci, Vector2(420 + 30 * sin(t * 0.15), 200), 0.9, Color(1, 1, 1, 0.7))
	ci.draw_rect(Rect2(0, 760, BASE_SIZE.x, 140), StoryArt.MUD)
	# Footprints along the lane.
	for k in 10:
		var p := Vector2(120.0 + 150.0 * float(k), 820.0 + 18.0 * float(k % 2))
		StoryArt.ellipse(ci, p, 16, 9, StoryArt.MUD.darkened(0.25))
	# The detective's notebook with clue stars.
	ci.draw_rect(Rect2(1240, 150, 300, 90), Color("FFFDF3"))
	ci.draw_rect(Rect2(1240, 150, 300, 90), Color("9B7445"), false, 3.0)
	for i in rounds_total:
		var c := Vector2(1270.0 + 46.0 * float(i % 6), 195.0)
		ci.draw_circle(c, 15.0, Color("F2C94C") if i < _clues else Color(0.8, 0.8, 0.8, 0.6))


func _draw_item(ci: Control, index: int, _letter_id: String, open: float, t: float) -> void:
	ActivityArt.door_house(ci, Vector2(130, 360), 1.0, ActivityArt.DOOR_COLORS[(index + _round) % ActivityArt.DOOR_COLORS.size()], open, t)
	# The letter plate above the door.
	ci.draw_rect(Rect2(Vector2(66, 136), Vector2(128, 76)), Color("FFF7DE"))
	ci.draw_rect(Rect2(Vector2(66, 136), Vector2(128, 76)), Color("C9A867"), false, 3.0)


func _on_right(index: int) -> void:
	var tween := create_tween()
	tween.tween_property(_arts[index], "open", 1.0, 0.45)
	tween.tween_callback(func() -> void: _clues += 1)
	tween.tween_interval(1.0)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_clues = 0
	super._restart()
