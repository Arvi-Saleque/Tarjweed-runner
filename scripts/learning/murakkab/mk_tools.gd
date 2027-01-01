extends RefCounted
## MkTools - what the games "murakkab by eye" need to know (docs/MURAKKAB-GAME-LIBRARY.md). Only reckoning, no scene. The data is the book's own (Murakkab); the taking apart, the forms and the wrong answers were there
## already (Murakkab.letters / forms / gaps, MkQuestions, MkWord.spans), so here stands only what was missing: which murakkab may be played with at all, others as long as this one, others that begin like it, others
## with the same letter in another place, and pairs for the cards. Whole murakkab come only from the book: nobody invents a wrong one. Wrong are only letters that stand apart.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Questions = preload("res://scripts/learning/isles/mk_questions.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
## Names that stay whole until the owner has decided (docs/MURAKKAB-REDESIGN-PLAN.md, question 1): Muhammad, Rasul, Ismail, Ibrahim. (The names of Allah and the others on clean leaves: Murakkab.CLEAN, MkWord.WHOLE.)
const KEPT_WHOLE := ["محمد", "رسول", "اسمعيل", "ابراهيم"]


## May it be taken apart, hidden, mixed, carried?
static func open_for(id: String) -> bool:
	return Murakkab.is_item(id) and not id.begins_with(Murakkab.ZABAR) and not Murakkab.CLEAN.has(id) and not MkWord.WHOLE.has(id) and not KEPT_WHOLE.has(Murakkab.text(id))


## All of the book that may be played with, `from` .. `to` letters long.
static func pool(from: int = 2, to: int = 9) -> Array[String]:
	var out: Array[String] = []
	for id in Murakkab.all():
		if open_for(id) and Murakkab.letters(id).size() >= from and Murakkab.letters(id).size() <= to:
			out.append(id)
	return out


static func names(id: String) -> Array:
	return Questions.names_of(id)


## Others with as many letters, none of them read like it or like each other.
static func same_length(id: String, those: Array) -> Array[String]:
	return _others(id, those, func(a: Array, b: Array) -> bool: return a.size() == b.size())


## Others that begin with the same letter (`how_many`: with the same first two ...).
static func same_start(id: String, those: Array, how_many: int = 1) -> Array[String]:
	return _others(id, those, func(a: Array, b: Array) -> bool: return a.size() > how_many and b.size() > how_many and a.slice(0, how_many) == b.slice(0, how_many))


static func _others(id: String, those: Array, fits: Callable) -> Array[String]:
	var out: Array[String] = []
	var seen := {",".join(names(id)): true}
	for one: String in those:
		var key := ",".join(names(one))
		if not seen.has(key) and fits.call(names(id), names(one)):
			seen[key] = true
			out.append(one)
	return out


## `many` wrong murakkab beside this one, for the EYE: as long as it if the book has such ones, and among those the nearest (MkQuestions weighs first, last and length against each other, so that no single letter
## gives the right one away). No two are read alike.
static func beside(id: String, many: int, those: Array) -> Array[String]:
	var long := same_length(id, those)
	return Questions.words(id, many, long if long.size() >= many else _others(id, those, func(_a: Array, _b: Array) -> bool: return true))


## The places at which a letter of it can be asked by its shape: where it holds a hand.
static func places(id: String) -> Array[int]:
	var out: Array[int] = []
	var forms := Murakkab.forms(id)
	for i in forms.size():
		if forms[i] in ["initial", "medial", "final"]:
			out.append(i)
	return out


## Its letters with one of them wrong: [the row, which place]. The wrong one looks like the right one and stands nowhere in the murakkab.
static func one_wrong(id: String) -> Array:
	var ids := Murakkab.letters(id)
	var spot := randi_range(0, ids.size() - 1)
	var row: Array = ids.duplicate()
	row[spot] = Questions.alike(ids[spot], ids, false)[0]
	return [row, spot]


## `many` murakkab for the cards: each is read in another way, and no two have the same letters in another order (their separated letters would look like partners).
static func for_cards(many: int, those: Array) -> Array[String]:
	var bag := those.duplicate()
	bag.shuffle()
	var out: Array[String] = []
	var seen := {}
	for one: String in bag:
		var letters := names(one).duplicate()
		letters.sort()
		if out.size() < many and open_for(one) and not seen.has(letters):
			seen[letters] = true
			out.append(one)
	return out
