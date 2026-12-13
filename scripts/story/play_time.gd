extends RefCounted
## PlayTime - counts how long the child has been running today (this
## session, since the app opened) for the calm goodbye.
##
## After the limit (15 minutes by default) the doel yawns at the next level
## end and says goodbye; it never stops a level in the middle. At night
## (8 pm to 6 am, phone clock) the goodbye comes about a third earlier.
## Grown-ups change the limit on the "বড়দের জন্য" page (10 / 15 / 20
## minutes or off); the setting is "play_limit_minutes" (0 = off).

const LIMIT_KEY := "play_limit_minutes"
const DEFAULT_MINUTES := 15
const OPTIONS: Array[int] = [10, 15, 20, 0]
const NIGHT_FROM_HOUR := 20
const NIGHT_UNTIL_HOUR := 6

static var played_seconds: float = 0.0
static var extra_seconds: float = 0.0


## Called every frame while a run is going (not while paused).
static func add(delta: float) -> void:
	played_seconds += maxf(delta, 0.0)


static func get_limit_minutes() -> int:
	var value = SaveManager.get_setting(LIMIT_KEY, DEFAULT_MINUTES)
	var minutes := int(value) if (value is int or value is float) else DEFAULT_MINUTES
	return minutes if OPTIONS.has(minutes) else DEFAULT_MINUTES


static func set_limit_minutes(minutes: int) -> void:
	SaveManager.set_setting(LIMIT_KEY, minutes if OPTIONS.has(minutes) else DEFAULT_MINUTES)
	SaveManager.save_now()


## Next option in the list (10 -> 15 -> 20 -> off -> 10).
static func cycle_limit() -> int:
	var index := OPTIONS.find(get_limit_minutes())
	var next_value: int = OPTIONS[(index + 1) % OPTIONS.size()]
	set_limit_minutes(next_value)
	return next_value


static func is_night() -> bool:
	var hour := int(Time.get_datetime_dict_from_system().get("hour", 12))
	return hour >= NIGHT_FROM_HOUR or hour < NIGHT_UNTIL_HOUR


## Seconds of play before the goodbye; -1 when the goodbye is off.
static func get_limit_seconds() -> float:
	var minutes := get_limit_minutes()
	if minutes <= 0:
		return -1.0
	var seconds := float(minutes) * 60.0
	if is_night():
		seconds = maxf(300.0, seconds * 0.67)
	return seconds + extra_seconds


static func is_time_up() -> bool:
	var limit := get_limit_seconds()
	return limit > 0.0 and played_seconds >= limit


## Grown-ups' "আরও ৫ মিনিট".
static func give_more(minutes: int = 5) -> void:
	extra_seconds = maxf(extra_seconds, played_seconds - maxf(get_limit_seconds() - extra_seconds, 0.0))
	extra_seconds += float(minutes) * 60.0


static func get_option_label(minutes: int) -> String:
	if minutes <= 0:
		return "বন্ধ"
	const DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var out := ""
	for ch in str(minutes):
		out += DIGITS[int(ch)]
	return "%s মিনিট" % out
