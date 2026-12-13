extends Control
## MyVillage - "আমার গ্রাম", a toy box village opened from the stage map.
##
## A field under the sky with a pond. Under it, a row of things to put in the
## village (scripts/story/village_pieces.gd): tap one, then tap the field to
## put it there. Drag a thing to move it; drag it into the basket to take it
## away. Tapping a letter picture says its letter. No winning, no losing,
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
	const Pieces = preload("res://scripts/story/village_pieces.gd")
	const Art = preload("res://scripts/story/story_art.gd")
	const GROUND_TOP := 232.0
	const GROUND_BOTTOM := 548.0
	const BIN_RECT := Rect2(1340, 150, 120, 96)
	const TAP_DISTANCE := 14.0

	signal changed
	signal tapped_letter(letter_id: String)
	signal tapped_empty

	var pieces: Array = []      # [[id, x, y], ...]
	var selected_id: String = ""
	var max_pieces: int = 40
	var t: float = 0.0
	var _drag_index: int = -1
	var _drag_offset := Vector2.ZERO
	var _press_pos := Vector2.ZERO
	var _moved: bool = false
	var _over_bin: bool = false
	var _wiggle_index: int = -1
	var _wiggle_t: float = -10.0
	var _pop_index: int = -1
	var _pop_t: float = -10.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	static func scale_at(y: float) -> float:
		return lerpf(0.55, 1.0, clampf((y - GROUND_TOP) / (GROUND_BOTTOM - GROUND_TOP), 0.0, 1.0))

	func _piece_rect(index: int) -> Rect2:
		var item: Array = pieces[index]
		var base := Vector2(float(item[1]), float(item[2]))
		var s := scale_at(base.y)
		var piece_size := Pieces.get_size(str(item[0])) * s
		return Rect2(base - Vector2(piece_size.x * 0.5, piece_size.y), piece_size)

	## Indices from back (far, small y) to front.
	func _draw_order() -> Array:
		var order: Array = range(pieces.size())
		order.sort_custom(func(a, b) -> bool:
			return float(pieces[a][2]) < float(pieces[b][2]))
		return order

	func _hit(pos: Vector2) -> int:
		var order := _draw_order()
		for i in range(order.size() - 1, -1, -1):
			if _piece_rect(int(order[i])).grow(6.0).has_point(pos):
				return int(order[i])
		return -1

	func _clamp_base(pos: Vector2) -> Vector2:
		return Vector2(clampf(pos.x, 50.0, size.x - 50.0), clampf(pos.y, GROUND_TOP + 6.0, GROUND_BOTTOM))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var button := event as InputEventMouseButton
			if button.pressed:
				_on_press(button.position)
			else:
				_on_release(button.position)
			accept_event()
		elif event is InputEventMouseMotion and _drag_index >= 0:
			var motion := event as InputEventMouseMotion
			if motion.position.distance_to(_press_pos) > TAP_DISTANCE:
				_moved = true
			if _moved:
				var base := motion.position + _drag_offset
				base.x = clampf(base.x, 30.0, size.x - 30.0)
				base.y = clampf(base.y, 80.0, GROUND_BOTTOM)
				pieces[_drag_index][1] = base.x
				pieces[_drag_index][2] = base.y
				_over_bin = BIN_RECT.grow(20.0).has_point(motion.position)
			accept_event()

	func _on_press(pos: Vector2) -> void:
		_press_pos = pos
		_moved = false
		_over_bin = false
		var index := _hit(pos)
		if index >= 0:
			_drag_index = index
			_drag_offset = Vector2(float(pieces[index][1]), float(pieces[index][2])) - pos
			return
		_drag_index = -1
		if selected_id.is_empty():
			tapped_empty.emit()
			return
		if pos.y < GROUND_TOP - 30.0 or pieces.size() >= max_pieces:
			tapped_empty.emit()
			return
		var base := _clamp_base(pos)
		pieces.append([selected_id, base.x, base.y])
		_pop_index = pieces.size() - 1
		_pop_t = t
		AudioManager.play_ui_sound(AudioManager.ui_click)
		changed.emit()

	func _on_release(_pos: Vector2) -> void:
		if _drag_index < 0:
			return
		var index := _drag_index
		_drag_index = -1
		if not _moved:
			_wiggle_index = index
			_wiggle_t = t
			var id := str(pieces[index][0])
			if Pieces.is_letter(id):
				tapped_letter.emit(Pieces.letter_id_of(id))
			return
		if _over_bin:
			pieces.remove_at(index)
			_over_bin = false
			_wiggle_index = -1
			_pop_index = -1
			AudioManager.play_ui_sound(AudioManager.ui_click)
		else:
			var base := _clamp_base(Vector2(float(pieces[index][1]), float(pieces[index][2])))
			pieces[index][1] = base.x
			pieces[index][2] = base.y
		changed.emit()

	func _draw() -> void:
		# Sky, sun, clouds, far trees, field, pond, paddy.
		draw_rect(Rect2(0, 0, size.x, GROUND_TOP), Color("BFE6F5"))
		draw_rect(Rect2(0, GROUND_TOP * 0.55, size.x, GROUND_TOP * 0.45), Color("DFF3F8"))
		Art.sun(self, Vector2(1180, 70), 36.0)
		Art.cloud(self, Vector2(fposmod(220.0 + t * 8.0, size.x + 200.0) - 100.0, 70), 0.8)
		Art.cloud(self, Vector2(fposmod(900.0 + t * 5.0, size.x + 200.0) - 100.0, 110), 0.6)
		for k in 16:
			var x := 40.0 + 96.0 * float(k)
			draw_circle(Vector2(x, GROUND_TOP - 12.0), 36.0 + 8.0 * float(k % 3), Color("8DBF6A").darkened(0.06 * float(k % 2)))
		draw_rect(Rect2(0, GROUND_TOP - 4.0, size.x, size.y - GROUND_TOP + 4.0), Color("8CC85E"))
		draw_rect(Rect2(0, GROUND_TOP - 4.0, size.x, 26.0), Color("A6D477"))
		Art.ellipse(self, Vector2(230, 470), 170.0, 52.0, Color("6FB3DC"), 28)
		Art.ellipse(self, Vector2(230, 466), 150.0, 40.0, Color("8CCBEF"), 28)
		for k in 3:
			var wave_x := 150.0 + 60.0 * float(k) + 8.0 * sin(t + float(k))
			draw_arc(Vector2(wave_x, 466), 12.0, PI + 0.4, TAU - 0.4, 6, Color(1, 1, 1, 0.6), 2.0)
		for k in 9:
			var px := 760.0 + 70.0 * float(k)
			draw_line(Vector2(px, GROUND_TOP + 44.0), Vector2(px - 5.0, GROUND_TOP + 26.0), Color("5E9F3E"), 2.0)
			draw_line(Vector2(px, GROUND_TOP + 44.0), Vector2(px + 5.0, GROUND_TOP + 24.0), Color("5E9F3E"), 2.0)
		# The basket for taking things away.
		var bin := BIN_RECT.grow(10.0) if _over_bin else BIN_RECT
		draw_colored_polygon(PackedVector2Array([
			bin.position + Vector2(0, 18), bin.position + Vector2(bin.size.x, 18),
			bin.end - Vector2(14, 0), Vector2(bin.position.x + 14, bin.end.y),
		]), Color("C79A5E") if not _over_bin else Color("E3A41E"))
		for k in 4:
			var y := bin.position.y + 30.0 + 16.0 * float(k)
			draw_line(Vector2(bin.position.x + 6.0, y), Vector2(bin.end.x - 6.0, y), Color("8A5E36"), 3.0)
		draw_arc(bin.position + Vector2(bin.size.x * 0.5, 18), bin.size.x * 0.42, PI, TAU, 14, Color("8A5E36"), 5.0)
		# Pieces, far ones first.
		for raw_index in _draw_order():
			var index := int(raw_index)
			var item: Array = pieces[index]
			var base := Vector2(float(item[1]), float(item[2]))
			var s := scale_at(base.y)
			if index == _pop_index:
				var f := clampf((t - _pop_t) / 0.3, 0.0, 1.0)
				s *= lerpf(0.5, 1.0, f) + sin(f * PI) * 0.15
			if index == _wiggle_index and t - _wiggle_t < 0.6:
				base.x += sin((t - _wiggle_t) * 40.0) * 6.0 * (1.0 - (t - _wiggle_t) / 0.6)
			if index == _drag_index and _moved:
				Art.ellipse(self, Vector2(base.x, minf(base.y, GROUND_BOTTOM)) + Vector2(0, 4), 40.0 * s, 10.0 * s, Color(0, 0, 0, 0.18))
				base.y -= 10.0
			else:
				Art.ellipse(self, base + Vector2(0, 2), 36.0 * s, 8.0 * s, Color(0, 0, 0, 0.12))
			Pieces.draw_piece(self, str(item[0]), base, s, t + float(index))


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
	_view.pieces = _load_pieces()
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

	var back := KidUI.make_button("ফিরে যাও", 26, Vector2(190, 62))
	back.position = Vector2(70, 32)
	back.pressed.connect(_close)
	_root.add_child(back)

	_count = KidUI.make_label("", 22, KidUI.COL_SOFT)
	_count.position = Vector2(1160, 38)
	_count.size = Vector2(360, 50)
	_root.add_child(_count)

	_view = VillageView.new()
	_view.position = VIEW_POS
	_view.size = VIEW_SIZE
	_view.clip_contents = true
	_view.changed.connect(_on_view_changed)
	_view.tapped_letter.connect(_on_letter_tapped)
	_view.tapped_empty.connect(_on_empty_tapped)
	_root.add_child(_view)

	_hint = KidUI.make_label("", 22, KidUI.COL_DARK_GREEN)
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
	_set_hint("নিচ থেকে একটা জিনিস বেছে নাও, তারপর মাঠে ছুঁয়ে বসাও")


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
	art.position = Vector2(10, 4)
	art.size = Vector2(130, 96)
	if not open:
		art.modulate = Color(0.45, 0.45, 0.42, 0.55)
	tile.add_child(art)

	var caption := VillagePieces.get_name_bn(id) if open else VillagePieces.get_lock_text(id)
	var label := KidUI.make_label(caption, 17 if open else 18, KidUI.COL_DARK_GREEN if open else KidUI.COL_SOFT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.position = Vector2(4, 98)
	label.size = Vector2(142, 40)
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


func _on_empty_tapped() -> void:
	if _view.pieces.size() >= MAX_PIECES:
		_set_hint("গ্রাম ভরে গেছে! কিছু জিনিস টেনে ঝুড়িতে ফেললে আবার বসানো যাবে")
	elif _selected.is_empty():
		_set_hint("আগে নিচ থেকে একটা জিনিস বেছে নাও")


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
