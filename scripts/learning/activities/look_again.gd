extends "res://scripts/learning/activities/fair_lamps.gd"
## আরেকবার দেখি (level 1.21) - what went wrong at the lanterns, and only that: at most three letters at a time, each on its pole
## with the letter it looks like under it. Touched and heard, their dots shine, then one new question for each, without
## help. What is wrong again comes back once more. `fixed` counts what was right now at the first touch.
## The answer was shown a moment ago: so what is right now is kept as found with help (Mastery), never as known. Whether it is known shows later, in another game.

const Detective = preload("res://scripts/learning/activities/letter_detective.gd")
const GROUP := 3

var letters: Array = []                # what is to be seen again
var fixed: int = 0
var _queue: Array[String] = []
var _back: Array[String] = []          # came back already
var _all: Array[String] = []


## What a child has to see again after the lanterns: what was wrong there, and letters it has never yet found alone:
## six at most, the rest comes back in other games (Mastery.pick).
static func after(missed: Array, pool: Array) -> Array:
	var out := missed.duplicate()
	out.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	out = out.slice(0, 6)
	for id: String in pool:
		if out.size() < 6 and not out.has(id) and Mastery.alone_and_helped(id).x == 0 and Mastery.attempts(id) < 3:
			out.append(id)
	return out


func _ready() -> void:
	_all = pool_override.duplicate()
	_queue.assign(letters if not letters.is_empty() else _all.slice(0, GROUP))
	only = _take()
	super._ready()
	game_title = "আরেকবার দেখি"
	meet = true
	_part = "meet"
	line_meet = "lf_again"
	line_apart = "lf_try"
	line_find = ""
	task_find = "শুনে হরফ ছোঁও"
	rounds_total = _pool.size()
	assessment = true
	for part in Fair.LAMPS.size():
		place.call("light_up", part, 0.01)


func _take() -> Array:
	var out := _queue.slice(0, GROUP)
	_queue = _queue.slice(GROUP)
	return out


## While they are looked at, the one it is easily taken for stands under each, small.
func _carry(node: Node3D, i: int, id: String) -> Node3D:
	var on := super._carry(node, i, id)
	if _part == "meet":
		var like := _like(id)
		if not like.is_empty():
			var small := Letters3D.sign(stage, letter_text(like), 0.62)
			small.position = Vector3(0.0, 0.42, 0.30)
			node.add_child(small)
			place.call("bright", small, 0.86)
	return on


## What this child took it for, else its twin with other dots.
func _like(id: String) -> String:
	var own := Mastery.top_confusion(id)
	if _all.has(own):
		return own
	for pair: Array in Detective.TWINS:
		if pair.has(id):
			return pair[1 - pair.find(id)]
	var others := Mastery.confusable(id, _all)
	return others[0] if not others.is_empty() else ""


func _make_question(_count: int) -> Dictionary:
	var right := _pool[_round - 1]
	var those: Array = [right]
	for id: String in Mastery.confusable(right, _all) + _shuffled(_all):
		if those.size() < 3 and not those.has(id):
			those.append(id)
	those.shuffle()
	return {"correct": right, "choices": those}


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_round_hinted = true


func _too_early() -> bool:
	return super._too_early() or _clock - _sound_at < QUICK_TAP


func _good(_i: int) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var id := str(_current["correct"])
	if not _round_missed:
		fixed += int(letters.has(id))
	elif not _back.has(id):
		_back.append(id)
		_queue.append(id)
	get_tree().create_timer(1.8).timeout.connect(_round_done)


func _finish() -> void:
	if _queue.is_empty():
		super._finish()
		return
	_pool.assign(_take())                  # the next three
	_round = 0
	rounds_total = _pool.size()
	_part = "meet"
	_next_round()
