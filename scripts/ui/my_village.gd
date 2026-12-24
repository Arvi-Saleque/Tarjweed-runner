extends Control
## MyVillage - "আমার গ্রাম", a living 3D toy village (VillageWorld).
##
## A village with a pond, fields and trees that grows with learning (new
## areas at 1/3/5/8/10/13/17 missions). Under it, a row of things to put in
## the village (scripts/story/village_pieces.gd): tap one, then tap the
## ground to put it there. Drag a thing to move it; drag it into the basket
## to take it away. Tapping a letter's board says its letter; tapping the
## empty ground sends the child's hero walking there. Chips switch the time
## of day (it starts at the clock's time) and rain. No winning, no losing,
## no timer. Kept in the setting "my_village": {"pieces": [[id, x, y], ...]}.

signal closed

const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const KEY := "my_village"
const MAX_PIECES := 40
const VIEW_POS := Vector2(60, 104)
const VIEW_SIZE := Vector2(1480, 560)
const TILES_PER_PAGE := 8
const TILE_SIZE := Vector2(150, 140)
const COL_SELECTED := Color("E3A41E")

var _root: Control
var _view: VillageView
var _hint: Label
var _count: Label
var _tiles_row: HBoxContainer
var _prev: Button
var _next: Button
var _palette: Array[String] = []
var _page: int = 0
var _selected: String = ""


class VillageView extends Control:
	## The village in 3D (VillageWorld in a Stage3D). Same contract as the old
	## 2D view: pieces = [[id, x, y], ...] in the saved 2D space; tap a
	## piece to hear it (letters) or see it wiggle, drag it to move it, drag
	## it into the basket to take it away, tap the ground to place the
	## selected thing (or, with nothing selected, to send the hero walking).
	const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
	const VillageWorldScript = preload("res://scripts/learning/village/village_world.gd")
	const Pieces = preload("res://scripts/story/village_pieces.gd")
	const BIN_RECT := Rect2(1340, 150, 120, 96)
	const TAP_DISTANCE := 14.0
	const GROUND_TOP := 232.0
	const GROUND_BOTTOM := 548.0

	signal changed
	signal tapped_letter(letter_id: String)
	signal tapped_empty
	signal tapped_area(id: String)

	var pieces: Array = []      # [[id, x, y], ...]
	var selected_id: String = ""
	var max_pieces: int = 40
	var stage: Control
	var world: Node
	var _nodes: Array[Node3D] = []
	var _drag_index: int = -1
	var _drag_offset := Vector3.ZERO
	var _press_pos := Vector2.ZERO
	var _moved: bool = false
	var _over_bin: bool = false
	var _fresh: bool = false    # the thing under the finger was put down just now
	var t: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		stage = Stage3DScript.new()
		stage.size = size
		stage.position = Vector2.ZERO
		add_child(stage)
		world = Node.new()
		world.set_script(VillageWorldScript)
		stage.add_child(world)
		world.call("setup", stage)
		resized.connect(func() -> void: stage.size = size)

	func set_pieces(list: Array) -> void:
		pieces = list
		world.call("clear_pieces")
		_nodes.clear()
		for item in pieces:
			_nodes.append(world.call("add_piece", str(item[0]), float(item[1]), float(item[2])))

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _piece_rect(index: int) -> Rect2:
		var node := _nodes[index]
		if not is_instance_valid(node):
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
				_over_bin = BIN_RECT.grow(20.0).has_point(motion.position)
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
		var ground_at: Vector3 = stage.call("ground_point", pos)
		if selected_id.is_empty():
			# Something the child earned (bridge, train, ducks...) does its thing.
			var area := str(world.call("hit_area", pos))
			if not area.is_empty():
				world.call("poke", area)
				tapped_area.emit(area)
				return
			world.call("walk_hero_to", ground_at)
			tapped_empty.emit()
			return
		if pieces.size() >= max_pieces:
			tapped_empty.emit()
			return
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
			var wiggle := create_tween()
			wiggle.tween_property(node, "rotation:z", 0.12, 0.08)
			wiggle.tween_property(node, "rotation:z", -0.12, 0.12)
			wiggle.tween_property(node, "rotation:z", 0.0, 0.08)
			var id := str(pieces[index][0])
			if Pieces.is_letter(id):
				tapped_letter.emit(Pieces.letter_id_of(id))
			return
		if _over_bin:
			# Into the basket: it shrinks away.
			var away := create_tween()
			away.tween_property(node, "scale", Vector3.ONE * 0.02, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			away.tween_callback(node.queue_free)
			_nodes.remove_at(index)
			pieces.remove_at(index)
			_over_bin = false
			AudioManager.play_ui_sound(AudioManager.ui_click)
		else:
			world.call("land", node, str(pieces[index][0]), fresh)
		changed.emit()

	func set_time(kind: String) -> void:
		world.call("set_time", kind)

	func _draw() -> void:
		# The basket for taking things away (2D, over the 3D).
		var bin := BIN_RECT.grow(10.0) if _over_bin else BIN_RECT
		draw_colored_polygon(PackedVector2Array([
			bin.position + Vector2(0, 18), bin.position + Vector2(bin.size.x, 18),
			bin.end - Vector2(14, 0), Vector2(bin.position.x + 14, bin.end.y),
		]), Color("C79A5E") if not _over_bin else Color("E3A41E"))
		for k in 4:
			var y := bin.position.y + 30.0 + 16.0 * float(k)
			draw_line(Vector2(bin.position.x + 6.0, y), Vector2(bin.end.x - 6.0, y), Color("8A5E36"), 3.0)
		draw_arc(bin.position + Vector2(bin.size.x * 0.5, 18), bin.size.x * 0.42, PI, TAU, 14, Color("8A5E36"), 5.0)


## One palette tile's picture.
class TileArt extends Control:
	const Pieces = preload("res://scripts/story/village_pieces.gd")
	var id: String = ""
	var t: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var piece_size := Pieces.get_size(id)
		var s := minf(118.0 / piece_size.x, 92.0 / piece_size.y)
		Pieces.draw_piece(self, id, Vector2(size.x * 0.5, size.y - 4.0), s, t)


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.06, 0.12, 0.05, 0.75))
	_palette = VillagePieces.get_palette()
	_build()
	_view.set_pieces(_load_pieces())
	_view.max_pieces = MAX_PIECES
	_show_page()
	_update_count()
	resized.connect(func(): KidUI.fit_root(self, _root))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(40, 18)
	panel.size = Vector2(1520, 864)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := KidUI.make_label("আমার গ্রাম", 42, KidUI.COL_DARK_GREEN)
	title.position = Vector2(560, 30)
	title.size = Vector2(480, 60)
	_root.add_child(title)

	var back := KidUI.make_close_button()
	back.position = Vector2(1490, 30)
	back.pressed.connect(_close)
	_root.add_child(back)

	_count = KidUI.make_label("", 26, KidUI.COL_SOFT)
	_count.position = Vector2(60, 38)
	_count.size = Vector2(360, 50)
	_root.add_child(_count)

	_view = VillageView.new()
	_view.position = VIEW_POS
	_view.size = VIEW_SIZE
	_view.clip_contents = true
	_view.name = "VillageView"
	_view.changed.connect(_on_view_changed)
	_view.tapped_letter.connect(_on_letter_tapped)
	_view.tapped_empty.connect(_on_empty_tapped)
	_view.tapped_area.connect(_on_area_tapped)
	_root.add_child(_view)
	_build_time_chips()
	_build_milestone_strip()

	_hint = KidUI.make_label("", 26, KidUI.COL_DARK_GREEN)
	_hint.position = Vector2(60, 668)
	_hint.size = Vector2(1480, 36)
	_root.add_child(_hint)

	_prev = KidUI.make_button("‹", 54, Vector2(70, 140))
	_prev.position = Vector2(60, 712)
	_prev.pressed.connect(_change_page.bind(-1))
	_root.add_child(_prev)

	_next = KidUI.make_button("›", 54, Vector2(70, 140))
	_next.position = Vector2(1470, 712)
	_next.pressed.connect(_change_page.bind(1))
	_root.add_child(_next)

	_tiles_row = HBoxContainer.new()
	_tiles_row.position = Vector2(144, 712)
	_tiles_row.size = Vector2(1312, 140)
	_tiles_row.add_theme_constant_override("separation", 16)
	_root.add_child(_tiles_row)
	_set_hint("নিচ থেকে একটা জিনিস বেছে নাও, তারপর মাঠে ছুঁয়ে বসাও। খালি মাঠে ছুঁলে তুমি সেখানে হেঁটে যাবে")


## Morning / day / evening / night / rain: the village starts at the
## clock's time; these chips let the child change it.
func _build_time_chips() -> void:
	var row := HBoxContainer.new()
	row.name = "TimeChips"
	row.position = VIEW_POS + Vector2(20, 14)
	row.add_theme_constant_override("separation", 8)
	_root.add_child(row)
	for entry: Array in [["morning", "ভোর"], ["day", "দিন"], ["evening", "বিকেল"], ["night", "রাত"], ["rain", "বৃষ্টি"]]:
		var chip := KidUI.make_button(str(entry[1]), 22, Vector2(92, 54))
		chip.name = "Time_" + str(entry[0])
		chip.pressed.connect(_set_time.bind(str(entry[0])))
		row.add_child(chip)


func _set_time(kind: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_view.set_time(kind)


## One calm line about what the village gets next (no timers, no streaks).
func _build_milestone_strip() -> void:
	var VillageWorld = load("res://scripts/learning/village/village_world.gd")
	var Journey = load("res://scripts/learning/journey.gd")
	var world: String = str(Journey.current_world())
	var next: Array = VillageWorld.next_milestone(int(Journey.done_count(world)), world)
	var text := "পুরো গ্রাম সেজে উঠেছে!" if next.is_empty() else "আরও %s টা মিশন শেষে গ্রামে আসবে: %s" % [KidUI.bn(int(next[1])), str(next[0])]
	var label := KidUI.make_label(text, 24, KidUI.COL_DARK_GREEN)
	label.name = "NextMilestone"
	label.position = Vector2(900, 40)
	label.size = Vector2(570, 44)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(label)


func _load_pieces() -> Array:
	var raw = SaveManager.get_setting(KEY, null)
	var Rewards = load("res://scripts/learning/rewards.gd")
	Rewards.call("grant_milestones")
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
		child.queue_free()
	var page_count := maxi(1, ceili(float(_palette.size()) / float(TILES_PER_PAGE)))
	_page = clampi(_page, 0, page_count - 1)
	_prev.disabled = _page <= 0
	_next.disabled = _page >= page_count - 1
	var start := _page * TILES_PER_PAGE
	for i in range(start, mini(start + TILES_PER_PAGE, _palette.size())):
		_tiles_row.add_child(_make_tile(_palette[i]))


func _make_tile(id: String) -> Button:
	var open := VillagePieces.is_open(id)
	var tile := Button.new()
	tile.custom_minimum_size = TILE_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	var border := COL_SELECTED if id == _selected else KidUI.COL_PANEL_LINE
	var bg := Color("FFFDF5") if open else Color("E4E2D8")
	var style := KidUI.make_style(bg, border, 6 if id == _selected else 2, 20)
	for state in ["normal", "hover", "pressed", "focus"]:
		tile.add_theme_stylebox_override(state, style)
	tile.pressed.connect(_on_tile_pressed.bind(id))

	var art := TileArt.new()
	art.id = id
	art.position = Vector2(15, 4)
	art.size = Vector2(120, 88)
	if not open:
		art.modulate = Color(0.45, 0.45, 0.42, 0.55)
	tile.add_child(art)

	var caption := VillagePieces.get_name_bn(id) if open else VillagePieces.get_lock_text(id)
	var label := KidUI.make_label(caption, 22 if open else 19, KidUI.COL_DARK_GREEN if open else KidUI.COL_SOFT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.position = Vector2(2, 92)
	label.size = Vector2(146, 48)
	tile.add_child(label)
	return tile


func _change_page(step: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_page += step
	_show_page()


func _on_tile_pressed(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if not VillagePieces.is_open(id):
		_set_hint("এটা %s খুলবে" % VillagePieces.get_lock_text(id))
		return
	_selected = "" if _selected == id else id
	_view.selected_id = _selected
	if _selected.is_empty():
		_set_hint("নিচ থেকে একটা জিনিস বেছে নাও, তারপর মাঠে ছুঁয়ে বসাও")
	else:
		_set_hint("এবার মাঠে যেখানে খুশি ছুঁয়ে %s বসাও" % VillagePieces.get_name_bn(id))
	_show_page()


func _on_view_changed() -> void:
	_save()
	_update_count()
	if _view.pieces.size() >= MAX_PIECES:
		_set_hint("গ্রাম ভরে গেছে! কিছু জিনিস টেনে ঝুড়িতে ফেললে আবার বসানো যাবে")
	elif not _selected.is_empty():
		_set_hint("টেনে সরাও, ঝুড়িতে ফেললে উঠে যাবে। আরও বসাতে মাঠে ছুঁয়ে দাও")


func _on_letter_tapped(letter_id: String) -> void:
	ListenManager.play_letter_sound(letter_id)
	var letter: Dictionary = ListenManager.get_letter(letter_id)
	_set_hint("%s: %s" % [str(letter.get("bangla", "")), VillagePieces.get_name_bn(VillagePieces.LETTER_PREFIX + letter_id)])


func _on_area_tapped(id: String) -> void:
	var step: Array = load("res://scripts/learning/village/village_story.gd").entry(id)
	if not step.is_empty():
		_set_hint("%s: %s" % [str(step[2]), str(step[3])])


func _on_empty_tapped() -> void:
	if _view.pieces.size() >= MAX_PIECES:
		_set_hint("গ্রাম ভরে গেছে! কিছু জিনিস টেনে ঝুড়িতে ফেললে আবার বসানো যাবে")
	elif _selected.is_empty():
		_set_hint("তুমি সেখানে হেঁটে যাচ্ছ! কিছু বসাতে চাইলে নিচ থেকে একটা জিনিস বেছে নাও")


func _update_count() -> void:
	_count.text = "জিনিস: %s / %s" % [KidUI.bn(_view.pieces.size()), KidUI.bn(MAX_PIECES)]


func _set_hint(text: String) -> void:
	_hint.text = text


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_save()
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
