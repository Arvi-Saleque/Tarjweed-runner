extends "res://tests/monkey_check.gd"
## Which word is heard when: plays levels as different children do and lets VoiceEar judge (docs/VOICE-AND-HELP.md, part 5).
##   VC_ONLY=s1_l01,s1_l02 or VC_PART=0/10     VC_STEP=three_fish (only these steps)     VC_STAGE=1,2,3,4
##   VC_WHO=quick | normal | slow | errs | curious | idle      VC_SPEED=4     VC_OUT=<csv of all that was heard>     VC_TELL=1 (print the whole book)
## godot --headless --path . res://tests/voice_check.tscn         (writing with the finger needs a window)

const Ear = preload("res://tests/voice_ear.gd")
## seconds between two touches; wrong answers first
const WHO := {"quick": [0.3, 0.5, 0], "normal": [2.0, 4.0, 0], "slow": [9.0, 15.0, 0], "errs": [1.5, 3.0, 3], "curious": [1.5, 3.0, 1], "idle": [22.0, 26.0, 0]}
var ear: Node
var who := "normal"
var _wrong_done: Dictionary = {}


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	who = OS.get_environment("VC_WHO") if OS.has_environment("VC_WHO") else "normal"
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	if int(WHO[who][2]) > 0:
		OS.set_environment("S1_MISS", str(WHO[who][2]))
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	ear = Ear.new()
	add_child(ear)
	Engine.time_scale = float(OS.get_environment("VC_SPEED")) if OS.has_environment("VC_SPEED") else 4.0
	AudioServer.playback_speed_scale = Engine.time_scale          # (a voice takes as long as in the game, not longer)
	var part := OS.get_environment("VC_PART").split("/") if OS.has_environment("VC_PART") else PackedStringArray(["0", "1"])
	var only := OS.get_environment("VC_ONLY").split(",", false)
	var stages := OS.get_environment("VC_STAGE").split(",", false)
	var all: Array = []
	for id: String in preload("res://scripts/learning/stage_book.gd").ids():
		all.append_array(Curriculum.missions_of(id))
	for i in all.size():
		var id := str(all[i]["id"])
		if not only.is_empty() and not only.has(id) or not stages.is_empty() and not stages.has(id.substr(1, 1)) or i % int(part[1]) != int(part[0]):
			continue
		seed(int(OS.get_environment("VC_SEED")) * 1000 + i if OS.has_environment("VC_SEED") else i)
		Past.fresh()
		for k in i:
			Journey.complete(all[k], 3)
		await _play_level(all[i])
	_report()


func _play_level(entry: Dictionary) -> void:
	var id := str(entry["id"])
	var steps := OS.get_environment("VC_STEP").split(",", false)
	if not steps.is_empty():
		entry = entry.duplicate(true)
		entry["steps"] = (entry["steps"] as Array).filter(func(s: String) -> bool: return steps.has(s) or s == "celebrate")
	MissionSession.clear()
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	add_child(screen)
	ear.set("level", id)
	var step := ""
	var still := 0.0
	var next_at := 0.0
	while is_instance_valid(screen) and still < 400.0 and MissionSession.is_active():
		await get_tree().process_frame
		if not is_instance_valid(screen):
			break
		var d := get_process_delta_time()
		still += d
		next_at -= d
		if step != MissionSession.step:
			step = MissionSession.step
			still = 0.0
			next_at = 0.0
			ear.set("step", step)
			ear.call("note", "step", step)
		if step == "celebrate":
			break
		var now: Variant = screen.get("_activity")
		ear.set("game", now if is_instance_valid(now) and not (now as Node).is_queued_for_deletion() else null)
		if next_at > 0.0:
			continue
		next_at = randf_range(WHO[who][0], WHO[who][1])
		if step == "run":
			ear.call("wished", "run")
			screen.call("_next_step")
		elif is_instance_valid(now) and (now as Node).is_inside_tree() and not (now as Node).is_queued_for_deletion():
			var told: bool = now.has_method("touch_here") or now.get("_round") == null
			if told and now.get("_asking") != true:
				next_at = 0.4                       # (a story: there is nothing to think about)
			_act(step, now, told)
		else:
			var go := screen.find_child("Go", true, false) as BaseButton
			if go and go.is_visible_in_tree():
				ear.call("wished", "go")
				go.pressed.emit()
			next_at = 0.5
	check(step == "celebrate", "%s stands still at %s" % [id, step])
	print("LEVEL %s %s" % [id, who])
	ear.set("game", null)
	if is_instance_valid(screen):
		ear.call("wished", "left")
		screen.free()
	MissionSession.clear()
	await _wait(0.5)


func _act(step: String, game: Node, told: bool) -> void:
	if who == "curious" and not told:
		var doel: Variant = game.get("_doel")
		var help: Variant = doel.get("_help") if doel is Node else null
		if help is Button and (help as Button).visible and randf() < 0.7:
			ear.call("wished", "help")
			(help as Button).pressed.emit()
			return
		if randf() < 0.25 and game.get("_again") is Button and (game.get("_again") as Button).is_visible_in_tree():
			ear.call("wished", "replay")
			(game.get("_again") as Button).pressed.emit()
			return
	if int(WHO[who][2]) > 0 and not told and game.has_method("right_move") and _miss(game):
		return
	ear.call("touched")
	hand.call("play", step, game)


## A wrong touch in the games of stages 2 to 4: another thing that lies in the row of the right one.
func _miss(game: Node) -> bool:
	var move: Array = game.call("right_move")
	if move.is_empty() or move[0] == "" or game.get("_busy") == true or game.get("_round_locked") == true:
		return false
	var key := "%d_%d" % [game.get_instance_id(), int(game.get("_round"))]
	if int(_wrong_done.get(key, 0)) >= int(WHO[who][2]):
		return false
	for one: Control in game.find_children("*", "Control", true, false):
		if one.has_signal("pressed") and one.has_method("middle") and one.is_visible_in_tree() and one.get("still") != true and absf((one.call("middle") as Vector2).y - (move[1] as Vector2).y) < 30.0 \
				and (one.call("middle") as Vector2).distance_to(move[1]) > 40.0 and (one.get("item") == null or str(one.get("item")) != ""):
			_wrong_done[key] = int(_wrong_done.get(key, 0)) + 1
			ear.call("touched")
			var on: Transform2D = (game.get("board") as Control).get_global_transform()
			hand.call("_tap", on * (one.call("middle") as Vector2))
			return true
	return false


func _report() -> void:
	var rows: Array = ear.get("rows")
	var sum := {}
	for row: Array in rows:
		if row[4] in Ear.FAULTS:
			sum[row[4]] = int(sum.get(row[4], 0)) + 1
			print("FAULT %s %s r%s at %.1f s: %s: %s" % [row[1], row[2], row[3], row[0], row[4], row[5]])
		elif OS.has_environment("VC_TELL"):
			print("   %7.2f %s %s r%s %s %s" % [row[0], row[1], row[2], row[3], row[4], row[5]])
	if OS.has_environment("VC_OUT"):
		var out := FileAccess.open(OS.get_environment("VC_OUT"), FileAccess.WRITE)
		out.store_line("who,seconds,level,step,round,kind,what")
		for row: Array in rows:
			out.store_line(who + "," + ",".join(row.map(func(v: Variant) -> String: return str(v).replace(",", ";"))))
	var faults := 0
	for kind: String in sum:
		faults += int(sum[kind])
	print("voice_check: %d passed, %d failed; %d faults %s, %d lines and letters heard" % [_passed, _failed, faults, sum, rows.filter(func(r: Array) -> bool: return r[4] in ["line", "letter"]).size()])
	get_tree().quit(mini(1, _failed + faults))
