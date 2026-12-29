extends "res://scripts/learning/isles/mk_check.gd"
## Test only: how the questions of stage 3 were made before Batch 01 (commit 5bff235), word for word, so that before and after are measured by the same rule.
## (Since Batch 02 the choice of the murakkab and of the letter is the new one here too: only the answers beside the right one are the old ones.)


func rival_words(id: String, many: int, _easy: bool = false) -> Array[String]:
	var mine := Murakkab.letters(id)
	var bag: Array[String] = []
	bag.assign((fresh + known).filter(func(one: String) -> bool: return one != id and (clean_board or not CLEAN.has(one))))
	bag.shuffle()
	bag.sort_custom(func(a: String, b: String) -> bool: return _shared(a, mine) > _shared(b, mine))
	return bag.slice(0, many)


func _shared(id: String, mine: Array[String]) -> int:
	var n := 0
	var here := Murakkab.letters(id)
	for i in mini(here.size(), mine.size()):
		n += int(here[i] == mine[i]) * 2 + int((LIKE.get(mine[i], []) as Array).has(here[i]))
	return n


## (The choice of the murakkab was the same but for the gap: always one with exactly one.)
func choose_questions() -> void:
	super()
	for one: Array in _asked:
		if one[0] == "gap":
			var open_ones := (fresh + known).filter(func(id: String) -> bool: return Murakkab.gaps(id).size() == 1 and Murakkab.letters(id).size() > 2 and not CLEAN.has(id))
			one[1] = open_ones.pick_random()


func offers(kind: String, item: String, spot: int = -1) -> Array:
	var ids := Murakkab.letters(item)
	match kind:
		"parts", "order":
			var back := ids.duplicate()
			back.reverse()
			var other := ids.duplicate()
			other[0] = rivals(ids[0], ids, 1)[0]
			var third := ids.duplicate()
			third[-1] = rivals(ids[-1], ids, 1)[0]
			return [ids.duplicate(), other if kind == "parts" else back, third if kind == "parts" else other]
		"gap":
			var fit: int = (Murakkab.gaps(item) + [ids.size() - 1])[0]
			var ways := range(ids.size())
			ways.erase(fit)
			ways.shuffle()
			return [fit] + ways.slice(0, 2 if ids.size() > 4 else ways.size())
		"first", "last", "missing", "middle":
			super(kind, item, spot)              # (sets _hole)
			var bag: Array[String] = [ids[_hole]]
			bag.append_array(rivals(ids[_hole], ids, 1 if kind != "missing" else 2))
			if kind != "missing":
				bag.append(ids[(_hole + 1) % ids.size()])
			return bag
	return super(kind, item, spot)
