extends RefCounted
## MkPositions - what the child did with every single letter of a murakkab: the third letter of يفعلون is kept apart from its first. Mastery goes on keeping the murakkab as a whole; nothing here
## changes stars, thresholds or what is mastered. It only says what was really answered, and the games ask it which letter to take next.
##
## Kept in the setting "stage3_positions": {"v": 1, "old": [murakkab met before this was kept], "p": {id: seven digits for every letter}}. The seven, each 0 to 9:
##   shown    it shone while its name was heard (seen only)
##   helped   found with help: just named, a picture to copy, Doel pointed, or not at the first touch
##   slips    missed although there was help
##   right    found alone, at the first touch
##   wrong    missed alone, at the first touch
##   last     how it went alone the last time (1 right)
##   way      how it was found alone: 1 by the eye, 2 by the ear, 3 both
## A row of letters or a whole murakkab chosen rightly proves no single letter: it is never written down here as found alone.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const KEY := "stage3_positions"
const FIELDS := 7
enum {SHOWN, HELPED, SLIPS, RIGHT, WRONG, LAST, WAY}

const NAMES := {"new": "চর্চা হয়নি", "unknown": "আগের খেলা, জানা নেই", "shown": "দেখানো হয়েছে", "helped": "সাহায্যে পেরেছে", "right": "নিজে পেরেছে", "wrong": "নিজে পারেনি"}
## How much a letter wants to be asked. (None is ever nought: every place can come.)
const WANTS := {"new": 6.0, "unknown": 6.0, "shown": 6.0, "helped": 4.0, "wrong": 8.0, "right": 0.6}
## Letters that differ only by their dots (or a loop) once they are joined.
const JOINED_ALIKE := ["02_ba", "03_ta", "04_tha", "25_nun", "28_ya", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "29_hamza@seat"]


## Called when a game of stage 3 begins. The first time it notes which murakkab were met before: of their letters nothing is known, and nothing is made up.
static func open() -> void:
	if not _whole().is_empty():
		return
	SaveManager.set_setting(KEY, {"v": 1, "old": Murakkab.all().filter(func(id: String) -> bool: return Mastery.attempts(id) > 0), "p": {}})


static func _whole() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(KEY, {})
	return kept if kept is Dictionary and (kept as Dictionary).get("p") is Dictionary else {}


static func _digits(id: String) -> String:
	var many := Murakkab.letters(id).size() * FIELDS
	var kept := str((_whole().get("p", {}) as Dictionary).get(id, ""))
	return kept if kept.length() == many and kept.is_valid_int() else "0".repeat(many)      # (what cannot be read counts as nothing kept)


## The seven numbers of a letter.
static func of(id: String, spot: int) -> Array[int]:
	var out: Array[int] = []
	var all := _digits(id)
	for k in FIELDS:
		out.append(int(all[spot * FIELDS + k]) if spot >= 0 and (spot + 1) * FIELDS <= all.length() else 0)
	return out


static func _keep(id: String, digits: String) -> void:
	open()
	var data := _whole()
	(data["p"] as Dictionary)[id] = digits
	SaveManager.set_setting(KEY, data)


## All letters of it shone one by one while their names were heard.
static func show_all(id: String) -> void:
	var all := _digits(id)
	var out := all
	for spot in all.length() / FIELDS:
		out[spot * FIELDS + SHOWN] = "1"
	if not out.is_empty() and out != all:
		_keep(id, out)


## The child answered which letter stands at `spot`. `alone`: first touch, no help of any kind. `ear`: the names were heard and the ear was needed.
static func note(id: String, spot: int, right: bool, alone: bool, ear: bool) -> void:
	if spot < 0 or spot >= Murakkab.letters(id).size():
		return
	var all := _digits(id)
	var now := of(id, spot)
	if alone:
		now[RIGHT if right else WRONG] += 1
		now[LAST] = int(right)
		if right:
			now[WAY] |= 2 if ear else 1
	else:
		now[HELPED if right else SLIPS] += 1
	for k in FIELDS:
		all[spot * FIELDS + k] = str(mini(now[k], 9))
	_keep(id, all)


## "new", "unknown" (met before anything was kept), "shown", "helped", "right" or "wrong" (alone, the last time).
static func state(id: String, spot: int) -> String:
	var now := of(id, spot)
	if now[RIGHT] + now[WRONG] > 0:
		return "right" if now[LAST] == 1 else "wrong"
	if now[HELPED] + now[SLIPS] > 0:
		return "helped"
	if now[SHOWN] > 0:
		return "shown"
	return "unknown" if (_whole().get("old", []) as Array).has(id) else "new"


## Found alone more than once, and the last time too: one lucky touch among three is no proof.
static func firm(id: String, spot: int) -> bool:
	var now := of(id, spot)
	return now[RIGHT] >= 2 and now[LAST] == 1 and now[RIGHT] > now[WRONG]


# What to ask next ----------------------------------------------------------------------------------------------------

static func wants(id: String, spot: int) -> float:
	var ids := Murakkab.letters(id)
	var out: float = WANTS[state(id, spot)]
	var now := of(id, spot)
	if now[SLIPS] > 0 and now[LAST] == 0:
		out += 1.5
	if firm(id, spot):
		out = 0.2
	if spot > 0 and ids.size() > 2:        # (the middle and the end are passed over most easily)
		out *= 1.25
	if JOINED_ALIKE.has(ids[spot]) and Murakkab.forms(id)[spot] in ["medial", "initial"]:
		out *= 1.15
	return out


## One of `spots`, by chance, but what is not known yet comes far more often. None of `but` when there is another.
static func pick(id: String, spots: Array, but: Array = []) -> int:
	var left := spots.filter(func(s: int) -> bool: return not but.has(s))
	if left.is_empty():
		left = spots
	var sum := 0.0
	for s: int in left:
		sum += wants(id, s)
	var draw := randf() * sum
	for s: int in left:
		draw -= wants(id, s)
		if draw <= 0.0:
			return s
	return left[-1]


## How much a whole murakkab still wants to be asked: its letters on the average, and more when there is one that was never asked by itself.
static func need(id: String) -> float:
	var many := Murakkab.letters(id).size()
	var sum := 0.0
	var most := 0.0
	for s in many:
		var one := float(WANTS[state(id, s)]) if not firm(id, s) else 0.2
		sum += one
		most = maxf(most, one)
	return (sum / maxi(1, many) + most) * 0.5


## Every letter of it was answered at least once, with help or alone.
static func practised(id: String) -> bool:
	return range(Murakkab.letters(id).size()).all(func(s: int) -> bool: return state(id, s) in ["helped", "right", "wrong"])


## Any letter of it was answered already.
static func begun(id: String) -> bool:
	return range(Murakkab.letters(id).size()).any(func(s: int) -> bool: return state(id, s) in ["helped", "right", "wrong"])


## When a level is played again: a murakkab whose letters were all answered makes room for one of `others` that wants it more. As many as before; the first time nothing changes.
## `soon` (a game that opens murakkab and asks but one letter of each): it makes room as soon as one letter was answered, and those that were never opened come before all others.
static func rotate(items: Array, others: Array, soon: bool = false) -> Array:
	var how := {}
	for id: String in items + others:
		how[id] = need(id) + (6.0 if soon and of(id, 0)[SHOWN] == 0 else 0.0)
	var out := items.duplicate()
	var free := others.filter(func(id: String) -> bool: return not items.has(id))
	free.sort_custom(func(a: String, b: String) -> bool: return how[a] > how[b])
	for i in out.size():
		if not free.is_empty() and (begun(out[i]) if soon else practised(out[i])) and how[free[0]] > how[out[i]] + (0.05 if soon else 0.5):
			out[i] = free.pop_front()
	return out
