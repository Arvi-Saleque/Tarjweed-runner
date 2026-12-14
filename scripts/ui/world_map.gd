extends Control
## WorldMap - "গ্রামের পথ": the six places of the letter journey on one
## storybook map (opened from the home screen's map button, and by itself
## when a child comes back home from a level).
##
## A wooden board with a parchment page; a dashed path winds through the
## six places. Every place is a round picture on a little island, with its
## number on a flag, its name, and five dots for its five levels (gold once
## a level has a star). The child's hero stands over the place they play
## now. A locked place is grey with a lock and wiggles when tapped; an open
## one opens its level card (StageSheet). The round red ✕ goes home.

signal closed
signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const StageSheetScript = preload("res://scripts/ui/stage_sheet.gd")
const PageScript = preload("res://scripts/ui/world_map_page.gd")

const STOP_ICONS: Array[String] = ["village", "ghat", "tea", "forest", "fair", "beach"]
## One colour per place: field green, river blue, tea green, forest, fair pink, sea.
const STOP_COLORS: Array[Color] = [
	Color("6FB24A"), Color("3E8ED0"), Color("2E9C6A"), Color("3F6B34"), Color("D9577A"), Color("2BA7C9"),
]
## Place centres on the 1600x900 screen, zig-zagging left to right.
const STOP_POINTS: Array[Vector2] = [
	Vector2(250, 598), Vector2(476, 372), Vector2(718, 590), Vector2(950, 364), Vector2(1186, 586), Vector2(1388, 352),
]
const STOP_SIZE := 150.0
const BOARD_RECT := Rect2(56, 62, 1488, 800)

var _root: Control
var _stops: Array[Button] = []
var _here: Control
var _here_tween: Tween
var _toast: PanelContainer
var _toast_tween: Tween


## The first level of `stage` without stars yet, else the last open one.
static func default_level_for(stage: int) -> int:
	var open := ListenManager.get_unlocked_level_in(stage)
	for lv in range(1, open + 1):
		if ListenManager.get_stage_level_stars(stage, lv) == 0:
			return lv
	return maxi(1, open)


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.04, 0.10, 0.05, 0.45))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	_refresh()
	KidUI.open_screen(self, _root)


func _build() -> void:
	var board := KidUI.make_board(BOARD_RECT.size)
	board.position = BOARD_RECT.position
	_root.add_child(board)

	var page := Control.new()
	page.set_script(PageScript)
	page.set("points", STOP_POINTS)
	page.position = Vector2.ZERO
	page.size = KidUI.BASE_SIZE
	page.set("clip", BOARD_RECT.grow(-30))
	_root.add_child(page)

	for i in ListenManager.get_stage_count():
		_build_stop(i + 1)

	# The child's hero, standing over the place they play now.
	_here = Control.new()
	_here.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_here.size = Vector2(96, 120)
	var hero := Control.new()
	hero.set_script(MapIconScript)
	hero.set("kind", "hero")
	hero.size = Vector2(96, 96)
	_here.add_child(hero)
	var pin := Polygon2D.new()
	pin.polygon = PackedVector2Array([Vector2(34, 88), Vector2(62, 88), Vector2(48, 116)])
	pin.color = KidUI.COL_WOOD
	_here.add_child(pin)
	_here.move_child(pin, 0)
	_root.add_child(_here)

	var ribbon := KidUI.make_ribbon("গ্রামের পথ", 640, KidUI.COL_RIBBON, 46)
	ribbon.position = Vector2(480, 18)
	_root.add_child(ribbon)

	var close := KidUI.make_close_button(84)
	close.position = Vector2(1478, 22)
	close.pressed.connect(_close)
	_root.add_child(close)

	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFF6D8"), KidUI.COL_GOLD, 4, 26, 20))
	_toast.add_child(KidUI.make_label("", 30, KidUI.COL_DARK_GREEN))
	_toast.position = Vector2(440, 770)
	_toast.custom_minimum_size = Vector2(720, 0)
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _build_stop(stage: int) -> void:
	var i := stage - 1
	var center: Vector2 = STOP_POINTS[i % STOP_POINTS.size()]
	var color: Color = STOP_COLORS[i % STOP_COLORS.size()]

	var button := Button.new()
	button.name = "Stop%d" % stage
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.position = center - Vector2(STOP_SIZE, STOP_SIZE) * 0.5
	button.size = Vector2(STOP_SIZE, STOP_SIZE)
	button.pivot_offset = button.size * 0.5
	var ring := KidUI.make_style(color, Color("FFFAE8"), 7, int(STOP_SIZE * 0.5), 0)
	ring.shadow_color = Color(0, 0, 0, 0.28)
	ring.shadow_size = 10
	ring.shadow_offset = Vector2(0, 6)
	ring.anti_aliasing = true
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, ring)
	button.set_meta("ring", ring)
	button.pressed.connect(_on_stop_pressed.bind(stage))
	_root.add_child(button)
	_stops.append(button)
	KidUI.add_shine(button, int(STOP_SIZE * 0.5))

	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", STOP_ICONS[i % STOP_ICONS.size()])
	icon.name = "Icon"
	icon.position = Vector2(14, 12)
	icon.size = Vector2(STOP_SIZE - 28, STOP_SIZE - 28)
	button.add_child(icon)

	var lock := Control.new()
	lock.set_script(MapIconScript)
	lock.set("kind", "lock")
	lock.set("draw_badge", false)
	lock.name = "Lock"
	lock.position = Vector2(STOP_SIZE * 0.5 - 36, STOP_SIZE * 0.5 - 40)
	lock.size = Vector2(72, 72)
	button.add_child(lock)

	# The place's number on a little flag at the top left.
	var flag := PanelContainer.new()
	flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flag.position = Vector2(-14, -12)
	flag.size = Vector2(56, 56)
	var flag_style := KidUI.make_style(KidUI.COL_DARK_GREEN, Color("FFFAE8"), 4, 28, 4)
	flag.add_theme_stylebox_override("panel", flag_style)
	flag.add_child(KidUI.make_label(KidUI.bn(stage), 30, Color.WHITE))
	button.add_child(flag)

	# Name and five level dots on a parchment plate under the place.
	var plate := PanelContainer.new()
	plate.name = "Plate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := KidUI.make_style(Color("FFF8E6"), KidUI.COL_WOOD.lightened(0.15), 3, 20, 12)
	plate_style.shadow_color = Color(0, 0, 0, 0.15)
	plate_style.shadow_size = 4
	plate_style.shadow_offset = Vector2(0, 3)
	plate.add_theme_stylebox_override("panel", plate_style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(box)
	box.add_child(KidUI.make_label(str(ListenManager.get_stage_info(stage).get("place", "")), 26, KidUI.COL_DARK_GREEN))
	var dots := HBoxContainer.new()
	dots.name = "Dots"
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 6)
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(dots)
	for lv in ListenManager.get_level_count():
		var dot := KidUI.make_star(24, false)
		dots.add_child(dot)
	plate.custom_minimum_size = Vector2(196, 0)
	plate.position = center + Vector2(-98, STOP_SIZE * 0.5 + 10)
	plate.set_meta("stage", stage)
	_root.add_child(plate)
	button.set_meta("plate", plate)


func _refresh() -> void:
	var current := clampi(ListenManager.get_reached_stage(), 1, _stops.size())
	if not ListenManager.is_stage_unlocked(current):
		current = ListenManager.get_unlocked_stage()
	for i in _stops.size():
		var stage := i + 1
		var button := _stops[i]
		var open := ListenManager.is_stage_unlocked(stage)
		var ring := button.get_meta("ring") as StyleBoxFlat
		ring.bg_color = STOP_COLORS[i % STOP_COLORS.size()] if open else KidUI.COL_LOCKED
		ring.border_color = Color("FFD54A") if stage == current else Color("FFFAE8")
		ring.set_border_width_all(11 if stage == current else 7)
		var icon := button.get_node("Icon") as Control
		icon.set("locked", not open)
		icon.queue_redraw()
		(button.get_node("Lock") as Control).visible = not open
		var plate := button.get_meta("plate") as Control
		plate.modulate = Color.WHITE if open else Color(1, 1, 1, 0.7)
		var dots := plate.get_node("VBoxContainer/Dots") if plate.has_node("VBoxContainer/Dots") else plate.find_child("Dots", true, false)
		if dots:
			for lv in dots.get_child_count():
				dots.get_child(lv).set("filled", ListenManager.get_stage_level_stars(stage, lv + 1) > 0)
	_place_hero(current)


func _place_hero(stage: int) -> void:
	var center: Vector2 = STOP_POINTS[clampi(stage, 1, STOP_POINTS.size()) - 1]
	var base := center + Vector2(-48, -STOP_SIZE * 0.5 - 118)
	_here.position = base
	if _here_tween and _here_tween.is_valid():
		_here_tween.kill()
	_here_tween = KidUI.bob(_here, 12.0, 1.2)


func _show_toast(text: String) -> void:
	(_toast.get_child(0) as Label).text = text
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _on_stop_pressed(stage: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var button := _stops[stage - 1]
	if not ListenManager.is_stage_unlocked(stage):
		var wiggle := button.create_tween()
		for angle in [0.12, -0.12, 0.08, -0.06, 0.0]:
			wiggle.tween_property(button, "rotation", angle, 0.07)
		_show_toast("আগের জায়গাটা শেষ করলে এটা খুলবে")
		return
	open_stage(stage)


## Opens the level card of an open place.
func open_stage(stage: int) -> void:
	if has_node("StageSheet"):
		return
	var sheet := Control.new()
	sheet.name = "StageSheet"
	sheet.set_script(StageSheetScript)
	sheet.set("stage", stage)
	sheet.set("stage_color", STOP_COLORS[(stage - 1) % STOP_COLORS.size()])
	sheet.set("icon_kind", STOP_ICONS[(stage - 1) % STOP_ICONS.size()])
	var lv := default_level_for(stage)
	if GameManager.current_listen_stage == stage \
			and ListenManager.is_level_unlocked(stage, GameManager.current_listen_level):
		lv = GameManager.current_listen_level
	sheet.set("level", lv)
	sheet.connect("closed", _refresh)
	sheet.connect("start_requested", func(s: int, l: int) -> void: start_requested.emit(s, l))
	add_child(sheet)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if has_node("StageSheet"):
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
