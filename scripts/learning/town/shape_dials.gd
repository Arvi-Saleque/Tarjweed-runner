extends "res://scripts/learning/town/shape_build.gd"
## চাকতির তালা (2.17) - the lock inside the cupboard: wooden drums with faces on them. The child rolls the drum (a finger up or down, or the arrows) until the face that is asked
## for stands in the middle, and presses the green button; a bolt slides away. First one drum, then two, then three.

const FRONT := preload("res://assets/premium/ui/play/T_TownCogboard.webp")
const DRUM := preload("res://assets/premium/ui/play/T_TownDrum.webp")
const BOLT := preload("res://assets/premium/ui/play/T_TownBolt.webp")
const GROUPS := [[0, 1], [1, 2], [1, 2], [3, 3], [3, 3], [3, 3]]     # for each round: the first round of its lock, and how many drums it has
const STEP := 128.0

var _drums: Array[Control] = []        # what rolls in each window, its faces are its children
var _windows: Array[Control] = []
var _faces: Array = []                 # for each drum its items
var _roll: Array[float] = []           # which face stands in the middle (glides)
var _want: Array[int] = []
var _bolts: Array[TextureRect] = []
var _ok: Button
var _arrows: Array[Tile] = []
var _drag := INF
var _rims: Array[Control] = []
var _moved := 0.0


func _ready() -> void:
	game_title = "চাকতির তালা"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_dials"
	fixed_places = true
	super._ready()


func _build_board() -> void:
	add_picture(FRONT, Rect2(330, 214, 1000, 452))
	for i in 6:                              # the bolts below, one goes with every right face
		_bolts.append(add_picture(BOLT, Rect2(380.0 + 152.0 * (5 - i), 676, 150, 52)))
	_ok = Kit.RoundButton.new().setup("green", 140.0, "s_check", 0.62)
	_ok.name = "Ok"
	_ok.position = Vector2(760, 746)
	_ok.pressed.connect(_press_ok)
	board.add_child(_ok)


func _now() -> int:
	return _round - 1 - int(GROUPS[_round - 1][0])


func _start_round(question: Dictionary) -> void:
	_busy = false
	if _now() == 0:
		_make_lock(int(GROUPS[_round - 1][1]))
	var item := str(question["correct"])
	_retask({"initial": "শুরুর চেহারাটা সামনে আনো", "medial": "মাঝের চেহারাটা সামনে আনো", "final": "শেষের চেহারাটা সামনে আনো"}.get(ListenManager.form_of(item).get_slice("_", 0), "ঠিক চেহারাটা সামনে আনো"))
	for k in _windows.size():
		_windows[k].modulate = Color.WHITE if k == _now() else (Color(0.80, 1.0, 0.82) if k < _now() else Color(0.62, 0.60, 0.62))
	var x := _windows[_now()].position.x + _windows[_now()].size.x * 0.5
	for a in 2:
		_arrows[a].put(Vector2(x + 164.0 * (1 if a == 0 else -1), 440.0))
		_arrows[a].move_to_front()


## A lock with so many drums; the faces of each are chosen for the question it will have.
func _make_lock(many: int) -> void:
	clear(_windows)
	_rims.clear()
	clear(_arrows)
	_drums.clear()
	_faces.clear()
	_roll.clear()
	_want.clear()
	for k in many:
		var item := str(_plan[_round - 1 + k][1])
		var letter := ListenManager.base_id(item)
		var form := ListenManager.form_of(item)
		var items: Array[String] = [item]
		for f in ListenManager.real_forms(letter):
			if f.get_slice("_", 0) != form.get_slice("_", 0):
				items.append(ListenManager.form_item(letter, f))
		for other in brothers(letter):
			if items.size() < 5 and ListenManager.real_forms(other).has(form):
				items.append(ListenManager.form_item(other, form))
		items.shuffle()
		if items[0] == item:
			items.append(items.pop_front())
		_faces.append(items)
		_roll.append(0.0)
		_want.append(0)
		var window := Control.new()
		window.size = Vector2(236, 352)
		window.position = Vector2(830.0 + ((many - 1) * 0.5 - k) * 296.0 - 118.0, 264)
		window.clip_contents = true
		window.gui_input.connect(_on_drum.bind(k))
		board.add_child(window)
		add_picture(DRUM, Rect2(-2, -10, 240, 372), window)
		var drum := Control.new()
		drum.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.add_child(drum)
		for one: String in items:
			var face := Tile.new().setup(TILE, Vector2(150, 150))
			face.still = true
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			letter_on(face, one)
			drum.add_child(face)
		var rims := Control.new()          # a milled brass rim at both sides: it runs with the drum
		rims.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rims.draw.connect(func() -> void:
			for x: float in [0.0, 206.0]:
				rims.draw_rect(Rect2(x, 0, 30, 352), Color("C98A1E"))
				rims.draw_rect(Rect2(x + 4, 0, 9, 352), Color("FFE08A"))
				for n in 17:
					var g := fposmod(n / 17.0 - _roll[k] * 0.25, 1.0)
					var y := 176.0 - 176.0 * cos(g * PI)
					rims.draw_rect(Rect2(x, y - 2.0, 30, 2.0 + 5.0 * sin(g * PI)), Color(0.42, 0.25, 0.05, 0.75))
			rims.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(236, 0), Vector2(236, 70), Vector2(0, 70)]), PackedColorArray([Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]))
			rims.draw_polygon(PackedVector2Array([Vector2(0, 282), Vector2(236, 282), Vector2(236, 352), Vector2(0, 352)]), PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.45)])))
		window.add_child(rims)
		_rims.append(rims)
		_windows.append(window)
		_drums.append(drum)
	for a in 2:                              # one step on, one step back
		var arrow := new_tile("", Vector2.ZERO, 104.0, CHIP)
		var sign_ := Control.new()
		sign_.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_.draw.connect(func() -> void:
			var up := -1.0 if a == 0 else 1.0
			sign_.draw_colored_polygon(PackedVector2Array([Vector2(52, 52 + 23 * up), Vector2(27, 52 - 16 * up), Vector2(77, 52 - 16 * up)]), Kit.GREEN))
		arrow.add_child(sign_)
		arrow.pressed.connect(func() -> void: _step(1 if a == 0 else -1))
		_arrows.append(arrow)
	_hang()


func _step(by: int) -> void:
	if _busy or _round_locked:
		return
	_want[_now()] += by
	AudioManager.play_ui_sound(AudioManager.ui_click)


func _on_drum(event: InputEvent, k: int) -> void:
	if _busy or _round_locked or k != _now() or not (event is InputEventMouse):
		return
	var y := (event as InputEventMouse).position.y
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag = y
			_moved = 0.0
		else:
			_drag = INF
			_want[k] = roundi(_roll[k])
	elif event is InputEventMouseMotion and _drag != INF:
		_roll[k] -= (y - _drag) / STEP
		_moved += absf(y - _drag)
		_drag = y
		_want[k] = roundi(_roll[k])


func _hang() -> void:
	for k in _drums.size():
		var n: int = _faces[k].size()
		for i in n:
			var off := fposmod(i - _roll[k] + n * 0.5, float(n)) - n * 0.5
			var face := _drums[k].get_child(i) as Control
			face.position = Vector2(118 - 75, 176 - 75 + off * STEP)
			face.scale = Vector2(1.0, clampf(1.0 - 0.42 * absf(off), 0.05, 1.0))
			face.modulate = Color.WHITE.lerp(Color(0.62, 0.52, 0.44, 0.75), clampf(absf(off), 0.0, 1.0))
			face.visible = absf(off) < 1.7


func _standing() -> String:
	var k := _now()
	return _faces[k][posmod(_want[k], _faces[k].size())]


func _press_ok() -> void:
	if _busy or _round_locked or _round == 0:
		return
	var item := str(_current["correct"])
	var there := _standing()
	if there != item:
		mark(item, false, there)
		var face := _drums[_now()].get_child(posmod(_want[_now()], _faces[_now()].size())) as Tile
		face.shake()
		if ListenManager.base_id(there) == ListenManager.base_id(item):
			_doel.call("say", "sh_look_arm", "", 2.6)
		else:
			name_it(there)
			_doel.call("say", dots_line(), "", 2.4)
		return
	_round_locked = true
	mark(item, true)
	name_it(item)
	_doel.call("hide_help")
	AudioManager.play_impact()
	joy(_windows[_now()].position + _windows[_now()].size * 0.5)
	var bolt := _bolts[_round - 1]
	var go := create_tween()
	bolt.modulate = Color(1.5, 1.4, 1.0)
	go.tween_property(bolt, "position:x", bolt.position.x + 60.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(bolt, "modulate:a", 0.0, 0.5)
	go.tween_interval(0.9)
	if _round == rounds_total:
		go.tween_callback(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			_doel.call("say", "sh_dials_done", "", 2.8))
		go.tween_interval(2.8)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	if _drag == INF:
		for k in _roll.size():
			_roll[k] = lerpf(_roll[k], float(_want[k]), 1.0 - exp(-10.0 * delta))
	_hang()
	for rim in _rims:
		if is_instance_valid(rim):
			rim.queue_redraw()


## (Doel's words lie on no drum.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for window in _windows:
		if is_instance_valid(window):
			out.append(board.get_transform() * Rect2(window.position, window.size))
	return out


func _choice_control(_item: String) -> Control:
	return _ok if _round > 0 and not _faces.is_empty() and _standing() == str(_current["correct"]) else (_arrows[0] if not _arrows.is_empty() else null)


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to := _choice_control("")
	return ["tap", to.position + to.size * 0.5, Vector2.ZERO]
