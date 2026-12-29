extends Control
## CoachOverlay - Doel's short "how to play" tour over a screen.
##
## Built from what works for pre-readers (Google's "Designing for kids",
## Apple's game onboarding, NN/g on children's gestures): one thing at a
## time, said aloud by Doel and shown with a light on the thing and a hand
## that does the move; the last step is done by the child (learn by doing);
## nothing to read is needed, and it can be left at any time (এড়িয়ে যাই).
##
## steps: Array of Dictionaries
##   "target"  Control, or Rect2 in board space (1600x900), or a Callable
##             that returns either; empty = no light (Doel talks only)
##   "line"    Doel's line id (voice_lines.gd)
##   "gesture" "tap" (default), "swipe", "drag" or "look" (light only)
##   "to"      for "drag": where the hand moves to (Control or Rect2)
##   "go"      true: the child taps the lit thing, which does `action`
##             and ends the tour (the tour waits for that tap)
##   "action"  Callable called after a "go" tap (when the tour is gone)
##   "letter"  letter id for a line with {letter}
##   "picture" "lanes": a small drawing of the run's three paths and its
##             letter cards (the light and the hand go on it)

signal finished(skipped: bool)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")

const DIM := Color(0.02, 0.05, 0.03, 0.62)
## A line with no recording yet stays this long (plus a bit per letter),
## so a grown-up can read it out.
const READ_SECONDS := 2.6
const AFTER_LINE := 0.7
const AUTO_NEXT := 4.0

var tour_id: String = ""
var steps: Array = []
## The screen's own Doel, hidden while this tour's Doel talks.
var host_doel: CanvasItem

var _root: Control
var _shade: Control
var _doel: Control
var _skip: Button
var _index: int = -1
var _t: float = 0.0
var _step_t: float = 0.0
var _line_length: float = 0.0
var _rect: Rect2 = Rect2()
var _to: Rect2 = Rect2()
var _ending: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 50
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	KidUI.fit_root(self, _root)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_shade = Shade.new()
	_shade.overlay = self
	_shade.size = KidUI.BASE_SIZE
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_shade)
	_doel = Control.new()
	_doel.name = "CoachDoel"
	_doel.set_script(DoelHelperScript)
	_doel.set("home", Vector2(120, 790))
	_doel.set("bubble_width", 460.0)
	_doel.set("avoid_source", _avoid_rects)
	_root.add_child(_doel)
	_skip = Kit.PressButton.new()
	_skip.name = "Skip"
	_skip.size = Vector2(230, 80)
	_skip.position = Vector2(1346, 804)
	var face: Control = _skip.get("face")
	_skip.add_child(face)
	face.add_child(Kit.patch("pill_cream", Vector2(246, 98), Vector2(-8, -6)))
	var word := Kit.label("এড়িয়ে যাই", 38)
	word.size = Vector2(230, 72)
	face.add_child(word)
	_skip.pressed.connect(func() -> void: _end(true))
	_root.add_child(_skip)
	if host_doel and is_instance_valid(host_doel):
		if host_doel.has_method("hush"):
			host_doel.call("hush")
		host_doel.visible = false
	_next.call_deferred()


func current_step() -> int:
	return _index


func current_line() -> String:
	if _index < 0 or _index >= steps.size():
		return ""
	return str((steps[_index] as Dictionary).get("line", ""))


## The lit rect of the step now (board space), for tests.
func lit_rect() -> Rect2:
	return _rect


func is_waiting_for_go() -> bool:
	return _index >= 0 and _index < steps.size() and bool((steps[_index] as Dictionary).get("go", false))


## Moves on (a tap anywhere does the same once Doel has started).
func advance() -> void:
	if _ending:
		return
	if is_waiting_for_go():
		_do_go()
		return
	_next()


func _next() -> void:
	if _ending:
		return
	_index += 1
	if _index >= steps.size():
		_end(false)
		return
	var step: Dictionary = steps[_index]
	_step_t = 0.0
	_rect = _rect_of("picture" if step.has("picture") else step.get("target", null))
	_to = _rect_of(step.get("to", null))
	var line := str(step.get("line", ""))
	var length := 0.0
	if VoiceLines.has_audio(line):
		length = (load(VoiceLines._path(line)) as AudioStream).get_length()
	if length <= 0.0:
		length = READ_SECONDS + 0.05 * VoiceLines.text(line, str(step.get("letter", ""))).length()
	_line_length = length
	if _rect.size != Vector2.ZERO:
		_doel.call("perch_at", _perch_spot(_rect), _rect.get_center())
	else:
		_doel.call("go_home")
	_doel.call("say", line, str(step.get("letter", "")), length)


func _do_go() -> void:
	var step: Dictionary = steps[_index]
	var action: Callable = step.get("action", Callable())
	_end(false)
	if action.is_valid():
		action.call_deferred()


func _end(skipped: bool) -> void:
	if _ending:
		return
	_ending = true
	VoiceLines.stop()
	if host_doel and is_instance_valid(host_doel):
		host_doel.visible = true
	if not tour_id.is_empty():
		Tutorial.mark(tour_id)
	finished.emit(skipped)
	queue_free()


func _process(delta: float) -> void:
	_t += delta
	_step_t += delta
	if _index < 0 or _index >= steps.size() or _ending:
		return
	var step: Dictionary = steps[_index]
	# A moving thing (a card that slides in) keeps its light on it.
	var live := _rect_of("picture" if step.has("picture") else step.get("target", null))
	if live.size != Vector2.ZERO:
		_rect = live
	var said := _step_t > _line_length + AFTER_LINE and not VoiceLines.is_playing()
	if bool(step.get("go", false)):
		# Waiting for the child's own tap: Doel says it again now and then.
		if said and _step_t > _line_length + 9.0:
			_step_t = 0.0
			_doel.call("say", str(step.get("line", "")), str(step.get("letter", "")), _line_length)
	elif said and _step_t > _line_length + AFTER_LINE + (0.4 if str(step.get("gesture", "tap")) == "look" else AUTO_NEXT):
		_next()
	_shade.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var pressed := false
	var at := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
		at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
		at = event.position
	if not pressed:
		return
	accept_event()
	if _index < 0 or _step_t < 0.8:
		return
	var board := _root.get_transform().affine_inverse() * at
	if is_waiting_for_go():
		if _rect.grow(30.0).has_point(board):
			_do_go()
		return
	_next()


const PICTURE_RECT := Rect2(470, 230, 660, 380)


func _rect_of(target: Variant) -> Rect2:
	if target is String and str(target) == "picture":
		return PICTURE_RECT
	if target is Callable:
		target = (target as Callable).call()
	if target is Rect2:
		return target
	if target is Control and is_instance_valid(target) and (target as Control).is_inside_tree() and (target as Control).is_visible_in_tree():
		var global := (target as Control).get_global_rect()
		return _root.get_global_transform().affine_inverse() * global
	return Rect2()


## Doel sits beside the lit thing, on the side with more room.
func _perch_spot(rect: Rect2) -> Vector2:
	var c := rect.get_center()
	if rect.size.x < 260.0 and rect.end.y < 260.0 and c.x > 300.0 and c.x < 1300.0:
		return Vector2(c.x + 40.0, rect.end.y + 120.0)
	var x := rect.end.x + 90.0 if c.x < 800.0 else rect.position.x - 90.0
	var y := clampf(c.y + 40.0, 180.0, 800.0)
	if rect.size.x > 1000.0:
		x = 160.0
		y = clampf(rect.end.y + 120.0, 180.0, 800.0)
	return Vector2(clampf(x, 90.0, 1510.0), y)


func _avoid_rects() -> Array[Rect2]:
	var out: Array[Rect2] = [_skip.get_rect()]
	if _rect.size != Vector2.ZERO:
		out.append(_rect.grow(24.0))
	if _to.size != Vector2.ZERO:
		out.append(_to.grow(24.0))
	return out


## The dark cloth with a light on one thing, and the hand.
class Shade extends Control:
	const HandArtRef = preload("res://scripts/ui/hand_art.gd")
	var overlay: Control

	func _draw() -> void:
		if overlay == null:
			return
		var hole: Rect2 = overlay.get("_rect")
		var t: float = overlay.get("_t")
		var far := 3000.0
		var dim := Color(0.02, 0.05, 0.03, 0.62)
		if hole.size == Vector2.ZERO:
			draw_rect(Rect2(-far, -far, far * 2.0 + 1600.0, far * 2.0 + 900.0), Color(dim, dim.a * 0.6))
			return
		var h := hole.grow(18.0)
		draw_rect(Rect2(-far, -far, far * 2.0 + 1600.0, h.position.y + far), dim)
		draw_rect(Rect2(-far, h.end.y, far * 2.0 + 1600.0, far), dim)
		draw_rect(Rect2(-far, h.position.y, h.position.x + far, h.size.y), dim)
		draw_rect(Rect2(h.end.x, h.position.y, far, h.size.y), dim)
		# Rounded corners of the light: fill each corner outside the curve.
		var rad := minf(minf(h.size.x, h.size.y) * 0.3, 60.0)
		var corners := [[h.position, Vector2(1, 1)], [Vector2(h.end.x, h.position.y), Vector2(-1, 1)],
			[h.end, Vector2(-1, -1)], [Vector2(h.position.x, h.end.y), Vector2(1, -1)]]
		for corner: Array in corners:
			var p: Vector2 = corner[0]
			var d: Vector2 = corner[1]
			var centre := p + d * rad
			var pts := PackedVector2Array([p])
			for k in 9:
				var a := float(k) / 8.0 * PI * 0.5
				pts.append(centre - Vector2(d.x * cos(a), d.y * sin(a)) * rad)
			draw_colored_polygon(pts, dim)
		var cur: Array = overlay.get("steps")
		var at: int = overlay.get("_index")
		if at >= 0 and at < cur.size() and str((cur[at] as Dictionary).get("picture", "")) == "lanes":
			_draw_lanes(hole, t)
		# A soft gold frame that breathes.
		var pulse := 0.5 + 0.5 * sin(t * 4.0)
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.border_color = Color(1.0, 0.86, 0.35, 0.75 + 0.25 * pulse)
		ring.set_border_width_all(6)
		ring.set_corner_radius_all(int(minf(minf(h.size.x, h.size.y) * 0.3, 60.0)))
		ring.anti_aliasing = true
		draw_style_box(ring, h.grow(4.0 * pulse))
		var steps: Array = overlay.get("steps")
		var index: int = overlay.get("_index")
		if index < 0 or index >= steps.size():
			return
		var step: Dictionary = steps[index]
		var gesture := str(step.get("gesture", "tap"))
		var c := hole.get_center()
		var hand_scale := clampf(minf(hole.size.x, hole.size.y) / 170.0, 0.7, 1.05)
		match gesture:
			"tap":
				var cycle := fmod(t, 1.3) / 1.3
				var press := clampf(1.0 - absf(cycle - 0.5) * 4.0, 0.0, 1.0)
				var lift := 40.0 * (1.0 - press)
				if cycle > 0.45:
					HandArtRef.draw_ripple(self, c, clampf((cycle - 0.45) / 0.55, 0.0, 1.0), hand_scale)
				HandArtRef.draw(self, c + Vector2(lift * 0.5, lift), hand_scale, 1.0, press)
			"swipe":
				var span := clampf(hole.size.x * 0.32, 80.0, 220.0)
				var k := sin(t * 2.6)
				var tip := c + Vector2(span * k, 10.0)
				for side in [-1.0, 1.0]:
					var a := c + Vector2(span * 1.25 * side, -70.0)
					draw_line(a - Vector2(28.0 * side, 0), a, Color(1, 1, 1, 0.85), 8.0)
					draw_line(a, a + Vector2(-18.0 * side, -16), Color(1, 1, 1, 0.85), 8.0)
					draw_line(a, a + Vector2(-18.0 * side, 16), Color(1, 1, 1, 0.85), 8.0)
				HandArtRef.draw(self, tip, hand_scale, 1.0, 0.6)
			"drag":
				var to: Rect2 = overlay.get("_to")
				var goal := to.get_center() if to.size != Vector2.ZERO else c + Vector2(240, 0)
				var cycle := fmod(t * 0.55, 1.0)
				var tip := c.lerp(goal, smoothstep(0.1, 0.85, cycle))
				draw_dashed_line(c, goal, Color(1, 1, 1, 0.7), 6.0, 18.0)
				HandArtRef.draw(self, tip, hand_scale, 1.0, 0.8)

	## The run in small: three paths into the distance, the runner, and the
	## three letter cards at the bottom (the hand swipes over them).
	func _draw_lanes(r: Rect2, t: float) -> void:
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("BFE6F7")
		bg.set_corner_radius_all(30)
		draw_style_box(bg, r)
		var ground := Rect2(r.position + Vector2(0, r.size.y * 0.32), Vector2(r.size.x, r.size.y * 0.68))
		draw_rect(ground, Color("7CC04E"))
		var top_l := Vector2(r.get_center().x - 60, ground.position.y)
		var top_r := Vector2(r.get_center().x + 60, ground.position.y)
		var bot_l := Vector2(r.position.x + 90, r.end.y - 20)
		var bot_r := Vector2(r.end.x - 90, r.end.y - 20)
		draw_colored_polygon(PackedVector2Array([top_l, top_r, bot_r, bot_l]), Color("D9B27C"))
		for k in [1, 2]:
			var a := top_l.lerp(top_r, k / 3.0)
			var b := bot_l.lerp(bot_r, k / 3.0)
			draw_dashed_line(a, b, Color(1, 1, 1, 0.8), 4.0, 14.0)
		# The runner moves between the paths with the hand.
		var lane := sin(t * 2.6)
		var runner := Vector2(r.get_center().x + lane * 150.0, r.end.y - 150.0)
		draw_circle(runner + Vector2(0, 26), 26.0, Color(0, 0, 0, 0.15))
		draw_circle(runner, 26.0, Color("3B8FD9"))
		draw_circle(runner + Vector2(0, -36), 18.0, Color("FFE3C4"))
		var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
		var glyphs := ["ا", "ب", "م"]
		for k in 3:
			var cx := r.get_center().x + (k - 1) * 190.0
			var card := Rect2(Vector2(cx - 62, r.end.y - 112), Vector2(124, 92))
			var cs := StyleBoxFlat.new()
			cs.bg_color = Color("FFFAE8")
			cs.border_color = Color("9B7445")
			cs.set_border_width_all(4)
			cs.set_corner_radius_all(18)
			draw_style_box(cs, card)
			var w := font.get_string_size(Lang.t(glyphs[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x
			draw_string(font, card.get_center() + Vector2(-w * 0.5, 22), glyphs[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color("1E3A2A"))


## The phone's Back (see SceneManager).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_end(true)
