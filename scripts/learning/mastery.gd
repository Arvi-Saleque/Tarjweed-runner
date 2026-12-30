extends RefCounted
## Mastery - what the child knows of each letter, kept on the phone with
## simple rules (no internet, no account).
##
## For every letter it keeps:
##   ar / aw  heard-and-found right / wrong (the letter's sound -> its shape)
##   vr / vw  seen-and-matched right / wrong (shape -> the same shape)
##   pr       practice moves that count lightly (memory cards, tracing)
##   h        how often Doel had to help (a hint)
##   conf     which letter it was mixed up with, and how often
##   recent   the last 10 first tries without a hint (1 right, 0 wrong)
##   box      the revision box 0..5; box n comes back after BOX_DAYS[n] days
##   due      the day it should come back (day number, see today())
##   last     the day it was last played
##
## Revision follows the plan "same day, 1, 3, 7, 14 days": a first try
## right without a hint on or after its day moves the letter one box up; a
## miss puts it back in box 0 (again today). A hinted answer never moves it
## up. Nothing is ever taken away from the child: this is only for choosing
## what comes next and for the grown-ups' page.
##
## Saved in the setting "learning_mastery". Old saves are kept: the first
## time it runs, it starts from the letter counts the game already has
## (ListenManager letter stats), and never changes those.

const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const Support = preload("res://scripts/learning/support.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const KEY := "learning_mastery"
const SKILL_AUDIO := "audio"
const SKILL_VISUAL := "visual"
const SKILL_PRACTICE := "practice"
const BOX_DAYS: Array[int] = [0, 1, 3, 7, 14, 30]
const RECENT_KEEP: int = 10

const STATE_NEW := "new"
const STATE_LEARNING := "learning"
const STATE_WEAK := "weak"
const STATE_GOOD := "good"
const STATE_MASTERED := "mastered"
const STATE_NAMES := {
	STATE_NEW: "নতুন", STATE_LEARNING: "শিখছে", STATE_WEAK: "আরও অনুশীলন",
	STATE_GOOD: "ভালো পারে", STATE_MASTERED: "পাকা",
}

## Tests move the calendar with this (days added to today).
static var day_offset: int = 0
## Tests can keep the save untouched by giving their own dictionary.
static var _cache: Dictionary = {}
static var _loaded: bool = false


static func today() -> int:
	return PlayLog.today() + day_offset


static func _data() -> Dictionary:
	if not _loaded:
		_loaded = true
		var saved: Variant = SaveManager.get_setting(KEY, {})
		_cache = (saved as Dictionary).duplicate(true) if saved is Dictionary else {}
		if not _cache.has("letters"):
			_seed(_cache)
		_mend(_cache)
	return _cache


## What cannot be read is left out, and nothing else with it. A day stands once (see SaveManager.whole_numbers).
static func _mend(data: Dictionary) -> void:
	if not data.get("letters") is Dictionary:
		data["letters"] = {}
	var letters: Dictionary = data["letters"]
	for id: Variant in letters.keys():
		if not letters[id] is Dictionary:
			letters.erase(id)
			continue
		var rec: Dictionary = letters[id]
		if rec.has("recent") and not rec["recent"] is Array:
			rec["recent"] = []
		if rec.get("days") is Array:
			var days: Array = []
			for day: Variant in rec["days"]:
				if not days.has(int(day)):
					days.append(int(day))
			rec["days"] = days


## Forget the cached copy (after a test or a save reset).
static func forget() -> void:      # (not "reload": that is a function of every Script, and it would win)
	_loaded = false
	_cache = {}


static func _save() -> void:
	SaveManager.set_setting(KEY, _cache.duplicate(true))


## (Journey.start_anew, for testing.)
static func forget_things(ids: Array) -> void:
	for id: Variant in ids:
		(_data()["letters"] as Dictionary).erase(str(id))
	_save()


## First run: start from the counts the game already saved.
static func _seed(data: Dictionary) -> void:
	var letters := {}
	var stats: Dictionary = ListenManager.get_letter_stats()
	var day := today()
	for letter_id in stats.keys():
		var entry: Variant = stats[letter_id]
		if not (entry is Dictionary):
			continue
		var right := int((entry as Dictionary).get("right", 0))
		var wrong := int((entry as Dictionary).get("wrong", 0))
		if right + wrong <= 0:
			continue
		var rec := _blank()
		rec["ar"] = right
		rec["aw"] = wrong
		var ratio := float(right) / float(right + wrong)
		rec["box"] = 1 if ratio >= 0.75 and right >= 3 else 0
		rec["due"] = day
		rec["last"] = day
		var recent: Array = []
		for i in mini(6, right + wrong):
			recent.append(1 if float(i) / 6.0 < ratio else 0)
		rec["recent"] = recent
		letters[str(letter_id)] = rec
	data["letters"] = letters
	data["seeded_from_stats"] = not letters.is_empty()
	data["version"] = 1


static func _blank() -> Dictionary:
	return {"ar": 0, "aw": 0, "vr": 0, "vw": 0, "pr": 0, "h": 0, "conf": {}, "recent": [],
		"box": 0, "due": today(), "last": -1, "first": today()}


static func get_record(letter_id: String) -> Dictionary:
	var letters: Dictionary = _data().get("letters", {})
	var rec: Variant = letters.get(letter_id, {})
	return (rec as Dictionary) if rec is Dictionary else {}


## So many things were met for the first time on this day.
static func met_on(day: int) -> int:
	return all_records().values().filter(func(rec: Variant) -> bool: return rec is Dictionary and int((rec as Dictionary).get("first", -1)) == day).size()


static func all_records() -> Dictionary:
	return _data().get("letters", {})


## One shape, two things to know (Qaida pages 9 to 14): whose it is ("name") and where it sits ("place"). Kept as [right, wrong].
static func note_side(letter_id: String, side: String, right: bool) -> void:
	var data := _data()
	var letters: Dictionary = data.get("letters", {})
	var rec: Dictionary = (letters.get(letter_id, {}) as Dictionary).duplicate(true) if letters.get(letter_id, {}) is Dictionary else {}
	if rec.is_empty():
		rec = _blank()
	var kept: Array = rec.get(side, [0, 0]) if rec.get(side, []) is Array and (rec.get(side, []) as Array).size() == 2 else [0, 0]
	rec[side] = [int(kept[0]) + int(right), int(kept[1]) + int(not right)]
	letters[letter_id] = rec
	data["letters"] = letters
	_save()


## The side of this shape that is known less (""): "name" or "place"; never asked counts as not known.
static func weaker_side(letter_id: String) -> String:
	var rec: Variant = (_data().get("letters", {}) as Dictionary).get(letter_id, {})
	var sum := {}
	for side in ["name", "place"]:
		var kept: Variant = (rec as Dictionary).get(side, [0, 0]) if rec is Dictionary else [0, 0]
		sum[side] = int(kept[0]) - 2 * int(kept[1])
	return "" if sum["name"] == sum["place"] else ("name" if sum["name"] < sum["place"] else "place")


## The child answered a question about `letter_id`.
##   skill    audio (heard it, found it) / visual (saw it, matched it) / practice, or one of the finer
##             kinds of Skills ("place", "sequence:ear" ...): the ear's count under audio, all others
##             under visual, and each once more in `sk`, by its kind
##             self (the child says it has read it: nobody heard it) and shown (it only touched
##             to hear) are counted by themselves and prove nothing
##   correct  the first try was right
##   hinted   Doel showed the way before the answer
##   chosen   the letter the child picked instead (for mix-ups)
##   few       only two answers lay there (Support): right by chance half of the time, so it
##             counts as found with help
##   first_try  only first tries count for revision; retries only teach
## One answer. Besides the old counters it keeps, apart:
##   ic / ac   right answers given alone (first try, no help) / with help
##   acts      the activities where the letter was found alone (recall
##             across different games, not one game's pattern)
##   days      the days it was found alone (delayed recall, not one sitting)
##   quick     taps before the sound could even finish (likely guesses:
##             they count for nothing either way)
static func record(letter_id: String, skill: String, correct: bool, hinted: bool = false,
		chosen: String = "", first_try: bool = true, activity: String = "", quick: bool = false, few: bool = false) -> void:
	if letter_id.is_empty() or ListenManager.get_letter(letter_id).is_empty():
		return
	var data := _data()
	var letters: Dictionary = data.get("letters", {})
	var rec: Dictionary = (letters.get(letter_id, {}) as Dictionary).duplicate(true) if letters.get(letter_id, {}) is Dictionary else {}
	if rec.is_empty():
		rec = _blank()
	var day := today()
	rec["last"] = day
	if skill in [Skills.SELF, Skills.SHOWN]:
		var own := "sr" if skill == Skills.SELF else "sn"
		rec[own] = int(rec.get(own, 0)) + 1
		letters[letter_id] = rec
		data["letters"] = letters
		_save()
		return
	if quick and first_try and skill != SKILL_PRACTICE:
		# Tapped before the letter was even heard: no credit, no blame.
		rec["quick"] = int(rec.get("quick", 0)) + 1
		letters[letter_id] = rec
		data["letters"] = letters
		_save()
		return
	if first_try:
		Support.note(world_of(letter_id), Skills.kind(skill), letter_id, correct, hinted)
	if hinted:
		rec["h"] = int(rec.get("h", 0)) + 1
	hinted = hinted or few
	if correct:
		var alone := first_try and not hinted and skill != SKILL_PRACTICE
		if alone:
			rec["ic"] = int(rec.get("ic", 0)) + 1
			var acts: Array = rec.get("acts", []) if rec.get("acts", []) is Array else []
			var act := activity if not activity.is_empty() else skill
			if not acts.has(act):
				acts.append(act)
			rec["acts"] = acts
			var days: Array = rec.get("days", []) if rec.get("days", []) is Array else []
			if not days.has(day):
				days.append(day)
			while days.size() > 8:
				days.pop_front()
			rec["days"] = days
		else:
			rec["ac"] = int(rec.get("ac", 0)) + 1
	match skill if not hinted else SKILL_PRACTICE:      # (what was shown, or found with Doel's help, is practice: neither right nor wrong of the child alone)
		SKILL_PRACTICE:
			rec["pr"] = int(rec.get("pr", 0)) + 1
		_:
			var key := ("ar" if correct else "aw") if Skills.by_ear(skill) else ("vr" if correct else "vw")
			rec[key] = int(rec.get(key, 0)) + 1
			if first_try:
				_count_kind(rec, Skills.kind(skill), correct)
	if not correct and not chosen.is_empty() and chosen != letter_id and not ListenManager.get_letter(chosen).is_empty():
		var conf: Dictionary = rec.get("conf", {}) if rec.get("conf", {}) is Dictionary else {}
		conf[chosen] = int(conf.get(chosen, 0)) + 1
		rec["conf"] = conf
	if first_try and skill != SKILL_PRACTICE:
		if not hinted:
			var recent: Array = rec.get("recent", []) if rec.get("recent", []) is Array else []
			recent.append(1 if correct else 0)
			while recent.size() > RECENT_KEEP:
				recent.pop_front()
			rec["recent"] = recent
			PlayLog.answer(correct, day)
			if correct and int(rec.get("box", 0)) > 0 and come(rec, day):
				PlayLog.add("back", 1, day)
		elif correct:
			PlayLog.add("mend" if activity in ["mend", "look_again"] else "helped", 1, day)
		_move_box(rec, correct, hinted, day)
	letters[letter_id] = rec
	data["letters"] = letters
	_save()


## How it went alone, by the kind of question: {"place": [right, wrong], ...}. (The same answers as above, only sorted: never add the two.)
static func _count_kind(rec: Dictionary, what: String, right: bool) -> void:
	var all: Dictionary = (rec.get("sk", {}) as Dictionary).duplicate() if rec.get("sk", {}) is Dictionary else {}
	var kept: Array = all.get(what, [0, 0]) if all.get(what, []) is Array and (all.get(what, []) as Array).size() == 2 else [0, 0]
	all[what] = [int(kept[0]) + int(right), int(kept[1]) + int(not right)]
	rec["sk"] = all


## [right, wrong] alone in one kind of question.
static func by_kind(letter_id: String, what: String) -> Vector2i:
	var all: Variant = get_record(letter_id).get("sk", {})
	var kept: Variant = (all as Dictionary).get(what, []) if all is Dictionary else []
	return Vector2i(int(kept[0]), int(kept[1])) if kept is Array and (kept as Array).size() == 2 else Vector2i.ZERO


## An answer about a rule (who holds the hand of the next?): kept with the letter, but it says nothing about whether the letter itself is known.
static func note_rule(letter_id: String, what: String, right: bool) -> void:
	if ListenManager.get_letter(letter_id).is_empty():
		return
	var data := _data()
	var letters: Dictionary = data.get("letters", {})
	var rec: Dictionary = (letters.get(letter_id, {}) as Dictionary).duplicate(true) if letters.get(letter_id, {}) is Dictionary else {}
	if rec.is_empty():
		rec = _blank()
	_count_kind(rec, what, right)
	letters[letter_id] = rec
	data["letters"] = letters
	_save()


## Has its day come? A clock that was set forward and back again leaves a day far off: no letter waits longer than its box says.
static func come(rec: Dictionary, day: int) -> bool:
	var due := int(rec.get("due", day))
	return due <= day or due > day + BOX_DAYS[clampi(int(rec.get("box", 0)), 0, BOX_DAYS.size() - 1)]


## The child found this letter alone inside something bigger (in a murakkab, or behind a shape). That is no answer about the letter by itself: nothing is counted, no box moves, no star of knowing is won.
## It is only kept that it was seen today, so that the little adventure need not ask for it by itself so soon (Daily.reason) and has room for what nobody has seen for long. Only for what was met before.
static func found_inside(letter_id: String) -> void:
	var rec := get_record(letter_id)
	if rec.is_empty() or int(rec.get("in", -1)) == today():
		return
	rec["in"] = today()
	_save()


## Days until its turn comes, counted from when it was seen inside something: 0 when that is no reason to wait.
static func rests(rec: Dictionary, day: int) -> int:
	var ago := day - int(rec.get("in", -1000))
	return maxi(0, BOX_DAYS[clampi(int(rec.get("box", 0)), 0, BOX_DAYS.size() - 1)] - ago) if ago >= 0 else 0


static func _move_box(rec: Dictionary, correct: bool, hinted: bool, day: int) -> void:
	var box := int(rec.get("box", 0))
	if not correct:
		rec["box"] = 0
		rec["due"] = day
		return
	if hinted:
		return
	# Only a right answer on (or after) its day counts as a revision; box 0
	# may go to box 1 the same day (the "same day" review).
	if come(rec, day) or box == 0:
		box = mini(box + 1, BOX_DAYS.size() - 1)
		rec["box"] = box
		rec["due"] = day + BOX_DAYS[box]


static func _accuracy(rec: Dictionary) -> float:
	var recent: Array = rec.get("recent", []) if rec.get("recent", []) is Array else []
	if recent.is_empty():
		return 0.0
	var right := 0
	for v in recent:
		right += int(v)
	return float(right) / float(recent.size())


static func attempts(letter_id: String) -> int:
	var rec := get_record(letter_id)
	return int(rec.get("ar", 0)) + int(rec.get("aw", 0)) + int(rec.get("vr", 0)) + int(rec.get("vw", 0))


## 0..100: how well the child knows the letter (recent first tries,
## revision box, a little less when Doel had to help often).
static func score(letter_id: String) -> int:
	var rec := get_record(letter_id)
	if rec.is_empty() or (rec.get("recent", []) as Array).is_empty():
		return 0
	var acc := _accuracy(rec)
	var box := float(int(rec.get("box", 0))) / float(BOX_DAYS.size() - 1)
	var tries := maxi(1, attempts(letter_id))
	var hint_ratio := clampf(float(int(rec.get("h", 0))) / float(tries), 0.0, 1.0)
	var value := acc * 0.6 + box * 0.4 - hint_ratio * 0.15
	var depth := clampf(float((rec.get("recent", []) as Array).size()) / 5.0, 0.4, 1.0)
	return clampi(int(round(value * depth * 100.0)), 0, 100)


## Good or mastered needs proof, not luck: three answers or more, right answers found alone in at
## least two different activities, and (for mastered) on two different
## days, besides the recent accuracy and the revision box.
static func state(letter_id: String) -> String:
	var rec := get_record(letter_id)
	var recent: Array = rec.get("recent", []) if rec.get("recent", []) is Array else []
	if rec.is_empty() or recent.is_empty():
		return STATE_NEW
	var acc := _accuracy(rec)
	var box := int(rec.get("box", 0))
	var acts := (rec.get("acts", []) as Array).size() if rec.get("acts", []) is Array else 0
	var days := (rec.get("days", []) as Array).size() if rec.get("days", []) is Array else 0
	if box >= 4 and acc >= 0.85 and recent.size() >= 5 and acts >= 2 and days >= 2:
		return STATE_MASTERED if _every_letter(letter_id) else STATE_GOOD
	if recent.size() >= 3 and acc < 0.6 and recent.slice(-3).has(0):      # (three in a row alone: it is coming back)
		return STATE_WEAK
	# Found alone nearly always, in two games and on two days: one slip (which sends it back to box 0, so it comes again
	# soon) does not make it unknown.
	if recent.size() >= 6 and acc >= 0.85 and acts >= 2 and days >= 2:
		return STATE_GOOD
	# (Two lucky touches are no proof: three answers. A letter that was good before this was asked for, and was not played since, stays good.)
	if box >= 2 and acc >= 0.7 and (recent.size() >= 3 or not rec.has("sk")) and (acts >= 2 or int(rec.get("ic", 0)) == 0 and recent.size() >= 5):
		return STATE_GOOD
	return STATE_LEARNING


## A murakkab is "mastered" only when each of its letters was found alone too, the last time (MkPositions). Until such answers are kept at all (an older save) it is as it was.
static func _every_letter(id: String) -> bool:
	if not id.begins_with("mk_"):
		return true
	var positions: GDScript = load("res://scripts/learning/isles/mk_positions.gd")
	return positions.call("known_or_unasked", id)


## The same six steps everywhere: "" (never met), "introduced", "practising", "developing", "recognised", "steady", "revise" (names: MkPositions.STANDINGS). It goes down again when the last answers
## were wrong, and up again after right ones.
static func standing(letter_id: String) -> String:
	var rec := get_record(letter_id)
	if rec.is_empty():
		return ""
	var recent: Array = rec.get("recent", []) if rec.get("recent", []) is Array else []
	if recent.is_empty():
		return "practising" if int(rec.get("pr", 0)) + int(rec.get("ac", 0)) + int(rec.get("h", 0)) + int(rec.get("sr", 0)) + attempts(letter_id) > 0 else "introduced"
	var st := state(letter_id)
	if st == STATE_WEAK or int(recent[-1]) == 0:
		return "revise"
	var ago := today() - int(rec.get("due", today()))
	if int(rec.get("in", -1)) >= 0:              # (found inside a murakkab since: its turn was put off till then)
		ago = mini(ago, today() - int(rec["in"]) - BOX_DAYS[clampi(int(rec.get("box", 0)), 0, BOX_DAYS.size() - 1)])
	if st in [STATE_MASTERED, STATE_GOOD] and long_ago(int(rec.get("box", 0)), ago):
		return "revise"
	return {STATE_MASTERED: "steady", STATE_GOOD: "recognised"}.get(st, "developing")


## Its day went by so long ago (as long again as it was to wait, two weeks at least) that nobody can say whether it is still known. Only the page for the grown-ups says so (standing); what the child
## has in gold stays gold.
static func long_ago(box: int, waited: int) -> bool:
	return waited > maxi(14, BOX_DAYS[clampi(box, 0, BOX_DAYS.size() - 1)])


## Pronunciation is checked by a grown-up (or teacher) by ear and kept apart
## from recognition: "" not checked yet, "ok" says it well, "practice"
## needs practice.
const PRON_NAMES := {"": "যাচাই বাকি", "ok": "শুদ্ধ বলে", "practice": "উচ্চারণ অনুশীলন"}


static func pron(letter_id: String) -> String:
	return str(get_record(letter_id).get("pron", ""))


static func set_pron(letter_id: String, value: String) -> void:
	if ListenManager.get_letter(letter_id).is_empty():
		return
	var data := _data()
	var letters: Dictionary = data.get("letters", {})
	var rec: Dictionary = (letters.get(letter_id, {}) as Dictionary).duplicate(true) if letters.get(letter_id, {}) is Dictionary else _blank()
	if rec.is_empty():
		rec = _blank()
	rec["pron"] = value
	rec["pron_day"] = today()
	letters[letter_id] = rec
	data["letters"] = letters
	_save()


## Right answers given alone vs with help, for the grown-ups' page.
static func alone_and_helped(letter_id: String) -> Vector2i:
	var rec := get_record(letter_id)
	return Vector2i(int(rec.get("ic", 0)), int(rec.get("ac", 0)))


## In how many different activities / on how many days found alone.
static func evidence(letter_id: String) -> Vector2i:
	var rec := get_record(letter_id)
	var acts := (rec.get("acts", []) as Array).size() if rec.get("acts", []) is Array else 0
	var days := (rec.get("days", []) as Array).size() if rec.get("days", []) is Array else 0
	return Vector2i(acts, days)


## The activity where the letter was found alone most recently is avoided
## by a revision: it brings the letter back in another game (recall across
## activities). Returns the acts list.
static func activities_of(letter_id: String) -> Array:
	var rec := get_record(letter_id)
	return (rec.get("acts", []) as Array).duplicate() if rec.get("acts", []) is Array else []


static func state_name(letter_id: String) -> String:
	return str(STATE_NAMES.get(state(letter_id), ""))


## Letters whose revision day has come (played before), most urgent first.
static func due_letters(day: int = -999999, world: String = "letters") -> Array[String]:
	if day == -999999:
		day = today()
	var rows: Array = []
	var letters := all_records()
	for letter_id in letters.keys():
		if world != "*" and world_of(str(letter_id)) != world or ListenManager.get_letter(str(letter_id)).is_empty():      # (of a stage this version does not know: kept, but not asked)
			continue
		var rec: Dictionary = letters[letter_id]
		if (rec.get("recent", []) as Array).is_empty():
			continue
		if come(rec, day):
			rows.append([int(rec.get("due", day)), score(str(letter_id)), str(letter_id)])
	rows.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array[String] = []
	for row in rows:
		out.append(str(row[2]))
	return out


## The `count` letters that need help most (tried at least twice).
static func weak_letters(count: int = 5, world: String = "letters") -> Array[String]:
	var rows: Array = []
	var letters := all_records()
	for letter_id in letters.keys():
		if world != "*" and world_of(str(letter_id)) != world or ListenManager.get_letter(str(letter_id)).is_empty():
			continue
		var rec: Dictionary = letters[letter_id]
		if (rec.get("recent", []) as Array).size() < 2:
			continue
		var s := score(str(letter_id))
		if s < 70 or state(str(letter_id)) == STATE_WEAK:
			rows.append([s, str(letter_id)])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var out: Array[String] = []
	for row in rows:
		if out.size() >= count:
			break
		out.append(str(row[1]))
	return out


## The letter most often picked in place of `letter_id` ("" when none).
static func top_confusion(letter_id: String) -> String:
	var conf: Variant = get_record(letter_id).get("conf", {})
	if not (conf is Dictionary):
		return ""
	var best := ""
	var best_n := 0
	for other in (conf as Dictionary).keys():
		if int(conf[other]) > best_n:
			best_n = int(conf[other])
			best = str(other)
	return best


## Look-alike or sound-alike partners worth putting next to `letter_id`:
## the child's own mix-ups first, then the game's look-alike groups.
static func confusable(letter_id: String, pool: Array[String] = []) -> Array[String]:
	var own := StageBook.of_item(letter_id)
	if own:
		var those: Array[String] = []
		var mixed: Variant = get_record(letter_id).get("conf", {})
		for other: Variant in ((mixed as Dictionary).keys() if mixed is Dictionary else []) + Array(own.alike(letter_id)):
			if str(other) != letter_id and not those.has(str(other)) and (pool.is_empty() or pool.has(str(other))):
				those.append(str(other))
		return those
	if letter_id.contains("@"):
		return _confusable_form(letter_id, pool)
	if letter_id.contains("^") or letter_id.begins_with("mq_") or letter_id.begins_with("wd_"):
		return _confusable_qaida(letter_id, pool)
	var out: Array[String] = []
	var conf: Variant = get_record(letter_id).get("conf", {})
	if conf is Dictionary:
		var keys: Array = (conf as Dictionary).keys()
		keys.sort_custom(func(a, b) -> bool: return int(conf[a]) > int(conf[b]))
		for other in keys:
			if pool.is_empty() or pool.has(str(other)):
				out.append(str(other))
	for groups in [ListenManager.LOOK_ALIKE_GROUPS, ListenManager.SOUND_ALIKE_GROUPS]:
		for group in groups:
			if letter_id in group:
				for other in group:
					var id := str(other)
					if id != letter_id and not out.has(id) and (pool.is_empty() or pool.has(id)):
						out.append(id)
	return out


## A shape's partners: the same shape of look-alike letters (بـ تـ نـ),
## then the letter's own other shapes (بـ ـبـ ـب), the child's mix-ups first.
static func _confusable_form(item_id: String, pool: Array[String]) -> Array[String]:
	var out: Array[String] = []
	var conf: Variant = get_record(item_id).get("conf", {})
	if conf is Dictionary:
		for other in (conf as Dictionary).keys():
			if pool.is_empty() or pool.has(str(other)):
				out.append(str(other))
	var base := ListenManager.base_id(item_id)
	var form := ListenManager.form_of(item_id)
	for group in ListenManager.LOOK_ALIKE_GROUPS:
		if base in group:
			for other in group:
				var id := ListenManager.form_item(str(other), form)
				if str(other) != base and not out.has(id) and not ListenManager.get_letter(id).is_empty() and (pool.is_empty() or pool.has(id)):
					out.append(id)
	for other_form in ListenManager.real_forms(base):
		var id := ListenManager.form_item(base, other_form)
		if id != item_id and not out.has(id) and (pool.is_empty() or pool.has(id)):
			out.append(id)
	return out


## A marked letter's partners: the same letter with the other marks of
## its kind (the sound to tell apart), its lesson 4 partner (بًا next to بَ,
## بٰ next to بَ), then look-alike letters with the same mark. A muqatta'at's
## partners: openings that share its letters. A word's: words that start
## with the same letter or share most of its letters.
static func _confusable_qaida(item_id: String, pool: Array[String]) -> Array[String]:
	var out: Array[String] = []
	var conf: Variant = get_record(item_id).get("conf", {})
	if conf is Dictionary:
		for other in (conf as Dictionary).keys():
			if pool.is_empty() or pool.has(str(other)):
				out.append(str(other))
	var candidates: Array[String] = []
	if item_id.contains("^"):
		var base := ListenManager.base_id(item_id)
		var mark := ListenManager.mark_of(item_id)
		for m in QaidaBook.family_of(mark):
			candidates.append("%s^%s" % [base, m])
		var partner := QaidaBook.partner_mark(mark)
		if not partner.is_empty():
			candidates.append("%s^%s" % [base, partner])
		for groups in [ListenManager.LOOK_ALIKE_GROUPS, ListenManager.SOUND_ALIKE_GROUPS]:
			for group in groups:
				if base in group:
					for other in group:
						candidates.append("%s^%s" % [str(other), mark])
	elif item_id.begins_with("wd_"):
		var mine := QaidaBook.letters_of(str(ListenManager.get_letter(item_id).get("letter", "")))
		var scored: Array = []
		for other in QaidaBook.word_items():
			if other == item_id:
				continue
			var theirs := QaidaBook.letters_of(str(ListenManager.get_letter(other).get("letter", "")))
			var shared := 0
			for id in theirs:
				if id in mine:
					shared += 1
			if not theirs.is_empty() and not mine.is_empty() and theirs[0] == mine[0]:
				shared += 2
			if shared >= 2:
				scored.append([shared, other])
		scored.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
		for pair: Array in scored:
			candidates.append(str(pair[1]))
	else:
		var mine: Array = ListenManager.get_letter(item_id).get("letters", [])
		for n in range(1, 15):
			var other := "mq_%02d" % n
			for letter_id in ListenManager.get_letter(other).get("letters", []):
				if letter_id in mine:
					candidates.append(other)
					break
	for id in candidates:
		if id != item_id and not out.has(id) and (pool.is_empty() or pool.has(id)):
			out.append(id)
	return out


## A joined shape of this letter that the child has answered before ("": none).
static func met_shape(letter_id: String) -> String:
	for form in ListenManager.real_forms(letter_id):
		var id := ListenManager.form_item(letter_id, form)
		if attempts(id) > 0:
			return id
	return ""


## World of an id: "joined" for a World 2 shape, "muqattaat", "harakat",
## "tanween", "mashq_harakat" (words) and "khari" for Worlds 3-7, else
## "letters".
static func world_of(id: String) -> String:
	var own := StageBook.of_item(id)
	if own:
		return own.world()
	if id.contains("@"):
		return "joined"
	if id.begins_with("mk_"):
		return "murakkab"
	if id.begins_with("wd_"):
		return "mashq_harakat"
	if id.contains("^"):
		var mark := id.substr(id.find("^") + 1)
		if mark in QaidaBook.TANWEEN_ORDER:
			return "tanween"
		if mark in QaidaBook.KHARI_ORDER:
			return "khari"
		return "harakat"
	if id.begins_with("mq_"):
		return "muqattaat"
	return "letters"


## Weighted pick of a letter from `pool`: due and weak letters come up
## more, the last ones played are skipped.
static func pick(pool: Array[String], recent: Array[String] = []) -> String:
	if pool.is_empty():
		return ""
	var due := due_letters(-999999, "*")
	var bag: Array[String] = []
	for id in pool:
		if recent.has(id) and pool.size() > recent.size():
			continue
		bag.append(id)
		var st := state(id)
		if due.has(id):
			bag.append(id)
		if st == STATE_WEAK or st == STATE_NEW:
			bag.append(id)
			bag.append(id)
		elif st == STATE_LEARNING:
			bag.append(id)
	if bag.is_empty():
		bag = pool.duplicate()
	return bag[randi() % bag.size()]


## Average score of a set of letters (the World card, the parent page).
static func average(ids: Array[String]) -> int:
	if ids.is_empty():
		return 0
	var total := 0
	for id in ids:
		total += score(id)
	return int(round(float(total) / float(ids.size())))


static func count_in_state(wanted: String) -> int:
	var n := 0
	for letter: Dictionary in ListenManager.get_all_letters():
		if state(str(letter["id"])) == wanted:
			n += 1
	return n
