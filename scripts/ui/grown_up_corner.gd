extends Control
## GrownUpCorner - "বড়দের কোণা": every grown-up thing behind one small sum.
##
## After the right answer: শব্দ আর ছবি (sound, picture, place, weather and,
## on a computer, the keyboard keys), শেখার হিসাব (the learning report),
## পরিবারের সাথে (play together, the child teaches, home hunts,
## certificates), খেলার সময় (the play-time limit), সব স্টেজ (open every
## stage or lock them again) and, on a computer, বের হও (quit). Blue means
## grown-ups everywhere in the game.

signal closed
## Something that changes the home screen (family mode, stages opened).
signal changed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const ParentReportScript = preload("res://scripts/ui/parent_report.gd")
const FamilyCornerScript = preload("res://scripts/ui/family_corner.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const LearningSettingsScript = preload("res://scripts/learning/learning_settings.gd")
const TILE := Vector2(320, 200)
const DIFFICULTY_NOTES := {
	"easy": "সহজ: ধীরে দৌড়, পথে কোনো বাধা নেই",
	"medium": "মাঝারি: একটু জোরে, মাঝে মাঝে লাফ দিতে হয়",
	"hard": "কঠিন: আরো জোরে, অনেক বাধা আর লাফ",
}

var _root: Control
var _content: Control
var _time_tile: Button
var _unlock_tile: Button
var _extreme_tile: Button
var _difficulty_chips: Dictionary = {}
var _difficulty_note: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var gate := Control.new()
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "বড়দের কোণা")
	gate.connect("passed", _build)
	gate.connect("cancelled", func() -> void:
		closed.emit()
		queue_free())
	add_child(gate)


func _build() -> void:
	_root = KidUI.make_screen(self, Color(0.04, 0.09, 0.14, 0.9))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))

	# A calm blue board: blue means grown-ups everywhere in the game.
	var board := Panel.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.position = Vector2(90, 120)
	board.size = Vector2(1420, 730)
	var board_style := KidUI.make_style(Color("E9F2FA"), Color("2F5F8F"), 10, 40, 0)
	board_style.shadow_color = Color(0, 0, 0, 0.35)
	board_style.shadow_size = 16
	board_style.shadow_offset = Vector2(0, 8)
	board.add_theme_stylebox_override("panel", board_style)
	_root.add_child(board)

	var ribbon := KidUI.make_ribbon("বড়দের কোণা", 640, KidUI.COL_GROWN_UP, 46)
	ribbon.position = Vector2(480, 44)
	_root.add_child(ribbon)
	var icon := Control.new()
	icon.set_script(load("res://scripts/ui/map_icon.gd"))
	icon.set("kind", "grownups")
	icon.position = Vector2(110, 40)
	icon.size = Vector2(120, 120)
	_root.add_child(icon)
	var close := KidUI.make_close_button(84.0)
	close.position = Vector2(1480, 30)
	close.pressed.connect(_close)
	_root.add_child(close)

	# How fast and busy the run is. It used to sit on the child's home
	# screen; a grown-up sets it once here.
	var speed_title := KidUI.make_label("খেলার গতি", 34, Color("1F3F60"))
	speed_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	speed_title.position = Vector2(150, 200)
	speed_title.size = Vector2(260, 60)
	_root.add_child(speed_title)
	_difficulty_chips.clear()
	for i in PlayDifficulty.IDS.size():
		var id: String = PlayDifficulty.IDS[i]
		var chip := KidUI.make_button(PlayDifficulty.get_label(id), 32, Vector2(230, 84), PlayDifficulty.get_color(id))
		KidUI.apply_candy_style(chip, PlayDifficulty.get_color(id), 42)
		KidUI.add_shine(chip, 42)
		chip.position = Vector2(420.0 + 260.0 * float(i), 188)
		chip.pressed.connect(_on_difficulty_pressed.bind(id))
		_root.add_child(chip)
		_difficulty_chips[id] = chip
	_difficulty_note = KidUI.make_label("", 24, Color("40566B"))
	_difficulty_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_difficulty_note.position = Vector2(420, 280)
	_difficulty_note.size = Vector2(1000, 40)
	_root.add_child(_difficulty_note)

	var tiles: Array = [
		["settings", "শব্দ আর ছবি", _open_settings],
		["report", "শেখার হিসাব", _open_report],
		["story", "শেখার ধরন (বয়স)", _open_learning_settings],
		["family", "পরিবারের সাথে", _open_family],
		["clock", "", _cycle_time],
		["unlock", "", _toggle_all_stages],
		["flame", "", _toggle_extreme],
	]
	if OS.has_feature("pc") and not OS.has_feature("web"):
		tiles.append(["exit", "খেলা বন্ধ করো", _quit])
	var per_row: int = 3 if tiles.size() <= 6 else 4
	for i in tiles.size():
		var info: Array = tiles[i]
		var row: int = i / per_row
		var col: int = i % per_row
		var in_row: int = mini(per_row, tiles.size() - row * per_row)
		var start_x: float = (KidUI.BASE_SIZE.x - (TILE.x * in_row + 40.0 * (in_row - 1))) * 0.5
		var tile := KidUI.make_picture_button(str(info[0]), str(info[1]), TILE, KidUI.COL_GROWN_UP, 26)
		KidUI.apply_candy_style(tile, KidUI.COL_GROWN_UP, 30)
		KidUI.add_shine(tile, 30)
		tile.position = Vector2(start_x + col * (TILE.x + 40.0), 344 + row * (TILE.y + 30.0))
		tile.pressed.connect(info[2])
		_root.add_child(tile)
		if str(info[0]) == "clock":
			_time_tile = tile
		elif str(info[0]) == "unlock":
			_unlock_tile = tile
		elif str(info[0]) == "flame":
			_extreme_tile = tile

	var note := KidUI.make_label("খেলার মাঝে থামাও (⏸) চাপলেও শব্দ আর ছবি বদলানো যায়।", 22, Color("CFE3F5"))
	note.position = Vector2(100, 856)
	note.size = Vector2(1400, 40)
	_root.add_child(note)
	_refresh()
	KidUI.open_screen(self, _root)


func _on_difficulty_pressed(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	PlayDifficulty.set_id(id)
	SaveManager.save_now()
	_refresh()
	changed.emit()


func _refresh() -> void:
	var chosen := PlayDifficulty.get_id()
	for id in _difficulty_chips:
		var chip: Button = _difficulty_chips[id]
		var on: bool = id == chosen
		chip.text = ("✓ " if on else "") + PlayDifficulty.get_label(id)
		chip.modulate = Color.WHITE if on else Color(1, 1, 1, 0.55)
	_difficulty_note.text = DIFFICULTY_NOTES.get(chosen, "")
	(_time_tile.get_node("Title") as Label).text = "খেলার সময়: %s" % PlayTime.get_option_label(PlayTime.get_limit_minutes())
	var all_open := ListenManager.is_all_unlocked()
	(_unlock_tile.get_node("Title") as Label).text = "সব স্টেজ বন্ধ করো" if all_open else "সব স্টেজ খোলো"
	var unlock_icon := _unlock_tile.get_node("Icon") as Control
	unlock_icon.set("kind", "lock" if all_open else "unlock")
	unlock_icon.queue_redraw()
	# Extreme Adventure (for teenagers and grown-ups) can be hidden from home.
	var extreme_on := ExtremeMode.is_enabled()
	(_extreme_tile.get_node("Title") as Label).text = "এক্সট্রিম মোড: চালু" if extreme_on else "এক্সট্রিম মোড: বন্ধ"
	_extreme_tile.modulate = Color.WHITE if extreme_on else Color(1, 1, 1, 0.6)


func _open_settings() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var settings := Control.new()
	settings.set_script(SettingsScript)
	add_child(settings)


func _open_report() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var report := Control.new()
	report.set_script(ParentReportScript)
	report.set("skip_gate", true)
	add_child(report)


## Learning help (age, Arabic level), apart from the ride's speed above.
func _open_learning_settings() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var screen := Control.new()
	screen.set_script(LearningSettingsScript)
	add_child(screen)


func _open_family() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var corner := Control.new()
	corner.set_script(FamilyCornerScript)
	corner.connect("mode_changed", func() -> void: changed.emit())
	add_child(corner)


func _cycle_time() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	PlayTime.cycle_limit()
	_refresh()


func _toggle_all_stages() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.set_all_unlocked(not ListenManager.is_all_unlocked())
	_refresh()
	changed.emit()


func _toggle_extreme() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	ExtremeMode.set_enabled(not ExtremeMode.is_enabled())
	SaveManager.save_now()
	_refresh()
	changed.emit()


func _quit() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	get_tree().quit()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _root and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
