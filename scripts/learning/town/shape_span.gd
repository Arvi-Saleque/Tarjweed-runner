extends "res://scripts/learning/town/shape_build.gd"
## আলোর সেতু (2.20) - a bridge of light grows piece by piece. Three pale pieces hang before the child, beside each a sign with a face; the right one is touched, it grows firm and
## bright, and the child walks on. A wrong one only trembles: nobody falls, and nobody steps on a letter.

const TownSpan = preload("res://scripts/learning/town/town_span.gd")
const LANES := [2.9, 0.0, -2.9]
const STEP := 3.65

var _pale: Array[Node3D] = []
var _x := 0.0                          # where the child stands now
var _z := 2.2
var _eye := Vector3(0.0, 4.6, 10.2)
var _marks: Control


func _ready() -> void:
	game_title = "আলোর সেতু"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_span"
	answer_size = Vector2(214, 134)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	fixed_places = true
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = TownSpan.build(stage)
	_scene3d = stage
	_child3d = place.hero
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	_build_board()


func _build_board() -> void:
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(func() -> void:       # the posts of the signs
		for i in _answers.size():
			if is_instance_valid(_answers[i]) and i < _pale.size() and _answers[i].modulate.a > 0.02:
				var foot: Vector2 = stage.call("project", _pale[i].position + Vector3(1.42, 0.1, -0.9))
				var top := Vector2(foot.x, _answers[i].middle().y)
				_marks.draw_line(foot, top, Color(0.60, 0.40, 0.10, _answers[i].modulate.a), 11.0, true)
				_marks.draw_line(foot, top, Color(0.98, 0.78, 0.32, _answers[i].modulate.a), 6.0, true))
	board.add_child(_marks)
	_look_on(1.0)


func _start_round(question: Dictionary) -> void:
	super(question)
	_pale.clear()
	for i in _answers.size():
		_answers[i].carries = false
		var piece: Node3D = place.put("town_lightstep", Vector3(LANES[i], -0.55, _z - STEP - (0.6 if _round == 1 else 0.0)), 0.86, 0.0, stage.world)
		_pale.append(piece)
	_hang()


func _hang() -> void:
	for i in _answers.size():
		if is_instance_valid(_answers[i]) and i < _pale.size() and not _round_locked:
			var at: Vector2 = stage.call("project", _pale[i].position + Vector3(1.42, 2.55, -0.9))
			_answers[i].position = at - _answers[i].size * 0.5
			_answers[i].home = _answers[i].position
	_marks.queue_redraw()


func _answer_tile(tile: Tile) -> void:
	if not (_busy or _round_locked) and not _right(tile):
		var piece := _pale[_answers.find(tile)]
		var shake := create_tween()
		for a: float in [0.06, -0.06, 0.04, 0.0]:
			shake.tween_property(piece, "rotation:z", a, 0.09)
	super(tile)


func _mix_answers() -> int:
	return _mix_faces(_answers) if not _busy else 0


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	hold = true
	var k := 0
	for n in _answers.size():
		if _right(_answers[n]):
			k = n
	var piece := _pale[k]
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	joy(from)
	place.add_glow(piece.position + Vector3(0.0, 0.7, 0.0), Vector2(4.4, 2.4), Color("9CF2FF"), false, null, 0.35)
	var go := create_tween()
	go.tween_property(piece, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.parallel().tween_property(piece, "scale", piece.scale / 0.86, 0.45)
	for n in _pale.size():
		if n != k:
			go.parallel().tween_property(_pale[n], "position:y", -9.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.tween_callback(func() -> void: _walk(Vector3(LANES[k], 0.0, piece.position.z), 1.0, 0.75))
	go.tween_interval(1.0)
	go.tween_property(piece, "position:y", -0.16, 0.10)      # the piece gives way a little under the feet, and carries
	go.tween_property(piece, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if i == rounds_total - 1:
		go.tween_callback(func() -> void: _walk(Vector3(0.0, 0.0, -24.0), 1.8))
		go.tween_interval(1.7)
		go.tween_callback(func() -> void:
			_doel.call("say", "sh_span_done", "", 3.0)
			place.sparkle(Vector3(0.0, 2.0, -24.0), 30))
		go.tween_interval(2.8)
	go.tween_callback(_round_done)


func _walk(to: Vector3, seconds: float, jump: float = 0.0) -> void:
	var hero: Node3D = place.hero
	var way := to - hero.position
	Stage3D.play_anim(hero, ["Walk"] as Array[String])
	create_tween().tween_property(hero, "rotation:y", atan2(way.x, way.z), 0.2)
	var go := create_tween()
	var from := hero.position
	go.tween_method(func(f: float) -> void:      # (over the gap it jumps, and lands softly)
		var g := clampf((f - 0.25) / 0.6, 0.0, 1.0)
		hero.position = from.lerp(to, f) + Vector3.UP * jump * 4.0 * g * (1.0 - g), 0.0, 1.0, seconds)
	if jump > 0.0:
		go.tween_callback(func() -> void:
			AudioManager.play_impact()
			place.sparkle(to + Vector3(0.0, 0.2, 0.3), 12))
		go.tween_property(hero, "scale:y", hero.scale.y * 0.90, 0.08)
		go.tween_property(hero, "scale:y", hero.scale.y, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void: Stage3D.play_anim(hero, ["Idle"] as Array[String]))
	_x = to.x
	_z = to.z


func _look_on(f: float) -> void:
	var hero: Node3D = place.hero
	_eye = _eye.lerp(Vector3(hero.position.x * 0.45, 4.7, hero.position.z + 8.4), f)
	stage.call("look", _eye, Vector3(_eye.x, 2.3, _eye.z - 11.4), 44.0)
	var there := hero.position + Vector3(1.5, 1.1 + 0.15 * sin(_clock * 2.2), -0.7)
	_doel3d.position = _doel3d.position.lerp(there, f)


func _process(delta: float) -> void:
	super(delta)
	if _marks == null:
		return
	_look_on(1.0 - exp(-3.0 * delta))
	_hang()
