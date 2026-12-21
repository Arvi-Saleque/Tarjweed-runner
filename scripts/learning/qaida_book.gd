extends RefCounted
## QaidaBook - the Noorani Qaida the game follows (the family's own copy:
## 32 pages, 17 lessons), as data. The Worlds and "আমার কায়দা" (My Qaida)
## both read it, so a lesson is written once.
##
## Every Arabic line here was checked by eye against the printed page
## (never taken from OCR). Lessons 1-4 are filled in; 5-17 carry their name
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
const MARKS := {"fatha": FATHA, "kasra": KASRA, "damma": DAMMA}
const MARK_ORDER: Array[String] = ["fatha", "kasra", "damma"]
const MARK_NAMES_BN := {"fatha": "যবর", "kasra": "যের", "damma": "পেশ"}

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


## The recording key of an item that needs a teacher's recording, "" for a
## plain letter or a lesson-2 shape (they use the letter recordings).
static func audio_key(item_id: String) -> String:
	if item_id.begins_with("mq_"):
		var entry := muqattaat(item_id)
		return "l03_%s_%s" % [item_id, str(entry.get("key", ""))] if not entry.is_empty() else ""
	if item_id.contains("^"):
		var at := item_id.find("^")
		return "l04_%s_%s" % [item_id.substr(0, at), item_id.substr(at + 1)]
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
	var letter := str(ListenManager.get_letter(letter_id).get("letter", ""))
	return letter + str(MARKS.get(mark, ""))


## Every recording the book's lessons 1-4 need that is not a plain letter,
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
	return out


static func _manifest_row(key: String, text: String, num: int, page: int, kind: String) -> Dictionary:
	var file := audio_path(key)
	var status := "approved" if is_ready(key) else ("recorded, waiting for teacher" if not file.is_empty() else "missing")
	return {"key": key, "text": text, "lesson": num, "page": page, "kind": kind,
		"file": "%s%s.ogg" % [AUDIO_DIR, key], "status": status}
