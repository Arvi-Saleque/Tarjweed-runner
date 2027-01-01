extends Control
## StageScene - what the told parts of a stage share (Opening, StoryBook, Ending):
## 3D places behind a board of 1600x900, a camera that glides, Doel's words, the
## words of a teller on a cream panel, a veil between two places, ← and ».
##
## A scene is written as one long function of waits (_play); every wait ends by
## itself when the scene is left.

signal finished
signal closed
signal home_requested

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const NOT_YET := 0.7           # seconds in which » does nothing

var _root: Control
var _doel: Control
var _touch: Control            # takes taps while something of the scene waits for one; draws rings and the hand
var _veil: ColorRect
var _teller: Control           # the cream panel with a teller's words
var _from: Array = []
var _to: Array = []
var _k: float = 1.0
var _long: float = 1.0
var _eye_on: Control           # the stage whose camera moves
var _t: float = 0.0
var _over: bool = false
var _can_touch: bool = false
var _line: Array = []          # [who speaks ("doel" or a teller), id of the line, its seconds] while one stands there
var _stay: float = 0.0         # the scene waits till then for a line that is said again
signal _touched(at: Vector2)


class Touch extends Control:
	var scene: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		scene.call("_draw_touch", self, t)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_touch = Touch.new()
	_touch.set("scene", self)
	_touch.size = KidUI.BASE_SIZE
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and _can_touch:
			_try_touch((event as InputEventMouseButton).position))
	_root.add_child(_touch)
	_more()
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_root.add_child(_doel)
	if preload("res://scripts/learning/isles/isle_plan.gd").polished():
		_doel.call("show_name")
	_buttons()
	_veil = ColorRect.new()
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(1, 1, 1, 0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	resized.connect(_fit)
	_fit()
	_play()


## For scenes ----------------------------------------------------------------

## The places (made before anything else, so that nothing has to load on the way).
func _build() -> void:
	pass


## Things of the board under Doel.
func _more() -> void:
	pass


func _play() -> void:
	pass


func _draw_touch(_ci: Control, _time: float) -> void:
	pass


func _try_touch(at: Vector2) -> void:
	_touched.emit(at)


## ---------------------------------------------------------------------------

func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	(_root.get_node("Back") as Control).position = Vector2(22, 18) - spare
	(_root.get_node("Skip") as Control).position = Vector2(1478.0 + spare.x, 18.0 - spare.y)
	if _root.has_node("SayAgain"):
		(_root.get_node("SayAgain") as Control).position = Vector2(1486.0 + spare.x, 134.0 - spare.y)


func _stage() -> Control:
	var stage: Control = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.set("_board", KidUI.BASE_SIZE)   # (a squarer screen sees as much from side to side)
	add_child(stage)
	return stage


func _buttons() -> void:
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.pressed.connect(func() -> void: _end(closed))
	_root.add_child(back)
	var skip: Button = Kit.RoundButton.new().setup("green", 100.0, "s_arrow", 0.62)
	skip.name = "Skip"
	skip.pressed.connect(func() -> void:
		if _t > NOT_YET:                     # (the finger that opened this place may still be tapping)
			_end(finished))
	_root.add_child(skip)
	if not _is_farewell():
		var again: Button = Kit.RoundButton.new().setup("cream", 84.0, "s_again", 0.62)
		again.name = "SayAgain"
		again.visible = false
		again.pressed.connect(say_again)
		_root.add_child(again)


## The last level of a stage is approved as it is, second by second: no button of ours stands in it.
func _is_farewell() -> bool:
	var Curriculum: GDScript = load("res://scripts/learning/curriculum.gd")      # (not preloaded: scripts that preload each other in a ring cost six megabytes for ever)
	var level: Dictionary = load("res://scripts/learning/mission_session.gd").active
	var all: Array = Curriculum.missions_of(Curriculum.world_of(level)) if not level.is_empty() else []
	return not all.is_empty() and all[-1]["id"] == level.get("id")


## The line that stands there once more, from its beginning; the scene waits for it. Without a recording the words simply stay as long again, so that somebody can read them to the child.
## Nobody has to: untouched, a scene goes on just as it always did.
func say_again() -> void:
	if _line.is_empty() or _over:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _line[0] == "doel":
		_doel.call("say", _line[1], "", _line[2])
	else:
		VoiceLines.play(_line[1])
	_stay = _t + float(_line[2])


func _end(what: Signal) -> void:
	if _over:
		return
	if what == finished and ListenManager.speech.since_finger() > 0.4:      # (it ends by itself: the last word is heard; a finger on » or "চলো" does not wait)
		await ListenManager.speech.quiet(6.0)
		if _over or not is_inside_tree():
			return
	_over = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
	ListenManager.hush_letter()
	what.emit()
	queue_free()


func _wait(seconds: float) -> void:
	if not _over and is_inside_tree():
		await get_tree().create_timer(seconds).timeout


## Doel says a line; goes on when it has been heard (or read).
func _say(id: String, seconds: float, begin: Callable = Callable()) -> void:
	if _over or not is_inside_tree():
		return
	_doel.call("say", id, "", seconds)
	if begin.is_valid():
		begin.call()
	await _heard(seconds, ["doel", id, seconds])


func _heard(seconds: float, line: Array = []) -> void:
	_line = line
	var again := _root.get_node_or_null("SayAgain") as Control
	if again:
		again.visible = not line.is_empty()
		if not line.is_empty() and not VoiceLines.has_audio(line[1]):      # (nobody has recorded it yet: the words stand at least as long as a child needs to read them, two seconds more at most)
			seconds = maxf(seconds, Lang.reading_time(VoiceLines.text(line[1])))
	await _wait(seconds)
	while not _over and is_inside_tree() and (ListenManager.speech.is_busy() or _t < _stay):
		await get_tree().process_frame
	_line = []
	if is_instance_valid(again):
		again.visible = false


## Whoever still speaks ends first (a line of Doel's, a letter).
func _till_quiet() -> void:
	if ListenManager.speech.is_busy():
		await ListenManager.speech.quiet(6.0)


## A teller's words on the cream panel (who: "ইমাম"); the recording plays when there is one. So
## long as there is none, the time is enough to read it to the child.
func _tell(who: String, id: String, seconds: float) -> void:
	if _over or not is_inside_tree():
		return
	await _till_quiet()
	if _over or not is_inside_tree():
		return
	_hush_teller()
	_doel.call("hush")
	_teller = Control.new()
	_teller.size = Vector2(1240, 200)
	_teller.position = Vector2(180, 684)
	_teller.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_teller.add_child(Kit.patch("panel", _teller.size + Vector2(30, 34), Vector2(-15, -12)))
	var words := Kit.label(VoiceLines.text(id), 38)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_constant_override("line_spacing", -16)
	words.position = Vector2(54, 18)
	words.custom_minimum_size = Vector2(1132, 166)
	words.size = Vector2(1132, 166)
	_teller.add_child(words)
	if who != "":
		var tag := PanelContainer.new()
		var style := KidUI.make_style(Kit.GREEN, Kit.GOLD, 4, 26, 4)
		style.content_margin_left = 30
		style.content_margin_right = 30
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(Kit.label(who, 32, Color.WHITE))
		tag.position = Vector2(46, -40)
		_teller.add_child(tag)
	_root.add_child(_teller)
	_root.move_child(_teller, _doel.get_index())
	_teller.modulate.a = 0.0
	create_tween().tween_property(_teller, "modulate:a", 1.0, 0.25)
	VoiceLines.play(id)
	await _heard(seconds, ["teller", id, seconds])


## Words low on the picture, on a slim pill, so that the faces stay free: for scenes that move. Goes on when it was heard (or read).
func _caption(who: String, id: String, seconds: float) -> void:
	if _over or not is_inside_tree():
		return
	await _till_quiet()
	if _over or not is_inside_tree():
		return
	_hush_teller()
	_doel.call("hush")
	var words := VoiceLines.text(id)
	var wide := minf(1360.0, Kit.font().get_string_size(Lang.t(words), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 130.0)
	_teller = Control.new()
	_teller.size = Vector2(wide, 104)
	_teller.position = Vector2(800.0 - wide * 0.5, 772)
	_teller.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_teller.add_child(Kit.patch("pill_cream", _teller.size, Vector2.ZERO))
	var line := Kit.label(words, 40)
	line.position = Vector2(0, 16)
	line.size = Vector2(wide, 68)
	_teller.add_child(line)
	if who != "":
		var tag := PanelContainer.new()
		var style := KidUI.make_style(Kit.GREEN, Kit.GOLD, 3, 20, 2)
		style.content_margin_left = 22
		style.content_margin_right = 22
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(Kit.label(who, 27, Color.WHITE))
		tag.position = Vector2(52, -30)
		_teller.add_child(tag)
	_root.add_child(_teller)
	_root.move_child(_teller, _doel.get_index())
	_teller.modulate.a = 0.0
	create_tween().tween_property(_teller, "modulate:a", 1.0, 0.25)
	VoiceLines.play(id)
	await _heard(seconds, ["teller", id, seconds])


func _hush_teller() -> void:
	if _teller and is_instance_valid(_teller):
		var old := _teller
		var gone := create_tween()
		gone.tween_property(old, "modulate:a", 0.0, 0.2)
		gone.tween_callback(old.queue_free)
	_teller = null


func _look(stage: Control, from: Array, to: Array, seconds: float) -> void:
	_eye_on = stage
	_from = from
	_to = to
	_long = seconds
	_k = 0.0
	if seconds <= 0.02:
		_glide(1.0)


func _glide(f: float) -> void:
	_eye_on.call("look", (_from[0] as Vector3).lerp(_to[0], f), (_from[1] as Vector3).lerp(_to[1], f), lerpf(_from[2], _to[2], f))


## One place goes away behind a veil, the next one stands there.
func _change(from: Control, to: Control, color: Color, between: Callable = Callable()) -> void:
	_veil.color = Color(color, _veil.color.a)
	var veil := create_tween()
	veil.tween_property(_veil, "color:a", 1.0, 0.45)
	await veil.finished
	if _over:
		return
	from.visible = false
	from.call("freeze", true)
	to.visible = true
	to.call("freeze", false)
	if between.is_valid():
		between.call()
	create_tween().tween_property(_veil, "color:a", 0.0, 0.7)


func _on_board(stage: Control, at: Vector3) -> Vector2:
	return ((stage.call("project", at) as Vector2) - _root.position) / _root.scale.x


func _wait_for_touch() -> void:
	_can_touch = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	await _touched
	_can_touch = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Rings and a hand over something that waits for the finger.
func _draw_call(ci: Control, at: Vector2, t: float, r: float = 40.0) -> void:
	for k in 2:
		var f := fmod(t * 0.7 + 0.5 * k, 1.0)
		ci.draw_arc(at, r + 74.0 * f, 0.0, TAU, 48, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 8.0, true)
	HandArt.draw(ci, at + Vector2(10, 26 + 14.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)


func _process(delta: float) -> void:
	_t += delta
	if _k < 1.0:
		_k = minf(1.0, _k + delta / _long)
		_glide(smoothstep(0.0, 1.0, _k))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_end(closed)
