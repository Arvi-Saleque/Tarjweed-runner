extends Control
## MyBag - "আমার ঝুলি": everything the child has made or collected, in one place, in a room
## of a village home. Seven cards: the child's own hero, ছবির অ্যালবাম, অক্ষরের বাগান,
## দোয়েলের বাসা, আমার গ্রাম, গল্পের বই and হাতেখড়ি সনদ. One with something new in it wears a
## breathing "নতুন!". The red ✕ and the phone's Back close it.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HouseRoom = preload("res://scripts/ui/house_room.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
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
const CARD := Vector2(330, 300)

## [id, picture, name]
const TILES: Array = [
	["hero", "", "আমার হিরো"],
	["album", "bag_album", "ছবির অ্যালবাম"],
	["garden", "bag_garden", "অক্ষরের বাগান"],
	["nest", "bag_nest", "দোয়েলের বাসা"],
	["village", "bag_village", "আমার গ্রাম"],
	["stories", "bag_book", "গল্পের বই"],
	["certificates", "bag_certificate", "হাতেখড়ি সনদ"],
]

var _root: Control
var _right: Control
var _tiles: Dictionary = {}
var _sub: Control
var _hero_look: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(HouseRoom.new())
	_root = KidUI.make_screen(self, Color(0.20, 0.10, 0.02, 0.10))
	resized.connect(_fit)
	_build()
	_fit()
	_refresh()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon("আমার ঝুলি", 740.0, 64)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(430, 22)
	_root.add_child(ribbon)
	_root.add_child(picture("bag_jhuli", Vector2(170, 170), Vector2(372, 4)))
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)

	# Four cards on top, three under them, centred.
	for i in TILES.size():
		var info: Array = TILES[i]
		var row: int = 0 if i < 4 else 1
		var many: int = 4 if row == 0 else 3
		var col: int = i if row == 0 else i - 4
		var from := (KidUI.BASE_SIZE.x - CARD.x * float(many) - 34.0 * float(many - 1)) * 0.5
		var card: Button = Kit.PressButton.new()
		card.name = "Card_%s" % info[0]
		card.size = CARD
		card.pivot_offset = CARD * 0.5
		card.position = Vector2(from + (CARD.x + 34.0) * float(col), 190.0 + (CARD.y + 34.0) * float(row))
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("card", CARD + Vector2(28, 28), Vector2(-14, -10)))
		if not str(info[1]).is_empty():
			face.add_child(picture(str(info[1]), Vector2(CARD.x - 30.0, 214), Vector2(15, 14)))
		var title := Kit.label(str(info[2]), 42)
		title.name = "Title"
		title.position = Vector2(8, 226)
		title.size = Vector2(CARD.x - 16.0, 62)
		face.add_child(title)
		card.pressed.connect(_on_tile.bind(str(info[0])))
		_root.add_child(card)
		_tiles[str(info[0])] = card
		# They are laid out one after the other.
		card.scale = Vector2.ONE * 0.86
		card.modulate.a = 0.0
		var come := card.create_tween().set_parallel()
		come.tween_property(card, "scale", Vector2.ONE, 0.34).set_delay(0.05 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		come.tween_property(card, "modulate:a", 1.0, 0.18).set_delay(0.05 * float(i))


## One of the pictures of tools/ui/rewards.py.
static func picture(look: String, box: Vector2, at: Vector2) -> TextureRect:
	var node := TextureRect.new()
	node.name = "Picture"
	node.texture = CollectibleArt.picture(look)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = box
	return node


func _refresh() -> void:
	_set_new(_tiles["album"], not LetterPictures.get_new_unlocked().is_empty(), "নতুন ছবি!")
	_set_new(_tiles["nest"], DoelNest.get_pending_count() > 0, "নতুন!")
	var hero_name := HeroProfile.get_hero_name()
	var title := _tiles["hero"].find_child("Title", true, false) as Label
	title.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	title.add_theme_font_size_override("font_size", int(minf(42.0, 42.0 * (CARD.x - 30.0) / maxf(1.0, Kit.font().get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x))))
	# The hero as it is dressed now (taken once).
	var look := "%s %d" % [HeroProfile.get_outfit(), HeroProfile.get_color_index()]
	if look == _hero_look:
		return
	_hero_look = look
	var face := (_tiles["hero"] as Button).get("face") as Control
	var old := face.get_node_or_null("Portrait")
	if old:
		old.free()
	var view: Control = Kit.Portrait.new().setup(Vector2(CARD.x - 30.0, 222), false)
	view.name = "Portrait"
	view.position = Vector2(15, 8)
	face.add_child(view)
	view.call("hero", ["Wave", "Idle"] as Array[String], 0.16)
	view.get("stage").call("look", Vector3(0.0, 1.50, 4.0), Vector3(0.0, 1.36, 0.0), 15.5)


func _set_new(card: Button, show: bool, text: String) -> void:
	var face := card.get("face") as Control
	var old := face.get_node_or_null("NewTag")
	if old:
		old.free()
	if show:
		var tag := Kit.badge(text)
		tag.position = Vector2(CARD.x - tag.get_combined_minimum_size().x + 12.0, -16.0)
		face.add_child(tag)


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
