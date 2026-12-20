extends CanvasLayer
## ExtremeHUD - the Extreme run's screen: score with multiplier and combo,
## distance, time and best, a speedometer, power-up timers, phase banners
## and short pop-up words for near misses, jumps and pick-ups.
##
## Layout follows the usual endless-runner screen: score top-left (the eye
## goes there first), pause top-right, speed bottom-right, power-ups
## bottom-left, and the middle of the screen left clear for the road.
## Every number has a dark outline so it reads over sky, road and rain.
## Colours: charcoal panels, ember orange, metallic gold for records and
## electric blue for speed. The score counts up to its value, the level
## shows as a badge, and random events get a banner (a warning first, then
## a bar that runs down while the event lasts).

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const Director = preload("res://scripts/extreme/extreme_director.gd")

const COL_EMBER := Color("FF7A1A")
const COL_GOLD := Color("FFC94A")
const COL_BLUE := Color("3EC8FF")
const COL_CHARCOAL := Color(0.07, 0.07, 0.09, 0.66)
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const COL_TEXT := Color("FFFFFF")
const COL_DIM := Color(1, 1, 1, 0.78)
const POWER_ORDER: Array[String] = ["nitro", "shield", "magnet", "slowmo"]


class Gauge extends Control:
	var value: float = 0.0
	var top: float = 200.0

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, 14)
		var r := minf(size.x, size.y) * 0.46
		var start := deg_to_rad(150.0)
		var sweep := deg_to_rad(240.0)
		draw_circle(c, r + 10.0, Color(0.05, 0.05, 0.08, 0.55))
		draw_arc(c, r, start, start + sweep, 48, Color(1, 1, 1, 0.18), 12.0, true)
		var k := clampf(value / top, 0.0, 1.0)
		var col := Color("3EC8FF").lerp(Color("FF5A1F"), k * k)
		draw_arc(c, r, start, start + sweep * k, 48, col, 12.0, true)
		for i in 9:
			var a := start + sweep * float(i) / 8.0
			draw_line(c + Vector2(cos(a), sin(a)) * (r - 18.0), c + Vector2(cos(a), sin(a)) * (r - 8.0), Color(1, 1, 1, 0.5), 2.0)


var _director: Node
var _root: Control
var _score: Label
var _mult: Label
var _combo_bar: ColorRect
var _combo_back: ColorRect
var _stats: Label
var _best: Label
var _phase_banner: Label
var _gauge: Gauge
var _speed_label: Label
var _power_box: VBoxContainer
var _power_rows: Dictionary = {}
var _pop_layer: Control
var _hint: Label
var _best_score: int = 0
var _record_shown: bool = false
var _unit: Label
var _badge: Label
var _spare: Label
var _event_panel: Panel
var _event_title: Label
var _event_bar: ColorRect
var _warn: Label
var _shown_score: float = 0.0
var _target_score: int = 0
var _top_display: float = 200.0
## Frames per second, top right, when the gear settings turn it on.
var _fps: Label
var _fps_time: float = 0.0
var _fps_worst: float = 0.0


func _ready() -> void:
	if not GameManager.is_extreme_mode():
		queue_free()
		return
	layer = 11
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_root)
	holder.resized.connect(func() -> void: KidUI.fit_root(holder, _root))
	KidUI.fit_root.call_deferred(holder, _root)
	ExtremeMode.configure()
	_best_score = int(ExtremeMode.get_record(ExtremeMode.current_ride(), ExtremeMode.current_difficulty()).get("score", 0))
	_top_display = float(ExtremeMode.display_speed(ExtremeMode.top_speed())[0]) * 1.12
	_build()
	_connect.call_deferred()


func _connect() -> void:
	_director = get_tree().get_first_node_in_group("extreme_director")
	if _director == null:
		return
	_director.connect("popup", _on_popup)
	_director.connect("phase_changed", _on_phase)
	_director.connect("powers_changed", _refresh_powers)
	_director.connect("score_changed", _on_score)
	_director.connect("event_banner", _on_event)
	GameManager.game_over_triggered.connect(func() -> void: visible = false)


func _label(text: String, size: int, color: Color, outline: int = 8) -> Label:
	var label := KidUI.make_label(text, size, color)
	label.add_theme_constant_override("outline_size", outline)
	label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.03, 0.9))
	return label


func _build() -> void:
	# Score block (top left).
	var panel := Panel.new()
	panel.position = Vector2(24, 20)
	panel.size = Vector2(430, 170)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(COL_CHARCOAL, Color(1, 0.48, 0.1, 0.7), 2, 22))
	_root.add_child(panel)
	_score = _label("০", 64, COL_TEXT)
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_score.position = Vector2(46, 22)
	_score.size = Vector2(280, 80)
	_root.add_child(_score)
	_mult = _label("×১", 40, COL_EMBER)
	_mult.position = Vector2(320, 30)
	_mult.size = Vector2(120, 64)
	_root.add_child(_mult)
	_combo_back = ColorRect.new()
	_combo_back.color = Color(1, 1, 1, 0.16)
	_combo_back.position = Vector2(48, 104)
	_combo_back.size = Vector2(386, 8)
	_combo_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_combo_back)
	_combo_bar = ColorRect.new()
	_combo_bar.color = COL_EMBER
	_combo_bar.position = _combo_back.position
	_combo_bar.size = Vector2(0, 8)
	_combo_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_combo_bar)
	_stats = _label("", 26, COL_DIM, 6)
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_stats.position = Vector2(48, 116)
	_stats.size = Vector2(390, 36)
	_root.add_child(_stats)
	_best = _label("সেরা: %s" % KidUI.bn(_best_score), 22, COL_GOLD, 5)
	_best.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_best.position = Vector2(48, 148)
	_best.size = Vector2(390, 32)
	_root.add_child(_best)

	# Level badge (on the score panel's top edge) and a spare life (Hard).
	var diff := ExtremeMode.current_difficulty()
	_badge = _label(str(ExtremeMode.DIFFICULTY_NAMES.get(diff, "")), 22, COL_TEXT, 5)
	var badge_panel := Panel.new()
	badge_panel.position = Vector2(300, 6)
	badge_panel.size = Vector2(140, 34)
	badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_panel.add_theme_stylebox_override("panel", KidUI.make_style(ExtremeMode.DIFFICULTY_COLORS.get(diff, COL_EMBER), Color(1, 1, 1, 0.5), 2, 14))
	_root.add_child(badge_panel)
	_badge.position = Vector2(0, -2)
	_badge.size = badge_panel.size
	badge_panel.add_child(_badge)
	_spare = _label("", 22, Color("FFB02E"), 5)
	_spare.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_spare.position = Vector2(48, 192)
	_spare.size = Vector2(390, 32)
	_root.add_child(_spare)

	# Event banner: the warning and the running event (a bar at the top).
	# The warning's two lines (what comes and what it does) sit low on the
	# screen, under the ride and between the power-ups and the speedometer,
	# right above the feedback words' slot (POPUP_SLOT): neither covers the
	# road ahead, and the two never overlap.
	_warn = _label("", 28, COL_TEXT, 8)
	_warn.position = WARN_SLOT
	_warn.size = Vector2(800, 78)
	_warn.add_theme_constant_override("line_spacing", -22)
	_warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warn.modulate.a = 0.0
	_root.add_child(_warn)
	_event_panel = Panel.new()
	_event_panel.position = Vector2(600, 22)
	_event_panel.size = Vector2(400, 74)
	_event_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_panel.add_theme_stylebox_override("panel", KidUI.make_style(COL_CHARCOAL, COL_EMBER, 2, 18))
	_event_panel.visible = false
	_root.add_child(_event_panel)
	_event_title = _label("", 28, COL_TEXT, 6)
	_event_title.position = Vector2(0, 4)
	_event_title.size = Vector2(400, 40)
	_event_panel.add_child(_event_title)
	var ev_back := ColorRect.new()
	ev_back.color = Color(1, 1, 1, 0.15)
	ev_back.position = Vector2(24, 52)
	ev_back.size = Vector2(352, 8)
	_event_panel.add_child(ev_back)
	_event_bar = ColorRect.new()
	_event_bar.position = ev_back.position
	_event_bar.size = ev_back.size
	_event_panel.add_child(_event_bar)

	# Pause (top right).
	var pause := KidUI.make_button("॥", 40, Vector2(92, 92), Color(0.12, 0.1, 0.14, 0.8))
	KidUI.apply_candy_style(pause, Color(0.16, 0.13, 0.18), 46)
	pause.position = Vector2(1484, 22)
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	pause.pressed.connect(func() -> void:
		if GameManager.is_playing():
			GameManager.pause_game())
	_root.add_child(pause)

	_fps = _label("", 20, Color("B9F5C4"), 4)
	_fps.position = Vector2(1180, 120)
	_fps.size = Vector2(400, 60)
	_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps.visible = ExtremeMode.get_fps()
	_root.add_child(_fps)

	# Phase banner (top centre).
	_phase_banner = _label("", 48, Color("FFE2B8"), 10)
	_phase_banner.position = Vector2(400, 112)
	_phase_banner.size = Vector2(800, 80)
	_phase_banner.modulate.a = 0.0
	_root.add_child(_phase_banner)

	# Speedometer (bottom right).
	_gauge = Gauge.new()
	_gauge.position = Vector2(1360, 660)
	_gauge.size = Vector2(220, 220)
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_gauge)
	_speed_label = _label("০", 54, COL_TEXT)
	_speed_label.position = Vector2(1360, 724)
	_speed_label.size = Vector2(220, 70)
	_root.add_child(_speed_label)
	_unit = _label(str(ExtremeMode.display_speed(0.0)[1]), 20, COL_BLUE, 4)
	_unit.position = Vector2(1360, 790)
	_unit.size = Vector2(220, 30)
	_root.add_child(_unit)
	_gauge.top = _top_display

	# Power-ups (bottom left).
	_power_box = VBoxContainer.new()
	_power_box.position = Vector2(26, 620)
	_power_box.size = Vector2(320, 260)
	_power_box.alignment = BoxContainer.ALIGNMENT_END
	_power_box.add_theme_constant_override("separation", 8)
	_power_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_power_box)

	_pop_layer = Control.new()
	_pop_layer.size = KidUI.BASE_SIZE
	_pop_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_pop_layer)

	_hint = _label(_hint_text(), 34, COL_TEXT, 8)
	_hint.position = Vector2(300, WARN_SLOT.y)
	_hint.size = Vector2(1000, 70)
	_root.add_child(_hint)
	var fade := _hint.create_tween()
	fade.tween_interval(4.0)
	fade.tween_property(_hint, "modulate:a", 0.0, 0.8)


func _hint_text() -> String:
	match ExtremeMode.get_ride():
		"car":
			return "← → লেন বদলাও  ·  র‍্যাম্পে উঠে খাদ পার হও"
		"bike":
			return "← → লেন  ·  ↑ লাফ  ·  সাঁকো ধরে চলো"
		"boat":
			return "← → নৌকা ঘোরাও  ·  স্রোত ধরো"
		"plane":
			return "← → লেন  ·  ↑ ওপরে  ·  ↓ নিচে  ·  রিং ধরো"
	return "← → লেন  ·  ↑ লাফ  ·  ↓ স্লাইড"


func _process(delta: float) -> void:
	if _fps.visible:
		# The phone test's numbers: frames a second, the slowest frame of the
		# last half second, the draw calls and the graphics level.
		_fps_worst = maxf(_fps_worst, delta)
		_fps_time -= delta
		if _fps_time <= 0.0:
			_fps_time = 0.5
			var calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			# CPU: the game's own scripts and physics this frame. When it is
			# small but FPS is low, the graphics chip is what holds it back.
			var cpu := (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
			var res := int(round(get_viewport().scaling_3d_scale * 100.0))
			_fps.text = "FPS %d · ধীরতম %.0f ms\n%d draw · CPU %.0f ms · %s %d%%" % [int(Engine.get_frames_per_second()), _fps_worst * 1000.0,
				calls, cpu, GraphicsSettings.get_display_name(GraphicsSettings.get_level()), res]
			_fps_worst = 0.0
	if not GameManager.is_playing():
		return
	# Each ride shows its own speed: a runner's or a cyclist's real km/h, a
	# car's km/h, a boat's knots.
	var shown: Array = ExtremeMode.display_speed(GameManager.current_speed)
	_speed_label.text = KidUI.bn(int(shown[0]))
	_gauge.value = float(shown[0])
	_gauge.queue_redraw()
	# The score counts up to its value.
	_shown_score = move_toward(_shown_score, float(_target_score), maxf(absf(float(_target_score) - _shown_score) * delta * 8.0, delta * 60.0))
	_score.text = KidUI.bn(int(_shown_score))
	_update_event_bar()
	var time_text := ExtremeMode.format_time(GameManager.play_time)
	_stats.text = "%s মি  ·  %s" % [KidUI.bn(int(GameManager.distance)), _bn_any(time_text)]
	if _director:
		var spare_left: int = int(_director.get("spare"))
		_spare.text = "বাড়তি জীবন: %s" % KidUI.bn(spare_left) if spare_left > 0 else ""
		var left: float = float(_director.get("combo_timer"))
		_combo_bar.size.x = 386.0 * clampf(left / 4.0, 0.0, 1.0)
		var powers: Dictionary = _director.get("powers")
		for key: String in _power_rows:
			var row: Dictionary = _power_rows[key]
			var bar: ColorRect = row["bar"]
			var total: float = float(Director.POWER_TIME.get(key, 5.0))
			bar.size.x = 220.0 * clampf(float(powers.get(key, 0.0)) / total, 0.0, 1.0)


static func _bn_any(text: String) -> String:
	var out := ""
	for ch in text:
		out += KidUI.BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


func _on_score(score: int, multiplier: float, _combo: int) -> void:
	if score - _target_score >= 40:
		var pulse := _score.create_tween()
		_score.pivot_offset = Vector2(0, 40)
		pulse.tween_property(_score, "scale", Vector2(1.12, 1.12), 0.08)
		pulse.tween_property(_score, "scale", Vector2.ONE, 0.16)
	_target_score = score
	var mult_text := ("%.2f" % multiplier).rstrip("0").rstrip(".")
	_mult.text = "×" + _bn_any(mult_text)
	_mult.modulate.a = 1.0 if multiplier > 1.0 else 0.45
	if not _record_shown and _best_score > 0 and score > _best_score:
		_record_shown = true
		_on_popup("নতুন রেকর্ড!", Color("FFD54A"))
		_best.text = "নতুন রেকর্ড চলছে!"


func _on_phase(index: int, title: String) -> void:
	if index == 0:
		_phase_banner.text = "এক্সট্রিম রান শুরু!"
	else:
		_phase_banner.text = "ধাপ %s: %s" % [KidUI.bn(index + 1), title]
	var tween := _phase_banner.create_tween()
	_phase_banner.modulate.a = 0.0
	_phase_banner.scale = Vector2(0.8, 0.8)
	_phase_banner.pivot_offset = _phase_banner.size * 0.5
	tween.tween_property(_phase_banner, "modulate:a", 1.0, 0.2)
	tween.parallel().tween_property(_phase_banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.8)
	tween.tween_property(_phase_banner, "modulate:a", 0.0, 0.5)


## Feedback words ("একচুলের জন্য!", "+১২৫" ...) take turns in one slot at
## the bottom of the screen, under the warning line, so they never cover
## the road ahead and two never sit on top of each other. Each shows only
## for a moment; a short queue keeps the newest two.
const WARN_SLOT := Vector2(400, 740)
const POPUP_SLOT := Vector2(450, 824)
const POPUP_TIME := 0.5
var _pop_queue: Array = []
var _pop_busy: bool = false


func _on_popup(text: String, color: Color) -> void:
	_pop_queue.append([_bn_any(text), color])
	while _pop_queue.size() > 2:
		_pop_queue.pop_front()
	if not _pop_busy:
		_next_popup()


func _next_popup() -> void:
	if _pop_queue.is_empty():
		_pop_busy = false
		return
	_pop_busy = true
	var item: Array = _pop_queue.pop_front()
	# Hurry when more are waiting.
	var time: float = POPUP_TIME * (0.65 if not _pop_queue.is_empty() else 1.0)
	var label := _label(str(item[0]), 32, item[1], 8)
	label.size = Vector2(700, 54)
	label.position = POPUP_SLOT
	label.pivot_offset = label.size * 0.5
	label.scale = Vector2(0.6, 0.6)
	_pop_layer.add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", POPUP_SLOT.y - 10.0, time)
	tween.parallel().tween_property(label, "modulate:a", 0.0, time * 0.45).set_delay(time * 0.55)
	tween.tween_callback(label.queue_free)
	var next := label.create_tween()
	# The next word comes only once this one is gone (no overlap).
	next.tween_interval(0.14 + time + 0.02)
	next.tween_callback(_next_popup)


func _refresh_powers() -> void:
	if _director == null:
		return
	var powers: Dictionary = _director.get("powers")
	var names: Dictionary = Director.POWER_NAMES
	var colors: Dictionary = Director.POWER_COLORS
	for key in POWER_ORDER:
		var active: bool = float(powers.get(key, 0.0)) > 0.0
		if active and not _power_rows.has(key):
			var row := Panel.new()
			row.custom_minimum_size = Vector2(300, 54)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.06, 0.05, 0.08, 0.6), colors[key], 3, 16))
			var name_label := _label(str(names[key]), 26, COL_TEXT, 5)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			name_label.position = Vector2(16, 2)
			name_label.size = Vector2(260, 34)
			row.add_child(name_label)
			var back := ColorRect.new()
			back.color = Color(1, 1, 1, 0.15)
			back.position = Vector2(16, 38)
			back.size = Vector2(220, 8)
			row.add_child(back)
			var bar := ColorRect.new()
			bar.color = colors[key]
			bar.position = back.position
			bar.size = back.size
			row.add_child(bar)
			_power_box.add_child(row)
			_power_rows[key] = {"row": row, "bar": bar}
		elif not active and _power_rows.has(key):
			var old: Dictionary = _power_rows[key]
			(old["row"] as Control).queue_free()
			_power_rows.erase(key)


# =============================================================================
# Events
# =============================================================================

func _on_event(title: String, line: String, color: Color, warning: bool) -> void:
	if warning:
		_warn.text = "সামনে %s\n%s" % [title, line]
		_warn.add_theme_color_override("font_color", color)
		_warn.pivot_offset = _warn.size * 0.5
		_warn.scale = Vector2(0.85, 0.85)
		var tween := _warn.create_tween()
		_warn.modulate.a = 0.0
		tween.tween_property(_warn, "modulate:a", 1.0, 0.15)
		tween.parallel().tween_property(_warn, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for i in 2:
			tween.tween_property(_warn, "modulate:a", 0.55, 0.25)
			tween.tween_property(_warn, "modulate:a", 1.0, 0.25)
		tween.tween_property(_warn, "modulate:a", 0.0, 0.4)
	else:
		_event_title.text = title
		_event_title.add_theme_color_override("font_color", color)
		_event_bar.color = color
		(_event_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color = color
		_event_panel.visible = true


func _update_event_bar() -> void:
	if not _event_panel.visible:
		return
	var t: float = GameManager.play_time + ExtremeMode.time_offset
	var now: Dictionary = ExtremeEvents.at(t)
	if now.is_empty():
		_event_panel.visible = false
		return
	var start: float = now["start"]
	var end: float = now["end"]
	_event_bar.size.x = 352.0 * clampf((end - t) / maxf(end - start, 0.1), 0.0, 1.0)
