extends "res://scripts/learning/stages/scene.gd"
## Level 1.20 ends: the late light of the day before the fair. Stalls and balloons stand ready, somebody tries the lamps of the
## great wheel, the bullock cart is made ready, people come and go. Then the eye goes down to the side of the road:
## a row of ants is on its way. Tomorrow they are to be safe: the last level.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const OxCart = preload("res://scripts/learning/stage/ox_cart.gd")
const WIDE := [Vector3(-5.0, 4.6, 13.0), Vector3(0.0, 2.6, -3.0), 46.0]
const NEAR := [Vector3(1.0, 2.9, 9.6), Vector3(0.6, 1.9, -2.0), 44.0]
const ANTS := [Vector3(0.6, 0.62, 7.3), Vector3(-0.2, 0.05, 5.3), 40.0]

var _my: Control
var _fair: Node3D
var _hero: Node3D
var _glows: Array[Node3D] = []


func _build() -> void:
	_my = _stage()
	Fair.bare = Rect2(-6.0, 0.6, 12.0, 8.0)
	_fair = Fair.build(_my)
	Fair.bare = Rect2()
	_my.sun.light_color = Color("FFC98A")
	_my.sun.rotation_degrees = Vector3(-24.0, 62.0, 0.0)
	_my.get("_sky_material").sky_horizon_color = Color("FFCF9A")
	_my.env.fog_light_color = Color(0.99, 0.86, 0.70)
	_hero = _fair.call("add_hero", Vector3(-2.3, 0.0, 3.4), 0.9, 1.15)
	_my.call("add_doel", Vector3(-1.1, 0.0, 4.0), 1.7, 0.9)
	_fair.call("put", "balloon_bunch", Vector3(-3.9, 0.0, 1.4), 1.0, 0.0, _fair)
	_fair.call("put", "bunting", Vector3(2.2, 0.0, -0.6), 1.0, 0.1, _fair)
	var cart := OxCart.build(_fair, 0.80)
	cart.call("stand", Vector3(4.9, 0.0, 1.8), Vector3(-1.0, 0.0, 0.25).normalized())
	var life: Node3D = _fair.get("life")
	life.call("add", "boatman", Vector3(4.6, 0.0, 3.5), "stay", {"face": 160, "size": 1.10, "clips": ["look", "talk"]})
	for one: Array in [["mother", Vector3(-7.4, 0.0, 0.4), Vector3(0.8, 0.0, -0.4), "hand"], ["student_boy", Vector3(7.8, 0.0, 0.2), Vector3(-2.6, 0.0, -0.8), "walk"]]:
		life.call("add", one[0], one[1], "route", {"path": [one[1], one[2]] as Array[Vector3], "walk": one[3], "back": "look", "pause": [6.0, 9.0], "size": 1.05})
	for k in 9:
		var path: Array[Vector3] = []
		for f in 6:
			path.append(Vector3(1.9 - 0.62 * (k * 0.55 + f), 0.02, 5.4 + 0.16 * sin(k * 0.55 + f)))
		life.call("add", "ant", path[0], "route", {"path": path, "walk": "carry", "pause": [2.0, 4.0], "size": 0.24, "far": false})
	life.call("ready_up")
	for k in 10:                           # the lamps of the wheel, still dark
		var a := TAU * k / 10.0
		var glow: Node3D = _fair.call("add_glow", Vector3(-3.4 + 5.5 * sin(a), 6.88 + 5.5 * cos(a), -20.2), Vector2(3.2, 3.2), [Color(1.0, 0.82, 0.36, 0.9), Color(1.0, 0.5, 0.42, 0.9), Color(0.5, 0.9, 0.7, 0.9)][k % 3])
		glow.visible = false
		_glows.append(glow)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1100, 330))
	_doel.set("bubble_offset", Vector2(-60, -190))
	_look(_my, WIDE, NEAR, 5.4)
	await _wait(0.8)
	for round_ in 2:                       # tried one after the other, out again, and once more all
		for glow in _glows:
			glow.visible = not glow.visible
			await _wait(0.13)
			if _over:
				return
	for glow in _glows:
		glow.visible = true
	_my.call("act", _hero, "Celebrate", 1.6)
	await _wait(1.6)
	if _over:
		return
	_look(_my, NEAR, ANTS, 3.6)
	await _wait(1.4)
	await _say("s120_end", 5.6)
	await _wait(0.8)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
