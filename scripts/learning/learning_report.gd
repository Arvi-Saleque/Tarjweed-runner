extends RefCounted
## LearningReport - what the game knows of a child's learning, in the words of a
## grown-up. It only reads the records the games already keep (Mastery, Journey,
## PlayLog) and never judges how a child speaks: nothing is recorded.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const GOOD := "good"
const PRACTICE := "practice"
const NEW := "new"
const STATUS_NAMES := {GOOD: "ভালো শিখেছে", PRACTICE: "আরও অনুশীলন দরকার", NEW: "এখনো শেখেনি"}
## Fewer first tries than this prove nothing, however right they were.
const ENOUGH_TRIES := 3
## A pair is "mixed up" from the second time on: once may be a slip.
const MIXED_FROM := 2
const PRACTICE_MOST := 5
## What each World is about, short, as on the tabs of "সব পাঠ".
const SHORT := {"letters": "একক হরফ", "joined": "জোড়া হরফ", "murakkab": "মুরাক্কাব", "muqattaat": "হুরুফে মুকাত্তাআত", "harakat": "হরকত",
	"tanween": "তানবীন", "mashq_harakat": "শব্দ", "khari": "খাড়া হরকত", "madd_leen": "মাদ্দ"}


# =============================================================================
# One letter, shape or word
# =============================================================================

static func status(id: String) -> String:
	var tries := Mastery.attempts(id)
	if tries == 0:
		return NEW
	var st := Mastery.state(id)
	var sure := st == Mastery.STATE_GOOD or st == Mastery.STATE_MASTERED
	return GOOD if sure and tries >= ENOUGH_TRIES else PRACTICE


static func text_of(id: String) -> String:
	return str(ListenManager.get_letter(id).get("letter", ""))


static func name_of(id: String) -> String:
	var entry: Dictionary = ListenManager.get_letter(id)
	var form := str(entry.get("form_bn", ""))
	return Lang.t(str(entry.get("bangla", ""))) + (" (%s)" % Lang.t(form) if id.contains("@") and not form.is_empty() else "")


static func right_wrong(id: String) -> Vector2i:
	var rec := Mastery.get_record(id)
	return Vector2i(int(rec.get("ar", 0)) + int(rec.get("vr", 0)), int(rec.get("aw", 0)) + int(rec.get("vw", 0)))


# =============================================================================
# The Worlds
# =============================================================================

## Every World with missions, and the first one that is still being made.
static func worlds() -> Array[String]:
	var out: Array[String] = Journey.worlds().duplicate()
	if not Curriculum.stage2_on():
		out.append("madd_leen")
	return out


static func items_of(world: String) -> Array[String]:
	var out: Array[String] = []
	if not Curriculum.is_world_available(world):
		return out
	if world == Curriculum.WORLD_MURAKKAB:
		return Murakkab.all()
	if StageBook.has(world):
		return StageBook.of(world).items()
	if world in [Curriculum.WORLD_JOINED, Curriculum.WORLD_LETTERS] and Curriculum.is_stage(world):      # (what its levels teach, each once: 29 letters, the hamza too)
		for entry: Dictionary in Curriculum.missions_of(world):
			for id: String in entry["new"]:
				if not out.has(id):
					out.append(id)
		return out
	for item in Curriculum.world_items(world):
		out.append(str(item["id"]))
	return out


## {"good": n, "practice": n, "new": n}
static func counts(items: Array[String]) -> Dictionary:
	var out := {GOOD: 0, PRACTICE: 0, NEW: 0}
	for id in items:
		out[status(id)] += 1
	return out


## The first page: where the child is and what it has done in all.
static func overview() -> Dictionary:
	var world := Journey.current_world()
	var next := Journey.next_mission_id(world)
	var done := 0
	var all := 0
	for w in Journey.worlds():
		if Journey.world_unlocked(w):   # (what this child can play, not all that is made)
			done += Journey.done_count(w)
			all += Curriculum.missions_of(w).size()
	return {"world": world, "world_name": str(Curriculum.world(world).get("name", "")),
		"mission": str(Curriculum.mission(next).get("title", "")), "last": last_lesson(),
		"done": Journey.done_count(world), "of": Curriculum.missions_of(world).size(),
		"all_done": done, "all_of": all,
		"letters": int(counts(items_of("letters"))[GOOD]), "words": int(counts(items_of("mashq_harakat"))[GOOD])}


## The mission played last (the later one of a day), "" when there is none.
static func last_lesson() -> String:
	var best := ""
	var best_day := -1
	for world in Journey.worlds():
		for entry in Curriculum.missions_of(world):
			var on := Journey.day_of(str(entry["id"]))
			if on >= 0 and on >= best_day:
				best_day = on
				best = str(entry["title"])
	return best


# =============================================================================
# Where it goes wrong
# =============================================================================

## The items missed most often: [{"id", "right", "wrong"}]. words: only words, or
## everything but words.
static func most_missed(count: int, words: bool = false) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for id: String in Mastery.all_records().keys():
		if id.begins_with("wd_") != words or ListenManager.get_letter(id).is_empty():
			continue
		var n := right_wrong(id)
		if n.y > 0:
			rows.append({"id": id, "right": n.x, "wrong": n.y})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a["wrong"] > b["wrong"] or (a["wrong"] == b["wrong"] and (a["right"] < b["right"] or (a["right"] == b["right"] and a["id"] < b["id"]))))
	return rows.slice(0, count)


## Pairs taken for each other, either way round: [{"a", "b", "times"}].
static func mixed_pairs(count: int) -> Array[Dictionary]:
	var sums := {}
	var records := Mastery.all_records()
	for id: String in records.keys():
		var conf: Variant = (records[id] as Dictionary).get("conf", {})
		if not (conf is Dictionary):
			continue
		for other: String in (conf as Dictionary).keys():
			if ListenManager.get_letter(id).is_empty() or ListenManager.get_letter(other).is_empty():
				continue
			var pair := [id, other]
			pair.sort()
			sums[pair] = int(sums.get(pair, 0)) + int(conf[other])
	var rows: Array[Dictionary] = []
	for pair: Array in sums:
		# (What is told apart well by now is no trouble any more.)
		if int(sums[pair]) >= MIXED_FROM and not (status(pair[0]) == GOOD and status(pair[1]) == GOOD):
			rows.append({"a": pair[0], "b": pair[1], "times": int(sums[pair])})
	rows.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		return x["times"] > y["times"] or (x["times"] == y["times"] and str(x["a"]) + str(x["b"]) < str(y["a"]) + str(y["b"])))
	return rows.slice(0, count)


## Heard-and-found and seen-and-matched, over everything:
## {"ear": Vector2i(right, wrong), "eye": Vector2i(right, wrong)}.
static func ear_and_eye() -> Dictionary:
	var ear := Vector2i.ZERO
	var eye := Vector2i.ZERO
	for rec: Dictionary in Mastery.all_records().values():
		ear += Vector2i(int(rec.get("ar", 0)), int(rec.get("aw", 0)))
		eye += Vector2i(int(rec.get("vr", 0)), int(rec.get("vw", 0)))
	return {"ear": ear, "eye": eye}


## "ear", "eye" or "" (no clear difference, or too few tries to say).
static func harder_sense() -> String:
	var both := ear_and_eye()
	var ear: Vector2i = both["ear"]
	var eye: Vector2i = both["eye"]
	if ear.x + ear.y < 10 or eye.x + eye.y < 10:
		return ""
	var gap := float(ear.x) / float(ear.x + ear.y) - float(eye.x) / float(eye.x + eye.y)
	return "eye" if gap >= 0.12 else ("ear" if gap <= -0.12 else "")


# =============================================================================
# Today's practice
# =============================================================================

## Three to five items of one World for a short practice: the pair mixed up most, the
## weak ones, those whose day has come (Mastery's own order), then others met before.
## Empty while the child has not met three yet.
static func practice_items(world: String = "") -> Array[String]:
	if world.is_empty():
		world = practice_world()
	var out: Array[String] = []
	var met := {}
	for id in items_of(world):
		if Mastery.attempts(id) > 0:
			met[id] = true
	var wanted: Array[String] = []
	for pair in mixed_pairs(20):
		if Mastery.world_of(str(pair["a"])) == world and Mastery.world_of(str(pair["b"])) == world:
			wanted.append_array([str(pair["a"]), str(pair["b"])] as Array[String])
			met[str(pair["a"])] = true
			met[str(pair["b"])] = true
			break
	wanted.append_array(Mastery.weak_letters(PRACTICE_MOST, world))
	wanted.append_array(Mastery.due_letters(-999999, world))
	var needed := wanted.size()
	for id: String in met:
		if status(id) == PRACTICE:
			wanted.append(id)
	wanted.append_array(met.keys())
	for i in wanted.size():
		# (Three are enough, more only when they are weak or due.)
		if out.size() >= (PRACTICE_MOST if i < needed else 3):
			break
		if met.has(wanted[i]) and not out.has(wanted[i]):
			out.append(wanted[i])
	if out.size() < 3:
		out.clear()
	return out


## The World that needs it most: the one with the most weak items, else where the child is
## now, else the last one it has played in.
static func practice_world() -> String:
	var best := ""
	var most := 0
	for world in Journey.worlds():
		var weak := Mastery.weak_letters(PRACTICE_MOST, world).size()
		if weak >= maxi(most, 1) and Curriculum.is_world_available(world) and items_met(world) >= 3:
			most = weak
			best = world
	if not best.is_empty():
		return best
	var here := Journey.current_world()
	for i in range(Journey.worlds().find(here), -1, -1):
		if items_met(Journey.worlds()[i]) >= 3:
			return Journey.worlds()[i]
	return here


static func items_met(world: String) -> int:
	return items_of(world).filter(func(id: String) -> bool: return Mastery.attempts(id) > 0).size()


## The practice as a mission: the letters side by side, one game, a few questions. It is
## `home_practice`: no stars, no prize, no step on the map.
static func practice_entry() -> Dictionary:
	var world := practice_world()
	var items := practice_items(world)
	if items.is_empty():
		return {}
	var entry: Dictionary = Curriculum.revision_template(world).duplicate(true)
	entry["id"] = "home_practice"
	entry["world"] = world
	entry["title"] = "আজকের অনুশীলন"
	entry["home_practice"] = true
	entry["review"] = items
	entry["check"] = 4
	for pair in mixed_pairs(20):
		if items.has(pair["a"]) and items.has(pair["b"]):
			entry["pair"] = [pair["a"], pair["b"]]
			break
	entry["practice"] = Journey.fresh_activity(items, world)
	return entry


# =============================================================================
# What a parent can do
# =============================================================================

## Simple rules, no guesses: at most `count` of [{"icon", "text", "items"}], the most
## useful first. Every one follows from a number above.
static func advice(count: int = 4) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var tried := Mastery.all_records().keys().any(func(id: String) -> bool: return Mastery.attempts(id) > 0)
	if not tried:
		return [{"icon": "i_book", "text": "প্রথম মিশনটা শিশুর পাশে বসে একসাথে খেলুন। কয়েকটা হরফ শেখা হলে এখানে তার জন্য পরামর্শ আসবে।", "items": []}]
	for pair in mixed_pairs(1):
		out.append({"icon": "i_family", "items": [pair["a"], pair["b"]],
			"text": Lang.f("আপনার শিশু %s আর %s মাঝে মাঝে গুলিয়ে ফেলছে। আজ এই দুটি একসাথে পাশাপাশি অনুশীলন করাতে পারেন।", [name_of(pair["a"]), name_of(pair["b"])])})
	var weak: Array = Mastery.weak_letters(PRACTICE_MOST, practice_world()).filter(func(id: String) -> bool: return right_wrong(id).y > 0).slice(0, 3)
	if not weak.is_empty():
		out.append({"icon": "i_pencil", "items": weak, "text": Lang.f("%s এখনো পাকা হয়নি। \"আজকের অনুশীলন\"-এ এগুলো আছে, ৩ থেকে ৫ মিনিট লাগবে।", _and(weak.map(func(id: String) -> String: return name_of(id))))})
	match harder_sense():
		"ear":
			out.append({"icon": "i_sound", "items": [], "text": "দেখে চিনতে পারে, কিন্তু শুনে চিনতে একটু কষ্ট হয়। হরফ শুনিয়ে জিজ্ঞেস করুন, কোনটা বলা হলো?"})
		"eye":
			out.append({"icon": "i_photo", "items": [], "text": "শুনে চিনতে পারে, কিন্তু দেখে মেলাতে একটু কষ্ট হয়। বইয়ের পাতায় একই হরফ আঙুল দিয়ে খুঁজতে বলুন।"})
	var today := Mastery.today()
	var played := PlayLog.days_played(PlayLog.days(7, today))
	if today - PlayLog.since() >= 6 and played <= 2:
		out.append({"icon": "i_clock", "items": [], "text": Lang.f("গত ৭ দিনে %s দিন খেলা হয়েছে। রোজ অল্প করে, ১০ মিনিট হলেও, বেশি মনে থাকে।", KidUI.bn(played))})
	if PlayLog.trend(today) == "better":
		out.append({"icon": "star", "items": [], "text": "এই সপ্তাহে আগের সপ্তাহের চেয়ে বেশি উত্তর ঠিক হয়েছে। শিশুকে বলুন, খুব ভালো হচ্ছে!"})
	if out.is_empty():
		var next := Journey.next_mission_id(Journey.current_world())
		out.append({"icon": "star", "items": [], "text": Lang.t("এখন কোনো হরফে বাড়তি অনুশীলন লাগছে না।") + (Lang.f(" পরের মিশন: %s।", str(Curriculum.mission(next).get("title", ""))) if not next.is_empty() else Lang.t(" শেখা হরফগুলো মাঝে মাঝে ঝালাই করান।"))})
	return out.slice(0, count)


static func _and(names: Array) -> String:
	names = names.map(func(one: Variant) -> String: return Lang.t(str(one)))
	if names.size() < 2:
		return "".join(names)
	return Lang.f("%s আর %s", [", ".join(names.slice(0, -1)), names[-1]])
