extends Control
## Popup - the base of every P3 popup: the village behind goes dark and still,
## nothing behind can be tapped, a cream panel bounces in, and the red ✕, a
## tap beside the panel or the phone's Back closes it. A child of this fills
## `panel` in _fill().

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const DIM := Color(0.02, 0.09, 0.07, 0.55)

## The panel's size on the 1600x900 board.
var box: Vector2 = Vector2(900, 560)
## On the ribbon over the panel; empty: no ribbon.
var title: String = ""
var panel: Control
var _root: Control
var _closing: bool = false


func _ready() -> void:
	_open_panel()


func _open_panel() -> void:
	# (Also over the pause menu.)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = KidUI.make_screen(self, DIM)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	panel = Control.new()
	panel.name = "Panel"
	panel.size = box
	panel.position = (KidUI.BASE_SIZE - box) * 0.5
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(panel)
	# The picture is 22 (sides), 14 (top) and 30 (bottom) larger: its shadow.
	panel.add_child(Kit.patch("panel", box + Vector2(44, 44), Vector2(-22, -14)))
	if not title.is_empty():
		panel.position.y += 26.0
		var text_wide := Kit.font().get_string_size(Lang.t(title), HORIZONTAL_ALIGNMENT_LEFT, -1, 56).x
		var wide := clampf(text_wide + 270.0, 520.0, box.x - 170.0)
		var ribbon := Kit.ribbon(title, wide, int(minf(56.0, 56.0 * (wide - 190.0) / text_wide)))
		ribbon.name = "Ribbon"
		ribbon.position = Vector2((box.x - wide) * 0.5, -62)
		panel.add_child(ribbon)
	_fill()
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(box.x - 66, -34)
	cross.pressed.connect(close)
	panel.add_child(cross)
	KidUI.open_screen(self, _root)


func _fill() -> void:
	pass


## Another popup or page on top of this one.
func over(page: Control) -> Control:
	add_child(page)
	return page


func close() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	KidUI.close_screen(self, func() -> void:
		closed.emit()
		queue_free())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
