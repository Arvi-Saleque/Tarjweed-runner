extends CanvasLayer
## ExtremeHUD - the Extreme run's screen: score with multiplier and combo,
## distance, time and best, a speedometer, power-up timers, phase banners
## and short pop-up words for near misses, jumps and pick-ups.
##
## Layout follows the usual endless-runner screen: score top-left (the eye
## goes there first), pause top-right, speed bottom-right, power-ups
## bottom-left, and the middle of the screen left clear for the road.
## Every number has a dark outline so it reads over sky, road and rain.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const Director = preload("res://scripts/extreme/extreme_director.gd")

const COL_EMBER := Color("FF7A1A")
const COL_TEXT := Color("FFFFFF")
const COL_DIM := Color(1, 1, 1, 0.78)
const POWER_ORDER: Array[String] = ["nitro", "shield", "magnet", "slowmo"]


class Gauge extends Control:
	var value: float = 0.0
	var top: float = 140.0

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, 14)
		var r := minf(size.x, size.y) * 0.46
		var start := deg_to_rad(150.0)
		var sweep := deg_to_rad(240.0)
		draw_circle(c, r + 10.0, Color(0.05, 0.05, 0.08, 0.55))
		draw_arc(c, r, start, start + sweep, 48, Color(1, 1, 1, 0.18), 12.0, true)
		var k := clampf(value / top, 0.0, 1.0)
		var col := Color("4FD1FF").lerp(Color("FF5A1F"), k)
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
	_best_score = int(ExtremeMode.get_record(ExtremeMode.get_ride()).get("score", 0))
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
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.06, 0.05, 0.08, 0.45), Color(1, 0.48, 0.1, 0.55), 2, 22))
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
	_best = _label("সেরা: %s" % KidUI.bn(_best_score), 22, Color(1, 0.85, 0.5, 0.9), 5)
	_best.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_best.position = Vector2(48, 148)
	_best.size = Vector2(390, 32)
	_root.add_child(_best)

	# Pause (top right).
	var pause := KidUI.make_button("॥", 40, Vector2(92, 92), Color(0.12, 0.1, 0.14, 0.8))
	KidUI.apply_candy_style(pause, Color(0.16, 0.13, 0.18), 46)
	pause.position = Vector2(1484, 22)
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	pause.pressed.connect(func() -> void:
		if GameManager.is_playing():
			GameManager.pause_game())
	_root.add_child(pause)

	# Phase banner (top centre).
	_phase_banner = _label("", 48, Color("FFE2B8"), 10)
	_phase_banner.position = Vector2(400, 120)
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
	var unit := _label("কিমি/ঘণ্টা", 20, COL_DIM, 4)
	unit.position = Vector2(1360, 790)
	unit.size = Vector2(220, 30)
	_root.add_child(unit)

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
	_hint.position = Vector2(300, 760)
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
	return "← → লেন  ·  ↑ লাফ  ·  ↓ স্লাইড"


func _process(_delta: float) -> void:
	if not GameManager.is_playing():
		return
	var kmh := int(round(GameManager.current_speed * 3.6))
	_speed_label.text = KidUI.bn(kmh)
	_gauge.value = float(kmh)
	_gauge.queue_redraw()
	var time_text := ExtremeMode.format_time(GameManager.play_time)
	_stats.text = "%s মি  ·  %s" % [KidUI.bn(int(GameManager.distance)), _bn_any(time_text)]
	if _director:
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
	_score.text = KidUI.bn(score)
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


func _on_popup(text: String, color: Color) -> void:
	var label := _label(_bn_any(text), 40, color, 9)
	label.size = Vector2(700, 64)
	label.position = Vector2(450, 300 + randf_range(-30.0, 30.0))
	label.pivot_offset = label.size * 0.5
	label.scale = Vector2(0.6, 0.6)
	_pop_layer.add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", label.position.y - 70.0, 0.7)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tween.tween_callback(label.queue_free)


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
