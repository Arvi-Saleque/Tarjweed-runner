extends "res://scripts/learning/activities/learning_check.gd"
## আরেকবার চেষ্টা - after a check of stage 1 the letters that were mixed up have been looked at side by side; now one question about each pair: one of the two is said (or shown), and both lie there with a
## third. So it is not enough to touch what was right before. It counts as found with help: it was shown a moment ago.

## Told by the screen: [{kind, item, taken}, ...]
var errors: Array = []
var right_now := 0
var _pairs: Array = []                 # [kind, the one that is asked, the other]


func _ready() -> void:
	game_title = "আরেকবার চেষ্টা"
	for one: Dictionary in errors:
		var two := [one["item"], one["taken"]]
		if randf() < 0.5 and errors.size() == 1:
			two.reverse()
		_pairs.append(["look" if one["kind"] == "look" else "listen", two[0], two[1]])
	_pairs.reverse()                       # (what was looked at last is not asked first)
	super._ready()
	rounds_total = _pairs.size()
	dot_asks = []


func _make_question(_count: int) -> Dictionary:
	var ask: Array = _pairs[_round - 1]
	_kind_now = ask[0]
	_dot_ask = []
	skill = Mastery.SKILL_VISUAL if _kind_now == "look" else Mastery.SKILL_AUDIO
	var choices: Array[String] = [ask[1], ask[2]]
	for other: String in Mastery.confusable(ask[1]) + _pool:
		if choices.size() < 3 and _pool.has(other) and _fits_choice(other, choices, _kind_now == "listen"):
			choices.append(other)
	choices.shuffle()
	return {"correct": ask[1], "choices": choices}


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_round_hinted = true
	if _round == 1:
		_doel.call("say", "mend_try", "", 2.2)


func _answer(letter_id: String) -> bool:
	var first := not _round_missed
	var right := super._answer(letter_id)
	right_now += int(right and first)
	return right


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": _mistakes, "hints": 0, "rounds": errors.size(), "right": right_now})
	queue_free()
