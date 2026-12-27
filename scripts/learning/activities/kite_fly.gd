extends "res://scripts/learning/activities/medals.gd"
## ঘুড়ি ওড়াই (levels 1.12, 1.18, 1.20) - high over the village the child's own kite is on the finger: where the
## finger goes the kite sails, up, down and to the sides, banking in the wind. Ribboned gates hang in the sky, each
## round a letter; the kite is flown through the one that is heard. Beside a gate is no mistake: only a gate that was
## flown through counts, and a touch on a gate lets the kite find the way itself. Every right gate gives the tail a new
## ribbon, the clouds part, and another side of the village lies below. `dots_last`: at the end two clouds, with
## nothing but dots in them: whoever hears the letter thinks of its dots.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const EYE := Vector3(0.0, 9.6, 9.0)
const PITCH := -0.30
const FOV := 50.0
const DEEP := 6.4                     # the gates and the kite hang so far before the eye
const HOME := Vector3(0.0, -1.7, 0.0)
const TURNS: Array[float] = [-0.46, -0.20, 0.06, 0.30, 0.52]

var dots_last: bool = false
## Letters that only stand beside the asked ones.
var beside: Array = []
var _kite: Node3D
var _line: MeshInstance3D
var _at := HOME                       # all in the plane before the eye: x, y, and z towards it
var _want := HOME
var _speed := Vector3.ZERO
var _yaw: float = TURNS[0]
var _free_at: float = 0.0             # after a wrong gate the kite is blown out of it first
var _won: int = 0
var _veils: Array[Node3D] = []        # two clouds before the next side of the village
var _others: Array[Node3D] = []


func _ready() -> void:
	game_title = "ঘুড়ি ওড়াই"
	many = 5
	choices = 3
	task_find = "শুনে ঠিক চাকতিতে ওড়াও"
	super._ready()


func _make_place() -> void:
	place = Preset.build(stage, "sky")
	# More of the village: the rail halt, the fair, the maktab, the bamboo bridge, rows of rice, the kites of others.
	for one: Array in [["station", Vector3(9.4, 0.0, -11.0), 0.85, -0.3], ["fair_tent", Vector3(-11.4, 0.0, -15.6), 1.1, 0.3], ["fair_tent", Vector3(-9.0, 0.0, -17.6), 0.9, 0.2], ["ferris_stand", Vector3(-15.0, 0.0, -14.4), 1.0, 0.4], ["ferris_wheel", Vector3(-15.0, 6.55, -14.4), 1.0, 0.4],
			["maktab", Vector3(3.6, 0.0, -17.4), 1.0, 0.0], ["bridge_bamboo", Vector3(-3.4, 0.05, -8.6), 1.0, PI * 0.5], ["haystack", Vector3(1.0, 0.0, -14.4), 1.2, 0.0]]:
		place.call("put", one[0], (one[1] as Vector3) + Vector3(0.0, -5.96, 0.0), one[2], one[3], stage.world)
	for k in 24:
		(stage.call("add_nature", "rice_a" if k % 3 else "rice_b", Vector3(2.6 + 1.5 * (k % 6), -5.95, -8.4 - 1.1 * (k / 6)), 1.3, k * 1.7) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 3:
		var other := Kite.build(place, 0.8, false, ["kite_a", "kite_c", "kite_b"][k])
		other.position = [Vector3(-9.0, 7.4, -9.0), Vector3(1.4, 8.4, -15.0), Vector3(10.5, 7.0, -8.0)][k]
		_others.append(other)
	_kite = Kite.mine(place, 0.80)
	_line = Kite.string(place)
	for side: float in [-1.0, 1.0]:
		var veil := place.call("cloud", Vector3.ZERO, 0.8, Color.WHITE, place) as Node3D
		veil.set_meta("x", side * 8.2)
		veil.set_meta("side", side)
		_veils.append(veil)
	var sky := Control.new()
	sky.size = BASE_SIZE
	sky.gui_input.connect(_on_sky)
	_root.add_child(sky)
	_aim()


func _seat() -> void:
	_doel3d = stage.call("add_doel", _frame() * Vector3(-1.9, -1.6, 0.4), 1.25, 0.4)
	stage.call("play_anim", _doel3d, ["Fly"] as Array[String])
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(250, 800))
	_doel.set("bubble_offset", Vector2(-120, -170))


## The plane before the eye, its middle.
func _frame() -> Transform3D:
	var look := Basis.from_euler(Vector3(PITCH, _yaw, 0.0))
	return Transform3D(look, EYE - look.z * DEEP)


func _aim() -> void:
	var look := Basis.from_euler(Vector3(PITCH, _yaw, 0.0))
	stage.call("look", EYE, EYE - look.z * 10.0, FOV)


func _on_sky(event: InputEvent) -> void:
	var at := Vector2.ZERO
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		at = (event as InputEventMouseButton).position
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		at = (event as InputEventMouseMotion).position
	else:
		return
	_still = 0.0
	var hit: Vector3 = _frame().affine_inverse() * (stage.call("before", at, DEEP) as Vector3)
	_want = Vector3(clampf(hit.x, -4.4, 4.4), clampf(hit.y, -2.3, 1.5), 0.0)


func _medal_size() -> float:
	return 0.98


func _spot(i: int, n: int) -> Transform3D:
	var x := (0.5 * (n - 1) - i) * (4.6 if n == 2 else 3.3)
	return _frame() * Transform3D(Basis.from_euler(Vector3(0.0, -0.10 * x, 0.0)), Vector3(x, -0.05 + (0.35 * sin(_round * 1.7 + i * 2.4) if absf(x) > 0.1 else 0.0), -0.25))


func _last_clouds() -> bool:
	return dots_last and _round == rounds_total


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	if _last_clouds():
		place.call("cloud", Vector3(0.0, -0.62, -0.35), 1.15, Color.WHITE, node)
		return node
	place.call("put", "sky_ring", Vector3.ZERO, 0.86, 0.0, node)
	for side: float in [-1.0, 1.0]:
		Kite.add_ribbon(place, node, Kite.RIBBONS[(i + _round) % 3], Vector3(side * 0.98, -0.40, 0.0), 0.62, i * 2.0 + side)
	return node


## In the last clouds stand the letter's dots alone.
func medal(id: String, size_: float, on: Node3D) -> Node3D:
	if not _last_clouds():
		return super.medal(id, size_, on)
	var face := Node3D.new()
	face.name = "Face"
	on.add_child(face)
	var dots: int = Letters3D.parts(letter_text(id))["dots"].size()
	for k in dots:
		place.call("put", "dot_gem", Vector3((k - 0.5 * (dots - 1)) * 0.62, 0.0, 0.45), 1.9, 0.0, face)
	return face


## Two gates first, then three; in the clouds two letters that differ in the number of their dots.
func _make_question(count: int) -> Dictionary:
	var asked := super._make_question(2 if _round <= 2 else count)
	var id := str(asked["correct"])
	if _last_clouds():
		var others := _pool.filter(func(one: String) -> bool: return Letters3D.parts(letter_text(one))["dots"].size() != Letters3D.parts(letter_text(id))["dots"].size())
		asked["choices"] = [id, others.pick_random()] if not others.is_empty() else asked["choices"]
		(asked["choices"] as Array).shuffle()
	elif not beside.is_empty() and _round > 2:
		asked["choices"] = _pool + beside.slice(0, 1)
		(asked["choices"] as Array).shuffle()
	return asked


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_want = HOME
	if _last_clouds():
		_doel.call("say", "fly_cloud", "", 5.0)


## A touch on a gate: the kite sails there by itself.
func _pick(i: int) -> void:
	if i < _marks.size() and not _round_locked:
		var to: Vector3 = _frame().affine_inverse() * (_marks[i]["node"] as Node3D).position
		_want = Vector3(to.x, to.y, 0.0)
		_still = 0.0


func _bad(i: int) -> void:
	super._bad(i)
	_free_at = _clock + 1.6
	_want = HOME


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _doel3d, "WingCelebrate", 1.2, "Fly")
	AudioManager.play_coin_sound()
	for k in 3:
		place.call("sparkle", node.position + stage.camera.global_basis * Vector3(cos(k * 2.1), sin(k * 2.1), 0.3) * 0.8, 10)
	_won += 1
	# One more ribbon for the tail.
	var side := 1.0 if _won % 2 == 0 else -1.0
	var more := Kite.add_ribbon(place, _kite, Kite.RIBBONS[_won % 3], Vector3(side * (0.12 + 0.05 * _won), -0.66 + 0.05 * _won, 0.0), 0.05, _won * 1.3)
	create_tween().tween_property(more, "scale", Vector3.ONE * 0.62, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_want = Vector3(clampf(_at.x * 0.4, -1.5, 1.5), 1.0, 0.0)
	var on := create_tween()
	on.tween_interval(1.1)
	on.tween_callback(func() -> void:
		for one in _marks:
			if is_instance_valid(one["node"]):
				create_tween().tween_property(one["node"], "scale", Vector3.ONE * 0.02, 0.3)
		_want = HOME)
	on.tween_interval(0.3)
	if _round < rounds_total:
		var to: float = TURNS[_round % TURNS.size()]
		on.tween_method(func(yaw: float) -> void:
			_yaw = yaw
			_aim(), _yaw, to, 1.5).set_trans(Tween.TRANS_SINE)
		on.parallel().tween_method(_part_clouds, 0.0, 1.0, 1.5)
	on.tween_callback(_round_done)


## The two clouds come before the picture and part again.
func _part_clouds(f: float) -> void:
	for veil in _veils:
		veil.set_meta("x", float(veil.get_meta("side")) * lerpf(8.2, 2.1, sin(PI * f)))


func _process(delta: float) -> void:
	super._process(delta)
	if _kite == null:
		return
	# Light and a little late, as a kite is: a spring, and the wind.
	var wind := Vector3(0.20 * sin(_clock * 0.9), 0.13 * sin(_clock * 1.7), 0.0)
	var step := minf(delta, 0.05)
	_speed += ((_want + wind - _at) * 5.2 - _speed * 3.1) * step
	_at += _speed * step
	var frame := _frame()
	_kite.position = frame * _at
	_kite.basis = (frame.basis * Basis.from_euler(Vector3(-0.10 - clampf(_speed.y * 0.07, -0.3, 0.3), 0.0, clampf(-_speed.x * 0.16, -0.7, 0.7) + 0.05 * sin(_clock * 2.3)))).scaled_local(Vector3.ONE * 0.80)
	Kite.draw_string(_line, frame * Vector3(0.6, -4.4, 1.6), _kite.position - frame.basis.y * 0.08, stage.camera.position, 0.25)
	if _doel3d:
		_doel3d.position = _doel3d.position.lerp(frame * Vector3(clampf(_at.x - 1.5, -3.6, 3.0), clampf(_at.y - 0.25, -1.9, 0.6), 0.5), minf(1.0, delta * 1.8))
		_doel3d.rotation.y = _yaw + 0.35
	for veil in _veils:
		veil.position = frame * Vector3(float(veil.get_meta("x")), -0.4, 1.6)
	for k in _others.size():
		_others[k].rotation = Vector3(-0.15, _yaw, 0.16 * sin(_clock * 0.9 + k * 1.6))
		_others[k].position.y += 0.10 * cos(_clock * 0.8 + k * 2.0) * delta
	if _part != "find" or _round_locked or _clock < _free_at:
		return
	for i in _marks.size():
		var ring: Vector3 = frame.affine_inverse() * (_marks[i]["node"] as Node3D).position
		if Vector2(_at.x - ring.x, _at.y - ring.y).length() < 0.55:
			if _too_early():
				return
			super._pick(i)
			return


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _round != 1 or _round_locked or _still < 2.6 or _kite == null:
		return
	var from: Vector2 = stage.call("project", _kite.position)
	HandArt.draw(ci, from + Vector2(170.0 * sin(t * 1.7), 40.0 - 60.0 * absf(cos(t * 1.7))), 1.0, 1.0, 0.0)
