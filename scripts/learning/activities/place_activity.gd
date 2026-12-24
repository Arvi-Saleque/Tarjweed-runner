extends "res://scripts/learning/activities/stage_activity.gd"
## PlaceActivity - a StageActivity that plays in one of the premium places
## (PlaceStage). It gives every such game the same good manners:
##   - the short way in of the camera, that a tap skips and nothing waits for;
##   - Doel on her own seat in the place;
##   - larger letter bubbles, tied to their thing by a few little bubbles;
##   - after a right answer the letter can be shown once more over the prize.
## Subclasses set `place` in _setup_stage(). No answer lives in here.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")

var place: Node3D
var _shown: float = 1.0              # the bubbles during the way in
var _way_in: Control
var _watcher: Node3D                 # the hero, where a game has no part for the child: looks on, claps, thinks
var _held_letter: int = -1           # the bubble that is shown beside the prize
var _held_at: Callable               # where that is: () -> Vector3
var _held_top: float = 300.0         # not higher than this (px): under what hangs at the top

static var _been_in: Dictionary = {}


func _ready() -> void:
	super._ready()
	if place == null:
		return
	if _has_doel():
		place.call("seat_doel", _doel)
	else:
		_doel.set("show_bird", false)
	if MaktabStage.ways_in:
		_come_in()


## The whole place lies so many pixels lower, clear of the pill at the top.
func _lower(px: float) -> void:
	place.set("view", lowered(place.get("view"), px))
	place.set("view_in", lowered(place.get("view_in"), px))
	stage.callv("look", place.get("view"))


## A game in which Doel herself plays has no second one on a perch.
func _has_doel() -> bool:
	return true


## The child's hero stands at the right and shares the game.
func add_watcher(at: Vector3, size: float = 1.25, turn: float = -0.5) -> void:
	_watcher = place.call("add_hero", at, turn, size)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	if _watcher:
		stage.call("act", _watcher, "Think", 1.6)


## Joy after a right answer: stars, the hero claps, Doel flies round.
func cheer(at: Vector3, count: int = 18) -> void:
	place.call("sparkle", at, count)
	if _watcher:
		stage.call("act", _watcher, "Celebrate", 1.5)
		if _has_doel():
			place.call("rejoice", _watcher.position + Vector3(0.0, 0.1, 0.0))


## The camera glides in while Doel says what to do. The letter plays when she
## is done, as without it: nothing waits for the camera.
func _come_in() -> void:
	_shown = 0.0
	gesture.visible = false
	_way_in = Control.new()
	_way_in.name = "WayIn"
	_way_in.position = Vector2(0.0, 130.0)   # the round buttons stay in reach
	_way_in.size = BASE_SIZE - _way_in.position
	_root.add_child(_way_in)
	_way_in.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			place.call("skip_enter"))
	place.call("enter", 1.2 if _been_in.has(activity_id) else 2.6, func() -> void:
		_way_in.queue_free()
		_way_in = null
		gesture.visible = true
		create_tween().tween_property(self, "_shown", 1.0, 0.25))
	_been_in[activity_id] = true


# =============================================================================
# The letter bubbles
# =============================================================================

func _item_size() -> Vector2:
	return Vector2(186, 186)


func _letter_spot() -> Vector2:
	return Vector2(93, 92)


## Where the little bubbles come from (seen from the thing's origin).
func _bubble_root(_index: int) -> Vector3:
	return Vector3(0.0, 0.25, 0.0)


func _draw_item(ci: Control, index: int, letter_id: String, open: float, t: float) -> void:
	if index < _things.size() and _things[index] != null and is_instance_valid(_things[index]) and index < _bubble_free.size() and not _bubble_free[index]:
		var from: Vector2 = screen_at(_things[index].global_position + _bubble_root(index)) - _items[index].position
		var c := ci.size * 0.5
		var way := from - c
		var far := way.length()
		if far > 104.0:
			var color := Color("E8A41C")
			for k in 3:
				var p := c + way.normalized() * lerpf(96.0, far, (float(k) + 0.6 + 0.12 * sin(t * 2.0 + float(k))) / 3.4)
				var r := 11.0 - 2.6 * float(k)
				ci.draw_circle(p, r, color)
				ci.draw_circle(p, r * 0.68, Color("FFFDF4"))
	super._draw_item(ci, index, letter_id, open, t)


## The other letters make room for the prize.
func _clear_others(index: int) -> void:
	for k in _items.size():
		if k != index and k < _bubble_free.size():
			_bubble_free[k] = true
			create_tween().tween_property(_items[k], "modulate:a", 0.0, 0.4)


## Shows the round's letter again over the prize; at() is a point in the world.
func _show_letter(index: int, at: Callable) -> void:
	if index < 0 or index >= _items.size() or not is_instance_valid(_items[index]):
		return
	_held_letter = index
	_held_at = at
	_bubble_free[index] = true
	_arts[index].open = 0.0
	_items[index].modulate.a = 1.0
	_items[index].scale = Vector2(0.5, 0.5)
	create_tween().tween_property(_items[index], "scale", Vector2(1.12, 1.12), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _hide_letter(seconds: float = 0.3) -> void:
	if _held_letter >= 0 and _held_letter < _items.size() and is_instance_valid(_items[_held_letter]):
		create_tween().tween_property(_items[_held_letter], "modulate:a", 0.0, seconds)


func _start_round(question: Dictionary) -> void:
	_held_letter = -1
	super._start_round(question)


func _process(delta: float) -> void:
	super._process(delta)
	if not _has_doel():
		_doel.set("show_bird", bool(_doel.get("_pointing")))   # she comes only to point
	if _shown < 1.0:
		for item in _items:
			if is_instance_valid(item):
				item.modulate.a = _shown
	if _held_letter >= 0 and _held_letter < _items.size() and is_instance_valid(_items[_held_letter]) and _held_at.is_valid():
		var at: Vector2 = screen_at(_held_at.call()) - Vector2(93, 170)
		_items[_held_letter].position = Vector2(clampf(at.x, 20.0, BASE_SIZE.x - 206.0), clampf(at.y, _held_top, BASE_SIZE.y - 206.0))


## The camera leans in to look at something for a moment, and back.
func _lean_in(at: Vector3, seconds: float = 0.8) -> void:
	var lean := create_tween()
	lean.tween_method(func(k: float) -> void: place.call("lean_in", k, at), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	lean.tween_interval(seconds)
	lean.tween_method(func(k: float) -> void: place.call("lean_in", k, at), 1.0, 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The place draws all drops at once.
func splash(at: Vector3, s: float = 1.0) -> void:
	if place:
		place.call("splash", at, s)
	else:
		super.splash(at, s)


func sparkle(at: Vector3, color: Color = Color("FFD54A"), count: int = 12) -> void:
	if place:
		place.call("sparkle", at, count)
	else:
		super.sparkle(at, color, count)


## Doel's words also keep off the thing under a letter (the star, the pot, the door).
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for item in _items:
		if is_instance_valid(item) and item.visible:
			out.append(Rect2(item.position + Vector2(0, item.size.y), Vector2(item.size.x, 110.0)))
	return out
