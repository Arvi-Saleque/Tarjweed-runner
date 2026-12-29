extends RefCounted
## Certificates - "হাতেখড়ি সনদ": the day each stage was first finished, for
## the certificate card. Setting "certificate_dates": {"1": "2026-12-13"}.

const KEY := "certificate_dates"
## "হরফের অভিযাত্রী", the certificate of the whole first stage (level 1.22), beside those of the older letter stages 1 to 8.
const STAGE1 := 101
## "রূপের অভিযাত্রী", of the whole second stage (level 2.24).
const STAGE2 := 102
const TEACHER_KEY := "teacher_mode_stats"   # {"sessions": n, "letters": n}
## The certificates the child has seen already (the first time they are given with a little feast).
const SHOWN_KEY := "certificates_shown"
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


static func was_shown(stage: int) -> bool:
	var raw = SaveManager.get_setting(SHOWN_KEY, [])
	return raw is Array and ((raw as Array).has(stage) or (raw as Array).has(float(stage)))


static func mark_shown(stage: int) -> void:
	var raw = SaveManager.get_setting(SHOWN_KEY, [])
	var out: Array = (raw as Array).duplicate() if raw is Array else []
	if not was_shown(stage):
		out.append(stage)
		SaveManager.set_setting(SHOWN_KEY, out)
		SaveManager.save_now()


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
	return "%s %s %s" % [_bn(str(int(parts[2]))), Lang.t(BN_MONTHS[month - 1]), _bn(parts[0])]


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
	if Lang.is_en():
		return text
	const DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var out := ""
	for ch in text:
		out += DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
