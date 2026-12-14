extends "res://scripts/ui/mini_games/mini_game.gd"
## প্রজাপতি ধরো (catch the butterfly) - a sunny afternoon in a mustard
## field (সরষে খেত). Colourful butterflies flutter about, each carrying a
## letter on a little round card. A letter plays; the child taps the
## butterfly with that letter and it flies down to sit on a flower. The
## butterflies keep moving (slowly at first, a little faster later), which
## makes it a bit of a chase. After a miss the right butterfly stops still
## and grows for a moment so it is easy to catch.

const BugArt = preload("res://scripts/ui/bug_art.gd")
const COL_SKY := Color("9ED8F5")
const COL_SKY_LOW := Color("D9F1FB")
const COL_FIELD := Color("F2C230")
const COL_FIELD_DARK := Color("D9A21B")
const COL_GRASS := Color("6DAA3C")
const WING_COLORS: Array[Color] = [Color("FF8A3D"), Color("F28DB2"), Color("5DB7F0"), Color("B07CE8")]
const SPOT_COLORS: Array[Color] = [Color("FFD166"), Color("FFFFFF"), Color("FFE08A"), Color("FFD1E8")]
const FLY_SIZE := Vector2(180.0, 180.0)
const PLAY_AREA := Rect2(170.0, 200.0, 1260.0, 380.0)
const FLOWER_Y: float = 760.0

var _flies: Array[Button] = []
var _fly_ids: Array[String] = []
var _flowers: Array[Vector2] = []
var _caught: int = 0


## One drawn butterfly with its letter card in the middle.
class WingArt extends Control:
	const BugArtScript = preload("res://scripts/ui/bug_art.gd")
	var t: float = 0.0
	var phase: float = 0.0
	var wing := Color("F28DB2")
	var spot := Color("FFD166")
	var flap_speed: float = 1.0

	func _process(delta: float) -> void:
		t += delta * flap_speed
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		BugArtScript.butterfly(self, c, size.x * 1.1, t, phase, wing, spot)
		# The letter card on the butterfly's back.
		draw_circle(c, size.x * 0.27, Color(0.35, 0.22, 0.1, 0.35))
		draw_circle(c, size.x * 0.25, Color("FFFAE8"))


func _ready() -> void:
	game_title = "প্রজাপতি ধরো"
	rounds_total = 8
	super._ready()


func _build_scene() -> void:
	var sky := ColorRect.new()
	sky.size = BASE_SIZE
	sky.color = COL_SKY
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(sky)
	var haze := ColorRect.new()
	haze.position = Vector2(0, 360)
	haze.size = Vector2(BASE_SIZE.x, 260)
	haze.color = COL_SKY_LOW
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(haze)

	# The sun and two lazy clouds.
	var sun := Panel.new()
	sun.position = Vector2(1300, 110)
	sun.size = Vector2(150, 150)
	sun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sun.add_theme_stylebox_override("panel", make_style(Color("FFE36A"), Color("FFC93C"), 6, 75))
	_root.add_child(sun)
	for i in 2:
		var cloud := Panel.new()
		cloud.position = Vector2(220.0 + 620.0 * float(i), 130.0 + 40.0 * float(i))
		cloud.size = Vector2(230, 70)
		cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cloud.add_theme_stylebox_override("panel", make_style(Color(1, 1, 1, 0.9), Color(0, 0, 0, 0), 0, 35))
		_root.add_child(cloud)
		var drift := create_tween().set_loops()
		drift.tween_property(cloud, "position:x", cloud.position.x + 80.0, 6.0).set_trans(Tween.TRANS_SINE)
		drift.tween_property(cloud, "position:x", cloud.position.x, 6.0).set_trans(Tween.TRANS_SINE)

	# A far line of village trees, then the yellow mustard field.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 12:
		var tree := Panel.new()
		var w: float = rng.randf_range(120, 200)
		tree.position = Vector2(-40.0 + 140.0 * float(i), 560.0 - w * 0.4)
		tree.size = Vector2(w, w * 0.55)
		tree.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tree.add_theme_stylebox_override("panel", make_style(Color("4E8A3A").darkened(rng.randf_range(0.0, 0.2)), Color(0, 0, 0, 0), 0, int(w * 0.3)))
		_root.add_child(tree)
	var field := ColorRect.new()
	field.position = Vector2(0, 600)
	field.size = Vector2(BASE_SIZE.x, 300)
	field.color = COL_FIELD
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(field)
	for i in 70:
		var dot := ColorRect.new()
		var d: float = rng.randf_range(6, 14)
		dot.size = Vector2(d, d)
		dot.position = Vector2(rng.randf_range(0, BASE_SIZE.x), rng.randf_range(610, 890))
		dot.color = COL_FIELD_DARK if i % 3 else COL_GRASS
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(dot)

	# A row of flowers where the caught butterflies land.
	_flowers.clear()
	for i in rounds_total:
		var x: float = 260.0 + (1080.0 / float(rounds_total - 1)) * float(i)
		var stem := ColorRect.new()
		stem.position = Vector2(x - 4.0, FLOWER_Y)
		stem.size = Vector2(8, 110)
		stem.color = COL_GRASS
		stem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(stem)
		var bloom := Panel.new()
		bloom.position = Vector2(x - 34.0, FLOWER_Y - 30.0)
		bloom.size = Vector2(68, 60)
		bloom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bloom.add_theme_stylebox_override("panel", make_style(Color("FF7AA8") if i % 2 else Color("FFFFFF"), Color("F2A0BE"), 3, 30))
		_root.add_child(bloom)
		_flowers.append(Vector2(x, FLOWER_Y - 40.0))

	var tip := make_bangla_label("শোনো, তারপর সেই অক্ষরের প্রজাপতি ধরো", 28, Color("1E5128"))
	tip.position = Vector2(300, 118)
	tip.size = Vector2(1000, 50)
	_root.add_child(tip)


func _start_round(question: Dictionary) -> void:
	_clear_flies()
	var choices: Array = question.get("choices", [])
	var count: int = choices.size()
	var slot_width: float = PLAY_AREA.size.x / float(count)
	# Later rounds flutter a little faster: a gentle chase, never a race.
	var wander_time: float = lerpf(2.6, 1.7, float(_round) / float(maxi(rounds_total, 1)))
	for i in count:
		var letter_id: String = str(choices[i])
		var fly := Button.new()
		fly.size = FLY_SIZE
		fly.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			fly.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var art := WingArt.new()
		art.size = FLY_SIZE
		art.phase = randf() * TAU
		art.wing = WING_COLORS[(i + _round) % WING_COLORS.size()]
		art.spot = SPOT_COLORS[(i + _round) % SPOT_COLORS.size()]
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fly.add_child(art)
		var label := make_arabic_label(letter_text(letter_id), 70, Color("1E3A2A"))
		label.position = FLY_SIZE * 0.5 - Vector2(50, 50)
		label.size = Vector2(100, 100)
		fly.add_child(label)

		var home := Vector2(PLAY_AREA.position.x + slot_width * (float(i) + 0.5), PLAY_AREA.position.y + randf_range(50, PLAY_AREA.size.y - 50))
		# Fly in from the side of the screen it is nearest to.
		var from_x: float = -200.0 if home.x < BASE_SIZE.x * 0.5 else BASE_SIZE.x + 20.0
		fly.position = Vector2(from_x, home.y) - FLY_SIZE * 0.5
		fly.pivot_offset = FLY_SIZE * 0.5
		fly.pressed.connect(_on_fly_pressed.bind(i))
		_root.add_child(fly)
		_flies.append(fly)
		_fly_ids.append(letter_id)

		var path := fly.create_tween()
		path.tween_property(fly, "position", home - FLY_SIZE * 0.5, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		path.tween_callback(_wander.bind(fly, home, wander_time))


## Flutter between spots near home, a new spot each time.
func _wander(fly: Button, home: Vector2, seconds: float) -> void:
	if not is_instance_valid(fly) or _round_locked:
		return
	var spot := home + Vector2(randf_range(-110, 110), randf_range(-70, 70))
	spot.x = clampf(spot.x, PLAY_AREA.position.x, PLAY_AREA.end.x)
	spot.y = clampf(spot.y, PLAY_AREA.position.y, PLAY_AREA.end.y)
	var hop := fly.create_tween()
	hop.tween_property(fly, "position", spot - FLY_SIZE * 0.5, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hop.parallel().tween_property(fly, "rotation", clampf((spot.x - fly.position.x - FLY_SIZE.x * 0.5) * 0.0012, -0.25, 0.25), seconds * 0.5)
	hop.tween_callback(_wander.bind(fly, home, seconds))
	fly.set_meta("hop", hop)


func _stop(fly: Button) -> void:
	if fly.has_meta("hop"):
		var hop: Tween = fly.get_meta("hop")
		if hop and hop.is_valid():
			hop.kill()


func _on_fly_pressed(index: int) -> void:
	if _round_locked or index < 0 or index >= _flies.size():
		return
	var fly: Button = _flies[index]
	if _answer(_fly_ids[index]):
		for other in _flies:
			_stop(other)
		_land(fly)
		return
	# A miss: that one flutters off a little; the right one stops and grows.
	var shy := create_tween()
	shy.tween_property(fly, "modulate:a", 0.55, 0.2)
	var right_index: int = _fly_ids.find(str(_current.get("correct", "")))
	if right_index >= 0:
		var right_fly: Button = _flies[right_index]
		_stop(right_fly)
		var grow := create_tween().set_loops(3)
		grow.tween_property(right_fly, "scale", Vector2(1.2, 1.2), 0.3)
		grow.tween_property(right_fly, "scale", Vector2.ONE, 0.3)


## The right butterfly flies down and sits on the next flower.
func _land(fly: Button) -> void:
	for other in _flies:
		if other != fly:
			var away := create_tween()
			away.tween_property(other, "position:y", other.position.y - 500.0, 0.8).set_trans(Tween.TRANS_SINE)
			away.parallel().tween_property(other, "modulate:a", 0.0, 0.8)
	var flower: Vector2 = _flowers[mini(_caught, _flowers.size() - 1)]
	_caught += 1
	var art := fly.get_child(0)
	if art is WingArt:
		(art as WingArt).flap_speed = 0.35
	fly.rotation = 0.0
	var tween := create_tween()
	tween.tween_property(fly, "scale", Vector2(1.2, 1.2), 0.15)
	tween.tween_property(fly, "position", flower - FLY_SIZE * 0.5, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(fly, "scale", Vector2(0.5, 0.5), 0.75)
	tween.tween_interval(0.45)
	tween.tween_callback(_round_done)
	# This butterfly stays on its flower: take it out of the round's list.
	var i := _flies.find(fly)
	if i >= 0:
		_flies.remove_at(i)
		_fly_ids.remove_at(i)
	fly.disabled = true
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _clear_flies() -> void:
	for fly in _flies:
		if is_instance_valid(fly):
			_stop(fly)
			fly.queue_free()
	_flies.clear()
	_fly_ids.clear()


func _restart() -> void:
	_caught = 0
	# Take the butterflies off the flowers.
	for child in _root.get_children():
		if child is Button and child.disabled and child.get_child_count() > 0 and child.get_child(0) is WingArt:
			child.queue_free()
	super._restart()
