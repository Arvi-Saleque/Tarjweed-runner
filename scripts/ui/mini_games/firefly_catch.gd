extends "res://scripts/ui/mini_games/mini_game.gd"
## জোনাকি ধরো (catch the firefly) - a night in the Sundarbans. Glowing
## fireflies drift over the dark water, each carrying a letter. A letter
## plays; the child taps the firefly with that letter and it flies into the
## jar. After a miss the letter is said again; Doel can point the way.
## Each firefly is a real little beetle (scripts/ui/bug_art.gd): head and
## feelers, flapping see-through wings, and a big glowing tail that holds
## the letter. The tap target stays a big 170 px square.

const BugArt = preload("res://scripts/ui/bug_art.gd")

const COL_NIGHT_TOP := Color("0E1A33")
const COL_NIGHT_LOW := Color("1B3A3A")
const FLY_SIZE := Vector2(170.0, 170.0)
## The beetle is drawn bigger than the tap square; its tail sits in the
## square's lower middle with the letter inside it.
const BUG_DRAW_SIZE: float = 230.0
const BUG_CENTER := Vector2(85.0, 58.0)
const PLAY_AREA := Rect2(160.0, 190.0, 1280.0, 440.0)
const JAR_CENTER := Vector2(800.0, 790.0)

var _flies: Array[Button] = []
var _fly_ids: Array[String] = []
var _drift_tweens: Array[Tween] = []
var _jar_fill: ColorRect
var _jar_count: int = 0
var _jar: JarArt
var _ambient: Control
## Each firefly wanders on its own: home, a few slow sine "breezes" and
## a gentle push away from the others, so none ever hides another.
var _wander: Array[Dictionary] = []


## One drawn firefly (sits behind the letter inside its button).
class FlyArt extends Control:
	const BugArtScript = preload("res://scripts/ui/bug_art.gd")
	var t: float = 0.0
	var phase: float = 0.0
	var glow_boost: float = 0.0
	var draw_size: float = 230.0
	var center := Vector2(85.0, 58.0)

	func _process(delta: float) -> void:
		t += delta
		glow_boost = move_toward(glow_boost, 0.0, delta * 0.35)
		queue_redraw()

	func _draw() -> void:
		BugArtScript.firefly(self, center, draw_size, t, phase, glow_boost)


func _ready() -> void:
	game_title = "জোনাকি ধরো"
	if not mission_mode:
		rounds_total = 8
	super._ready()


func _build_scene() -> void:
	# A summer night in 3D: the moon, stars, a hut with a lit window, a pond.
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	load("res://scripts/learning/stage/stage_presets.gd").build(stage, "night")
	# Far fireflies that only drift (not for catching).
	_ambient = AmbientFlies.new()
	_ambient.size = BASE_SIZE
	_ambient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_ambient)
	# The glass jar: glows brighter with every firefly caught.
	_jar = JarArt.new()
	_jar.position = JAR_CENTER - Vector2(110, 110)
	_jar.size = Vector2(220, 200)
	_jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_jar)
	_jar_fill = ColorRect.new()
	_jar_fill.visible = false
	_jar.add_child(_jar_fill)

	var tip := make_bangla_label("শোনো, তারপর সেই অক্ষরের জোনাকি ধরো", 28, Color("F6E7C8"))
	tip.position = Vector2(300, 120)
	tip.size = Vector2(1000, 50)
	tip.add_theme_constant_override("outline_size", 14)
	tip.add_theme_color_override("font_outline_color", Color("16243F"))
	_root.add_child(tip)


class AmbientFlies extends Control:
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		for k in 22:
			var s := float(k) * 1.618
			var p := Vector2(fposmod(130.0 * s + sin(t * 0.3 + s) * 120.0, size.x), 260.0 + fposmod(57.0 * s, 380.0) + sin(t * 0.7 + s * 2.0) * 30.0)
			var a := 0.35 + 0.35 * sin(t * 2.2 + s * 3.0)
			draw_circle(p, 10.0, Color(1.0, 0.95, 0.45, a * 0.25))
			draw_circle(p, 3.0, Color(1.0, 0.98, 0.7, a))


class JarArt extends Control:
	var count: int = 0
	var total: int = 8
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.58)
		var fill := clampf(float(count) / float(maxi(1, total)), 0.0, 1.0)
		if count > 0:
			for k in 3:
				draw_circle(c, 70.0 + 40.0 * fill + 18.0 * float(k), Color(1.0, 0.92, 0.4, (0.10 + 0.12 * fill) / float(k + 1)))
		var glass := StyleBoxFlat.new()
		glass.bg_color = Color(0.8, 0.95, 1.0, 0.16 + 0.12 * fill)
		glass.border_color = Color(0.85, 0.95, 1.0, 0.85)
		glass.set_border_width_all(4)
		glass.set_corner_radius_all(46)
		draw_style_box(glass, Rect2(Vector2(30, 40), Vector2(size.x - 60, size.y - 46)))
		draw_rect(Rect2(Vector2(50, 18), Vector2(size.x - 100, 26)), Color("8A5A35"))
		for k in count:
			var s := float(k) * 2.3
			var p := c + Vector2(sin(t * 1.3 + s) * 48.0, cos(t * 1.1 + s * 1.7) * 38.0)
			draw_circle(p, 9.0, Color(1.0, 0.95, 0.45, 0.35))
			draw_circle(p, 4.0, Color(1.0, 1.0, 0.75, 0.95))
		draw_line(Vector2(46, 60), Vector2(46, size.y - 30), Color(1, 1, 1, 0.45), 4.0)


func _start_round(question: Dictionary) -> void:
	_clear_flies()
	var choices: Array = question.get("choices", [])
	var count: int = choices.size()
	var slot_width: float = PLAY_AREA.size.x / float(count)
	for i in count:
		var letter_id: String = str(choices[i])
		var fly := Button.new()
		fly.size = FLY_SIZE
		fly.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			fly.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var art := FlyArt.new()
		art.size = FLY_SIZE
		art.draw_size = BUG_DRAW_SIZE
		art.center = BUG_CENTER
		art.phase = randf() * TAU
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fly.add_child(art)
		fly.add_child(_fly_label(letter_text(letter_id)))
		var home := Vector2(PLAY_AREA.position.x + slot_width * (float(i) + 0.5), PLAY_AREA.position.y + randf_range(60, PLAY_AREA.size.y - 60))
		fly.position = home - FLY_SIZE * 0.5
		fly.pivot_offset = FLY_SIZE * 0.5
		fly.scale = Vector2(0.2, 0.2)
		fly.pressed.connect(_on_fly_pressed.bind(i))
		_root.add_child(fly)
		_flies.append(fly)
		_fly_ids.append(letter_id)

		var appear := create_tween()
		appear.tween_property(fly, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_wander.append({"home": home, "f": Vector3(randf_range(0.35, 0.6), randf_range(0.5, 0.8), randf_range(0.2, 0.35)),
			"p": Vector3(randf() * TAU, randf() * TAU, randf() * TAU), "free": true, "pos": home})


func _fly_label(text: String) -> Label:
	var label := make_arabic_label(text, 80, Color("1E3A2A"))
	var tail := BUG_CENTER + Vector2(0.0, BUG_DRAW_SIZE * 0.18)
	var r: float = BUG_DRAW_SIZE * 0.30
	label.position = tail - Vector2(r, r)
	label.size = Vector2(r * 2.0, r * 2.0)
	return label


func _on_fly_pressed(index: int) -> void:
	if _round_locked or index < 0 or index >= _flies.size():
		return
	if _too_early():
		return
	var fly: Button = _flies[index]
	var right: bool = _answer(_fly_ids[index])
	if right:
		_wander[index]["free"] = false
		_catch(fly)
		return
	# A miss: that firefly dims and wiggles; the letter is said again (the
	# right one is never lit up: Doel points at it when help is asked for).
	var wiggle := create_tween()
	wiggle.tween_property(fly, "rotation", 0.18, 0.08)
	wiggle.tween_property(fly, "rotation", -0.18, 0.12)
	wiggle.tween_property(fly, "rotation", 0.0, 0.08)
	fly.modulate = Color(0.6, 0.6, 0.7, 0.7)


func _process(delta: float) -> void:
	super._process(delta)
	var spots: Array[Vector2] = []
	for i in _flies.size():
		var w: Dictionary = _wander[i]
		var f: Vector3 = w["f"]
		var ph: Vector3 = w["p"]
		var home: Vector2 = w["home"]
		spots.append(home + Vector2(sin(_clock * f.x + ph.x) * 80.0 + sin(_clock * f.z + ph.z) * 40.0,
			cos(_clock * f.y + ph.y) * 45.0 + sin(_clock * f.z * 1.7) * 20.0))
	for _pass in 3:
		for a in spots.size():
			for b in range(a + 1, spots.size()):
				var d := spots[b] - spots[a]
				if d.length() < 190.0:
					var push := (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * (190.0 - d.length()) * 0.5
					spots[a] -= push
					spots[b] += push
	for i in _flies.size():
		if bool(_wander[i]["free"]) and is_instance_valid(_flies[i]):
			var target := spots[i] - FLY_SIZE * 0.5
			_flies[i].position = _flies[i].position.lerp(target, clampf(delta * 3.0, 0.0, 1.0))


func _choice_control(letter_id: String) -> Control:
	var index: int = _fly_ids.find(letter_id)
	return _flies[index] if index >= 0 and index < _flies.size() else null


func _catch(fly: Button) -> void:
	for other in _flies:
		if other != fly:
			var fade := create_tween()
			fade.tween_property(other, "modulate:a", 0.0, 0.3)
	_jar.pivot_offset = _jar.size * 0.5
	var target := JAR_CENTER - FLY_SIZE * 0.5 + Vector2(0, -10)
	var tween := create_tween()
	tween.tween_property(fly, "scale", Vector2(1.25, 1.25), 0.15)
	tween.tween_property(fly, "position", target, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(fly, "scale", Vector2(0.25, 0.25), 0.6)
	tween.tween_callback(_fill_jar)
	tween.tween_interval(0.5)
	tween.tween_callback(_round_done)


func _fill_jar() -> void:
	_jar_count += 1
	_jar.count = _jar_count
	_jar.total = rounds_total
	var pop := create_tween()
	pop.tween_property(_jar, "scale", Vector2(1.08, 1.08), 0.12)
	pop.tween_property(_jar, "scale", Vector2.ONE, 0.18)
	var height: float = clampf(126.0 * float(_jar_count) / float(rounds_total), 0.0, 126.0)
	var tween := create_tween()
	tween.tween_property(_jar_fill, "size:y", height, 0.3)
	tween.parallel().tween_property(_jar_fill, "position:y", 138.0 - height, 0.3)


func _clear_flies() -> void:
	for tween in _drift_tweens:
		if tween and tween.is_valid():
			tween.kill()
	_drift_tweens.clear()
	for fly in _flies:
		if is_instance_valid(fly):
			fly.queue_free()
	_flies.clear()
	_fly_ids.clear()
	_wander.clear()


func _restart() -> void:
	_jar_count = 0
	_jar.count = 0
	_jar_fill.size.y = 0.0
	_jar_fill.position.y = 138.0
	super._restart()
