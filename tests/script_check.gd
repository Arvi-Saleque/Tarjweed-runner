extends Node
## Script check for CI (not part of the game; left out of every export).
##
## 1) Loads every .gd under res://scripts and fails if one does not compile.
## 2) Opens the new kid screens one after another for a few frames (hero
##    maker, picture album, every story picture, bridge game, goodbye card,
##    stage map, grown-ups' report) so their _ready/_draw code runs once.
## Run: godot --headless --path . res://tests/script_check.tscn
## CI also fails when the output has "SCRIPT ERROR".

const STORY_KINDS := [
	"village_calm", "storm", "letters_gone", "doel_meets_hero", "paddy",
	"ghat", "tea", "forest", "fair", "beach", "letters_home", "night_sleep",
	"doel_yawn", "celebrate",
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
