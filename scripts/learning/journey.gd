extends RefCounted
## Journey - the child's way through the Worlds: which missions are done
## (with their stars), which one is next, when a revision mission is due,
## and the rewards a finished mission opens.
##
## Saved in the setting "learning_journey":
##   {"missions": {id: {"stars", "best", "plays", "day"}}, "revisions": n,
##    "place": {"id", "step", "results"}}   (a level of a stage left half-way)
## Older saves are untouched: the letter stages (ListenManager) and their
## stars stay as they were; mission stars are kept here and added to the
## garage's star count.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")

const KEY := "learning_journey"
const REVISION_MIN_LETTERS: int = 3


static func _data() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(KEY, {})
	var data: Dictionary = (saved as Dictionary).duplicate(true) if saved is Dictionary else {}
	if not (data.get("missions", null) is Dictionary):
		data["missions"] = {}
	return data


## Only to look at (the kept one itself, no copy): never change it.
static func _missions() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(KEY, {})
	var all: Variant = (saved as Dictionary).get("missions") if saved is Dictionary else null
	return all if all is Dictionary else {}


static func _save(data: Dictionary) -> void:
	SaveManager.set_setting(KEY, data)


static func is_done(id: String) -> bool:
	return _missions().has(id)


## Stars a mission needs before the next one opens (the check, alone, at
## least 60% right first time). Lucky guessing does not move the child on;
## a low score just brings the same letters back, gently, with no loss.
const PASS_STARS := 2


## The day a mission was last finished (day number, see Mastery.today), -1: never.
static func day_of(id: String) -> int:
	var entry: Variant = _missions().get(id, null)
	return int((entry as Dictionary).get("day", -1)) if entry is Dictionary else -1


## Done well enough to go on. Missions saved before this rule (no "v")
## keep counting as passed, so nobody loses progress.
static func is_passed(id: String) -> bool:
	var entry: Variant = _missions().get(id, null)
	if not (entry is Dictionary):
		return false
	var e := entry as Dictionary
	return int(e.get("v", 1)) < 2 or int(e.get("best", 0)) >= PASS_STARS


static func stars(id: String) -> int:
	var entry: Variant = _missions().get(id, {})
	return int((entry as Dictionary).get("best", 0)) if entry is Dictionary else 0


static func total_stars() -> int:
	var total := 0
	for entry in _missions().values():
		if entry is Dictionary:
			total += int((entry as Dictionary).get("best", 0))
	return total


## Missions passed: in one World ("letters", "joined") or, with "", in all.
static func done_count(world: String = "") -> int:
	var n := 0
	for id in _missions().keys():
		if not is_passed(str(id)):
			continue
		if world == Curriculum.WORLD_LETTERS and Curriculum.mission_index(str(id)) < 0:
			continue   # (World 1 as it was before stage 1: kept, but not a level on the map)
		if world.is_empty() or _world_of_id(str(id)) == world:
			n += 1
	return n


static func _world_of_id(id: String) -> String:
	return Curriculum.world_of_id(id)


## A World opens when the one before it is finished (or the grown-ups open
## all) and it is ready: open for children, or a debug-build preview.
static func world_unlocked(world: String) -> bool:
	if world == Curriculum.WORLD_LETTERS:
		return true
	if Curriculum.stage2_on() or Curriculum.stage3_on():
		return _stage_open(world)
	var index := Curriculum.MISSION_WORLDS.find(world)
	if index <= 0 or not Curriculum.is_world_available(world):
		return false
	if ListenManager.is_all_unlocked():
		return true
	return world_done(Curriculum.MISSION_WORLDS[index - 1])


## The three stages, one after the other. An older World (harakat ...) is there only for a child that has played in it before: it comes after no stage by itself.
static func _stage_open(world: String) -> bool:
	match world:
		Curriculum.WORLD_JOINED:
			return Curriculum.stage2_asked() or Curriculum.stage2_open() or ListenManager.is_all_unlocked() or was_open_before() or world_done(Curriculum.WORLD_LETTERS)
		Curriculum.WORLD_MURAKKAB:
			return Curriculum.stage3_asked() or Curriculum.stage3_open() or Curriculum.stage3_on() and (ListenManager.is_all_unlocked() or _played_in(world) or world_done(Curriculum.WORLD_JOINED))
	if StageBook.has(world):               # (a later stage says itself what comes before it; "open everything" opens it too)
		var one := StageBook.of(world)
		return ListenManager.is_all_unlocked() or _played_in(world) or one.may_open() and (one.after().is_empty() or world_done(one.after()))
	return _played_in(world)


static func _played_in(world: String) -> bool:
	return _missions().keys().any(func(id: Variant) -> bool: return _world_of_id(str(id)) == world)


## The Worlds this child sees, in order: the stages, and after them the older Worlds it has played in.
static func worlds() -> Array[String]:
	if not Curriculum.stage2_on():
		return Curriculum.MISSION_WORLDS.duplicate()
	var out: Array[String] = [Curriculum.WORLD_LETTERS, Curriculum.WORLD_JOINED]
	if Curriculum.stage3_on():
		out.append(Curriculum.WORLD_MURAKKAB)
	for one: RefCounted in StageBook.later():
		out.append(one.world())
	for world in Curriculum.MISSION_WORLDS.slice(2):
		if _played_in(world) and Curriculum.is_world_available(world):
			out.append(world)
	return out


## What to tell the grown-ups about a World that this child cannot play yet ("" when it is open to it). That a World is made
## and its recordings are approved (Curriculum.is_world_open) does not mean that this child has come so far.
static func why_shut(world: String) -> String:
	if world_unlocked(world):
		return ""
	var all := worlds()
	var index := all.find(world)
	if index < 1 or not Curriculum.is_world_available(world):
		return "এই পাঠ এখনো শিশুদের জন্য খোলেনি।"
	return Lang.f("আগে “%s” শেষ হলে খুলবে।", str(Curriculum.world(all[index - 1]).get("name", "")))


## Stage 2 stood open to this child in an older version: it had finished World 1 as it was then, or
## the stage when level 1.21 was its last (its mark "a7" is not there), or has played in a later World. Nobody loses that.
static func was_open_before() -> bool:
	if finished_old_world():
		return true
	var missions := _missions()
	var last: Variant = missions.get("s1_l17", null)
	if last is Dictionary and is_passed("s1_l17") and not bool((last as Dictionary).get("a7", false)):
		return true
	return missions.keys().any(func(id: Variant) -> bool: return _world_of_id(str(id)) != Curriculum.WORLD_LETTERS)


## The World the child is in now: the first open one not finished yet.
static func current_world() -> String:
	var last := Curriculum.WORLD_LETTERS
	for world in worlds():
		if Curriculum.stage2_on() and not Curriculum.is_stage(world):      # (the older Worlds are never the way on)
			break
		if not world_unlocked(world):
			break
		last = world
		if not world_done(world):
			return world
	return last


## A mission opens when the one before it is done (the grown-ups' "open
## everything" switch opens all of them too).
static func is_unlocked(id: String) -> bool:
	var index := Curriculum.mission_index(id)
	var world := _world_of_id(id)
	if index < 0:
		return false
	if not world_unlocked(world):
		return false
	if index == 0 or Curriculum.stage3_open() or id.begins_with("s2_") and Curriculum.stage2_open():      # ("--open" opens every level, those of stage 1 too)
		return true
	if ListenManager.is_all_unlocked() or is_done(id):
		return true
	if world == Curriculum.WORLD_LETTERS and _known_before(index):
		return true
	return is_passed(str(Curriculum.missions_of(world)[index - 1]["id"]))


## The first mission not passed yet ("" when the World is finished).
static func next_mission_id(world: String = "letters") -> String:
	for entry in Curriculum.missions_of(world):
		if not is_passed(str(entry["id"])):
			return str(entry["id"])
	return ""


static func world_done(world: String = "letters") -> bool:
	if world == Curriculum.WORLD_LETTERS and Curriculum.stage1_on() and (was_open_before() or is_passed(str(Curriculum.STAGE1[-1]["id"]))):
		return true   # (levels that came in between later do not shut again what was open)
	if world == Curriculum.WORLD_JOINED and Curriculum.stage2_on() and is_passed(str(Curriculum.W2_MISSIONS[-1]["id"])):
		return true   # (a child from before stage 2 keeps what World 2 had opened)
	if StageBook.has(world):
		return StageBook.of(world).is_done()
	return next_mission_id(world).is_empty()


## A child from before stage 1 who has finished World 1 as it was then: what it had opened stays open.
static func finished_old_world() -> bool:
	return Curriculum.stage1_on() and is_passed(str(Curriculum.MISSIONS[-1]["id"]))


## Level `index` of stage 1 is open to a child from before when the old missions it has passed have
## already brought it all letters of that level: nobody goes back behind a lock.
static func _known_before(index: int) -> bool:
	if not Curriculum.stage1_on():
		return false
	if finished_old_world():
		return true
	var met := {}
	for entry: Dictionary in Curriculum.MISSIONS:
		if is_passed(str(entry["id"])):
			for letter in entry["new"]:
				met[str(letter)] = true
	return Curriculum.mission_letters(Curriculum.STAGE1[index]).all(func(letter: String) -> bool: return met.has(letter))


## A revision mission is offered when at least three letters the child has
## played are due (same day, 1, 3, 7, 14 days) and one mission is done.
static func revision_due(world: String = "letters") -> bool:
	if Curriculum.is_stage(world):
		return false   # (a stage has its own levels of revision, at their place in the story, and beside them the little adventure of the day, see Daily)
	return done_count(world) >= 1 and Mastery.due_letters(-999999, world).size() >= REVISION_MIN_LETTERS


static func revision_count() -> int:
	return int(_data().get("revisions", 0))


## A mission built from due and weak letters (at most 5).
static func build_revision(world: String = "letters") -> Dictionary:
	var entry: Dictionary = Curriculum.revision_template(world).duplicate(true)
	var letters: Array[String] = []
	for id in Mastery.due_letters(-999999, world):
		if letters.size() >= 4:
			break
		letters.append(id)
	for id in Mastery.weak_letters(3, world):
		if letters.size() >= 5:
			break
		if not letters.has(id):
			letters.append(id)
	if letters.size() < 3:
		var met := Curriculum.letters_met_through(maxi(0, done_count(world) - 1), world)
		met.shuffle()
		for id in met:
			if letters.size() >= 3:
				break
			if not letters.has(id):
				letters.append(id)
	entry["review"] = letters
	entry["practice"] = fresh_activity(letters, world)
	return entry


## A game for a revision: one where these letters were not found before.
static func fresh_activity(letters: Array[String], world: String) -> String:
	var seen := {}
	for id in letters:
		for act in Mastery.activities_of(id):
			seen[str(act)] = int(seen.get(str(act), 0)) + 1
	var options: Array[String] = Curriculum.revision_activities(world).duplicate()
	options.shuffle()
	options.sort_custom(func(a: String, b: String) -> bool: return int(seen.get(a, 0)) < int(seen.get(b, 0)))
	return options[0]


## What Doel suggests on the map: a revision when it is due, else the next
## mission.
static func recommended(world: String = "") -> Dictionary:
	if world.is_empty():
		world = current_world()
	if revision_due(world):
		return build_revision(world)
	var id := next_mission_id(world)
	if id.is_empty() and Curriculum.is_stage(world):      # (all is done: its map, where everything can be played again)
		return Curriculum.missions_of(world)[-1]
	return Curriculum.mission(id) if not id.is_empty() else build_revision(world)


## A level of a stage is long for a small child: whoever leaves it (or loses the phone's battery)
## goes on at the step where it was. One place is kept, the last.
static func keep_place(id: String, step: String, results: Dictionary) -> void:
	var data := _data()
	data["place"] = {"id": id, "step": step, "results": results.duplicate(true)}
	_save(data)


## {"step", "results"} of the level `id`, or {}.
static func place(id: String) -> Dictionary:
	var kept: Variant = _data().get("place", {})
	return kept if kept is Dictionary and str((kept as Dictionary).get("id", "")) == id else {}


## The level is over: nothing to go on with.
static func forget_place(id: String) -> void:
	var data := _data()
	if str((data.get("place", {}) as Dictionary).get("id", "")) == id:
		data.erase("place")
		_save(data)


## Only for looking at the game ("--open", the button of JourneyMap): the level is again as if nobody had played it. Its stars, its place, what it gave and what is known of its new things go;
## all other levels stay.
static func start_anew(entry: Dictionary) -> void:
	var id := str(entry.get("id", ""))
	forget_place(id)
	var data := _data()
	(data["missions"] as Dictionary).erase(id)
	_save(data)
	for reward in _mission_rewards(entry):
		Rewards.take_back(reward)
	Mastery.forget_things(entry.get("new", []))
	(load("res://scripts/learning/isles/mk_positions.gd") as GDScript).call("forget_things", entry.get("new", []))
	(load("res://scripts/learning/isles/isle_plan.gd") as GDScript).call("lose_part_of", id)
	var session := load("res://scripts/learning/mission_session.gd") as GDScript
	if str((session.get("active") as Dictionary).get("id", "")) == id:
		session.call("clear")
	SaveManager.save_now()


## The child finished a mission. Saves its stars and returns the rewards
## that are new: [ids].
static func complete(entry: Dictionary, result_stars: int, weak_before: Array[String] = []) -> Array[String]:
	var data := _data()
	var missions: Dictionary = data["missions"]
	var id := str(entry.get("id", ""))
	var new_rewards: Array[String] = []
	if bool(entry.get("revision", false)):
		var n := int(data.get("revisions", 0))
		data["revisions"] = n + 1
		_save(data)
		if n < Rewards.REVISION_REWARDS.size() and Rewards.grant(Rewards.REVISION_REWARDS[n]):
			new_rewards.append(Rewards.REVISION_REWARDS[n])
	else:
		var old: Dictionary = missions.get(id, {}) if missions.get(id, {}) is Dictionary else {}
		var had := is_passed(id)
		missions[id] = {
			"best": maxi(int(old.get("best", 0)), result_stars), "stars": result_stars,
			"plays": int(old.get("plays", 0)) + 1, "day": Mastery.today(),
			"v": 2 if old.is_empty() else int(old.get("v", 1)),
		}
		if id == "s1_l17" and (bool(old.get("a7", false)) or not had):   # (see was_open_before)
			missions[id]["a7"] = true
		data["missions"] = missions
		if str((data.get("place", {}) as Dictionary).get("id", "")) == id:
			data.erase("place")
		_save(data)
		# A mission's prizes come when it is passed (not by lucky taps).
		if is_passed(id):
			for reward in _mission_rewards(entry):
				if Rewards.grant(reward):
					new_rewards.append(reward)
			var own := StageBook.of_level(id)
			if own.grows_village() if own else not id.begins_with("s2_") and not id.begins_with("s3_"):   # (the village grows with the levels of the village)
				new_rewards.append_array(Rewards.grant_milestones())
	# A letter that was weak before and is good now earns its golden star.
	for letter_id in weak_before:
		var st := Mastery.state(letter_id)
		if st == Mastery.STATE_GOOD or st == Mastery.STATE_MASTERED:
			if Rewards.grant(Rewards.STAR_PREFIX + letter_id):
				new_rewards.append(Rewards.STAR_PREFIX + letter_id)
	# Every letter of a chapter known well: the golden paint.
	if not Rewards.has("gold_paint"):
		for chapter in [1, 2, 3, 4]:
			var info := Curriculum.chapter(chapter)
			var good := true
			for letter_id in ListenManager.get_stage_info(int(info["stage"])).get("letters", []):
				var st := Mastery.state(str(letter_id))
				if st != Mastery.STATE_GOOD and st != Mastery.STATE_MASTERED:
					good = false
					break
			if good and Rewards.grant("gold_paint"):
				new_rewards.append("gold_paint")
				break
	SaveManager.save_now()
	return new_rewards


static func _mission_rewards(entry: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var id := str(entry.get("id", ""))
	if Curriculum.mission_index(id) == 0 and Curriculum.world_of(entry) == Curriculum.WORLD_LETTERS:
		out.append("flower_garden")
	if not Rewards.keepsake(id).is_empty():
		out.append(Rewards.keepsake(id))
	if entry.has("gift"):   # (stage 1: at the end of a part of the story)
		out.append(str(entry["gift"]))
	if bool(entry.get("chapter_end", false)):
		var chapter := int(entry.get("chapter", 0))
		if Rewards.CHAPTER_REWARDS.has(chapter):
			out.append(str(Rewards.CHAPTER_REWARDS[chapter]))
	if bool(entry.get("world_end", false)) and Curriculum.world_of(entry) == Curriculum.WORLD_LETTERS:
		out.append("bamboo_bridge")
		out.append("village_house")
	return out
