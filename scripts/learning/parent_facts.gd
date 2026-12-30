extends RefCounted
## ParentFacts - what the corner for grown-ups says about today, about the three stages, about what needs care and about the week. Every number is read from the books of the game (PlayLog, Mastery,
## MkPositions, Journey, Daily); nothing is estimated, and where too little is known that is said. What the child was given (stars, prizes) is never mixed with what it knows.
##
## Six steps, the same for a letter, a shape, a murakkab and a letter inside one (Mastery.standing, MkPositions.standing).

const Mastery = preload("res://scripts/learning/mastery.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const STEPS: Array[String] = ["introduced", "practising", "developing", "recognised", "steady", "revise"]
const STEP_NAMES := {"introduced": "দেখেছে", "practising": "অনুশীলন করছে", "developing": "শিখছে", "recognised": "নিজে চেনে", "steady": "পাকা", "revise": "আবার দেখা দরকার"}
const STEP_COLORS := {"introduced": Color("C9C2AE"), "practising": Color("E9C46A"), "developing": Color("8CC9A6"), "recognised": Color("4FAE7B"), "steady": Color("1F7A4D"), "revise": Color("E08A3C")}
## Nothing is said about a kind of question before so many answers were given alone, and it is called hard only below this share.
const ENOUGH := 8
const HARD := 0.6
const FORM_NAMES := {"initial": "শুরুর রূপ", "medial": "মাঝের রূপ", "final": "শেষের রূপ"}


static func bn(n: int) -> String:
	return KidUI.bn(n)


static func minutes(seconds: float) -> String:
	if seconds <= 0.0:
		return "০ মিনিট"
	return "১ মিনিটের কম" if seconds < 60.0 else Lang.f("%s মিনিট", bn(int(seconds / 60.0)))


# Today ------------------------------------------------------------------------------------------------------------------

static func today() -> Dictionary:
	PlayLog.flush()
	var day := Mastery.today()
	var row := PlayLog.day(day)
	var world := Journey.current_world()
	var next := Journey.next_mission_id(world)
	var limit := PlayTime.get_limit_minutes()
	return {"stage": Journey.worlds().find(world) + 1, "stage_name": str(Curriculum.world(world).get("name", "")), "level": Curriculum.mission_index(next) + 1 if not next.is_empty() else 0, "level_name": str(Curriculum.mission(next).get("title", "")),
		"done": Journey.done_count(world), "of": Curriculum.missions_of(world).size(), "learned_sec": int(row["sec"]), "played_sec": int(row["all"]), "limit_min": limit, "left_sec": PlayTime.left_seconds(),
		"new": Mastery.met_on(day), "alone": int(row["right"]), "helped": int(row["helped"]), "missed": int(row["wrong"]), "mended": int(row["mend"]), "revised": int(row["back"]), "waiting": waiting(), "played": int(row["all"]) > 0 or int(row["right"]) + int(row["wrong"]) > 0}


## So many things have their day today (or had it already).
static func waiting() -> int:
	var worlds: Array = Report.worlds()
	return Mastery.due_letters(-999999, "*").filter(func(id: String) -> bool: return worlds.has(Mastery.world_of(id))).size()


# The three stages -------------------------------------------------------------------------------------------------------

## {step: how many} over these items; "": never met.
static func steps_of(items: Array) -> Dictionary:
	var out := {"": 0}
	for step in STEPS:
		out[step] = 0
	for id: String in items:
		out[Mastery.standing(id)] += 1
	return out


## Right and wrong alone, over these items, in some kinds of question (Skills): Vector2i.
static func alone_in(items: Array, kinds: Array) -> Vector2i:
	var sum := Vector2i.ZERO
	for id: String in items:
		for kind: String in kinds:
			sum += Mastery.by_kind(id, kind)
	return sum


static func ear(items: Array) -> Vector2i:
	return items.reduce(func(sum: Vector2i, id: String) -> Vector2i: return sum + Vector2i(int(Mastery.get_record(id).get("ar", 0)), int(Mastery.get_record(id).get("aw", 0))), Vector2i.ZERO)


static func eye(items: Array) -> Vector2i:
	return items.reduce(func(sum: Vector2i, id: String) -> Vector2i: return sum + Vector2i(int(Mastery.get_record(id).get("vr", 0)), int(Mastery.get_record(id).get("vw", 0))), Vector2i.ZERO)


## Letters of one body taken for each other (ب for ت): only the dots tell them apart.
static func mixed_by_dots() -> int:
	var shapes: Dictionary = (load("res://scripts/learning/activities/letter_dots.gd") as GDScript).get_script_constant_map()["SHAPES"]
	var n := 0
	for id: String in Report.items_of("letters"):
		var conf: Variant = Mastery.get_record(id).get("conf", {})
		if conf is Dictionary and shapes.has(id):
			for other: String in conf:
				if shapes.has(other) and shapes[other][0] == shapes[id][0]:
					n += int(conf[other])
	return n


## Games of writing in the levels that are done: [done, all]. (Whether the letter was written well is not judged by the game.)
static func writing() -> Vector2i:
	var out := Vector2i.ZERO
	for entry: Dictionary in Curriculum.STAGE1:
		for step: String in entry["steps"]:
			if step.ends_with("_trace") or step == "ant_letters":
				out += Vector2i(int(Journey.is_passed(str(entry["id"]))), 1)
	return out


static func forms() -> Dictionary:
	var out := {}
	for form: String in FORM_NAMES:
		var items := Report.items_of("joined").filter(func(id: String) -> bool: return ListenManager.form_of(id) == form)
		out[form] = {"items": items, "steps": steps_of(items), "alone": alone_in(items, Skills.KINDS)}
	return out


## All letters inside the murakkab: {alone, helped, wrong, revise, untouched, of}.
static func positions() -> Dictionary:
	var out := {"alone": 0, "helped": 0, "wrong": 0, "revise": 0, "untouched": 0, "of": 0}
	for id in Murakkab.all():
		for s in Murakkab.letters(id).size():
			out["of"] += 1
			match Positions.standing(id, s):
				"steady", "recognised", "developing": out["alone"] += 1
				"practising": out["helped"] += 1
				"revise": out["wrong" if Positions.state(id, s) == "wrong" else "revise"] += 1
				_: out["untouched"] += 1
	return out


## Letters inside a murakkab that were missed the last time they were asked alone: [{id, spot, right, wrong}], the hardest first.
static func hard_positions(many: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in Murakkab.all():
		for s in Murakkab.letters(id).size():
			if Positions.state(id, s) == "wrong":
				var last := Positions.recent(id, s)
				out.append({"id": id, "spot": s, "right": last.count(true), "wrong": last.count(false)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["wrong"] - a["right"] > b["wrong"] - b["right"] or a["wrong"] - a["right"] == b["wrong"] - b["right"] and str(a["id"]) < str(b["id"]))
	return out.slice(0, many)


## Where in a murakkab it is hard: {"first", "middle", "last"}: Vector2i(right, wrong) of the last answers given alone.
static func by_place() -> Dictionary:
	var out := {"first": Vector2i.ZERO, "middle": Vector2i.ZERO, "last": Vector2i.ZERO}
	for id in Murakkab.all():
		var many := Murakkab.letters(id).size()
		for s in many:
			var last := Positions.recent(id, s)
			out["first" if s == 0 else ("last" if s == many - 1 else "middle")] += Vector2i(last.count(true), last.count(false))
	return out


# What needs care -------------------------------------------------------------------------------------------------------------

static func _is_hard(n: Vector2i) -> bool:
	return n.x + n.y >= ENOUGH and float(n.x) / (n.x + n.y) <= HARD


static func _of(n: Vector2i) -> String:
	return Lang.f("%s বারে %s বার নিজে পেরেছে", [bn(n.x + n.y), bn(n.x)])


## At most `many` of {kind, icon, text, why, items, help}: the clearest first. Never from one mistake: a pair from the third mix-up on, a kind of question from eight answers on. Kind words, no judgement of the child.
static func attention(many: int = 4) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pair in Report.mixed_pairs(6):
		if int(pair["times"]) >= 3 and out.size() < 2:
			var a := Report.name_of(pair["a"])
			var b := Report.name_of(pair["b"])
			out.append({"kind": "mixed", "icon": "i_family", "items": [pair["a"], pair["b"]], "text": Lang.f("%s আর %s মাঝে মাঝে গুলিয়ে যায়।", [a, b]), "why": Lang.f("%s বার একটার জায়গায় আরেকটা নিয়েছে", bn(int(pair["times"]))),
				"help": "দুটো পাশাপাশি রেখে জিজ্ঞেস করুন, “কোথায় আলাদা?” শিশুকে নিজে খুঁজে বলতে দিন।"})
	var place := by_place()
	for where: String in ["middle", "last"]:
		if _is_hard(place[where]):
			var those := hard_positions(40).filter(func(one: Dictionary) -> bool: return (int(one["spot"]) == Murakkab.letters(one["id"]).size() - 1) == (where == "last") and int(one["spot"]) > 0)
			out.append({"kind": where, "icon": "i_photo", "items": those.slice(0, 3).map(func(one: Dictionary) -> String: return one["id"]), "spots": those.slice(0, 3).map(func(one: Dictionary) -> int: return one["spot"]),
				"text": Lang.f("মুরাক্কাবের %s হরফ চিনতে আরেকটু অনুশীলন লাগবে।", ("ভেতরের" if where == "middle" else "শেষের")), "why": _of(place[where]),
				"help": "ডান দিক থেকে আঙুল রেখে একটা একটা করে হরফের নাম বলতে দিন।"})
			break
	match Report.harder_sense():
		"ear":
			out.append({"kind": "ear", "icon": "i_sound", "items": [], "text": "দেখে চিনতে পারে, নাম শুনে খুঁজে পেতে একটু সময় লাগে।", "why": Lang.f("শুনে: %s", _of(Report.ear_and_eye()["ear"])), "help": "ওস্তাদের আওয়াজ একসাথে শুনুন, তারপর বইয়ের পাতায় হরফটা খুঁজতে বলুন।"})
		"eye":
			out.append({"kind": "eye", "icon": "i_photo", "items": [], "text": "শুনে চিনতে পারে, দেখে মেলাতে একটু সময় লাগে।", "why": Lang.f("দেখে: %s", _of(Report.ear_and_eye()["eye"])), "help": "কায়দার পাতায় একই হরফ কয়টা আছে, আঙুল দিয়ে গুনতে বলুন।"})
	var shapes := forms()
	for form: String in shapes:
		if _is_hard(shapes[form]["alone"]):
			var weak: Array = (shapes[form]["items"] as Array).filter(func(id: String) -> bool: return Mastery.standing(id) == "revise")
			out.append({"kind": form, "icon": "i_book2", "items": weak.slice(0, 3), "text": Lang.f("হরফের %s চিনতে আরেকটু অনুশীলন লাগবে।", FORM_NAMES[form]), "why": _of(shapes[form]["alone"]), "help": "একই হরফ একা আর জোড়া অবস্থায় পাশাপাশি দেখান: “হাতটা কোন দিকে?”"})
			break
	var hands := alone_in(Report.items_of("murakkab") + Report.items_of("joined"), [Skills.JOINING])
	if _is_hard(hands):
		out.append({"kind": "joining", "icon": "i_family", "items": ["01_alif", "08_dal", "10_ra", "26_waw"], "text": "কোন হরফ পরেরটার হাত ধরে না, সেটা আরেকবার দেখা ভালো।", "why": _of(hands), "help": "আলিফ, দাল, যাল, রা, যা আর ওয়াও: এরা পরের হরফের হাত ধরে না। একসাথে নামগুলো বলুন।"})
	var weak_letters: Array = []
	for world: String in StageBook.ids():
		weak_letters.append_array(Mastery.weak_letters(3, world).filter(func(id: String) -> bool: return Report.right_wrong(id).y >= 2))
	if not weak_letters.is_empty():
		var three := weak_letters.slice(0, 3)
		out.append({"kind": "weak", "icon": "i_pencil", "items": three, "text": "এগুলো আরেকটু দেখা দরকার।", "why": "কদিন ধরে নিজে নিজে পারার চেয়ে ভুল বেশি হয়েছে", "help": Lang.f("আজ এই %s একসাথে দেখুন, ছুঁয়ে আওয়াজ শুনুন।", ("একটা" if three.size() == 1 else ("দুটো" if three.size() == 2 else "তিনটা")))})
	return out.slice(0, many)


# The week ---------------------------------------------------------------------------------------------------------------------

## {rows (seven days, the oldest first), sec, before_sec, days, before_days, right, all, before_right, before_all, trend, revised, daily, known (days there is a book of)}.
static func week() -> Dictionary:
	PlayLog.flush()
	var last := Mastery.today()
	var now := PlayLog.days(7, last)
	var before := PlayLog.days(7, last - 7)
	var sum := func(rows: Array[Dictionary], what: String) -> int: return rows.reduce(func(n: int, row: Dictionary) -> int: return n + int(row[what]), 0)
	return {"rows": now, "sec": sum.call(now, "all"), "before_sec": sum.call(before, "all"), "days": now.filter(func(row: Dictionary) -> bool: return int(row["all"]) >= 60).size(), "before_days": before.filter(func(row: Dictionary) -> bool: return int(row["all"]) >= 60).size(),
		"right": sum.call(now, "right"), "all": sum.call(now, "right") + sum.call(now, "wrong"), "before_right": sum.call(before, "right"), "before_all": sum.call(before, "right") + sum.call(before, "wrong"),
		"trend": PlayLog.trend(last), "revised": sum.call(now, "back"), "daily": sum.call(now, "daily"), "family": sum.call(now, "family"), "known": last - PlayLog.since() + 1}


## What went wrong before and was found alone three times running since, in the last seven days.
static func better(many: int) -> Array[String]:
	var out: Array[String] = []
	var all := Mastery.all_records()
	for id: String in all:
		var rec: Variant = all[id]
		if not rec is Dictionary or int(rec.get("last", -99)) < Mastery.today() - 6 or not rec.get("recent") is Array:
			continue
		var recent: Array = rec["recent"]
		if recent.size() >= 4 and recent.slice(0, -3).any(func(n: Variant) -> bool: return int(n) == 0) and recent.slice(-3).all(func(n: Variant) -> bool: return int(n) == 1) and not ListenManager.get_letter(id).is_empty():
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool: return int(all[a]["last"]) > int(all[b]["last"]) or int(all[a]["last"]) == int(all[b]["last"]) and a < b)
	return out.slice(0, many)


# Together -----------------------------------------------------------------------------------------------------------------------

## What a grown-up and the child look at together: what needs care first, then what has its day, then friends that are known. Every stage the child has been in. Never more than `many`.
static func together(many: int = 6) -> Array[String]:
	var out: Array[String] = []
	var take := func(id: String) -> void:
		if out.size() < many and not out.has(id) and not ListenManager.get_letter(id).is_empty() and Mastery.attempts(id) > 0:
			out.append(id)
	for one in attention(4):
		for id: String in (one["items"] as Array).slice(0, 2):
			take.call(id)
	var worlds: Array = Report.worlds()
	for id in Mastery.due_letters(-999999, "*"):
		if worlds.has(Mastery.world_of(id)) and out.size() < many - 1:      # (one place stays for something it can do)
			take.call(id)
	var known: Array = Mastery.all_records().keys().filter(func(id: String) -> bool: return Mastery.standing(id) in ["steady", "recognised", "developing"])
	known.shuffle()
	for id: String in known:
		take.call(id)
	out.reverse()                             # (begin with what goes well)
	return out


const FAMILY_KEY := "family_seen"
const FAMILY_NAMES := {"ok": "ঠিক", "more": "আরও অনুশীলন", "later": "পরে আবার"}


## What a grown-up has seen and heard. It stands by itself: it never changes what the game says the child knows, and no stars come of it.
static func family_mark(id: String, mark: String) -> void:
	if not FAMILY_NAMES.has(mark):
		return
	var kept: Variant = SaveManager.get_setting(FAMILY_KEY, {})
	var all: Dictionary = (kept as Dictionary).duplicate(true) if kept is Dictionary else {}
	var one: Dictionary = all.get(id, {}) if all.get(id, {}) is Dictionary else {}
	one[mark] = int(one.get(mark, 0)) + 1
	one["last"] = mark
	one["day"] = Mastery.today()
	all[id] = one
	SaveManager.set_setting(FAMILY_KEY, all)


## {"ok", "more", "later", "last", "day"} of a thing, {} when no grown-up has looked at it.
static func family_of(id: String) -> Dictionary:
	var kept: Variant = SaveManager.get_setting(FAMILY_KEY, {})
	var one: Variant = (kept as Dictionary).get(id, {}) if kept is Dictionary else {}
	return one if one is Dictionary else {}
