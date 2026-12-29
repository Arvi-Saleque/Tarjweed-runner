extends Control
## ShelfPage - picture cards in the room of the house: the stories of গল্পের বই, the certificates of
## হাতেখড়ি সনদ. Up to six cards, three in a row; when there are none yet, one friendly picture with
## a line about how the first one comes.
##   items: [{"id", "picture": Texture2D, "name", "under", "locked"}]

signal closed
signal picked(id: String)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HouseRoom = preload("res://scripts/ui/house_room.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const CertificateScript = preload("res://scripts/ui/certificate_card.gd")
const STORIES := preload("res://assets/premium/ui/album/T_Stories.webp")
const STORY := Vector2i(560, 340)
const CARD := Vector2(440, 326)

var title: String = ""
var items: Array[Dictionary] = []
var empty_text: String = ""
var _root: Control
var _right: Control


## গল্পের বই: a story for every stage; those not reached yet wear a lock.
static func stories() -> Control:
	var page := (load("res://scripts/ui/shelf_page.gd") as GDScript).new() as Control
	page.name = "Stories"
	page.set("title", "গল্পের বই")
	var list: Array[Dictionary] = []
	for stage in range(1, ListenManager.get_stage_count() + 1):
		if story_pages(stage).is_empty():
			continue
		var open := ListenManager.is_stage_unlocked(stage)
		list.append({"id": str(stage), "picture": story_picture(stage), "name": str(ListenManager.get_stage_info(stage).get("place", "")), "under": Lang.f("%sটা পাতা", KidUI.bn(story_pages(stage).size())) if open else "এখনো বন্ধ", "locked": not open})
	page.set("items", list)
	page.connect("picked", func(id: String) -> void:
		var story := Control.new()
		story.name = "Story"
		story.set_script(StorySceneScript)
		story.set("pages", story_pages(int(id)))
		story.set("number", int(id))
		story.set("last_button_text", "ঠিক আছে")
		page.add_child(story))
	return page


## The beginning, and the end too once the stage is finished.
static func story_pages(stage: int) -> Array:
	var pages: Array = StoryData.get_pages(stage, "start").duplicate()
	if ListenManager.is_stage_complete(stage):
		pages.append_array(StoryData.get_pages(stage, "end"))
	return pages


## (Taken of the stories' own places by tools/godot/story_thumbs.tscn.)
static func story_picture(stage: int) -> Texture2D:
	var part := AtlasTexture.new()
	part.atlas = STORIES
	part.region = Rect2(Vector2(Vector2i((stage - 1) % 2, (stage - 1) / 2) * STORY), STORY)
	return part


## হাতেখড়ি সনদ: one for every finished stage.
static func certificates() -> Control:
	var page := (load("res://scripts/ui/shelf_page.gd") as GDScript).new() as Control
	page.name = "Certificates"
	page.set("title", "হাতেখড়ি সনদ")
	page.set("empty_text", "প্রথম স্টেজের সাঁকো পার হলে প্রথম সনদ আসবে")
	var list: Array[Dictionary] = []
	if Certificates.is_remembered(Certificates.STAGE1):
		list.append({"id": str(Certificates.STAGE1), "picture": CollectibleArt.picture("bag_certificate"), "name": "হরফের অভিযাত্রী", "under": Certificates.get_date_bn(Certificates.STAGE1), "locked": false, "new": not Certificates.was_shown(Certificates.STAGE1)})
	if Certificates.is_remembered(Certificates.STAGE2):
		list.append({"id": str(Certificates.STAGE2), "picture": CollectibleArt.picture("bag_certificate"), "name": "রূপের অভিযাত্রী", "under": Certificates.get_date_bn(Certificates.STAGE2), "locked": false, "new": not Certificates.was_shown(Certificates.STAGE2)})
	for stage in Certificates.get_finished_stages():
		list.append({"id": str(stage), "picture": CollectibleArt.picture("bag_certificate"), "name": ListenManager.get_stage_name(stage), "under": Certificates.get_date_bn(stage), "locked": false, "new": not Certificates.was_shown(stage)})
	page.set("items", list)
	page.connect("picked", func(id: String) -> void:
		var card := Control.new()
		card.name = "Certificate"
		card.set_script(CertificateScript)
		card.set("stage", int(id))
		page.add_child(card))
	return page


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(HouseRoom.new())
	_root = KidUI.make_screen(self, Color(0.20, 0.10, 0.02, 0.10))
	resized.connect(_fit)
	_build()
	_fit()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon(title, 740.0, 62)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(430, 22)
	_root.add_child(ribbon)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	if items.is_empty():
		_build_empty()
		return
	var rows := ceili(float(items.size()) / 3.0)
	for i in items.size():
		var row := i / 3
		var many := mini(3, items.size() - row * 3)
		var from := (1600.0 - CARD.x * float(many) - 34.0 * float(many - 1)) * 0.5
		var card := _make_card(items[i])
		card.position = Vector2(from + (CARD.x + 34.0) * float(i % 3), (184.0 if rows > 1 else 330.0) + (CARD.y + 28.0) * float(row))
		_root.add_child(card)
		card.scale = Vector2.ONE * 0.86
		card.modulate.a = 0.0
		var come := card.create_tween().set_parallel()
		come.tween_property(card, "scale", Vector2.ONE, 0.34).set_delay(0.05 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		come.tween_property(card, "modulate:a", 1.0, 0.18).set_delay(0.05 * float(i))


func _make_card(item: Dictionary) -> Button:
	var shut := bool(item.get("locked", false))
	var card: Button = Kit.PressButton.new()
	card.name = "Card_%s" % item["id"]
	card.size = CARD
	card.pivot_offset = CARD * 0.5
	var face := card.get("face") as Control
	card.add_child(face)
	face.add_child(Kit.patch("panel", CARD + Vector2(36, 40), Vector2(-18, -13)))
	var frame := Rect2(24, 24, CARD.x - 48.0, 188)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = item["picture"]
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if item["picture"] is AtlasTexture else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = frame.position
	picture.size = frame.size
	picture.modulate = Color(0.62, 0.62, 0.62) if shut else Color.WHITE
	face.add_child(picture)
	if item["picture"] is AtlasTexture:
		face.add_child(Kit.rim(frame, 24.0, Color("FFF6DF"), 4.0))
	if shut:
		face.add_child(Kit.pic("i_lock", Vector2(110, 110), frame.get_center() - Vector2(55, 55)))
	var words: Array = [["Title", str(item["name"]), 42, Rect2(12, 212, CARD.x - 24.0, 56), Kit.INK], ["Under", str(item["under"]), 28, Rect2(12, 260, CARD.x - 24.0, 40), Color("8A5A10")]]
	for one: Array in words:
		var wide := Kit.font().get_string_size(Lang.t(one[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, one[2]).x
		var label := Kit.label(one[1], int(minf(float(one[2]), float(one[2]) * (CARD.x - 34.0) / maxf(wide, 1.0))), one[4])
		label.name = one[0]
		label.position = (one[3] as Rect2).position
		label.size = (one[3] as Rect2).size
		face.add_child(label)
	if bool(item.get("new", false)):
		var tag := Kit.badge()
		tag.position = Vector2(CARD.x - tag.get_combined_minimum_size().x + 12.0, -16.0)
		face.add_child(tag)
	card.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click if shut else AudioManager.ui_open)
		if shut:
			var shake := card.create_tween()
			for a in [0.03, -0.03, 0.0]:
				shake.tween_property(card, "rotation", a, 0.07)
			return
		var tag := face.get_node_or_null("NewTag")
		if tag:
			tag.queue_free()
		picked.emit(str(item["id"])))
	return card


func _build_empty() -> void:
	var box := Vector2(980, 560)
	var node := Control.new()
	node.name = "Empty"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = Vector2((1600.0 - box.x) * 0.5, 210)
	node.add_child(Kit.patch("panel", box + Vector2(44, 44), Vector2(-22, -14)))
	var picture := TextureRect.new()
	picture.texture = CollectibleArt.picture("bag_certificate")
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = Vector2(240, 30)
	picture.size = Vector2(500, 380)
	picture.modulate = Color(1, 1, 1, 0.55)
	node.add_child(picture)
	var words := Kit.label(empty_text, 42)
	words.name = "Words"
	words.position = Vector2(40, 426)
	words.size = Vector2(box.x - 80.0, 100)
	node.add_child(words)
	_root.add_child(node)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
