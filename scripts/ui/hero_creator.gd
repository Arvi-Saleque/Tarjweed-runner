extends Control
## HeroCreator - "তোমার হিরো বানাও" (make your hero).
##
## The child picks ছেলে / মেয়ে, one of three outfits, one of four colours,
## and a grown-up may type a name. A turning 3D preview shows the real
## runner model in the chosen clothes. "ঠিক আছে" saves it (HeroProfile)
## and the runner wears it from the next run. Opens by itself the first
## time the map opens, and from the map's "আমার হিরো" button.

signal done

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Festival = preload("res://scripts/family/festival.gd")

const PREVIEW_RECT := Rect2(Vector2(90, 120), Vector2(560, 690))

var _root: Control
var _outfit: String = PlayerOutfits.DEFAULT_OUTFIT
var _color: int = 0
var _boy_button: Button
var _girl_button: Button
var _outfit_box: HBoxContainer
var _color_box: HBoxContainer
var _name_edit: LineEdit
var _viewport: SubViewport
var _model_holder: Node3D
var _model: Node3D
var _time: float = 0.0
var _first_time: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var profile := HeroProfile.get_profile()
	_first_time = not bool(profile.get("created", false))
	_outfit = str(profile.get("outfit", PlayerOutfits.DEFAULT_OUTFIT))
	_color = int(profile.get("color", 0))
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.8))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_build()
	_name_edit.text = str(profile.get("name", ""))
	_refresh()


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(50, 24)
	panel.size = Vector2(1500, 852)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := KidUI.make_label("তোমার হিরো বানাও", 46, KidUI.COL_DARK_GREEN)
	title.position = Vector2(500, 40)
	title.size = Vector2(600, 64)
	_root.add_child(title)

	_build_preview()

	var x := 720.0
	var y := 130.0
	_root.add_child(_row_label("কে খেলবে?", Vector2(x, y)))
	_boy_button = KidUI.make_button("ছেলে", 32, Vector2(220, 84))
	_boy_button.position = Vector2(x, y + 50)
	_boy_button.pressed.connect(_pick_gender.bind(false))
	_root.add_child(_boy_button)
	_girl_button = KidUI.make_button("মেয়ে", 32, Vector2(220, 84))
	_girl_button.position = Vector2(x + 240, y + 50)
	_girl_button.pressed.connect(_pick_gender.bind(true))
	_root.add_child(_girl_button)

	y += 160.0
	_root.add_child(_row_label("পোশাক", Vector2(x, y)))
	_outfit_box = HBoxContainer.new()
	_outfit_box.position = Vector2(x, y + 50)
	_outfit_box.add_theme_constant_override("separation", 14)
	_root.add_child(_outfit_box)

	y += 160.0
	_root.add_child(_row_label("রং", Vector2(x, y)))
	_color_box = HBoxContainer.new()
	_color_box.position = Vector2(x, y + 50)
	_color_box.add_theme_constant_override("separation", 14)
	_root.add_child(_color_box)

	y += 160.0
	_root.add_child(_row_label("নাম (বড়রা লিখে দাও, না দিলেও চলবে)", Vector2(x, y)))
	_name_edit = LineEdit.new()
	_name_edit.position = Vector2(x, y + 50)
	_name_edit.size = Vector2(440, 76)
	_name_edit.max_length = HeroProfile.MAX_NAME_LENGTH
	_name_edit.placeholder_text = "যেমন: আয়েশা"
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UITheme.font_bangla:
		_name_edit.add_theme_font_override("font", UITheme.font_bangla)
	_name_edit.add_theme_font_size_override("font_size", 34)
	_name_edit.add_theme_color_override("font_color", KidUI.COL_DARK_GREEN)
	_name_edit.add_theme_stylebox_override("normal", KidUI.make_style(Color.WHITE, KidUI.COL_PANEL_LINE, 3, 18))
	_name_edit.add_theme_stylebox_override("focus", KidUI.make_style(Color.WHITE, KidUI.COL_GOLD, 4, 18))
	_name_edit.text_submitted.connect(func(_text: String): _name_edit.release_focus())
	_root.add_child(_name_edit)

	var ok := KidUI.make_button("ঠিক আছে", 38, Vector2(300, 100))
	ok.position = Vector2(1200, 730)
	ok.pressed.connect(_save)
	_root.add_child(ok)

	if not _first_time:
		var cancel := KidUI.make_close_button()
		cancel.position = Vector2(1490, 30)
		cancel.pressed.connect(_close)
		_root.add_child(cancel)


func _row_label(text: String, pos: Vector2) -> Label:
	var label := KidUI.make_label(text, 28, KidUI.COL_SOFT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.position = pos
	label.size = Vector2(760, 44)
	return label


# =============================================================================
# 3D preview
# =============================================================================

func _build_preview() -> void:
	var frame := Panel.new()
	frame.position = PREVIEW_RECT.position - Vector2(8, 8)
	frame.size = PREVIEW_RECT.size + Vector2(16, 16)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_style := KidUI.make_style(Color("DFF3F8"), KidUI.COL_PANEL_LINE, 4, 28)
	frame.add_theme_stylebox_override("panel", frame_style)
	_root.add_child(frame)

	var container := SubViewportContainer.new()
	container.position = PREVIEW_RECT.position
	container.size = PREVIEW_RECT.size
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(container)

	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	container.add_child(_viewport)

	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.85, 0.82)
	env.ambient_light_energy = 0.7
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	_viewport.add_child(world_env)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 30, 0)
	light.light_energy = 1.2
	_viewport.add_child(light)

	var camera := Camera3D.new()
	camera.fov = 38.0
	camera.position = Vector3(0.0, 1.75, 7.2)
	_viewport.add_child(camera)
	camera.look_at(Vector3(0.0, 1.55, 0.0))

	# Round grass patch to stand on.
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.6
	disc.bottom_radius = 1.6
	disc.height = 0.1
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color("7CC051")
	disc.material = grass
	ground.mesh = disc
	ground.position = Vector3(0, -0.05, 0)
	_viewport.add_child(ground)

	_model_holder = Node3D.new()
	_viewport.add_child(_model_holder)


func _rebuild_model() -> void:
	if _model:
		_model.queue_free()
		_model = null
	var profile: Dictionary = ThemeRegistry.NATURE_PLAYER_VARIANTS.get(_outfit, {})
	var scene_path := str(profile.get("base_scene_path", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	_model = packed.instantiate() as Node3D
	if _model == null:
		return
	_model_holder.add_child(_model)
	PlayerOutfits.apply(_model, _outfit, _color)
	var anim_player := _find_anim_player(_model)
	if anim_player:
		for anim_name in anim_player.get_animation_list():
			if str(anim_name).ends_with("Idle"):
				var anim := anim_player.get_animation(anim_name)
				if anim:
					anim.loop_mode = Animation.LOOP_LINEAR
				anim_player.play(anim_name)
				break


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found:
			return found
	return null


func _process(delta: float) -> void:
	_time += delta
	if _model_holder:
		_model_holder.rotation.y = sin(_time * 0.7) * 0.7


# =============================================================================
# Choices
# =============================================================================

func _refresh() -> void:
	var girl := PlayerOutfits.is_girl_outfit(_outfit)
	_set_selected(_boy_button, not girl)
	_set_selected(_girl_button, girl)

	for child in _outfit_box.get_children():
		child.queue_free()
	var outfits := PlayerOutfits.GIRL_OUTFITS if girl else PlayerOutfits.BOY_OUTFITS
	for outfit_id in outfits:
		var button := KidUI.make_button(str(PlayerOutfits.OUTFIT_TITLES_BN.get(outfit_id, outfit_id)), 24, Vector2(230, 80))
		button.pressed.connect(_pick_outfit.bind(outfit_id))
		_outfit_box.add_child(button)
		_set_selected(button, outfit_id == _outfit)

	for child in _color_box.get_children():
		child.queue_free()
	var names := PlayerOutfits.get_color_names(_outfit)
	var open_indexes := Festival.get_open_color_indexes()
	if not open_indexes.has(_color):
		open_indexes.append(_color)
	_color_box.add_theme_constant_override("separation", 14 if open_indexes.size() <= 6 else 8)
	var button_width := 160.0 if open_indexes.size() <= 4 else (124.0 if open_indexes.size() <= 6 else 100.0)
	for i in names.size():
		if not open_indexes.has(i):
			continue
		var color := PlayerOutfits.get_color(_outfit, i)
		var button := KidUI.make_button(names[i], 22 if i < 4 else (18 if button_width > 110.0 else 16), Vector2(button_width, 80), color)
		var dark_text := color.get_luminance() > 0.6
		for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
			button.add_theme_color_override(color_name, KidUI.COL_DARK_GREEN if dark_text else Color.WHITE)
		button.pressed.connect(_pick_color.bind(i))
		_color_box.add_child(button)
		_set_selected(button, i == _color)

	_rebuild_model()


func _set_selected(button: Button, selected: bool) -> void:
	for state in ["normal", "hover"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style:
			style.border_color = KidUI.COL_GOLD if selected else KidUI.COL_DARK_GREEN
			style.set_border_width_all(7 if selected else 3)


func _pick_gender(girl: bool) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if girl == PlayerOutfits.is_girl_outfit(_outfit):
		return
	_outfit = PlayerOutfits.DEFAULT_GIRL_OUTFIT if girl else PlayerOutfits.DEFAULT_OUTFIT
	_color = 0
	_refresh()


func _pick_outfit(outfit_id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if outfit_id == _outfit:
		return
	_outfit = outfit_id
	_color = 0
	_refresh()


func _pick_color(index: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_color = index
	_refresh()


func _save() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	HeroProfile.save_profile(_outfit, _color, _name_edit.text)
	_close()


func _close() -> void:
	done.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _first_time:
		get_viewport().set_input_as_handled()
		_close()
