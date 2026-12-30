extends "res://tests/monkey_check.gd"
## Batch 06: all 78 levels from their first step to their stars, one after the other in one screen, played by a hand (which is told what is right: this shows that every level can be finished and passes on to the next one,
## not that a child learns). The run in the 3D world is another scene and is stepped over; it is counted. Needs a window (writing is measured in the picture).
##   WW_PART=0/20  or  WW_ONLY=s1_l04,s1_l17      godot --path . --resolution 1280x720 res://tests/whole_way.tscn

var _runs := 0
var _probes: Array = []      # [weak reference, who and where]


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	Engine.time_scale = 8.0
	var part := OS.get_environment("WW_PART").split("/") if OS.has_environment("WW_PART") else PackedStringArray(["0", "1"])
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	var only := OS.get_environment("WW_ONLY").split(",", false)
	for i in all.size():
		if only.has(str(all[i]["id"])) or only.is_empty() and i % int(part[1]) == int(part[0]):
			seed(i)
			Past.fresh()
			for k in i:
				Journey.complete(all[k], 3)
			await _level(all[i], all[i + 1] if i + 1 < all.size() else {})
	print("whole_way: %d passed, %d failed (runs stepped over: %d)" % [_passed, _failed, _runs])
	get_tree().quit(mini(1, _failed))


func _level(entry: Dictionary, next: Dictionary) -> void:
	var id := str(entry["id"])
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	add_child(screen)
	var began := Time.get_ticks_msec()
	var seen: Array[String] = []
	var still := 0.0
	var t := 0.0
	while is_instance_valid(screen) and still < 320.0:
		await _wait(0.4)
		still += 0.4
		t += 0.4
		if not MissionSession.is_active():
			break
		_mark()
		if seen.is_empty() or seen[-1] != MissionSession.step:
			seen.append(MissionSession.step)
			still = 0.0
		if MissionSession.step == "celebrate":
			await _wait(3.0)
			break
		var now: Variant = screen.get("_activity")
		if is_instance_valid(now) and (now as Node).is_inside_tree() and not (now as Node).is_queued_for_deletion():
			hand.call("play", MissionSession.step, now)
		elif MissionSession.step == "run":
			_runs += 1
			screen.call("_next_step")
		else:
			var go := screen.find_child("Go", true, false) as BaseButton
			if go and go.is_visible_in_tree():
				go.pressed.emit()
	var steps: Array = entry["steps"]
	check(MissionSession.step == "celebrate", "%s stands still at %s" % [id, MissionSession.step])
	check(steps.slice(0, steps.find("celebrate")).all(func(s: String) -> bool: return seen.has(s)), "%s: every step was seen" % id, seen)
	check(Journey.is_passed(id), "%s is passed" % id, Journey.stars(id))
	check(next.is_empty() or Journey.recommended().get("id", "") == next["id"], "%s: %s is the next one" % [id, next.get("id", "")], Journey.recommended().get("id", ""))
	print("LEVEL %s stars %d, %.0f s of the game, %.0f s here" % [id, Journey.stars(id), t, (Time.get_ticks_msec() - began) / 1000.0])
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
	# Batch 08.6: the level is gone, so must be the books of all animals and people in it (one that holds itself, or two that hold each other, stay for ever, and with them the script of the game).
	await _wait(16.0)
	var held := {}
	for one: Array in _probes:
		if (one[0] as WeakRef).get_ref():
			held[one[1]] = int(held.get(one[1], 0)) + 1
	check(held.is_empty(), "%s: all who moved in it (%d) are let go" % [id, _probes.size()], held)
	_probes.clear()


func _mark() -> void:
	for node: Node in screen.find_children("*", "Node3D", true, false):
		if node.get_script() and (node.get_script() as Script).resource_path.ends_with("world/animals.gd"):
			for one: Dictionary in node.get("list"):
				if not one.has("probe"):
					one["probe"] = RefCounted.new()
					_probes.append([weakref(one["probe"]), "%s (%s) in %s" % [one["kind"], one["do"], MissionSession.step]])
