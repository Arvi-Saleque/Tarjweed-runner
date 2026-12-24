extends Node
## Pictures of the pages that still have the old look, for the owner's next designs (P3 13A, 13B).
##   OLD_DIR=<folder> OLD_ONLY=bag,collection ... godot --path . --resolution 1600x900 res://tests/old_pages.tscn

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const UI := "res://scripts/ui/"

## [name, script, values, what to do then: [method, args] or a scroll in px]
var _pages: Array = [
	["bag", UI + "my_bag.gd", {}, []], ["bag_stories", UI + "my_bag.gd", {}, ["_on_tile", ["stories"]]], ["bag_certificates", UI + "my_bag.gd", {}, ["_on_tile", ["certificates"]]],
	["collection", "res://scripts/learning/collection_screen.gd", {}, []], ["collection_down", "res://scripts/learning/collection_screen.gd", {}, 900],
	["family", UI + "family_corner.gd", {}, []], ["family_together", UI + "family_corner.gd", {}, ["_on_card", ["together"]]],
	["journey", UI + "game_journey_screen.gd", {}, []], ["journey_worlds", UI + "game_journey_screen.gd", {}, 620], ["journey_steps", UI + "game_journey_screen.gd", {}, 4300], ["journey_help", UI + "game_journey_screen.gd", {}, 99999],
	["album", UI + "letter_album.gd", {}, []], ["garden", UI + "letter_garden.gd", {}, []], ["nest", UI + "doel_nest_screen.gd", {}, []], ["certificate", UI + "certificate_card.gd", {"stage": 1}, []], ["teacher", UI + "teacher_mode.gd", {}, []], ["hunt", UI + "home_hunt_card.gd", {}, []],
	["playhouse", UI + "mini_games/play_corner.gd", {}, []], ["letter_map", UI + "world_map.gd", {}, []], ["stage_sheet", UI + "stage_sheet.gd", {"stage": 1}, []], ["qaida", "res://scripts/learning/my_qaida.gd", {}, []], ["garage", UI + "garage_screen.gd", {}, []], ["report", UI + "parent_report.gd", {"skip_gate": true}, []], ["report_down", UI + "parent_report.gd", {"skip_gate": true}, 900],
	["pause", UI + "pause_menu.gd", {}, ["_on_game_paused", []]], ["game_over", UI + "game_over.gd", {}, ["_on_game_over", []]], ["level_intro", UI + "level_intro.gd", {"intro": {}}, []],
	["bridge", UI + "bridge_finale.gd", {"stage": 1}, []], ["goodbye", UI + "goodbye_card.gd", {}, []], ["story", UI + "story_scene.gd", {}, []],
]


func _ready() -> void:
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _run() -> void:
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	var left := 6
	for one: Dictionary in Curriculum.missions_of(Curriculum.MISSION_WORLDS[0]):
		if left > 0:
			Journey.complete(one, 3 if left % 3 else 2)
			left -= 1
	ListenManager.set("stage_stars", {"1": 3})
	for page: Array in _pages:
		if page[0] == "level_intro":
			page[2]["intro"] = ListenManager.get_level_intro(1, 1)
	_pages[-1][2]["pages"] = load("res://scripts/story/story_data.gd").get_pages(1, "start")
	var only := OS.get_environment("OLD_ONLY")
	for page: Array in _pages:
		if not only.is_empty() and not only.split(",").has(page[0]):
			continue
		var node: Node = load(page[1]).new()
		for key: String in page[2]:
			node.set(key, page[2][key])
		add_child(node)
		await _wait(0.9)
		if page[3] is int:
			for scroll: ScrollContainer in node.find_children("*", "ScrollContainer", true, false):
				scroll.scroll_vertical = page[3]
		elif not (page[3] as Array).is_empty():
			node.callv(page[3][0], page[3][1])
		await _wait(0.8)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("OLD_DIR"), page[0]])
		node.free()
		await _wait(0.1)
	print("old_pages: done")
	get_tree().quit()
