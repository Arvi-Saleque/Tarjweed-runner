extends Control
## FirstTime - the first time a child meets a way of playing, a hand shows it right in
## the game: where to listen, then that one of the things is touched. Nothing stops and
## nothing is locked: the child may do it at once, and then the hand has gone for good.
## The hand goes to every choice in turn, never to the right one: it teaches how, not what.
##
##   parts   [{"at": Callable -> Array[Rect2] (this control's own places), "move": "tap" / "swipe",
##            "seconds": how long before the next part (the last one stays),
##            "stroke": Callable -> PackedVector2Array, a way the finger goes (rubbing, pulling); empty: "at" is tapped,
##            "till_touched": true: it goes as soon as the child touches one of these things or makes such a stroke}]
## "এড়িয়ে যাই" ends it. What was shown is remembered in Tutorial under `id`.

## Shown to the end, or skipped.
signal finished

const Kit = preload("res://scripts/ui/kit/kit.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

var id: String = ""
var parts: Array = []
var skip: Button
var _part: int = 0
var _t: float = 0.0
var _all: float = 0.0
var _shown: float = 0.0
var _pressed_at := Vector2.INF


## Puts the hand over `host` when this way of playing is new, else does nothing (null).
static func offer(host: Control, way: String, what: Array, skip_at: Vector2) -> Control:
	if not Tutorial.due(way):
		return null
	var node := new()
	node.id = way
	node.parts = what
	node.name = "FirstTime"
	node.size = host.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.z_index = 30
	host.add_child(node)
	node.skip = Kit.PressButton.new()
	node.skip.name = "Skip"
	node.skip.size = Vector2(206, 74)
	node.skip.position = skip_at
	var face: Control = node.skip.get("face")
	node.skip.add_child(face)
	face.add_child(Kit.patch("pill_cream", Vector2(222, 92), Vector2(-8, -6)))
	var word := Kit.label("এড়িয়ে যাই", 34)
	word.size = Vector2(206, 66)
	face.add_child(word)
	node.skip.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		node.done())
	node.add_child(node.skip)
	return node


## The child has done it (or does not want to be shown).
func done() -> void:
	if is_queued_for_deletion():
		return
	Tutorial.mark(id)
	finished.emit()
	queue_free()


## The next part at once (the child touched what this one shows).
func go_on() -> void:
	if _part < parts.size() - 1:
		_part += 1
		_t = 0.0
		_shown = 0.0


func part() -> int:
	return _part


## The child does it: the hand has done its work.
func _input(event: InputEvent) -> void:
	if not parts[-1].get("till_touched", false) or not (event is InputEventMouse) or skip == null:
		return
	var at := get_global_transform().affine_inverse() * (event as InputEventMouse).position
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and not skip.get_global_rect().has_point((event as InputEventMouse).position):
		_pressed_at = at
		if (parts[-1]["at"] as Callable).call().any(func(r: Rect2) -> bool: return r.grow(12.0).has_point(at)):
			done.call_deferred()
	elif event is InputEventMouseButton:
		_pressed_at = Vector2.INF
	elif _pressed_at != Vector2.INF and at.distance_to(_pressed_at) > 90.0 and not _stroke(parts[-1]).is_empty():
		done.call_deferred()


func _stroke(one: Dictionary) -> PackedVector2Array:
	return (one["stroke"] as Callable).call() if one.has("stroke") else PackedVector2Array()


func _process(delta: float) -> void:
	_t += delta
	_all += delta
	_shown = minf(1.0, _shown + delta * 3.0)
	if _t >= float(parts[_part].get("seconds", 3.0)):
		go_on()
	queue_redraw()


## What the hand points at now.
func pointed() -> Rect2:
	if _part >= parts.size():
		return Rect2()
	var places: Array = (parts[_part]["at"] as Callable).call()
	places = places.filter(func(r: Rect2) -> bool: return r.size.x > 2.0)
	if places.is_empty():
		return Rect2()
	if str(parts[_part].get("move", "tap")) == "swipe":
		var all: Rect2 = places[0]
		for r: Rect2 in places:
			all = all.merge(r)
		return all
	return places[int(_t / 1.3) % places.size()]


func _draw() -> void:
	var way := _stroke(parts[_part])
	if way.size() > 1:
		_draw_stroke(way)
		return
	var at := pointed()
	if at.size.x <= 2.0:
		return
	var c := at.get_center()
	if str(parts[_part].get("move", "tap")) == "swipe":
		var span := at.size.x * 0.40
		var x := sin(_all * 2.4)
		for side: float in [-1.0, 1.0]:
			var tip := c + Vector2((span + 46.0) * side, 0.0)
			var glow := 0.45 + 0.5 * clampf(x * side, 0.0, 1.0)
			draw_polyline([tip + Vector2(-26.0 * side, -30.0), tip, tip + Vector2(-26.0 * side, 30.0)], Color(1, 1, 1, glow * _shown), 13.0, true)
		HandArt.draw(self, c + Vector2(span * x, 6.0), 1.0, _shown, 0.5)
		return
	# A soft golden light round the thing, and a finger that taps it.
	var cycle := fmod(_t, 1.3) / 1.3
	var press := clampf(1.0 - absf(cycle - 0.45) * 4.0, 0.0, 1.0)
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = Color(1.0, 0.83, 0.28, (0.55 + 0.4 * press) * _shown)
	ring.set_border_width_all(7)
	ring.set_corner_radius_all(int(minf(minf(at.size.x, at.size.y) * 0.5, 60.0)))
	ring.anti_aliasing = true
	draw_style_box(ring, at.grow(9.0 + 5.0 * press))
	if cycle > 0.42:
		HandArt.draw_ripple(self, c, clampf((cycle - 0.42) / 0.55, 0.0, 1.0), 1.0)
	HandArt.draw(self, c + Vector2(18.0, 36.0) * (1.0 - press) + Vector2(0, 4), 0.95, _shown, press)


## The finger goes along `way`, a light line behind it, and begins anew.
func _draw_stroke(way: PackedVector2Array) -> void:
	var f := fmod(_t, 2.6) / 2.6
	var k := smoothstep(0.12, 0.86, f) * (way.size() - 1)
	var i := mini(int(k), way.size() - 2)
	var tip := way[i].lerp(way[i + 1], k - i)
	var seen := _shown * (1.0 - smoothstep(0.90, 1.0, f))
	var line := way.slice(0, i + 1)
	line.append(tip)
	if k > 0.02:
		draw_polyline(line, Color(1.0, 0.86, 0.36, 0.75 * seen), 18.0, true)
	HandArt.draw(self, tip + Vector2(8, 18), 1.0, seen, 1.0)
