extends RefCounted
## Revision - which murakkab the last island asks (3.29 to 3.31). It looks at what is kept of every murakkab (Mastery): how often it went wrong, how often it was found with help, how lately.
## Half of the questions are those that went wrong most, a quarter those found with help, a quarter from all the rest, evenly from the pages. Where nothing is kept yet the choice is simply
## a mixed one, and nothing is made up. The child never hears why a murakkab comes again.
## What was chosen for a level is kept until it is chosen anew, so that whoever leaves and comes back goes on with the same.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const KEY := "stage3_revision"


static func wrongs(id: String) -> int:
	var rec := Mastery.get_record(id)
	return int(rec.get("aw", 0)) + int(rec.get("vw", 0))


static func helped(id: String) -> int:
	var rec := Mastery.get_record(id)
	return maxi(int(rec.get("h", 0)), int(rec.get("ac", 0)))


## Whether anything at all is known about how the child did (else the choice is only a mixed one).
static func has_history() -> bool:
	return Murakkab.all().any(func(id: String) -> bool: return Mastery.attempts(id) > 0)


## `many` murakkab for the child (never the same twice, the hard ones not one after the other).
static func pick(many: int) -> Array[String]:
	var all := Murakkab.all()
	all.shuffle()
	var hard: Array[String] = []
	var with_help: Array[String] = []
	var rest: Array[String] = []
	for id in all:
		(hard if wrongs(id) > 0 and Mastery.state(id) != Mastery.STATE_MASTERED else (with_help if helped(id) > 0 else rest)).append(id)
	hard.sort_custom(func(a: String, b: String) -> bool: return wrongs(a) * 100 - Mastery.score(a) > wrongs(b) * 100 - Mastery.score(b))
	with_help.sort_custom(func(a: String, b: String) -> bool: return helped(a) > helped(b))
	var a := hard.slice(0, ceili(many * 0.5))
	var b := with_help.slice(0, ceili(many * 0.25))
	var c: Array[String] = []
	# the rest evenly from the four pages, short and long ones; first those with letters that were never found alone
	var need := {}
	for id in rest:
		need[id] = Positions.need(id)
	rest.sort_custom(func(x: String, y: String) -> bool: return need[x] > need[y])
	var pages := [15, 16, 17, 18]
	var k := 0
	while a.size() + b.size() + c.size() < many and not rest.is_empty():
		var page: int = pages[k % 4]
		k += 1
		var i := rest.find_custom(func(id: String) -> bool: return int(Murakkab.entry(id)["page"]) == page)
		c.append(rest.pop_at(i if i >= 0 else 0))
	for more in hard.slice(a.size()) + with_help.slice(b.size()):      # (all have gone wrong once: then more of those)
		if a.size() + b.size() + c.size() < many:
			c.append(more)
	var out: Array[String] = []
	var others := b + c
	while not a.is_empty() or not others.is_empty():      # (a hard one, another one, a hard one ...)
		if not a.is_empty():
			out.append(a.pop_front())
		if not others.is_empty():
			out.append(others.pop_front())
	return out


static func has_sign(id: String, signs: Array) -> bool:
	return Murakkab.letters(id).any(func(one: String) -> bool: return signs.has(one))


## The twenty of the last library, five parts of four: together they have two to ten letters, letters that come twice, letters that hold no hand, lam-alif, the hamza in its shapes and the round ta.
static func exam() -> Array[String]:
	var all := Murakkab.all()
	var size := func(from: int, to: int) -> Callable: return func(id: String) -> bool: return Murakkab.letters(id).size() >= from and Murakkab.letters(id).size() <= to
	var hamza := func(id: String) -> bool: return has_sign(id, ["29_hamza", "29_hamza@seat", "29_hamza@alif", "29_hamza@low", "29_hamza@waw"]) and Murakkab.letters(id).size() > 2
	var ta := func(id: String) -> bool: return has_sign(id, ["03_ta@round"])
	var open_ := func(id: String) -> bool: return Murakkab.gaps(id).size() == 1 and Murakkab.letters(id).size() in [3, 4]
	var twice := func(id: String) -> bool: return Murakkab.letters(id).size() >= 6 and Murakkab.letters(id).any(func(one: String) -> bool: return Murakkab.letters(id).count(one) > 1)
	var lam_alif := func(id: String) -> bool: return id == "mk_15_1_6"
	var wants := [
		size.call(2, 2), size.call(3, 3), open_, size.call(5, 5),
		size.call(3, 3), size.call(4, 4), ta, size.call(6, 7),
		size.call(3, 3), hamza, size.call(5, 5), twice,
		lam_alif, size.call(3, 3), size.call(5, 5), size.call(6, 7),
		size.call(3, 3), size.call(4, 4), size.call(6, 7), size.call(9, 10)]
	var clean: Array = Murakkab.CLEAN      # (mk_game.gd preloads this script: never the other way round as well)
	var out: Array[String] = []
	for k in wants.size():
		var fit := all.filter(func(id: String) -> bool: return (wants[k] as Callable).call(id) and not out.has(id) and (id != "mk_15_1_6" or k == 12) and (not clean.has(id) or k < 8 or k > 15))      # (lam-alif is kept for its own place)
		fit.shuffle()
		if k % 2 == 0:                       # (every other one: the one that sits least firmly)
			fit.sort_custom(func(a: String, b: String) -> bool: return wrongs(a) * 100 - Mastery.score(a) > wrongs(b) * 100 - Mastery.score(b))
		out.append(fit[0])
	return out


## The list of a level: chosen anew when `fresh`, else as it was kept.
static func list(what: String, many: int, fresh: bool) -> Array[String]:
	var kept: Dictionary = (SaveManager.get_setting(KEY, {}) as Dictionary).duplicate(true)
	var out: Array[String] = []
	if not fresh and kept.get(what) is Array:
		out.assign((kept[what] as Array).filter(Murakkab.is_item))
	if out.size() < many:
		out = exam() if what == "exam" else pick(many)
		kept[what] = out
		SaveManager.set_setting(KEY, kept)
		SaveManager.save_now()
	return out
