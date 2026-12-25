extends Node
## Script check (not part of the game; left out of every export).
##
## 1) Loads every .gd under res://scripts and fails if one does not compile.
## 2) Every "res://..." file named in the scripts, scenes and project settings
##    must exist, so nothing the game asks for was left out of the project.
## 3) Nothing of the children's letters game may be here: it is another game.
## Run: godot --headless --path . res://tests/script_check.tscn

const OTHER_GAME := ["res://scripts/learning", "res://scripts/story", "res://scripts/family",
	"res://assets/Audio/letters", "res://assets/Audio/voice_bn"]
## Files the game only uses when they are there (it looks before it loads).
const OPTIONAL := []

var _failed: Array[String] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var paths: Array[String] = []
	_collect("res://scripts", ".gd", paths)
	for path in paths:
		var script := load(path) as Script
		if script == null or not script.can_instantiate():
			_failed.append("does not compile: " + path)
	print("script_check: %d scripts loaded" % paths.size())
	_collect("res://scenes", ".tscn", paths)
	paths.append("res://project.godot")
	var regex := RegEx.create_from_string("res://[A-Za-z0-9_\\-./ ]+\\.[a-z0-9]+")
	var named := {}
	for path in paths:
		for found in regex.search_all(FileAccess.get_file_as_string(path)):
			named[found.get_string()] = path
	for file: String in named:
		if not FileAccess.file_exists(file) and not ResourceLoader.exists(file) and not OPTIONAL.has(file):
			_failed.append("missing file: %s (named in %s)" % [file, named[file]])
	print("script_check: %d named files looked up" % named.size())
	for dir: String in OTHER_GAME:
		if DirAccess.dir_exists_absolute(dir):
			_failed.append("belongs to the letters game: " + dir)
	for line in _failed:
		printerr("script_check: FAILED ", line)
	print("script_check: %d failed" % _failed.size())
	get_tree().quit(1 if not _failed.is_empty() else 0)


func _collect(dir_path: String, ending: String, out: Array[String]) -> void:
	for file in DirAccess.get_files_at(dir_path):
		if file.ends_with(ending):
			out.append(dir_path.path_join(file))
	for sub in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), ending, out)
