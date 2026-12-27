extends "res://scripts/learning/stages/scene.gd"
## Level 1.21 ends: the fair shines, the imam comes to the child with a green and golden letter. The child opens it with a
## finger: it is asked to the great feast of letters. Then the child's own village at night, from the reading room it has built up
## into the sky, the bridge and all lamps below. (The feast itself is level 1.22; so long as it is not there the ribbon says "soon".)

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const VillageWorld = preload("res://scripts/learning/village/village_world.gd")
const WIDE := [Vector3(-2.6, 3.7, 11.6), Vector3(0.2, 2.8, -6.0), 50.0]
const NEAR := [Vector3(-0.1, 1.9, 7.0), Vector3(0.1, 1.35, 0.0), 44.0]
const LOW := [Vector3(17.0, 1.9, 22.2), Vector3(16.8, 1.2, 15.0), 46.0]
const HIGH := [Vector3(17.0, 17.0, 33.0), Vector3(12.6, 0.0, -3.0), 50.0]
const FROM := Vector3(5.4, 0.0, 0.9)
const STAND := Vector3(0.95, 0.0, 1.9)
const HAND := Vector3(-0.30, 0.86, 0.34)  # of the imam, where he holds it

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _imam: Dictionary
var _card: Node3D
var _held: bool = true
var _village_stage: Control


func _build() -> void:
	_village_stage = _stage()              # (empty: it is filled behind the veil, so that nothing waits for it here)
	_fair_stage = _stage()
	Fair.bare = Rect2(-4.0, 0.0, 8.0, 5.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	_fair.call("evening", 0.85)
	_fair.call("hang_lamps")
	for part in Fair.LAMPS.size():
		_fair.call("light_up", part, 0.02)
	_hero = _fair.call("add_hero", Vector3(-1.2, 0.0, 2.0), 1.1, 1.20)
	_fair_stage.call("add_doel", Vector3(-2.5, 0.0, 2.9), 1.9, 0.5)
	_imam = _fair.get("life").call("add", "imam", FROM, "stay", {"size": 1.20, "yaw": -PI * 0.5, "clips": ["talk", "salam", "look"]})
	_fair.get("life").call("ready_up")
	_card = _fair.call("put", "invite_card", FROM + HAND, 0.42, 0.0, _fair)
	_fair.call("bright", _card, 0.94)


func _process(delta: float) -> void:
	super._process(delta)
	if _held and is_instance_valid(_card):
		_card.position = (_imam["pos"] as Vector3) + HAND
		_card.rotation = Vector3(-0.25, -0.35, 0.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(330, 520))
	_doel.set("bubble_offset", Vector2(-60, -300))
	_village_stage.visible = false
	_village_stage.call("freeze", true)
	_look(_fair_stage, WIDE, NEAR, 4.6)
	await _wait(0.8)
	var life: Node = _fair.get("life")
	life.call("play", _imam, "walk")
	_imam["wait"] = 99.0
	var come := create_tween()
	come.tween_method(func(f: float) -> void: _imam["pos"] = FROM.lerp(STAND, f), 0.0, 1.0, 3.4)
	await come.finished
	if _over:
		return
	create_tween().tween_method(func(yaw: float) -> void: _imam["yaw"] = yaw, -PI * 0.5, -0.95, 0.4)
	life.call("play", _imam, "talk")
	await _tell("ইমাম", "invite_1", 7.4)
	_hush_teller()
	if _over:
		return
	# The letter comes near; a finger opens it.
	_held = false
	var from := _card.transform
	var to := Transform3D(_fair_stage.camera.global_basis.scaled(Vector3.ONE * 1.35), _fair_stage.call("before", Vector2(800, 640) * _root.scale.x + _root.position, 3.4))
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var near := create_tween()
	near.tween_method(func(f: float) -> void: _card.transform = from.interpolate_with(to, f), 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	await near.finished
	if _over:
		return
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_coin_sound()
	_fair.call("sparkle", _middle(), 26)
	_fair_stage.call("act", _hero, "Celebrate", 2.4)
	_doel.set("bubble_offset", Vector2(80, 170))   # (under the letter, not over its words)
	var words := Control.new()
	words.size = KidUI.BASE_SIZE
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(words)
	_root.move_child(words, _doel.get_index())
	var c := _on_board(_fair_stage, _middle())
	for line: Array in [["হরফের মহোৎসব", 66, -92.0, Color("0C5A3A")], ["তোমার জন্য বিশেষ আমন্ত্রণ", 40, 14.0, Color("8A5A10")]]:
		var text := Kit.label(line[0], line[1], line[3])
		text.size = Vector2(700, 90)
		text.position = c + Vector2(-350.0, line[2])
		words.add_child(text)
	words.modulate.a = 0.0
	create_tween().tween_property(words, "modulate:a", 1.0, 0.5)
	await _say("s121_end", 4.4)
	await _wait(1.0)
	if _over:
		return
	await _change(_fair_stage, _village_stage, Color("16224A"), func() -> void:
		words.queue_free()
		_fill_village())
	if _over:
		return
	_fair_stage.queue_free()               # (a phone need not keep both)
	await _wait(6.4)
	if _over:
		return
	var ribbon := Kit.ribbon("শিগগিরই আসছে: হরফের মহোৎসব", 1060, 58)
	ribbon.position = Vector2(270, 40)
	_root.add_child(ribbon)
	KidUI.pop_in(ribbon)
	await _wait(1.2)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## My Village as it stands now, with all that was won, by night; the ants' house by the road.
func _fill_village() -> void:
	var world := VillageWorld.new() as Node
	_village_stage.add_child(world)
	world.call("setup", _village_stage)
	world.call("set_time", "night")
	for id: String in (world.get("_later") as Array).duplicate():
		world.call("spot", id)
	world.get("fx").call("put", "pop_mound", Vector3(15.4, 0.0, 18.6), 0.8, 0.3)
	if world.get("library"):
		(world.get("library") as Node3D).position.y += 0.10   # (seen from so far its floor would fight with the grass)
	# A warm light at everything the child has won, one after the other as the eye rises.
	var lit: Array = (world.get("spots") as Dictionary).values().map(func(one: Node3D) -> Vector3: return one.call("centre"))
	lit.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(LOW[1]) < b.distance_to(LOW[1]))
	for k in mini(lit.size(), 3 if world.get("_low") else 24):
		var glow := world.get("fx").call("add_glow", (lit[k] as Vector3) + Vector3(0.0, 1.4, 1.6), Vector2(8.0, 6.0), Color(1.0, 0.66, 0.26, 0.72), false, null, 0.0) as MeshInstance3D
		create_tween().tween_method(func(s: float) -> void: (glow.material_override as ShaderMaterial).set_shader_parameter("strong", s), 0.0, 1.0, 0.8).set_delay(1.4 + 0.2 * k)
	_look(_village_stage, LOW, HIGH, 9.0)


func _middle() -> Vector3:
	return _card.transform * Vector3(0.0, 0.5, 0.05)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _on_board(_fair_stage, _middle()), t)


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_on_board(_fair_stage, _middle())) < 360.0:
		_touched.emit(at)


## (for the bot)
func _fly_at() -> Vector2:
	return _on_board(_fair_stage, _middle())
