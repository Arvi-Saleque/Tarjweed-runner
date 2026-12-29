extends RefCounted
## Test only: a child with a past. Levels are done, and what they taught was answered on earlier days, through the game's own books (Journey, Mastery, MkPositions). Nothing of a real save is touched:
## every test runs with a user folder of its own.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")


static func fresh() -> void:
	for key in ["learning_journey", "learning_mastery", "learning_support", "learning_daily", "stage3_positions", "play_log", "learning_age", "learning_arabic_level"]:
		SaveManager.clear_setting(key)
	Mastery.day_offset = 0
	Mastery.reload()


## So many levels of each stage are done; `right`: how often what was asked went well; `ago`: the days on which it was asked (each thing once on each).
static func give(levels: Array, right: float = 0.9, ago: Array = [6, 3]) -> void:
	for s in 3:
		var stage: Array = [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3][s]
		for entry: Dictionary in stage.slice(0, levels[s]):
			Journey.complete(entry, 3)
	for k in ago.size():
		Mastery.day_offset = -int(ago[k])
		for s in 3:
			var stage: Array = [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3][s]
			for entry: Dictionary in stage.slice(0, levels[s]):
				for id: String in entry["new"]:
					answer(id, randf() < right, k)
	Mastery.day_offset = 0


static func answer(id: String, good: bool, turn: int = 0) -> void:
	if ListenManager.get_letter(id).is_empty():
		return
	if Murakkab.is_item(id):
		var spot := randi() % Murakkab.letters(id).size()
		Positions.show_all(id)
		Positions.note(id, spot, good, true, turn % 2 == 1)
		Mastery.record(id, "place" if turn % 2 == 0 else "place:ear", good, false, "", true, ["mk_open", "mk_check", "mk_lens"][turn % 3])
	elif id.contains("@"):
		Mastery.record(id, "context" if turn % 2 == 0 else "place", good, false, "", true, ["shape_rooms", "shape_check"][turn % 2])
	else:
		Mastery.record(id, "audio" if turn % 2 == 0 else "visual", good, false, "", true, ["three_fish", "check"][turn % 2])
