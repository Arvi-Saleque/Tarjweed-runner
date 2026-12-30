extends Node
## SceneManager - from one scene to the next: a green curtain with Doel on it, while the
## next scene is made. Nothing can be tapped or typed meanwhile.
## Call SceneManager.change_scene("res://scenes/some_scene.tscn") from anywhere.

signal transition_started
signal transition_midpoint   # Emitted at the darkest point (old scene gone, new loading)
signal transition_finished
signal _change_now
signal change_failed(scene_path: String)   # the old scene is still there: it must offer to try again

const FADE_DURATION: float = 0.25
const CURTAIN := Color("0B5B43")

var _overlay: Control
var _tween: Tween
var _is_transitioning: bool = false
var _going_to: String = ""
var _then_to: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_create_overlay()
	# The phone's Back must never close the game by itself (Godot's default).
	get_tree().quit_on_go_back = false


## The phone's Back is the Escape key: it closes the page on top, pauses a
## run, and on the home screen asks "খেলা থেকে বের হবে?".
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not _is_transitioning:
		for down: bool in [true, false]:
			var key := InputEventKey.new()
			key.keycode = KEY_ESCAPE
			key.physical_keycode = KEY_ESCAPE
			key.pressed = down
			Input.parse_input_event(key)


func _input(event: InputEvent) -> void:
	if _is_transitioning and not event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()


# --- Public API ---

func change_scene(scene_path: String) -> void:
	if _is_transitioning:
		# Two taps on one button ask for the same scene: once is enough. Another scene, asked for while the curtain still goes up (Home that leads straight on into a run), comes right after: it was forgotten
		# without a word before, and the child stood before an empty screen for ever (level 3.05, 2026-12-30).
		if scene_path != _going_to:
			_then_to = scene_path
		return
	_is_transitioning = true
	_going_to = scene_path
	transition_started.emit()

	# The curtain comes down
	_overlay.visible = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP  # Block input during transition

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)  # Run even when tree is paused
	_tween.tween_property(_overlay, "modulate:a", 1.0, FADE_DURATION).set_ease(Tween.EASE_IN)
	await _tween.finished

	transition_midpoint.emit()

	# Actually switch scene
	await _before_the_change()
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneManager: Failed to change scene to %s: %s" % [scene_path, error_string(err)])
		_is_transitioning = false
		_overlay.visible = false
		change_failed.emit(scene_path)
		_go_on()
		return

	# Wait one frame for the new scene to initialize
	await get_tree().process_frame

	# and goes up again
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(_overlay, "modulate:a", 0.0, FADE_DURATION).set_ease(Tween.EASE_OUT)
	await _tween.finished

	_overlay.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
	transition_finished.emit()
	_go_on()


## What was asked for in the meantime.
func _go_on() -> void:
	_going_to = ""
	if _then_to.is_empty():
		return
	var next := _then_to
	_then_to = ""
	change_scene(next)


## The old scene leaves the tree when the change is asked for, and is freed later in a frame. Asked for by a tween (they come last in a frame) a whole frame lies between the two: whatever in the old scene waits
## for `process_frame` woke up without a tree ("process_frame on null"). Asked for from here, just after that signal, the scene is gone before the next one.
func _before_the_change() -> void:
	await get_tree().process_frame
	_change_now.emit.call_deferred()
	await _change_now


func change_scene_to_packed(scene: PackedScene) -> void:
	if _is_transitioning or not scene:
		return
	_is_transitioning = true
	transition_started.emit()

	_overlay.visible = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(_overlay, "modulate:a", 1.0, FADE_DURATION).set_ease(Tween.EASE_IN)
	await _tween.finished

	transition_midpoint.emit()

	await _before_the_change()
	get_tree().change_scene_to_packed(scene)
	await get_tree().process_frame

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(_overlay, "modulate:a", 0.0, FADE_DURATION).set_ease(Tween.EASE_OUT)
	await _tween.finished

	_overlay.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
	transition_finished.emit()
	_go_on()


func is_transitioning() -> bool:
	return _is_transitioning


# --- Private ---

func _create_overlay() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100  # Always on top
	canvas.name = "TransitionLayer"
	add_child(canvas)

	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.modulate.a = 0.0
	var cloth := ColorRect.new()
	cloth.color = CURTAIN
	cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cloth.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(cloth)
	var doel := TextureRect.new()
	doel.texture = load("res://assets/premium/characters/sprites/doel_happy.png")
	doel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	doel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doel.set_anchors_preset(Control.PRESET_FULL_RECT)
	doel.anchor_top = 0.34
	doel.anchor_bottom = 0.66
	_overlay.add_child(doel)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.visible = false
	canvas.add_child(_overlay)
