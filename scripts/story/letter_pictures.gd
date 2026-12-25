extends RefCounted
## LetterPictures - one memory picture per letter for the letter album.
##
## Each picture is a place in Bangladesh with a thing whose shape looks
## like the letter, with the letter's dots as small things around it:
## ب is a boat with a fish under it (one dot below), ت the same boat with
## two birds above (two dots above), and so on. They are photographs of the
## game's own models (tools/godot/album_pictures.tscn), one small file each.
##
## A picture is hidden at first, a pencil drawing once the letter was picked
## right for the first time, and "colours in" once it was picked right at
## least UNLOCK_RIGHT times (in runs or mini-games).

const StoryArt = preload("res://scripts/story/story_art.gd")

const UNLOCK_RIGHT := 2
const DIR := "res://assets/premium/ui/album/"
const PICTURE := Vector2i(640, 448)
const SEEN_KEY := "album_seen"

## id -> what the picture is (Bangla)
const PICTURES: Dictionary = {
	"01_alif": "সোজা খুঁটি",
	"02_ba": "নৌকা, নিচে একটা মাছ",
	"03_ta": "নৌকা, উপরে দুটো পাখি",
	"04_tha": "নৌকা, উপরে তিনটে তারা",
	"05_jim": "বড়শি, ভেতরে একটা মাছ",
	"06_hha": "খালি বড়শি",
	"07_kha": "বড়শি, উপরে একটা ফোঁটা",
	"08_dal": "পাহাড়ের ঢাল",
	"09_dhal": "পাহাড়ের ঢাল, উপরে একটা পাখি",
	"10_ra": "পার্কের স্লিপ",
	"11_zay": "স্লিপ, উপরে একটা বল",
	"12_sin": "নদীর ঢেউ",
	"13_shin": "ঢেউ, উপরে তিন ফোঁটা বৃষ্টি",
	"14_sad": "পানিতে ভাসা হাঁস",
	"15_dad": "হাঁস, উপরে একটা ফড়িং",
	"16_taa": "খুঁটিতে বাঁধা নৌকা",
	"17_zaa": "খুঁটিতে বাঁধা নৌকা, পাশে পাখি",
	"18_ain": "বকের বাঁকা গলা",
	"19_ghain": "বকের গলা, উপরে চাঁদ",
	"20_fa": "চায়ের কাপ, উপরে এক ফোঁটা",
	"21_qaf": "বড় বাটি-কাপ, উপরে দুই ফোঁটা",
	"22_kaf": "ছোট্ট চেয়ার",
	"23_lam": "ছাতার বাঁকা বাঁট",
	"24_mim": "গোল মাথার মাছ",
	"25_nun": "বাটিতে একটা মার্বেল",
	"26_waw": "শামুক",
	"27_ha": "রসগোল্লা",
	"28_ya": "হাঁস, নিচে দুটো ডিম",
}

static func get_caption(letter_id: String) -> String:
	return str(PICTURES.get(letter_id, ""))


static func get_right_count(letter_id: String) -> int:
	var stats: Dictionary = ListenManager.get_letter_stats()
	var entry = stats.get(letter_id, {})
	if entry is Dictionary:
		return int((entry as Dictionary).get("right", 0))
	return 0


static func is_unlocked(letter_id: String) -> bool:
	return get_right_count(letter_id) >= UNLOCK_RIGHT


## Letters whose picture opened since the album was last looked at.
static func get_new_unlocked() -> Array[String]:
	var seen_raw = SaveManager.get_setting(SEEN_KEY, [])
	var seen: Array = seen_raw if seen_raw is Array else []
	var fresh: Array[String] = []
	for letter_id in PICTURES.keys():
		if is_unlocked(str(letter_id)) and not seen.has(str(letter_id)):
			fresh.append(str(letter_id))
	return fresh


static func mark_all_seen() -> void:
	var seen: Array = []
	for letter_id in PICTURES.keys():
		if is_unlocked(str(letter_id)):
			seen.append(str(letter_id))
	SaveManager.set_setting(SEEN_KEY, seen)
	SaveManager.save_now()


static var _kept: Dictionary = {}   # letter id -> its picture, the last ones drawn


static func texture(letter_id: String) -> Texture2D:
	return load(DIR + "A_%s.webp" % letter_id.left(2)) as Texture2D


## Draws the coloured picture inside rect, with its letter on a small cream plate.
static func draw_picture(ci: CanvasItem, letter_id: String, rect: Rect2) -> void:
	var from := Vector2(PICTURE)
	var part := Vector2(minf(from.x, from.y * rect.size.x / rect.size.y), minf(from.y, from.x * rect.size.y / rect.size.x))
	# (What is drawn does not hold its texture: without this it would be gone before it shows.)
	_kept.erase(letter_id)
	_kept[letter_id] = texture(letter_id)
	if _kept.size() > 4:
		_kept.erase(_kept.keys()[0])
	ci.draw_texture_rect_region(_kept[letter_id], rect, Rect2((from - part) * 0.5, part))
	var s := rect.size.y / 200.0
	var at := Vector2(rect.end.x - 42.0 * s, rect.end.y - 40.0 * s)
	ci.draw_circle(at, 36.0 * s, Color("E3A41E"), true, -1.0, true)
	ci.draw_circle(at, 32.0 * s, Color("FFF9E9"), true, -1.0, true)
	StoryArt.letter_glyph(ci, str(ListenManager.get_letter(letter_id).get("letter", "")), at + Vector2(0, -2) * s, 44.0 * s, Color("12392B"))
