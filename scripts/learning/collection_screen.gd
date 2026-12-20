extends Control
## CollectionScreen - "আমার সংগ্রহ": a wooden cabinet of everything the
## child has earned by learning. Top shelves: one thing from every mission
## (a bamboo stick from the bridge, a letter from the market, a gem ...);
## one not earned yet shows as a soft shadow with its mission's number.
## Then the golden stars of letters that were hard and became easy. At the
## bottom, "অক্ষর বন্ধুরা": all 28 letters, each with up to three leaves
## for how well the child knows it (no colours that judge, no numbers).
## Tapping a letter says it.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")

const LEAVES := {"new": 0, "learning": 1, "weak": 1, "good": 2, "mastered": 3}


class ItemArt extends Control:
	var look: String = ""
	var got: bool = true
	var letter: String = ""
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, -10)
		draw_circle(c, size.x * 0.44, Color(1, 1, 1, 0.55 if got else 0.25))
		if got:
			CollectibleArt.draw(self, look, c, size.x * 0.32, t, letter)
		else:
			CollectibleArt.draw(self, look, c, size.x * 0.32, 0.0, "")
			draw_circle(c, size.x * 0.44, Color(0.45, 0.42, 0.38, 0.75))


class LeafRow extends Control:
	var leaves: int = 0
	func _draw() -> void:
		for i in 3:
			var c := Vector2(14 + 22 * i, 10)
			var color := Color("4E9A3A") if i < leaves else Color(0.6, 0.6, 0.55, 0.35)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(0, -8), c + Vector2(8, 0), c + Vector2(0, 8)]), color)


var _root: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.85))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	Rewards.mark_seen("collect")
	KidUI.open_screen(self, _root)


func _build() -> void:
	var board := KidUI.make_board(Vector2(1520, 820))
	board.position = Vector2(40, 50)
	_root.add_child(board)
	var ribbon := KidUI.make_ribbon("আমার সংগ্রহ", 560, KidUI.COL_FUN.darkened(0.08), 44)
	ribbon.position = Vector2(520, 6)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(80.0)
	close.position = Vector2(1490, 20)
	close.pressed.connect(_close)
	_root.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(90, 130)
	scroll.size = Vector2(1420, 460)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(scroll)
	var items := GridContainer.new()
	items.columns = 10
	items.add_theme_constant_override("h_separation", 6)
	items.add_theme_constant_override("v_separation", 4)
	scroll.add_child(items)
	for id in Rewards.collection_ids():
		var got := Rewards.has(id)
		var cell := VBoxContainer.new()
		cell.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.custom_minimum_size = Vector2(136, 220)
		var art := ItemArt.new()
		art.look = Rewards.look_of(id)
		art.got = got
		if id.begins_with(Rewards.STAR_PREFIX):
			art.letter = str(ListenManager.get_letter(id.substr(Rewards.STAR_PREFIX.length())).get("letter", ""))
		art.custom_minimum_size = Vector2(130, 130)
		cell.add_child(art)
		var caption := Rewards.name_of(id)
		if not got and id.begins_with("c_"):
			caption = "মিশন %s" % KidUI.bn(Curriculum.mission_index(id.substr(2)) + 1)
		var label := KidUI.make_label(caption, 18, Color("FFF7DE") if got else Color(1, 1, 1, 0.55))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(136, 0)
		cell.add_child(label)
		if Rewards.is_new(id):
			KidUI.add_new_tag(art, Vector2(70, -6))
		items.add_child(cell)

	# The 28 letter friends with their leaves.
	var shelf := PanelContainer.new()
	shelf.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.95), KidUI.COL_PANEL_LINE, 4, 26, 10))
	shelf.position = Vector2(90, 600)
	shelf.custom_minimum_size = Vector2(1420, 240)
	_root.add_child(shelf)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	shelf.add_child(box)
	box.add_child(KidUI.make_label("অক্ষর বন্ধুরা (পাতা মানে কতটা চেনো)", 24, KidUI.COL_DARK_GREEN))
	var grid := GridContainer.new()
	grid.columns = 14
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for letter: Dictionary in ListenManager.get_all_letters():
		var letter_id := str(letter["id"])
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(88, 66)
		for style_name in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var tile := KidUI.make_letter_tile(str(letter["letter"]), Vector2(88, 66), 40)
		button.add_child(tile)
		button.pressed.connect(func() -> void: ListenManager.play_letter_sound(letter_id))
		cell.add_child(button)
		var leaves := LeafRow.new()
		leaves.leaves = int(LEAVES.get(Mastery.state(letter_id), 0))
		leaves.custom_minimum_size = Vector2(88, 20)
		cell.add_child(leaves)
		grid.add_child(cell)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
