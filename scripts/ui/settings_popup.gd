extends "res://scripts/ui/kit/popup.gd"
## SettingsPopup - "সেটিংস": what a child may touch: how loud the lessons, the game and
## Doel are (each on its own), how fine the pictures are, and how to play. The rest is for
## grown-ups: about the game, and behind the lock অভিভাবক কর্নার.
## From Home it is a page of its own: the child's hero and Doel on the veranda. In a run
## (`in_run`) it is a light popup over the pause menu, and its last button opens the
## place and the weather, as the pause menu always had.

signal help_wanted
## The sound, the stages or the family mode changed: Home shows it.
signal changed
## A grown-up starts the child's practice (GrownUpCorner).
signal practice_requested(entry: Dictionary)

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const HeroRoom = preload("res://scripts/ui/hero_room.gd")
const GrownUpCornerScript = preload("res://scripts/ui/grown_up_corner.gd")
const LanguagePopup = preload("res://scripts/ui/language_popup.gd")
const MoreSettingsScript = preload("res://scripts/ui/settings.gd")
const AboutPopup = preload("res://scripts/ui/about_popup.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const ROW := Vector2(840, 92)

var in_run: bool = false
var _hint: Label
var _room: Control
var _left: Control


func _init() -> void:
	box = Vector2(940, 690)
	title = "সেটিংস"


# =============================================================================
# The page on the veranda
# =============================================================================

func _open_panel() -> void:
	if in_run:
		super._open_panel()
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	panel = Control.new()
	panel.name = "Panel"
	panel.size = box
	panel.position = Vector2(620, 142)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(panel)
	panel.add_child(Kit.patch("panel", box + Vector2(44, 44), Vector2(-22, -14)))
	_fill()
	var ribbon := Kit.ribbon(title, 640.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(770, 8)
	_root.add_child(ribbon)
	_left = Control.new()
	_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_left)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Close"
	back.position = Vector2(22, 18)
	back.pressed.connect(close)
	_left.add_child(back)
	var language: Button = Kit.RoundButton.new().setup("cream", 100.0, "", 0.72)
	language.name = "Language"
	language.position = Vector2(1478, 18)
	language.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		over(LanguagePopup.new()).connect("chosen", func(_code: String) -> void:
			get_tree().change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")))
	var letters := Kit.label("অ A", 38, Kit.INK)
	letters.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	letters.size = Vector2(100, 96)
	language.add_child(letters)
	_root.add_child(language)
	resized.connect(_fit)
	_fit()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	_left.position = -_root.position / _root.scale.x
	if _room and _room.size.is_equal_approx(size):
		return
	if _room:
		_room.queue_free()
	_room = HeroRoom.new()
	add_child(_room)
	move_child(_room, 0)
	_room.setup(size, (_root.position.x + 306.0 * _root.scale.x) / maxf(size.x, 1.0))
	_room.wear(HeroProfile.get_outfit(), HeroProfile.get_color_index())


## Under another page the veranda is not drawn.
func _process(_delta: float) -> void:
	if _room == null:
		return
	var covered := get_children().any(func(n: Node) -> bool: return n is Control and n != _root and n != _room and not n is ColorRect and (n as Control).visible and not n.is_queued_for_deletion())
	_room.front.freeze(covered)
	_room.process_mode = Node.PROCESS_MODE_DISABLED if covered else Node.PROCESS_MODE_INHERIT


## The two answer a finger; beside the panel nothing closes this page.
func _gui_input(event: InputEvent) -> void:
	if in_run:
		super._gui_input(event)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_room.touch(event.position)


# =============================================================================
# What can be set
# =============================================================================

func _fill() -> void:
	var y := 58.0 if in_run else 34.0
	_slide(y, "i_sound", "পাঠের আওয়াজ", "Voice", AudioManager.get_voice_volume(), AudioManager.set_voice_volume, func() -> void:
		ListenManager.play_letter_sound("01_alif", true))
	_slide(y + 100.0, "i_waves", "খেলার আওয়াজ", "Game", AudioManager.get_game_volume(), func(value: float) -> void:
		AudioManager.set_game_volume(value, not in_run)
		changed.emit(), func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_cheer))
	_slide(y + 200.0, "i_mic", "দোয়েলের আওয়াজ", "DoelSound", AudioManager.get_doel_volume(), AudioManager.set_doel_volume, func() -> void:
		VoiceLines.play("right_1"))
	var picture := _row(y + 300.0, "i_photo", "গ্রাফিক্স")
	var level: Control = Kit.Segments.new().setup(544, ["auto", "low", "medium", "high"], ["অটো", "কম", "মাঝারি", "বেশি"], GraphicsSettings.get_choice(), 80.0, 32)
	level.name = "Graphics"
	level.position = Vector2(ROW.x - 562, 2)
	level.connect("picked", func(id: String) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_switch)
		GraphicsSettings.set_level(id)
		GraphicsSettings.apply_rendering(get_viewport())
		SaveManager.save_now()
		_hint.text = "অটো: ফোন ধীর হলে গেম নিজেই ছবি হালকা করে নেয়।" if id == "auto" else "ফোন ধীরে চললে \"কম\" ভালো। পুরো বদল পরের খেলায় দেখা যাবে।")
	picture.add_child(level)
	var help := _way(Rect2(50, y + 400.0, ROW.x, ROW.y), "Help", "s_help", "কীভাবে খেলব")
	help.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		help_wanted.emit())
	if in_run:
		_way(Rect2(50, y + 500.0, ROW.x, ROW.y), "Last", "i_sliders", "আরও সেটিংস").pressed.connect(_open_last)
	else:
		_way(Rect2(50, y + 500.0, 446, ROW.y), "Last", "i_lock", "অভিভাবক কর্নার").pressed.connect(_open_last)
		_way(Rect2(508, y + 500.0, 382, ROW.y), "About", "i_book2", "গেম সম্পর্কে").pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			over(AboutPopup.new()))
	_hint = Kit.label("", 25, Color("8A5A10"))
	_hint.position = Vector2(50, y + 594.0)
	_hint.size = Vector2(ROW.x, 34)
	panel.add_child(_hint)


func _row(y: float, picture: String, text: String) -> Control:
	var row := Kit.row(ROW, picture, text, 39)
	row.position = Vector2(50, y)
	panel.add_child(row)
	return row


func _slide(y: float, picture: String, text: String, key: String, value: float, set_to: Callable, try_out: Callable) -> void:
	var row := _row(y, picture, text)
	var slide: Control = Kit.Loudness.new().setup(370, value, 0.0)
	slide.name = key
	slide.position = Vector2(ROW.x - 394, -2)
	slide.connect("changed", func(v: float) -> void:
		set_to.call(0.0 if v < 0.04 else v))
	slide.connect("released", func() -> void:
		SaveManager.save_now()
		VoiceLines.stop()
		ListenManager.hush_letter()
		try_out.call())
	row.add_child(slide)


## A line that leads on: a picture, a name and a small arrow.
func _way(area: Rect2, way_name: String, picture: String, text: String) -> Button:
	var way: Button = Kit.PressButton.new()
	way.name = way_name
	way.size = area.size
	way.position = area.position
	way.set("depth", 3.0)
	var face := way.get("face") as Control
	way.add_child(face)
	face.add_child(Kit.row(area.size, picture, text, 40 if area.size.x > 700.0 else 34))
	var arrow := Kit.pic("s_arrow", Vector2(50, 50), Vector2(area.size.x - 66.0, 16))
	arrow.modulate = Kit.INK
	face.add_child(arrow)
	panel.add_child(way)
	return way


func _open_last() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if in_run:
		over(MoreSettingsScript.new())
		return
	var corner: Control = GrownUpCornerScript.new()
	corner.name = "GrownUpCorner"
	corner.connect("changed", func() -> void: changed.emit())
	corner.connect("practice_requested", func(entry: Dictionary) -> void: practice_requested.emit(entry))
	over(corner)
