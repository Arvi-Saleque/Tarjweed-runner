extends Node
## Test only: in the full village every earned thing can be tapped, twice in a row, and is itself again afterwards
## (own size, own place). Run headless or not: the last line says "N passed, M failed".

const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var ids: Array[String] = []
	for story: Array in [VillageStory.STORY, VillageStory.STORY2, VillageStory.STORY3, VillageStory.STORY4, VillageStory.STORY5, VillageStory.STORY6, VillageStory.STORY7]:
		for step: Array in story:
			ids.append(str(step[0]))
			Rewards.grant(str(step[0]))
	Rewards.mark_seen("village")
	SaveManager.set_setting("my_village", {"pieces": [["hut", 480.0, 330.0], ["lantern_post", 960.0, 420.0]]})
	var page: Control = load("res://scripts/ui/my_village.gd").new()
	get_tree().root.add_child(page)
	await get_tree().create_timer(0.6).timeout
	var world: Node = (page.find_child("VillageView", true, false) as Control).get("world")
	var before := {}
	for property: Dictionary in world.get_property_list():
		if str(property["name"]).begins_with("_w") and world.get(property["name"]) is Array:
			for node: Variant in world.get(property["name"]):
				if node is Node3D:
					before[node] = [(node as Node3D).scale, (node as Node3D).position]
	for round_n in 2:
		for id in ids:
			world.call("poke", id)
		await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(4.5).timeout
	var bad := 0
	for node: Node3D in before:
		if node.scale.distance_to(before[node][0]) > 0.02 or node.position.distance_to(before[node][1]) > 0.12:
			bad += 1
			print("CHECK FAIL %s: size %s -> %s, place %s -> %s" % [node.name, before[node][0], node.scale, before[node][1], node.position])
	print("village_poke_check: %d passed, %d failed" % [before.size() - bad, bad])
	get_tree().quit(1 if bad else 0)
