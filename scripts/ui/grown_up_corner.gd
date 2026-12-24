extends "res://scripts/ui/kit/popup.gd"
## GrownUpCorner - "অভিভাবক কর্নার": every grown-up thing behind one small
## sum (ParentGate). Nine cards: what the child has learned, how long and how
## fast it plays, the learning help, every stage open or step by step, the
## family, the whole game at a glance, more settings (sounds, place, weather,
## a computer's keys) and progress that was wiped. Wiping asks the sum again
## and then once more.

## Something that changes the home screen (family mode, stages opened).
signal changed

const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const ChoicePopup = preload("res://scripts/ui/choice_popup.gd")
const ConfirmPopup = preload("res://scripts/ui/confirm_popup.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const ParentReportScript = preload("res://scripts/ui/parent_report.gd")
const FamilyCornerScript = preload("res://scripts/ui/family_corner.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const LearningSettingsScript = preload("res://scripts/learning/learning_settings.gd")
const GameJourneyScript = preload("res://scripts/ui/game_journey_screen.gd")
const TILE := Vector2(412, 170)
const DIFFICULTY_NOTES := {
	"easy": "ধীরে দৌড়, পথে কোনো বাধা নেই",
	"medium": "একটু জোরে, মাঝে মাঝে লাফ দিতে হয়",
	"hard": "আরো জোরে, অনেক বাধা আর লাফ",
}

var _tiles: Dictionary = {}


func _init() -> void:
	box = Vector2(1360, 768)
	title = "অভিভাবক কর্নার"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.connect("passed", _build)
	gate.connect("cancelled", func() -> void:
		closed.emit()
		queue_free())
	add_child(gate)


func _build() -> void:
	_open_panel()


func _fill() -> void:
	var cards: Array = [
		["report", "i_chart", "শেখার অগ্রগতি", _open_report],
		["time", "i_clock", "খেলার সময়", _open_time],
		["speed", "i_gauge", "খেলার গতি", _open_speed],
		["learning", "i_book2", "শেখার সেটিংস", _open_learning_settings],
		["stages", "i_key", "সব ধাপ খুলুন", _toggle_all_stages],
		["family", "i_family", "পরিবারের সাথে", _open_family],
		["journey", "i_map", "গেমের যাত্রা", _open_game_journey],
		["more", "i_sliders", "আরও সেটিংস", _open_settings],
		["restore", "i_restore", "অগ্রগতি ফেরান", _ask_restore],
	]
	for i in cards.size():
		var card: Array = cards[i]
		var tile: Button = Kit.Tile.new().setup(TILE, str(card[1]), str(card[2]))
		tile.name = "Tile_%s" % card[0]
		tile.position = Vector2(42.0 + (TILE.x + 20.0) * float(i % 3), 64.0 + (TILE.y + 18.0) * float(i / 3))
		tile.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			(card[3] as Callable).call())
		panel.add_child(tile)
		_tiles[card[0]] = tile
	var wipe: Button = Kit.PillButton.new().setup("অগ্রগতি মুছুন", "red", Vector2(380, 88), 38)
	wipe.name = "Wipe"
	wipe.position = Vector2((box.x - 380.0) * 0.5, 636)
	wipe.pressed.connect(_ask_wipe)
	panel.add_child(wipe)
	_refresh()


func _refresh() -> void:
	_tiles["time"].call("set_note", PlayTime.get_option_label(PlayTime.get_limit_minutes()))
	_tiles["speed"].call("set_note", PlayDifficulty.get_label(PlayDifficulty.get_id()))
	_tiles["stages"].call("set_note", "এখন সব খোলা" if ListenManager.is_all_unlocked() else "এখন ধাপে ধাপে")
	(_tiles["stages"].get("title") as Label).text = "সব ধাপ বন্ধ করুন" if ListenManager.is_all_unlocked() else "সব ধাপ খুলুন"
	var kept := ProgressStore.has_backup()
	_tiles["restore"].call("set_note", "" if kept else "রাখা কিছু নেই")
	_tiles["restore"].set("disabled", not kept)
	(_tiles["restore"].get("face") as Control).modulate = Color.WHITE if kept else Color(1, 1, 1, 0.55)


## A page whose answers count at once; the cards show them when it closes.
func _choose(page_title: String, groups: Array) -> void:
	var page: Control = ChoicePopup.new(page_title, groups)
	page.name = "Choice"
	page.connect("closed", func() -> void:
		_refresh()
		changed.emit())
	over(page)


func _open_time() -> void:
	var names: Array = []
	for minutes in PlayTime.OPTIONS:
		names.append(PlayTime.get_option_label(minutes))
	_choose("খেলার সময়", [{"title": "একবারে কতক্ষণ খেলবে?", "ids": PlayTime.OPTIONS.map(func(m: int) -> String: return str(m)), "names": names,
		"chosen": str(PlayTime.get_limit_minutes()), "set": func(id: String) -> void: PlayTime.set_limit_minutes(int(id))}])


func _open_speed() -> void:
	_choose("খেলার গতি", [{"title": "দৌড় কত জোরে হবে?", "ids": PlayDifficulty.IDS, "names": PlayDifficulty.IDS.map(func(id: String) -> String: return PlayDifficulty.get_label(id)),
		"notes": DIFFICULTY_NOTES, "chosen": PlayDifficulty.get_id(), "set": PlayDifficulty.set_id}])


func _open_settings() -> void:
	over(SettingsScript.new())


func _open_report() -> void:
	var report := Control.new()
	report.set_script(ParentReportScript)
	report.set("skip_gate", true)
	over(report)


## Learning help (age, Arabic level), apart from the ride's speed.
func _open_learning_settings() -> void:
	over(LearningSettingsScript.new())


func _open_family() -> void:
	var corner := Control.new()
	corner.set_script(FamilyCornerScript)
	corner.connect("mode_changed", func() -> void: changed.emit())
	over(corner)


## "গেমের যাত্রা": the whole game at a glance for a parent.
func _open_game_journey() -> void:
	var screen := Control.new()
	screen.name = "GameJourney"
	screen.set_script(GameJourneyScript)
	over(screen)


func _toggle_all_stages() -> void:
	ListenManager.set_all_unlocked(not ListenManager.is_all_unlocked())
	_refresh()
	changed.emit()


func _ask_wipe() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "অগ্রগতি মোছার আগে")
	gate.connect("passed", func() -> void:
		var sure: Control = ConfirmPopup.new("সব অগ্রগতি মুছে যাবে?",
			"যা শেখা হয়েছে, তারা, পুরস্কার আর তাতে খোলা জিনিস মুছে যাবে। নাম, চরিত্র আর সেটিংস থাকবে। পরে \"অগ্রগতি ফেরান\" দিয়ে ফেরানো যাবে।", "মুছুন")
		sure.connect("agreed", _wipe)
		over(sure))
	over(gate)


func _ask_restore() -> void:
	var sure: Control = ConfirmPopup.new("আগের অগ্রগতি ফেরাবেন?",
		"মোছার আগে যা ছিল সব ফিরে আসবে। এখনকার অগ্রগতি তার জায়গায় রাখা থাকবে।", "ফেরান")
	sure.connect("agreed", _restore)
	over(sure)


func _wipe() -> void:
	_start_again(ProgressStore.wipe())


func _restore() -> void:
	_start_again(ProgressStore.restore())


## The home screen opens anew with the progress there is now.
func _start_again(done: bool) -> void:
	if not done:
		over(ConfirmPopup.new("হলো না", "ফোনে কপি রাখা যায়নি, তাই কিছু বদলানো হয়নি। একটু জায়গা খালি করে আবার চেষ্টা করুন।", "আচ্ছা"))
		return
	changed.emit()
	if get_tree().current_scene and get_tree().current_scene.scene_file_path == "res://scenes/main_menu.tscn":
		SceneManager.change_scene("res://scenes/main_menu.tscn")
	else:
		_refresh()
