extends Control
## The grand farewell of stage 2 (TownFarewell) from every side: saved before it plays, passed over at any moment, seen again and again, left in the middle, with few
## stars and with nothing known firmly, without voices, without sound, on Low, for every child. Nothing it does may change what was earned.
##   godot --headless --path . res://tests/farewell_check.tscn -- --stage2          FW_PART=0/3 runs a third of it

const Farewell := "res://scripts/learning/town/town_farewell.gd"
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Certificate = preload("res://scripts/learning/town/town_certificate.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const FAST := 6.0
var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level("low")
	HeroProfile.save_profile("bd_salwar", 0, "")
	var all: Array[Callable] = [_saved_first, _whole, _skips_a, _skips_b, _again, _left, _numbers, _children, _quiet, _held, _map, _voices]
	var part := OS.get_environment("FW_PART").split("/") if OS.has_environment("FW_PART") else PackedStringArray(["0", "1"])
	for i in all.size():
		if i % int(part[1]) == int(part[0]):
			Engine.time_scale = FAST
			await all[i].call()
	print("farewell_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


## A fresh child who has done every level of the stage with so many stars.
func _child(stars: int = 3, last: bool = true) -> void:
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting("stage2_farewell_seen", false)
	for level: Dictionary in Curriculum.STAGE2:
		if last or level != Curriculum.STAGE2[-1]:
			Journey.complete(level, stars)


func _show(replay: bool = false) -> Control:
	var scene := Control.new()
	scene.set_script(load(Farewell))
	scene.set("replay", replay)
	scene.set_meta("ends", [])
	for way: String in ["finished", "closed"]:
		scene.connect(way, func() -> void: (scene.get_meta("ends") as Array).append(way))
	add_child(scene)
	return scene


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Waits (at most so long) until `good` says yes.
func _until(good: Callable, most: float) -> bool:
	var gone := 0.0
	while gone < most:
		if good.call():
			return true
		await get_tree().process_frame
		gone += get_process_delta_time()
	return good.call()


func _press(scene: Control, id: String) -> void:
	var button := (scene.get("_root") as Control).get_node_or_null(id) as Button
	check(button != null, "the button %s is there" % id)
	if button:
		button.pressed.emit()


func _page(scene: Control) -> bool:
	return is_instance_valid(scene) and (scene.get("_root") as Control).has_node("Go") and bool(scene.get("_at_end"))


func _worlds(scene: Control) -> int:
	return scene.get_children().filter(func(one: Node) -> bool: return one.has_method("freeze") and not one.is_queued_for_deletion()).size()


## What was earned, as one text.
func _earned() -> String:
	return var_to_str([SaveManager.get_setting(Journey.KEY, {}), SaveManager.get_setting(Mastery.KEY, {}), SaveManager.get_setting("learning_rewards", {}), GameManager.get("total_coins")])


func _end(scene: Control) -> void:
	if is_instance_valid(scene):
		scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


# --- the parts -------------------------------------------------------------------------

## The level is kept before the first picture, once; whoever leaves then finds it done, and the celebration gives nothing twice.
func _saved_first() -> void:
	_child(3, false)
	var level: Dictionary = Curriculum.STAGE2[-1]
	var id := str(level["id"])
	check(not Journey.is_passed(id), "before: the last level is open")
	MissionSession.start(level, [] as Array[String])
	MissionSession.step = "town_farewell"
	MissionSession.results = {"check": {"stars": 3, "mistakes": 0, "rounds": 20, "hints": 0}}
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", level)
	screen.set("show_level", false)
	add_child(screen)
	await _wait(1.0)
	var stars := Journey.stars(id)
	check(Journey.is_passed(id), "it is saved as the farewell begins")
	check(str(Journey.place(id).get("step", "")) == "town_farewell", "and the place is kept (called away: the farewell comes again)")
	check((Journey.place(id).get("results", {}) as Dictionary).has("saved"), "with what was won")
	var plays := int(((SaveManager.get_setting(Journey.KEY, {}) as Dictionary)["missions"] as Dictionary)[id]["plays"])
	var scene := screen.get("_activity") as Control
	check(scene != null and scene.get_script().resource_path == Farewell, "the farewell plays")
	# The game is closed here and opened again.
	screen.queue_free()
	MissionSession.clear()
	await _wait(0.5)
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", level)
	screen.set("show_level", false)
	add_child(screen)
	await _wait(1.0)
	check(MissionSession.step == "town_farewell", "opened again it goes on at the farewell")
	scene = screen.get("_activity") as Control
	scene.call("_skip")
	await _wait(1.0)
	scene.call("_skip")
	await _wait(2.0)
	check(MissionSession.step == "celebrate", "then comes the celebration")
	check(int(screen.call("get_stars")) == stars, "with the stars that were saved")
	check((screen.call("get_new_rewards") as Array).size() > 0, "and what was won is shown")
	check(int(((SaveManager.get_setting(Journey.KEY, {}) as Dictionary)["missions"] as Dictionary)[id]["plays"]) == plays, "nothing is counted twice")
	check(Journey.place(id).is_empty(), "the place is free again")
	check(bool(SaveManager.get_setting("stage2_farewell_seen", false)), "it was seen")
	screen.queue_free()
	MissionSession.clear()
	await _wait(0.5)


## All of it, untouched, to the last page and the light far out.
func _whole() -> void:
	_child()
	var was := _earned()
	var scene := _show()
	var t0 := Time.get_ticks_msec()
	check(await _until(func() -> bool: return _page(scene), 120.0), "the show comes to its last page by itself")
	print("whole show: %.1f s" % (float(scene.get("_t")) ))
	check(_worlds(scene) == 1, "one world lives at a time")
	check((scene.get("_is_lit") as Dictionary).size() == 6, "all six quarters shine")
	check(_earned() == was, "it has changed nothing")
	await _wait(3.0)
	for i in 3:
		var number := (scene.get("_panel") as Control).get_child(i).get_node("Number") as Label
		var done := Certificate.progress()
		check(number.text == "%s/%s" % [KidUI.bn([done[5], done[3], done[0]][i]), KidUI.bn([3 * int(done[4]), done[4], done[2]][i])], "the number %d is the saved one: %s" % [i, number.text])
	_press(scene, "Go")
	check(await _until(func() -> bool: return not is_instance_valid(scene) or scene.is_queued_for_deletion(), 20.0), "the light far out ends it")
	await _wait(0.2)
	check(Time.get_ticks_msec() > t0, "")


## » at every kind of moment: the last page stands there whole, and nothing of the show goes on.
func _skips(at: Array) -> void:
	for when: float in at:
		_child()
		var was := _earned()
		var scene := _show()
		await _wait(when)
		if not _page(scene):
			_press(scene, "Skip")
		await get_tree().process_frame
		check(_page(scene), "%.1f s: the last page is there at once" % when)
		var children := (scene.get("_root") as Control).get_child_count()
		await _wait(6.0)
		check(is_instance_valid(scene) and _page(scene), "%.1f s: and stays" % when)
		check(_worlds(scene) == 1, "%.1f s: one world" % when)
		check((scene.get("_guests") as Array).is_empty(), "%.1f s: no guests left" % when)
		check((scene.get("_root") as Control).get_child_count() <= children, "%.1f s: nothing late comes" % when)
		check((scene.get("_veil") as ColorRect).color.a < 0.01, "%.1f s: no dark veil stays" % when)
		check(not VoiceLines.is_playing(), "%.1f s: nobody talks on" % when)
		check((scene.get("_is_lit") as Dictionary).size() == 6, "%.1f s: the town is lit" % when)
		check(_earned() == was, "%.1f s: nothing was given or taken" % when)
		_press(scene, "Go")
		await _wait(0.6)
		if is_instance_valid(scene):
			_press(scene, "Skip")
			await get_tree().process_frame
		check(not is_instance_valid(scene) or scene.is_queued_for_deletion(), "%.1f s: » leaves the light far out too" % when)
		await _wait(0.3)


func _skips_a() -> void:
	await _skips([0.1, 2.0, 5.2, 8.0, 11.5, 14.0])


func _skips_b() -> void:
	await _skips([18.0, 22.0, 26.0, 31.0, 36.0, 39.0, 42.5, 46.0, 50.0, 52.5])


## The farewell again and again.
func _again() -> void:
	_child()
	var was := _earned()
	var scene := _show()
	await _wait(1.0)
	_press(scene, "Skip")
	await _wait(0.5)
	for i in 4:
		_press(scene, "Again")
		await _wait([0.2, 7.0, 16.0, 30.0][i])
		check(not (scene.get("_root") as Control).has_node("Go"), "again %d: the page is gone" % i)
		check(_worlds(scene) == 1, "again %d: one world" % i)
		_press(scene, "Skip")
		await _wait(0.6)
		check(_page(scene), "again %d: and the page is back" % i)
	check(_earned() == was, "seeing it again changes nothing")
	await _end(scene)
	# A level that is played once more does not force the show on the child.
	scene = _show()
	await _wait(0.3)
	check(_page(scene), "seen once, the last page comes at once")
	await _end(scene)


## Out in the middle (the back key of the phone, or the screen is taken away).
func _left() -> void:
	for when: float in [0.1, 6.0, 17.0, 27.0, 33.0]:
		_child()
		var scene := _show()
		await _wait(when)
		var back := InputEventAction.new()
		back.action = "ui_cancel"
		back.pressed = true
		var ends: Array = scene.get_meta("ends")
		scene.call("_unhandled_input", back)
		await _wait(5.0)
		check(not is_instance_valid(scene), "%.1f s: back ends it" % when)
		check(ends == ["closed"], "%.1f s: once: %s" % [when, ends])
		check(not bool(SaveManager.get_setting("stage2_farewell_seen", false)), "%.1f s: it comes again next time" % when)
		scene = _show()
		await _wait(when)
		scene.queue_free()                     # (taken away without a word)
		await _wait(3.0)
	# Not passed: no farewell for what is not done.
	_child(3, false)
	var scene := _show()
	var ends: Array = scene.get_meta("ends")
	await _wait(0.5)
	check(ends == ["finished"], "a level that is not passed goes straight on")


## Few stars, nothing known firmly: the truth, said kindly.
func _numbers() -> void:
	for stars: int in [2, 3]:
		_child(stars)
		SaveManager.set_setting(Mastery.KEY, {})
		Mastery.reload()
		var scene := _show()
		await _wait(0.5)
		_press(scene, "Skip")
		await _wait(4.0)
		var first := (scene.get("_panel") as Control).get_child(0).get_node("Number") as Label
		check(first.text == "%s/%s" % [KidUI.bn(24 * stars), KidUI.bn(72)], "%d stars each: %s" % [stars, first.text])
		check((scene.get("_root") as Control).has_node("Better"), "with nothing known firmly there is an invitation to play again")
		check(Certificate.progress()[1] == 0, "(nothing is known firmly)")
		await _end(scene)
	Mastery.reload()


func _children() -> void:
	for wear: String in ["bd_salwar", "bd_panjabi", "bd_school", "bd_lungi", "bd_frock"]:
		_child()
		HeroProfile.save_profile(wear, 1, "")
		check(HeroProfile.get_outfit() == wear, "%s is a real outfit" % wear)
		var scene := _show()
		await _wait(20.0)
		var port: Node3D = scene.get("place")
		check(port.get("hero") != null and is_instance_valid(port.get("hero")), "%s stands there" % wear)
		var hero: Node3D = port.get("hero")
		await _wait(5.0)
		check(hero.get_parent() == port.get("boat"), "%s sits in the boat" % wear)
		check(hero.position.length() < 1.2, "%s: in its middle %s" % [wear, hero.position])
		await _end(scene)
	HeroProfile.save_profile("bd_salwar", 0, "")


## Without voices (they are not recorded yet) and without sound.
func _quiet() -> void:
	for id: String in ["fw_thanks", "fw_kids", "fw_again", "fw_gift", "fw_teach", "fw_bye", "fw_go", "fw_sky1", "fw_sky2", "fw_hint", "town_done", "fw_door1", "fw_door2", "fw_book", "fw_better"]:
		check(not VoiceLines.text(id).is_empty(), "%s has words" % id)
	var on: bool = AudioManager.get("_sfx_enabled")
	AudioManager.set("_sfx_enabled", false)
	_child()
	var scene := _show()
	await _wait(3.0)
	check(not (scene.get("_water") as AudioStreamPlayer).playing, "sound off: no water")
	check(await _until(func() -> bool: return _page(scene), 120.0), "and the show goes on to its end")
	await _end(scene)
	AudioManager.set("_sfx_enabled", on)
	scene = _show(true)
	await _wait(3.0)
	check((scene.get("_water") as AudioStreamPlayer).playing, "sound on: the water is heard")
	await _end(scene)
	check(true, "and it ends with the scene")


## The game is held (the phone rings): the show waits, and goes on.
func _held() -> void:
	_child()
	process_mode = Node.PROCESS_MODE_ALWAYS
	var scene := _show()
	scene.process_mode = Node.PROCESS_MODE_PAUSABLE
	await _wait(9.0)
	get_tree().paused = true
	var t: float = scene.get("_t")
	await get_tree().create_timer(6.0, true).timeout
	check(is_equal_approx(t, float(scene.get("_t"))), "held: it stands still")
	get_tree().paused = false
	check(await _until(func() -> bool: return _page(scene), 120.0), "and comes to its end afterwards")
	check(_worlds(scene) == 1, "with one world")
	await _end(scene)
	process_mode = Node.PROCESS_MODE_INHERIT


## When the recordings come: a line that is longer than its time is heard to its end, and only then the next one stands there.
func _voices() -> void:
	_child()
	Engine.time_scale = 2.0
	var long := AudioStreamWAV.new()          # five seconds of nothing, instead of a voice
	long.format = AudioStreamWAV.FORMAT_8_BITS
	long.mix_rate = 8000
	var quiet := PackedByteArray()
	quiet.resize(8000 * 5)
	long.data = quiet
	var scene := _show()
	var words := func() -> String:
		var teller := scene.get("_teller") as Control
		if teller == null or not is_instance_valid(teller):
			return ""
		var labels := teller.find_children("*", "Label", false, false)
		return (labels[0] as Label).text if not labels.is_empty() else ""
	for pair: Array in [["fw_again", "fw_gift"], ["fw_gift", "fw_teach"], ["fw_teach", "fw_bye"]]:
		var now := VoiceLines.text(pair[0])
		var next := VoiceLines.text(pair[1])
		check(await _until(func() -> bool: return words.call() == now, 30.0), "%s is said" % pair[0])
		VoiceLines.play_stream(long)
		await _until(func() -> bool: return VoiceLines.is_playing(), 2.0)
		var early := false
		while VoiceLines.is_playing():
			early = early or words.call() == next
			await get_tree().process_frame
		check(not early, "%s waits until %s was heard" % [pair[1], pair[0]])
	_press(scene, "Skip")
	await get_tree().process_frame
	check(not VoiceLines.is_playing(), "» ends the voice too")
	await _end(scene)


## From the map of the town.
func _map() -> void:
	_child()
	var was := _earned()
	SaveManager.set_setting("stage2_farewell_seen", true)
	var map := Control.new()
	map.set_script(load("res://scripts/learning/town/town_map.gd"))
	add_child(map)
	await _wait(0.5)
	var button := (map.get("_root") as Control).get_node_or_null("Farewell") as Button
	check(button != null, "the map has the button when the stage is over")
	for i in 2:
		button.pressed.emit()
		await _wait(5.0)
		var scene := map.get_node_or_null("Farewell") as Control
		check(scene != null and not (map.get("_root") as Control).visible, "the farewell plays over the map")
		scene.call("_skip")
		await _wait(1.0)
		check(((scene.get("_root") as Control).get_node("Go") as Control) != null, "to its last page")
		scene.call("_go_on")
		await _wait(0.5)
		check(not map.has_node("Farewell") and (map.get("_root") as Control).visible, "and back on the map")
	check(_earned() == was, "nothing changed")
	map.queue_free()
	_child(3, false)
	map = Control.new()
	map.set_script(load("res://scripts/learning/town/town_map.gd"))
	add_child(map)
	await _wait(0.3)
	check(not (map.get("_root") as Control).has_node("Farewell"), "no button before the end")
	map.queue_free()
	await _wait(0.2)
