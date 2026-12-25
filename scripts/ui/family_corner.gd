extends Control
## FamilyCorner - "পরিবারের সাথে": the things a child does with a grown-up, on four large cards in
## the room of the house. The pictures show the child's own hero with somebody of the family.
##   দুজনে খেলি       - how the next runs are played (FamilyModePopup, scripts/family/family_play.gd)
##   আজ তুমি শিক্ষক   - the child names letters, the grown-up checks
##   ঘরে খুঁজে দেখো   - a letter hunt at home, away from the screen
##   হাতেখড়ি সনদ     - the certificates of finished stages
## Opened from অভিভাবক কর্নার, behind its lock.

signal closed
signal mode_changed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HouseRoom = preload("res://scripts/ui/house_room.gd")
const FamilyScene = preload("res://scripts/ui/family_scene.gd")
const FamilyModePopup = preload("res://scripts/ui/family_mode_popup.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const TeacherModeScript = preload("res://scripts/ui/teacher_mode.gd")
const HomeHuntScript = preload("res://scripts/ui/home_hunt_card.gd")
const CertificateScript = preload("res://scripts/ui/certificate_card.gd")
const CARD := Vector2(360, 580)

const CARDS: Array = [
	["together", "দুজনে খেলি", "পালা করে দৌড়াও"],
	["teacher", "আজ তুমি শিক্ষক", "তুমি বলবে, বড়রা শিখবে"],
	["hunt", "ঘরে খুঁজে দেখো", "ঘরে হরফের মতো জিনিস"],
	["certificate", "হাতেখড়ি সনদ", "শেষ করা স্টেজের সনদ"],
]

var _root: Control
var _right: Control
var _sub: Control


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
	var ribbon := Kit.ribbon("পরিবারের সাথে", 800.0, 62)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(400, 20)
	_root.add_child(ribbon)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	for i in CARDS.size():
		var info: Array = CARDS[i]
		var card: Button = Kit.PressButton.new()
		card.name = "Card_%s" % info[0]
		card.size = CARD
		card.pivot_offset = CARD * 0.5
		card.position = Vector2(44.0 + (CARD.x + 24.0) * float(i), 186)
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("panel", CARD + Vector2(36, 40), Vector2(-18, -13)))
		var frame := Rect2(22, 24, CARD.x - 44.0, 416)
		if str(info[0]) == "certificate":
			var back := Panel.new()
			back.mouse_filter = Control.MOUSE_FILTER_IGNORE
			back.position = frame.position
			back.size = frame.size
			back.add_theme_stylebox_override("panel", KidUI.make_style(Color("E9D3A6"), Color("E9D3A6"), 0, 0))
			face.add_child(back)
			var paper := TextureRect.new()
			paper.name = "Picture"
			paper.texture = CollectibleArt.picture("bag_diploma")
			paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
			paper.position = frame.position + Vector2(2, 6)
			paper.size = Vector2(frame.size.x - 4.0, frame.size.y - 12.0)
			face.add_child(paper)
		else:
			var scene: Control = FamilyScene.new().setup(str(info[0]), frame.size)
			scene.position = frame.position
			face.add_child(scene)
		face.add_child(Kit.rim(frame, 26.0, Color("FFF6DF"), 4.0))
		var title := Kit.label(str(info[1]), 42)
		title.name = "Title"
		title.position = Vector2(8, 450)
		title.size = Vector2(CARD.x - 16.0, 64)
		face.add_child(title)
		var now := str(info[0]) == "together" and FamilyPlay.is_together()
		var under := Kit.label("এখন: %s" % FamilyPlay.get_mode_label() if now else str(info[2]), 27, Kit.GREEN if now else Color("8A5A10"))
		under.name = "Under"
		under.position = Vector2(8, 508)
		under.size = Vector2(CARD.x - 16.0, 44)
		face.add_child(under)
		card.pressed.connect(_on_card.bind(str(info[0])))
		_root.add_child(card)


func _on_card(kind: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	match kind:
		"together":
			_open_mode_chooser()
		"teacher":
			_open_child(TeacherModeScript)
		"hunt":
			_open_child(HomeHuntScript)
		"certificate":
			_open_certificate_list()


func _open_child(script: Script, values: Dictionary = {}) -> void:
	var screen := Control.new()
	screen.set_script(script)
	for key in values.keys():
		screen.set(key, values[key])
	add_child(screen)


func _open_mode_chooser() -> void:
	var page := FamilyModePopup.new()
	page.chosen.connect(_pick_mode)
	add_child(page)


func _pick_mode(new_mode: String, partner: String) -> void:
	FamilyPlay.set_mode(new_mode, partner)
	mode_changed.emit()
	_close()


# =============================================================================
# হাতেখড়ি সনদ: list of finished stages
# =============================================================================

func _open_certificate_list() -> void:
	_close_sub()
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
			_open_child(CertificateScript, {"stage": stage}))
		_sub.add_child(button)


# =============================================================================
# Helpers
# =============================================================================

func _make_sub_panel(heading: String, panel_size: Vector2) -> Control:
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
	var title := KidUI.make_label(heading, 38, KidUI.COL_DARK_GREEN)
	title.position = Vector2(0, 24)
	title.size = Vector2(panel_size.x, 60)
	panel.add_child(title)
	var close := KidUI.make_close_button(64.0)
	close.position = Vector2(panel_size.x - 84, 20)
	close.pressed.connect(_close_sub)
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
