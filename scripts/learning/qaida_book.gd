extends RefCounted
## QaidaBook - the Noorani Qaida the game follows (the family's own copy:
## 32 pages, 17 lessons), as data. The Worlds and "আমার কায়দা" (My Qaida)
## both read it, so a lesson is written once.
##
## Every Arabic line here was checked by eye against the printed page
## (never taken from OCR). Lessons 1-7 are filled in; 8-17 carry their name
## and pages so later Worlds only add rows. docs/qaida/curriculum-map.md has
## the full map with each lesson's exercises and rules.
##
## Sound: a cell names the recordings it plays, in order. A plain letter
## plays the game's approved letter recording. Everything new (muqatta'at,
## harakat, hamza and the other book signs) needs a teacher's recording:
## its file is res://assets/Audio/qaida/<key>.ogg and it counts only once
## its key is also listed in scripts/learning/qaida_approved.gd (the
## teacher's sign-off). docs/qaida/recording-manifest.tsv lists them all.
##
## Content that is not signed off yet is only for development previews
## (debug builds): a release build keeps those Worlds and lessons shut.

const AUDIO_DIR := "res://assets/Audio/qaida/"
const Approved = preload("res://scripts/learning/qaida_approved.gd")

## The 17 lessons (তখতি). world: the game World built on the lesson.
const LESSONS: Array[Dictionary] = [
	{"num": 1, "book": "মুফরাদাত", "bn": "একা হরফ", "pages": "2", "world": "letters"},
	{"num": 2, "book": "মুরাক্কাবাত", "bn": "জোড়া হরফ", "pages": "3-5", "world": "joined"},
	{"num": 3, "book": "হুরূফে মুকাত্তাআত", "bn": "মুকাত্তাআত", "pages": "6", "world": "muqattaat"},
	{"num": 4, "book": "হারাকাত", "bn": "যবর যের পেশ", "pages": "6-8", "world": "harakat"},
	{"num": 5, "book": "তানবীন", "bn": "তানবীন", "pages": "8-9", "world": "tanween"},
	{"num": 6, "book": "মশক হারাকাত ও তানবীন", "bn": "হরকতের শব্দ", "pages": "10-11", "world": "mashq_harakat"},
	{"num": 7, "book": "খাড়া যবর, খাড়া যের, উল্টা পেশ", "bn": "খাড়া হরকত", "pages": "11-12", "world": "khari"},
	{"num": 8, "book": "মাদ্দা ও লীন", "bn": "মাদ্দ ও লীন", "pages": "12-15", "world": "madd_leen"},
	{"num": 9, "book": "মশক হারাকাত", "bn": "মাদ্দের শব্দ", "pages": "15-18", "world": "mashq_madd"},
	{"num": 10, "book": "সুকূন (জযম)", "bn": "সুকূন", "pages": "18-19", "world": "sukoon"},
	{"num": 11, "book": "মশক সুকূন", "bn": "সুকূনের শব্দ", "pages": "19-23", "world": "mashq_sukoon"},
	{"num": 12, "book": "তাশদীদ", "bn": "তাশদীদ", "pages": "24-25", "world": "shaddah"},
	{"num": 13, "book": "মশক তাশদীদ", "bn": "তাশদীদের শব্দ", "pages": "25-27", "world": "mashq_shaddah"},
	{"num": 14, "book": "মশক তাশদীদ মা'আ সুকূন", "bn": "তাশদীদ ও সুকূন", "pages": "27-28", "world": "shaddah_sukoon"},
	{"num": 15, "book": "তাশদীদ মা'আ তাশদীদ", "bn": "দুই তাশদীদ", "pages": "28", "world": "shaddah_double"},
	{"num": 16, "book": "তাশদীদ বা'দ হুরূফে মাদ্দা", "bn": "মাদ্দের পর তাশদীদ", "pages": "29", "world": "shaddah_madd"},
	{"num": 17, "book": "খাতিমা: ইজরায়ে কাওয়ায়েদ", "bn": "নিয়মের প্রয়োগ", "pages": "29-31", "world": "final"},
]

const FATHA := "\u064E"
const KASRA := "\u0650"
const DAMMA := "\u064F"
const FATHATAN := "\u064B"
const KASRATAN := "\u064D"
const DAMMATAN := "\u064C"
const KHARI_FATHA := "\u0670"   # standing zabar (superscript alef)
const KHARI_KASRA := "\u0656"   # standing zer (subscript alef)
const ULTA_PESH := "\u0657"     # upside-down pesh (inverted damma)
const MARKS := {"fatha": FATHA, "kasra": KASRA, "damma": DAMMA,
	"fathatan": FATHATAN, "kasratan": KASRATAN, "dammatan": DAMMATAN,
	"khari_fatha": KHARI_FATHA, "khari_kasra": KHARI_KASRA, "ulta_pesh": ULTA_PESH}
## Lesson 4's marks; lesson 5's (tanween) and lesson 7's (standing marks)
## come in the same order: the zabar kind, the zer kind, the pesh kind.
const MARK_ORDER: Array[String] = ["fatha", "kasra", "damma"]
const TANWEEN_ORDER: Array[String] = ["fathatan", "kasratan", "dammatan"]
const KHARI_ORDER: Array[String] = ["khari_fatha", "khari_kasra", "ulta_pesh"]
const MARK_NAMES_BN := {"fatha": "যবর", "kasra": "যের", "damma": "পেশ",
	"fathatan": "দুই যবর", "kasratan": "দুই যের", "dammatan": "দুই পেশ",
	"khari_fatha": "খাড়া যবর", "khari_kasra": "খাড়া যের", "ulta_pesh": "উল্টা পেশ"}
## The lesson that teaches a mark (and so the recording's key prefix).
const MARK_LESSON := {"fatha": 4, "kasra": 4, "damma": 4,
	"fathatan": 5, "kasratan": 5, "dammatan": 5,
	"khari_fatha": 7, "khari_kasra": 7, "ulta_pesh": 7}

## Lesson 4: the book's order of the letters (by where they are spoken,
## from the throat out), two letters to a row. Pages 6 (first row), 7, 8.
const HARAKAT_ROWS: Array = [
	["01_alif", "27_ha"], ["18_ain", "06_hha"], ["19_ghain", "07_kha"], ["21_qaf", "22_kaf"],
	["05_jim", "13_shin"], ["28_ya", "15_dad"], ["23_lam", "25_nun"], ["10_ra", "16_taa"],
	["08_dal", "03_ta"], ["14_sad", "12_sin"], ["11_zay", "17_zaa"], ["09_dhal", "04_tha"],
	["20_fa", "26_waw"], ["02_ba", "24_mim"],
]

## Lesson 3 (page 6): the 14 openings, as printed (marks included), with
## the letters each is made of and the book's row of four.
const MUQATTAAT: Array[Dictionary] = [
	{"id": "mq_01", "key": "alm", "text": "الٓمّٓ", "letters": ["01_alif", "23_lam", "24_mim"]},
	{"id": "mq_02", "key": "alms", "text": "الٓمّٓصٓ", "letters": ["01_alif", "23_lam", "24_mim", "14_sad"]},
	{"id": "mq_03", "key": "alr", "text": "الٓرٰ", "letters": ["01_alif", "23_lam", "10_ra"]},
	{"id": "mq_04", "key": "almr", "text": "الٓمّٓرٰ", "letters": ["01_alif", "23_lam", "24_mim", "10_ra"]},
	{"id": "mq_05", "key": "khyas", "text": "كٓهٰيٰعٓصٓ", "letters": ["22_kaf", "27_ha", "28_ya", "18_ain", "14_sad"]},
	{"id": "mq_06", "key": "th", "text": "طٰهٰ", "letters": ["16_taa", "27_ha"]},
	{"id": "mq_07", "key": "tsm", "text": "طٰسٓمّٓ", "letters": ["16_taa", "12_sin", "24_mim"]},
	{"id": "mq_08", "key": "ts", "text": "طٰسٓ", "letters": ["16_taa", "12_sin"]},
	{"id": "mq_09", "key": "ys", "text": "يٰسٓ", "letters": ["28_ya", "12_sin"]},
	{"id": "mq_10", "key": "s", "text": "صٓ", "letters": ["14_sad"]},
	{"id": "mq_11", "key": "hm", "text": "حٰمٓ", "letters": ["06_hha", "24_mim"]},
	{"id": "mq_12", "key": "hm_asq", "text": "حٰمٓ عٓسٓقٓ", "letters": ["06_hha", "24_mim", "18_ain", "12_sin", "21_qaf"]},
	{"id": "mq_13", "key": "q", "text": "قٓ", "letters": ["21_qaf"]},
	{"id": "mq_14", "key": "n", "text": "نٓ", "letters": ["25_nun"]},
]

## Book signs outside the 28 letters, with the recording each needs.
## (ے is the Urdu-style end Ya the book prints; ی without dots is how the
## book prints Ya in lessons 2 and 4. Both wait for the teacher's word.)
const SIGNS := {
	"ء": {"key": "l01_hamza", "bn": "হামযা"},
	"ے": {"key": "l01_ya_barree", "bn": "ইয়া (বইয়ের শেষের রূপ)"},
	"ة": {"key": "l02_ta_marbuta", "bn": "গোল তা"},
	"أ": {"key": "l02_hamza_on_alif", "bn": "আলিফের উপর হামযা"},
	"ؤ": {"key": "l02_hamza_on_waw", "bn": "ওয়াওয়ের উপর হামযা"},
	"ئ": {"key": "l02_hamza_on_ya", "bn": "ইয়ার উপর হামযা"},
}

## Lesson 1 (page 2) and lesson 2 (pages 3-5): rows as printed, right to
## left, cells split by spaces. Lesson 2 draws some letters in several
## hand-written styles (three لا, two ك); the font shows one style.
const PAGE_ROWS := {
	1: [
		{"page": 2, "cells": "ا ب ت ث ج"}, {"page": 2, "cells": "ح خ د ذ ر"},
		{"page": 2, "cells": "ز س ش ص ض"}, {"page": 2, "cells": "ط ظ ع غ ف"},
		{"page": 2, "cells": "ق ك ل م ن"}, {"page": 2, "cells": "و ه ء ي ے"},
	],
	2: [
		{"page": 3, "cells": "ا لا لا با لا"}, {"page": 3, "cells": "ل لا لح لا بلب"},
		{"page": 3, "cells": "ك ك كب كب كا"}, {"page": 3, "cells": "كا بكت تكث ب ت"},
		{"page": 3, "cells": "ث ن ي با نا"}, {"page": 3, "cells": "تا يا ثا بس يس"},
		{"page": 3, "cells": "نس تس ثس ثج تح"},
		{"page": 4, "cells": "نخ يح بج يم بم"}, {"page": 4, "cells": "نم تم ثم بي يي"},
		{"page": 4, "cells": "ني تي ثي نبل تنل"}, {"page": 4, "cells": "بيل يتل ثثل نبن بنن"},
		{"page": 4, "cells": "تين يتن ثثن ج ح"}, {"page": 4, "cells": "خ حث خب جت تحت"},
		{"page": 4, "cells": "يجب بخت ة ه بة"}, {"page": 4, "cells": "يه ته نة هـ يهب"},
		{"page": 4, "cells": "بها بهم د ذ جد"}, {"page": 4, "cells": "خذ ر ز جر خز"},
		{"page": 5, "cells": "ر ز ير تز س"}, {"page": 5, "cells": "ش سل شل ص ض"},
		{"page": 5, "cells": "ط ظ صب طب ضا"}, {"page": 5, "cells": "ظا ع غ ء عز"},
		{"page": 5, "cells": "غر صع ضغ بعد تغذ"}, {"page": 5, "cells": "أ ؤ ئ ف ق"},
		{"page": 5, "cells": "و قو فو فقل قفل"}, {"page": 5, "cells": "يف م م حم لم"},
		{"page": 5, "cells": "تم تمت"},
	],
}

## Lesson 2's own words that make good joining practice in the games
## (letters only, no book signs): trains to build and groups to take apart.
const BOOK_WORDS: Array[String] = ["بلب", "بكت", "نبل", "تنل", "بيل", "يتل", "نبن", "بنن", "تين",
	"يتن", "تحت", "يجب", "بخت", "يهب", "بهم", "بعد", "تغذ", "فقل", "قفل", "تمت"]

## Lesson 5 (pages 8-9): তানবীন. The same pairs as lesson 4 in the reverse
## order (from the lips back to the throat, the second letter of each pair
## first). Each letter takes its three tanween side by side.
const TANWEEN_ROWS: Array = [
	["24_mim", "02_ba"], ["26_waw", "20_fa"], ["04_tha", "09_dhal"], ["17_zaa", "11_zay"],
	["12_sin", "14_sad"], ["03_ta", "08_dal"], ["16_taa", "10_ra"], ["25_nun", "23_lam"],
	["15_dad", "28_ya"], ["13_shin", "05_jim"], ["22_kaf", "21_qaf"], ["07_kha", "19_ghain"],
	["06_hha", "18_ain"], ["27_ha", "01_alif"],
]
## How the book prints a letter's two zabars: with an alif after it, except
## where it prints otherwise (exactly as on pages 8-9). The book's lesson 5
## has no plain alif: its last cell is hamza (ء), so "01_alif" with tanween
## shows as ء. The book's own note: in two zabars the alif is not named.
const TANWEEN_PRINTED := {
	"03_ta^fathatan": "ةً", "08_dal^fathatan": "دًى", "09_dhal^fathatan": "ذًى",
	"01_alif^fathatan": "ءً", "01_alif^kasratan": "ءٍ", "01_alif^dammatan": "ءٌ",
}

## Lesson 6 (pages 10-11): words with harakat and tanween, five to a printed
## row, right to left. The book: the child spells each word (হিজ্জে) and
## reads it; a word whose letters or marks are not yet sure goes back to
## the lesson before. (Ya is printed without dots in places: shown as ي.)
const WORDS: Array[Dictionary] = [
	{"page": 10, "row": 1, "words": "اَبَدًا اَحَدٌ اَخَذَ اَذِنَ اَمَرَ"},
	{"page": 10, "row": 2, "words": "اَنَا بَخِلَ بَرَرَةٍ جَعَلَ جَمَعَ"},
	{"page": 10, "row": 3, "words": "حَسَدَ حَشَرَ خَشِيَ خَلَقَ خُلِقَ"},
	{"page": 10, "row": 4, "words": "ذَكَرَ رَفَعَ رَقَبَةٍ سُرُرٌ سَفَرَةٍ"},
	{"page": 10, "row": 5, "words": "صُحُفًا وَسَطًا طَبَقٍ طَبَقًا طُوًى"},
	{"page": 10, "row": 6, "words": "عَبَسَ عَدَلَ عَلَقٍ عَمَدٍ عِنَبًا"},
	{"page": 11, "row": 1, "words": "غَبَرَةٌ فَعَلَ قَتَرَةٌ قُتِلَ قَدَرَ"},
	{"page": 11, "row": 2, "words": "قُرِئَ قَسَمٌ كَبَدٍ كُتُبٌ كَسَبَ"},
	{"page": 11, "row": 3, "words": "كَفَرَ كُفُوًا لُبَدًا لُمَزَةٍ لَهَبٍ"},
	{"page": 11, "row": 4, "words": "مَسَدٍ نَخِرَةً وَجَدَ وَسَقَ وَقَبَ"},
	{"page": 11, "row": 5, "words": "وَلَدَ وَهَبَ هُمَزَةٍ هُدًى"},
]

## Lesson 7 (pages 11-12): খাড়া যবর, খাড়া যের, উল্টা পেশ. Each printed cell
## carries all three standing marks on one letter; they are read one by one,
## drawn out one alif long. Cells as printed, right to left (ء and ه come
## more than once, as in the book).
const KHARI_ROWS: Array[Dictionary] = [
	{"page": 11, "cells": "ب ي ر م ل و"}, {"page": 11, "cells": "ن ء ه ع غ ح"},
	{"page": 12, "cells": "خ ت ث ج د ذ"}, {"page": 12, "cells": "ز س ش ص ض ط"},
	{"page": 12, "cells": "ظ ف ق ك ا ه"}, {"page": 12, "cells": "و ه ء"},
]

## What each lesson's own instruction asks of the teacher, in Bangla (only
## the book's words, shortened). My Qaida shows it above the lesson.
const BOOK_NOTES := {
	5: "দুই যবর, দুই যের, দুই পেশকে তানবীন বলে। গুন্নাহ (নাকের আওয়াজ) সহ পড়ানো। দুই যবরে আলিফের নাম নেওয়া হয় না।",
	6: "শিশু নিজে হিজ্জে (বানান) করবে; হরফ বা হরকত না পারলে আগের সবক আবার। বইয়ের কথা: তানবীনের পরে ء ه ع ح غ خ ل ر এলে গুন্নাহ হয় না, অন্য হরফে হয়। রা-তে যবর বা পেশ হলে মোটা, যের হলে পাতলা।",
	7: "খাড়া যবর, খাড়া যের, উল্টা পেশ এক আলিফ পরিমাণ টেনে পড়া হয়। সবক ৪-এর হরকতের সাথে মিলিয়ে তফাত বোঝানো। নূন আর মীমের পরে টানার আওয়াজ নাকে যেন না যায়।",
}


static func lesson(num: int) -> Dictionary:
	for entry in LESSONS:
		if int(entry["num"]) == num:
			return entry
	return {}


static func muqattaat(id: String) -> Dictionary:
	for entry in MUQATTAAT:
		if str(entry["id"]) == id:
			return entry
	return {}


## The letter id of an Arabic letter character ("" for a book sign).
static func letter_id_of(ch: String) -> String:
	if ch == "ی" or ch == "ى":
		ch = "ي"
	elif ch == "ک":
		ch = "ك"
	for entry in ListenManager.LETTERS:
		if str(entry["letter"]) == ch:
			return str(entry["id"])
	return ""


## The letters of a printed group, in reading order (tatweel skipped).
static func letters_of(text: String) -> Array[String]:
	var out: Array[String] = []
	for i in text.length():
		var id := letter_id_of(text[i])
		if not id.is_empty():
			out.append(id)
	return out


## A harakat item: "02_ba^fatha" (lesson 4).
static func harakat_id(letter_id: String, mark: String) -> String:
	return "%s^%s" % [letter_id, mark]


static func harakat_items() -> Array[String]:
	var out: Array[String] = []
	for row: Array in HARAKAT_ROWS:
		for letter_id in row:
			for mark in MARK_ORDER:
				out.append(harakat_id(str(letter_id), mark))
	return out


# =============================================================================
# Lessons 5-7: marks in families, words
# =============================================================================

## The marks of one kind: যবর যের পেশ, the three tanween, or the three
## standing marks.
static func family_of(mark: String) -> Array[String]:
	if mark in TANWEEN_ORDER:
		return TANWEEN_ORDER
	if mark in KHARI_ORDER:
		return KHARI_ORDER
	return MARK_ORDER


## The lesson 4 mark a tanween or standing mark is told apart from
## (দুই যবর <-> যবর, খাড়া যবর <-> যবর); "" for a lesson 4 mark.
static func partner_mark(mark: String) -> String:
	var at := TANWEEN_ORDER.find(mark)
	if at < 0:
		at = KHARI_ORDER.find(mark)
	return MARK_ORDER[at] if at >= 0 else ""


static func tanween_items() -> Array[String]:
	var out: Array[String] = []
	for row: Array in TANWEEN_ROWS:
		for letter_id in row:
			for mark in TANWEEN_ORDER:
				out.append(harakat_id(str(letter_id), mark))
	return out


## Lesson 7's letters in the book's order, once each (the cell ا is
## "01_alif"; the book's ء cells are in My Qaida, not a game letter).
static func khari_letters() -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in KHARI_ROWS:
		for ch in str(row["cells"]).split(" ", false):
			var id := letter_id_of(ch)
			if not id.is_empty() and not out.has(id):
				out.append(id)
	return out


static func khari_items() -> Array[String]:
	var out: Array[String] = []
	for letter_id in khari_letters():
		for mark in KHARI_ORDER:
			out.append(harakat_id(letter_id, mark))
	return out


## Lesson 6's words: "wd_01".."wd_54" in the book's order.
static func word_items() -> Array[String]:
	var out: Array[String] = []
	var n := 0
	for row: Dictionary in WORDS:
		for _w in str(row["words"]).split(" ", false):
			n += 1
			out.append("wd_%02d" % n)
	return out


## A word: {"id", "num", "text", "page", "row"} ({} when unknown).
static func word(id: String) -> Dictionary:
	if not id.begins_with("wd_"):
		return {}
	var want := int(id.substr(3))
	var n := 0
	for row: Dictionary in WORDS:
		for text in str(row["words"]).split(" ", false):
			n += 1
			if n == want:
				return {"id": id, "num": n, "text": text, "page": int(row["page"]), "row": int(row["row"])}
	return {}


static func _is_mark(ch: String) -> bool:
	for m in MARKS.values():
		if ch == str(m):
			return true
	return false


static func mark_name_of(ch: String) -> String:
	for key in MARKS.keys():
		if str(MARKS[key]) == ch:
			return str(key)
	return ""


## A word as the child spells it: each letter with its mark, right to left:
## [{"text", "base" (letter id or a book sign), "mark" ("" for none),
## "silent" (the alif after two zabars, the ى after tanween)}].
static func clusters_of(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in text.length():
		var ch := text[i]
		if _is_mark(ch) and not out.is_empty():
			var last: Dictionary = out[out.size() - 1]
			last["text"] = str(last["text"]) + ch
			last["mark"] = mark_name_of(ch)
			continue
		var base := letter_id_of(ch)
		if base.is_empty() and SIGNS.has(ch):
			base = "sign:" + ch
		var silent := false
		if not out.is_empty() and (ch == "ا" or ch == "ى" or ch == "ي") and i == text.length() - 1:
			silent = str(out[out.size() - 1].get("mark", "")) in TANWEEN_ORDER
		out.append({"text": ch, "base": base, "mark": "", "silent": silent})
	return out


## The word spelled in Bangla, the Noorani way: "আলিফ যবর, বা যবর, দাল দুই
## যবর". Read off the printed letters and marks, nothing added.
static func hijje_bn(text: String) -> String:
	var parts: Array[String] = []
	for c: Dictionary in clusters_of(text):
		if bool(c["silent"]):
			continue
		var base := str(c["base"])
		var name := ""
		if base.begins_with("sign:"):
			name = str(SIGNS.get(base.substr(5), {}).get("bn", ""))
		else:
			name = str(ListenManager.get_letter(base).get("bangla", ""))
		var mark := str(c["mark"])
		parts.append(Lang.t(name) if mark.is_empty() else "%s %s" % [Lang.t(name), Lang.t(str(MARK_NAMES_BN.get(mark, "")))])
	return ", ".join(parts)


## The pieces a word is built from in the spelling games: the lesson 4 and
## 5 items of its letters, in reading order. [] when a piece is not one of
## those (a book sign, a letter without a mark that is read, or a piece
## that looks different in the word than on its own lesson page, like دًا
## in a word and دًى on page 9): such a word is only heard and read whole.
static func syllables_of(text: String) -> Array[String]:
	var out: Array[String] = []
	var parts := clusters_of(text)
	for i in parts.size():
		var c: Dictionary = parts[i]
		if bool(c["silent"]):
			continue
		var base := str(c["base"])
		var mark := str(c["mark"])
		if base.is_empty() or base.begins_with("sign:") or mark.is_empty():
			return []
		var looks := str(c["text"])
		if i + 1 < parts.size() and bool(parts[i + 1]["silent"]):
			looks += str(parts[i + 1]["text"])
		if harakat_text(base, mark) != looks:
			return []
		out.append(harakat_id(base, mark))
	return out


## The recording key of an item that needs a teacher's recording, "" for a
## plain letter or a lesson-2 shape (they use the letter recordings).
static func audio_key(item_id: String) -> String:
	if item_id.begins_with("mq_"):
		var entry := muqattaat(item_id)
		return "l03_%s_%s" % [item_id, str(entry.get("key", ""))] if not entry.is_empty() else ""
	if item_id.contains("^"):
		var at := item_id.find("^")
		var mark := item_id.substr(at + 1)
		return "l%02d_%s_%s" % [int(MARK_LESSON.get(mark, 4)), item_id.substr(0, at), mark]
	if item_id.begins_with("wd_"):
		return "l06_w%s" % item_id.substr(3) if not word(item_id).is_empty() else ""
	if item_id.begins_with("sign:"):
		return str(SIGNS.get(item_id.substr(5), {}).get("key", ""))
	return ""


static func audio_path(key: String) -> String:
	for ext in ["ogg", "wav", "mp3"]:
		var path := "%s%s.%s" % [AUDIO_DIR, key, ext]
		if ResourceLoader.exists(path):
			return path
	return ""


static var _approved: Dictionary = {}


## Keys the teacher has heard and signed off.
static func approved_keys() -> Dictionary:
	if _approved.is_empty():
		for key in Approved.APPROVED:
			_approved[key] = true
	return _approved


## A recording is ready for children: present and signed off.
static func is_ready(key: String) -> bool:
	return not key.is_empty() and approved_keys().has(key) and not audio_path(key).is_empty()


## Development previews: unfinished lessons show in debug builds only.
static var force_preview: int = -1   # tests: 0 = act like a release build


static func preview_enabled() -> bool:
	if force_preview >= 0:
		return force_preview == 1
	return OS.is_debug_build()


## A lesson's printed rows as cells for My Qaida: [{"page", "cells": [
## {"text", "sounds": [letter ids or recording keys], "ready"}]}].
static func rows_of(num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match num:
		1, 2:
			for row: Dictionary in PAGE_ROWS.get(num, []):
				var cells: Array[Dictionary] = []
				for text in str(row["cells"]).split(" ", false):
					cells.append(_text_cell(text))
				out.append({"page": int(row["page"]), "cells": cells})
		3:
			var cells: Array[Dictionary] = []
			for entry in MUQATTAAT:
				var key := audio_key(str(entry["id"]))
				cells.append({"text": str(entry["text"]), "item": str(entry["id"]), "sounds": [key], "ready": is_ready(key)})
				if str(entry["id"]) in ["mq_04", "mq_07", "mq_11", "mq_14"]:
					out.append({"page": 6, "cells": cells})
					cells = []
		4:
			for r in HARAKAT_ROWS.size():
				var cells: Array[Dictionary] = []
				for letter_id in HARAKAT_ROWS[r]:
					for mark in MARK_ORDER:
						var item := harakat_id(str(letter_id), mark)
						var key := audio_key(item)
						cells.append({"text": harakat_text(str(letter_id), mark), "item": item, "sounds": [key], "ready": is_ready(key)})
				out.append({"page": 6 if r == 0 else (7 if r <= 10 else 8), "cells": cells})
		5:
			for r in TANWEEN_ROWS.size():
				var cells: Array[Dictionary] = []
				for letter_id in TANWEEN_ROWS[r]:
					for mark in TANWEEN_ORDER:
						var item := harakat_id(str(letter_id), mark)
						var key := audio_key(item)
						cells.append({"text": harakat_text(str(letter_id), mark), "item": item, "sounds": [key], "ready": is_ready(key)})
				out.append({"page": 8 if r < 4 else 9, "cells": cells})
		6:
			var n := 0
			for row: Dictionary in WORDS:
				var cells: Array[Dictionary] = []
				for text in str(row["words"]).split(" ", false):
					n += 1
					var item := "wd_%02d" % n
					var key := audio_key(item)
					cells.append({"text": text, "item": item, "sounds": [key], "ready": is_ready(key)})
				out.append({"page": int(row["page"]), "cells": cells})
		7:
			for row: Dictionary in KHARI_ROWS:
				var cells: Array[Dictionary] = []
				for ch in str(row["cells"]).split(" ", false):
					var keys := khari_cell_keys(ch)
					var ready := true
					for key in keys:
						ready = ready and is_ready(key)
					var item := letter_id_of(ch)
					cells.append({"text": khari_cell_text(ch), "item": harakat_id(item, "khari_fatha") if not item.is_empty() else "",
						"sounds": keys, "ready": ready})
				out.append({"page": int(row["page"]), "cells": cells})
	return out


static func _text_cell(text: String) -> Dictionary:
	var sounds: Array = []
	var ready := true
	for i in text.length():
		var ch := text[i]
		if ch == ListenManager.TATWEEL:
			continue
		var id := letter_id_of(ch)
		if not id.is_empty():
			sounds.append(id)
		elif SIGNS.has(ch):
			var key := str(SIGNS[ch]["key"])
			sounds.append(key)
			ready = ready and is_ready(key)
	return {"text": text, "sounds": sounds, "ready": ready}


## How the book prints a letter with a mark (alif with a mark is the hamza,
## printed on its plain alif in this book).
static func harakat_text(letter_id: String, mark: String) -> String:
	var printed := str(TANWEEN_PRINTED.get(harakat_id(letter_id, mark), ""))
	if not printed.is_empty():
		return printed
	var letter := str(ListenManager.get_letter(letter_id).get("letter", ""))
	if mark == "fathatan":
		return letter + FATHATAN + "ا"
	return letter + str(MARKS.get(mark, ""))


## A lesson 7 cell as printed: the letter with all three standing marks.
static func khari_cell_text(ch: String) -> String:
	return ch + KHARI_FATHA + KHARI_KASRA + ULTA_PESH


## A lesson 7 cell's three recordings (the book's ء cells have their own).
static func khari_cell_keys(ch: String) -> Array[String]:
	var out: Array[String] = []
	var id := letter_id_of(ch)
	for mark in KHARI_ORDER:
		out.append(audio_key(harakat_id(id, mark)) if not id.is_empty() else "l07_hamza_%s" % mark)
	return out


## Every recording the book's lessons 1-7 need that is not a plain letter,
## once each: [{"key", "text", "lesson", "page", "kind", "file", "status"}].
static func recording_manifest() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen := {}
	for num in [1, 2]:
		for row: Dictionary in PAGE_ROWS[num]:
			for text in str(row["cells"]).split(" ", false):
				for i in text.length():
					var ch := text[i]
					if SIGNS.has(ch) and not seen.has(str(SIGNS[ch]["key"])):
						var key := str(SIGNS[ch]["key"])
						seen[key] = true
						out.append(_manifest_row(key, ch, num, int(row["page"]), "book sign: " + str(SIGNS[ch]["bn"])))
	for entry in MUQATTAAT:
		var key := audio_key(str(entry["id"]))
		out.append(_manifest_row(key, str(entry["text"]), 3, 6, "muqattaat (recited with its madd)"))
	for r in HARAKAT_ROWS.size():
		for letter_id in HARAKAT_ROWS[r]:
			for mark in MARK_ORDER:
				var key := audio_key(harakat_id(str(letter_id), mark))
				out.append(_manifest_row(key, harakat_text(str(letter_id), mark), 4, 6 if r == 0 else (7 if r <= 10 else 8), "harakat: " + str(MARK_NAMES_BN[mark])))
	for r in TANWEEN_ROWS.size():
		for letter_id in TANWEEN_ROWS[r]:
			for mark in TANWEEN_ORDER:
				var key := audio_key(harakat_id(str(letter_id), mark))
				out.append(_manifest_row(key, harakat_text(str(letter_id), mark), 5, 8 if r < 4 else 9, "tanween: " + str(MARK_NAMES_BN[mark])))
	for item in word_items():
		var w := word(item)
		out.append(_manifest_row(audio_key(item), str(w["text"]), 6, int(w["page"]), "word, read whole: " + hijje_bn(str(w["text"]))))
	for row: Dictionary in KHARI_ROWS:
		for ch in str(row["cells"]).split(" ", false):
			var keys := khari_cell_keys(ch)
			for k in KHARI_ORDER.size():
				if seen.has(keys[k]):
					continue
				seen[keys[k]] = true
				var shown := ch + str(MARKS[KHARI_ORDER[k]])
				out.append(_manifest_row(keys[k], shown, 7, int(row["page"]), "standing mark, one alif long: " + str(MARK_NAMES_BN[KHARI_ORDER[k]])))
	return out


static func _manifest_row(key: String, text: String, num: int, page: int, kind: String) -> Dictionary:
	var file := audio_path(key)
	var status := "approved" if is_ready(key) else ("recorded, waiting for teacher" if not file.is_empty() else "missing")
	return {"key": key, "text": text, "lesson": num, "page": page, "kind": kind,
		"file": "%s%s.ogg" % [AUDIO_DIR, key], "status": status}
