extends Node
## Test only: pictures of "my village" with everything earned and a laid out garden of the child's own pieces.
##   SHOT_DIR=<folder> SHOT_TAG=<tag> SHOT_LEVEL=low|medium|high SHOT_TIMES=day,evening,night,rain,morning
##   SHOT_VIEW=ui (the page as the child sees it) | world (the 3D alone, large) | pieces (every piece in rows)
##   SHOT_GROW=0..17 missions done (all by default)  SHOT_LIVE=1 places a few things one after another (with --write-movie)

const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const LAYOUT := [["hut", 480.0, 330.0], ["mango_tree", 300.0, 300.0], ["hero", 760.0, 470.0], ["flower_garden", 640.0, 420.0], ["tubewell", 560.0, 380.0], ["hen", 700.0, 390.0],
	["fence", 360.0, 380.0], ["pot", 520.0, 420.0], ["cow", 880.0, 360.0], ["lantern_post", 960.0, 420.0], ["letter:02_ba", 840.0, 500.0], ["nagordola", 1060.0, 330.0], ["lotus_pond", 1100.0, 460.0],
	["haystack", 1220.0, 350.0], ["village_house", 700.0, 290.0], ["swing", 1000.0, 520.0]]


func _arg(name: String, fallback: String) -> String:
	var value := OS.get_environment(name)
	return fallback if value.is_empty() else value


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(20261224)
	GraphicsSettings.set_level(_arg("SHOT_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	HeroProfile.save_profile("bd_salwar", 1, "আয়েশা")
	var got := {}
	var grow := int(_arg("SHOT_GROW", "17"))
	for story: Array in [VillageStory.STORY, VillageStory.STORY2, VillageStory.STORY3, VillageStory.STORY4, VillageStory.STORY5, VillageStory.STORY6, VillageStory.STORY7] if grow >= 17 else [VillageStory.STORY]:
		for step: Array in story:
			if int(step[1]) <= grow:
				Rewards.grant(str(step[0]))
	for id: String in VillagePieces.PIECES:
		if int(VillagePieces.PIECES[id][1]) < 0:
			Rewards.grant(id)
	var what := _arg("SHOT_VIEW", "ui")
	var live := not _arg("SHOT_LIVE", "").is_empty()
	SaveManager.set_setting("my_village", {"pieces": [] if what == "pieces" else (LAYOUT.slice(0, 4) if live else LAYOUT.duplicate(true))})
	var page: Control = load("res://scripts/ui/my_village.gd").new()
	get_tree().root.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var view: Control = page.find_child("VillageView", true, false)
	if what != "ui":
		view.get_parent().remove_child(view)
		get_tree().root.add_child(view)
		view.position = Vector2.ZERO
		view.size = Vector2(1920, 1080) if what == "pieces" else Vector2(1920, 726)
		page.hide()
	if what == "pieces":
		var n := 0
		for id: String in VillagePieces.ORDER + ["letter:02_ba"]:
			view.call("_place_for_test", id, n) if view.has_method("_place_for_test") else _row(view, id, n)
			n += 1
	await get_tree().create_timer(2.5).timeout
	for time: String in _arg("SHOT_TIMES", "day").split(","):
		view.call("set_time", time)
		await get_tree().create_timer(float(_arg("SHOT_WAIT", "2.0"))).timeout
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(_arg("SHOT_DIR", "user://shots"))
		get_viewport().get_texture().get_image().save_png("%s/%s_village_%s_%s_%s.png" % [_arg("SHOT_DIR", "user://shots"), _arg("SHOT_TAG", "now"), what, time, _arg("SHOT_LEVEL", "high")])
	if live:
		await _live(page, view)
	print("village_shots: done")
	get_tree().quit()


func _row(view: Control, id: String, n: int) -> void:
	var node: Node3D = view.get("world").call("add_piece", id, 0.0, 0.0)
	node.position = Vector3(-10.0 + 2.6 * float(n % 9), 0.0, -5.0 + 3.4 * float(n / 9))
	node.rotation.y = 0.3


## A child's visit: choose a thing, look, put it down, move it, send the hero for a walk, let it get dark.
func _live(page: Control, view: Control) -> void:
	for item: Array in LAYOUT.slice(4):
		page.call("_on_tile_pressed", item[0])
		await get_tree().create_timer(0.35).timeout
		var at: Vector2 = view.get("stage").call("project", view.get("world").call("to_world", item[1], item[2]))
		_tap(view, at, true)
		await get_tree().create_timer(0.05).timeout
		_tap(view, at, false)
		await get_tree().create_timer(0.75).timeout
		page.call("_on_tile_pressed", item[0])
	for time: String in ["evening", "night", "rain", "day"]:
		page.call("_set_time", time)
		await get_tree().create_timer(3.0).timeout


func _tap(view: Control, at: Vector2, down: bool) -> void:
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = down
	tap.position = at
	view.call("_gui_input", tap)
