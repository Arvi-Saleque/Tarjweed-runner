extends "res://scripts/learning/activities/tap_activity.gd"
## গুপ্তধন খোঁজা (treasure hunt) - on a tea-garden hill a few treasure
## chests wait among the bushes, each with a letter tag. A letter plays;
## the chest with that letter opens and its gem flies up into the row of
## found gems. A wrong chest only rattles and the letter plays again.

var _found: Array[Color] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "গুপ্তধন খোঁজা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _item_size() -> Vector2:
	return Vector2(220, 250)


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 430.0 + 40.0 * float(i % 2)))
	return out


func _letter_spot() -> Vector2:
	return Vector2(110, 196)


func _letter_size() -> int:
	return 64


func _draw_backdrop(ci: Control, t: float) -> void:
	# A tea-garden hill at sunset: rows of tea bushes, shade trees.
	ci.draw_rect(Rect2(Vector2.ZERO, BASE_SIZE), StoryArt.SKY_EVENING_LOW)
	ci.draw_rect(Rect2(0, 0, BASE_SIZE.x, 260), StoryArt.SKY_EVENING_TOP)
	StoryArt.sun(ci, Vector2(1380, 200), 70)
	StoryArt.cloud(ci, Vector2(380 + 18 * sin(t * 0.2), 230), 0.9, Color(1, 1, 1, 0.8))
	var hill := PackedVector2Array([Vector2(0, BASE_SIZE.y)])
	for k in 33:
		var x := BASE_SIZE.x * float(k) / 32.0
		hill.append(Vector2(x, 360.0 + 40.0 * sin(x * 0.006) + 20.0 * sin(x * 0.017)))
	hill.append(BASE_SIZE)
	ci.draw_colored_polygon(hill, Color("5FA548"))
	for row in 6:
		var y := 420.0 + 80.0 * float(row)
		for k in 14:
			StoryArt.ellipse(ci, Vector2(60.0 + 118.0 * float(k) + 40.0 * float(row % 2), y), 52, 22, Color("2E8B45").lightened(0.04 * float(row)))
	StoryArt.tree(ci, Vector2(120, 430), 1.1)
	StoryArt.tree(ci, Vector2(1490, 440), 1.0)
	# Found gems along the top, under the title.
	for i in rounds_total:
		var c := Vector2(800.0 - float(rounds_total - 1) * 34.0 + 68.0 * float(i), 150.0)
		ci.draw_circle(c, 26.0, Color(1, 1, 1, 0.55))
		if i < _found.size():
			ActivityArt.gem_shape(ci, c, 20.0, _found[i], t + float(i))


func _draw_item(ci: Control, index: int, _letter_id: String, open: float, t: float) -> void:
	ActivityArt.bush(ci, Vector2(110, 250), 1.05, StoryArt.LEAF)
	ActivityArt.chest(ci, Vector2(110, 236), 1.0, open, t + float(index), ActivityArt.GEM_COLORS[(index + _round) % ActivityArt.GEM_COLORS.size()])
	# The paper tag with the letter.
	ci.draw_rect(Rect2(Vector2(60, 160), Vector2(100, 76)), Color("FFF7DE"))
	ci.draw_rect(Rect2(Vector2(60, 160), Vector2(100, 76)), Color("C9A867"), false, 3.0)


func _on_right(index: int) -> void:
	var color: Color = ActivityArt.GEM_COLORS[(index + _round) % ActivityArt.GEM_COLORS.size()]
	var label := _items[index].get_node_or_null("Letter")
	if label:
		label.visible = false
	var tween := create_tween()
	tween.tween_property(_arts[index], "open", 1.0, 0.5)
	tween.tween_callback(func() -> void: _found.append(color))
	tween.tween_interval(1.0)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_found.clear()
	super._restart()
