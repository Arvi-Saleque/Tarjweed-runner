extends Control
## GarageScreen - "আমার গ্যারেজ": where the child picks and paints the
## vehicle for the car, bike and boat modes.
##
##   top:    the ribbon, three big tabs (গাড়ি / বাইক / নৌকা), red ✕
##   left:   the chosen vehicle, turning slowly on a little stand (3D)
##   right:  the vehicles of this mode (a locked one shows the stars it
##           needs), colour dots, wheels or sail, sticker, the place
##   bottom right: a big green "▶ খেলো" that starts the next level with it
##
## Every vehicle drives the same way; a new one is only a new look, opened
## by stars from learning letters (VehicleCatalog). Nothing here costs coins
## and nothing has a timer.

signal closed
signal play_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const VillageBackdropScript = preload("res://scripts/ui/village_backdrop.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")

const TABS: Array[String] = [AdventureMode.CAR, AdventureMode.BIKE, AdventureMode.BOAT]
const PREVIEW_RECT := Rect2(60, 262, 800, 500)
const RIGHT_X := 910.0

## The mode to open on (set before adding to the tree).
var start_mode: String = AdventureMode.CAR

var _root: Control
var _mode: String = AdventureMode.CAR
var _shown: String = ""
var _tabs: Dictionary = {}
var _rows: Control
var _viewport: SubViewport
var _viewport_box: SubViewportContainer
var _turntable: Node3D
var _stand: MeshInstance3D
var _vehicle: Node3D
var _name_label: Label
var _lock_label: Label
var _stars_label: Label


func _ready() -> void:
	var backdrop := Control.new()
	backdrop.set_script(VillageBackdropScript)
	backdrop.set("calm", true)
	_root = KidUI.make_screen(self, Color(0.04, 0.10, 0.14, 0.30))
	add_child(backdrop)
	move_child(backdrop, 0)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))

	var ribbon := KidUI.make_ribbon("আমার গ্যারেজ", 600, Color("2E6FA8"), 48)
	ribbon.position = Vector2(500, 26)
	_root.add_child(ribbon)

	var close := KidUI.make_close_button(84.0)
	close.position = Vector2(1480, 30)
	close.pressed.connect(_close)
	_root.add_child(close)

	# The stars the child has, so a lock's "★ ১০" means something.
	var stars := PanelContainer.new()
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stars.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.97, 0.86, 0.95), KidUI.COL_GOLD, 4, 26, 12))
	_stars_label = KidUI.make_label("", 32, KidUI.COL_DARK_GREEN)
	stars.add_child(_stars_label)
	stars.position = Vector2(60, 40)
	_root.add_child(stars)

	for i in TABS.size():
		var tab := _make_tab(TABS[i])
		tab.position = Vector2(60.0 + 272.0 * float(i), 150)
		tab.pressed.connect(_set_mode.bind(TABS[i]))
		_root.add_child(tab)
		_tabs[TABS[i]] = tab

	_build_preview()

	_rows = Control.new()
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_rows)

	var play := KidUI.make_glossy_button("▶  খেলো", 46, Vector2(460, 86), KidUI.COL_BUTTON)
	play.position = Vector2(1080, 804)
	play.pressed.connect(_on_play)
	_root.add_child(play)
	KidUI.breathe(play, 0.03, 1.8)

	_set_mode(start_mode if TABS.has(start_mode) else AdventureMode.CAR, false)
	KidUI.open_screen(self, _root)


func _process(delta: float) -> void:
	if _turntable:
		_turntable.rotation.y += delta * 0.55


# =============================================================================
# Building
# =============================================================================

func _make_tab(mode: String) -> Button:
	var color: Color = AdventureMode.MODE_COLORS.get(mode, KidUI.COL_BUTTON)
	var tab := KidUI.make_button("", 34, Vector2(256, 96), color)
	var icon := Control.new()
	icon.set_script(ModeIconScript)
	icon.set("kind", mode)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(10, 6)
	icon.size = Vector2(84, 84)
	tab.add_child(icon)
	var label := KidUI.make_label(AdventureMode.get_mode_name(mode), 38, Color.WHITE)
	label.add_theme_color_override("font_outline_color", color.darkened(0.45))
	label.add_theme_constant_override("outline_size", 6)
	label.position = Vector2(96, 14)
	label.size = Vector2(150, 64)
	tab.add_child(label)
	return tab


func _build_preview() -> void:
	var frame := Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = PREVIEW_RECT.position - Vector2(8, 8)
	frame.size = PREVIEW_RECT.size + Vector2(16, 16)
	var frame_style := KidUI.make_style(Color("FFF6DE"), KidUI.COL_WOOD, 8, 30, 0)
	frame_style.shadow_color = Color(0, 0, 0, 0.25)
	frame_style.shadow_size = 10
	frame_style.shadow_offset = Vector2(0, 5)
	frame.add_theme_stylebox_override("panel", frame_style)
	_root.add_child(frame)

	_viewport_box = SubViewportContainer.new()
	_viewport_box.stretch = true
	_viewport_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport_box.position = PREVIEW_RECT.position
	_viewport_box.size = PREVIEW_RECT.size
	_root.add_child(_viewport_box)
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.size = Vector2i(PREVIEW_RECT.size)
	_viewport_box.add_child(_viewport)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("BFD9E8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.92, 0.92, 0.96)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	_viewport.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	_viewport.add_child(sun)
	var camera := Camera3D.new()
	camera.fov = 34
	camera.position = Vector3(0, 2.1, 5.6)
	_viewport.add_child(camera)
	camera.look_at(Vector3(0, 0.55, 0))

	_turntable = Node3D.new()
	_turntable.rotation.y = deg_to_rad(-30)
	_viewport.add_child(_turntable)
	_stand = MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 2.1
	disc.bottom_radius = 2.2
	disc.height = 0.16
	disc.radial_segments = 48
	_stand.mesh = disc
	_stand.position.y = -0.08
	_turntable.add_child(_stand)

	# Corner frame on top, so the 3D picture looks set into the board.
	var border := Panel.new()
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.position = PREVIEW_RECT.position - Vector2(8, 8)
	border.size = PREVIEW_RECT.size + Vector2(16, 16)
	var border_style := KidUI.make_style(Color(0, 0, 0, 0), KidUI.COL_WOOD, 10, 30, 0)
	border_style.draw_center = false
	border.add_theme_stylebox_override("panel", border_style)
	_root.add_child(border)

	_name_label = KidUI.make_label("", 40, KidUI.COL_DARK_GREEN)
	_name_label.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.9))
	_name_label.add_theme_constant_override("outline_size", 8)
	_name_label.position = Vector2(PREVIEW_RECT.position.x, PREVIEW_RECT.end.y + 14)
	_name_label.size = Vector2(PREVIEW_RECT.size.x, 56)
	_root.add_child(_name_label)

	_lock_label = KidUI.make_label("", 32, Color("7A4A00"))
	_lock_label.position = Vector2(PREVIEW_RECT.position.x + 60, PREVIEW_RECT.position.y + 20)
	_lock_label.size = Vector2(PREVIEW_RECT.size.x - 120, 56)
	_lock_label.add_theme_color_override("font_outline_color", Color("FFF3C8"))
	_lock_label.add_theme_constant_override("outline_size", 10)
	_root.add_child(_lock_label)


# =============================================================================
# State
# =============================================================================

func _set_mode(mode: String, with_sound: bool = true) -> void:
	if with_sound:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_mode = mode
	for key: String in _tabs:
		var tab := _tabs[key] as Button
		tab.scale = Vector2(1.06, 1.06) if key == mode else Vector2.ONE
		tab.modulate = Color.WHITE if key == mode else Color(1, 1, 1, 0.72)
		tab.pivot_offset = tab.size * 0.5
	_shown = VehicleCatalog.get_selected(mode)
	_stars_label.text = "★ %s" % KidUI.bn(VehicleCatalog.total_stars())
	_refresh()


func _refresh() -> void:
	_rebuild_rows()
	_rebuild_vehicle()


func _rebuild_vehicle() -> void:
	if _vehicle and is_instance_valid(_vehicle):
		_vehicle.queue_free()
	var info := VehicleCatalog.get_info(_mode, _shown).duplicate()
	info.merge(VehicleCatalog.get_look(_mode, _shown), true)
	info["mode"] = _mode
	_vehicle = VehicleBuilder.build(info)
	var scale_value: float = {"car": 1.0, "bike": 1.25, "boat": 0.95}.get(_mode, 1.0)
	_vehicle.scale = Vector3.ONE * scale_value
	_turntable.add_child(_vehicle)
	var stand_mat := StandardMaterial3D.new()
	stand_mat.albedo_color = Color("2F7FA3") if _mode == AdventureMode.BOAT else Color("6E8A4C")
	_stand.position.y = -0.30 if _mode == AdventureMode.BOAT else -0.08
	stand_mat.roughness = 0.8
	_stand.material_override = stand_mat
	var locked := not VehicleCatalog.is_unlocked(_mode, _shown)
	_viewport_box.modulate = Color(0.62, 0.62, 0.68) if locked else Color.WHITE
	_name_label.text = str(info.get("name", ""))
	if locked:
		_lock_label.text = "আরও ★ %s টা তারা পেলে খুলবে" % KidUI.bn(VehicleCatalog.stars_needed(_mode, _shown))
	else:
		_lock_label.text = ""


func _rebuild_rows() -> void:
	for child in _rows.get_children():
		child.queue_free()
	var unlocked := VehicleCatalog.is_unlocked(_mode, _shown)
	var look := VehicleCatalog.get_look(_mode, _shown)
	var y := 146.0

	# Vehicles.
	_heading(AdventureMode.get_mode_name(_mode) + " বাছো", y)
	var vehicles: Array = VehicleCatalog.get_vehicles(_mode)
	var tile_w := (630.0 - 12.0 * float(vehicles.size() - 1)) / float(vehicles.size())
	for i in vehicles.size():
		var info: Dictionary = vehicles[i]
		var id := str(info["id"])
		var open := VehicleCatalog.is_unlocked(_mode, id)
		var tile := _vehicle_tile(info, open, Vector2(tile_w, 116))
		tile.position = Vector2(RIGHT_X + (tile_w + 12.0) * float(i), y + 40)
		tile.pressed.connect(_on_vehicle.bind(id))
		_rows.add_child(tile)
		if id == _shown:
			_ring(tile)
	y += 172.0

	# Colour.
	_heading("রং", y)
	for i in VehicleCatalog.COLORS.size():
		var dot := KidUI.make_button("", 20, Vector2(78, 78), VehicleCatalog.COLORS[i])
		KidUI.apply_candy_style(dot, VehicleCatalog.COLORS[i], 39)
		dot.position = Vector2(RIGHT_X + 92.0 * float(i), y + 40)
		dot.pressed.connect(_on_look.bind("color", i))
		_rows.add_child(dot)
		if int(look["color_index"]) == i:
			_ring(dot)
		_dim_if(dot, unlocked)
	y += 132.0

	# Trim: wheels or sail.
	var trims: Array = VehicleCatalog.TRIMS.get(_mode, [])
	_heading("পাল" if _mode == AdventureMode.BOAT else "চাকা", y)
	for i in trims.size():
		var trim := KidUI.make_button(str(trims[i]), 26, Vector2(200, 64), Color("6E7F8C"))
		trim.position = Vector2(RIGHT_X + 214.0 * float(i), y + 40)
		trim.pressed.connect(_on_look.bind("trim", i))
		_rows.add_child(trim)
		if int(look["trim"]) == i:
			_ring(trim)
		_dim_if(trim, unlocked)
	y += 116.0

	# Sticker.
	_heading("স্টিকার", y)
	for i in VehicleCatalog.STICKERS.size():
		var key := VehicleCatalog.STICKERS[i]
		var sticker := KidUI.make_button(str(VehicleCatalog.STICKER_NAMES.get(key, key)), 24, Vector2(116, 64), Color("C2783A"))
		sticker.position = Vector2(RIGHT_X + 128.0 * float(i), y + 40)
		sticker.pressed.connect(_on_look.bind("sticker", key))
		_rows.add_child(sticker)
		if str(look["sticker"]) == key:
			_ring(sticker)
		_dim_if(sticker, unlocked)
	y += 116.0

	# Place.
	_heading("কোথায় যাবে", y)
	var places: Array = AdventureMode.get_places(_mode)
	var place_now := AdventureMode.get_place(_mode)
	for i in places.size():
		var place := str(places[i])
		var chip := KidUI.make_button(AdventureMode.get_place_name(place, true), 28, Vector2(306, 64), Color("3F8F5A"))
		chip.position = Vector2(RIGHT_X + 322.0 * float(i), y + 40)
		chip.pressed.connect(_on_place.bind(place))
		_rows.add_child(chip)
		if place == place_now:
			_ring(chip)


func _heading(text: String, y: float) -> void:
	var label := KidUI.make_label(text, 30, Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_outline_color", Color("1E3A22"))
	label.add_theme_constant_override("outline_size", 10)
	label.position = Vector2(RIGHT_X + 4, y - 8)
	label.size = Vector2(600, 38)
	_rows.add_child(label)


func _vehicle_tile(info: Dictionary, open: bool, tile_size: Vector2) -> Button:
	var color: Color = VehicleCatalog.COLORS[int(info.get("color", 0))]
	var bg := Color("FFF8E6") if open else Color("C9C6BC")
	var tile := KidUI.make_button("", 20, tile_size, bg)
	var icon := Control.new()
	icon.set_script(ModeIconScript)
	icon.set("kind", _mode)
	icon.set("tint", color if open else Color("8E8C86"))
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2((tile_size.x - 70.0) * 0.5, 4)
	icon.size = Vector2(70, 70)
	tile.add_child(icon)
	var text := str(info.get("name", "")) if open else "★ %s" % KidUI.bn(int(info.get("stars", 0)))
	var label := KidUI.make_label(text, 20, KidUI.COL_DARK_GREEN if open else Color("5A4A2A"))
	label.position = Vector2(2, 74)
	label.size = Vector2(tile_size.x - 4, 36)
	label.clip_text = true
	tile.add_child(label)
	if not open:
		var lock := Control.new()
		lock.set_script(MapIconScript)
		lock.set("kind", "lock")
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.position = Vector2(tile_size.x - 40, 2)
		lock.size = Vector2(36, 36)
		tile.add_child(lock)
	return tile


func _ring(control: Control) -> void:
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.position = Vector2(-7, -7)
	ring.size = control.size + Vector2(14, 14)
	var style := KidUI.make_style(Color(0, 0, 0, 0), Color("FFD54A"), 6, int(minf(control.size.x, control.size.y) * 0.5 + 7.0), 0)
	style.draw_center = false
	ring.add_theme_stylebox_override("panel", style)
	control.add_child(ring)


func _dim_if(button: Button, unlocked: bool) -> void:
	if not unlocked:
		button.modulate = Color(1, 1, 1, 0.4)
		button.disabled = true


# =============================================================================
# Input
# =============================================================================

func _on_vehicle(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_shown = id
	if VehicleCatalog.is_unlocked(_mode, id):
		VehicleCatalog.select(_mode, id)
		AdventureMode.set_mode(_mode)
	_refresh()


func _on_look(field: String, value: Variant) -> void:
	if not VehicleCatalog.is_unlocked(_mode, _shown):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VehicleCatalog.set_look(_mode, _shown, field, value)
	_refresh()


func _on_place(place: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AdventureMode.set_place(_mode, place)
	_rebuild_rows()


func _on_play() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AdventureMode.set_mode(_mode)
	if VehicleCatalog.is_unlocked(_mode, _shown):
		VehicleCatalog.select(_mode, _shown)
	play_requested.emit()
	closed.emit()
	queue_free()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	KidUI.close_screen(self, func() -> void:
		closed.emit()
		queue_free())
