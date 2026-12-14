extends "res://scripts/ui/mini_games/mini_game.gd"
## জোনাকি ধরো (catch the firefly) - a night in the Sundarbans. Glowing
## fireflies drift over the dark water, each carrying a letter. A letter
## plays; the child taps the firefly with that letter and it flies into the
## jar. After a miss the right firefly glows brighter and waits to be tapped.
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
	rounds_total = 8
	super._ready()


func _build_scene() -> void:
	var sky := ColorRect.new()
	sky.size = BASE_SIZE
	sky.color = COL_NIGHT_TOP
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(sky)
	var low := ColorRect.new()
	low.position = Vector2(0, 520)
	low.size = Vector2(BASE_SIZE.x, 380)
	low.color = COL_NIGHT_LOW
	low.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(low)

	# Stars that twinkle.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var star := ColorRect.new()
		var s: float = rng.randf_range(2.0, 5.0)
		star.size = Vector2(s, s)
		star.position = Vector2(rng.randf_range(0, BASE_SIZE.x), rng.randf_range(110, 480))
		star.color = Color(1, 1, 1, rng.randf_range(0.4, 0.9))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(star)
		var twinkle := create_tween().set_loops()
		twinkle.tween_property(star, "modulate:a", 0.3, rng.randf_range(0.8, 1.8))
		twinkle.tween_property(star, "modulate:a", 1.0, rng.randf_range(0.8, 1.8))

	# Mangrove silhouettes along the water.
	for i in 9:
		var trunk := ColorRect.new()
		var x: float = 40.0 + 190.0 * float(i) + rng.randf_range(-30, 30)
		var h: float = rng.randf_range(150, 260)
		trunk.position = Vector2(x, 640 - h)
		trunk.size = Vector2(16, h)
		trunk.color = Color("0B1712")
		trunk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(trunk)
		var crown := Panel.new()
		var w: float = rng.randf_range(130, 190)
		crown.position = Vector2(x + 8 - w * 0.5, 640 - h - w * 0.45)
		crown.size = Vector2(w, w * 0.6)
		crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crown.add_theme_stylebox_override("panel", make_style(Color("10251A"), Color(0, 0, 0, 0), 0, int(w * 0.3)))
		_root.add_child(crown)

	# The jar at the bottom: fills a little with every firefly caught.
	var jar := Panel.new()
	jar.position = JAR_CENTER - Vector2(90, 80)
	jar.size = Vector2(180, 150)
	jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jar.add_theme_stylebox_override("panel", make_style(Color(0.8, 0.95, 1.0, 0.18), Color(0.85, 0.95, 1.0, 0.8), 4, 40))
	_root.add_child(jar)
	_jar_fill = ColorRect.new()
	_jar_fill.color = Color(1.0, 0.93, 0.4, 0.55)
	_jar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jar_fill.position = Vector2(12, 138)
	_jar_fill.size = Vector2(156, 0)
	jar.add_child(_jar_fill)
	var lid := Panel.new()
	lid.position = JAR_CENTER - Vector2(70, 100)
	lid.size = Vector2(140, 26)
	lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lid.add_theme_stylebox_override("panel", make_style(Color("8A5A35"), Color("5A3A20"), 2, 10))
	_root.add_child(lid)

	var tip := make_bangla_label("শোনো, তারপর সেই অক্ষরের জোনাকি ধরো", 28, Color("F6E7C8"))
	tip.position = Vector2(300, 120)
	tip.size = Vector2(1000, 50)
	_root.add_child(tip)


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
		# Slow drift around its home spot.
		var drift := create_tween().set_loops()
		for k in 3:
			var offset := Vector2(randf_range(-70, 70), randf_range(-45, 45))
			drift.tween_property(fly, "position", home - FLY_SIZE * 0.5 + offset, randf_range(1.4, 2.2)).set_trans(Tween.TRANS_SINE)
		_drift_tweens.append(drift)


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
	var fly: Button = _flies[index]
	var right: bool = _answer(_fly_ids[index])
	if right:
		_drift_tweens[index].kill()
		_catch(fly)
		return
	# A miss: that firefly dims and wiggles; the right one glows brighter.
	var wiggle := create_tween()
	wiggle.tween_property(fly, "rotation", 0.18, 0.08)
	wiggle.tween_property(fly, "rotation", -0.18, 0.12)
	wiggle.tween_property(fly, "rotation", 0.0, 0.08)
	fly.modulate = Color(0.6, 0.6, 0.7, 0.7)
	var right_index: int = _fly_ids.find(str(_current.get("correct", "")))
	if right_index >= 0:
		var right_fly: Button = _flies[right_index]
		var right_art := right_fly.get_child(0)
		if right_art is FlyArt:
			(right_art as FlyArt).glow_boost = 0.9
		var glow := create_tween().set_loops(3)
		glow.tween_property(right_fly, "scale", Vector2(1.18, 1.18), 0.3)
		glow.tween_property(right_fly, "scale", Vector2.ONE, 0.3)


func _catch(fly: Button) -> void:
	for other in _flies:
		if other != fly:
			var fade := create_tween()
			fade.tween_property(other, "modulate:a", 0.0, 0.3)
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


func _restart() -> void:
	_jar_count = 0
	_jar_fill.size.y = 0.0
	_jar_fill.position.y = 138.0
	super._restart()
