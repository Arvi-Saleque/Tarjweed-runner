extends Node
## Script check for CI (not part of the game; left out of every export).
##
## 1) Loads every .gd under res://scripts and fails if one does not compile.
## 2) Opens the new kid screens one after another for a few frames (hero
##    maker, picture album, every story picture, bridge game, goodbye card,
##    stage map, grown-ups' report, doel's nest, my village, letter magic)
##    so their _ready/_draw code runs once.
## Run: godot --headless --path . res://tests/script_check.tscn
## CI also fails when the output has "SCRIPT ERROR".

const STORY_KINDS := [
	"village_calm", "storm", "letters_gone", "doel_meets_hero", "paddy",
	"ghat", "tea", "forest", "fair", "beach", "letters_home", "night_sleep",
	"doel_yawn", "celebrate", "ramadan_moon", "iftar", "eid_morning",
	"eid_gift_gold", "eid_gift_emerald", "eid_adha", "teacher",
]
## Gregorian date -> festival expected from the tabular Hijri calendar with
## Bangladesh's one-day lag (scripts/family/festival.gd).
const FESTIVAL_DATES := [
	[{"year": 2027, "month": 2, "day": 20}, "ramadan"],
	[{"year": 2027, "month": 3, "day": 11}, "eid_fitr"],
	[{"year": 2027, "month": 5, "day": 18}, "eid_adha"],
	[{"year": 2026, "month": 12, "day": 13}, ""],
]
const OUTFITS := ["bd_panjabi", "bd_lungi", "bd_school", "bd_salwar", "bd_frock", "bd_school_girl"]

var _failed: Array[String] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var paths: Array[String] = []
	_collect("res://scripts", paths)
	for path in paths:
		var script := load(path) as Script
		if script == null or not script.can_instantiate():
			_failed.append(path)
	print("script_check: %d scripts loaded, %d failed" % [paths.size(), _failed.size()])

	var Festival: Script = load("res://scripts/family/festival.gd")
	for item in FESTIVAL_DATES:
		var got := str(Festival.call("festival_for_date", item[0]))
		print("script_check: festival %s -> '%s'" % [item[0], got])
		if got != str(item[1]):
			_failed.append("festival date %s gave '%s', expected '%s'" % [item[0], got, item[1]])
	Festival.call("give_gift", "eid_gold")
	Festival.call("give_gift", "eid_emerald")
	Festival.call("give_gift", "ramadan_lantern")

	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	for outfit in OUTFITS:
		HeroProfile.call("save_profile", outfit, 2, "আয়েশা")
		await _show("res://scripts/ui/hero_creator.gd", {}, 6)
	for kind in STORY_KINDS:
		await _show("res://scripts/ui/story_scene.gd", {"pages": [[kind, "পরীক্ষা"]]}, 3)
	for album_page in [1, 2, 3, 4]:
		await _show("res://scripts/ui/letter_album.gd", {"page": album_page}, 3)
	for stage in [1, 2]:
		await _show("res://scripts/ui/bridge_finale.gd", {"stage": stage}, 10)
	await _show("res://scripts/ui/goodbye_card.gd", {}, 6)
	await _show("res://scripts/ui/stage_map.gd", {}, 8)

	# Batch 5: family corner screens, festival map and road decor.
	await _show("res://scripts/ui/family_corner.gd", {}, 4)
	await _show("res://scripts/ui/teacher_mode.gd", {}, 4)
	await _show("res://scripts/ui/home_hunt_card.gd", {}, 4)
	for stage in [1, 5, 6]:
		await _show("res://scripts/ui/certificate_card.gd", {"stage": stage}, 4)
	var FamilyPlay: Script = load("res://scripts/family/family_play.gd")
	for override in ["ramadan", "eid_fitr", "eid_adha", "off", "auto"]:
		SaveManager.set_setting("festival_override", override)
		FamilyPlay.call("set_mode", "turns" if override == "eid_fitr" else "grownup_says", "আব্বু")
		await _show("res://scripts/ui/stage_map.gd", {}, 6)
		if override != "off" and override != "auto":
			var decor := Node3D.new()
			decor.set_script(load("res://scripts/world/festival_decor.gd"))
			decor.set("kind", override)
			get_tree().root.add_child(decor)
			await _frames(4)
			decor.queue_free()
	FamilyPlay.call("set_mode", "solo")

	# Batch 6: the doel's nest, "আমার গ্রাম" and the letter magic.
	ListenManager.set_all_unlocked(true)
	var DoelNest: Script = load("res://scripts/story/doel_nest.gd")
	await _show("res://scripts/ui/doel_nest_screen.gd", {}, 4)
	var nest_items: Array = []
	for kind in ["straw", "feather", "kash", "leaf", "cotton", "twig", "joba", "bokul"]:
		nest_items.append([kind, -150.0 + 40.0 * float(nest_items.size()), -20.0, 0.3])
	SaveManager.set_setting("doel_nest", {"placed": nest_items})
	print("script_check: nest earned %s, placed %s" % [DoelNest.call("get_earned_count"), DoelNest.call("get_placed").size()])
	await _show("res://scripts/ui/doel_nest_screen.gd", {}, 6)
	var all_pieces: Array = []
	var VillagePieces: Script = load("res://scripts/story/village_pieces.gd")
	for id in VillagePieces.get_script_constant_map()["ORDER"]:
		all_pieces.append([id, 200.0 + 70.0 * float(all_pieces.size()), 300.0 + 12.0 * float(all_pieces.size())])
	for letter_id in ["02_ba", "18_ain", "28_ya"]:
		all_pieces.append(["letter:" + letter_id, 400.0, 500.0])
	SaveManager.set_setting("my_village", {"pieces": all_pieces})
	await _show("res://scripts/ui/my_village.gd", {}, 6)
	SaveManager.set_setting("my_village", null)
	await _show("res://scripts/ui/my_village.gd", {}, 4)
	var magic := Control.new()
	magic.set_script(load("res://scripts/ui/letter_magic.gd"))
	get_tree().root.add_child(magic)
	await _frames(2)
	for letter_id in ["02_ba", "24_mim", "27_ha"]:
		magic.call("play", letter_id)
		await _frames(6)
	magic.queue_free()
	await _show("res://scripts/ui/stage_map.gd", {}, 6)
	ListenManager.set_all_unlocked(false)
	await _show("res://scripts/ui/parent_report.gd", {}, 4)
	var report: Script = load("res://scripts/ui/parent_report.gd")
	var page := Control.new()
	page.set_script(report)
	add_child(page)
	await _frames(2)
	if page.has_method("_build_report"):
		page.call("_build_report")
	await _frames(4)
	page.queue_free()

	# Polish batch: Bangla settings (every tab), the living village behind
	# the menu, and the star burst after a right answer.
	var settings := Control.new()
	settings.set_script(load("res://scripts/ui/settings.gd"))
	add_child(settings)
	await _frames(3)
	for tab in [1, 2, 0]:
		settings.call("_show_tab", tab)
		await _frames(2)
	settings.call("_on_close_pressed")
	await _frames(20)
	await _show("res://scripts/ui/village_backdrop.gd", {}, 6)
	var burst := Control.new()
	burst.set_script(load("res://scripts/ui/star_burst.gd"))
	add_child(burst)
	burst.call("burst", Vector2(400, 300))
	await _frames(6)
	await _show("res://scripts/ui/main_menu_screen.gd", {}, 6)

	for path in _failed:
		printerr("script_check: FAILED ", path)
	get_tree().quit(1 if not _failed.is_empty() else 0)


func _show(path: String, values: Dictionary, frames: int) -> void:
	var script := load(path) as Script
	if script == null:
		_failed.append(path)
		return
	var node := Control.new()
	node.set_script(script)
	for key in values.keys():
		node.set(key, values[key])
	get_tree().root.add_child(node)
	await _frames(frames)
	if is_instance_valid(node):
		node.queue_free()
	await _frames(1)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _collect(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for file in dir.get_files():
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	for sub in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
