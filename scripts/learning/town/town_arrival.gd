extends Control
## TownArrival - the first time one sees the town of books (stage 2): from the boat, sitting among the books, the bend of the
## river opens and there it is. About 14 seconds; a tap goes on. It ends at the harbour.
## The town is made up; nobody in it is anybody from history.

signal finished
signal closed
signal home_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Animals = preload("res://scripts/world/animals.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const LONG := 17.0
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## What Doel says on the way: seconds -> line.
const SAYS := {0.8: "town_boat", 7.0: "town_wow"}
## [set, model, x, z, size, turn, (height)]; the boat comes up the river along -z.
const THINGS := [
	["village", "town_far", 3.0, -84.0, 1.0, 0.0, 0.2], ["village", "town_hills", 0.0, -128.0, 1.7, 0.0],
	["village", "town_gate", 14.6, -27.0, 1.0, -0.85], ["village", "town_stall", 11.0, -15.0, 1.15, -1.05], ["village", "town_ink_stall", 11.6, -21.4, 1.1, -0.95], ["village", "town_house_a", 16.4, -14.4, 1.25, -1.05],
	["village", "town_house_b", 17.0, -35.0, 1.2, -0.6], ["village", "town_arcade", 15.0, -44.0, 1.2, -0.5], ["village", "town_house_a", 22.0, -26.0, 1.2, -0.8],
	["village", "town_pier", -13.6, -20.0, 1.5, 0.30, -0.3], ["village", "town_house_b", -22.0, -34.0, 1.2, 0.5], ["village", "town_house_a", -20.0, -46.0, 1.2, 0.4], ["village", "town_aqueduct", -30.0, -56.0, 1.6, 0.30],
	["village", "town_pot", 9.4, -11.6, 1.0, 0.0], ["village", "town_pot", 9.8, -18.4, 0.9, 0.0], ["village", "town_lamp", 10.0, -24.6, 1.1, 0.0], ["village", "town_climber", 13.6, -12.4, 1.2, -1.05, 5.4],
	["village", "town_blooms", -11.4, -10.6, 1.2, 0.0], ["village", "town_blooms", -13.0, -14.6, 1.3, 1.0], ["village", "town_blooms", -14.6, -26.0, 1.4, 2.0], ["village", "town_blooms", 12.6, -31.0, 1.2, 0.0],
	["village", "town_cypress", -17.0, -27.0, 1.6, 0.0], ["village", "town_cypress", -18.4, -29.0, 1.9, 0.0], ["village", "town_cypress", -15.8, -38.0, 1.6, 0.0], ["village", "town_cypress", 13.8, -38.0, 1.5, 0.0],
	["nature", "shade_tree", -13.4, -8.4, 1.05, 1.0], ["nature", "coconut", 12.4, -10.4, 1.1, 0.4], ["nature", "coconut_b", 12.8, -32.6, 1.2, 1.4], ["nature", "tree_round", -19.0, -18.0, 1.6, 0.0], ["nature", "mango", -21.0, -24.0, 1.5, 0.0],
	# The left bank: a row of houses of all heights, shops at the water, a bridge from bank to bank.
	["village", "town_house_c", -19.4, 4.6, 1.25, 1.35], ["village", "town_house_a", -19.6, -3.6, 1.25, 1.30], ["village", "town_house_c", -20.6, -12.0, 1.2, 1.20], ["village", "town_house_b", -27.0, -19.0, 1.3, 1.0],
	["village", "town_house_a", -28.0, 1.0, 1.4, 1.2], ["village", "town_house_c", -29.0, -9.0, 1.4, 1.1], ["village", "town_house_c", 21.0, -33.0, 1.25, -0.8],
	["village", "town_binder_stall", -12.8, -2.0, 1.1, 1.30], ["village", "town_stall", -13.0, 4.6, 1.1, 1.45], ["village", "town_vases", -10.6, -5.6, 0.9, 1.2], ["village", "town_lamp", -9.6, 1.4, 1.1, 0.0], ["village", "town_lamp", -9.8, -9.6, 1.1, 0.0],
	["village", "town_climber", -16.0, -11.2, 1.2, 1.20, 4.6], ["village", "town_bridge", -2.0, -36.0, 1.35, 0.06, -2.5],
	["nature", "rock_c", -12.4, -22.8, 1.2, 2.6],
	["nature", "lily", 5.6, -10.0, 0.7, 0.0, -0.45], ["nature", "lily", 6.6, -13.0, 0.6, 1.0, -0.45], ["nature", "lily", -6.4, -14.0, 0.7, 2.0, -0.45],
]
const FOLK := [
	["book_elder", Vector3(10.6, 0, -14.6), "stay", {"face": -60, "size": 1.5, "clips": ["wave", "look", "wave"]}, true],
	["scribe", Vector3(11.4, 0, -21.0), "stay", {"face": -55, "size": 1.42, "clips": ["fold", "look"]}, true],
	["craftsman", Vector3(9.4, 0, -28.0), "stay", {"face": -50, "size": 1.42, "clips": ["look", "wave", "idle"]}, true],
	["visitor_child", Vector3(9.0, 0, -30.6), "stay", {"face": -50, "size": 1.42, "clips": ["wave", "look"]}, false],
	["student_boy", Vector3(-9.4, 0, -3.6), "stay", {"face": 60, "size": 1.42, "clips": ["wave", "look", "wave"]}, true],
	["student_girl", Vector3(-9.6, 0, -4.8), "stay", {"face": 50, "size": 1.42, "clips": ["look", "wave"]}, false],
	["visitor_man", Vector3(-10.4, 0, -12.0), "route", {"path": [Vector3(-10.4, 0, -12.0), Vector3(-9.4, 0, 5.0)], "walk": "walk", "pause": [2.0, 5.0], "size": 1.42}, false],
	["mother", Vector3(9.6, 0, -31.2), "stay", {"face": -40, "size": 1.42, "clips": ["look", "idle"]}, false],
]

var _stage: Control
var _boat: Node3D
var _hero: Node3D
var _doel: Node3D
var _title: Control
## The boat with a sail that comes the other way.
var _sailer: Node3D
var _t := 0.0
var _over := false
var _doel_words: Control
var _said := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_stage = Stage3D.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_fill()
	var root := KidUI.make_screen(self, Color.TRANSPARENT)
	_title = Kit.ribbon("জ্ঞানের নগরী", 860, 78)
	_title.position = Vector2(370, 70)
	(_title.get_node("Title") as Control).position.y = -14.0
	_title.pivot_offset = Vector2(430, 60)
	_title.modulate.a = 0.0
	root.add_child(_title)
	_doel_words = Control.new()
	_doel_words.set_script(DoelHelperScript)
	_doel_words.set("show_bird", false)
	root.add_child(_doel_words)
	_doel_words.call("set_home", Vector2(1180, 520))
	_doel_words.set("bubble_offset", Vector2(-190, -240))
	for one: Array in [["Back", "cream", "s_leave", Vector2(22, 18), closed], ["Skip", "green", "s_arrow", Vector2(1478, 18), finished]]:
		var button: Button = Kit.RoundButton.new().setup(one[1], 100.0, one[2], 0.68)
		button.name = one[0]
		button.position = one[3]
		button.pressed.connect(_end.bind(one[4]))
		root.add_child(button)
	resized.connect(func() -> void: KidUI.fit_root(self, root))
	KidUI.fit_root(self, root)
	_sail(0.0)


func _fill() -> void:
	_stage.set_mood("clear")
	_stage.sun.rotation_degrees = Vector3(-40.0, -52.0, 0.0)
	_stage.sun.light_color = Color("FFE9C2")
	_stage.add_water(Vector3(0.0, -0.5, -30.0), Vector2(170.0, 130.0), false, Color("0E7F96"), Color("49C4C0"), false)
	_stage.add_village("town_banks", Vector3.ZERO)
	for one: Array in THINGS:
		var y: float = one[6] if one.size() > 6 else 0.0
		_stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], y, one[3]), one[4], one[5])
	var wheel := _stage.add_village("town_wheel", Vector3(-13.6, 2.7, -20.0), 1.45, 0.30) as Node3D
	_stage.spin(wheel, Vector3.BACK, 0.55)
	_stage.bob(_stage.add_village("town_boat", Vector3(6.0, -0.45, -48.0), 1.5, 2.9), 0.06, 0.8, 6.0)
	_sailer = _stage.add_village("town_boat", Vector3(-4.6, -0.45, -40.0), 1.2, PI * 0.5) as Node3D
	_stage.add_clouds(5, 30.0, -100.0)
	var life := Animals.new()
	life.set("painted_shadows", true)
	_stage.world.add_child(life)
	for one: Array in FOLK:
		if one[4] or preload("res://scripts/settings/graphics_settings.gd").get_level() != "low":
			StageLife.add(life, one)
	StageLife.flock(life, Vector3(0.0, 19.0, -50.0), 5)
	_stage.join_still(self)
	_boat = Node3D.new()
	_stage.world.add_child(_boat)
	var hull := _stage.add_village("town_rowboat", Vector3.ZERO, 1.0, 0.0, _boat) as Node3D
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hero = _stage.add_hero(Vector3.ZERO, PI, ["Sit", "Idle"] as Array[String], 1.5)
	_hero.reparent(_boat, false)
	for part: MeshInstance3D in _hero.find_children("*", "MeshInstance3D", true, false):   # (her back is near to the eye: no steps of her own shadow on it)
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hero.position = Vector3(-0.72, 0.34, 0.35)
	_hero.rotation.y = PI - 0.30
	_doel = _stage.add_doel(Vector3.ZERO, 3.0)
	_doel.reparent(_boat, false)


## The boat at time t (0..LONG): round the bend, then straight on to the town.
func _sail(t: float) -> void:
	var k := clampf(t / LONG, 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	var turn := lerpf(0.75, 0.0, smoothstep(0.0, 0.45, k))
	_boat.position = Vector3(lerpf(-1.5, 0.4, smoothstep(0.0, 0.5, k)), -0.42 + 0.05 * sin(t * 1.3), lerpf(9.0, -5.5, e))
	_boat.rotation = Vector3(0.012 * sin(t * 1.1), turn, 0.02 * sin(t * 0.9))
	_sailer.position = Vector3(-4.6 - 1.2 * k, -0.45 + 0.05 * sin(t * 0.9 + 1.0), lerpf(-31.0, -16.0, k))
	_sailer.rotation.x = 0.03 * sin(t * 0.8)
	# Doel flies ahead, comes back and calls.
	_doel.position = Vector3(0.55 + 0.35 * sin(t * 0.8), 2.05 + 0.18 * sin(t * 1.7), -2.6 - 0.7 * sin(t * 0.55))
	_doel.rotation.y = PI * 0.5 + 0.7 * sin(t * 0.5) + (0.9 if t > 6.0 and t < 10.0 else 0.0)
	var eye := _boat.to_global(Vector3(0.35, 2.75, 4.7))
	_stage.look(eye, _boat.to_global(Vector3(0.5, 2.35 + 1.0 * smoothstep(0.3, 0.8, k), -9.0)), 46.0)


func _process(delta: float) -> void:
	if _over:
		return
	_t += delta
	_sail(_t)
	if _said < SAYS.size() and _t > float(SAYS.keys()[_said]):
		_doel_words.call("say", SAYS.values()[_said], "", 4.4)
		_said += 1
	if _t > 11.6 and _title.modulate.a == 0.0:
		_title.modulate.a = 0.01
		_title.scale = Vector2.ONE * 0.6
		var up := _title.create_tween().set_parallel()
		up.tween_property(_title, "modulate:a", 1.0, 0.4)
		up.tween_property(_title, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _t >= LONG and not VoiceLines.is_playing():
		_end(finished)


func _end(what: Signal) -> void:
	if not _over:
		_over = true
		VoiceLines.stop()
		what.emit()
		queue_free()
