extends Node
## "নতুন করে" on the maps (only with "--open"): one level is as if never played, all others stay.
## godot --headless --path . res://tests/anew_check.tscn -- --open       (without it: no button anywhere)       AN_DIR=<folder>: pictures (needs a window)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")

var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	check(all.size() == 78, "78 levels")
	for world: String in ["letters", "joined", "murakkab"]:
		check(Journey.world_unlocked(world) == (world == "letters" or Curriculum.stage3_open()), world + " open or shut for one who has just begun")
	for entry: Dictionary in all:
		Journey.complete(entry, 3)
		for id: String in entry["new"]:
			Mastery.record(id, "visual", true, false, "", true, "t")
	for island: int in IslePlan.PART_LEVELS:
		IslePlan.win_part(island)
	var open := Curriculum.stage3_open()
	if open:
		for entry: Dictionary in all:
			var id := str(entry["id"])
			var before := Journey.done_count("letters") + Journey.done_count("joined") + Journey.done_count("murakkab")
			Journey.keep_place(id, str(entry["steps"][1]), {"a": 1})
			MissionSession.active = entry
			Journey.start_anew(entry)
			check(not Journey.is_done(id) and Journey.stars(id) == 0 and Journey.place(id).is_empty() and not MissionSession.is_active(), id + " is empty")
			check((entry["new"] as Array).all(func(one: String) -> bool: return Mastery.attempts(one) == 0), id + " letters")
			check(Rewards.keepsake(id).is_empty() or not Rewards.has(Rewards.keepsake(id)), id + " keepsake")
			check(Journey.done_count("letters") + Journey.done_count("joined") + Journey.done_count("murakkab") == before - 1, id + ": the others stay")
			check(Journey.is_unlocked(id), id + " can be played")
			Journey.complete(entry, 2)
			check(Journey.stars(id) == 2, id + " gets stars again")
			for one: String in entry["new"]:
				Mastery.record(one, "visual", true, false, "", true, "t")
	for page: Array in [["res://scripts/learning/journey_map.gd", "letters", "", 4], ["res://scripts/learning/town/town_page.gd", "", "market", 1], ["res://scripts/learning/isles/isle_page.gd", "", "gears", 1], ["res://scripts/learning/isles/isle_page.gd", "", "invent", 0]]:
		var map := Control.new()
		map.set_script(load(page[0]))
		if page[1] != "":
			map.set("world_id", page[1])
		if page[2] != "":
			map.set("area", page[2])
		add_child(map)
		await get_tree().create_timer(1.0).timeout
		map.call("select", page[3])
		await get_tree().create_timer(1.6).timeout
		if OS.has_environment("AN_DIR"):
			get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("AN_DIR"), page[1], page[2]])
		var button := map.find_child("Anew", true, false) as Button
		check((button != null) == open, "%s%s: button only when all is open" % [page[1], page[2]])
		if button:
			check(button.is_visible_in_tree(), "%s%s: button seen" % [page[1], page[2]])
			var asked: Array = []
			map.connect("mission_requested", func(entry: Dictionary) -> void: asked.append(entry))
			var id := str((map.get("_missions") as Array)[page[3]]["id"])
			button.pressed.emit()
			check(asked.size() == 1 and str(asked[0]["id"]) == id and not Journey.is_done(id), id + " begins anew by the button")
		map.queue_free()
		await get_tree().process_frame
	print("anew_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))
