extends "res://scripts/ui/kit/popup.gd"
## ParentTools - "সেটিংস" of অভিভাবক কর্নার: what a grown-up sets, and progress wiped or
## brought back. The corner itself (GrownUpCorner) does what a card asks.

const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const Festival = preload("res://scripts/family/festival.gd")
const TILE := Vector2(412, 170)

var corner: Control
var _tiles: Dictionary = {}


func _init(of: Control = null) -> void:
	corner = of
	box = Vector2(1360, 768)
	title = "বড়দের সেটিংস"
	name = "Tools"


func _fill() -> void:
	var cards: Array = [
		["time", "i_clock", "খেলার সময়", "_open_time"],
		["speed", "i_gauge", "খেলার গতি", "_open_speed"],
		["learning", "i_book2", "শেখার সেটিংস", "_open_learning_settings"],
		["stages", "i_key", "সব ধাপ খুলুন", "_toggle_all_stages"],
		["family", "i_family", "পরিবারের সাথে", "_open_family"],
		["journey", "i_map", "গেমের যাত্রা", "_open_game_journey"],
		["more", "i_sliders", "আরও সেটিংস", "_open_settings"],
		["festival", "i_flame", "উৎসবের সাজ", "_next_festival"],
		["restore", "i_restore", "অগ্রগতি ফেরান", "_ask_restore"],
	]
	for i in cards.size():
		var card: Array = cards[i]
		var tile: Button = Kit.Tile.new().setup(TILE, str(card[1]), str(card[2]))
		tile.name = "Tile_%s" % card[0]
		tile.position = Vector2(42.0 + (TILE.x + 20.0) * float(i % 3), 64.0 + (TILE.y + 18.0) * float(i / 3))
		tile.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			corner.call(str(card[3])))
		panel.add_child(tile)
		_tiles[card[0]] = tile
	var wipe: Button = Kit.PillButton.new().setup("অগ্রগতি মুছুন", "red", Vector2(380, 88), 38)
	wipe.name = "Wipe"
	wipe.position = Vector2((box.x - 380.0) * 0.5, 636)
	wipe.pressed.connect(func() -> void: corner.call("_ask_wipe"))
	panel.add_child(wipe)
	refresh()


func refresh() -> void:
	_tiles["time"].call("set_note", PlayTime.get_option_label(PlayTime.get_limit_minutes()))
	_tiles["speed"].call("set_note", PlayDifficulty.get_label(PlayDifficulty.get_id()))
	_tiles["festival"].call("set_note", Festival.get_override_label(Festival.get_override()))
	_tiles["stages"].call("set_note", "এখন সব খোলা" if ListenManager.is_all_unlocked() else "এখন ধাপে ধাপে")
	(_tiles["stages"].get("title") as Label).text = "সব ধাপ বন্ধ করুন" if ListenManager.is_all_unlocked() else "সব ধাপ খুলুন"
	var kept := ProgressStore.has_backup()
	_tiles["restore"].call("set_note", "" if kept else "রাখা কিছু নেই")
	_tiles["restore"].set("disabled", not kept)
	(_tiles["restore"].get("face") as Control).modulate = Color.WHITE if kept else Color(1, 1, 1, 0.55)
