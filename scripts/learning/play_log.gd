extends RefCounted
## PlayLog - what a grown-up may want to know of the last days: how long the
## child really played on each day, and how many first tries were right.
## Kept on the phone only, for 60 days, in the setting "play_log":
##   {"since": day, "days": {"20812": {"sec": 540, "all": 700, "right": 12, "wrong": 3, ...}}}   (COUNTED)
## It begins on the day this version is first played; nothing is made up for the
## days before that.

const KEY := "play_log"
const KEEP_DAYS := 60
## sec: seconds of learning; all: seconds of all play; right, wrong: first tries alone; helped: right with help; mend: mistakes looked at again; back: things found again on their day; daily: little adventures;
## family: practices together with a grown-up.
const COUNTED: Array[String] = ["sec", "all", "right", "wrong", "helped", "mend", "back", "daily", "family"]
## A child that has touched nothing for so long is not playing.
const IDLE_AFTER := 45.0
## Seconds are gathered and written every so often, not in every frame.
const WRITE_EVERY := 15.0

static var _seconds: float = 0.0        # play that is not written yet
static var _learned: float = 0.0        # the part of it that was learning
static var _frame: int = -1
static var _frame_learned: int = -1
## Tests move the clock with this (seconds); the clock of the computer is never touched.
static var shift: int = 0


## Seconds since 1970, and the child's own calendar: days since 1970 for the local date.
static func unix() -> float:
	return Time.get_unix_time_from_system() + shift


static func today() -> int:
	return int(floor((float(Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())) + shift) / 86400.0))


## A frame of play. Several screens may lie over each other: it counts once.
static func tick(delta: float, learning: bool = true) -> void:
	var now := Engine.get_process_frames()
	var part := clampf(delta, 0.0, 0.25)
	if now != _frame:
		_frame = now
		_seconds += part
	if learning and now != _frame_learned:
		_frame_learned = now
		_learned += part
	if _seconds >= WRITE_EVERY:
		flush()


static func waiting_seconds() -> float:
	return _seconds


static func flush() -> void:
	if _seconds < 1.0:
		return
	var whole := int(_seconds)
	var learned := mini(whole, int(_learned))
	_seconds -= float(whole)
	_learned = maxf(0.0, _learned - float(learned))
	_add("all", whole, today())
	if learned > 0:
		_add("sec", learned, today())
	(load("res://scripts/story/play_time.gd") as GDScript).call("charge", float(whole))


## A first try, alone (no hint, no lucky tap): the same ones Mastery counts.
static func answer(right: bool, on: int) -> void:
	_add("right" if right else "wrong", 1, on)


## Something else counted by the day ("daily": little adventures finished).
static func add(what: String, count: int, on: int) -> void:
	_add(what, count, on)


static func count(what: String, on: int) -> int:
	return int(((_data()["days"] as Dictionary).get(str(on), {}) as Dictionary).get(what, 0))


static func _add(what: String, count: int, on: int) -> void:
	var data := _data()
	var days: Dictionary = data["days"]
	var one: Dictionary = days.get(str(on), {})
	one[what] = int(one.get(what, 0)) + count
	days[str(on)] = one
	for key: String in days.keys():
		if int(key) <= on - KEEP_DAYS:
			days.erase(key)
	SaveManager.set_setting(KEY, data)


static func _data() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(KEY, {})
	var data: Dictionary = (saved as Dictionary).duplicate(true) if saved is Dictionary else {}
	var days: Variant = data.get("days", null)
	var clean := {}
	if days is Dictionary:
		for key in (days as Dictionary).keys():
			if str(key).is_valid_int() and days[key] is Dictionary:
				clean[str(key)] = days[key]
	data["days"] = clean
	if not (data.get("since", null) is int or data.get("since", null) is float):
		data["since"] = today()
	return data


static func day(number: int) -> Dictionary:
	var one: Dictionary = (_data()["days"] as Dictionary).get(str(number), {})
	var out := {}
	for what in COUNTED:
		out[what] = int(one.get(what, 0))
	out["all"] = maxi(out["all"], out["sec"])      # (before 2026-12-30 only the learning was counted)
	return out


static func is_empty() -> bool:
	return (_data()["days"] as Dictionary).is_empty()


## The first day there is a record of.
static func since() -> int:
	return int(_data()["since"])


## `count` days up to and with `last`, the oldest first.
static func days(count: int, last: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in range(last - count + 1, last + 1):
		out.append(day(n).merged({"day": n}))
	return out


## Days with at least a minute of play.
static func days_played(rows: Array[Dictionary]) -> int:
	return rows.filter(func(row: Dictionary) -> bool: return int(row["sec"]) >= 60).size()


## The last seven days beside the seven before: "" when there are too few answers to
## say anything, else "better", "same" or "harder".
static func trend(last: int) -> String:
	var now := _share(days(7, last))
	var before := _share(days(7, last - 7))
	if now < 0.0 or before < 0.0:
		return ""
	if now >= before + 0.05:
		return "better"
	return "harder" if now <= before - 0.05 else "same"


static func _share(rows: Array[Dictionary]) -> float:
	var right := 0
	var all := 0
	for row in rows:
		right += int(row["right"])
		all += int(row["right"]) + int(row["wrong"])
	return float(right) / float(all) if all >= 15 else -1.0
