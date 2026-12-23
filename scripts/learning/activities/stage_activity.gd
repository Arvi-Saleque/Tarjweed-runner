extends "res://scripts/learning/activities/tap_activity.gd"
## StageActivity - a TapActivity played over a living 3D diorama (Stage3D).
##
## Each round a subclass puts one 3D thing per answer into the world
## (_spawn_thing) and the letter floats beside it in a glossy bubble that
## follows the thing on screen. The bubble is the button (big, at least
## 150 px), so taps never depend on 3D picking. Bubble rims take a random
## colour each round: no letter keeps a colour, so colour is never a clue.

const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const GestureLayerScript = preload("res://scripts/learning/activities/gesture_layer.gd")
const BUBBLE_COLORS: Array[Color] = [Color("F28C28"), Color("E85A71"), Color("3BA7D8"), Color("F2C94C"),
	Color("8DC63F"), Color("B07CD8"), Color("2EC4B6"), Color("FF7F50")]

var stage: Control
## The hands-on part of each activity (drag, rub, trace, steer): see
## GestureLayer. It sits above the bubbles while a task runs.
var gesture: Control
var _things: Array[Node3D] = []
var _bubble_offset: Array[Vector3] = []
var _bubble_colors: Array[Color] = []
var _bubble_free: Array[bool] = []      # true: the bubble no longer follows (flying away)
var _fx: Array = []                     # [node, age, life, kind]
var _held: Dictionary = {}               # bubble index -> true while it glides home


## For subclasses ------------------------------------------------------------

## Builds the place once (ground, water, trees, camera).
func _setup_stage() -> void:
	pass


## One 3D thing for answer `index` of `count`; returns its root node.
func _spawn_thing(_index: int, _count: int, _letter_id: String) -> Node3D:
	return null


## Where the bubble floats, from the thing's origin.
func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.4, 0)


func _item_size() -> Vector2:
	return Vector2(150, 150)


func _letter_spot() -> Vector2:
	return Vector2(75, 72)


func _letter_size() -> int:
	return 70


## Machinery -----------------------------------------------------------------

func _build_scene() -> void:
	stage = Stage3DScript.new()
	stage.size = BASE_SIZE
	stage.position = Vector2.ZERO
	_root.add_child(stage)
	_setup_stage()
	# The 2D layer above the 3D (light glows, hud).
	super._build_scene()
	_add_gesture_layer()


func _add_gesture_layer() -> void:
	gesture = GestureLayerScript.new()
	gesture.size = BASE_SIZE
	gesture.name = "Gesture"
	_root.add_child(gesture)
	gesture.slip.connect(func(kind: String) -> void: note_slip(kind))


func _first_time_hand() -> bool:
	if gesture == null:
		return false
	gesture.set("hint_after", 0.6)
	return true


## A 3D point on the board (1600x900 space).
func screen_at(world_pos: Vector3) -> Vector2:
	return stage.call("project", world_pos)


## A square of `size` px round a 3D point, for drop targets.
func rect_at(world_pos: Vector3, size: float = 180.0) -> Rect2:
	var c := screen_at(world_pos)
	return Rect2(c - Vector2(size, size) * 0.5, Vector2(size, size))


## The bubbles' current rects (choices for an aim task).
func bubble_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i in _items.size():
		var item := _items[i]
		var usable := is_instance_valid(item) and item.visible and item.modulate.a > 0.5 and not (i < _bubble_free.size() and _bubble_free[i])
		out.append(Rect2(item.position, item.size) if usable else Rect2(-9999, -9999, 1, 1))
	return out


## For tests and the youngest setting: a hands-on step is waiting.
func task_pending() -> bool:
	return gesture != null and bool(gesture.get("active")) and str(gesture.get("kind")) in ["drag", "rub", "trace"]


## Finishes the waiting hands-on step the way its tap alternative does.
func task_tap() -> void:
	if gesture:
		gesture.call("tap_finish")


func _start_round(question: Dictionary) -> void:
	_clear_things()
	var palette := BUBBLE_COLORS.duplicate()
	palette.shuffle()
	var choices: Array = question.get("choices", [])
	for i in choices.size():
		var thing := _spawn_thing(i, choices.size(), str(choices[i]))
		_things.append(thing)
		_bubble_offset.append(_bubble_lift(i))
		_bubble_colors.append(palette[i % palette.size()])
		_bubble_free.append(false)
	super._start_round(question)
	_follow_things()


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in count:
		out.append(_bubble_screen_pos(i))
	return out


func _bubble_screen_pos(index: int) -> Vector2:
	if index >= _things.size() or _things[index] == null or not is_instance_valid(_things[index]):
		return Vector2(200.0 + 300.0 * float(index), 400.0)
	var world_pos := _things[index].global_position + _bubble_offset[index]
	return stage.call("project", world_pos) - _item_size() * 0.5


func _process(delta: float) -> void:
	super._process(delta)
	_follow_things()
	_tick_fx(delta)


## Bubbles follow their things but never cover each other: close ones are
## pushed apart (a few relaxation passes), and all stay on the board.
func _follow_things() -> void:
	var spots: Array[Vector2] = []
	var moving: Array[bool] = []
	for i in _items.size():
		var follow := i < _bubble_free.size() and not _bubble_free[i] and is_instance_valid(_items[i]) and i != _dragging and not _held.has(i)
		moving.append(follow)
		spots.append(_bubble_screen_pos(i) if follow else (_items[i].position if is_instance_valid(_items[i]) else Vector2.ZERO))
	var min_gap := _item_size().x * 1.12
	for _pass in 4:
		for a in spots.size():
			for b in range(a + 1, spots.size()):
				if not (moving[a] or moving[b]):
					continue
				var d := spots[b] - spots[a]
				var dist := d.length()
				if dist < min_gap:
					var push := (d.normalized() if dist > 0.01 else Vector2.RIGHT) * (min_gap - dist) * 0.5
					if moving[a]:
						spots[a] -= push
					if moving[b]:
						spots[b] += push
	var top := 120.0
	for i in spots.size():
		if moving[i]:
			var p := spots[i]
			p.x = clampf(p.x, 20.0, BASE_SIZE.x - _item_size().x - 20.0)
			p.y = clampf(p.y, top, BASE_SIZE.y - _item_size().y - 20.0)
			_items[i].position = p


func _draw_item(ci: Control, index: int, _letter_id: String, open: float, t: float) -> void:
	var color: Color = _bubble_colors[index] if index < _bubble_colors.size() else BUBBLE_COLORS[0]
	draw_bubble(ci, ci.size * 0.5, ci.size.x * 0.46, color, t + float(index) * 0.7, open)


## A glossy letter bubble: cream face, coloured rim, a soft highlight.
static func draw_bubble(ci: CanvasItem, c: Vector2, r: float, rim: Color, t: float, open: float = 0.0) -> void:
	var pulse := 1.0 + 0.03 * sin(t * 2.6)
	var rr := r * pulse * (1.0 + 0.25 * open)
	ci.draw_circle(c + Vector2(0, rr * 0.10), rr * 1.02, Color(0, 0, 0, 0.16))
	ci.draw_circle(c, rr, rim)
	ci.draw_circle(c, rr * 0.86, Color("FFFDF4"))
	ci.draw_circle(c + Vector2(0, rr * 0.10), rr * 0.80, Color("FFF7DE"))
	ci.draw_arc(c, rr * 0.70, PI * 1.12, PI * 1.45, 10, Color(1, 1, 1, 0.95), rr * 0.07)
	ci.draw_circle(c + Vector2(-rr * 0.48, -rr * 0.50), rr * 0.07, Color(1, 1, 1, 0.9))
	if open > 0.01:
		for k in 8:
			var a := TAU * float(k) / 8.0 + t
			ci.draw_circle(c + Vector2(cos(a), sin(a)) * rr * (1.1 + 0.4 * open), rr * 0.07 * (1.0 - open * 0.5), Color(1, 0.92, 0.45, 1.0 - open * 0.6))


## A dragged bubble's thing follows it (drag-to-place activities).
func follow_bubble(index: int, height: float = 0.0, lift_px: float = 90.0) -> void:
	if index < 0 or index >= _things.size() or _things[index] == null or not is_instance_valid(_things[index]):
		return
	var center := _items[index].position + _items[index].size * 0.5 + Vector2(0, lift_px)
	var p: Vector3 = stage.call("ground_point", center, height)
	_things[index].position = _things[index].position.lerp(p, 0.5)


func _clear_things() -> void:
	for thing in _things:
		if thing != null and is_instance_valid(thing):
			thing.queue_free()
	_things.clear()
	_bubble_offset.clear()
	_bubble_colors.clear()
	_bubble_free.clear()
	_held.clear()


## The bubble of `index` stops following and floats/pops away.
func _release_bubble(index: int, to: Vector2, time: float = 0.5) -> Tween:
	if index < _bubble_free.size():
		_bubble_free[index] = true
	var tween := create_tween()
	tween.tween_property(_items[index], "position", to, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_items[index], "scale", Vector2(0.3, 0.3), time)
	tween.parallel().tween_property(_items[index], "modulate:a", 0.0, time)
	return tween


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	# the child's hero (fishing, treasure) stops to think for a moment
	var hero: Variant = get("_hero")
	if hero is Node3D and is_instance_valid(hero):
		stage.call("act", hero, "Think", 1.6)
	var thing := _things[index] if index < _things.size() else null
	if thing and is_instance_valid(thing):
		var base_rot := thing.rotation.z
		var tween := create_tween()
		tween.tween_property(thing, "rotation:z", base_rot + 0.12, 0.07)
		tween.tween_property(thing, "rotation:z", base_rot - 0.12, 0.12)
		tween.tween_property(thing, "rotation:z", base_rot, 0.08)


# =============================================================================
# Little effects in the 3D world
# =============================================================================

## A water splash: a ring that grows plus a few drops that jump.
func splash(at: Vector3, s: float = 1.0) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = Props3D.splash_ring()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 1, 1, 0.8)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = material
	ring.position = at
	ring.scale = Vector3.ONE * 0.6 * s
	stage.world.add_child(ring)
	_fx.append([ring, 0.0, 0.9, "ring", s])
	for k in 7:
		var drop := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.06 * s
		sphere.height = 0.12 * s
		sphere.radial_segments = 6
		sphere.rings = 3
		drop.mesh = sphere
		drop.material_override = stage.call("plain", Color(0.85, 0.95, 1.0))
		drop.position = at
		stage.world.add_child(drop)
		var a := TAU * float(k) / 7.0
		drop.set_meta("v", Vector3(cos(a) * 1.4, 3.2 + 0.6 * float(k % 3), sin(a) * 1.4) * s)
		_fx.append([drop, 0.0, 0.8, "drop", s])


## A burst of little golden sparkles (a right answer).
func sparkle(at: Vector3, color: Color = Color("FFD54A"), count: int = 12) -> void:
	for k in count:
		var bit := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.09, 0.09, 0.09)
		bit.mesh = box
		bit.material_override = stage.call("plain", color, 1.6)
		bit.position = at
		stage.world.add_child(bit)
		var a := TAU * float(k) / float(count)
		bit.set_meta("v", Vector3(cos(a) * 2.0, 2.5 + randf() * 1.5, sin(a) * 2.0))
		_fx.append([bit, 0.0, 0.9, "drop", 1.0])


func _tick_fx(delta: float) -> void:
	for i in range(_fx.size() - 1, -1, -1):
		var entry: Array = _fx[i]
		if not is_instance_valid(entry[0]):
			_fx.remove_at(i)
			continue
		var node: Node3D = entry[0]
		entry[1] = float(entry[1]) + delta
		var f := float(entry[1]) / float(entry[2])
		if f >= 1.0:
			node.queue_free()
			_fx.remove_at(i)
			continue
		match str(entry[3]):
			"ring":
				node.scale = Vector3.ONE * lerpf(0.6, 3.0, f) * float(entry[4])
				var material := (node as MeshInstance3D).material_override as StandardMaterial3D
				material.albedo_color.a = 0.8 * (1.0 - f)
			"puff":
				var v: Vector3 = node.get_meta("v")
				node.position += v * delta
				node.scale = Vector3.ONE * lerpf(0.25, 0.9, f)
				var pm := (node as MeshInstance3D).material_override as StandardMaterial3D
				if pm and pm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					pm.albedo_color.a = 0.7 * (1.0 - f)
			"drop":
				var v: Vector3 = node.get_meta("v")
				v.y -= 9.0 * delta
				node.set_meta("v", v)
				node.position += v * delta
				node.rotate_y(delta * 6.0)


func _restart() -> void:
	if gesture:
		gesture.call("stop")
	_clear_things()
	super._restart()
