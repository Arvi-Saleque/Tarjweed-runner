extends "res://scripts/ui/mini_games/mini_game.gd"
## প্রজাপতি ধরো (catch the butterfly) - a sunny afternoon in a mustard
## field (সরষে খেত). Colourful butterflies flutter about, each carrying a
## letter on a golden medallion. A letter plays; the child taps the
## butterfly with that letter and it flies down to sit on a flower. The
## butterflies keep moving (slowly at first, a little faster later), which
## makes it a bit of a chase. After a miss the letter is said again; when
## Doel points at the right butterfly, it stops still so it is easy to catch.

const TINTS: Array[Color] = [Color("FF9238"), Color("FF6FAE"), Color("4FB0FF"), Color("A878FF"), Color("78D048")]
## The model (tools/blender/games/butterfly.py) has pale wings: `tint` gives them their colour, the flap is slow and soft.
const FLY_SHADER := """
shader_type spatial;
render_mode cull_disabled, fog_disabled;
uniform float own = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
void vertex() {
	float a = step(COLOR.a, 0.999) * (0.30 + 0.34 * sin(TIME * 7.0 + own));
	VERTEX.z -= abs(VERTEX.x) * sin(a);
	VERTEX.x *= cos(a);
}
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	if (OUTPUT_IS_SRGB) { c = COLOR.rgb; }
	float wing = step(COLOR.a, 0.999);
	vec3 paint = mix(vec3(1.0), OUTPUT_IS_SRGB ? pow(tint, vec3(1.0 / 2.2)) : tint, wing * smoothstep(1.0, 0.80, COLOR.a));
	ALBEDO = c * paint;
	EMISSION = c * paint * 0.38;
	ROUGHNESS = 0.7;
}
"""
const FLY_SIZE := Vector2(196.0, 196.0)
const PLAY_AREA := Rect2(170.0, 450.0, 1260.0, 130.0)
const AWAY := 6.5
const FLOWER_Y: float = 760.0

var _flies: Array[Button] = []
var _fly_ids: Array[String] = []
var _flowers: Array[Vector2] = []
var _caught: int = 0


var _stage: Control
var _place: Node3D


func _ready() -> void:
	game_title = "প্রজাপতি ধরো"
	if not mission_mode:
		rounds_total = 8
	super._ready()


func _build_scene() -> void:
	# The mustard field of the village in 3D.
	var here := _place_stage("field")
	_stage = here[0]
	_place = here[1]
	var view := lowered(_place.get("view"), 50.0)
	_stage.call("look", view[0], view[1], view[2])

	_stand_child(here, Vector2(1490, 838))
	# A row of flowers where the caught butterflies land.
	_flowers.clear()
	for i in rounds_total:
		var x: float = 260.0 + (1080.0 / float(maxi(1, rounds_total - 1))) * float(i)
		var foot: Vector3 = _stage.call("ground_point", Vector2(x, FLOWER_Y + 92.0), 0.0)
		_place.call("put", "tall_flowers", foot, 1.0, 0.4 * float(i % 3) - 0.4, _place)
		_flowers.append(Vector2(x, FLOWER_Y - 40.0))


func _build_header() -> void:
	super._build_header()
	_seat_doel.call_deferred(_stage, Vector2(150, 820), 3.0)


func _start_round(question: Dictionary) -> void:
	_clear_flies()
	var choices: Array = question.get("choices", [])
	var count: int = choices.size()
	var slot_width: float = PLAY_AREA.size.x / float(count)
	# Later rounds flutter a little faster: a gentle chase, never a race.
	var wander_time: float = lerpf(2.6, 1.7, float(_round) / float(maxi(rounds_total, 1)))
	for i in count:
		var letter_id: String = str(choices[i])
		var fly := Button.new()
		fly.size = FLY_SIZE
		fly.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			fly.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var art := GameFrame.Medal.new()
		art.size = FLY_SIZE
		art.radius = 72.0
		fly.add_child(art)
		fly.add_child(make_letter(letter_text(letter_id), FLY_SIZE * 0.5, Vector2(102, 94)))

		var home := Vector2(PLAY_AREA.position.x + slot_width * (float(i) + 0.5), PLAY_AREA.position.y + randf_range(30, PLAY_AREA.size.y - 30))
		# Fly in from the side of the screen it is nearest to.
		var from_x: float = -200.0 if home.x < BASE_SIZE.x * 0.5 else BASE_SIZE.x + 20.0
		fly.position = Vector2(from_x, home.y) - FLY_SIZE * 0.5
		fly.pivot_offset = FLY_SIZE * 0.5
		fly.pressed.connect(_on_fly_pressed.bind(i))
		_root.add_child(fly)
		var body := MeshInstance3D.new()
		body.mesh = load("res://scripts/learning/activities/place_stage.gd").call("model", "butterfly", "res://assets/premium/games/")
		var look: ShaderMaterial = load("res://scripts/learning/activities/place_stage.gd").call("made", FLY_SHADER)
		look.set_shader_parameter("own", float(i) * 1.7)
		look.set_shader_parameter("tint", TINTS[(i + _round) % TINTS.size()])
		body.material_override = look
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_stage.world.add_child(body)
		_bring_along(fly, body, AWAY + 0.2 * float(i), 148.0, FLY_SIZE * 0.5)
		_flies.append(fly)
		_fly_ids.append(letter_id)

		var path := fly.create_tween()
		path.tween_property(fly, "position", home - FLY_SIZE * 0.5, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		path.tween_callback(_wander.bind(fly, home, wander_time))


## Flutter between spots near home, a new spot each time.
func _wander(fly: Button, home: Vector2, seconds: float) -> void:
	if not is_instance_valid(fly) or _round_locked:
		return
	var spot := home + Vector2(randf_range(-100, 100), randf_range(-60, 60))
	spot.x = clampf(spot.x, PLAY_AREA.position.x, PLAY_AREA.end.x)
	spot.y = clampf(spot.y, PLAY_AREA.position.y, PLAY_AREA.end.y)
	var hop := fly.create_tween()
	hop.tween_property(fly, "position", spot - FLY_SIZE * 0.5, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hop.parallel().tween_property(fly, "rotation", clampf((spot.x - fly.position.x - FLY_SIZE.x * 0.5) * 0.0012, -0.25, 0.25), seconds * 0.5)
	hop.tween_callback(_wander.bind(fly, home, seconds))
	fly.set_meta("hop", hop)


func _stop(fly: Button) -> void:
	if fly.has_meta("hop"):
		var hop: Tween = fly.get_meta("hop")
		if hop and hop.is_valid():
			hop.kill()


func _on_fly_pressed(index: int) -> void:
	if _round_locked or index < 0 or index >= _flies.size():
		return
	if _too_early():
		return
	var fly: Button = _flies[index]
	if _answer(_fly_ids[index]):
		for other in _flies:
			_stop(other)
		_land(fly)
		return
	# A miss: that one flutters off a little; the letter is said again.
	var shy := create_tween()
	shy.tween_property(fly, "modulate:a", 0.55, 0.2)


func _choice_control(letter_id: String) -> Control:
	var index: int = _fly_ids.find(letter_id)
	if index < 0 or index >= _flies.size():
		return null
	# A flying butterfly stops so the bird can point at it.
	_stop(_flies[index])
	return _flies[index]


## The right butterfly flies down and sits on the next flower.
func _land(fly: Button) -> void:
	for other in _flies:
		if other != fly:
			var away := create_tween()
			away.tween_property(other, "position:y", other.position.y - 500.0, 0.8).set_trans(Tween.TRANS_SINE)
			away.parallel().tween_property(other, "modulate:a", 0.0, 0.8)
	var flower: Vector2 = _flowers[mini(_caught, _flowers.size() - 1)]
	_caught += 1
	fly.rotation = 0.0
	var tween := create_tween()
	tween.tween_property(fly, "scale", Vector2(1.2, 1.2), 0.15)
	tween.tween_property(fly, "position", flower - FLY_SIZE * 0.5, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(fly, "scale", Vector2(0.46, 0.46), 0.75)
	tween.tween_callback(_joy_at.bind(flower))
	tween.tween_interval(0.55)
	tween.tween_callback(_round_done)
	# This butterfly stays on its flower: take it out of the round's list.
	var i := _flies.find(fly)
	if i >= 0:
		_flies.remove_at(i)
		_fly_ids.remove_at(i)
	fly.disabled = true
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _clear_flies() -> void:
	for fly in _flies:
		if is_instance_valid(fly):
			_stop(fly)
			fly.queue_free()
	_flies.clear()
	_fly_ids.clear()


func _restart() -> void:
	_caught = 0
	# Take the butterflies off the flowers.
	for child in _root.get_children():
		if child is Button and child.disabled and child.get_child_count() > 0 and child.get_child(0) is GameFrame.Medal:
			child.queue_free()
	super._restart()
