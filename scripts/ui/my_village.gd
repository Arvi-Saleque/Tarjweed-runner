extends Control
## MyVillage - "আমার গ্রাম", a living 3D village (VillageWorld) that fills the screen and grows with learning.
##
## Walking about (as it opens): a tap on the ground sends the child's hero there, a tap on a thing, an animal or
## a person makes it answer and the hero goes to look; a drag looks round, two fingers (or the wheel) go nearer
## or further, and a small button puts the view back. What the last missions brought is visited once: the camera
## goes there, golden stars, and Doel leads the way.
##
## Arranging ("সাজাই"): the meadow from above with a row of things to put down (scripts/story/village_pieces.gd):
## tap one, then the meadow. Drag a thing to move it; into the basket takes it away. Tapping a letter's board
## says its letter. No winning, no losing, no timer.
## Kept in the setting "my_village": {"pieces": [[id, x, y], ...]}, as ever.

signal closed
signal map_requested

const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const VillageWorldScript = preload("res://scripts/learning/village/village_world.gd")
const FirstTime = preload("res://scripts/ui/first_time.gd")
const VillageMap = preload("res://scripts/learning/village/village_map.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")

const KEY := "my_village"
const MAX_PIECES := 40
const TILES_PER_PAGE := 8
const TILE_SIZE := Vector2(146, 140)
const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const TIMES := [["morning", "ভোর"], ["day", "দিন"], ["evening", "বিকেল"], ["night", "রাত"], ["cloudy", "মেঘলা"], ["rain", "বৃষ্টি"]]

var _root: Control
var _view: VillageView
var _hint: Label
var _count: Label
var _tiles_row: HBoxContainer
var _prev: Button
var _next: Button
var _left: Control            # what stands at the two edges of the screen (see _fit)
var _right: Control
var _low_left: Control
var _low_right: Control
var _tray: Control            # the row of things, while arranging
var _sky: Control             # the choice of the hour
var _reset: Button
var _line: Control            # what comes next, for a moment
var _teaching: Control   # the hand of the first visit (FirstTime)
var _palette: Array[String] = []
var _page: int = 0
var _selected: String = ""


class VillageView extends Control:
	## The village itself and every touch on it. pieces = [[id, x, y], ...] in the saved 2D space.
	const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
	const VillageWorldScript = preload("res://scripts/learning/village/village_world.gd")
	const Map = preload("res://scripts/learning/village/village_map.gd")
	const Pieces = preload("res://scripts/story/village_pieces.gd")
	const TAP_DISTANCE := 14.0
	const FOV := 44.0
	## The view behind the hero: turn, how far down, metres away; and the limits a child can go to.
	const HOME := [-0.30, 0.40, 9.6]
	const TURN := 1.45
	const DOWN := Vector2(0.24, 0.95)
	const AWAY := Vector2(5.6, 17.0)
	## The meadow from above, while arranging.
	const ARRANGE := [Vector3(0.0, 15.4, 15.6), Vector3(0.0, 0.0, 0.9), 44.0]

	signal changed
	signal tapped_letter(letter_id: String)
	signal tapped_empty
	signal tapped_area(id: String)
	## Anything touched while walking about ("ground", "spot", "doel", "tree" ...).
	signal touched_thing(kind: String)

	var pieces: Array = []      # [[id, x, y], ...]
	var selected_id: String = ""
	var max_pieces: int = 40
	var arranging: bool = false
	var basket: Control         # a thing dropped here is taken away
	var stage: Control
	var world: Node
	var turn: float = HOME[0]
	var down: float = HOME[1]
	var away: float = HOME[2]
	var _nodes: Array[Node3D] = []
	var _drag_index: int = -1
	var _drag_offset := Vector3.ZERO
	var _press_pos := Vector2.ZERO
	var _pressed: bool = false
	var _moved: bool = false
	var _over_bin: bool = false
	var _fresh: bool = false    # the thing under the finger was put down just now
	var _fingers: Dictionary = {}
	var _pinch: float = 0.0     # how far apart two fingers were
	var _look := Vector3.ZERO   # what the camera looks at now
	var _eye := Vector3.ZERO
	var _lift: float = 0.0      # it looks over a tree or a roof in the way
	var _close: float = 1.0
	var _swing: float = 0.0
	var _round: Array = [0.0, 1.0, 0.0]
	var _near: Array = []
	var _wait: float = 0.0
	var _visit: Tween
	var _tall: Array = []       # [place, half width, from this high, to this high] of what can stand in the way
	var _own_tall: Array = []   # the same of the things the child has put down

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		stage = Stage3DScript.new()
		stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stage.set("_board", KidUI.BASE_SIZE)   # (a squarer screen sees as much from side to side)
		add_child(stage)
		world = Node.new()
		world.set_script(VillageWorldScript)
		stage.add_child(world)
		world.call("setup", stage)
		for row: Array in Map.STILL:
			if Map.SHAPE.has(row[1]):
				var shape: Array = Map.SHAPE[row[1]]
				_tall.append([Vector3(row[2], 0, row[3]), float(shape[0]) * float(row[4]), float(shape[1]) * float(row[4]), float(shape[2]) * float(row[4])])
		for id: String in Map.TALL:
			if world.call("has_won", id):
				for box: Array in Map.SOLID[id]:
					var middle: Vector3 = (Map.SPOTS[id][0] as Vector3) + Basis(Vector3.UP, Map.SPOTS[id][1]) * Vector3(box[0], 0, box[1]) * float(Map.SPOTS[id][2])
					if id in ["m_nest", "m_orchard"] and float(box[2]) <= 0.5:   # (a tree: wider than its trunk)
						_tall.append([middle, 2.3, 0.0, Map.TALL[id]])
					else:
						_tall.append([middle, maxf(box[2], box[3]) * float(Map.SPOTS[id][2]) + 0.6, 0.0, Map.TALL[id]])
		if world.call("has_won", "m2_gate"):   # (its board, over the road)
			_tall.append([Map.SPOTS["m2_gate"][0], 2.2, 2.4, Map.TALL["m2_gate"]])
		_follow(1.0, true)

	func set_pieces(list: Array) -> void:
		pieces = list
		world.call("clear_pieces")
		_nodes.clear()
		for item in pieces:
			_nodes.append(world.call("add_piece", str(item[0]), float(item[1]), float(item[2])))
		world.call("block_pieces", pieces)
		_own_tall.clear()
		for i in pieces.size():
			var high: float = world.call("piece_height", str(pieces[i][0]))
			if high > 2.0:
				var tree := str(pieces[i][0]) in ["mango_tree", "jackfruit_tree", "coconut", "palm_tree", "banana"]
				_own_tall.append([_nodes[i].position, maxf(high * 0.5, float(VillageWorldScript.WIDTHS.get(str(pieces[i][0]), 2.0)) * 0.5), high * 0.38 if tree else 0.0, high])
		_seat_hero()

	## The first "আমি" the child has put down is the hero who walks about: it starts there.
	func _hero_index() -> int:
		for i in pieces.size():
			if str(pieces[i][0]) == "hero":
				return i
		return -1

	func _seat_hero() -> void:
		var index := _hero_index()
		if index >= 0:
			_nodes[index].visible = arranging
			if not arranging:
				world.hero.call("stand", _nodes[index].position)
				_follow(1.0, true)
		world.hero.visible = not arranging or index < 0
		world.hero.doel.visible = not arranging

	## The meadow from above, or walking about.
	func arrange(on: bool) -> void:
		if arranging == on:
			return
		end_visit()
		arranging = on
		_drag_index = -1
		selected_id = ""
		world.call("unmark")
		world.call("block_pieces", pieces)
		world.hero.call("stop")
		_seat_hero()
		if on:
			world.chunks.call("follow", Vector3(0, 0, 0), 1.0, 30.0)

	# -- The camera ------------------------------------------------------------------

	func _process(delta: float) -> void:
		if _visit and _visit.is_running():
			return
		if arranging:
			var k := 1.0 - exp(-5.0 * delta)
			_eye = _eye.lerp(ARRANGE[0], k)
			_look = _look.lerp(ARRANGE[1], k)
			stage.call("look", _eye, _look, lerpf(stage.get("_fov"), ARRANGE[2], k))
		else:
			_follow(delta)

	## Ways to look round something that stands between: [climb, how near], the gentlest first.
	const AROUND := [[0.0, 1.0], [0.16, 1.0], [-0.14, 1.0], [0.30, 1.0], [0.05, 0.74], [0.24, 0.74], [-0.14, 0.74], [0.44, 1.0], [0.05, 0.54], [0.44, 0.74], [0.30, 0.54], [-0.14, 0.54], [0.62, 1.0], [0.62, 0.74], [0.60, 0.54], [0.0, 0.38], [0.30, 0.38], [-0.20, 0.38], [0.72, 0.44], [0.10, 0.30]]
	const GENTLE := 6
	const SWINGS := [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4, 3.1]

	func _follow(delta: float, at_once: bool = false) -> void:
		var target: Vector3 = world.hero.position + Vector3(0.0, 1.15, 0.0)
		_wait -= delta
		if _wait <= 0.0 or at_once:
			_wait = 0.12
			_round = _way_round(target)
		var slow := 1.0 if at_once else 1.0 - exp(-2.6 * delta)
		_lift = lerpf(_lift, _round[0], slow)
		_close = lerpf(_close, _round[1], slow)
		_swing = lerpf(_swing, _round[2], slow)
		var k := 1.0 if at_once else 1.0 - exp(-5.5 * delta)
		_eye = _eye.lerp(_place_of(target, _low(_lift), away * _close, _swing), k)
		# It looks a little ahead of the hero, so that the village fills the picture.
		_look = _look.lerp(target + Vector3(-sin(turn + _swing), 0.12, -cos(turn + _swing)) * lerpf(1.2, 3.4, inverse_lerp(AWAY.x, AWAY.y, away * _close)), k)
		stage.call("look", _eye, _look, FOV)

	## Behind a tree or a roof it climbs, or comes nearer, or goes round, until the hero is in sight again.
	func _way_round(target: Vector3) -> Array:
		_near.clear()
		for list: Array in [_tall, _own_tall]:
			for one: Array in list:
				if Vector2((one[0] as Vector3).x - target.x, (one[0] as Vector3).z - target.z).length() < away + float(one[1]) + 1.0:
					_near.append(one)
					# (A trunk passes by while one walks; where the hero stands still it is in the way too.)
					if float(one[2]) > 0.0 and not world.hero.call("is_walking"):
						_near.append([one[0], -0.1, 0.0, one[2]])
		var least := INF
		var best: Array = _round
		# (First the gentle ways, also from the side; only then steep or close by.)
		for ways: Array in [AROUND.slice(0, GENTLE), AROUND.slice(GENTLE)]:
			for swing: float in SWINGS:
				for one: Array in ways:
					var covered := _covered(target, _place_of(target, _low(one[0]), away * float(one[1]), swing))
					if covered <= 0.0:
						return [one[0], one[1], swing]
					if covered < least:
						least = covered
						best = [one[0], one[1], swing]
		return best

	func _low(climb: float) -> float:
		return clampf(down + climb, 0.14, 1.2)

	func _place_of(target: Vector3, low: float, far: float, swing: float = 0.0) -> Vector3:
		return target + Vector3(sin(turn + swing) * cos(low), sin(low), cos(turn + swing) * cos(low)) * far

	## How many metres of the way from the hero to the eye go through the drums (see Map.SHAPE). 0: in full sight.
	func _covered(target: Vector3, eye: Vector3) -> float:
		var sum := 0.0
		var from := Vector2(target.x, target.z)
		var way := Vector2(eye.x, eye.z) - from
		var a := way.length_squared()
		for one: Array in _near:
			var off := from - Vector2((one[0] as Vector3).x, (one[0] as Vector3).z)
			var wide := float(one[1]) + 0.45
			if float(one[2]) <= 0.0 and off.length() < wide:   # (close to a wall: seen only from outside)
				if off.normalized().dot(way.normalized()) < 0.4:
					sum += wide * (1.4 - off.normalized().dot(way.normalized()))
				continue
			var b := off.dot(way)
			var root := b * b - a * (off.length_squared() - wide * wide)
			if root <= 0.0:
				continue
			root = sqrt(root)
			# The part of the way that is over this drum; how high it is there. (A little beyond the eye too.)
			var f0 := maxf(0.0, (-b - root) / a)
			var f1 := minf(1.06, (-b + root) / a)
			if f0 >= f1:
				continue
			var y0 := lerpf(target.y, eye.y, f0)
			var y1 := lerpf(target.y, eye.y, f1)
			if maxf(y0, y1) > float(one[2]) - 0.2 and minf(y0, y1) < float(one[3]) + 0.3:
				sum += (f1 - f0) * sqrt(a)
		return sum

	## Has the child turned the view?
	func is_turned() -> bool:
		return absf(turn - HOME[0]) > 0.25 or absf(down - HOME[1]) > 0.2 or absf(away - HOME[2]) > 1.6

	func reset_view() -> void:
		var back := create_tween().set_parallel()
		back.tween_property(self, "turn", HOME[0], 0.6).set_trans(Tween.TRANS_SINE)
		back.tween_property(self, "down", HOME[1], 0.6).set_trans(Tween.TRANS_SINE)
		back.tween_property(self, "away", HOME[2], 0.6).set_trans(Tween.TRANS_SINE)

	func zoom(by: float) -> void:
		away = clampf(away * by, AWAY.x, AWAY.y)

	## The camera goes to a new thing, waits while it shows itself, and comes back. then: afterwards.
	func visit(id: String, then: Callable) -> void:
		var middle: Vector3 = Map.SPOTS[id][0]
		var tall := 2.4 if id in ["m_festival", "m2_kites", "m7_kite", "m7_minaret", "m3_stars"] else 1.2
		var from := _eye
		var from_look := _look
		var side := Vector3(-2.2, 4.0 + tall * 0.6, 9.4)
		world.chunks.call("follow", middle, 1.0, 30.0)
		(world.call("spot", id) as Node3D).call("rest_deep", 0)
		_visit = create_tween()
		_visit.tween_interval(0.5)
		_visit.tween_method(func(k: float) -> void: _glide(from.lerp(middle + side, k) + Vector3(0, 7.0 * sin(PI * k), 0), from_look.lerp(middle + Vector3(0, tall, 0), k)), 0.0, 1.0, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_visit.tween_callback(func() -> void:
			world.fx.call("sparkle", middle + Vector3(0, tall + 0.6, 0.4), 30)
			AudioManager.play_coin_sound()
			world.call("poke", id))
		_visit.tween_interval(2.6)
		_visit.tween_method(func(k: float) -> void: _glide((middle + side).lerp(from, k) + Vector3(0, 7.0 * sin(PI * k), 0), (middle + Vector3(0, tall, 0)).lerp(from_look, k)), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_visit.finished.connect(then)

	func _glide(eye: Vector3, at: Vector3) -> void:
		_eye = eye
		_look = at
		stage.call("look", eye, at, FOV)

	func is_visiting() -> bool:
		return _visit != null and _visit.is_running()

	func end_visit() -> void:
		if is_visiting():
			_visit.custom_step(60.0)

	# -- Touch -----------------------------------------------------------------------

	func _piece_rect(index: int) -> Rect2:
		var node := _nodes[index]
		if not is_instance_valid(node) or not node.visible or stage.camera.is_position_behind(node.global_position):
			return Rect2()
		var id := str(pieces[index][0])
		var h: float = world.call("piece_height", id)
		var foot: Vector2 = stage.call("project", node.global_position)
		var head: Vector2 = stage.call("project", node.global_position + Vector3(0, h, 0))
		var tall := maxf(40.0, foot.y - head.y)
		var wide := clampf(tall * 0.8, 56.0, 220.0)
		return Rect2(Vector2(foot.x - wide * 0.5, head.y), Vector2(wide, tall + 12.0))

	func _hit(pos: Vector2) -> int:
		# Nearest (front) first: larger z is nearer the camera.
		var order: Array = range(pieces.size())
		order.sort_custom(func(a, b) -> bool: return float(pieces[a][2]) > float(pieces[b][2]))
		for i in order:
			if _piece_rect(int(i)).grow(8.0).has_point(pos):
				return int(i)
		return -1

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			var touch := event as InputEventScreenTouch
			if touch.pressed:
				_fingers[touch.index] = touch.position
			else:
				_fingers.erase(touch.index)
			_pinch = 0.0
			if _fingers.size() >= 2:
				_moved = true   # two fingers are never a tap
			return
		if event is InputEventScreenDrag:
			_fingers[(event as InputEventScreenDrag).index] = (event as InputEventScreenDrag).position
			if _fingers.size() >= 2 and not arranging:
				var two: Array = _fingers.values()
				var wide := (two[0] as Vector2).distance_to(two[1])
				if _pinch > 0.0 and wide > 1.0:
					zoom(_pinch / wide)
				_pinch = wide
			return
		if event is InputEventMagnifyGesture:
			zoom(1.0 / maxf(0.2, (event as InputEventMagnifyGesture).factor))
			return
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and not arranging:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom(0.9)
			elif (event as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom(1.11)
		if arranging:
			_arrange_input(event)
		else:
			_walk_input(event)

	func _walk_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var button := event as InputEventMouseButton
			accept_event()
			if button.pressed:
				if is_visiting():
					end_visit()
					_pressed = false
					return
				_press_pos = button.position
				_pressed = true
				_moved = _fingers.size() >= 2
			elif _pressed:
				_pressed = false
				if not _moved:
					tap(button.position)
		elif event is InputEventMouseMotion and _pressed and _fingers.size() < 2:
			var motion := event as InputEventMouseMotion
			if not _moved and motion.position.distance_to(_press_pos) > TAP_DISTANCE:
				_moved = true
			if _moved:
				var scale_to := 900.0 / maxf(1.0, size.y)
				turn = clampf(turn - motion.relative.x * 0.0034 * scale_to, -TURN, TURN)
				down = clampf(down + motion.relative.y * 0.0026 * scale_to, DOWN.x, DOWN.y)
			accept_event()

	## A tap while walking about.
	func tap(pos: Vector2) -> void:
		var index := _hit(pos)
		if index >= 0:
			_wiggle(index)
			world.hero.call("go_to", _before(_nodes[index].position, 0.5 * float(VillageWorldScript.WIDTHS.get(str(pieces[index][0]), 1.2)) + 0.5), _nodes[index].position)
			return
		var found: Dictionary = world.call("touched", pos)
		if found.is_empty():
			return
		var to: Vector3 = world.call("answer", found)
		touched_thing.emit(str(found["kind"]))
		if found["kind"] == "spot":
			tapped_area.emit(str(found["id"]))
		if found["kind"] == "library":
			tapped_area.emit("library")
		if found["kind"] == "ground":
			tapped_empty.emit()
			world.fx.call("ring", to, 0.7, 0.7)
		if to != Vector3.INF:
			world.hero.call("go_to", _before(to, {"spot": 2.6, "library": 2.4, "tree": 2.0, "creature": 0.9}.get(found["kind"], 0.0)), to if found["kind"] != "ground" else Vector3.INF)

	## A place before a thing, on the side one looks from: there the hero is not behind it.
	func _before(at: Vector3, far: float) -> Vector3:
		var way := _eye - at
		way.y = 0.0
		return at + way.normalized() * far

	func _wiggle(index: int) -> void:
		var node := _nodes[index]
		var wiggle := create_tween()
		wiggle.tween_property(node, "rotation:z", 0.12, 0.08)
		wiggle.tween_property(node, "rotation:z", -0.12, 0.12)
		wiggle.tween_property(node, "rotation:z", 0.0, 0.08)
		var id := str(pieces[index][0])
		if Pieces.is_letter(id):
			tapped_letter.emit(Pieces.letter_id_of(id))

	func _arrange_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var button := event as InputEventMouseButton
			if button.pressed:
				_on_press(button.position)
			else:
				_on_release(button.position)
			accept_event()
		elif event is InputEventMouseMotion and _drag_index < 0:
			# A mouse shows beforehand where the chosen thing would stand.
			if not selected_id.is_empty() and pieces.size() < max_pieces and _hit((event as InputEventMouseMotion).position) < 0:
				world.call("mark", world.call("clamp_ground", stage.call("ground_point", (event as InputEventMouseMotion).position)), world.call("piece_width", selected_id), "ok")
			else:
				world.call("unmark")
		elif event is InputEventMouseMotion and _drag_index >= 0:
			var motion := event as InputEventMouseMotion
			if motion.position.distance_to(_press_pos) > TAP_DISTANCE:
				_moved = true
			if _moved:
				var ground: Vector3 = stage.call("ground_point", motion.position)
				var p: Vector3 = world.call("clamp_ground", ground + _drag_offset)
				var node := _nodes[_drag_index]
				node.position = p + Vector3(0, 0.35, 0)
				node.set_meta("dragging", true)
				var saved: Vector2 = world.call("to_save", p)
				pieces[_drag_index][1] = saved.x
				pieces[_drag_index][2] = saved.y
				_over_bin = basket != null and basket.is_visible_in_tree() and basket.get_global_rect().grow(20.0).has_point(get_global_transform() * motion.position)
				world.call("mark", p, world.call("piece_width", str(pieces[_drag_index][0])), "away" if _over_bin else "ok")
				var full: Vector3 = node.get_meta("full", Vector3.ONE)
				node.scale = node.scale.lerp(full * (0.55 if _over_bin else 1.05), 0.35)
				# It swings a little behind the finger.
				node.rotation.z = lerpf(node.rotation.z, clampf(-motion.relative.x * 0.012, -0.16, 0.16), 0.3)
			accept_event()

	func _on_press(pos: Vector2) -> void:
		_press_pos = pos
		_moved = false
		_over_bin = false
		var index := _hit(pos)
		if index >= 0:
			_drag_index = index
			var ground: Vector3 = stage.call("ground_point", pos)
			_drag_offset = _nodes[index].position - ground
			_drag_offset.y = 0.0
			world.call("mark", _nodes[index].position, world.call("piece_width", str(pieces[index][0])), "chosen")
			return
		_drag_index = -1
		if selected_id.is_empty() or pieces.size() >= max_pieces:
			tapped_empty.emit()
			return
		var ground_at: Vector3 = stage.call("ground_point", pos)
		var saved: Vector2 = world.call("to_save", world.call("clamp_ground", ground_at))
		pieces.append([selected_id, saved.x, saved.y])
		_nodes.append(world.call("add_piece", selected_id, saved.x, saved.y, true))
		AudioManager.play_ui_sound(AudioManager.ui_click)
		# It stays under the finger until that lets go: it can still be moved.
		_fresh = true
		_drag_index = _nodes.size() - 1
		_drag_offset = _nodes[_drag_index].position - ground_at
		_drag_offset.y = 0.0
		world.call("mark", _nodes[_drag_index].position, world.call("piece_width", selected_id), "ok")
		if selected_id == "hero":
			world.hero.visible = false
		changed.emit()

	func _on_release(_pos: Vector2) -> void:
		if _drag_index < 0:
			return
		var index := _drag_index
		_drag_index = -1
		world.call("unmark")
		var fresh := _fresh
		_fresh = false
		if index >= _nodes.size() or not is_instance_valid(_nodes[index]):
			return
		var node := _nodes[index]
		if node.has_meta("dragging"):
			node.remove_meta("dragging")
		node.rotation.z = 0.0
		if fresh and not _moved:
			world.call("land", node, str(pieces[index][0]), true)
			return
		if not _moved:
			_wiggle(index)
			return
		if _over_bin:
			# Into the basket: it shrinks away.
			var away_goes := create_tween()
			away_goes.tween_property(node, "scale", Vector3.ONE * 0.02, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			away_goes.tween_callback(node.queue_free)
			_nodes.remove_at(index)
			pieces.remove_at(index)
			_over_bin = false
			world.hero.visible = _hero_index() < 0
			AudioManager.play_ui_sound(AudioManager.ui_click)
		else:
			world.call("land", node, str(pieces[index][0]), fresh)
		changed.emit()

	func set_time(kind: String) -> void:
		world.call("set_time", kind)


## One palette tile's picture.
class TileArt extends Control:
	const Pieces = preload("res://scripts/story/village_pieces.gd")
	const Art = preload("res://scripts/learning/collectible_art.gd")
	var id: String = ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if Art.has(id):
			Art.draw(self, id, size * 0.5, size.y * 0.46)
			return
		var piece_size := Pieces.get_size(id)
		var s := minf(118.0 / piece_size.x, 88.0 / piece_size.y)
		Pieces.draw_piece(self, id, Vector2(size.x * 0.5, size.y - 4.0), s, 0.0)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Rewards.grant_milestones()
	_view = VillageView.new()
	_view.name = "VillageView"
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.changed.connect(_on_view_changed)
	_view.tapped_letter.connect(_on_letter_tapped)
	_view.tapped_empty.connect(_on_empty_tapped)
	_view.tapped_area.connect(_on_area_tapped)
	add_child(_view)
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_palette = VillagePieces.get_palette()
	_build()
	_view.max_pieces = MAX_PIECES
	_view.set_pieces(_load_pieces())
	_show_page()
	_update_count()
	resized.connect(_fit)
	_fit()
	_visit_new.call_deferred()


# =============================================================================
# What stands on the screen: as little as possible
# =============================================================================

func _edge(edge_name: String) -> Control:
	var edge := Control.new()
	edge.name = edge_name
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(edge)
	return edge


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_low_left.position = Vector2(-spare.x, spare.y)
	_low_right.position = spare
	(_root.get_node("Ribbon") as Control).position.y = 8.0 - spare.y
	_tray.position.y = spare.y


func _build() -> void:
	var ribbon := Kit.ribbon("আমার গ্রাম", 560, 54)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(520, 8)
	_root.add_child(ribbon)
	_left = _edge("Left")
	_right = _edge("Right")
	_low_left = _edge("LowLeft")
	_low_right = _edge("LowRight")
	_round(_left, "Back", "cream", 100.0, "s_leave", Vector2(22, 18), _back)
	var sun := _round(_right, "Weather", "cream", 100.0, "", Vector2(1478, 18), _toggle_sky)
	_picture(sun, "sky_day", 82.0)
	_reset = _round(_low_right, "ResetView", "cream", 84.0, "", Vector2(1490, 640), func() -> void: _view.call("reset_view"))
	_picture(_reset, "camera", 60.0)
	_reset.visible = false
	var chest := _round(_low_left, "Collection", "cream", 116.0, "i_chest", Vector2(24, 730), _open_collection)
	_name_plate(chest, "সংগ্রহ")
	var pencil := _round(_low_left, "Arrange", "cream", 116.0, "", Vector2(166, 730), func() -> void: _set_arranging(true))
	_picture(pencil, "flower_bush", 84.0)
	_name_plate(pencil, "সাজাই")
	if Rewards.has_new("village"):
		KidUI.add_new_tag(pencil, Vector2(56, -18))
	_round(_low_right, "Map", "cream", 124.0, "i_map", Vector2(1454, 752), _to_map)
	_build_sky()
	_build_tray()
	_build_line()


func _round(edge: Control, button_name: String, colour: String, wide: float, sign_name: String, at: Vector2, then: Callable) -> Button:
	var button: Button = Kit.RoundButton.new().setup(colour, wide, sign_name, 0.72)
	button.name = button_name
	button.position = at
	button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		then.call())
	edge.add_child(button)
	return button


## One of our little photographs on a round button.
func _picture(button: Button, look: String, wide: float) -> void:
	var face := button.get("face") as Control
	var picture := face.get_node_or_null("Picture") as TextureRect
	if picture == null:
		picture = TextureRect.new()
		picture.name = "Picture"
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.size = Vector2(wide, wide)
		picture.position = (button.size - picture.size) * 0.5
		face.add_child(picture)
	picture.texture = CollectibleArt.picture(look)


func _name_plate(button: Button, text: String) -> void:
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 40.0
	var plate := Kit.patch("pill_cream", Vector2(wide + 12.0, 52), Vector2((button.size.x - wide) * 0.5 - 6.0, button.size.y - 22.0))
	button.add_child(plate)
	var word := Kit.label(text, 28)
	word.position = Vector2((button.size.x - wide) * 0.5, button.size.y - 23.0)
	word.size = Vector2(wide, 44)
	button.add_child(word)


## Morning, day, evening, night, clouds and rain, under the sun.
func _build_sky() -> void:
	_sky = Control.new()
	_sky.name = "TimeChips"
	_sky.visible = false
	_sky.mouse_filter = Control.MOUSE_FILTER_STOP
	_sky.position = Vector2(1268, 138)
	_sky.size = Vector2(310, 356)
	_sky.add_child(Kit.patch("panel", _sky.size + Vector2(30, 34), Vector2(-15, -12)))
	_right.add_child(_sky)
	var times: Array = TIMES.duplicate()
	if OwnThings.has_sky():                # (the sky painted in 2.14; "রাত" is the usual one again)
		times.append(["own_night", "আমার আকাশ"])
		_sky.size.y += 108.0
		(_sky.get_child(0) as Control).size.y += 108.0
	for k in times.size():
		var chip: Button = Kit.CardButton.new().setup(Vector2(126, 98), false)
		chip.name = "Time_" + str(times[k][0])
		chip.position = Vector2(20 + 142 * (k % 2), 20 + 108 * (k / 2))
		var face := chip.get("face") as Control
		var picture := TextureRect.new()
		picture.texture = CollectibleArt.picture("sky_" + str(times[k][0]).trim_prefix("own_"))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.position = Vector2(34, 2)
		picture.size = Vector2(58, 58)
		face.add_child(picture)
		var word := Kit.label(str(times[k][1]), 24 if str(times[k][1]).length() < 8 else 19)
		word.position = Vector2(0, 56)
		word.size = Vector2(126, 38)
		face.add_child(word)
		chip.pressed.connect(_set_time.bind(str(times[k][0])))
		_sky.add_child(chip)


func _toggle_sky() -> void:
	_sky.visible = not _sky.visible
	if _sky.visible:
		KidUI.pop_in(_sky)


func _set_time(kind: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_view.set_time(kind)
	_picture(_right.get_node("Weather") as Button, "sky_" + kind.trim_prefix("own_"), 82.0)
	_sky.visible = false


## One calm line about what the village gets next (no timers, no streaks); it goes by itself.
func _build_line() -> void:
	var world: String = str(Journey.current_world())
	var coming: Array = VillageWorldScript.next_milestone(int(Journey.done_count(world)), world)
	var text := "পুরো গ্রাম সেজে উঠেছে!" if coming.is_empty() else Lang.f("আরও %sটা মিশন শেষে আসবে: %s", [KidUI.bn(int(coming[1])), str(coming[0])])
	_line = _pill("NextMilestone", text, 30, 128.0)
	_line.create_tween().tween_property(_line, "modulate:a", 0.0, 0.6).set_delay(6.0)


func _pill(pill_name: String, text: String, big: int, y: float) -> Control:
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x + 60.0
	var pill := Control.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.position = Vector2(800.0 - wide * 0.5, y)
	pill.size = Vector2(wide, 60)
	pill.add_child(Kit.patch("pill_cream", pill.size + Vector2(16, 14), Vector2(-8, -5)))
	var word := Kit.label(text, big)
	word.name = pill_name
	word.size = pill.size - Vector2(0, 6)
	pill.add_child(word)
	(_root.get_node("Ribbon") as Control).get_parent().add_child(pill)
	return pill


## A thing's name for a moment, under the ribbon.
func _say(text: String) -> void:
	if is_instance_valid(_line):
		_line.queue_free()
	_line = _pill("Told", text, 32, 128.0)
	KidUI.pop_in(_line)
	_line.create_tween().tween_property(_line, "modulate:a", 0.0, 0.4).set_delay(3.2)


# =============================================================================
# Arranging
# =============================================================================

func _build_tray() -> void:
	_tray = Control.new()
	_tray.name = "Tray"
	_tray.visible = false
	_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_tray)
	var back := Kit.patch("panel", Vector2(1590, 236), Vector2(5, 676))
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	_tray.add_child(back)
	_hint = Kit.label("", 26)
	_hint.name = "Hint"
	_hint.position = Vector2(70, 692)
	_hint.size = Vector2(1130, 40)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tray.add_child(_hint)
	_count = Kit.label("", 26, Color("6E6148"))
	_count.name = "Count"
	_count.position = Vector2(1190, 692)
	_count.size = Vector2(340, 40)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tray.add_child(_count)
	_prev = _arrow("Prev", "s_leave", Vector2(38, 756), -1)
	_next = _arrow("NextPage", "s_leave", Vector2(1480, 756), 1)
	((_next.get("face") as Control).get_node("Icon") as TextureRect).flip_h = true
	_tiles_row = HBoxContainer.new()
	_tiles_row.position = Vector2(134, 732)
	_tiles_row.size = Vector2(1332, 140)
	_tiles_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_tiles_row.add_theme_constant_override("separation", 20)
	_tray.add_child(_tiles_row)
	var basket := TextureRect.new()
	basket.name = "Basket"
	basket.texture = CollectibleArt.picture("basket")
	basket.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	basket.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	basket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	basket.position = Vector2(1416, 520)
	basket.size = Vector2(150, 130)
	_tray.add_child(basket)
	_view.basket = basket
	var done: Button = Kit.PillButton.new().setup("হয়েছে", "green", Vector2(210, 84), 42, "s_check", true)
	done.name = "Done"
	done.position = Vector2(36, 578)
	done.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_set_arranging(false))
	_tray.add_child(done)


func _arrow(arrow_name: String, sign_name: String, at: Vector2, step: int) -> Button:
	var button: Button = Kit.RoundButton.new().setup("cream", 82.0, sign_name, 0.72)
	button.name = arrow_name
	button.position = at
	button.pressed.connect(_change_page.bind(step))
	_tray.add_child(button)
	return button


func _set_arranging(on: bool) -> void:
	_selected = ""
	_view.arrange(on)
	_tray.visible = on
	_low_left.visible = not on
	_low_right.visible = not on
	_sky.visible = false
	if is_instance_valid(_line):
		_line.visible = false
	if on:
		_show_page()
		_set_hint("একটা জিনিস বেছে নাও, তারপর মাঠে ছুঁয়ে বসাও")
		var tag := (_low_left.get_node("Arrange") as Control).get_node_or_null("NewTag")
		if tag:
			tag.queue_free()
	else:
		_save()


func _load_pieces() -> Array:
	var raw = SaveManager.get_setting(KEY, null)
	if raw == null:
		# First visit: a hut, a mango tree and the child's own hero.
		return [["mango_tree", 980.0, 330.0], ["hut", 1150.0, 380.0], ["hero", 860.0, 450.0]]
	var out: Array = []
	if raw is Dictionary:
		var list = (raw as Dictionary).get("pieces", [])
		if list is Array:
			for item in list:
				if item is Array and (item as Array).size() >= 3 and _is_known(str(item[0])):
					out.append([str(item[0]), float(item[1]), float(item[2])])
	return out


func _is_known(id: String) -> bool:
	if VillagePieces.is_letter(id):
		return not ListenManager.get_letter(VillagePieces.letter_id_of(id)).is_empty()
	return VillagePieces.PIECES.has(id)


func _save() -> void:
	SaveManager.set_setting(KEY, {"pieces": _view.pieces.duplicate(true)})
	SaveManager.save_now()


func _show_page() -> void:
	for child in _tiles_row.get_children():
		_tiles_row.remove_child(child)
		child.queue_free()
	var page_count := maxi(1, ceili(float(_palette.size()) / float(TILES_PER_PAGE)))
	_page = clampi(_page, 0, page_count - 1)
	for one: Array in [[_prev, _page <= 0], [_next, _page >= page_count - 1]]:
		(one[0] as Button).disabled = one[1]
		(one[0] as Button).modulate.a = 0.4 if one[1] else 1.0
	var start := _page * TILES_PER_PAGE
	for i in range(start, mini(start + TILES_PER_PAGE, _palette.size())):
		_tiles_row.add_child(_make_tile(_palette[i]))


func _make_tile(id: String) -> Button:
	var open := VillagePieces.is_open(id)
	var tile: Button = Kit.CardButton.new().setup(TILE_SIZE, id == _selected)
	tile.name = "Tile_" + id.replace(":", "_")
	tile.pressed.connect(_on_tile_pressed.bind(id))
	var face := tile.get("face") as Control
	var art := TileArt.new()
	art.id = id
	art.position = Vector2(13, 4)
	art.size = Vector2(120, 92)
	if not open:
		art.modulate = Color(0.45, 0.45, 0.42, 0.45)
	face.add_child(art)
	var caption := VillagePieces.get_name_bn(id) if open else VillagePieces.get_lock_text(id)
	var label := Kit.label(caption, 23 if open else 17, Kit.INK if open else Color("8A7F68"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", -12)
	label.position = Vector2(4, 92)
	label.size = Vector2(TILE_SIZE.x - 8.0, 44)
	face.add_child(label)
	return tile


func _change_page(step: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_page += step
	_show_page()


func _on_tile_pressed(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if not VillagePieces.is_open(id):
		_set_hint(Lang.f("এটা %s খুলবে", VillagePieces.get_lock_text(id)))
		return
	_selected = "" if _selected == id else id
	_view.selected_id = _selected
	if _selected.is_empty():
		_set_hint("একটা জিনিস বেছে নাও, তারপর মাঠে ছুঁয়ে বসাও")
	else:
		_set_hint(Lang.f("এবার মাঠে যেখানে খুশি ছুঁয়ে %s বসাও", VillagePieces.get_name_bn(id)))
	_show_page()


func _on_view_changed() -> void:
	_save()
	_update_count()
	if _view.pieces.size() >= MAX_PIECES:
		_set_hint("গ্রাম ভরে গেছে! কিছু জিনিস টেনে ঝুড়িতে ফেললে আবার বসানো যাবে")
	elif not _selected.is_empty():
		_set_hint("টেনে সরাও, ঝুড়িতে ফেললে উঠে যাবে। আরও বসাতে মাঠে ছুঁয়ে দাও")


func _on_letter_tapped(letter_id: String) -> void:
	ListenManager.play_letter_sound(letter_id, true)
	var letter: Dictionary = ListenManager.get_letter(letter_id)
	var text := "%s: %s" % [Lang.t(str(letter.get("bangla", ""))), Lang.t(VillagePieces.get_name_bn(VillagePieces.LETTER_PREFIX + letter_id))]
	if _view.arranging:
		_set_hint(text)
	else:
		_say(text)


func _on_area_tapped(id: String) -> void:
	if id == "library":                    # the child's own reading room: its door opens on the Qaida
		_say("আমাদের পাঠাগার! চলো, পড়ি।")
		await get_tree().create_timer(1.6).timeout
		if is_inside_tree() and not has_node("MyQaida"):
			var page := Control.new()
			page.name = "MyQaida"
			page.set_script(load("res://scripts/learning/my_qaida.gd"))
			add_child(page)
		return
	var step: Array = VillageStory.entry(id)
	if not step.is_empty():
		_say(str(step[2]))


func _on_empty_tapped() -> void:
	if _view.arranging and _view.pieces.size() >= MAX_PIECES:
		_set_hint("গ্রাম ভরে গেছে! কিছু জিনিস টেনে ঝুড়িতে ফেললে আবার বসানো যাবে")


func _update_count() -> void:
	_count.text = Lang.f("জিনিস: %s / %s", [KidUI.bn(_view.pieces.size()), KidUI.bn(MAX_PIECES)])


func _set_hint(text: String) -> void:
	_hint.text = text


# =============================================================================
# What is new
# =============================================================================

## What the last missions brought is visited once: the newest one; then Doel leads the way to it.
func _visit_new() -> void:
	var fresh: Array = Rewards.fresh("milestone").filter(func(id: Variant) -> bool: return _view.world.call("has_won", str(id)))
	if Rewards.has_new("milestone"):
		Rewards.mark_seen("milestone")
	if fresh.is_empty():
		_teach()
		return
	var id := str(fresh[-1])
	if is_instance_valid(_line):
		_line.visible = false
	_view.visit(id, func() -> void:
		_view.world.hero.call("guide_to", id)
		_say(str(VillageStory.entry(id)[2]))
		_teach())
	VoiceLines.play_next("village_new_area")


## The first visit: walk, touch, look round. Each is shown until the child has done it.
func _teach() -> void:
	const WORDS := ["মাটিতে চাপ দাও, হেঁটে যাব", "যা ভালো লাগে, ছুঁয়ে দেখো", "আঙুল টেনে চারপাশ দেখো"]
	var on_board := func(at: Vector3, wide: float) -> Array[Rect2]:
		var p: Vector2 = (_view.global_position + (_view.stage.call("project", at) as Vector2) - _root.global_position) / _root.scale.x
		return [Rect2(p - Vector2(wide, wide) * 0.5, Vector2(wide, wide))] as Array[Rect2]
	var hero: Node3D = _view.world.hero
	var goal := hero.position
	for way: Vector3 in [Vector3(2.4, 0, 1.0), Vector3(-2.4, 0, 1.0), Vector3(0, 0, 2.6)]:
		if _view.world.walk.call("is_land", hero.position + way):
			goal = hero.position + way
			break
	var never := 1.0e9
	var first := FirstTime.offer(_root, "way_village", [
		{"at": func() -> Array[Rect2]: return on_board.call(goal, 130.0), "seconds": never},
		{"at": func() -> Array[Rect2]: return on_board.call(hero.doel.global_position + Vector3(0, 0.3, 0), 110.0), "seconds": never},
		{"at": func() -> Array[Rect2]: return [Rect2(500, 430, 600, 120)] as Array[Rect2], "move": "swipe"}], Vector2(1372, 134))
	if first == null:
		return
	var told := func(part: int) -> void:
		if is_instance_valid(_line):
			_line.queue_free()
		_line = _pill("Told", WORDS[part], 38, 128.0)
		KidUI.pop_in(_line)
	told.call(0)
	_view.touched_thing.connect(func(kind: String) -> void:
		if not is_instance_valid(first) or first.is_queued_for_deletion() or first.part() > 1:
			return
		if first.part() == 0 or kind != "ground":
			var next: int = first.part() + 1
			first.go_on()
			told.call(next))
	first.finished.connect(func() -> void:
		if is_instance_valid(_line):
			_line.queue_free())
	_teaching = first


# =============================================================================
# Ways out
# =============================================================================

func _open_collection() -> void:
	var page := Control.new()
	page.name = "Collection"
	page.set_script(load("res://scripts/learning/collection_screen.gd"))
	add_child(page)


func _to_map() -> void:
	if map_requested.get_connections().is_empty():
		_close()
		return
	_save()
	map_requested.emit()
	queue_free()


func _back() -> void:
	if _view.arranging:
		_set_arranging(false)
	else:
		_close()


func _close() -> void:
	_save()
	VoiceLines.stop()
	closed.emit()
	queue_free()


func _process(_delta: float) -> void:
	# (Under the collection nothing of the village is drawn.)
	var covered := has_node("Collection")
	_view.visible = not covered
	_root.visible = not covered
	_view.process_mode = Node.PROCESS_MODE_DISABLED if covered else Node.PROCESS_MODE_INHERIT
	_reset.visible = _view.is_turned() and not _view.arranging
	if is_instance_valid(_teaching) and (_view.arranging or (_teaching.part() == 2 and _view.is_turned())):
		_teaching.done()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not has_node("Collection"):
		get_viewport().set_input_as_handled()
		_back()
