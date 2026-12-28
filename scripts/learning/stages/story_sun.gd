extends "res://scripts/learning/stages/story_who.gd"
## StorySun - the people of Saba bowed to the sun (level 1.12): Surah an-Naml, ayah 24. It begins in the field of the
## kites: the eye goes up to the morning sun, and the same sun stands over the wide land. Nobody is seen bowing, no
## town, no queen: that is only told. Then what is ours: the sun too was made by Allah, and only Him we worship. The
## question's answers are words, never a picture or a sign.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const SUN := Vector3(0.10, 0.23, -1.0)     # where it stands in both places
const WHOM := [["ask112_1", [-1, "শুধু আল্লাহর", true, "name_only_allah"], [-1, "সূর্যের", false, "name_sun"]]]
const FIELD := [Vector3(1.0, 1.7, 9.6), Vector3(0.0, 2.3, 0.0), 46.0]
const RISE := [Vector3(1.0, 2.0, 9.0), Vector3(1.0 + 1.4, 2.0 + 3.1, -5.0), 40.0]

var _field_stage: Control
var _field: Node3D
var _hero: Node3D
var _kites: Array = []                 # [kite, string, hand, middle]
var _bird: Node3D


func _build() -> void:
	questions = WHOM
	line_no = "ask112_no"
	views = {"far": [Vector3(-0.6, 2.2, 8.8), Vector3(0.4, 3.6, -8.0), 40.0], "bird": [Vector3(1.3, 1.25, 4.2), Vector3(0.72, 0.62, 0.2), 38.0],
		"wide": [Vector3(-2.6, 5.4, 12.0), Vector3(1.6, 3.2, -10.0), 46.0], "sky": [Vector3(0.4, 4.4, 11.0), Vector3(1.0, 5.4, -10.0), 46.0], "water": [Vector3(0.4, 4.0, 10.6), Vector3(1.0, 5.0, -10.0), 46.0]}
	tale = [[], ["sun_1", 6.4, "far", "bird"], ["sun_2", 6.0, "wide", "sky"]]
	super._build()


## The sun itself, in the sky before us, and the light of an early morning.
static func rising(stage: Control) -> void:
	stage.sun.look_at_from_position(SUN * 50.0, Vector3.ZERO)
	stage.sun.light_angular_distance = 3.2
	stage.sun.light_color = Color("FFF0C4")
	stage.sun.light_energy = 2.0
	stage.sun.shadow_enabled = false
	stage.env.ambient_light_energy = 1.0
	stage.get("_sky_material").sun_angle_max = 26.0
	stage.get("_sky_material").sky_horizon_color = Color("FFE2B0")
	stage.env.fog_light_color = Color(0.98, 0.90, 0.76)


func _first_place() -> void:
	_field_stage = _stage()
	_field = Preset.build(_field_stage, "field")
	rising(_field_stage)
	_hero = _field.call("add_hero", Vector3(-1.9, 0.0, 3.0), 0.5, 1.25)
	_field_stage.call("add_doel", Vector3(1.6, 0.0, 5.0), 2.0, 2.6)
	var found := Kite.build(_field, 0.72, true)   # (the torn one of level 1.11)
	found.position = Vector3(-1.35, 0.72, 3.5)
	found.rotation = Vector3(-0.35, 0.15, 0.35)
	var life: Node3D = _field.get("life")
	for one: Array in [["visitor_child", Vector3(-4.6, 0.0, 0.4), "kite_a", Vector3(-4.2, 5.2, -4.0)], ["student_girl", Vector3(4.8, 0.0, 0.0), "kite_d", Vector3(5.4, 4.6, -4.6)]]:
		life.call("add", one[0], one[1], "stay", {"yaw": PI + 0.3, "size": 1.12, "clips": ["look", "wave", "look"], "near": 0.0})
		_kites.append([Kite.build(_field, 0.9, false, one[2]), Kite.string(_field), one[1] + Vector3(0.2, 0.9, -0.1), one[3]])
	life.call("ready_up")
	_flutter()


func _flutter() -> void:
	for k in _kites.size():
		var one: Array = _kites[k]
		var kite: Node3D = one[0]
		kite.position = one[3] + Vector3(0.5 * sin(_t * 0.7 + k * 2.0), 0.3 * sin(_t * 1.1 + k), 0.0)
		kite.rotation = Vector3(-0.2, 0.0, 0.16 * sin(_t * 0.9 + k * 1.6))
		Kite.draw_string(one[1], one[2], kite.position, _field_stage.camera.position, 0.5)


func _process(delta: float) -> void:
	super._process(delta)
	if _field_stage and _field_stage.visible:
		_flutter()


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_home", Vector2(1120, 560))
	_doel.call("set_bubble_width", 420.0)
	_look(_field_stage, FIELD, FIELD, 0.01)
	await _wait(0.8)
	_field_stage.call("act", _hero, "Wave", 1.4)
	await _say("sun_go", 5.0, func() -> void: get_tree().create_timer(2.4).timeout.connect(func() -> void: _look(_field_stage, FIELD, RISE, 3.4)))
	await _change(_field_stage, _valley_stage, Color("FFF3CF"))


## The same land seen against the light: palms before the sun, green hills, a stone where the bird sits down.
func _land(stage: Control) -> void:
	super._land(stage)
	rising(stage)
	for one: Array in [["coconut", -2.0, 1.4, 1.2], ["coconut_b", 3.9, -1.0, 1.05], ["bush_hibiscus", -3.2, 0.4, 0.8], ["bush", 2.8, 0.6, 0.6], ["grass_a", 0.0, 0.8, 1.0], ["grass_b", 1.7, 1.0, 1.0]]:
		stage.call("add_nature", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1] * 2.1)
	for k in 5:
		(stage.call("add_nature", "forest_hill", Vector3(-34.0 + 17.0 * k, -2.6, -52.0 - 5.0 * (k % 2)), 0.55 + 0.12 * (k % 3)) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_nature", "rock_a", Vector3(0.75, 0.0, 0.2), 0.78, 1.1)
	_bird = stage.call("add_hudhud", Vector3(-9.0, 5.4, -9.0), 2.7, 0.0)


func _told(line: String) -> void:
	if line != "sun_1":
		return
	Stage3D.play_anim(_bird, ["Fly"] as Array[String])
	var from := _bird.position
	var to := Vector3(0.75, 0.51, 0.2)
	_bird.rotation.y = -0.6
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void: _bird.position = from.lerp(to, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0), 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fly.tween_callback(func() -> void: Stage3D.play_anim(_bird, ["CrestStay"] as Array[String]))
