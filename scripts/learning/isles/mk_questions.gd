extends RefCounted
## MkQuestions - what stands beside the right answer in the questions of stage 3. Only reckoning, no scene: the games and the tests (tests/question_bots.gd) ask the very same functions.
##
## A wrong answer must be wrong for a reason that has to be read or heard. So no single cue may give the right one away: not the first name heard, not the last, not "it looks most like the
## others", not "the only letter that was named". Everything is tried a fixed number of times; when a murakkab is too short (two letters) or too few have been met, the best that was found is
## taken. Letters come from the lists of letters that look or sound alike, whole murakkab only from the book, and only those that were met already.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
## Letters that look alike: a wrong answer is made of these first, so that the child has to look.
const LIKE := {"02_ba": ["03_ta", "25_nun", "28_ya"], "05_jim": ["06_hha", "07_kha"], "06_hha": ["05_jim", "07_kha"], "12_sin": ["13_shin", "14_sad"], "14_sad": ["15_dad", "16_taa"], "16_taa": ["17_zaa", "14_sad"],
	"23_lam": ["01_alif", "22_kaf"], "01_alif": ["23_lam", "10_ra"], "20_fa": ["21_qaf", "19_ghain"], "22_kaf": ["23_lam", "08_dal"], "24_mim": ["26_waw", "20_fa"], "27_ha": ["24_mim", "06_hha"], "28_ya": ["02_ba", "03_ta"],
	"03_ta": ["04_tha", "02_ba"], "13_shin": ["12_sin", "04_tha"], "15_dad": ["14_sad", "17_zaa"], "17_zaa": ["16_taa", "15_dad"], "19_ghain": ["18_ain", "20_fa"],
	"21_qaf": ["20_fa", "03_ta"], "25_nun": ["02_ba", "03_ta"], "29_hamza": ["18_ain", "28_ya"], "03_ta@round": ["27_ha", "02_ba"], "28_ya@short": ["25_nun", "02_ba"], "29_hamza@seat": ["28_ya", "25_nun"], "29_hamza@alif": ["23_lam", "18_ain"], "10_ra": ["11_zay", "08_dal"], "11_zay": ["10_ra", "09_dhal"], "26_waw": ["10_ra", "20_fa"], "18_ain": ["19_ghain", "06_hha"], "04_tha": ["03_ta", "13_shin"], "07_kha": ["06_hha", "05_jim"], "09_dhal": ["08_dal", "11_zay"], "08_dal": ["09_dhal", "10_ra"]}
const TRIES := 40
## Too broad to stand twice side by side on a small leaf.
const WIDE := ["12_sin", "13_shin", "14_sad", "15_dad"]
## So many of the nearest murakkab are weighed against each other.
const NEAR := 16


static func base(letter: String) -> String:
	return ListenManager.base_id(letter)


## The names in their order: two answers with the same names would both be right for the ear.
static func names(ids: Array) -> String:
	return ",".join(ids.map(func(one: String) -> String: return base(one)))


## Letters taken easily for `letter` (`ear`: also those that sound alike), none of the names in `but`, in no fixed order; never empty.
static func alike(letter: String, but: Array, ear: bool) -> Array[String]:
	var no := but.map(func(one: String) -> String: return base(one)) + [base(letter)]
	var out: Array[String] = []
	var bag: Array = (LIKE.get(letter, LIKE.get(base(letter), [])) as Array).duplicate()
	if ear:
		for group: Array in ListenManager.SOUND_ALIKE_GROUPS:
			if group.has(base(letter)):
				bag.append_array(group)
	bag.shuffle()
	var more := ["02_ba", "12_sin", "24_mim", "10_ra", "18_ain", "22_kaf", "05_jim", "20_fa", "26_waw"]
	more.shuffle()
	for one: String in bag + (more if bag.all(func(b: String) -> bool: return no.has(base(b))) else []):
		if not no.has(base(one)) and not out.has(one):
			out.append(one)
	return out


# Rows of letters ("which letters are in it?", "which row was it?") ------------------------------------------------

## The right row, then two wrong ones as long as it. `ear`: the names are heard, so from three letters on all begin with the same one.
static func rows(ids: Array, ear: bool) -> Array:
	var draw := randf()                    # (which of the three is most like the two others: now the right one, now all alike, mostly a wrong one)
	var want := "right" if draw < 0.30 else ("even" if draw < 0.50 else "wrong")
	var spare: Array = []
	for _i in TRIES:
		var a := _change(ids, ids, ear)
		var b := _change(ids, a if want == "wrong" else ids, ear)
		if a.is_empty() or b.is_empty() or names(a) == names(b):
			continue
		if spare.is_empty():
			spare = [ids.duplicate(), a, b]
		if _middle([ids, a, b]) == want:
			return [ids.duplicate(), a, b]
	if not spare.is_empty():
		return spare
	var other := alike(ids[0], ids, ear)   # (not to be reached with the book's murakkab: two plain substitutes)
	return [ids.duplicate(), [other[0]] + ids.slice(1), ids.slice(0, -1) + [alike(ids[-1], ids, ear)[0]]]


## `from` with one thing changed; [] when that would be the right row `ids` again.
static func _change(ids: Array, from: Array, ear: bool) -> Array:
	var out := from.duplicate()
	var n := ids.size()
	var first := 0 if n < 3 or (not ear and randf() < 0.2) else 1
	var at := randi_range(first, n - 1)
	if n > 4 and at == 1 and randf() < 0.6:      # (long ones part later: two names are not enough)
		at = randi_range(2, n - 1)
	var how := randf()
	if how < 0.35 and at > first and base(out[at]) != base(out[at - 1]):      # two neighbours the other way round
		var kept: String = out[at]
		out[at] = out[at - 1]
		out[at - 1] = kept
	elif how < 0.50 and at > 0 and base(out[at]) != base(out[at - 1]) and not str(out[at - 1]).contains("@") and not WIDE.has(out[at - 1]):      # a neighbour twice
		out[at] = out[at - 1]
	else:
		var those := alike(out[at], [ids[at]], ear)
		if those.is_empty():
			return []
		out[at] = those[0]
	return out if names(out) != names(ids) else []


## Which of three rows has most in common with the two others: "right" (the first), "even" (all the same) or "wrong".
static func _middle(three: Array) -> String:
	var s := three.map(func(x: Array) -> int: return three.reduce(func(sum: int, y: Array) -> int: return sum + (same_places(x, y) if x != y else 0), 0))
	if s[0] == s[1] and s[1] == s[2]:
		return "even"
	return "right" if s[0] > s[1] and s[0] > s[2] else "wrong"


static func same_places(a: Array, b: Array) -> int:
	var n := 0
	for i in mini(a.size(), b.size()):
		n += int(a[i] == b[i] or base(a[i]) == base(b[i]))
	return n


# One letter of a murakkab ("which one is missing?", "which is the third?") -----------------------------------------

## The right letter, another letter of the same murakkab, and one that is not in it but looks (or sounds) like one of those two. So it is not enough to have heard the letter somewhere, nor
## that it stands nowhere else, nor that two answers look alike.
static func letters_for(ids: Array, spot: int, ear: bool) -> Array[String]:
	var right: String = ids[spot]
	var out: Array[String] = [right]
	var inside := ids.filter(func(one: String) -> bool: return base(one) != base(right))
	if not inside.is_empty():
		out.append(inside.pick_random())
	var twin_of: String = out[-1] if randf() < 0.5 else right
	for one in alike(twin_of, ids, ear) + alike(right, ids, ear) + alike(out[-1], ids, ear):
		if out.size() < 3 and not out.any(func(o: String) -> bool: return base(o) == base(one)):
			out.append(one)
	return out


## The names of a murakkab, and how many gaps it has: reckoned once (a cheap phone feels it).
static var _names_of: Dictionary = {}
static var _gaps_of: Dictionary = {}


static func names_of(id: String) -> Array:
	if not _names_of.has(id):
		_names_of[id] = Murakkab.letters(id).map(func(one: String) -> String: return base(one))
	return _names_of[id]


static func many_gaps(id: String) -> int:
	if not _gaps_of.has(id):
		_gaps_of[id] = Murakkab.gaps(id).size()
	return _gaps_of[id]


# Whole murakkab ("which one do you hear?") -------------------------------------------------------------------------

## `many` murakkab of `pool` to stand beside `id`. They are chosen together, so that first name, first two names, last name and length each leave more than one answer, as far as the
## pool has such ones. `easy`: they begin with another letter (the first round of a game).
static func words(id: String, many: int, pool: Array, easy: bool = false) -> Array[String]:
	var mine := names_of(id)
	var all: Array = []
	var seen := {",".join(mine): true}
	for one: String in pool:
		var ids := names_of(one)
		var key := ",".join(ids)
		if one != id and not seen.has(key):
			seen[key] = true
			all.append([one, ids, _cues(mine, ids)])
	all.shuffle()
	if mine.size() == 1 or all.any(func(one: Array) -> bool: return one[1].size() == 1):      # (stage 4 mixes single letters with words: beside a word stand words as long as it, one sees at once what is longer)
		var same := all.filter(func(one: Array) -> bool: return one[1].size() == mine.size())
		if same.size() >= many:
			all = same
	if easy:
		var plain := all.filter(func(one: Array) -> bool: return not one[2][0])
		plain.sort_custom(func(a: Array, b: Array) -> bool: return absi(a[1].size() - mine.size()) < absi(b[1].size() - mine.size()))
		if plain.size() >= many:
			return _ids_of(plain.slice(0, many))
	var as_long := all.filter(func(one: Array) -> bool: return absi(one[1].size() - mine.size()) <= (1 if mine.size() < 5 else 2))
	if as_long.size() >= many + 3:         # (seven names are not taken for two: one sees that without reading)
		all = as_long
	# the nearest ones, with a little chance in it
	for one: Array in all:
		var c: Array = one[2]
		one.append(3.0 * int(c[0]) + 1.5 * int(c[1]) + 2.0 * int(c[2]) - 1.6 * absi(mine.size() - (one[1] as Array).size()) + 0.5 * same_places(mine, one[1]) + randf() * 1.2)
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[3] > b[3])
	if many == 1 or all.size() <= many:
		return _ids_of(all.slice(0, many))
	var near := all.slice(0, NEAR)
	var best: Array = near.slice(0, 2)
	var least := INF
	for i in near.size():
		for j in range(i + 1, near.size()):
			var cost := _tells(mine, near[i], near[j]) + randf() * 0.12
			if cost < least:
				least = cost
				best = [near[i], near[j]]
	for one: Array in near:                # (more than two: the next nearest)
		if best.size() < many and not best.has(one):
			best.append(one)
	return _ids_of(best)


static func _ids_of(those: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(those.map(func(one: Array) -> String: return one[0]))
	return out


## What two murakkab have in common: [the first name, the first two, the last, the length (long ones: about the same)].
static func _cues(a: Array, b: Array) -> Array[bool]:
	var first: bool = a[0] == b[0]
	return [first, first and a.size() > 1 and b.size() > 1 and a[1] == b[1], a[-1] == b[-1], absi(a.size() - b.size()) <= int(a.size() > 3)]


## How much the single cues tell when these two stand beside it (less is better).
static func _tells(mine: Array, x: Array, y: Array) -> float:
	var sum := 0.0
	for k in 4:
		sum += [1.4, 0.8, 0.7, 1.1][k] / (1.0 + int(x[2][k]) + int(y[2][k]))
	var to_x := _shared(mine, x[1])
	var to_y := _shared(mine, y[1])
	return sum + (0.35 if minf(to_x, to_y) > _shared(x[1], y[1]) else 0.0)      # (the right one would be the one most like the others)


static func _shared(a: Array, b: Array) -> int:
	var n := 0
	for i in mini(a.size(), b.size()):
		n += int(a[i] == b[i])
	return n


# Hands ("in which row are the hands right?") -----------------------------------------------------------------------

## The murakkab of the last time, so that it is not the same again.
static var _last_gap := ""


## Can it be asked? Three to seven letters, and at most one place where a hand is not taken (a row shows one gap or none).
static func fits_gap(id: String) -> bool:
	return names_of(id).size() in [3, 4, 5, 6, 7] and many_gaps(id) < 2


## A murakkab of `pool` for this question; now and then one in which all hold hands. `wish` is taken when it fits. "" when there is none.
static func gap_word(pool: Array, wish: String = "", but: Array = []) -> String:
	var fit := pool.filter(fits_gap)
	var is_open := func(id: String) -> bool: return many_gaps(id) == 1
	for no: Array in [but + [_last_gap], [_last_gap]]:
		var left := fit.filter(func(id: String) -> bool: return not no.has(id))
		if left.any(is_open) or no.size() == 1 and not left.is_empty():      # (early on there are but one or two with a gap: rather one that was asked something else already)
			fit = left
			break
	var open := fit.filter(is_open)
	var closed := fit.filter(func(id: String) -> bool: return not is_open.call(id))
	var none := not closed.is_empty() and (open.is_empty() or randf() < (0.2 if open.size() < 3 else 0.3))
	var those: Array = closed if none else open
	if those.is_empty():
		return ""
	_last_gap = wish if those.has(wish) else str(those.pick_random())
	return _last_gap


## Behind which letter the hand is not taken (the last number: nowhere), the right one first. Up to four letters every way, longer ones three of them; "nowhere" is always there.
static func gap_ways(ids: Array, open: Array) -> Array[int]:
	var nowhere := ids.size() - 1
	var right: int = open[0] if not open.is_empty() else nowhere
	var out: Array[int] = [right]
	var rest := range(ids.size())
	rest.erase(right)
	rest.shuffle()
	if right != nowhere:
		rest.erase(nowhere)
		rest.push_front(nowhere)
	out.append_array(rest.slice(0, rest.size() if ids.size() < 5 else 2))
	return out
