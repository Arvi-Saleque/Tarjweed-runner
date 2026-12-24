extends Control
## GestureLayer - the "doing" part of a learning activity, laid over the
## board. Choosing a letter is the learning step; after that (or as the way
## to choose) the child does something with their hands: drags a fish to
## the basket, rubs the soil to dig, traces a rainbow band, swipes a cloud.
##
## Every task has a plain tap alternative for small hands: a tap on the
## glowing target (or the handle) finishes it with a little animation.
## A drag that ends in the wrong place is a hand slip, not a learning
## mistake: the thing glides back, nothing is counted against the letter
## (the game is told through `slip`).
##
## Kinds:
##   drag   move a handle onto a target (magnet within MAGNET px)
##   aim    move a handle and let go over one of several targets (choosing)
##   rub    rub (or tap) an area until it is cleared
##   trace  follow a path with the finger from its start to its end
##   steer  hold and move a handle along one axis, let go to commit

signal slip(kind: String)

const HandArt = preload("res://scripts/ui/hand_art.gd")

const MAGNET := 120.0
const TAP_MOVE := 16.0
const HINT_AFTER := 3.2

var kind: String = ""
## Seconds of stillness before the hand shows the move (short the first
## time a child meets a game; back to normal after the first move).
var hint_after: float = HINT_AFTER
var active: bool = false
var handle_pos: Vector2 = Vector2.ZERO
var handle_icon: String = "dot"
var handle_color: Color = Color("F2C94C")
var target: Rect2 = Rect2()
var targets: Array[Rect2] = []
var area: Rect2 = Rect2()
var path: PackedVector2Array = PackedVector2Array()
var path_color: Color = Color("E2373E")
var progress: float = 0.0
var need: float = 1.0
var axis: Vector2 = Vector2(0, 1)
var axis_min: float = 0.0
var axis_max: float = 0.0

var _handle_source: Callable
var _target_source: Callable
var _targets_source: Callable
var _on_move: Callable
var _on_done: Callable
var _on_progress: Callable
var _on_release: Callable
var _on_tap: Callable
var _home: Vector2 = Vector2.ZERO
var _pressed: bool = false
var _press_at: Vector2 = Vector2.ZERO
var _moved: bool = false
var _grab: Vector2 = Vector2.ZERO
var _holding: bool = false
var _idle: float = 0.0
var _t: float = 0.0
var _done_anim: bool = false
var _last_rub: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Drag `handle` (a Vector2 or a Callable returning one) onto `goal` (a Rect2
## or a Callable returning one). on_move(pos) follows the finger; on_done()
## runs when it lands (by drag or by the tap alternative).
func start_drag(handle: Variant, goal: Variant, on_done: Callable, on_move: Callable = Callable(), icon: String = "dot", color: Color = Color("F2C94C")) -> void:
	_begin("drag")
	_set_handle(handle)
	_set_target(goal)
	_on_done = on_done
	_on_move = on_move
	handle_icon = icon
	handle_color = color


## Move the handle and let go over one of `goals` (Rect2 array or a Callable
## returning one). on_release(index) is told which one (-1: none, a slip).
## A plain tap on a goal picks it too.
func start_aim(handle: Variant, goals: Variant, on_release: Callable, on_move: Callable = Callable(), icon: String = "dot", color: Color = Color("F2C94C")) -> void:
	_begin("aim")
	_set_handle(handle)
	if goals is Callable:
		_targets_source = goals
	else:
		targets.assign(goals)
	_on_release = on_release
	_on_move = on_move
	handle_icon = icon
	handle_color = color


## Rub `rect` with the finger (about `amount` px of rubbing) or tap it
## (four taps). on_progress(f) gets 0..1; on_done() at 1.
func start_rub(rect: Rect2, on_done: Callable, on_progress: Callable = Callable(), amount: float = 900.0) -> void:
	_begin("rub")
	area = rect
	need = amount
	_on_done = on_done
	_on_progress = on_progress


## Trace `points` from the first to the last. Leaving the path only pauses
## it. A tap on the start draws it by itself.
func start_trace(points: PackedVector2Array, color: Color, on_done: Callable, on_progress: Callable = Callable()) -> void:
	_begin("trace")
	path = points
	path_color = color
	_on_done = on_done
	_on_progress = on_progress


## Hold the handle and move it along `along` (a unit axis) between lo and
## hi; let go to commit: on_release(value). on_move(value) follows.
func start_steer(handle: Variant, along: Vector2, lo: float, hi: float, on_release: Callable, on_move: Callable = Callable(), icon: String = "dot", on_tap: Callable = Callable()) -> void:
	_begin("steer")
	_on_tap = on_tap
	_set_handle(handle)
	axis = along.normalized()
	axis_min = lo
	axis_max = hi
	_on_release = on_release
	_on_move = on_move
	handle_icon = icon


## The tap alternative, for tests and the youngest setting: finishes a drag,
## rub or trace task as a tap on its target would.
func tap_finish() -> void:
	if not active or _done_anim:
		return
	match kind:
		"drag":
			_finish_drag()
		"rub":
			_add_progress(1.0)
		"trace":
			_auto_trace()


func stop() -> void:
	active = false
	kind = ""
	_pressed = false
	_holding = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _begin(task: String) -> void:
	kind = task
	active = true
	progress = 0.0
	_pressed = false
	_holding = false
	_moved = false
	_idle = 0.0
	_done_anim = false
	_handle_source = Callable()
	_target_source = Callable()
	_targets_source = Callable()
	_on_move = Callable()
	_on_done = Callable()
	_on_progress = Callable()
	_on_release = Callable()
	_on_tap = Callable()
	targets.clear()
	mouse_filter = Control.MOUSE_FILTER_STOP


func _set_handle(handle: Variant) -> void:
	if handle is Callable:
		_handle_source = handle
		handle_pos = _handle_source.call()
	else:
		handle_pos = handle
	_home = handle_pos


func _set_target(goal: Variant) -> void:
	if goal is Callable:
		_target_source = goal
		target = _target_source.call()
	else:
		target = goal


func _current_targets() -> Array[Rect2]:
	if _targets_source.is_valid():
		var live: Array[Rect2] = []
		live.assign(_targets_source.call())
		return live
	return targets


func _process(delta: float) -> void:
	_t += delta
	if active:
		_idle += delta
		if not _holding and not _done_anim and _handle_source.is_valid():
			handle_pos = _handle_source.call()
			_home = handle_pos
		if _target_source.is_valid():
			target = _target_source.call()
	queue_redraw()


# =============================================================================
# Input
# =============================================================================

func _gui_input(event: InputEvent) -> void:
	if not active or _done_anim:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_press(button.position)
		else:
			_release(button.position)
		accept_event()
	elif event is InputEventMouseMotion and _pressed:
		_motion((event as InputEventMouseMotion).position, (event as InputEventMouseMotion).relative)
		accept_event()


func _press(p: Vector2) -> void:
	_pressed = true
	_press_at = p
	_last_rub = p
	_moved = false
	_idle = 0.0
	match kind:
		"drag", "aim", "steer":
			if p.distance_to(handle_pos) < 110.0:
				_holding = true
				_grab = p - handle_pos


func _motion(p: Vector2, relative: Vector2) -> void:
	_idle = 0.0
	if p.distance_to(_press_at) > TAP_MOVE:
		_moved = true
	match kind:
		"drag", "aim":
			if _holding:
				handle_pos = p - _grab
				if _on_move.is_valid():
					_on_move.call(handle_pos)
		"steer":
			if _holding:
				var v := clampf((p - _grab).dot(axis), axis_min, axis_max)
				handle_pos = _home - axis * _home.dot(axis) + axis * v
				if _on_move.is_valid():
					_on_move.call(v)
		"rub":
			if area.grow(30.0).has_point(p):
				_add_progress(p.distance_to(_last_rub) / need)
			_last_rub = p
		"trace":
			_trace_to(p)


func _release(p: Vector2) -> void:
	if not _pressed:
		return
	_pressed = false
	var was_tap := not _moved
	match kind:
		"drag":
			if _holding and _moved:
				_holding = false
				if target.grow(MAGNET).has_point(handle_pos):
					_finish_drag()
				else:
					_glide_home()
					slip.emit("drag")
			elif was_tap and (p.distance_to(handle_pos) < 110.0 or target.grow(40.0).has_point(p)):
				_holding = false
				_finish_drag()
			_holding = false
		"aim":
			var goals := _current_targets()
			if _holding and _moved:
				_holding = false
				var hit := _hit(goals, handle_pos, MAGNET * 0.6)
				_glide_home()
				_on_release.call(hit)
				if hit < 0:
					slip.emit("aim")
			elif was_tap:
				_holding = false
				var hit := _hit(goals, p, 10.0)
				if hit >= 0:
					_on_release.call(hit)
			_holding = false
		"steer":
			if _holding and _moved:
				_holding = false
				_on_release.call(handle_pos.dot(axis))
			elif was_tap and _on_tap.is_valid():
				_on_tap.call(p)
			_holding = false
		"rub":
			if was_tap and area.grow(30.0).has_point(p):
				_add_progress(0.26)
		"trace":
			if was_tap and path.size() > 0 and p.distance_to(path[0]) < 90.0 and progress < 0.05:
				_auto_trace()


func _hit(goals: Array[Rect2], p: Vector2, grow: float) -> int:
	var best := -1
	var best_d := INF
	for i in goals.size():
		if goals[i].grow(grow).has_point(p):
			var d := goals[i].get_center().distance_to(p)
			if d < best_d:
				best_d = d
				best = i
	return best


func _finish_drag() -> void:
	_done_anim = true
	var from := handle_pos
	var to := target.get_center()
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		handle_pos = from.lerp(to, f)
		if _on_move.is_valid():
			_on_move.call(handle_pos), 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_complete)


func _glide_home() -> void:
	var from := handle_pos
	var to := _home
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		handle_pos = from.lerp(to, f)
		if _on_move.is_valid() and kind == "drag":
			_on_move.call(handle_pos), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _add_progress(amount: float) -> void:
	progress = minf(1.0, progress + amount)
	if _on_progress.is_valid():
		_on_progress.call(progress)
	if progress >= 1.0:
		_done_anim = true
		_complete()


func _trace_to(p: Vector2) -> void:
	if path.size() < 2:
		return
	# The finger moves the drawn part on when it is near the next bit of path.
	var total := path.size() - 1
	var at := int(floor(progress * float(total)))
	for k in range(at, mini(total + 1, at + 6)):
		if path[k].distance_to(p) < 80.0:
			var f := float(k) / float(total)
			if f > progress:
				progress = f
				if _on_progress.is_valid():
					_on_progress.call(progress)
	if progress >= 0.999:
		_done_anim = true
		_complete()


func _auto_trace() -> void:
	_done_anim = true
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		progress = f
		if _on_progress.is_valid():
			_on_progress.call(f), progress, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_complete)


func _complete() -> void:
	hint_after = HINT_AFTER
	var done := _on_done
	stop()
	if done.is_valid():
		done.call()


# =============================================================================
# Drawing: the handle, a dashed guide, the target ring, a ghost hand
# =============================================================================

func _draw() -> void:
	if not active:
		return
	var pulse := 0.5 + 0.5 * sin(_t * 4.0)
	match kind:
		"drag":
			_dashed(handle_pos, target.get_center(), Color(1, 1, 1, 0.7))
			_ring(target.get_center(), maxf(target.size.x, target.size.y) * 0.5 + 10.0 * pulse)
			draw_icon(self, handle_icon, handle_pos, 1.0, handle_color, _t)
			if _idle > hint_after and not _holding:
				_ghost_hand(handle_pos.lerp(target.get_center(), fmod(_idle * 0.6, 1.0)))
		"aim":
			draw_icon(self, handle_icon, handle_pos, 1.0, handle_color, _t)
			if _holding:
				var goals := _current_targets()
				var hit := _hit(goals, handle_pos, MAGNET * 0.6)
				if hit >= 0:
					_ring(goals[hit].get_center(), goals[hit].size.x * 0.5 + 8.0)
			elif _idle > hint_after:
				var goals := _current_targets()
				if not goals.is_empty():
					var g := goals[int(_t * 0.4) % goals.size()].get_center()
					_ghost_hand(handle_pos.lerp(g, fmod(_idle * 0.6, 1.0)))
		"steer":
			var lo := _home - axis * _home.dot(axis) + axis * axis_min
			var hi := _home - axis * _home.dot(axis) + axis * axis_max
			_dashed(lo, hi, Color(1, 1, 1, 0.55))
			draw_icon(self, handle_icon, handle_pos, 1.0, handle_color, _t)
			if _idle > hint_after and not _holding:
				_ghost_hand(handle_pos + axis * 60.0 * sin(_idle * 2.0))
		"rub":
			if progress > 0.0:   # a small cream and green bar, once the finger has begun
				var bar := Rect2(area.get_center().x - 170.0, area.end.y - 14.0, 340.0, 24.0)
				_pill(bar, Color("FFF7E3"), Color("D9A441"))
				_pill(Rect2(bar.position + Vector2(4, 4), Vector2(maxf(16.0, (bar.size.x - 8.0) * progress), 16.0)), Color("2E9E4F"), Color("2E9E4F"))
			if _idle > minf(1.6, hint_after):
				_ghost_hand(area.get_center() + Vector2(60.0 * sin(_idle * 6.0), 18.0 * cos(_idle * 3.0)))
		"trace":
			if path.size() >= 2:
				var shadow := path_color
				shadow.a = 0.28
				draw_polyline(path, shadow, 34.0, true)
				var upto := int(round(progress * float(path.size() - 1)))
				if upto >= 1:
					draw_polyline(path.slice(0, upto + 1), path_color, 30.0, true)
				var head := path[mini(upto, path.size() - 1)]
				draw_circle(head, 24.0 + 6.0 * pulse, Color(1, 1, 1, 0.85))
				draw_circle(head, 16.0, path_color)
				draw_circle(path[path.size() - 1], 20.0, Color(1, 0.95, 0.5, 0.6 + 0.3 * pulse))
				if _idle > minf(1.6, hint_after) and not _pressed:
					var k := int(fmod(_idle * 8.0, float(path.size())))
					_ghost_hand(path[maxi(upto, k) % path.size()])


func _pill(rect: Rect2, fill: Color, edge: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(3)
	box.set_corner_radius_all(int(rect.size.y * 0.5))
	draw_style_box(box, rect)


func _ring(c: Vector2, r: float) -> void:
	draw_arc(c, r, 0.0, TAU, 40, Color(1, 0.95, 0.5, 0.9), 6.0)


func _dashed(a: Vector2, b: Vector2, color: Color) -> void:
	var length := a.distance_to(b)
	if length < 1.0:
		return
	var steps := int(length / 26.0)
	for k in steps:
		if k % 2 == 0:
			draw_line(a.lerp(b, float(k) / steps), a.lerp(b, float(k + 1) / steps), color, 6.0)


## A hand that shows what to do (after a few quiet seconds): the same
## hand as in Doel's tours, a little see-through.
func _ghost_hand(at: Vector2) -> void:
	HandArt.draw(self, at, 0.72, 0.85, 0.3)


## Small handle pictures drawn in code (no image files).
static func draw_icon(ci: CanvasItem, icon: String, c: Vector2, s: float, color: Color, t: float) -> void:
	match icon:
		"bobber":
			ci.draw_circle(c + Vector2(0, 6) * s, 30.0 * s, Color(0, 0, 0, 0.18))
			ci.draw_circle(c, 28.0 * s, Color("FFFFFF"))
			ci.draw_rect(Rect2(c + Vector2(-28, 0) * s, Vector2(56, 28) * s), Color("E2373E"))
			ci.draw_circle(c + Vector2(0, 14) * s, 14.0 * s, Color("E2373E"))
			ci.draw_line(c + Vector2(0, -28) * s, c + Vector2(0, -48) * s, Color("333333"), 4.0 * s)
		"key":
			ci.draw_circle(c + Vector2(-22, 0) * s, 20.0 * s, color)
			ci.draw_circle(c + Vector2(-22, 0) * s, 8.0 * s, color.darkened(0.5))
			ci.draw_rect(Rect2(c + Vector2(-4, -6) * s, Vector2(46, 12) * s), color)
			ci.draw_rect(Rect2(c + Vector2(28, 0) * s, Vector2(8, 16) * s), color)
			ci.draw_rect(Rect2(c + Vector2(16, 0) * s, Vector2(7, 12) * s), color)
		"spade":
			ci.draw_circle(c + Vector2(0, 8) * s, 34.0 * s, Color(0, 0, 0, 0.16))
			ci.draw_circle(c, 34.0 * s, Color(1, 1, 1, 0.85))
			ci.draw_line(c + Vector2(-14, -22) * s, c + Vector2(8, 10) * s, Color("8A5E36"), 7.0 * s, true)
			ci.draw_line(c + Vector2(-20, -26) * s, c + Vector2(-8, -18) * s, Color("6E4A2A"), 9.0 * s, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(2, 6) * s, c + Vector2(16, -4) * s, c + Vector2(26, 22) * s, c + Vector2(14, 28) * s]), Color("B8BEC6"))
		"bag":
			ci.draw_rect(Rect2(c + Vector2(-34, -24) * s, Vector2(68, 64) * s), Color("C9A066"))
			ci.draw_rect(Rect2(c + Vector2(-34, -24) * s, Vector2(68, 10) * s), Color("A9844A"))
			ci.draw_arc(c + Vector2(0, -24) * s, 18.0 * s, PI, TAU, 12, Color("8A5E36"), 5.0 * s)
		"lever":
			ci.draw_rect(Rect2(c + Vector2(-40, 30) * s, Vector2(80, 20) * s), Color("6E4A2A"))
			ci.draw_line(c + Vector2(0, 40) * s, c, Color("555555"), 10.0 * s)
			ci.draw_circle(c, 22.0 * s, Color("E2373E"))
		"balloon":
			ci.draw_circle(c, 36.0 * s, Color(1, 1, 1, 0.25 + 0.15 * sin(t * 4.0)))
			ci.draw_arc(c, 40.0 * s, 0.0, TAU, 30, Color(1, 1, 1, 0.9), 4.0 * s)
		"grab":
			# A soft ring over the thing the finger moves (a letter).
			ci.draw_arc(c, (62.0 + 4.0 * sin(t * 4.0)) * s, 0.0, TAU, 36, Color(1, 0.85, 0.3, 0.9), 5.0 * s)
		"paw":
			ci.draw_circle(c, 30.0 * s, Color(1, 1, 1, 0.35))
			ci.draw_arc(c, 34.0 * s, 0.0, TAU, 30, Color(1, 1, 1, 0.9), 4.0 * s)
		_:
			ci.draw_circle(c + Vector2(0, 5) * s, 30.0 * s, Color(0, 0, 0, 0.2))
			ci.draw_circle(c, 28.0 * s, color)
			ci.draw_circle(c, 18.0 * s, color.lightened(0.4))
