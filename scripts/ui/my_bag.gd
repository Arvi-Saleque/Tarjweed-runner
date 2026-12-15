extends Control
## MyBag - "আমার ঝুলি": everything the child has made or collected, in one
## place, as big picture tiles: আমার হিরো, ছবির অ্যালবাম, অক্ষরের বাগান,
## দোয়েলের বাসা, আমার গ্রাম, গল্পের বই and হাতেখড়ি সনদ. A tile with
## something new in it wears a bobbing "নতুন!" tag. The round red ✕ closes.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const HeroCreatorScript = preload("res://scripts/ui/hero_creator.gd")
const LetterAlbumScript = preload("res://scripts/ui/letter_album.gd")
const LetterGardenScript = preload("res://scripts/ui/letter_garden.gd")
const DoelNestScreenScript = preload("res://scripts/ui/doel_nest_screen.gd")
const MyVillageScript = preload("res://scripts/ui/my_village.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const CertificateScript = preload("res://scripts/ui/certificate_card.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Certificates = preload("res://scripts/family/certificates.gd")

## Stop pictures, the same as on the home path.
const STOP_ICONS: Array[String] = ["village", "ghat", "tea", "forest", "fair", "beach"]
const TILE := Vector2(300, 250)

## [id, picture, name]
const TILES: Array = [
	["hero", "hero", "আমার হিরো"],
	["album", "album", "ছবির অ্যালবাম"],
	["garden", "flower", "অক্ষরের বাগান"],
	["nest", "nest", "দোয়েলের বাসা"],
	["village", "my_village", "আমার গ্রাম"],
	["stories", "story", "গল্পের বই"],
	["certificates", "certificate", "হাতেখড়ি সনদ"],
]

var _root: Control
var _tiles: Dictionary = {}
var _sub: Control


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.82))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	_refresh()
	KidUI.open_screen(self, _root)


func _build() -> void:
	var ribbon := KidUI.make_ribbon("আমার ঝুলি", 600, KidUI.COL_FUN.darkened(0.08), 48)
	ribbon.position = Vector2(500, 26)
	_root.add_child(ribbon)
	var bag := Control.new()
	bag.set_script(MapIconScript)
	bag.set("kind", "bag")
	bag.position = Vector2(380, 14)
	bag.size = Vector2(124, 124)
	_root.add_child(bag)

	var close := KidUI.make_close_button(84.0)
	close.position = Vector2(1480, 30)
	close.pressed.connect(_close)
	_root.add_child(close)

	# Four tiles on top, three under them, centred.
	for i in TILES.size():
		var info: Array = TILES[i]
		var row: int = 0 if i < 4 else 1
		var in_row: int = 4 if row == 0 else 3
		var col: int = i if row == 0 else i - 4
		var start_x: float = (KidUI.BASE_SIZE.x - (TILE.x * in_row + 40.0 * (in_row - 1))) * 0.5
		var tile := KidUI.make_picture_button(str(info[1]), str(info[2]), TILE, KidUI.COL_FUN, 30)
		KidUI.apply_candy_style(tile, KidUI.COL_FUN, 32)
		KidUI.add_shine(tile, 32)
		tile.position = Vector2(start_x + col * (TILE.x + 40.0), 160 + row * (TILE.y + 44.0))
		tile.pressed.connect(_on_tile.bind(str(info[0])))
		_root.add_child(tile)
		_tiles[str(info[0])] = tile


func _refresh() -> void:
	_set_new(_tiles["album"], not LetterPictures.get_new_unlocked().is_empty(), "নতুন ছবি!")
	_set_new(_tiles["nest"], DoelNest.get_pending_count() > 0, "নতুন!")
	var hero_name := HeroProfile.get_hero_name()
	var hero_title := _tiles["hero"].get_node("Title") as Label
	hero_title.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	(_tiles["hero"].get_node("Icon") as Control).queue_redraw()


func _set_new(tile: Button, show: bool, text: String) -> void:
	var old := tile.get_node_or_null("NewTag")
	if old:
		old.free()
	if show:
		KidUI.add_new_tag(tile, Vector2(TILE.x - 120, -14), text)


func _on_tile(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	match id:
		"hero":
			var creator := _open(HeroCreatorScript)
			creator.connect("done", _refresh)
		"album":
			_open(LetterAlbumScript).connect("closed", _refresh)
		"garden":
			_open(LetterGardenScript)
		"nest":
			_open(DoelNestScreenScript).connect("closed", _refresh)
		"village":
			_open(MyVillageScript).connect("closed", _refresh)
		"stories":
			_open_story_list()
		"certificates":
			_open_certificate_list()


func _open(script: Script) -> Control:
	var screen := Control.new()
	screen.set_script(script)
	add_child(screen)
	return screen


## গল্পের বই: one picture button per stop that is open; tap to hear its story.
func _open_story_list() -> void:
	_sub = _make_sub_panel("গল্পের বই", Vector2(1100, 560))
	var x := 60.0
	var y := 120.0
	for stage in range(1, ListenManager.get_stage_count() + 1):
		if not ListenManager.is_stage_unlocked(stage):
			continue
		var pages := _story_pages(stage)
		if pages.is_empty():
			continue
		var place := str(ListenManager.get_stage_info(stage).get("place", ""))
		var button := KidUI.make_picture_button(STOP_ICONS[(stage - 1) % STOP_ICONS.size()], place, Vector2(300, 190), KidUI.COL_FUN, 26)
		button.position = Vector2(x, y)
		button.pressed.connect(_play_story.bind(pages))
		_sub.add_child(button)
		x += 340.0
		if x > 800.0:
			x = 60.0
			y += 210.0


func _story_pages(stage: int) -> Array:
	var pages: Array = StoryData.get_pages(stage, "start").duplicate()
	if ListenManager.is_stage_complete(stage):
		pages.append_array(StoryData.get_pages(stage, "end"))
	return pages


func _play_story(pages: Array) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var story := Control.new()
	story.set_script(StorySceneScript)
	story.set("pages", pages)
	story.set("last_button_text", "ঠিক আছে")
	add_child(story)


## হাতেখড়ি সনদ: one button per finished stage.
func _open_certificate_list() -> void:
	_sub = _make_sub_panel("হাতেখড়ি সনদ", Vector2(900, 700))
	var stages := Certificates.get_finished_stages()
	if stages.is_empty():
		var none := KidUI.make_label("প্রথম স্টেজের সাঁকো পার হলে প্রথম সনদ আসবে।", 30, KidUI.COL_DARK_GREEN)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.position = Vector2(60, 250)
		none.size = Vector2(780, 120)
		_sub.add_child(none)
		return
	for i in stages.size():
		var stage: int = stages[i]
		var text := "স্টেজ %s · %s" % [KidUI.bn(stage), ListenManager.get_stage_name(stage)]
		var button := KidUI.make_button(text, 28, Vector2(760, 76), Color("C9A227"))
		button.position = Vector2(70, 110 + 88 * i)
		button.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			var card := Control.new()
			card.set_script(CertificateScript)
			card.set("stage", stage)
			add_child(card))
		_sub.add_child(button)


func _make_sub_panel(heading: String, panel_size: Vector2) -> Control:
	_close_sub()
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(holder)
	var dim := ColorRect.new()
	dim.position = Vector2(-2000, -2000)
	dim.size = Vector2(6000, 6000)
	dim.color = Color(0, 0, 0, 0.45)
	holder.add_child(dim)
	var panel := Panel.new()
	panel.position = (KidUI.BASE_SIZE - panel_size) * 0.5
	panel.size = panel_size
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 32))
	holder.add_child(panel)
	var title := KidUI.make_label(heading, 40, KidUI.COL_DARK_GREEN)
	title.position = Vector2(0, 24)
	title.size = Vector2(panel_size.x, 60)
	panel.add_child(title)
	var close := KidUI.make_close_button(68.0)
	close.position = Vector2(panel_size.x - 88, 18)
	close.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_close_sub())
	panel.add_child(close)
	KidUI.pop_in(panel)
	return panel


func _close_sub() -> void:
	if _sub and is_instance_valid(_sub):
		_sub.get_parent().queue_free()
	_sub = null


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _sub and is_instance_valid(_sub):
			_close_sub()
		else:
			_close()
