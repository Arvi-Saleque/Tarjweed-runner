extends Node
## Batch 08.7: "শেখার জগৎ" shows the stages that are made, and of what is still to come nothing but clouds and a lock, whatever a save says. A new stage becomes an island by itself.
## godot --headless --path . res://tests/worlds_check.tscn

const Past = preload("res://tests/learn_past.gd")
const WorldSelect = preload("res://scripts/ui/world_select.gd")
const WorldIsles = preload("res://scripts/learning/premium/world_isles.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")

var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _open() -> Control:
	var page := WorldSelect.new()
	add_child(page)
	return page


func _ready() -> void:
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	await get_tree().process_frame
	for how: String in ["new", "all done", "older worlds played", "everything opened"]:
		Past.fresh()
		if how != "new":
			Past.give([22, 24, 32], 1.0, [1])
		if how == "older worlds played":
			for world in ["harakat", "tanween", "mashq_harakat", "khari", "muqattaat"]:
				for entry: Dictionary in Curriculum.missions_of(world):
					Journey.complete(entry, 3)
		ListenManager.call("set_all_unlocked", how == "everything opened")
		check(ListenManager.is_all_unlocked() == (how == "everything opened"), how + ": the switch of the grown-ups")
		var page := _open()
		await get_tree().process_frame
		check(page.get("_worlds") == ["letters", "joined", "murakkab"], how + ": three islands")
		var numbers: Array = page.get("_numbers")
		check(numbers.size() == 7 and page.find_children("World_*", "", true, false).size() == 3 and page.find_children("Secret_*", "", true, false).size() == 4, how + ": and four places in the clouds")
		for i in range(3, 7):
			var asked := []
			page.connect("world_requested", func(id: String) -> void: asked.append(id))
			(numbers[i] as Button).pressed.emit()
			page.call("_on_go")
			await get_tree().process_frame
			check(asked.is_empty() and not page.get("_leaving") and page.call("state_of", i) == "locked", "%s: place %d does not open" % [how, i + 1])
			check((page.get("_name") as Label).text == "রহস্যময় জগৎ" and not (page.get("_bar") as Control).visible, "%s: place %d says nothing of itself" % [how, i + 1])
			check((numbers[i] as Button).find_children("*", "Label", true, false).is_empty(), "%s: place %d has no number" % [how, i + 1])
		page.free()
	# Nothing of the older pictures is loaded for the clouds.
	for model in ["tea_mound", "station", "windmill", "lighthouse", "car_coach_blue"]:
		check(not ResourceLoader.has_cached("res://assets/premium/village/%s.glb" % model), model + " is not loaded for the map")
	# A stage more: it takes the first place in the clouds. Ten: there is no last place.
	var one := load("res://tests/future/stage_a.gd") as GDScript
	for many: int in [1, 9]:
		var defs := []
		for k in many:
			var def: RefCounted = one.new()
			defs.append(def)
			if many > 1:
				break
		StageBook.use_for_test(defs)
		var isles := WorldIsles.new()
		add_child(isles)
		var stage := preload("res://scripts/learning/stage/stage3d.gd").new()
		add_child(stage)
		var ids := StageBook.ids()
		if many > 1:
			ids.clear()
			for k in 10:
				ids.append(["letters", "joined", "murakkab"][k % 3])
		isles.setup(stage, ids)
		check(isles.count() == maxi(7, ids.size() + 1), "%d stages: %d places" % [ids.size(), isles.count()])
		if many == 1:
			check(ids.size() == 4 or not one.new().is_ready(), "a stage that is ready is an island: %s" % [ids])
		isles.free()
		stage.free()
	StageBook.use_for_test([])
	print("worlds_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))
