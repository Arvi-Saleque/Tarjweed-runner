extends RefCounted
## MkPositions - what the child did with every single letter of a murakkab: the third letter of يفعلون is kept apart from its first. Mastery goes on keeping the murakkab as a whole; nothing here
## changes stars, thresholds or what is mastered. It only says what was really answered, and the games ask it which letter to take next.
##
## Kept in the setting "stage3_positions": {"v": 2, "old": [murakkab met before this was kept], "p": {id: thirteen digits for every letter}, "mix": {"the letter asked>the letter taken": how often}}.
## The digits:
##   shown    it shone while its name was heard (seen only)
##   helped   found with help: just named, a picture to copy, Doel pointed, a corrected answer, or not at the first touch
##   slips    missed although there was help
##   right    found alone, at the first touch (counted up to 9, for the grown-ups: nothing is decided by it)
##   wrong    missed alone, at the first touch (the same)
##   last     how it went alone the last time (1 right)
##   way      how it was found alone: 1 by the eye, 2 by the ear, 3 both
##   recent   two digits: the last five answers given alone, the newest last, as bits behind a leading 1 (1: none, 0b1101: right, wrong, right)
##   day      three digits: the day it was last found alone (day number, the last three digits)
##   days     on how many days it was found alone since it was last missed
## What a child knows is read from `recent` and `days` only. So nobody is held back for ever by old mistakes, and nobody lives on old successes.
## A row of letters or a whole murakkab chosen rightly proves no single letter: it is never written down here as found alone.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const KEY := "stage3_positions"
const FIELDS := 13
const OLD_FIELDS := 7                    # (version 1)
const KEEP := 5                          # so many answers given alone are remembered in their order
const MIXES := 80                        # so many mix-ups at most
enum {SHOWN, HELPED, SLIPS, RIGHT, WRONG, LAST, WAY, RECENT, DAY, DAYS}
## Where each of them stands, and how many digits it has.
const AT := [[0, 1], [1, 1], [2, 1], [3, 1], [4, 1], [5, 1], [6, 1], [7, 2], [9, 3], [12, 1]]

const NAMES := {"new": "চর্চা হয়নি", "unknown": "আগের খেলা, জানা নেই", "shown": "দেখানো হয়েছে", "helped": "সাহায্যে পেরেছে", "right": "নিজে পেরেছে", "wrong": "নিজে পারেনি"}
## The same six steps for a letter in its place, a letter and a murakkab (Mastery.standing).
const STANDINGS := {"introduced": "দেখা হয়েছে", "practising": "অনুশীলন করছে", "developing": "শিখছে", "recognised": "নিজে চেনে", "steady": "পাকা", "revise": "আবার দেখা দরকার"}
## How much a letter wants to be asked. (None is ever nought: every place can come.)
const WANTS := {"new": 6.0, "unknown": 6.0, "shown": 6.0, "helped": 4.0, "wrong": 8.0, "right": 0.6}
## Letters that differ only by their dots (or a loop) once they are joined.
const JOINED_ALIKE := ["02_ba", "03_ta", "04_tha", "25_nun", "28_ya", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "29_hamza@seat"]


## Called when a game of stage 3 begins. The first time it notes which murakkab were met before: of their letters nothing is known, and nothing is made up. What was kept in the first way is
## brought into the new one.
static func open() -> void:
	var kept := _whole()
	if kept.is_empty():
		SaveManager.set_setting(KEY, {"v": 2, "old": Murakkab.all().filter(func(id: String) -> bool: return Mastery.attempts(id) > 0), "p": {}, "mix": {}})
		return
	if int(kept.get("v", 1)) >= 2:
		return
	var p: Dictionary = kept["p"]
	for id: String in p.keys():
		p[id] = _from_first(id, str(p[id]))
	kept["v"] = 2
	kept["mix"] = {}
	SaveManager.set_setting(KEY, kept)


## Seven digits a letter become thirteen. The counts stay as they are. Of the order in which the answers came only this is known: all of them, when they were all right or all wrong; else the
## last one. No more is written down. (The day of it is not known: it counts as today, so that it is no second day.)
static func _from_first(id: String, was: String) -> String:
	var many := Murakkab.letters(id).size()
	if was.length() != many * OLD_FIELDS or not was.is_valid_int():
		return ""
	var out := ""
	for spot in many:
		var one := was.substr(spot * OLD_FIELDS, OLD_FIELDS)
		var right := int(one[RIGHT])
		var wrong := int(one[WRONG])
		var recent := 1
		for _k in mini(KEEP, right + wrong if right == 0 or wrong == 0 else 1):
			recent = recent * 2 + int(one[LAST])
		out += one + "%02d" % recent + "%03d" % posmod(Mastery.today(), 1000) + ("1" if right > 0 and int(one[LAST]) == 1 else "0")
	return out


static func _whole() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(KEY, {})
	return kept if kept is Dictionary and (kept as Dictionary).get("p") is Dictionary else {}


## (Journey.start_anew, for testing.)
static func forget_things(ids: Array) -> void:
	var data := _whole().duplicate(true)
	if data.is_empty():
		return
	for id: Variant in ids:
		(data["p"] as Dictionary).erase(str(id))
		_read.erase(str(id))
	SaveManager.set_setting(KEY, data)


static func _digits(id: String) -> String:
	var many := Murakkab.letters(id).size()
	var whole := _whole()
	var kept := str((whole.get("p", {}) as Dictionary).get(id, ""))
	if int(whole.get("v", 1)) < 2 and not kept.is_empty():
		kept = _from_first(id, kept)
	return kept if kept.length() == many * FIELDS and _plain(kept) else "0000000010000".repeat(many)      # (what cannot be read counts as nothing kept)


static func _plain(text: String) -> bool:
	for c in text:
		if c < "0" or c > "9":
			return false
	return true


## Read once, as long as nothing new is written (a cheap phone feels it): id -> [what was kept, the numbers of every letter].
static var _read: Dictionary = {}


## What is kept of a letter, one number for each of the fields above.
static func of(id: String, spot: int) -> Array[int]:
	var raw := str((_whole().get("p", {}) as Dictionary).get(id, ""))
	var kept: Array = _read.get(id, [])
	if kept.is_empty() or kept[0] != raw:
		var all := _digits(id)
		var each: Array = []
		for s in all.length() / FIELDS:
			var one: Array[int] = []
			for field: Array in AT:
				one.append(int(all.substr(s * FIELDS + field[0], field[1])))
			each.append(one)
		kept = [raw, each]
		_read[id] = kept
	if spot < 0 or spot >= (kept[1] as Array).size():
		return [0, 0, 0, 0, 0, 0, 0, 1, 0, 0]
	return (kept[1][spot] as Array[int]).duplicate()


## The last answers given alone, the oldest first (true: right).
static func recent(id: String, spot: int) -> Array[bool]:
	var out: Array[bool] = []
	var bits := of(id, spot)[RECENT]
	while bits > 1:
		out.push_front(bits % 2 == 1)
		bits /= 2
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


## The child answered which letter stands at `spot`. `alone`: first touch, no help of any kind. `ear`: the names were heard and the ear was needed. `taken`: the letter it took instead.
static func note(id: String, spot: int, right: bool, alone: bool, ear: bool, taken: String = "") -> void:
	if spot < 0 or spot >= Murakkab.letters(id).size():
		return
	var all := _digits(id)
	var now := of(id, spot)
	if alone:
		now[RIGHT if right else WRONG] += 1
		now[LAST] = int(right)
		var bits := maxi(1, now[RECENT]) * 2 + int(right)
		now[RECENT] = bits if bits < 2 << KEEP else (bits % (1 << KEEP)) + (1 << KEEP)
		if right:
			now[WAY] |= 2 if ear else 1
			if now[DAYS] == 0 or due(id, spot):      # (found again before its day: nice, but it neither brings the next day nearer nor puts it off)
				now[DAYS] = mini(9, now[DAYS] + 1)
				now[DAY] = posmod(Mastery.today(), 1000)
		else:
			now[DAYS] = 0
	else:
		now[HELPED if right else SLIPS] += 1
	var one := ""
	for k in AT.size():
		var wide: int = AT[k][1]
		one += str(mini(now[k], int("9".repeat(wide)))).pad_zeros(wide)
	_keep(id, all.substr(0, spot * FIELDS) + one + all.substr((spot + 1) * FIELDS))
	if not right and not taken.is_empty():
		_mixed(ListenManager.base_id(Murakkab.letters(id)[spot]), ListenManager.base_id(taken))


## Which letter was taken for which.
static func _mixed(asked: String, taken: String) -> void:
	if asked == taken:
		return
	var data := _whole()
	var mix: Dictionary = data.get("mix", {}) if data.get("mix", {}) is Dictionary else {}
	var key := "%s>%s" % [asked, taken]
	if not mix.has(key) and mix.size() >= MIXES:      # (full: the one that happened least makes room)
		var least := str(mix.keys()[0])
		for other: String in mix:
			if int(mix[other]) < int(mix[least]):
				least = other
		mix.erase(least)
	mix[key] = mini(99, int(mix.get(key, 0)) + 1)
	data["mix"] = mix
	SaveManager.set_setting(KEY, data)


## {letter taken: how often} for a letter that was asked in some murakkab.
static func mixes_of(letter: String) -> Dictionary:
	var out := {}
	var mix: Variant = _whole().get("mix", {})
	if mix is Dictionary:
		for key: String in mix:
			if key.get_slice(">", 0) == ListenManager.base_id(letter):
				out[key.get_slice(">", 1)] = int(mix[key])
	return out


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


## Found alone the last two times; when one of the last five was wrong, three of them must be right. One lucky touch among three is no proof. Old mistakes fade out of the five, old successes too.
static func firm(id: String, spot: int) -> bool:
	var last := recent(id, spot)
	return last.size() >= 2 and last[-1] and last[-2] and (not last.has(false) or last.count(true) >= 3)


## Firm, and found alone on two days or more since it was last missed.
static func steady(id: String, spot: int) -> bool:
	return firm(id, spot) and of(id, spot)[DAYS] >= 2


## Was every letter of it found alone the last time it was asked alone? True too while nothing at all was asked that way (then this is no reason to doubt).
static func known_or_unasked(id: String) -> bool:
	var states := range(Murakkab.letters(id).size()).map(func(s: int) -> String: return state(id, s))
	return states.all(func(one: String) -> bool: return one == "right") or not states.any(func(one: String) -> bool: return one in ["right", "wrong"])


## "" (nothing is known), "introduced", "practising", "developing", "recognised", "steady" or "revise".
static func standing(id: String, spot: int) -> String:
	match state(id, spot):
		"shown": return "introduced"
		"helped": return "practising"
		"wrong": return "revise"
		"right":
			if Mastery.long_ago(of(id, spot)[DAYS], waited(id, spot)):
				return "revise"
			return "steady" if steady(id, spot) else ("recognised" if firm(id, spot) else "developing")
	return ""


# When it comes back ------------------------------------------------------------------------------------------------

## The same days as for a letter (Mastery.BOX_DAYS): one day after it was found alone, then three, seven, fourteen, thirty. What was never found alone, or was missed since, has no day: it may
## come at any time. (Only the last three digits of the day are kept. A clock that was set back shows as a very long time: then it comes back soon, which does no harm.)
static func due(id: String, spot: int) -> bool:
	var now := of(id, spot)
	return now[DAYS] == 0 or waited(id, spot) >= 0


## Days since its day came; below nought: so many days are left.
static func waited(id: String, spot: int) -> int:
	var now := of(id, spot)
	return posmod(Mastery.today() - now[DAY], 1000) - Mastery.BOX_DAYS[clampi(now[DAYS], 1, Mastery.BOX_DAYS.size() - 1)] if now[DAYS] > 0 else 0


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
