extends "res://scripts/learning/stages/scene.gd"
## Which one is the hoopoe? (level 1.10) - three birds of the village on upturned baskets; the one with the crest and
## the long beak is touched. Then she is there from near: a touch on her crest, a wing or the beak shows what each is
## for, a finger across turns her round. This is the hoopoe of our own village, not the one of the true story.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Animals = preload("res://scripts/world/animals.gd")
const ALL := [Vector3(0.0, 2.3, 16.6), Vector3(0.0, 1.25, 10.4), 40.0]
const CLOSE := [Vector3(0.25, 1.85, 13.9), Vector3(0.0, 1.45, 10.4), 34.0]
const SEATS := [-2.15, 0.0, 2.15]
const SHOWS := {"crest": ["CrestOpen", Vector3(0.0, 0.92, 0.0), 2.2], "wing": ["WingCelebrate", Vector3(-0.28, 0.36, 0.0), 1.6], "beak": ["Peck", Vector3(0.42, 0.62, 0.0), 1.6]}

var _garden_stage: Control
var _garden: Node3D
var _hudhud: Node3D
var _flock: Node3D
var _others: Array[Dictionary] = []
var _cards: Array[Dictionary] = []     # {button, right, at}
var _asking: bool = false
var _question: int = 1
var _misses: int = 0
var _seen: Dictionary = {}
var _spots: Dictionary = {}            # crest, wing, beak -> button
var _turning: bool = false


func _build() -> void:
	_garden_stage = _stage()
	Garden.bare = Rect2(-4.6, 8.4, 9.2, 6.0)
	_garden = Garden.build(_garden_stage, false, true)
	Garden.bare = Rect2()
	for x: float in SEATS:
		_garden.call("put", "bump_basket", Vector3(x, 0.0, 10.4), 1.0, x, _garden)
	_flock = Animals.new()
	_garden.add_child(_flock)
	for one: Array in [["egret", SEATS[0], 1.35], ["sparrow", SEATS[2], 3.6]]:
		_others.append(_flock.call("add", one[0], Vector3(one[1], 0.50, 10.4), "stay", {"size": one[2], "yaw": 0.5 if one[1] < 0.0 else -0.5, "clips": ["idle", "look"], "near": 0.0}))
	_flock.call("ready_up")
	_hudhud = _garden_stage.call("add_hudhud", Vector3(SEATS[1], 0.50, 10.4), 2.9, -PI * 0.5 + 0.7, _garden)


func _play() -> void:
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(230, 800))
	_doel.set("bubble_offset", Vector2(-150, -330))
	_look(_garden_stage, ALL, ALL, 0.01)
	await _wait(0.6)
	for i in 3:
		var button := _clear(Vector2(300, 380))
		button.pressed.connect(_pick.bind(i))
		_cards.append({"button": button, "right": i == 1, "at": Vector3(SEATS[i], 1.15, 10.4)})
	_place()
	_asking = true
	await _say("know_1", 6.0)


func _clear(size_: Vector2) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.size = size_
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_root.add_child(button)
	return button


func _place() -> void:
	for one in _cards:
		(one["button"] as Button).position = _on_board(_garden_stage, one["at"]) - (one["button"] as Button).size * 0.5
	for what: String in _spots:
		var side: Vector3 = (SHOWS[what][1] as Vector3).rotated(Vector3.UP, _hudhud.rotation.y)
		(_spots[what] as Button).position = _on_board(_garden_stage, _hudhud.position + side) - (_spots[what] as Button).size * 0.5


func _process(delta: float) -> void:
	super._process(delta)
	_place()


func _pick(i: int) -> void:
	if not _asking:
		return
	if i != 1:
		_misses += 1
		_flock.call("play", _others[0 if i == 0 else 1], "flap" if i == 0 else "look")
		_doel.call("say", VoiceLines.pick_try_again() if _misses < 2 else "know_hint", "", 3.0)
		if _misses >= 2:
			_garden_stage.call("act", _hudhud, "CrestOpen", 2.2)
		return
	_asking = false
	AudioManager.play_coin_sound()
	for one in _cards:
		(one["button"] as Button).queue_free()
	_cards.clear()
	_garden.call("sparkle", _hudhud.position + Vector3(0.0, 0.7, 0.4), 22)
	_garden_stage.call("act", _hudhud, "CrestOpen", 2.2)
	for one in _others:   # (the two others fly away)
		var away: Vector3 = one["pos"]
		create_tween().tween_method(func(f: float) -> void: one["pos"] = away + Vector3((-9.0 if away.x < 0.0 else 9.0) * f, 6.0 * f * f, -3.0 * f), 0.0, 1.0, 1.8)
		_flock.call("play", one, "fly")
	_look(_garden_stage, ALL, CLOSE, 2.0)
	await _say("know_yes", 4.6)
	if _over:
		return
	for what: String in SHOWS:
		var button := _clear(Vector2(210, 190))
		button.pressed.connect(_show.bind(what))
		_spots[what] = button
	_turning = true
	_touch.mouse_filter = Control.MOUSE_FILTER_PASS
	_doel.call("say", "know_play", "", 4.0)
	await _wait(3.0)
	_go_button()


func _show(what: String) -> void:
	_seen[what] = true
	_garden_stage.call("act", _hudhud, SHOWS[what][0], SHOWS[what][2])
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if not VoiceLines.is_playing():
		_doel.call("say", "know_" + what, "", 3.4)


func _go_button() -> void:
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(1210, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _input(event: InputEvent) -> void:
	if _turning and event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_hudhud.rotation.y += (event as InputEventMouseMotion).relative.x * 0.010


## What is still to be touched: rings over crest, wing and beak, until each was seen once.
func _draw_touch(ci: Control, t: float) -> void:
	for what: String in _spots:
		if not _seen.has(what):
			var at: Vector2 = (_spots[what] as Button).position + (_spots[what] as Button).size * 0.5
			var f := fmod(t * 0.7, 1.0)
			ci.draw_arc(at, 26.0 + 34.0 * f, 0.0, TAU, 40, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 7.0, true)
