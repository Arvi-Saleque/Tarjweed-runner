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
			TranslationServer.add_translation(_words)
	TranslationServer.set_locale(_now)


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
	if args is Array:
		return t(template) % (args as Array).map(_arg)
	return t(template) % _arg(args)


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
