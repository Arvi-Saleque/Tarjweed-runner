extends "res://scripts/ui/kit/popup.gd"
## SettingsPopup - "সেটিংস": what a child may touch: the sound, how loud the
## voices are, how fine the pictures are, help and thanks. Everything else is
## behind the lock: "অভিভাবক কর্নার". In a run (`in_run`) the last button
## opens the other sounds, the place and the weather, as the pause menu
## always had.

signal help_wanted
## The sound, the stages or the family mode changed: Home shows it.
signal changed
## A grown-up starts the child's practice (GrownUpCorner).
signal practice_requested(entry: Dictionary)

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const GrownUpCornerScript = preload("res://scripts/ui/grown_up_corner.gd")
const MoreSettingsScript = preload("res://scripts/ui/settings.gd")
const CreditsPopup = preload("res://scripts/ui/credits_popup.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const ROW := Vector2(880, 104)

var in_run: bool = false
var _hint: Label


func _init() -> void:
	box = Vector2(980, 756)
	title = "সেটিংস"


func _fill() -> void:
	var sound := _row(0, "i_sound", "শব্দ")
	var on := AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled()
	var knob: Button = Kit.Switch.new().setup(on)
	knob.name = "Sound"
	knob.position = Vector2(ROW.x - 178, 6)
	knob.connect("changed", func(is_on: bool) -> void:
		AudioManager.set_music_enabled(is_on)
		AudioManager.set_sfx_enabled(is_on)
		SaveManager.save_now()
		if is_on:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			if not in_run:
				AudioManager.start_menu_music(0.8)
		changed.emit())
	sound.add_child(knob)

	var voice := _row(1, "i_mic", "কণ্ঠের আওয়াজ")
	var slide: Control = Kit.Loudness.new().setup(400, AudioManager.get_voice_volume(), AudioManager.VOICE_LEAST)
	slide.name = "Voice"
	slide.position = Vector2(ROW.x - 430, 4)
	slide.connect("changed", func(value: float) -> void: AudioManager.set_voice_volume(value))
	slide.connect("released", func() -> void:
		SaveManager.save_now()
		VoiceLines.play("right_1"))
	voice.add_child(slide)

	var picture := _row(2, "i_photo", "গ্রাফিক্স")
	var level: Control = Kit.Segments.new().setup(470, ["low", "medium", "high"], ["কম", "মাঝারি", "বেশি"], GraphicsSettings.get_level(), 82.0, 36)
	level.name = "Graphics"
	level.position = Vector2(ROW.x - 492, 7)
	level.connect("picked", func(id: String) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_switch)
		GraphicsSettings.set_level(id)
		GraphicsSettings.apply_rendering(get_viewport(), id)
		SaveManager.save_now()
		_hint.text = "ফোন ধীরে চললে \"কম\" ভালো। পুরো বদল পরের খেলায় দেখা যাবে।")
	picture.add_child(level)
	_hint = Kit.label("", 28, Color("8A5A10"))
	_hint.position = Vector2(50, 416)
	_hint.size = Vector2(ROW.x, 36)
	panel.add_child(_hint)

	var help: Button = Kit.PillButton.new().setup("সাহায্য", "green", Vector2(420, 100), 44, "s_ask")
	help.name = "Help"
	help.position = Vector2(56, 462)
	help.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		help_wanted.emit())
	panel.add_child(help)
	var thanks: Button = Kit.PillButton.new().setup("কৃতজ্ঞতা", "green", Vector2(420, 100), 44, "s_heart")
	thanks.name = "Thanks"
	thanks.position = Vector2(504, 462)
	thanks.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		over(CreditsPopup.new()))
	panel.add_child(thanks)

	var last: Button = Kit.PillButton.new().setup("আরও সেটিংস" if in_run else "অভিভাবক কর্নার", "green", Vector2(868, 122), 54, "" if in_run else "i_lock")
	last.name = "Last"
	last.position = Vector2(56, 582)
	last.pressed.connect(_open_last)
	panel.add_child(last)


func _row(index: int, picture: String, text: String) -> Control:
	var row := Kit.row(ROW, picture, text)
	row.position = Vector2(50, 66.0 + 116.0 * float(index))
	panel.add_child(row)
	return row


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
