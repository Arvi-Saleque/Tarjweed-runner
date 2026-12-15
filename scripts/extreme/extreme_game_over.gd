extends CanvasLayer
## ExtremeGameOver - the end of an Extreme run: what ended it, the score
## (with a "new record" badge), the run against the ride's best, and a big
## "আবার খেলো" that restarts at once (Enter / Space work too).
##
## It appears 0.8 s after the crash so the crash itself can be seen, and the
## restart button takes the focus, because in this kind of game the next run
## is the reward.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")

const GAME_SCENE := "res://scenes/game.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const COL_EMBER := Color("FF7A1A")
const COL_PANEL := Color(0.07, 0.06, 0.09, 0.92)

var _holder: Control
var _root: Control
var _shown: bool = false
var _restart: Button


func _ready() -> void:
	if not GameManager.is_extreme_mode():
		queue_free()
		return
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_connect.call_deferred()


func _connect() -> void:
	var director := get_tree().get_first_node_in_group("extreme_director")
	if director:
		director.connect("run_finished", _on_run_finished)


func _on_run_finished(result: Dictionary) -> void:
	if _shown:
		return
	_shown = true
	await get_tree().create_timer(0.8, true).timeout
	if not is_inside_tree():
		return
	_build(result)
	visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		_restart_run()


func _label(text: String, size: int, color: Color, outline: int = 0) -> Label:
	var label := KidUI.make_label(text, size, color)
	if outline > 0:
		label.add_theme_constant_override("outline_size", outline)
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.9))
	return label


func _build(result: Dictionary) -> void:
	_holder = Control.new()
	add_child(_holder)
	_root = KidUI.make_screen(_holder, Color(0.04, 0.02, 0.02, 0.62))
	var ride: String = str(result.get("ride", "car"))
	var before: Dictionary = result.get("before", {})
	var new_best: bool = bool(result.get("new_score", false))

	var panel := Panel.new()
	panel.position = Vector2(400, 70)
	panel.size = Vector2(800, 760)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(COL_PANEL, COL_EMBER, 4, 34))
	_root.add_child(panel)

	var reason := _label(str(result.get("reason", "রান শেষ")), 34, Color("FFB48A"))
	reason.position = Vector2(400, 100)
	reason.size = Vector2(800, 50)
	_root.add_child(reason)
	var diff: String = str(result.get("difficulty", "extreme"))
	var ride_line := _label("%s  ·  %s লেভেল" % [ExtremeMode.ride_name(ride), str(ExtremeMode.DIFFICULTY_NAMES.get(diff, ""))], 26, ExtremeMode.DIFFICULTY_COLORS.get(diff, Color(1, 1, 1, 0.65)))
	ride_line.position = Vector2(400, 146)
	ride_line.size = Vector2(800, 40)
	_root.add_child(ride_line)

	var final_score := int(result.get("score", 0))
	var score_label := _label(KidUI.bn(0), 110, Color.WHITE, 10)
	score_label.position = Vector2(400, 172)
	score_label.size = Vector2(800, 130)
	score_label.pivot_offset = score_label.size * 0.5
	_root.add_child(score_label)
	# The score counts up, then lands with a bump (gold and sparks on a record).
	var count := score_label.create_tween()
	count.tween_method(func(v: float) -> void: score_label.text = KidUI.bn(int(v)), 0.0, float(final_score), clampf(0.5 + float(final_score) / 20000.0, 0.6, 1.6)).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	count.tween_property(score_label, "scale", Vector2(1.12, 1.12), 0.09)
	count.tween_property(score_label, "scale", Vector2.ONE, 0.2)
	if new_best:
		count.tween_callback(func() -> void:
			score_label.add_theme_color_override("font_color", Color("FFC94A"))
			_sparks(score_label.position + score_label.size * 0.5))
	if new_best:
		var badge := _label("নতুন রেকর্ড!", 36, Color("1A0E05"))
		var badge_panel := Panel.new()
		badge_panel.position = Vector2(630, 334)
		badge_panel.size = Vector2(340, 56)
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFD54A"), Color("FFB300"), 3, 31))
		_root.add_child(badge_panel)
		badge.position = badge_panel.position
		badge.size = badge_panel.size
		_root.add_child(badge)
		KidUI.breathe(badge_panel, 0.05, 1.0)
	else:
		var best := _label("সেরা: %s" % KidUI.bn(int(before.get("score", 0))), 30, Color("FFD9A8"))
		best.position = Vector2(400, 326)
		best.size = Vector2(800, 50)
		_root.add_child(best)

	# The run against the best, three columns.
	var cols := [
		["দূরত্ব", "%s মি" % KidUI.bn(int(result.get("distance", 0))), "সেরা %s মি" % KidUI.bn(int(before.get("distance", 0))), bool(result.get("new_distance", false))],
		["সময়", _bn_any(ExtremeMode.format_time(float(result.get("time", 0.0)))), "সেরা %s" % _bn_any(ExtremeMode.format_time(float(before.get("time", 0.0)))), bool(result.get("new_time", false))],
		["সর্বোচ্চ গুণ", "×" + _bn_any(("%.2f" % float(result.get("max_multiplier", 1.0))).rstrip("0").rstrip(".")), "", false],
	]
	for i in cols.size():
		var col: Array = cols[i]
		var x := 440.0 + float(i) * 245.0
		var head := _label(str(col[0]), 24, Color(1, 1, 1, 0.6))
		head.position = Vector2(x, 400)
		head.size = Vector2(230, 34)
		_root.add_child(head)
		var value := _label(str(col[1]), 40, Color("FFE2B8") if bool(col[3]) else Color.WHITE)
		value.position = Vector2(x, 432)
		value.size = Vector2(230, 56)
		_root.add_child(value)
		if not str(col[2]).is_empty():
			var sub := _label(("নতুন সেরা!" if bool(col[3]) else str(col[2])), 20, COL_EMBER if bool(col[3]) else Color(1, 1, 1, 0.5))
			sub.position = Vector2(x, 486)
			sub.size = Vector2(230, 30)
			_root.add_child(sub)
	var extra := _label("একচুলের জন্য বাঁচা: %s  ·  কয়েন: %s  ·  ভেঙে বেরোনো: %s" % [
		KidUI.bn(int(result.get("near_misses", 0))), KidUI.bn(int(result.get("coins", 0))), KidUI.bn(int(result.get("smashed", 0)))
	], 22, Color(1, 1, 1, 0.7))
	extra.position = Vector2(400, 522)
	extra.size = Vector2(800, 34)
	_root.add_child(extra)
	var top: Array = result.get("top_speed", [0, ""])
	var extra2 := _label("সর্বোচ্চ গতি: %s %s  ·  ঘটনা পার: %s  ·  নিখুঁত রান: %s" % [
		KidUI.bn(int(top[0])), str(top[1]), KidUI.bn(int(result.get("events", 0))), KidUI.bn(int(result.get("perfect", 0)))
	], 22, Color("3EC8FF"))
	extra2.position = Vector2(400, 556)
	extra2.size = Vector2(800, 34)
	_root.add_child(extra2)

	_restart = KidUI.make_glossy_button("▶  আবার খেলো", 46, Vector2(460, 108), COL_EMBER, 30)
	_restart.position = Vector2(570, 600)
	_restart.pressed.connect(_restart_run)
	_root.add_child(_restart)
	KidUI.breathe(_restart, 0.03, 1.4)
	var hint := _label("Enter / Space চাপলেও আবার শুরু", 20, Color(1, 1, 1, 0.45))
	hint.position = Vector2(400, 710)
	hint.size = Vector2(800, 30)
	_root.add_child(hint)

	var other := KidUI.make_button("অন্য রাইড", 30, Vector2(240, 76), Color(0.25, 0.22, 0.3))
	other.position = Vector2(560, 742)
	other.pressed.connect(func() -> void:
		GameManager.open_extreme_on_menu = true
		_to_menu())
	_root.add_child(other)
	var home := KidUI.make_button("হোম", 30, Vector2(200, 76), Color(0.25, 0.22, 0.3))
	home.position = Vector2(840, 742)
	home.pressed.connect(_to_menu)
	_root.add_child(home)
	KidUI.open_screen(_holder, _root)


func _sparks(center: Vector2) -> void:
	var colors := [Color("FFC94A"), Color("FF7A1A"), Color("3EC8FF"), Color.WHITE]
	for i in 26:
		var dot := ColorRect.new()
		dot.color = colors[i % colors.size()]
		dot.size = Vector2(10, 10) if i % 2 == 0 else Vector2(16, 6)
		dot.position = center
		dot.rotation = randf() * TAU
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(dot)
		var angle := TAU * float(i) / 26.0 + randf_range(-0.12, 0.12)
		var reach := randf_range(160.0, 330.0)
		var fly := dot.create_tween()
		fly.tween_property(dot, "position", center + Vector2(cos(angle), sin(angle) * 0.7) * reach, 0.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		fly.parallel().tween_property(dot, "modulate:a", 0.0, 0.9).set_delay(0.3)
		fly.tween_callback(dot.queue_free)


static func _bn_any(text: String) -> String:
	var out := ""
	for ch in text:
		out += KidUI.BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


func _restart_run() -> void:
	if get_tree().paused:
		get_tree().paused = false
	SceneManager.change_scene(GAME_SCENE)


func _to_menu() -> void:
	if get_tree().paused:
		get_tree().paused = false
	GameManager.go_to_menu()
	SceneManager.change_scene(MENU_SCENE)
