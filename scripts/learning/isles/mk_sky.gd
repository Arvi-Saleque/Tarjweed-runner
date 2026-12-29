extends "res://scripts/learning/isles/mk_pick.gd"
## মেঘের গাড়িতে অভিযান (3.27) - inside the red cable car. The door is shut before it goes. It stops twice for a leaf; the rest is only for looking: the falls below, the small dock, white
## clouds all round, and then the sun and the summit. A finger that draws turns the eyes to the side, so do the two arrows; the round button brings them back.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
## Where the car is and what one sees through its window: [place of its floor, looked at].
const LEGS := [
	[Vector3(4.2, 9.6, 3.4), Vector3(11.4, 8.4, -6.0)],
	[Vector3(7.4, 9.7, 5.4), Vector3(11.4, 5.0, -5.6)],
	[Vector3(4.0, 11.0, 22.0), Vector3(-11.0, 1.0, 8.0)],
	[Vector3(14.0, 12.8, 20.0), Vector3(0.0, 9.6, -3.0)],
	[Vector3(24.0, 14.6, 10.0), Vector3(16.0, 15.0, -12.0)],
	[Vector3(17.4, 14.6, 2.4), Vector3(15.0, 15.4, -14.0)],
]
var eye_own := true
var _car: Node3D
var _here := Vector3.ZERO
var _aim := Vector3.ZERO
var _turned := Vector2.ZERO              # how far the child looks to the side
var _near := 0.0                         # 0: all of the car, 1: close to its window
var _white: ColorRect
var _pad: Control
var _home: Button


func _ready() -> void:
	game_title = "মেঘের গাড়িতে অভিযান"
	first_line = "mk_sky"
	task_text = "শুনে ঠিকটা ছোঁও"
	clean_board = true
	spots.assign([Vector2(MID + 350, 776), Vector2(MID, 776), Vector2(MID - 350, 776)])
	super._ready()
	rounds_total = mini(3, items.size())


func _build_scene() -> void:
	TownArea.next_state = {"path": 1, "lift": 1, "car": 0, "compass": 0, "hour": 0.5}
	super._build_scene()
	(place.own["car"] as Node3D).visible = false
	_car = Node3D.new()
	place.add_child(_car)
	place.put("cloud_inside", Vector3.ZERO, 1.0, 0.0, _car)
	place.hero.reparent(_car, false)
	place.hero.position = Vector3(-1.7, 0.0, -0.8)
	place.hero.rotation = Vector3(0.0, PI - 0.25, 0.0)
	place.hero.scale *= 0.92
	place.doel.reparent(_car, false)
	place.doel.position = Vector3(1.5, 1.02, -1.42)
	place.doel.rotation = Vector3(0.0, 0.5, 0.0)
	for one: Array in [[Vector3(16.0, 11.6, 8.0), 1.6], [Vector3(8.0, 11.0, 3.6), 1.5], [Vector3(26.0, 12.0, 0.0), 2.0], [Vector3(3.0, 11.4, 14.0), 1.5]]:
		(stage.call("add_kit", "kit_cloud_c", one[0], one[1], one[0].x, place) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_here = LEGS[0][0]
	_aim = LEGS[0][1]
	_seat()


func _build_board() -> void:
	_white = ColorRect.new()
	_white.color = Color(1.0, 0.98, 0.99, 0.0)
	_white.position = Vector2(-400, -300)
	_white.size = Vector2(2400, 1500)
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_white)
	_pad = Control.new()                   # (what the finger draws on: behind the leaves)
	_pad.size = Vector2(1600, 900)
	_pad.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
			_look_by((event as InputEventMouseMotion).relative * Vector2(-0.0022, -0.0014)))
	board.add_child(_pad)
	for one: Array in [["Left", 120.0, true, 0.22], ["Right", 1370.0, false, -0.22]]:
		var key: Button = Kit.RoundButton.new().setup("cream", 104.0, "s_arrow", 0.6)
		key.name = one[0]
		(key.get("mark") as TextureRect).flip_h = one[2]
		key.position = Vector2(one[1], 480)
		key.modulate.a = 0.82
		key.pressed.connect(func() -> void: _look_to(_turned + Vector2(-float(one[3]), 0.0)))
		board.add_child(key)
	_home = Kit.RoundButton.new().setup("cream", 104.0, "", 0.6)
	_home.name = "Home"
	_home.position = Vector2(1370, 604)
	var sign_ := Control.new()             # (over the face of the button: what the button itself draws lies behind it)
	sign_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign_.draw.connect(func() -> void:
		sign_.draw_circle(_home.size * 0.5, 24.0, Color("1E6E5C"), false, 8.0, true)
		sign_.draw_circle(_home.size * 0.5, 9.0, Color("1E6E5C"), true, -1.0, true))
	(_home.get("face") as Control).add_child(sign_)
	_home.modulate.a = 0.82
	_home.pressed.connect(func() -> void: _look_to(Vector2.ZERO))
	board.add_child(_home)


func _look_by(step: Vector2) -> void:
	_turned = Vector2(clampf(_turned.x + step.x, -0.55, 0.55), clampf(_turned.y + step.y, -0.22, 0.22))


func _look_to(to: Vector2) -> void:
	create_tween().tween_property(self, "_turned", Vector2(clampf(to.x, -0.55, 0.55), clampf(to.y, -0.22, 0.22)), 0.4).set_trans(Tween.TRANS_SINE)


## For a moment one sees the red car itself, as it goes along its cable over the clouds; then one sits in it again.
var _out := false
var _outer: Array[Node3D] = []


func _from_outside(yes: bool) -> void:
	_out = yes
	if yes and _outer.is_empty():
		var gondola := Node3D.new()
		place.add_child(gondola)
		place.put("cloud_gondola", Vector3.ZERO, 1.0, 0.4, gondola)
		_outer.append(gondola)
		_outer.append(CloudIsle.rope(place, 0.05, Color("5C5660")))
		var along := ((LEGS[4][0] as Vector3) - (LEGS[3][0] as Vector3)).normalized()
		var off := along.cross(Vector3.UP).normalized() * -1.0
		var middle := (LEGS[3][0] as Vector3).lerp(LEGS[4][0], 0.8)
		for k in 8 if place._low else 12:      # (a bed of clouds under the car, up to the mountain behind it)
			var where := middle + along * (float(k % 4) * 8.0 - 13.0) + off * (float(k / 4) * 8.0 - 3.0) + Vector3(0.0, -4.4 - 0.9 * (k / 4) + 0.5 * (k % 2), 0.0)
			var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4], where, 2.4 + 0.3 * (k % 3), k * 1.7, place) as MeshInstance3D
			cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_outer.append(cloud)
	for one in _outer:
		one.visible = yes
	_car.visible = not yes
	for who: Array in [[place.hero, Vector3(-0.15, -3.95, 0.0), 0.85], [place.doel, Vector3(1.55, -2.5, -1.55), 1.0]]:      # (the child in it, Doel flies before it)
		var one := who[0] as Node3D
		if yes:
			one.set_meta("seat", one.transform)
			one.reparent(_outer[0], false)
			one.transform = Transform3D(Basis(Vector3.UP, 0.9).scaled(one.scale * float(who[2])), who[1])
		elif one.has_meta("seat"):
			one.reparent(_car, false)
			one.transform = one.get_meta("seat")
	for key: String in ["Left", "Right"]:
		(board.get_node(key) as Control).visible = not yes
	_home.visible = not yes


## The car with its window to what there is to see, and the eye in it behind the child.
func _seat() -> void:
	if _out:
		var on := _here + Vector3(0.0, 4.0, 0.0)
		(_outer[0] as Node3D).position = on + Vector3(0.0, 0.06 * sin(_clock * 1.1), 0.0)
		var along := ((LEGS[4][0] as Vector3) - (LEGS[3][0] as Vector3)).normalized()
		place.CoralIsle.stretch(_outer[1], on - along * 30.0, on + along * 30.0)
		var side := along.cross(Vector3.UP).normalized()
		stage.call("look", _here + side * 10.5 + along * 2.0 + Vector3(0.0, 2.9, 0.0), _here + Vector3(0.0, 2.8, 0.0), 46.0)
		return
	var way := _aim - _here
	_car.position = _here + Vector3(0.0, 0.06 * sin(_clock * 1.1), 0.0)
	_car.rotation = Vector3(0.0, atan2(-way.x, -way.z), 0.018 * sin(_clock * 0.9))
	var tip := atan2(way.y - 1.6, Vector2(way.x, way.z).length())
	var eye_ := _car.to_global(Vector3(0.0, 2.05, lerpf(3.7, 1.5, _near)))
	var to := Vector3(sin(_turned.x), tan(clampf(tip * 0.6, -0.30, 0.10) * _near + _turned.y) - 0.05, -cos(_turned.x))
	stage.call("look", eye_, eye_ + _car.global_basis * to * 8.0, 54.0)


func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_car):
		_seat()


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 176), PAPER, Vector2(0.76, 0.72))


## On to leg k of the way.
func _ride(k: int, seconds: float) -> void:
	var from := _here
	var aim := _aim
	var on := create_tween()
	on.tween_method(func(f: float) -> void:
		_here = from.lerp(LEGS[k][0], f)
		_aim = aim.lerp(LEGS[k][1], smoothstep(0.0, 0.8, f)), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	if not is_inside_tree():
		return
	create_tween().tween_property(self, "_near", 1.0, 2.0).set_trans(Tween.TRANS_SINE)
	if _round < rounds_total:
		await _ride(_round, 6.0)
		await wait(1.4)
		if is_inside_tree():
			await create_tween().tween_property(self, "_near", 0.0, 1.2).set_trans(Tween.TRANS_SINE).finished
		return
	# the long quiet part: down there the dock, then into the clouds, the sun, the summit
	task("জানালা দিয়ে দেখো")
	await _ride(3, 6.0)
	if not is_inside_tree():
		return
	create_tween().tween_property(_white, "color:a", 0.42, 1.8)      # (white all round, but one still sees the child and the window)
	_doel.call("say", "c27_in", "", 3.4)
	_ride(4, 6.0)
	await wait(3.0)
	if not is_inside_tree():
		return
	CloudIsle.hour(place, 1.0)
	create_tween().tween_property(_white, "color:a", 0.0, 1.2)
	_from_outside(true)
	await wait(4.6)
	if not is_inside_tree():
		return
	_from_outside(false)
	_doel.call("say", "c27_over", "", 3.4)
	await wait(4.2)
	_look_to(Vector2.ZERO)
	if not is_inside_tree():
		return
	_doel.call("say", "c27_is_it", "", 3.4)
	await _ride(5, 6.5)
	stage.call("act", place.hero, "Celebrate", 1.8)
	await wait(1.6)
