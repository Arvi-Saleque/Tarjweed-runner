extends "res://scripts/learning/town/shape_game.gd"
## রঙের জাদু (2.8) - the child's own jar, burnt now, stands on the turning stone, and round its belly run white fields, a letter in each. The child
## turns the jar until the face that is asked for stands in front, touches it, and gives that field a colour it likes; the letter stays dark, whatever
## the colour is. At last the jar itself gets its glaze, and a pattern round shoulder and foot if the child likes one. It is kept as it was painted ("my_pot").

const Potter = preload("res://scripts/learning/town/shape_potter.gd")
const BOWL := preload("res://assets/premium/ui/play/T_TownBowl.webp")
const PAINT := preload("res://assets/premium/ui/play/T_TownBowlpaint.webp")
const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const COLOURS := OwnThings.COLOURS
const AT := Vector3(0.0, 1.62, 4.2)

var _pot: Dictionary = {}
var _jar: Node3D
var _fields: Array[Dictionary] = []    # {tile, item, color}
var _bowls: Array[Tile] = []
var _signs: Array[Tile] = []
var _done: Button
var _tried := false
var _turn := 0.0                       # which field stands in front (0, 1, 2 ...)
var _turning := false
var _arrows: Array[Button] = []
var _dipping := false                  # the field is found, a colour is chosen now
var _asked: Array[String] = []
var _swipe := Vector2.INF


func _ready() -> void:
	game_title = "রঙের জাদু"
	super._ready()
	rounds_total = 6


func _build_scene() -> void:
	_pot = Potter.kept().duplicate(true)
	if _pot.is_empty():
		_pot = {"tall": 0.4, "wide": 0.7, "neck": 0.6}
	super._build_scene()
	place.hero.position = Vector3(-3.7, 0.0, 5.0)
	_doel3d.position = Vector3(4.2, 0.0, 5.4)
	place.put("town_potter", Vector3(0.0, 0.0, 4.2), 1.75, 0.0, stage.world)
	_jar = Potter.jar(stage, AT, 1.55, _pot, Color("C77648"), 0.3)
	stage.call("look", Vector3(0.0, 4.1, 12.4), Vector3(0.0, 2.35, 3.0), 38.0)
	board.mouse_filter = Control.MOUSE_FILTER_PASS
	board.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var at := (event as InputEventMouseButton).position
			if (event as InputEventMouseButton).pressed:
				_swipe = at
			elif _swipe != Vector2.INF:
				var way := at.x - _swipe.x
				_swipe = Vector2.INF
				if absf(way) > 80.0:
					_go_round(1 if way > 0.0 else -1))


func _build_board() -> void:
	for letter in letters.slice(0, 2):
		for form in ["initial", "medial", "final"]:
			_asked.append(ListenManager.form_item(letter, form))
	var order := _asked.duplicate()
	order.shuffle()
	for item: String in order:
		var tile := Tile.new().setup(CHIP, Vector2(230, 230))
		tile.letter = make_letter(letter_text(item), Vector2(115, 115), Vector2(136, 112), Kit.INK)
		tile.add_child(tile.letter)
		tile.item = item
		tile.pressed.connect(_on_field.bind(tile))
		board.add_child(tile)
		_fields.append({"tile": tile, "item": item})
	_asked.shuffle()
	for i in 2:
		var arrow: Button = Kit.RoundButton.new().setup("cream", 108.0, "s_turn_right" if i == 0 else "s_turn_left", 0.62)
		arrow.position = Vector2(1130 if i == 0 else 420, 420)
		arrow.pressed.connect(_go_round.bind(-1 if i == 0 else 1))
		board.add_child(arrow)
		_arrows.append(arrow)
	for i in COLOURS.size():
		var bowl := Tile.new().setup(BOWL, Vector2(166, 113))
		bowl.put(Vector2(830.0 + (i - 2) * 180.0, 800))
		add_picture(PAINT, Rect2(Vector2.ZERO, bowl.size), bowl).modulate = COLOURS[i]
		bowl.pressed.connect(_dip.bind(i))
		board.add_child(bowl)
		_bowls.append(bowl)


## Five signs on chips in the place of the bowls: plain, stars, flowers, leaves, zigzag; and a button when one likes it.
func _build_signs() -> void:
	for bowl in _bowls:
		bowl.visible = false
	for arrow in _arrows:
		arrow.visible = false
	for i in OwnThings.PATTERNS:
		var chip := Tile.new().setup(CHIP, Vector2(140, 140))
		chip.put(Vector2(690.0 + (i - 2) * 158.0, 796))
		var sign_ := Control.new()
		sign_.position = chip.size * 0.5
		sign_.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_.draw.connect(_draw_sign.bind(sign_, i))
		chip.add_child(sign_)
		chip.pressed.connect(func() -> void:
			if _round_locked:
				return
			AudioManager.play_ui_sound(AudioManager.ui_sparkle)
			chip.hop()
			_pot["pattern"] = i
			_clay().set_shader_parameter("pattern", i)
			_tried = true)
		board.add_child(chip)
		_signs.append(chip)
	_done = Kit.PillButton.new().setup("হয়েছে", "green", Vector2(250, 104), 46, "s_check", true)
	_done.name = "Done"
	_done.position = Vector2(1130, 740)
	_done.pressed.connect(func() -> void:
		if _round_locked:
			return
		_round_locked = true
		SaveManager.set_setting(Potter.KEY, _pot)
		joy(Vector2(800, 420))
		_doel.call("say", "sh_paint_done", "", 3.0)
		for one: Dictionary in _fields:
			(one["tile"] as Tile).visible = false
		var turn := create_tween()         # (it shows itself from all sides)
		turn.tween_property(_jar, "rotation:y", _jar.rotation.y + TAU, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		turn.tween_callback(_round_done))
	board.add_child(_done)


func _draw_sign(on: Control, i: int) -> void:
	var c := Color("0F6E66")
	match i:
		0: on.draw_arc(Vector2.ZERO, 26.0, 0.0, TAU, 32, c, 7.0, true)
		4:
			for y: float in [-14.0, 14.0]:
				on.draw_polyline(PackedVector2Array([Vector2(-36, y + 10), Vector2(-18, y - 10), Vector2(0, y + 10), Vector2(18, y - 10), Vector2(36, y + 10)]), c, 8.0, true)
		_:
			var line := PackedVector2Array()
			for k in 80:
				var a := TAU * k / 80.0
				line.append(Vector2.from_angle(a) * (36.0 * (0.72 + 0.28 * cos(8.0 * a)) if i == 1 else (38.0 * (0.35 + 0.65 * absf(cos(2.5 * a))) if i == 2 else 0.0)))
			if i == 3:
				line = PackedVector2Array([Vector2(-26, 26), Vector2(-24, -4), Vector2(-6, -24), Vector2(28, -28), Vector2(24, 6), Vector2(4, 24)])
				on.draw_colored_polygon(line, c)
				on.draw_line(Vector2(-26, 26), Vector2(20, -20), Color("FFFBEA"), 4.0, true)
				return
			on.draw_colored_polygon(line, c)
			if i == 2:
				on.draw_circle(Vector2.ZERO, 8.0, Color("FFFBEA"), true, -1.0, true)


func _clay() -> ShaderMaterial:
	return (_jar.get_meta("skin") as MeshInstance3D).material_override as ShaderMaterial


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[mini(_round - 1, 3)], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_dipping = _round == 5
	if _round == 6:
		_retask("একটা নকশা বাছো")
		_build_signs()
		_lay()
		return
	if _round == 5:
		_retask("পাত্রটার রং বাছো")
	else:
		_retask({"initial": "শুরুরটা সামনে আনো", "medial": "মাঝেরটা সামনে আনো", "final": "শেষেরটা সামনে আনো"}[ListenManager.form_of(str(question["correct"]))])
	_lay()


func _ask_again() -> void:
	if _round == 6:
		ask("sh_paint_sign", "", 2.8)
	elif _round == 5:
		ask("sh_paint_all", "", 2.8)
	elif _dipping:
		ask("sh_paint_dip", "", 2.6)
	elif _round == 1 and not _round_missed and _clock - _round_started < 1.0:
		_doel.call("say", "sh_paint", "", 3.4)
		_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(str(_current["correct"]))], "", 2.4)
		name_it(str(_current["correct"]))
	else:
		var item := str(_current.get("correct", ""))
		ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.6)


func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	if _done:
		out.append(Rect2(_done.position, _done.size))
	for arrow in _arrows:
		out.append(Rect2(arrow.position, arrow.size))
	return out


func _go_round(by: int) -> void:
	if _turning or _dipping or _round_locked:
		return
	_turning = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var from := _turn
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		_turn = from + by * f
		_jar.rotation.y = _turn * TAU / 6.0
		_lay(), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.tween_callback(func() -> void: _turning = false)


## The fields stand round the belly: the one in front is large and upright, its neighbours go round the side.
func _lay() -> void:
	var c: Vector2 = stage.call("project", AT + Vector3(0.0, 1.55 * (0.42 + 0.30 * float(_pot.get("tall", 0.0))), 0.0))
	var wide := 150.0 + 110.0 * float(_pot.get("wide", 0.0))
	for i in _fields.size():
		var tile: Tile = _fields[i]["tile"]
		var a := (i + _turn) * TAU / 6.0
		tile.visible = cos(a) > 0.15
		tile.scale = Vector2(maxf(0.1, cos(a)), 1.0) * lerpf(0.62, 0.86, maxf(0.0, cos(a)))
		tile.pivot_offset = tile.size * 0.5
		tile.position = c + Vector2(sin(a) * wide, 0.0) - tile.size * 0.5
		tile.letter.visible = cos(a) > 0.9 or cos(a) > 0.4 and not _turning
		tile.still = cos(a) < 0.9


func _front() -> Tile:
	for one in _fields:
		if not (one["tile"] as Tile).still:
			return one["tile"]
	return null


func _on_field(tile: Tile) -> void:
	if _busy or _round_locked or _dipping or _turning or _round == 6:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.shake()
		if ListenManager.base_id(tile.item) != ListenManager.base_id(item):
			name_it(tile.item)
			_doel.call("say", dots_line(), "", 2.4)
		else:
			_doel.call("say", "sh_look_arm", "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	name_it(item)
	_doel.call("hide_help")
	_dipping = true
	tile.glow = 1.0
	tile.queue_redraw()
	_retask("একটা রং ছোঁও")
	_ask_again.call_deferred()


func _dip(i: int) -> void:
	_bowls[i].hop()
	if not _dipping or _round_locked:
		return
	_round_locked = true
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if _round < 5:
		var tile := _front()
		tile.glow = 0.0
		tile.queue_redraw()
		tile.picture.self_modulate = Color.WHITE.lerp(COLOURS[i], 0.55)     # (pale: the letter stays easy to read)
		var medals: Array = _pot.get("medals", []) if _round > 1 else []
		medals.append([tile.item, i])
		_pot["medals"] = medals
		joy(tile.middle())
	else:
		_pot["glaze"] = i
		_pot["pattern"] = 0
		var coat := create_tween()
		coat.tween_property(_clay(), "shader_parameter/color", COLOURS[i].darkened(0.12), 1.0)
		coat.parallel().tween_property(_clay(), "shader_parameter/roughness", 0.22, 1.0)
		joy(Vector2(800, 420))
	SaveManager.set_setting(Potter.KEY, _pot)
	var on := create_tween()
	on.tween_interval(1.6)
	on.tween_callback(_round_done)


func _choice_control(_item: String) -> Control:
	if _round == 6:
		return _done if _tried else (_signs[1] if not _signs.is_empty() else null)
	if _dipping:
		return _bowls[2]
	var tile := _front()
	return tile if tile and tile.item == str(_current.get("correct", "")) else (_arrows[0] if not _arrows.is_empty() else null)


func right_move() -> Array:
	if _round_locked or _round == 0 or _turning:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to := _choice_control("")
	return ["tap", to.position + to.size * 0.5, Vector2.ZERO] if to else ["", Vector2.ZERO, Vector2.ZERO]
