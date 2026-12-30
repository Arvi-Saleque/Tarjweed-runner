extends Node
## Batch 08.6: does anything pile up when a child goes in and out again and again? Home, a level of each stage, a run in the 3D world and back, always by the change of scene the game itself uses; after each round
## everything is counted at Home. The first rounds fill what is kept on purpose (meshes, materials, letters); from then on every round must end with the same numbers.
##   LC_ROUNDS=6  LC_OUT=<file .csv>      godot --path . res://tests/life_check.tscn        (a window: else no memory of pictures)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const LEVELS := [["s1_l04", "ant_help"], ["s1_l12", "kite_fly"], ["s2_l11", "shape_dials"], ["s3_l14", "mk_whirl"], ["s3_l25", ""], ["s1_l05", "water_trace"]]
const HEAD := ["static_mb", "texture_mb", "buffer_mb", "objects", "resources", "nodes", "orphans"]
var _failed := 0
var _passed := 0
var _rows: Array[Array] = []
var _probes: Array = []      # [weak reference, who, where]: one in the book of every animal and person that was seen


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _ready() -> void:
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _count() -> Array:
	return [OS.get_static_memory_usage() / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_COUNT) - _probes.size(), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]


## Something small is put into the book of everybody who moves here. When the place is gone it must be gone too: if not, the book is held by itself.
func _mark(where: String) -> void:
	for node: Node in get_tree().root.find_children("*", "Node3D", true, false):
		if node.get_script() and (node.get_script() as Script).resource_path.ends_with("world/animals.gd"):
			for one: Dictionary in node.get("list"):
				if not one.has("probe"):
					one["probe"] = RefCounted.new()
					_probes.append([weakref(one["probe"]), "%s (%s)" % [one["kind"], one["do"]], where])


func _to(scene: String) -> void:
	get_tree().paused = false
	await _until_free()
	SceneManager.change_scene(scene)
	await SceneManager.transition_finished


func _until_free() -> void:
	while SceneManager.get("_is_transitioning"):
		await get_tree().process_frame


func _run() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	for tour in ["home", "mission", "run", "map"]:
		preload("res://scripts/learning/tutorial.gd").mark(tour)
	SaveManager.set_setting("language", "bn")
	SaveManager.set_setting("letters_tutorial_done", true)
	get_tree().current_scene = null      # (this node stays over the changes of scene)
	var rounds := int(OS.get_environment("LC_ROUNDS")) if OS.has_environment("LC_ROUNDS") else 6
	for i in rounds:
		seed(7)
		for one: Array in LEVELS:
			await _to("res://scenes/main_menu.tscn")
			_mark("home")
			var entry := Curriculum.mission(one[0])
			MissionSession.clear()
			Journey.keep_place(one[0], one[1] if (entry["steps"] as Array).has(one[1]) else str(entry["steps"][1]), {})
			get_tree().root.find_child("HomeHub", true, false).call("_open_mission", entry)
			await _wait(1.2)
			_mark(one[0])
		MissionSession.clear()
		GameManager.current_mode = "listen"
		GameManager.current_listen_stage = 1
		GameManager.current_listen_level = 1
		await _to("res://scenes/game.tscn")
		await _wait(1.5)
		_mark("run")
		await _to("res://scenes/main_menu.tscn")
		ListenManager.hush_letter()
		await _wait(2.0)
		_rows.append(_count())
		print("ROUND %d  %s" % [i + 1, ", ".join(range(HEAD.size()).map(func(k: int) -> String: return "%s %.1f" % [HEAD[k], _rows[-1][k]]))])
	var from: Array = _rows[mini(2, rounds - 2)]
	for k in HEAD.size():
		var more: float = _rows[-1][k] - from[k]
		var may: float = [2.0, 0.3, 8.0, 60.0, 12.0, 25.0, 0.0][k]      # (people and animals of the village differ a little from one visit to the next)
		check(more <= may, "%s: %.1f more after %d further rounds" % [HEAD[k], more, rounds - 3])
	var left := {}
	for one: Array in _probes:
		if (one[0] as WeakRef).get_ref():
			left["%s in %s" % [one[1], one[2]]] = int(left.get("%s in %s" % [one[1], one[2]], 0)) + 1
	check(_probes.size() > 100 and left.is_empty(), "%d of those who were met (%d) are still held: %s" % [left.values().reduce(func(a: int, b: int) -> int: return a + b, 0), _probes.size(), left])
	if OS.has_environment("LC_OUT"):
		FileAccess.open(OS.get_environment("LC_OUT"), FileAccess.WRITE).store_string("round," + ",".join(HEAD) + "\n" + "\n".join(range(_rows.size()).map(func(i: int) -> String: return "%d,%s" % [i + 1, ",".join(_rows[i].map(func(v: float) -> String: return "%.1f" % v))])) + "\n")
	print("life_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))
