extends RefCounted
## Certificates - "হাতেখড়ি সনদ": the day each stage was first finished, for
## the certificate card. Setting "certificate_dates": {"1": "2026-12-13"}.

const KEY := "certificate_dates"
const TEACHER_KEY := "teacher_mode_stats"   # {"sessions": n, "letters": n}
const BN_MONTHS := ["জানুয়ারি", "ফেব্রুয়ারি", "মার্চ", "এপ্রিল", "মে", "জুন",
	"জুলাই", "আগস্ট", "সেপ্টেম্বর", "অক্টোবর", "নভেম্বর", "ডিসেম্বর"]


## Saves today's date for a stage the first time it is finished.
static func remember_stage(stage: int) -> void:
	var raw = SaveManager.get_setting(KEY, {})
	var dates: Dictionary = (raw as Dictionary).duplicate() if raw is Dictionary else {}
	if dates.has(str(stage)):
		return
	dates[str(stage)] = Time.get_date_string_from_system()
	SaveManager.set_setting(KEY, dates)
	SaveManager.save_now()


static func is_remembered(stage: int) -> bool:
	var raw = SaveManager.get_setting(KEY, {})
	return raw is Dictionary and (raw as Dictionary).has(str(stage))


## "১৩ ডিসেম্বর ২০২৬" for the day the stage was finished (today if unknown).
static func get_date_bn(stage: int) -> String:
	var raw = SaveManager.get_setting(KEY, {})
	var text := Time.get_date_string_from_system()
	if raw is Dictionary and (raw as Dictionary).has(str(stage)):
		text = str((raw as Dictionary)[str(stage)])
	var parts := text.split("-")
	if parts.size() != 3:
		return _bn(text)
	var month := clampi(int(parts[1]), 1, 12)
	return "%s %s %s" % [_bn(str(int(parts[2]))), BN_MONTHS[month - 1], _bn(parts[0])]


static func get_finished_stages() -> Array[int]:
	var out: Array[int] = []
	for stage in range(1, ListenManager.get_stage_count() + 1):
		if ListenManager.is_stage_complete(stage):
			out.append(stage)
	return out


static func get_teacher_stats() -> Dictionary:
	var raw = SaveManager.get_setting(TEACHER_KEY, {})
	var stats: Dictionary = (raw as Dictionary).duplicate() if raw is Dictionary else {}
	stats["sessions"] = int(stats.get("sessions", 0))
	stats["letters"] = int(stats.get("letters", 0))
	return stats


static func add_teacher_session(letters_taught: int) -> void:
	var stats := get_teacher_stats()
	stats["sessions"] = int(stats["sessions"]) + 1
	stats["letters"] = int(stats["letters"]) + maxi(letters_taught, 0)
	SaveManager.set_setting(TEACHER_KEY, stats)
	SaveManager.save_now()


static func _bn(text: String) -> String:
	const DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var out := ""
	for ch in text:
		out += DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
