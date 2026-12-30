class_name Lang
extends RefCounted
## Lang - in which language the game speaks: Bangla ("bn") or English ("en"). Arabic is what is learned and is never translated.
##
## The Bangla text in the scripts is the source (as in gettext): assets/lang/en.po holds the English of every one of them, each with a lasting key (docs/localization/catalog.csv). Whatever stands on a label as a
## whole is translated by the engine itself, also when the language changes while it is shown. A text that is put together, measured or drawn goes through here:
##   Lang.t("পাতা")            one text
##   Lang.f("লেভেল %s", x)     a text with places in it (what is put in is translated too, never the child's name)
##   Lang.num(12)              a number in the digits of the language
## Another language: a file <code>.po beside en.po, its code in CODES and its name in NAMES.

const KEY := "language"
const CODES: Array[String] = ["bn", "en"]
const NAMES := {"bn": "বাংলা", "en": "English"}
const FILE := "res://assets/lang/%s.po"
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]

static var _now := "bn"
static var _words: Translation = null
## Texts that were asked for and have no English (only counted in debug builds: tests and the audit read it).
static var missing := {}


## Called once by SaveManager, when the save has been read.
static func start() -> void:
	var kept := str(SaveManager.get_setting(KEY, ""))
	if OS.is_debug_build() and CODES.has(OS.get_environment("TAJWEED_LANG")):      # (films and tests)
		kept = OS.get_environment("TAJWEED_LANG")
	use(kept if CODES.has(kept) else "bn")


## Has somebody chosen already?
static func is_chosen() -> bool:
	return CODES.has(str(SaveManager.get_setting(KEY, "")))


## What a new player begins with: Bangla on a phone that speaks Bangla, English everywhere else.
static func of_device() -> String:
	return "bn" if OS.get_locale_language() == "bn" else "en"


static func code() -> String:
	return _now


static func is_en() -> bool:
	return _now == "en"


## Chosen by somebody: kept, and shown at once wherever the engine can.
static func choose(code_: String) -> void:
	if not CODES.has(code_):
		return
	SaveManager.set_setting(KEY, code_)
	SaveManager.save_now()
	use(code_)


static func use(code_: String) -> void:
	if _words:
		TranslationServer.remove_translation(_words)
		_words = null
	_now = code_
	if code_ != "bn":
		_words = load(FILE % code_) as Translation
		if _words == null:
			push_error("Lang: no words for %s" % code_)
			_now = "bn"
		else:
			_more_words(code_)
			TranslationServer.add_translation(_words)
	TranslationServer.set_locale(_now)


## A later stage may bring its words in a file of its own (StageDef.words_file): they are put beside the others when the language is chosen. In the end this is how a language, or a stage, could come as a pack.
static func _more_words(code_: String) -> void:
	for one: RefCounted in (load("res://scripts/learning/stage_book.gd") as GDScript).call("later"):
		if one.words_file().is_empty():
			continue
		var more := load(one.words_file() % code_) as Translation
		if more == null:
			push_error("Lang: %s has no words for %s" % [one.world(), code_])
			continue
		if _words.resource_path == FILE % code_:       # (the file's own copy stays as it is)
			_words = _words.duplicate()
		for text in more.get_message_list():
			_words.add_message(text, more.get_message(text))


static func t(text: String) -> String:
	if _words == null or text.is_empty():
		return text
	var out := str(_words.get_message(text))
	if out.is_empty():
		if text.contains(", "):            # (names one after the other: "সিন, কাফ, নুন")
			var parts := Array(text.split(", ")).map(func(one: String) -> String: return str(_words.get_message(one)))
			if not parts.has(""):
				return ", ".join(parts)
		if OS.is_debug_build() and _is_bangla(text):
			missing[text] = int(missing.get(text, 0)) + 1
		return text
	return out


static func f(template: String, args: Variant) -> String:
	if _words == null:
		return template % args
	var out := t(template)
	var parts: Array = (args as Array if args is Array else [args]).map(_arg)
	if out.contains("%1$s") or out.contains("%2$s"):       # (another language, another order: "%2$s of %1$s")
		for i in parts.size():
			out = out.replace("%%%d$s" % (i + 1), str(parts[i]))
	else:
		out = out % parts
	return out[0].to_upper() + out.substr(1) if template.begins_with("%") and not out.is_empty() and str(parts[0]) != _child() else out      # ("five letters" -> "Five letters")


static func _arg(value: Variant) -> Variant:
	if value is String and not (value as String).is_empty() and value != _child():
		return t(value)
	return value


## The child's name is never a word to translate.
static func _child() -> String:
	var hero: Variant = SaveManager.get_setting("hero_profile", {})
	return str((hero as Dictionary).get("name", "")) if hero is Dictionary else ""


static func num(value: int) -> String:
	var text := str(value)
	if _now != "bn":
		return text
	var out := ""
	for ch in text:
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


static func _is_bangla(text: String) -> bool:
	for i in text.length():
		var c := text.unicode_at(i)
		if c >= 0x980 and c <= 0x9FF:
			return true
	return false


## So long one needs to read this, in seconds (a small child reads slowly; there is no English voice yet).
static func reading_time(text: String) -> float:
	return clampf(1.0 + text.length() / 14.0, 1.6, 9.0)


## The places were measured for the Bangla words. In another language a label keeps the place it was given and its letters become smaller till the words fit (Bangla is not touched at all).
static func fit(label: Label) -> Label:
	if _now != "bn":
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR      # (so that the label does not grow with its text)
		label.draw.connect(_fit.bind(label))
	return label


## How large a thing is that is as large as its words (a note, a bubble, a small tag): asked before it was drawn for the first time.
static func room_of(thing: Control) -> Vector2:
	if _now != "bn":
		for label: Label in thing.find_children("*", "Label", true, false) + ([thing] if thing is Label else []):
			label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
			label.update_minimum_size()
	return thing.get_combined_minimum_size()


static func _fit(label: Label) -> void:
	if label.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING or label.text.is_empty():
		return
	var wraps := label.autowrap_mode != TextServer.AUTOWRAP_OFF
	if label.size.x <= 2.0 or wraps and label.size.y <= 2.0:             # (nobody gave it a place: it is as large as its text)
		label.set_deferred("text_overrun_behavior", TextServer.OVERRUN_NO_TRIMMING)
		return
	var now := label.get_theme_font_size("font_size")
	var kept: Array = label.get_meta("fit", [0, 0, "", Vector2.ZERO])       # (as it was meant, as it is, for which text and place)
	if now == kept[1] and label.text == kept[2] and label.size == kept[3]:
		if label.get_visible_line_count() < label.get_line_count():       # (still too much: better a line below its place than words cut off)
			label.set_deferred("text_overrun_behavior", TextServer.OVERRUN_NO_TRIMMING)
		return
	var meant: int = kept[0] if now == kept[1] else now
	var words := str(label.tr(label.text)) if label.can_auto_translate() else label.text
	var font := label.get_theme_font("font")
	var small := meant
	if wraps:
		var between := label.get_theme_constant("line_spacing")
		while small > meant * 0.65:
			var tall := font.get_multiline_string_size(words, label.horizontal_alignment, label.size.x, small)
			if tall.y + between * (tall.y / maxf(1.0, font.get_height(small)) - 1.0) <= label.size.y and _longest_word(font, words, small) <= label.size.x:
				break
			small -= 1
	else:
		var wide := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, meant).x
		if wide > label.size.x - 1.0:
			small = maxi(int(meant * 0.5), int(floorf(meant * 0.985 * label.size.x / wide)))
	label.set_meta("fit", [meant, small, label.text, label.size])
	if small != now:
		label.add_theme_font_size_override.call_deferred("font_size", small)
	else:
		label.queue_redraw.call_deferred()          # (looked at once more: do all lines show?)


static func _longest_word(font: Font, words: String, size: int) -> float:
	var out := 0.0
	for word in words.split(" "):
		out = maxf(out, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	return out
