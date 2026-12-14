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
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const ParentReportScript = preload("res://scripts/ui/parent_report.gd")
const FamilyCornerScript = preload("res://scripts/ui/family_corner.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const TILE := Vector2(320, 230)

var _root: Control
var _content: Control
var _time_tile: Button
var _unlock_tile: Button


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
	_root = KidUI.make_screen(self, Color(0.04, 0.09, 0.14, 0.86))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))

	var icon := Control.new()
	icon.set_script(load("res://scripts/ui/map_icon.gd"))
	icon.set("kind", "grownups")
	icon.position = Vector2(470, 26)
	icon.size = Vector2(96, 96)
	_root.add_child(icon)
	var title := KidUI.make_label("বড়দের কোণা", 52, KidUI.COL_CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.position = Vector2(580, 36)
	title.size = Vector2(600, 76)
	_root.add_child(title)
	var close := KidUI.make_close_button()
	close.position = Vector2(1490, 32)
	close.pressed.connect(_close)
	_root.add_child(close)

	var tiles: Array = [
		["settings", "শব্দ আর ছবি", _open_settings],
		["report", "শেখার হিসাব", _open_report],
		["family", "পরিবারের সাথে", _open_family],
		["clock", "", _cycle_time],
		["unlock", "", _toggle_all_stages],
	]
	if OS.has_feature("pc") and not OS.has_feature("web"):
		tiles.append(["exit", "খেলা বন্ধ করো", _quit])
	var per_row: int = 3
	for i in tiles.size():
		var info: Array = tiles[i]
		var row: int = i / per_row
		var col: int = i % per_row
		var in_row: int = mini(per_row, tiles.size() - row * per_row)
		var start_x: float = (KidUI.BASE_SIZE.x - (TILE.x * in_row + 40.0 * (in_row - 1))) * 0.5
		var tile := KidUI.make_picture_button(str(info[0]), str(info[1]), TILE, KidUI.COL_GROWN_UP, 26)
		tile.position = Vector2(start_x + col * (TILE.x + 40.0), 170 + row * (TILE.y + 40.0))
		tile.pressed.connect(info[2])
		_root.add_child(tile)
		if str(info[0]) == "clock":
			_time_tile = tile
		elif str(info[0]) == "unlock":
			_unlock_tile = tile

	var note := KidUI.make_label("খেলার মাঝে থামাও (⏸) চাপলেও শব্দ আর ছবি বদলানো যায়।", 24, Color("CFE3F5"))
	note.position = Vector2(100, 800)
	note.size = Vector2(1400, 50)
	_root.add_child(note)
	_refresh()


func _refresh() -> void:
	(_time_tile.get_node("Title") as Label).text = "খেলার সময়: %s" % PlayTime.get_option_label(PlayTime.get_limit_minutes())
	var all_open := ListenManager.is_all_unlocked()
	(_unlock_tile.get_node("Title") as Label).text = "সব স্টেজ বন্ধ করো" if all_open else "সব স্টেজ খোলো"
	var unlock_icon := _unlock_tile.get_node("Icon") as Control
	unlock_icon.set("kind", "lock" if all_open else "unlock")
	unlock_icon.queue_redraw()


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
