extends "res://scripts/learning/town/shape_build.gd"
## তারার গম্বুজ (2.16) - the eight fields of the dome are dark, one for every letter of Qaida page 12 and one more for hamza on its seats. Each right answer lights a field with
## its stars; when all shine the eye goes up into the real dome above. (Stars only, no signs of the zodiac.)

const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const RIBS := preload("res://assets/premium/ui/play/T_TownDomeframe.webp")
const FOOT_ := Vector2(830, 684)
const FAR := 435.0

var _sky: Control
var _ribs: TextureRect
var _lit: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _spots: Array = []                  # for each field its stars, as [how far round, how far out]
var _t := 0.0
var _above: Array = []                 # the lit stars of the real dome, field by field
var _lines: Control
var _shown_lines := 0.0


func _ready() -> void:
	game_title = "তারার গম্বুজ"
	first_line = "sh_dome"
	show_at = Vector2(830, 584)
	show_size = 150.0
	super._ready()
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for i in 8:
		var some: Array = []
		for k in 5:
			some.append(Vector2(dice.randf_range(0.18, 0.82), 0.36 + 0.13 * k + dice.randf_range(-0.03, 0.03)))
		_spots.append(some)
	# One question for each letter, about the face that is known least; hamza twice.
	_plan.clear()
	for letter: String in letters:
		if letter == "29_hamza":
			continue
		var faces: Array[String] = []
		for form in ListenManager.real_forms(letter):
			faces.append(ListenManager.form_item(letter, form))
		faces.shuffle()
		faces.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		_plan.append([["room", "who", "where"][_plan.size() % 3], faces[0]])
	_plan.append(["who", "29_hamza@medial"])
	_plan.append(["who", ["29_hamza@initial_alif", "29_hamza@final_waw"].pick_random()])
	rounds_total = _plan.size()


func _build_thing() -> void:
	stage.env.ambient_light_energy = 0.70      # (still asleep)
	_sky = Control.new()
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(_draw_sky)
	board.add_child(_sky)
	_ribs = add_picture(RIBS, Rect2(350, 216, 960, 485))


## A place in field i: `side` 0..1 across it, `far` 0..1 from the foot to the rim. The first field is at the right.
static func at_(i: int, side: float, far: float) -> Vector2:
	return FOOT_ + Vector2.from_angle(-PI * (i + side) / 8.0) * FAR * far


func _draw_sky() -> void:
	for i in 8:
		var f := _lit[i]
		var field := PackedVector2Array([FOOT_])
		var tint := PackedColorArray([Color("0A0E22").lerp(Color("4A66C8"), f)])
		for k in 9:
			field.append(at_(i, k / 8.0, 1.0))
			tint.append(Color("060918").lerp(Color("14226A"), f))
		_sky.draw_polygon(field, tint)
		if f <= 0.0:
			continue
		var some: Array = _spots[i]
		for k in 4:
			_sky.draw_line(at_(i, some[k].x, some[k].y), at_(i, some[k + 1].x, some[k + 1].y), Color(0.9, 0.88, 0.7, 0.55 * f), 3.0, true)
		for k in 5:
			Lamp.star_at(_sky, at_(i, some[k].x, some[k].y), (11.0 + 2.5 * sin(_t * 2.5 + k + i)) * f, Color("FFE58A"))
		for k in 14:
			_sky.draw_circle(at_(i, fmod(k * 0.37 + i * 0.13, 1.0), 0.28 + fmod(k * 0.23 + i * 0.31, 0.68)), 1.6 + k % 2, Color(1, 1, 0.92, 0.7 * f), true, -1.0, true)


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, at_(i, 0.5, 0.62), 0.45, func(tile: Tile) -> void:
		create_tween().tween_property(tile, "modulate:a", 0.0, 0.5).finished.connect(tile.queue_free)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		create_tween().tween_method(func(f: float) -> void: _lit[i] = f, 0.0, 1.0, 0.7)
		_wake(i)
		joy(at_(i, 0.5, 0.62)))


## The same field of the dome over their heads: its stars are lit, and the hall grows a little lighter.
func _wake(i: int) -> void:
	var some: Array = []
	for k in 5:
		var a := 1.55 - (i + (_spots[i][k] as Vector2).x) * 3.1 / 8.0
		var up := 0.18 + 0.19 * k
		some.append(Vector3(sin(a) * cos(up) * 8.9, 5.3 + 4.3 * sin(up), -cos(a) * cos(up) * 8.9))
		place.add_glow(some[-1], Vector2.ONE * 1.15, Color("FFF0B8"), false, null, 1.0)
	_above.append(some)
	var env: Environment = stage.env
	create_tween().tween_property(env, "ambient_light_energy", 0.70 + 0.075 * (i + 1), 0.8)


## Golden lines from star to star up there, drawn over the picture while the eye looks up.
func _draw_above() -> void:
	for some: Array in _above:
		for k in 4:
			if not stage.camera.is_position_behind(some[k]) and not stage.camera.is_position_behind(some[k + 1]):
				_lines.draw_line(stage.call("project", some[k]), stage.call("project", some[k + 1]), Color(1.0, 0.86, 0.45, 0.75 * _shown_lines), 4.0, true)
	var g := fmod(_t, 2.6) / 0.8           # a star falls now and then
	if g < 1.0 and _shown_lines > 0.5:
		var at := Vector2(420.0 + 380.0 * fmod(floorf(_t / 2.6) * 0.61, 1.0), 120.0) + Vector2(420.0, 170.0) * g
		for k in 11:
			_lines.draw_circle(at - Vector2(14.0, 5.6) * k, 6.5 - 0.55 * k, Color(1.0, 0.97, 0.82, (1.0 - k / 11.0) * (1.0 - g)), true, -1.0, true)


func _all_done() -> float:
	_lines = Control.new()
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.draw.connect(_draw_above)
	_root.add_child(_lines)
	_root.move_child(_lines, board.get_index() + 1)
	create_tween().tween_property(self, "_shown_lines", 1.0, 1.4).set_delay(2.6)
	create_tween().tween_property(stage.env, "ambient_light_color", Color(0.74, 0.66, 1.0), 2.4).set_delay(1.8)      # (blue and violet)
	create_tween().tween_callback(func() -> void:
		stage.call("act", _child3d, "Celebrate", 2.6)
		stage.call("act", _doel3d, "WingCelebrate", 2.0)).set_delay(2.2)
	var on := create_tween()
	on.tween_interval(1.8)
	on.tween_callback(func() -> void: _doel.call("say", "sh_dome_done", "", 3.6))
	on.tween_property(board, "modulate:a", 0.0, 0.6)
	on.parallel().tween_method(func(f: float) -> void:
		stage.call("look", Vector3(0.0, 5.2, 15.4).lerp(Vector3(0.0, 2.2, 8.0), f), Vector3(0.0, 1.0, 0.0).lerp(Vector3(0.0, 7.4, -4.0), f), lerpf(40.0, 58.0, f)), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return 7.0


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _sky:
		_sky.queue_redraw()
	if _lines:
		_lines.queue_redraw()
