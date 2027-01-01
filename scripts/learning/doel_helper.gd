extends Control
## DoelHelper - the doel on a learning screen: it sits in a corner, says
## its Bangla line (recording when there is one, else a speech bubble while
## it bobs), offers help with a little "সাহায্য?" bubble and, when asked or
## after two misses, flies over to point at the right answer. Pointing is
## the only hint: the answer itself is never coloured.

signal help_requested

const StoryArt = preload("res://scripts/story/story_art.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")

var home: Vector2 = Vector2(110, 800)
var bird_scale: float = 1.1
## False while the 3D Doel is in the scene (only one Doel on screen); the
## speech bubble still shows.
var show_bird: bool = true
## Where the speech bubble sits from the bird: beside it, low on the
## screen, so it never covers the things the child taps for long.
var bubble_offset: Vector2 = Vector2(64, -64)
var bubble_width: float = 380.0
var _t: float = 0.0
var _pos: Vector2
var _aim := Vector2.INF  # what Doel points at while pointing (INF: straight down)
var _target: Vector2
var _talk_until: float = 0.0
var _bubble: PanelContainer
var _bubble_label: Label
var _tag: PanelContainer
var _help: Button
var _pointing: bool = false
var help_asks: bool = false              # she has asked aloud (the button alone is a quiet offer)
var _nodding: Tween
var last_line: String = ""
## Rects (board space) the speech bubble keeps clear of: set by the game.
var avoid_source: Callable
## Doel's face: "happy", "cheer" (a right answer: a hop) or "think" (a miss).
var mood: String = "happy"
var _mood_until: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = KidUI.BASE_SIZE
	_pos = home
	_target = home
	_bubble = PanelContainer.new()
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF3"), Color("9B7445"), 4, 26, 16))
	_bubble.visible = false
	add_child(_bubble)
	_bubble_label = KidUI.make_label("", 30, KidUI.COL_INK)
	_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tighten(30)
	_bubble_label.custom_minimum_size = Vector2(bubble_width, 0)
	_bubble.add_child(_bubble_label)
	_help = Kit.PillButton.new().setup("দেখিয়ে দাও?", "blue", Vector2(272, 88), 34)
	_help.visible = false
	_help.pressed.connect(func() -> void:
		hide_help()
		help_requested.emit())
	add_child(_help)


## Her name stands on her words, as it does for the others who speak (tales and games of stage 3).
func show_name() -> void:
	if _tag:
		return
	_tag = PanelContainer.new()
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := KidUI.make_style(Kit.GREEN, Kit.GOLD, 3, 18, 0)
	style.content_margin_left = 16
	style.content_margin_right = 16
	_tag.add_theme_stylebox_override("panel", style)
	_tag.add_child(Kit.label("দোয়েল", 22, Color.WHITE))
	_tag.visible = false
	add_child(_tag)


## Says a line now: plays its recording, or shows its text in the bubble.
## Whoever speaks now is not cut: it waits for its turn (Speech), in the place of those of her lines that wait already.
func say(id: String, letter_id: String = "", seconds: float = 3.4) -> void:
	if VoiceLines.text(id, letter_id).is_empty():
		last_line = id
		return
	ListenManager.speech.line(self, id, _say_now.bind(id, letter_id, seconds))


## Says a line after Doel's current line (and the lines queued before it)
## has ended, so recorded lines never cut each other off.
func say_next(id: String, letter_id: String = "", seconds: float = 3.4) -> void:
	if VoiceLines.text(id, letter_id).is_empty():
		return
	ListenManager.speech.line(self, id, _say_now.bind(id, letter_id, seconds), true, func() -> bool: return _t > _talk_until - 0.4 or not _bubble.visible)


## True while one of Doel's recordings plays or lines wait in her queue.
## Quiet now: no line, nothing waiting (a tour of Doel's takes over).
func hush() -> void:
	ListenManager.speech.drop(self)
	ListenManager.speech.hushed_at = ListenManager.speech.now()
	_talk_until = 0.0
	_bubble.visible = false
	VoiceLines.stop()


func is_busy() -> bool:
	return ListenManager.speech.waits(self) or VoiceLines.is_playing()


func _say_now(id: String, letter_id: String, seconds: float) -> void:
	last_line = id
	var text := VoiceLines.text(id, letter_id)
	if text.is_empty():
		return
	var length := VoiceLines.play(id)
	_bubble_label.text = text
	_bubble.visible = true
	_bubble.reset_size()
	# The bubble stays while the recording plays (it can be longer than
	# the time the caller asked for).
	_talk_until = _t + maxf(seconds, length + 0.3)
	_place_bubble()


## She asks aloud whether she may help, and the button stands there. She shows nothing until it is pressed.
func offer_help() -> void:
	nudge_help()
	help_asks = true
	say_next("help_ask" if VoiceLines.has_audio("help_ask") else "hint_offer")


## The quiet beginning: the button comes, and nods; she tilts her head. No word.
func nudge_help() -> void:
	if _pointing:
		go_home()  # offer help from Doel's own corner, never over an answer
	set_mood("think", 1.6)
	if _help.visible:
		return
	_help.position = _help_place()
	_help.pivot_offset = _help.size * 0.5
	_help.visible = true
	_nod()


func _nod() -> void:
	if _nodding:
		_nodding.kill()
	_nodding = _help.create_tween().set_loops(3)
	_nodding.tween_property(_help, "rotation", 0.05, 0.12)
	_nodding.tween_property(_help, "rotation", -0.05, 0.18)
	_nodding.tween_property(_help, "rotation", 0.0, 0.12)
	_nodding.tween_interval(2.2)


func hide_help() -> void:
	_help.visible = false
	help_asks = false


## Near Doel, where it lies on nothing that is played with and not on her words. It stays there: a button that moves is hard to hit.
func _help_place() -> Vector2:
	var box := _help.size * _help.scale
	var under := Vector2(_bubble.position.x + _bubble.size.x - box.x, _bubble.position.y + _bubble.size.y + 8.0)
	var over := Vector2(under.x, _bubble.position.y - box.y - 34.0)   # (her name stands on her words)
	var spots: Array[Vector2] = [_target + Vector2(-20, -214), under, over, _target + Vector2(-20, 70), _target + Vector2(-box.x - 90.0, -40)]
	for y: float in [230.0, 330.0, 430.0, 530.0, 630.0, 730.0, 800.0]:
		spots.append(Vector2(1588.0 - box.x, y))
		spots.append(Vector2(12.0, y))
	return _best(spots, box, _avoid() + [Rect2(_bubble.position, _bubble.size).grow_side(SIDE_TOP, 24.0)], 12.0, 130.0)


func _avoid() -> Array:
	return avoid_source.call() if avoid_source.is_valid() else []


## The first of `spots` where a thing of this size lies on none of `avoid`, else the one where it covers least.
func _best(spots: Array[Vector2], box: Vector2, avoid: Array, side: float, top: float) -> Vector2:
	var best := Vector2.ZERO
	var best_overlap := INF
	for spot in spots:
		var p := Vector2(clampf(spot.x, side, KidUI.BASE_SIZE.x - box.x - side), clampf(spot.y, top, KidUI.BASE_SIZE.y - box.y - side))
		var overlap := 0.0
		for a: Rect2 in avoid:
			overlap += Rect2(p, box).intersection(a.grow(10.0)).get_area()
		if overlap < best_overlap - 1.0:
			best_overlap = overlap
			best = p
		if overlap <= 0.0:
			break
	return best


## Flies to `at` (in this control's coordinates) and points there.
func point_at(at: Vector2) -> void:
	perch_at(at + Vector2(-30, -110))


## Flies to `spot` (where the bird itself sits) and points from there.
func perch_at(spot: Vector2, aim: Vector2 = Vector2.INF) -> void:
	_help.visible = false
	_target = spot
	_aim = aim
	_pointing = true
	say("hint_point", "", 2.4)


## Room for her words (they are as wide as this, or wrap).
func set_bubble_width(wide: float) -> void:
	bubble_width = wide
	_bubble_label.custom_minimum_size = Vector2(wide, 0)
	_bubble.reset_size()


## The Bangla font's own lines stand far apart: two lines of a sentence belong together.
func _tighten(font_size: int) -> void:
	_bubble_label.add_theme_constant_override("line_spacing", -int(font_size * 0.55))


## Small screens: Doel's words and the help button grow (see MiniGame).
func set_text_boost(boost: float) -> void:
	_bubble_label.add_theme_font_size_override("font_size", int(30.0 * boost))
	_tighten(int(30.0 * boost))
	_bubble_label.custom_minimum_size = Vector2(bubble_width * minf(boost, 1.25), 0)
	_help.scale = Vector2.ONE * minf(boost, 1.25)


## Moves Doel's resting place (a game where Doel is part of the scene,
## like the teacher's pupil, so only one Doel is on screen).
func set_home(at: Vector2, scale: float = 1.1) -> void:
	home = at
	_pos = at
	_target = at
	bird_scale = scale


func go_home() -> void:
	_target = home
	_pointing = false
	_aim = Vector2.INF


func is_talking() -> bool:
	return _bubble.visible


func _place_bubble() -> void:
	var size := _bubble.size
	var spots: Array[Vector2] = []
	if _pointing:
		spots.append(_pos + Vector2(70, -190))
	spots.append(_pos + bubble_offset)
	spots.append(_pos + Vector2(-size.x * 0.5, -size.y - 90.0))
	spots.append(_pos + Vector2(70, -size.y - 40.0))
	spots.append(_pos + Vector2(-size.x - 60.0, -size.y * 0.5))
	spots.append(Vector2(KidUI.BASE_SIZE.x * 0.5 - size.x * 0.5, 118.0))
	# Under the two round buttons there is always some room.
	spots.append(Vector2(20.0, 150.0))
	spots.append(Vector2(KidUI.BASE_SIZE.x - size.x - 20.0, 150.0))
	# Pointing at something high up: under the bird, or low on the screen.
	spots.append(_pos + Vector2(-size.x * 0.5, 120.0))
	spots.append(Vector2(KidUI.BASE_SIZE.x * 0.5 - size.x * 0.5, KidUI.BASE_SIZE.y - size.y - 30.0))
	spots.append(Vector2(230.0, KidUI.BASE_SIZE.y - size.y - 30.0))
	var avoid := _avoid()
	if _help.visible:
		avoid.append(Rect2(_help.position, _help.size * _help.scale))
	if _pointing:
		# Doel's words never sit on the bird itself or on what it points at.
		avoid.append(Rect2(_target - Vector2(70, 55), Vector2(140, 105)))
		if _aim != Vector2.INF:
			avoid.append(Rect2(_aim - Vector2(70, 70), Vector2(140, 140)))
	var best := _best(spots, size, avoid, 20.0, 110.0)
	_bubble.position = best
	if _tag:
		_tag.position = best + Vector2(16, -_tag.size.y * 0.86)


## Doel's face for a while: "cheer" after a right answer, "think" after a miss.
func set_mood(kind: String, seconds: float = 1.2) -> void:
	mood = kind
	_mood_until = _t + seconds


func _process(delta: float) -> void:
	_t += delta
	_pos = _pos.lerp(_target, minf(1.0, delta * 4.0))
	if _tag:
		_tag.visible = _bubble.visible
	if _bubble.visible:
		_place_bubble()
		if _t > _talk_until:
			_bubble.visible = false
			if _pointing and _t > _talk_until + 0.6:
				go_home()
	queue_redraw()


func _draw() -> void:
	var bob := sin(_t * (7.0 if _bubble.visible else 2.4)) * (8.0 if _bubble.visible else 4.0)
	var face := mood if _t < _mood_until else "happy"
	if face == "cheer":
		bob -= absf(sin(_t * 9.0)) * 22.0
	elif face == "happy" and VoiceLines.is_playing() and fmod(_t, 0.26) < 0.13:
		face = "talk"  # the beak moves while Doel's voice plays
	if not show_bird:
		return
	StoryArt.doel(self, _pos + Vector2(0, bob), bird_scale, face, _t)
	if _pointing:
		# A little arrow under the bird, pointing down at the answer.
		var dir := Vector2.DOWN
		var tip := _pos + Vector2(30, 80)
		if _aim != Vector2.INF and _aim.distance_to(_pos) > 40.0:
			dir = (_aim - _pos).normalized()
			tip = _pos + dir * minf(100.0, _aim.distance_to(_pos) - 30.0)
		var side := dir.orthogonal() * 18.0
		draw_colored_polygon(PackedVector2Array([tip, tip - dir * 26.0 + side, tip - dir * 26.0 - side]), Color("E3A41E"))
