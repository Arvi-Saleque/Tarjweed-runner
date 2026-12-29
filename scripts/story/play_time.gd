extends RefCounted
## PlayTime - how long a child may play on one day, for the calm goodbye. The seconds come from one place only, PlayLog.tick (every screen of play has a PlayClock), so that the limit, the page for the
## grown-ups and the goodbye always speak of the same time.
##
## Grown-ups choose 10, 15, 20 or 30 minutes a day, or no limit ("play_limit_minutes", 0: none). What is used up is kept ("play_today"), so it stays when the game is closed, when the phone sleeps and in
## every stage. About two minutes before the end Doel says so once. When it is over the small thing one is doing is finished (GRACE at most), then the goodbye comes; nothing is lost, nothing counted as wrong.
##
## A new day begins with a new date AND after a rest of three hours: whoever plays at midnight does not get a second day at once, and a journey through a time zone or a clock set right gives none and takes
## none. (Somebody who sets the phone's date a day forward does get a new day: a game without the internet cannot tell.)

const LIMIT_KEY := "play_limit_minutes"
const KEY := "play_today"
const DEFAULT_MINUTES := 15
const OPTIONS: Array[int] = [10, 15, 20, 30, 0]
const MORE: Array[int] = [5, 10, 15]
const NIGHT_FROM_HOUR := 20
const NIGHT_UNTIL_HOUR := 6
## Seconds before the end when Doel says so.
const WARN := 120.0
## So long at most a game goes on after the time is over; then it stops between two questions.
const GRACE := 180.0
const REST := 3 * 3600


static func _log() -> GDScript:
	return load("res://scripts/learning/play_log.gd")


## {"day", "sec", "last" (when it was last counted, unix), "extra" (seconds a grown-up has added), "told"} of the day of play it is now.
static func _today() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(KEY, {})
	var out := {"day": int(_log().call("today")), "sec": 0.0, "last": float(_log().call("unix")), "extra": 0.0, "told": false}
	if not kept is Dictionary or not (kept as Dictionary).get("sec") is float and not (kept as Dictionary).get("sec") is int:
		return out
	var was := kept as Dictionary
	var day := int(was.get("day", out["day"]))
	var rest := float(out["last"]) - float(was.get("last", 0.0))
	if day != int(out["day"]) and (rest >= REST or day > int(out["day"]) + 1):      # (the second: the clock had run far ahead and was set right)
		return out
	return {"day": day, "sec": maxf(0.0, float(was["sec"])), "last": float(was.get("last", out["last"])), "extra": maxf(0.0, float(was.get("extra", 0.0))), "told": bool(was.get("told", false))}


## Seconds of play that have been gathered (PlayLog.flush: every fifteen seconds and whenever a screen closes).
static func charge(seconds: float) -> void:
	var now := _today()
	now["sec"] = float(now["sec"]) + maxf(0.0, seconds)
	now["last"] = float(_log().call("unix"))
	SaveManager.set_setting(KEY, now)


static func used_seconds() -> float:
	return float(_today()["sec"]) + float(_log().call("waiting_seconds"))


static func get_limit_minutes() -> int:
	var value: Variant = SaveManager.get_setting(LIMIT_KEY, DEFAULT_MINUTES)
	var minutes := int(value) if (value is int or value is float) else DEFAULT_MINUTES
	return minutes if OPTIONS.has(minutes) else DEFAULT_MINUTES


static func set_limit_minutes(minutes: int) -> void:
	SaveManager.set_setting(LIMIT_KEY, minutes if OPTIONS.has(minutes) else DEFAULT_MINUTES)
	_say_again()
	SaveManager.save_now()


static func is_night() -> bool:
	var hour := int(Time.get_datetime_dict_from_system().get("hour", 12))
	return hour >= NIGHT_FROM_HOUR or hour < NIGHT_UNTIL_HOUR


## Seconds of play there are today, with what a grown-up has added; -1: no limit.
static func get_limit_seconds() -> float:
	var minutes := get_limit_minutes()
	return -1.0 if minutes <= 0 else float(minutes) * 60.0 + float(_today()["extra"])


## Seconds that are left (0: over); -1: no limit.
static func left_seconds() -> float:
	var limit := get_limit_seconds()
	return -1.0 if limit < 0.0 else maxf(0.0, limit - used_seconds())


static func is_time_up() -> bool:
	return left_seconds() == 0.0


## The small thing has been finished long since.
static func is_long_over() -> bool:
	var limit := get_limit_seconds()
	return limit >= 0.0 and used_seconds() >= limit + GRACE


## Is it time for Doel's word? (Once; again after a grown-up has given more.)
static func wants_word() -> bool:
	var left := left_seconds()
	return left > 0.0 and left <= WARN and not bool(_today()["told"])


static func word_was_said() -> void:
	var now := _today()
	now["told"] = true
	SaveManager.set_setting(KEY, now)


static func _say_again() -> void:
	var now := _today()
	now["told"] = false
	SaveManager.set_setting(KEY, now)


## A grown-up gives more time: from now on, for today only.
static func give_more(minutes: int = 5) -> void:
	if get_limit_minutes() <= 0:
		return
	var now := _today()
	var base := float(get_limit_minutes()) * 60.0
	now["extra"] = maxf(float(now["extra"]), used_seconds() - base) + float(maxi(0, minutes)) * 60.0
	now["told"] = false
	SaveManager.set_setting(KEY, now)
	SaveManager.save_now()


static func get_option_label(minutes: int) -> String:
	if minutes <= 0:
		return "সীমা নেই"
	const DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var out := ""
	for ch in str(minutes):
		out += DIGITS[int(ch)]
	return "%s মিনিট" % out
