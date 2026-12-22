extends Node
## Saves pictures of My Village with every story milestone built
## (day, evening, night) and with only the first three. Env VILLAGE_SHOTS=<dir>.

const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")

var _dir := "/tmp/vshots"


func _ready() -> void:
	if OS.get_environment("VILLAGE_SHOTS") != "":
		_dir = OS.get_environment("VILLAGE_SHOTS")
	await _run()
	get_tree().quit()


func _seconds(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [_dir, name])
	print("VSHOT ", name)


func _open() -> Control:
	var village := Control.new()
	village.set_anchors_preset(Control.PRESET_FULL_RECT)
	village.set_script(load("res://scripts/ui/my_village.gd"))
	add_child(village)
	await _seconds(2.0)
	return village


func _run() -> void:
	var saved: Variant = SaveManager.get_setting("my_village", null)
	SaveManager.set_setting("my_village", {"pieces": [["hut", 1150.0, 380.0], ["hero", 860.0, 450.0], ["letter:02_ba", 760.0, 380.0]]})
	for entry: Array in VillageStory.STORY + VillageStory.STORY2 + VillageStory.STORY3 + VillageStory.STORY4 + VillageStory.STORY5 + VillageStory.STORY6 + VillageStory.STORY7:
		Rewards.grant(entry[0])
	var village := await _open()
	var view: Node = village.find_child("VillageView", true, false)
	for kind in ["day", "evening", "night"]:
		view.call("set_time", kind)
		await _seconds(2.5)
		await _shot("village_all_" + kind)
	# Tap the bridge and the pond: the hint names them.
	view.call("set_time", "day")
	await _seconds(1.0)
	var world: Node = view.get("world")
	var stage: Control = view.get("stage")
	var areas: Array = world.get("_areas")
	print("VAREAS ", areas.size())
	for entry: Array in areas:
		if str(entry[0]) in ["m_pond", "m_bridge", "m2_maktab", "m3_tower", "m4_school", "m5_hill", "m6_stall", "m7_minaret"]:
			var at: Vector2 = stage.call("project", entry[2])
			for pressed in [true, false]:
				var tap := InputEventMouseButton.new()
				tap.button_index = MOUSE_BUTTON_LEFT
				tap.pressed = pressed
				tap.position = at
				view.call("_gui_input", tap)
			await _seconds(0.5)
			await _shot("village_tap_" + str(entry[0]))
	village.queue_free()
	SaveManager.set_setting("my_village", saved)
