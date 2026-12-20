extends Node
## ButtonFeel - gives every button in the game the same friendly "touch":
## it squishes a little when pressed and springs back when let go, and grows
## slightly under a mouse pointer. Young children expect every tap to answer
## (sound + movement), so this runs for all buttons, old and new screens alike.
##
## Added once by the UITheme autoload. A button can opt out with
## `button.set_meta("no_feel", true)` (for example when its screen already
## animates it, or when it is a big invisible tap area).

const PRESS_SCALE := Vector2(0.93, 0.93)
const HOVER_SCALE := Vector2(1.04, 1.04)
## Buttons bigger than this are tap areas or whole cards: leave them still.
const MAX_SIZE := Vector2(720.0, 420.0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if not (node is BaseButton) or node.has_meta("_feel_on"):
		return
	var button := node as BaseButton
	button.set_meta("_feel_on", true)
	button.button_down.connect(_on_down.bind(button))
	button.button_up.connect(_on_up.bind(button))
	button.mouse_entered.connect(_on_enter.bind(button))
	button.mouse_exited.connect(_on_exit.bind(button))


func _wants_feel(button: BaseButton) -> bool:
	if not is_instance_valid(button) or button.has_meta("no_feel") or button.disabled:
		return false
	var s := button.size
	return s.x > 1.0 and s.y > 1.0 and s.x <= MAX_SIZE.x and s.y <= MAX_SIZE.y


func _on_down(button: BaseButton) -> void:
	if _wants_feel(button):
		_scale_to(button, PRESS_SCALE, 0.07, Tween.TRANS_QUAD)


func _on_up(button: BaseButton) -> void:
	if not _wants_feel(button):
		return
	var target := HOVER_SCALE if button.is_hovered() else Vector2.ONE
	_scale_to(button, target, 0.28, Tween.TRANS_BACK)


func _on_enter(button: BaseButton) -> void:
	if _wants_feel(button) and not button.button_pressed:
		_scale_to(button, HOVER_SCALE, 0.12, Tween.TRANS_CUBIC)


func _on_exit(button: BaseButton) -> void:
	if _wants_feel(button):
		_scale_to(button, Vector2.ONE, 0.14, Tween.TRANS_CUBIC)


func _scale_to(button: BaseButton, target: Vector2, time: float, trans: int) -> void:
	button.pivot_offset = button.size * 0.5
	var old: Variant = button.get_meta("_feel_tween") if button.has_meta("_feel_tween") else null
	if old is Tween and (old as Tween).is_valid():
		(old as Tween).kill()
	var tween := button.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(button, "scale", target, time).set_trans(trans).set_ease(Tween.EASE_OUT)
	button.set_meta("_feel_tween", tween)
