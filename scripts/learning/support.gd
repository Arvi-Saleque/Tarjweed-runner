extends RefCounted
## Support - how much help the learning games of a child give, for every kind of thing by itself: somebody may know the letters by ear long before he finds them inside a murakkab.
##
## The age (AgePreset) says where a child begins. What it does alone moves that by at most one step, up or down. So there are five levels:
##   0  two answers, help very soon    1  two, later three    2  three (as the games always were)    3  three, later four    4  four where there are four fair ones, help late
## Nobody is told about it, nothing is called easy or hard, and it never looks at how long somebody thinks: only at what was found alone, what was missed, and what needed help.
##
## Rules (all small and slow on purpose):
##   more help   when four of the last six answers were missed or needed help
##   less help   when at least seven of the last eight were right alone, about four different things or more, and at most one step up a day
##   back again  from less help as soon as three of the last six went wrong; from more help when five of six went well
##   after every change the answers begin to be gathered anew; so it never swings to and fro
##   after two weeks away nobody begins with less help than its age has
## The questions for the stars do not follow it (conditions()): two children of one age are always asked under the same conditions.
##
## Kept in the setting "learning_support": {"murakkab:place": {"s": -1..1, "r": "1101h0" (1 alone, 0 missed, h with help), "i": [the things asked], "up": day of the last step up, "d": day of the last answer}}

const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const KEY := "learning_support"
const KEEP := 8
const AWAY := 14
## Seconds until Doel offers help, by level (the middle ones are those of the three ages).
const HINTS: Array[float] = [5.0, 6.0, 9.0, 14.0, 16.0]
## How often one that looks nearly the same stands beside the right one (stage 1).
const ALIKE: Array[float] = [0.2, 0.35, 0.5, 0.7, 0.85]
## So many misses until Doel points.
const MISSES: Array[int] = [1, 2, 2, 2, 3]
const MOST := 4


static func _all() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(KEY, {})
	return kept if kept is Dictionary else {}


static func _entry(world: String, kind: String) -> Dictionary:
	var kept: Variant = _all().get("%s:%s" % [world, kind], {})
	return kept if kept is Dictionary else {}


static func _today() -> int:
	return int((load("res://scripts/learning/mastery.gd") as GDScript).call("today"))      # (Mastery tells this script of every answer: they know each other)


## One step more (-1), the same (0) or less help (1) than the age has.
static func step(world: String, kind: String) -> int:
	var one := _entry(world, kind)
	var s := clampi(int(one.get("s", 0)), -1, 1)
	return mini(s, 0) if _today() - int(one.get("d", _today())) >= AWAY else s


static func level(world: String, kind: String) -> int:
	return clampi(1 + AgePreset.band_number() + step(world, kind), 0, MOST)


## Over all kinds of a world (how long the little adventure of the day is).
static func overall(world: String) -> int:
	var sum := 0
	var many := 0
	for kind in Skills.KINDS:
		if not _entry(world, kind).is_empty():
			sum += step(world, kind)
			many += 1
	return clampi(1 + AgePreset.band_number() + (roundi(float(sum) / many) if many > 0 else 0), 0, MOST)


## How many answers lie there in a practice game that has three as a rule. `later`: the second half of its rounds. `fair`: so many fair ones there are at all.
static func choices(at: int, later: bool, fair: int = 4) -> int:
	return clampi([2, 3 if later else 2, 3, 4 if later else 3, 4][at], 2, maxi(2, fair))


## Every first answer (Mastery.record).
static func note(world: String, kind: String, item: String, right: bool, helped: bool) -> void:
	if not kind in Skills.KINDS:
		return
	var all := _all().duplicate(true)
	var key := "%s:%s" % [world, kind]
	var one: Dictionary = all.get(key, {}) if all.get(key, {}) is Dictionary else {}
	var day := _today()
	var s := step(world, kind)
	var row := str(one.get("r", "")) if s == int(one.get("s", 0)) else ""
	var items: Array = (one.get("i", []) as Array).duplicate() if one.get("i", []) is Array and not row.is_empty() else []
	row = (row + ("h" if helped else ("1" if right else "0"))).right(KEEP)
	items.append(item)
	items = items.slice(-KEEP)
	var six := row.right(6)
	var up := int(one.get("up", -1))
	var to := s
	if row.length() >= 6:
		var alone := six.count("1")
		if s > 0 and alone <= 3:
			to = 0
		elif s == 0 and alone <= 2:
			to = -1
		elif s < 0 and alone >= 5:
			to = 0
		elif s == 0 and row.length() >= KEEP and row.count("1") >= 7 and up != day and _different(items) >= 4:
			to = 1
			up = day
	if to != s:
		row = ""
		items = []
	all[key] = {"s": to, "r": row, "i": items, "up": up, "d": day}
	SaveManager.set_setting(KEY, all)


static func _different(items: Array) -> int:
	var seen := {}
	for one: Variant in items:
		seen[one] = true
	return seen.size()


## Under which conditions the questions for the stars are asked: kept beside the stars, so that it can always be said what they mean.
static func conditions(world: String) -> Dictionary:
	return {"band": AgePreset.band(), "answers": AgePreset.choices() if world == "letters" else 3}
