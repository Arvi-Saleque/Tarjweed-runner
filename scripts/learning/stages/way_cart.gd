extends "res://scripts/learning/stages/scene.gd"
## The bullock cart of the fair, for the last level.
##   part "choose" (level 1.21): two ways. If the child takes the one by the ants' house the cart stops far
##                 from it, Doel shows the ants, and the child chooses again. No ant is ever harmed.
##   part "cross" (level 1.21): the cart rolls over the child's own bridge, two children after it; the ants' house by the road is safe.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const SIGNS := [["27_ha", Vector3(3.1, 0.0, 11.4), -0.25], ["29_hamza", Vector3(-3.1, 0.0, 11.4), 0.25], ["28_ya", Vector3(0.0, 0.0, 8.0), 0.0]]
const HOUSE := Vector3(0.1, 0.2, 4.3)      # the ants', by the bridge
const LEFT := Vector3(-2.9, 0.0, 7.2)      # by the ants
const RIGHT := Vector3(2.9, 0.0, 7.2)      # to the bridge

var part: String = "choose"
var _my: Control
var _place: Node3D
var _cart: Node3D
var _wheels: Array[Node3D] = []
var _ox: Dictionary
var _maker: Dictionary
var _kids: Array[Dictionary] = []      # they come along to the fair (cross)
var _hero: Node3D
var _last: float = 0.0
var _picked: String = ""


func _build() -> void:
	_my = _stage()
	if part == "cross":
		_place = Canal.build(_my)
		_place.call("dusk", 0.35)
		_place.call("bend")
		_place.call("send_away", "butterfly")
		_place.call("send_away", "egret")   # (it would fly across the picture)
		var span := Node3D.new()
		span.position = BridgeSpan.AT
		_place.add_child(span)
		BridgeSpan.build(_place, span)
		_make_cart(Vector3(BridgeSpan.AT.x, 0.2, 7.6), 0.80)
		_hero = _place.call("add_hero", Vector3(-4.6, 0.2, 4.6), 2.0, 1.20)
		_my.call("add_doel", Vector3(-5.6, 0.2, 5.0), 1.8, 0.4)
		var life: Node = _place.get("life")
		for k in 2:
			_kids.append(life.call("add", ["student_girl", "student_boy"][k], Vector3(BridgeSpan.AT.x, 0.2, _behind(k) + 7.6), "stay", {"size": 1.05, "yaw": PI, "clips": ["look", "idle"]}))
		_place.call("put", "pop_mound", HOUSE, 1.5, 0.3, _place)
		for k in 6:
			var row: Array[Vector3] = []
			for f in 4:
				var x := 2.5 - 0.38 * k - 0.12 * f
				row.append(HOUSE + Vector3(x, 0.03, 0.45 + 0.22 * x))
			life.call("add", "ant", row[0], "route", {"path": row, "walk": "carry", "pause": [0.3, 1.0], "size": 0.28, "far": false})
		life.call("ready_up")
		return
	Garden.bare = Rect2(-5.4, 8.6, 10.8, 7.0)
	_place = Garden.build(_my, false, true)
	Garden.bare = Rect2()
	_make_cart(Vector3(0.0, 0.0, 14.4), 0.80)
	_hero = _place.call("add_hero", Vector3(4.1, 0.0, 13.0), 0.5, 1.15)
	_my.call("add_doel", Vector3(3.2, 0.0, 13.9), 1.8, 0.6)
	for i in 3:
		_place.call("put", "sign_pole", SIGNS[i][1], 1.15, SIGNS[i][2], _place)
		var plate := Letters3D.sign(_my, str(ListenManager.get_letter(SIGNS[i][0])["letter"]), 1.0)
		_place.add_child(plate)
		plate.transform = Transform3D(Basis(Vector3.UP, SIGNS[i][2]), (SIGNS[i][1] as Vector3) + Basis(Vector3.UP, SIGNS[i][2]) * Vector3(0.0, 1.34, 0.15))
	_ants()
	_place.get("life").call("ready_up")


func _ants() -> void:
	for k in 7:
		_place.get("life").add("ant", Vector3(-3.6 + 0.34 * k, 0.03, 7.9 - 0.16 * k), "stay", {"size": 0.30, "yaw": 2.0, "clips": ["look", "idle"], "far": false})
	_place.call("put", "pop_mound", Vector3(-1.35, 0.0, 6.6), 1.5, 0.3, _place)


## The cart looks along -z; two wheels, an ox before it, the bamboo maker beside.
func _make_cart(at: Vector3, size: float) -> void:
	_cart = Node3D.new()
	_cart.position = at
	_cart.rotation.y = -PI * 0.5
	_cart.scale = Vector3.ONE * size
	_place.add_child(_cart)
	_place.call("put", "fair_cart", Vector3.ZERO, 1.0, 0.0, _cart)
	for side: float in [-1.0, 1.0]:
		_wheels.append(_place.call("put", "cart_wheel", Vector3(0.0, 0.68, 0.92 * side), 1.0, PI * 0.5, _cart))
	_place.call("shade", _cart, 3.6)
	_ox = _place.get("life").add("cow", at + Vector3(0.0, 0.0, -2.6 * size), "stay", {"size": 0.92, "yaw": PI, "clips": ["idle", "look"]})
	_maker = _place.get("life").add("boatman", at + Vector3(1.5, 0.0, -0.6), "stay", {"size": 1.10, "yaw": PI, "clips": ["idle", "look"]})
	_place.get("life").call("ready_up")
	_last = at.z


## Along points (x, z); the ox and the maker keep their places by it.
func _drive(points: Array[Vector3], seconds: float) -> void:
	var curve := Curve3D.new()
	curve.add_point(_cart.position)
	for i in points.size():
		var before: Vector3 = _cart.position if i == 0 else points[i - 1]
		var after: Vector3 = points[mini(i + 1, points.size() - 1)]
		var way := (after - before) * 0.2 if i < points.size() - 1 else Vector3.ZERO
		curve.add_point(points[i], -way, way)
	var long := curve.get_baked_length()
	var life: Node = _place.get("life")
	for one: Dictionary in [_ox, _maker] + _kids:
		life.call("play", one, "walk")
		one["wait"] = 99.0
	var size: float = _cart.scale.x
	var last := [0.0]
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		var d := f * long
		var at := curve.sample_baked(d, true)
		var ahead := curve.sample_baked(minf(long, d + 2.4 * size), true)
		if d + 2.4 * size > long:
			ahead += (at - curve.sample_baked(maxf(0.0, d - 0.3), true)).normalized() * (d + 2.4 * size - long)
		var way := ahead - at
		_cart.position = Vector3(at.x, _high(at), at.z)
		_cart.rotation.y = atan2(way.x, way.z) + PI * 0.5
		_cart.rotation.z = -atan2(_high(ahead) - _high(at), maxf(0.1, Vector2(way.x, way.z).length())) * 1.0
		for wheel in _wheels:
			wheel.rotation.x += (d - float(last[0])) / (0.68 * size)
		last[0] = d
		_ox["pos"] = Vector3(ahead.x, _high(ahead), ahead.z)
		_ox["yaw"] = atan2(way.x, way.z)
		var side := Vector3(way.z, 0.0, -way.x).normalized() * (0.0 if part == "cross" else 1.3)
		_maker["pos"] = Vector3(at.x, 0.0, at.z) + side + (Vector3(0.0, 0.0, 2.2) if part == "cross" else Vector3.ZERO)
		_maker["pos"] = Vector3(_maker["pos"].x, _high(_maker["pos"]), _maker["pos"].z)
		_maker["yaw"] = atan2(way.x, way.z)
		for k in _kids.size():
			var there := Vector3(at.x + 0.3 * (2 * k - 1), 0.0, at.z + _behind(k))
			_kids[k]["pos"] = Vector3(there.x, _high(there), there.z)
			_kids[k]["yaw"] = _maker["yaw"], 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	await go.finished
	if is_inside_tree():
		for one: Dictionary in [_ox, _maker] + _kids:
			life.call("play", one, "idle")


## How far behind the axle a child walks.
func _behind(k: int) -> float:
	return 3.5 + 1.0 * k


func _high(at: Vector3) -> float:
	if part == "cross" and absf(at.z - BridgeSpan.AT.z) < BridgeSpan.HALF:
		return maxf(0.2, BridgeSpan.height(at.z))
	return 0.2 if part == "cross" else float(_place.call("ground", at.x, at.z))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 480))
	_doel.set("bubble_offset", Vector2(-60, -330))
	match part:
		"choose":
			await _part_choose()
		"cross":
			await _part_cross()


const ANTS := [Vector3(-2.0, 1.35, 10.2), Vector3(-2.5, 0.25, 7.0), 42.0]
const FORK := [Vector3(0.0, 4.6, 21.4), Vector3(0.0, 0.6, 8.4), 40.0]

func _part_choose() -> void:
	_look(_my, [Vector3(3.6, 2.6, 19.0), Vector3(0.0, 1.2, 11.0), 42.0], FORK, 3.0)
	await _wait(2.6)
	await _say("choose_1", 4.6)
	while not _over:
		_picked = ""
		_can_touch = true
		_touch.mouse_filter = Control.MOUSE_FILTER_STOP
		await _touched
		_can_touch = false
		_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _over:
			return
		AudioManager.play_ui_sound(AudioManager.ui_click)
		if _picked == "right":
			break
		# Far from the ants it stops.
		await _drive([Vector3(-0.35, 0.0, 12.9)] as Array[Vector3], 1.6)
		if _over:
			return
		_look(_my, FORK, ANTS, 1.8)
		await _wait(1.4)
		await _say("choose_ants", 5.0)
		if _over:
			return
		_look(_my, ANTS, FORK, 1.6)
		await _drive([Vector3(0.0, 0.0, 14.3)] as Array[Vector3], 1.2)
	if _over:
		return
	_my.call("act", _hero, "Celebrate", 1.8)
	_doel.call("say", "choose_right", "", 4.0)
	await _drive([Vector3(0.3, 0.0, 11.4), Vector3(2.4, 0.0, 9.0), Vector3(2.9, 0.0, 7.0), Vector3(2.4, 0.0, 5.2)] as Array[Vector3], 5.0)
	if not _over:
		_end(finished)


func _try_touch(at: Vector2) -> void:
	for side: Array in [["left", LEFT], ["right", RIGHT]]:
		if at.distance_to(_on_board(_my, side[1])) < 230.0:
			_picked = side[0]
			_touched.emit(at)
			return


func _draw_touch(ci: Control, t: float) -> void:
	if not _can_touch:
		return
	for at: Vector3 in [LEFT, RIGHT]:
		var c := _on_board(_my, at)
		for k in 2:
			var f := fmod(t * 0.7 + 0.5 * k, 1.0)
			ci.draw_arc(c, 50.0 + 70.0 * f, 0.0, TAU, 48, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 8.0, true)
		var up := c + Vector2(0.0, -8.0 - 10.0 * absf(sin(t * 3.0)))
		ci.draw_colored_polygon(PackedVector2Array([up + Vector2(0, -34), up + Vector2(34, 10), up + Vector2(13, 10), up + Vector2(13, 36), up + Vector2(-13, 36), up + Vector2(-13, 10), up + Vector2(-34, 10)]), Color("F2B63C"))


func _part_cross() -> void:
	var a := [Vector3(-11.0, 2.9, 2.0), Vector3(-2.2, 1.0, 1.4), 44.0]
	var b := [Vector3(-11.2, 3.0, -1.6), Vector3(-2.0, 1.2, -3.8), 44.0]
	_look(_my, a, a, 0.01)
	await _wait(0.8)
	_doel.call("say", "cross_cart", "", 4.0)
	_look(_my, a, b, 7.0)
	_my.call("act", _hero, "Clap", 6.0)
	await _drive([Vector3(BridgeSpan.AT.x, 0.0, 3.0), Vector3(BridgeSpan.AT.x, 0.0, -2.0), Vector3(BridgeSpan.AT.x, 0.0, -7.0), Vector3(BridgeSpan.AT.x, 0.0, -9.6)] as Array[Vector3], 10.0)
	if _over:
		return
	_my.call("act", _hero, "Celebrate", 2.0)
	await _wait(1.0)
	await _change(_my, _my, Color("FFF6DC"), func() -> void:   # (a cut: the bridge stands between)
		_look(_my, [Vector3(2.7, 2.1, 7.9), Vector3(-0.7, 0.10, 2.4), 44.0], [Vector3(2.1, 1.7, 7.0), Vector3(-0.5, -0.05, 2.6), 42.0], 6.0))
	await _tell("মিস্ত্রি", "cart_thanks", 5.6)
	_hush_teller()
	if not _over:
		_end(finished)
