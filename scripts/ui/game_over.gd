extends CanvasLayer
## GameOver — End-of-run screen with score display, high score comparison, and navigation.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const SunRaysScript = preload("res://scripts/ui/kit/sun_rays.gd")

var _overlay: ColorRect
var _panel: PanelContainer
var _score_value: Label
var _high_score_label: Label
var _new_best_label: Label
var _coins_label: Label
var _distance_label: Label
var _retry_btn: Button
var _menu_btn: Button
var _skin: String = "nature"
var _score_star: Control
var _retry_holder: Control


func _ready() -> void:
	if GameManager.is_extreme_mode():
		queue_free()  # Extreme has its own end screen.
		return
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_skin = UITheme.get_gameplay_skin()

	_create_screen()
	GameManager.game_over_triggered.connect(_on_game_over)


func _create_screen() -> void:
	# Dim overlay
	_overlay = ColorRect.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.05, 0.12, 0.06, 0.62)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	# Warm rays turning slowly behind the board.
	var rays := Control.new()
	rays.set_script(SunRaysScript)
	rays.set("color", Color(1.0, 0.86, 0.45, 0.36))
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.set_anchors_preset(Control.PRESET_CENTER)
	rays.offset_left = -620.0
	rays.offset_right = 620.0
	rays.offset_top = -700.0
	rays.offset_bottom = 540.0
	_overlay.add_child(rays)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 40.0
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)

	# The run ended: the storybook board praises the try, never a "GAME OVER".
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(720, 0)
	var card := KidUI.make_style(KidUI.COL_PARCHMENT, KidUI.COL_WOOD, 18, 46)
	card.border_width_bottom = 26
	card.shadow_color = Color(0, 0, 0, 0.4)
	card.shadow_size = 18
	card.shadow_offset = Vector2(0, 10)
	card.content_margin_top = 64
	card.content_margin_bottom = 28
	card.content_margin_left = 34
	card.content_margin_right = 34
	_panel.add_theme_stylebox_override("panel", card)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(vbox)

	var ribbon_holder := Control.new()
	ribbon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(ribbon_holder)
	var ribbon := KidUI.make_ribbon("দারুণ চেষ্টা!", 500.0, KidUI.COL_RIBBON, 46)
	ribbon.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ribbon.offset_left = -ribbon.size.x * 0.5
	ribbon.offset_right = ribbon.size.x * 0.5
	ribbon.offset_top = -150.0
	ribbon.offset_bottom = -150.0 + ribbon.size.y
	ribbon_holder.add_child(ribbon)
	# Room under the ribbon's tails, so they never cover a button.
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.custom_minimum_size = Vector2(0, 58)
	vbox.add_child(spacer)

	# The points: a big star beside a big number that counts up.
	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_theme_constant_override("separation", 16)
	vbox.add_child(score_row)
	_score_star = KidUI.make_star(96.0, true)
	_score_star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	score_row.add_child(_score_star)
	_score_value = KidUI.make_label(KidUI.bn(0), 84, KidUI.COL_INK)
	score_row.add_child(_score_value)

	_new_best_label = KidUI.make_label("★ নতুন রেকর্ড! ★", 36, KidUI.COL_GOLD.darkened(0.2))
	_new_best_label.visible = false
	vbox.add_child(_new_best_label)

	_high_score_label = KidUI.make_label("", 22, KidUI.COL_SOFT)
	vbox.add_child(_high_score_label)

	# Two small chips: coins and how far the hero ran.
	var tiles := HBoxContainer.new()
	tiles.alignment = BoxContainer.ALIGNMENT_CENTER
	tiles.add_theme_constant_override("separation", 18)
	vbox.add_child(tiles)
	_coins_label = _add_stat_tile(tiles, "মুদ্রা", Color("D99A1E"))
	_distance_label = _add_stat_tile(tiles, "পথ", Color("3F7FA8"))

	# One big glossy "again" that breathes; a round "home" beside it.
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 30)
	vbox.add_child(buttons)

	_retry_btn = KidUI.make_glossy_button("▶  আবার খেলি", 42, Vector2(400, 128))
	_retry_btn.add_theme_color_override("font_outline_color", KidUI.COL_BUTTON.darkened(0.5))
	_retry_btn.add_theme_constant_override("outline_size", 8)
	_retry_btn.pressed.connect(_on_retry_pressed)
	_retry_holder = Control.new()
	_retry_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retry_holder.custom_minimum_size = _retry_btn.custom_minimum_size
	_retry_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_retry_holder.add_child(_retry_btn)
	buttons.add_child(_retry_holder)

	var home_box := VBoxContainer.new()
	home_box.alignment = BoxContainer.ALIGNMENT_CENTER
	home_box.add_theme_constant_override("separation", 2)
	home_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_menu_btn = KidUI.make_round_button("home", 108.0, KidUI.COL_WOOD)
	_menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_menu_btn.pressed.connect(_on_menu_pressed)
	home_box.add_child(_menu_btn)
	home_box.add_child(KidUI.make_label("বাড়ি", 24, KidUI.COL_WOOD.darkened(0.35)))
	buttons.add_child(home_box)


func _add_stat_tile(row: HBoxContainer, title: String, color: Color) -> Label:
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(200, 0)
	var style := KidUI.make_style(Color.WHITE, color, 3, 24, 14)
	style.border_width_bottom = 6
	tile.add_theme_stylebox_override("panel", style)
	row.add_child(tile)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	tile.add_child(box)
	box.add_child(KidUI.make_label(title, 22, color.darkened(0.2)))
	var value := KidUI.make_label(KidUI.bn(0), 36, KidUI.COL_INK)
	box.add_child(value)
	return value


func _on_game_over() -> void:
	# Wait a moment for the death animation
	await get_tree().create_timer(1.2).timeout

	visible = true

	var final_score: int = GameManager.score
	var final_coins: int = GameManager.coins
	var final_dist: float = GameManager.distance
	var previous_best: int = GameManager.previous_high_score
	var high_score: int = SaveManager.get_high_score()
	var is_new_best: bool = final_score > previous_best and final_score > 0

	_high_score_label.text = "সবচেয়ে বেশি: %s" % KidUI.bn(high_score)
	_coins_label.text = KidUI.bn(final_coins)
	_distance_label.text = "%s মি." % KidUI.bn(int(final_dist))
	_new_best_label.visible = is_new_best

	# Entrance animation
	_overlay.color.a = 0.0
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.7, 0.7)
	_panel.modulate.a = 0.0

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(_overlay, "color:a", 0.62, 0.3)
	tween.parallel().tween_property(_panel, "scale", Vector2.ONE, 0.4)
	tween.parallel().tween_property(_panel, "modulate:a", 1.0, 0.3)

	# Score counting animation
	_score_value.text = KidUI.bn(0)
	await tween.finished
	_animate_score_count(final_score)

	if _retry_holder:
		_retry_holder.size = _retry_holder.custom_minimum_size
		var breath := KidUI.breathe(_retry_holder, 0.05, 1.6)
		breath.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	# Flash NEW BEST
	if is_new_best:
		_animate_new_best()
		if _score_star and _score_star.has_method("pop"):
			_score_star.call("pop", 0.0)
		KidUI.add_confetti(_overlay, 90)

	# A soft "well done" instead of a fail buzz: no penalty, only another try.
	AudioManager.play_ui_sound(AudioManager.ui_cheer)


func _animate_score_count(target: int) -> void:
	var duration: float = clampf(float(target) / 500.0, 0.5, 2.0)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_method(func(val: float):
		_score_value.text = KidUI.bn(int(val))
	, 0.0, float(target), duration)


func _animate_new_best() -> void:
	_new_best_label.pivot_offset = _new_best_label.size * 0.5
	_new_best_label.scale = Vector2(0.5, 0.5)
	_new_best_label.modulate.a = 0.0
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(_new_best_label, "scale", Vector2(1.2, 1.2), 0.5)
	tween.parallel().tween_property(_new_best_label, "modulate:a", 1.0, 0.2)
	tween.tween_property(_new_best_label, "scale", Vector2.ONE, 0.2)


func _on_retry_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_retry_btn.disabled = true
	_menu_btn.disabled = true
	visible = false
	# Reload the game scene
	SceneManager.change_scene("res://scenes/game.tscn")


func _on_menu_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_retry_btn.disabled = true
	_menu_btn.disabled = true
	visible = false
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")
