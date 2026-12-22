extends RefCounted
## Tutorial - which of Doel's "how to play" tours the child has seen.
##
## Each tour plays once, the first time its screen opens: the home, the
## map, a mission's steps, the run, My Qaida, and the first time of every
## game (a hand shows the move at once). Doel's "?" button on the home plays
## the home tour again, and a grown-up can show every tour again from
## "গেমের যাত্রা" in the grown-ups' corner.
##
## Saved in the setting "tutorials_seen": {tour id: true}.
##
## Test scenes (res://tests/...) start with the tours off, so the checks
## that tap through the game are not stopped by them; a test that checks
## the tours turns them on with `force_on`.

const KEY := "tutorials_seen"

## Tours: "home", "map", "mission", "run", "qaida", "game_<activity id>".
static var force_on: bool = false


## Tours are shown here (not in a test scene, unless a test asks for them).
static func active() -> bool:
	if force_on:
		return true
	return not _in_test()


static var _test_run: int = -1


## Started with a test scene (godot ... res://tests/<name>.tscn).
static func _in_test() -> bool:
	if _test_run < 0:
		_test_run = 0
		for arg in OS.get_cmdline_args():
			if arg.begins_with("res://tests/"):
				_test_run = 1
		var tree := Engine.get_main_loop() as SceneTree
		if tree and tree.current_scene and tree.current_scene.scene_file_path.begins_with("res://tests/"):
			_test_run = 1
	return _test_run == 1


static func seen(id: String) -> bool:
	var data: Variant = SaveManager.get_setting(KEY, {})
	return data is Dictionary and bool((data as Dictionary).get(id, false))


## True when the tour should play now (tours on, not seen yet).
static func due(id: String) -> bool:
	return active() and not seen(id)


static func mark(id: String) -> void:
	var data: Variant = SaveManager.get_setting(KEY, {})
	var dict: Dictionary = (data as Dictionary).duplicate() if data is Dictionary else {}
	dict[id] = true
	SaveManager.set_setting(KEY, dict)


## Every tour plays again (a grown-up's choice).
static func reset_all() -> void:
	SaveManager.set_setting(KEY, {})


static func seen_count() -> int:
	var data: Variant = SaveManager.get_setting(KEY, {})
	return (data as Dictionary).size() if data is Dictionary else 0
