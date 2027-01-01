extends Node
## Phase 15: every story of every stage is played by itself, and whoever has legs is watched, frame by frame: nobody walks backwards, nobody slides along standing still, nobody treads on the spot, nobody jumps
## from one place to another in front of the child, nobody turns round within one frame (behind a cut it does not count).   MV_PART=0/6  MV_ONLY=<level:step>
## godot --headless --fixed-fps 30 --path . res://tests/move_check.tscn

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const FRAME := 1.0 / 30.0
var _passed := 0
var _failed := 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	await get_tree().process_frame
	var part := OS.get_environment("MV_PART").split("/") if OS.has_environment("MV_PART") else PackedStringArray(["0", "1"])
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	for id: String in StageBook.ids().slice(3):
		all.append_array(Curriculum.missions_of(id))
	var j := -1
	for entry: Dictionary in all:
		for step: String in entry["steps"]:
			if MissionScreen.scene_of(step).is_empty():
				continue
			j += 1
			var name_ := "%s:%s" % [entry["id"], step]
			if j % int(part[1]) != int(part[0]) or OS.has_environment("MV_ONLY") and not OS.get_environment("MV_ONLY").split(",").has(name_):
				continue
			await _watch(name_, entry, step)
	print("move_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _watch(name_: String, entry: Dictionary, step: String) -> void:
	seed(5)
	var scene := Control.new()
	scene.set_script(load(MissionScreen.scene_of(step)))
	var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
	for key: String in told:
		scene.set(key, told[key])
	var over := [false]
	scene.connect("finished", func() -> void: over[0] = true)
	add_child(scene)
	var was := {}            # who -> [place, turn, camera]
	var bad := {}            # what -> [frames, first second, example]
	var t := 0.0
	var walks := 0
	var leapt := -9.0        # when the camera leapt last: whoever changes place within two frames of it does so behind a cut
	var soon: Array = []     # [when, what, how]: to be told when no cut came right after it
	while not over[0] and t < 150.0 and is_instance_valid(scene):
		await get_tree().process_frame
		if over[0] or not is_instance_valid(scene):
			break
		t += FRAME
		if fmod(t, 1.0) < FRAME:      # (time runs fast here and a voice does not: every line is cut off, the scene waits its own seconds)
			preload("res://scripts/learning/voice_lines.gd").stop()
			ListenManager.hush_letter()
		if scene.get("_can_touch") == true and fmod(t, 1.0) < FRAME:
			scene.call("_try_touch", scene.call("touch_here") if scene.has_method("touch_here") else Vector2(800, 500))
		var veil: Variant = scene.get("_veil")
		var hidden: bool = veil is ColorRect and (veil as ColorRect).color.a > 0.6
		for player: AnimationPlayer in scene.find_children("*", "AnimationPlayer", true, false):
			if not player.has_animation("Walk") and not Array(player.get_animation_list()).any(func(n: String) -> bool: return n.ends_with("/Walk")):
				continue
			var who := player.owner as Node3D if player.owner is Node3D else player.get_parent() as Node3D
			while who.get_parent() is Node3D and who.get_parent().scene_file_path != "" :      # (the whole child, not its skeleton)
				who = who.get_parent()
			if not who.is_visible_in_tree():
				was.erase(who)
				continue
			var camera := who.get_viewport().get_camera_3d()
			var eye := camera.global_position if camera else Vector3.ZERO
			var size := maxf(0.05, who.global_transform.basis.get_scale().x / 0.44)
			var now := [who.position, who.rotation.y, eye, who.global_position, who.get_parent()]
			if was.has(who) and not hidden:
				var old: Array = was[who]
				var cut: bool = (old[2] as Vector3).distance_to(eye) > 0.5 or old[4] != who.get_parent()
				var step_: Vector3 = (now[0] - old[0]) / size
				var flat := Vector2(step_.x, step_.z)
				var pace := flat.length() / FRAME
				var clip := str(player.current_animation).get_file()
				var going := clip in ["Walk", "Run"]
				if not cut:
					if flat.length() > 0.8:
						soon.append([t, "jumps", "%.1f m" % flat.length()])
					elif going and pace > 0.25:
						walks += 1
						var ahead := Vector2(sin(who.rotation.y), cos(who.rotation.y))
						if ahead.dot(flat.normalized()) < 0.5:
							_note(bad, "walks sideways or backwards", t, "%.2f" % ahead.dot(flat.normalized()))
					elif going and ((now[3] as Vector3) - (old[3] as Vector3)).length() / FRAME < 0.02:
						_note(bad, "treads on the spot", t, clip)
					elif clip == "Idle" and not _sits(scene, who) and pace > 0.35 and absf(step_.y) < 0.004:
						_note(bad, "slides", t, "%.1f m/s" % pace)
					if absf(angle_difference(now[1], old[1])) > 0.9:
						soon.append([t, "turns at once", "%.1f" % absf(angle_difference(now[1], old[1]))])
				if (old[2] as Vector3).distance_to(eye) > 0.5:
					leapt = t
			was[who] = now
		for one: Array in soon.duplicate():
			if t - one[0] > 0.09:
				soon.erase(one)
				if absf(leapt - one[0]) > 0.09:
					_note(bad, one[1], one[0], one[2])
	for what: String in bad:
		var n: Array = bad[what]
		if what in ["slides", "treads on the spot", "walks sideways or backwards"] and n[0] < 5:
			continue
		_failed += 1
		print("FAIL %s: %s (%d frames, first at %.1f s, %s)" % [name_, what, n[0], n[1], n[2]])
	_passed += 1
	print("SEEN %s %.0f s, %d walking frames%s" % [name_, t, walks, "" if over[0] else ", NOT FINISHED"])
	if is_instance_valid(scene):
		scene.free()
	await get_tree().process_frame


## In a cart or a basket one may stand still and get on all the same.
func _sits(scene: Node, who: Node3D) -> bool:
	var place: Variant = scene.get("place")
	return place is Object and place.get("own") is Dictionary and str(scene.get("area")) != "glade" and (place.get("own").get("riders", []) as Array).any(func(one: Array) -> bool: return one[0] is Node3D and one[0] == who)


func _note(bad: Dictionary, what: String, t: float, how: String) -> void:
	if not bad.has(what):
		bad[what] = [0, t, how]
	bad[what][0] += 1
