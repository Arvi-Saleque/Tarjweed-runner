extends Control
## GarageScreen - "আমার গ্যারেজ": the child's cars, bikes, boats and plane, one at a time on a turning floor in the
## village's shed, on the river or before the hangar (GarageRoom), with the child's own hero and Doel beside it.
##
## On the right: four tabs, a picture of every ride, its colour, wheels (or sail), sticker and the way it goes.
## A tap on a picture only shows the ride; "বেছে নিই" keeps it (then the same button starts the next level with it).
## One not open yet can be looked at and says how many stars it still needs: stars come from learning letters
## (VehicleCatalog), nothing here costs anything and nothing has a timer.

signal closed
signal play_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Pictures = preload("res://scripts/ui/garage_pictures.gd")
const GarageRoom = preload("res://scripts/ui/garage_room.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")

const TABS := {AdventureMode.CAR: ["jeep", "গাড়ি"], AdventureMode.BIKE: ["bicycle", "বাইক"], AdventureMode.BOAT: ["dingi", "নৌকা"], AdventureMode.PLANE: ["small", "বিমান"]}
const PANEL := Rect2(896, 134, 664, 738)
const CARD := Vector2(192, 146)
const SHAPE := "shader_type canvas_item;\nuniform vec4 tint : source_color = vec4(1.0);\nvoid fragment() { COLOR = vec4(tint.rgb, texture(TEXTURE, UV).a); }"

## The page to open on (set before adding to the tree).
var start_mode: String = AdventureMode.CAR

var _root: Control
var _room: Control
var _panel: Control
var _left: Control
var _right: Control
var _rows: Control           # what changes with the ride
var _tabs: Dictionary = {}   # mode -> [button, green, cream, picture]
var _cards: Dictionary = {}  # id -> CardButton
var _name: Label
var _note: Label
var _stars: Label
var _ok: Button
var _mode: String = ""
var _shown: String = ""
var _busy: float = 0.0
var _moved: float = 0.0
var _leaving: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_root = KidUI.make_screen(self, Color("BFE3F2"))
	_build()
	resized.connect(_fit)
	_set_mode(start_mode if TABS.has(start_mode) else AdventureMode.CAR, false)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


# =============================================================================
# Building
# =============================================================================

func _fit() -> void:
	KidUI.fit_root(self, _root)
	var s := _root.scale.x
	if s <= 0.0 or _mode.is_empty():
		return
	var beside := _root.position.x / s
	var above := _root.position.y / s
	_left.position = Vector2(-beside, -above)
	_right.position = Vector2(beside, -above)
	_panel.position = PANEL.position + Vector2(beside * 0.6, 0.0)
	if _room and _room.size.is_equal_approx(size) and _room.mode == _mode:
		return
	var old := _room
	_room = GarageRoom.new()
	add_child(_room)
	move_child(_room, 1)
	# The ride stands in the middle of what the page leaves free, a little to its right: the child is on the left.
	_room.setup_for(_mode, size, (_root.position.x + _panel.position.x * s) / size.x * 0.60)
	if old == null:
		return
	# From one place to the other: the new one is under, the old one fades.
	move_child(old, 2)
	old.set_process(false)
	var fade := old.create_tween()
	fade.tween_property(old, "modulate:a", 0.0, 0.22)
	fade.tween_callback(old.queue_free)


func _build() -> void:
	# A finger on the left turns the ride.
	var turn := Control.new()
	turn.name = "SpinArea"
	turn.position = Vector2(-900, -500)
	turn.size = Vector2(900 + PANEL.position.x, 1900)
	turn.gui_input.connect(_on_spin_input)
	_root.add_child(turn)
	var ribbon := Kit.ribbon("আমার গ্যারেজ", 700, 60)
	ribbon.position = Vector2(450, 8)
	_root.add_child(ribbon)
	_left = Control.new()
	_right = Control.new()
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_close)
	_left.add_child(back)
	# The stars the child has, so that a lock's number means something.
	var stars := Control.new()
	stars.name = "Stars"
	stars.position = Vector2(1390, 26)
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right.add_child(stars)
	stars.add_child(Kit.patch("pill_cream", Vector2(196, 88), Vector2(-8, -6)))
	stars.add_child(Kit.pic("star", Vector2(64, 64), Vector2(10, 5)))
	_stars = Kit.label("", 42)
	_stars.position = Vector2(74, 2)
	_stars.size = Vector2(94, 68)
	stars.add_child(_stars)

	# The ride's name, on the floor under it.
	var plate := Control.new()
	plate.name = "NamePlate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.position = Vector2(368, 812)
	_root.add_child(plate)
	plate.add_child(Kit.patch("pill_cream", Vector2(376, 88), Vector2(-8, -6)))
	_name = Kit.label("", 44)
	_name.size = Vector2(360, 70)
	plate.add_child(_name)

	_panel = Control.new()
	_panel.name = "Panel"
	_panel.size = PANEL.size
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_panel)
	_panel.add_child(Kit.patch("panel", PANEL.size + Vector2(44, 44), Vector2(-22, -14)))
	var i := 0
	for mode: String in TABS:
		_panel.add_child(_tab(mode, Vector2(26 + 155 * i, 22)))
		i += 1
	_rows = Control.new()
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_rows)
	_note = Kit.label("", 26, Color("8A5A10"))
	_note.name = "Note"
	_note.position = Vector2(20, 593)
	_note.size = Vector2(PANEL.size.x - 40, 40)
	_panel.add_child(_note)


func _tab(mode: String, at: Vector2) -> Button:
	var box := Vector2(146, 94)
	var tab: Button = Kit.PressButton.new()
	tab.name = "Tab_" + mode
	tab.size = box
	tab.position = at
	tab.set("depth", 4.0)
	var face := tab.get("face") as Control
	tab.add_child(face)
	var on := Kit.patch("tab_on", box + Vector2(20, 20), Vector2(-10, -7))
	var off := Kit.patch("row", box + Vector2(14, 12), Vector2(-7, -4))
	face.add_child(on)
	face.add_child(off)
	var sign_ := Pictures.pic(TABS[mode][0], Vector2(108, 72), Vector2(19, 6))
	var ink := ShaderMaterial.new()
	ink.shader = Shader.new()
	ink.shader.code = SHAPE
	sign_.material = ink
	face.add_child(sign_)
	tab.pressed.connect(_set_mode.bind(mode))
	_tabs[mode] = [tab, on, off, ink]
	return tab


# =============================================================================
# What is shown
# =============================================================================

func _set_mode(mode: String, with_sound: bool = true) -> void:
	if with_sound:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	if mode == _mode:
		return
	_mode = mode
	for key: String in _tabs:
		_tabs[key][1].visible = key == mode
		_tabs[key][2].visible = key != mode
		(_tabs[key][3] as ShaderMaterial).set_shader_parameter("tint", Color.WHITE if key == mode else Kit.INK)
	_shown = _selected()
	_stars.text = KidUI.bn(VehicleCatalog.total_stars())
	_fit()
	_show_ride(false)
	_build_rows()


func _is_plane() -> bool:
	return _mode == AdventureMode.PLANE


## The rides of this page. Children fly the little plane; there is no other one.
func _rides() -> Array:
	return [{"id": "small", "name": "ছোট বিমান", "stars": 0}] if _is_plane() else VehicleCatalog.get_vehicles(_mode)


func _selected() -> String:
	return "small" if _is_plane() else VehicleCatalog.get_selected(_mode)


func _is_open(id: String) -> bool:
	return _is_plane() or VehicleCatalog.is_unlocked(_mode, id)


## It is the ride the child goes with now.
func _is_kept() -> bool:
	return _shown == _selected() and AdventureMode.get_mode() == _mode


func _show_ride(change: bool = true) -> void:
	var open := _is_open(_shown)
	var look := {"plane": "small", "paint": PlaneRig.get_paint()}
	var info: Dictionary = _rides()[0]
	if not _is_plane():
		info = VehicleCatalog.get_info(_mode, _shown)
		look = info.duplicate()
		look.merge(VehicleCatalog.get_look(_mode, _shown), true)
		look["mode"] = _mode
	_room.show_ride(look, not open, change)
	_name.text = str(info.get("name", ""))
	_note.text = "" if open else Lang.f("আরও %sটা তারা পেলে খুলবে। হরফ শিখলেই তারা!", KidUI.bn(VehicleCatalog.stars_needed(_mode, _shown)))


func _build_rows() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_cards.clear()
	var rides := _rides()
	var few := rides.size() <= 3
	for i in rides.size():
		var info: Dictionary = rides[i]
		_rows.add_child(_card(info, Vector2(26 + (CARD.x + 18) * (i % 3), 134 + (CARD.y + 12) * (i / 3)) if not few else Vector2(236, 180)))
	if few:   # (the only one: a larger picture)
		(_rows.get_child(0) as Control).scale = Vector2.ONE * 1.6
		(_rows.get_child(0) as Control).position = Vector2(PANEL.size.x * 0.5 - CARD.x * 0.8, 168)
	var y := 450.0
	_word("রং", Vector2(24, y))
	var open := _is_open(_shown)
	var colors: Array = PlaneRig.PAINT_ORDER.map(func(id: String) -> Color: return _plane_color(id)) if _is_plane() else VehicleCatalog.COLORS
	var now := PlaneRig.PAINT_ORDER.find(PlaneRig.get_paint()) if _is_plane() else int(VehicleCatalog.get_look(_mode, _shown)["color_index"])
	for i in colors.size():
		var dye: Button = Kit.DyeButton.new().setup(colors[i], 66.0)
		dye.name = "Color_%d" % i
		dye.position = Vector2(92 + 79 * i, y - 4)
		var free := _is_plane() or VehicleCatalog.is_color_open(i)
		dye.call("show_state", i == now, not free)
		dye.pressed.connect(_on_color.bind(i, free))
		dye.modulate.a = 1.0 if open else 0.45
		_rows.add_child(dye)
	# Wheels or sail, sticker, way: each tap brings the next one.
	if not _is_plane():
		var look := VehicleCatalog.get_look(_mode, _shown)
		var trims: Array = VehicleCatalog.TRIMS[_mode]
		var x := 26.0
		if _mode != AdventureMode.BOAT or _shown == "sail":
			_chooser("Trim", "পাল" if _mode == AdventureMode.BOAT else "চাকা", Lang.t(str(trims[look["trim"]])).trim_suffix(" চাকা").trim_suffix(" পাল").trim_suffix(" wheels").trim_suffix(" sail"), x, open, func() -> void: _on_look("trim", (int(look["trim"]) + 1) % trims.size()))
			x += 208.0
		var next_sticker := VehicleCatalog.STICKERS[(VehicleCatalog.STICKERS.find(look["sticker"]) + 1) % VehicleCatalog.STICKERS.size()]
		_chooser("Sticker", "স্টিকার", str(VehicleCatalog.STICKER_NAMES[look["sticker"]]), x, open, func() -> void: _on_look("sticker", next_sticker))
		x += 208.0
		var places: Array = AdventureMode.get_places(_mode)
		var place := AdventureMode.get_place(_mode)
		_chooser("Way", "পথ", AdventureMode.get_place_name(place, true), x, true, func() -> void: _on_place(str(places[(places.find(place) + 1) % places.size()])))
	_build_ok()


static func _plane_color(id: String) -> Color:
	var paint: Dictionary = PlaneRig.PAINTS[id]
	return paint["body"] if id != "sky" else paint["accent"]


func _word(text: String, at: Vector2) -> void:
	var label := Kit.label(text, 40 if not Lang.is_en() else 26)      # ("Colour" is longer)
	label.position = at if not Lang.is_en() else at - Vector2(10, 0)
	label.size = Vector2(62 if not Lang.is_en() else 78, 60)
	_rows.add_child(label)


func _card(info: Dictionary, at: Vector2) -> Button:
	var id := str(info["id"])
	var open := _is_open(id)
	var card: Button = Kit.CardButton.new().setup(CARD, id == _selected())
	card.name = "Ride_" + id
	card.position = at
	(card.get("tick") as Control).scale = Vector2.ONE * 0.74
	(card.get("tick") as Control).position = Vector2(CARD.x - 48, 2)
	var face := card.get("face") as Control
	var picture := Pictures.pic(id, Vector2(CARD.x - 26, 100), Vector2(13, 4))
	face.add_child(picture)
	face.move_child(picture, 1)
	var word := Kit.label(str(info["name"]) if open else "", 25)
	word.position = Vector2(2, 100)
	word.size = Vector2(CARD.x - 4, 40)
	face.add_child(word)
	if not open:
		picture.modulate = Color(0.55, 0.58, 0.62, 0.55)
		face.add_child(Kit.pic("s_lock", Vector2(56, 56), Vector2(CARD.x - 62, 4)))
		face.get_child(-1).modulate = Kit.INK
		face.add_child(Kit.pic("star", Vector2(38, 38), Vector2(CARD.x * 0.5 - 44, 100)))
		word.text = KidUI.bn(int(info["stars"]))
		word.add_theme_font_size_override("font_size", 32)
		word.position = Vector2(22, 91)
	# The one that is being looked at has a golden rim of its own.
	var ring := Panel.new()
	ring.name = "Looked"
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.position = Vector2(-4, -3)
	ring.size = CARD + Vector2(8, 4)
	var rim := StyleBoxFlat.new()
	rim.draw_center = false
	rim.border_color = Color("E8569A")
	rim.set_border_width_all(6)
	rim.set_corner_radius_all(26)
	ring.add_theme_stylebox_override("panel", rim)
	ring.visible = id == _shown
	face.add_child(ring)
	card.pressed.connect(_on_ride.bind(id))
	_cards[id] = card
	return card


func _chooser(node_name: String, title: String, value: String, x: float, open: bool, then: Callable) -> void:
	var box := Vector2(196, 74)
	var button: Button = Kit.PressButton.new()
	button.name = node_name
	button.size = box
	button.position = Vector2(x, 526)
	button.set("depth", 4.0)
	var face := button.get("face") as Control
	button.add_child(face)
	face.add_child(Kit.patch("row", box + Vector2(14, 12), Vector2(-7, -4)))
	var small := Kit.label(title, 20, Color("8A6A2A"))
	small.position = Vector2(0, 0)
	small.size = Vector2(box.x, 26)
	face.add_child(small)
	var word := Kit.label(value, 28)
	word.position = Vector2(8, 24)
	word.size = Vector2(box.x - 16, 44)
	face.add_child(word)
	button.disabled = not open
	button.modulate.a = 1.0 if open else 0.45
	button.pressed.connect(then)
	_rows.add_child(button)


## "বেছে নিই" for another ride, "চলো" with the one that is kept, grey for one not open.
func _build_ok() -> void:
	if is_instance_valid(_ok):
		_panel.remove_child(_ok)
		_ok.queue_free()
	var kept := _is_kept()
	var open := _is_open(_shown)
	_ok = Kit.PillButton.new().setup("চলো খেলি" if kept else "বেছে নিই", "green", Vector2(440, 100), 54, "s_play" if kept else ("s_check" if open else "s_lock"), true)
	_ok.name = "Ok"
	_ok.position = Vector2((PANEL.size.x - 440.0) * 0.5, 640)
	if not open:
		_ok.modulate = Color(0.72, 0.74, 0.74)
	_ok.pressed.connect(_on_ok)
	_panel.add_child(_ok)


# =============================================================================
# Touch
# =============================================================================

func _on_spin_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_moved += absf((event as InputEventMouseMotion).relative.x)
		_room.turn((event as InputEventMouseMotion).relative.x * 0.011)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_moved = 0.0
		elif _moved < 12.0:
			_room.touch(get_local_mouse_position())


func _on_ride(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if id == _shown:
		return
	_shown = id
	_show_ride()
	_build_rows()


func _on_color(index: int, free: bool) -> void:
	if not _is_open(_shown):
		return
	if not free:
		AudioManager.play_ui_sound(AudioManager.ui_release)
		_note.text = "একটা রাজ্যের সব হরফ শিখলে সোনালি রং পাবে!"
		return
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if _is_plane():
		PlaneRig.set_paint(PlaneRig.PAINT_ORDER[index])
	else:
		VehicleCatalog.set_look(_mode, _shown, "color", index)
	_show_ride(false)
	_build_rows()


func _on_look(field: String, value: Variant) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VehicleCatalog.set_look(_mode, _shown, field, value)
	_show_ride(false)
	_build_rows()


func _on_place(place: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AdventureMode.set_place(_mode, place)
	_build_rows()


func _on_ok() -> void:
	if _leaving or _busy > 0.0:
		return
	if not _is_open(_shown):
		AudioManager.play_ui_sound(AudioManager.ui_release)
		KidUI.pop_in(_note)
		return
	if _is_kept():
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_leaving = true
		play_requested.emit()
		closed.emit()
		queue_free()
		return
	_busy = 0.6
	if not _is_plane():
		VehicleCatalog.select(_mode, _shown)
	AdventureMode.set_mode(_mode)
	SaveManager.save_now()
	AudioManager.play_ui_sound(AudioManager.ui_cheer)
	_room.cheer()
	_build_rows()


func _process(delta: float) -> void:
	_busy = maxf(0.0, _busy - delta)


func _close() -> void:
	if _leaving:
		return
	_leaving = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	KidUI.close_screen(self, func() -> void:
		closed.emit()
		queue_free())


## The phone's Back (see SceneManager).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
