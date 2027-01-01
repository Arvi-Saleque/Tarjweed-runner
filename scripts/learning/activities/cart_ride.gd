extends "res://scripts/learning/activities/medals.gd"
## গরুর গাড়ির অভিযান (level 1.15) - the child rides on the bullock cart of the fair along a real village road (OxRoad). Four
## times the road parts; over every way hangs a sign, and the one that is heard is touched, or the finger is drawn
## to its side. The cart turns into that way and they come together again. A wrong way: the cart stops after a few steps
## and comes back. In the bend a row of ants crosses, and the cart waits by itself: what the stage's first true story
## taught is done here.
##
## `turns`: for each parting [the letters it may ask for, all the signs]; [] : the weakest letter of `hard`.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const OxRoad = preload("res://scripts/learning/stage/ox_road.gd")
const OxCart = preload("res://scripts/learning/stage/ox_cart.gd")
const PACE := 3.3                      # metres a second
const STOP := 2.0                      # so far before a parting the cart waits
const SIGN := 4.3                      # and the signs hang so far after it

var turns: Array = []
var hard: Array = []
var _cart: Node3D
var _life: Node3D
var _driver: Dictionary = {}
var _s: float = 1.0                    # where the cart is on the road
var _arm: float = 0.0
var _to: float = 1.0                   # where it goes now
var _speed: float = 0.0
var _then: Callable
var _arms: Array[int] = []             # the ways that have a sign now
var _busy: bool = true
var _passing: bool = false            # the ants cross
var _wanted: int = -1                  # touched while the cart still came nearer
var _eye := Vector3.ZERO
var _eye_at := Vector3.ZERO
var _swipe := Vector2.ZERO
var _dust: float = 0.0
var _ants: Array[Dictionary] = []


func _ready() -> void:
	game_title = "গরুর গাড়ির অভিযান"
	many = 4
	choices = 3
	task_find = "শুনে পথ বাছো"
	comes_by_itself = true
	super._ready()


func _make_place() -> void:
	place = Preset.build(stage, "roads")
	_life = place.get("life")
	_cart = OxCart.build(place, 0.82)
	_hero = place.call("add_hero", Vector3.ZERO, 0.0, 1.05, "Sit")
	_hero.reparent(_cart, false)
	_hero.position = Vector3(-1.20, 0.93, 0.34)
	_hero.rotation.y = -PI * 0.5
	_hero.scale = Vector3.ONE * _hero.scale.x / 0.82
	_driver = _life.call("add", "boatman", Vector3.ZERO, "stay", {"size": 0.98, "clips": ["sit"], "near": 0.0})
	for k in 8:
		_ants.append(_life.call("add", "ant", Vector3(0.0, 0.03, 0.0), "stay", {"size": 0.34, "clips": ["idle"], "first": "carry", "near": 0.0, "far": false}))
	_life.call("ready_up")
	_lay_ants(0.0)
	_move(0.0)
	_eye = _eye_place()
	_eye_at = _eye_goal()
	stage.call("look", _eye, _eye_at, 46.0)
	var road := Control.new()
	road.size = BASE_SIZE
	road.gui_input.connect(_on_road)
	_root.add_child(road)


func _seat() -> void:
	_doel3d = stage.call("add_doel", OxRoad.at(7.0).origin + Vector3(0.0, 2.6, 0.0), 1.7, 0.0)
	stage.call("play_anim", _doel3d, ["Fly"] as Array[String])
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(260, 790))
	_doel.set("bubble_offset", Vector2(-110, -150))


# The cart on its road -----------------------------------------------------------

func _move(delta: float) -> void:
	var left := _to - _s
	var goal := signf(left) * PACE * clampf(absf(left) / 1.6, 0.16, 1.0) if absf(left) > 0.02 else 0.0
	_speed = move_toward(_speed, goal, delta * 5.0)
	var step := _speed * delta
	if absf(left) <= maxf(0.02, absf(step)):
		step = left
	_s += step
	var here := OxRoad.on(_s, _arm)
	var ahead := OxRoad.on(_s + OxCart.LONG * 0.82, _arm)
	var way := ahead - here
	here.y = place.call("ground", here.x, here.z)
	ahead.y = place.call("ground", ahead.x, ahead.z)
	var beyond := OxRoad.on(_s + OxCart.LONG * 0.82 + 0.8, _arm) - ahead
	_cart.call("stand", here, way, ahead, Vector3(beyond.x, 0.0, beyond.z))
	_cart.call("roll", step)
	var seat: Vector3 = _cart.transform * Vector3(-1.20, 0.90, -0.36)
	_driver["pos"] = seat
	_driver["yaw"] = atan2(way.x, way.z)
	if _then.is_valid() and absf(_to - _s) < 0.03:
		var then := _then
		_then = Callable()
		_speed = 0.0
		_cart.call("walk", false)
		then.call()


func _drive(to: float, then: Callable) -> void:
	_to = to
	_then = then
	_cart.call("walk", true)


func _eye_place() -> Vector3:
	if _passing:   # (down to the ants, from the inside of the bend)
		var here := OxRoad.at(OxRoad.ANTS)
		return here.origin - here.basis.x * 2.6 - here.basis.z * 3.4 + Vector3(0.0, 2.3, 0.0)
	var back := OxRoad.at(maxf(-6.0, _s - 7.3))
	return back.origin + back.basis.x * 0.9 + Vector3(0.0, 5.0, 0.0)


func _eye_goal() -> Vector3:
	if _passing:
		return OxRoad.at(OxRoad.ANTS).origin + Vector3(0.0, 0.55, 0.0) + OxRoad.at(OxRoad.ANTS).basis.z * 0.8
	return OxRoad.at(_s + 5.2).origin + Vector3(0.0, 2.25, 0.0)


# The partings -------------------------------------------------------------------

func _medal_size() -> float:
	return 1.16


func _fork() -> float:
	return OxRoad.FORKS[clampi(_round - 1, 0, 3)]


func _spot(i: int, _n: int) -> Transform3D:
	var s := _fork() + SIGN
	return Transform3D(OxRoad.at(s).basis, OxRoad.on(s, _arms[i]) + Vector3(0.0, 3.05, 0.0))


## A bamboo gate over the way, the sign hangs in it.
func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "letter_gate", Vector3(0.0, -3.05, -0.12), 1.12, 0.0, node)
	return node


func _come(_i: int) -> void:
	pass   # (they stand there when the cart comes)


func _make_question(count: int) -> Dictionary:
	if turns.size() < _round:
		return super._make_question(count)
	var turn: Array = turns[_round - 1]
	var asked := ""
	var ids: Array[String] = []
	if turn.is_empty():
		var old: Array[String] = []
		old.assign(hard)
		old.shuffle()
		old.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		asked = old[0]
		ids = [asked]
		ids.append_array(Mastery.confusable(asked, old).slice(0, 2))
		for one in old:
			if ids.size() < 3 and not ids.has(one):
				ids.append(one)
	else:
		asked = str((turn[0] as Array).pick_random())
		ids.assign(turn[1])
	ids.shuffle()
	return {"correct": asked, "choices": ids}


func _start_round(question: Dictionary) -> void:
	_arms.assign([1, -1] if (question["choices"] as Array).size() == 2 else [1, 0, -1])   # (the first at the right)
	if _round == 1:
		_arms.assign([1, -1])          # (the first parting has two ways only)
		if (question["choices"] as Array).size() > 2:
			question["choices"] = [question["correct"], (question["choices"] as Array).filter(func(id: String) -> bool: return id != str(question["correct"]))[0]]
	super._start_round(question)
	_busy = true
	_wanted = -1
	var there := func() -> void:
		_busy = false
		_still = 0.0
		if _wanted >= 0:
			_pick(_wanted)
	if _round == 3 and _s < OxRoad.ANTS:
		_arm = 0.0
		_drive(OxRoad.ANTS - 4.6, func() -> void: _let_them_pass(func() -> void: _drive(_fork() - STOP, there)))
	else:
		_drive(_fork() - STOP, there)


## (On the long way round the bend the name is said when the parting is near.)
func _say_current() -> void:
	if _round == 3 and _busy and _s < OxRoad.ANTS + 1.0:
		_name_hint.visible = false
		_open_at = INF
		return
	super._say_current()


func _pick(i: int) -> void:
	if i >= _marks.size() or _round_locked:
		return
	if _busy:
		_wanted = i
		return
	super._pick(i)


func _good(i: int) -> void:
	_arm = float(_arms[i])
	stage.call("act", _doel3d, "WingCelebrate", 1.0, "Fly")
	_drive(_fork() + OxRoad.PART + 0.4, func() -> void:
		_arm = 0.0
		_round_done())


## A few steps into the wrong way, and back.
func _bad(i: int) -> void:
	_busy = true
	_arm = float(_arms[i])
	super._bad(i)
	_drive(_fork() + 1.3, func() -> void:
		var wait := create_tween()
		wait.tween_interval(0.5)
		wait.tween_callback(func() -> void:
			_drive(_fork() - STOP, func() -> void:
				_arm = 0.0
				_busy = false)))


## The row of ants crosses the road, from the inside of the bend to the outside.
func _lay_ants(f: float) -> void:
	var here := OxRoad.at(OxRoad.ANTS)
	for k in _ants.size():
		var x := lerpf(-3.4, 7.4, f) - 0.52 * k
		_ants[k]["pos"] = here.origin + here.basis.x * x + here.basis.z * 0.12 * sin(k * 1.3) + Vector3(0.0, 0.03, 0.0)
		_ants[k]["yaw"] = atan2(here.basis.x.x, here.basis.x.z)


func _let_them_pass(then: Callable) -> void:
	_passing = true
	_doel.call("say", "cr_ants", "", 4.4)
	for one in _ants:
		_life.call("play", one, "carry")
		one["wait"] = 99.0
	var go := create_tween()
	go.tween_method(_lay_ants, 0.0, 1.0, 5.2)
	go.tween_callback(func() -> void:
		_passing = false
		then.call()
		_open_at = _clock + 0.2
		super._say_current())


func _finish() -> void:
	# To the road of the fair, and the driver's thanks.
	_busy = true
	_drive(OxRoad.END, func() -> void:
		ListenManager.speech.drop(_doel)
		VoiceLinesScript.play_next("cr_done")
		_life.call("play", _driver, "sit")
		for k in 4:
			place.call("sparkle", _cart.position + Vector3(randf_range(-1.0, 1.0), 2.0, randf_range(-1.0, 1.0)), 10)
		_thanks())


func _thanks() -> void:
	await get_tree().create_timer(2.0).timeout
	while is_inside_tree() and ListenManager.speech.is_busy():
		await get_tree().process_frame
	if is_inside_tree():
		super._finish()


## A finger drawn to the left, to the right or up takes that way.
func _on_road(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	var button := event as InputEventMouseButton
	if button.pressed:
		_swipe = button.position
		return
	var by := button.position - _swipe
	if by.length() < 90.0:
		return
	var arm := signi(int(by.x)) if absf(by.x) > absf(by.y) else 0
	var i := _arms.find(arm)
	if i >= 0:
		_pick(i)


func _process(delta: float) -> void:
	super._process(delta)
	if _cart == null:
		return
	if _busy:
		_round_started = _clock          # (on the way there is nothing to be helped with)
	var step := minf(delta, 0.05)
	_move(step)
	var quick := minf(1.0, step * 2.2)
	_eye = _eye.lerp(_eye_place(), quick)
	_eye_at = _eye_at.lerp(_eye_goal(), quick)
	stage.call("look", _eye, _eye_at, 46.0)
	if not _marks.is_empty() and not _busy and _round_locked and _s > _fork() + SIGN + 1.6:   # (what lies behind the cart is not wanted before the eye)
		for one in _marks:
			if is_instance_valid(one["node"]) and not one.has("gone"):
				one["gone"] = true
				create_tween().tween_property(one["node"], "scale", Vector3.ONE * 0.02, 0.35)
	if absf(_speed) > 0.5:
		_dust -= delta
		if _dust <= 0.0:
			_dust = 0.16
			for side: float in [-0.72, 0.72]:
				place.call("puff", _cart.transform * Vector3(0.5, 0.1, side), Vector3(0.0, 0.25, 0.0), 0.26, 1.0, Color(0.86, 0.74, 0.56, 0.42))
	if _doel3d:
		var before := OxRoad.at(_s + 6.0)
		var to := before.origin + before.basis.x * 1.9 + Vector3(0.0, 2.1 + 0.15 * sin(_clock * 2.0), 0.0)
		_doel3d.position = _doel3d.position.lerp(to, minf(1.0, delta * 1.6))
		_doel3d.rotation.y = lerp_angle(_doel3d.rotation.y, atan2(before.basis.z.z, -before.basis.z.x), minf(1.0, delta * 3.0))


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _busy or _round_locked or _round != 1 or _still < 2.6:
		return
	for one in _marks:
		var button: Button = one["button"]
		HandArt.draw_ripple(ci, button.position + button.size * 0.5, fmod(t * 0.9, 1.0), 1.4)
