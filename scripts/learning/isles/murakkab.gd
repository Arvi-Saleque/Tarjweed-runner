extends RefCounted
## Murakkab - the joined letters of the Qaida's exercises (printed pages 15 to 18), as data. Only the rows that are built stand here, read
## from the scan (docs/stages/STAGE-03.md); a new row is one line. A murakkab is an item like a letter ("mk_15_1_1": page, row, place from the right):
## ListenManager.get_letter knows it, Mastery keeps it, and its sound is the owner's own letter names one after the other. It is
## never read as a word: no harakat here.

const PREFIX := "mk_"
## A later page (letters with a mark): its rows are not part of this snapshot.
const ZABAR := "zb_"
const ZABAR_ROWS: Array[String] = []
const MARK := "\u064E"
const PAGES := {
	15: ["با جا سا صا طا لا", "لب فب كب مب هب يب", "تج حج شج ضج ظج غج", "قد كد مد ند هد ئد", "ثر خر سر صر طر عر", "فس كس لس مس هس يس", "بص جص سص صص طص عص", "فغ كغ لغ مغ هغ يغ", "تق حق شق ضك ظك غك", "قم كم مم نه هه ئه"],
	16: ["بصل برق تين تمر ثمر", "جبل جسر حشر حطب خلق", "سكن سمك شفع شمس صلح", "صبر ضحك ضيف طلب طفل", "ظلم ظمأ علق عمل غسل", "غرق فتح فضل قلم قول", "كسب لله لعن مطر مكر", "نفس نظر هلك يوم يسر"],
	17: ["الله محمد رسول مقيم", "سميع لطيف حميد عليم", "ثقلت يتلو لعلك جعلن", "قميص معين مبرر نجوم", "نعمة محبة فجوة زينة", "عقاب ظلام صاحب محيط", "شديد عزيز قدمت سيرت", "وجوه وعدك موتى معزل"],
	18: ["احجار سلطان اشجار اموال", "قطمير فقراء صلوات سبحان", "فئتان تذكرة مهيمن فعدلك", "فتحنا تضليل عليكم يومئذ", "قائلون ينفعكم اسمعيل مستقيم", "يسئلون يفعلون تجعلون تسبقون", "ابراهيم نجعلهما للمتقين للعلمين", "فتستجيبون ليستخلفنكم"],
}
## Letters that are written in another way than in the alphabet: the round ta, the ya without dots, a hamza on its seat. They keep the name (and the recording) of their letter, and
## one sees them as they are written ("03_ta@round": sign ة, name তা).
const SIGNS := {"03_ta@round": "ة", "28_ya@short": "ى", "29_hamza@seat": "ئ", "29_hamza@alif": "أ", "29_hamza@low": "إ", "29_hamza@waw": "ؤ"}
## Those that do not hold the hand of the letter on their left (the six; a hamza that stands alone holds nobody's).
const OPEN := ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw", "29_hamza", "29_hamza@alif", "29_hamza@low", "29_hamza@waw", "03_ta@round", "28_ya@short"]

## Names on clean leaves only: never taken apart, put together, hidden or shown wrong.
const CLEAN := ["mk_17_7_2", "mk_18_3_3", "mk_18_5_3", "mk_18_7_1", "mk_16_7_2", "mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4"]
static var _cache: Dictionary = {}
static var _cache_code := ""
static var _by_char: Dictionary = {}


static func is_item(id: String) -> bool:
	return id.begins_with(PREFIX) or id.begins_with(ZABAR)


## A written letter or word of page 19 ("بَ") -> its id, "" when it does not stand there.
static func zabar_id(written: String) -> String:
	for r in ZABAR_ROWS.size():
		var at: int = Array((ZABAR_ROWS[r] as String).split(" ")).find(written)
		if at >= 0:
			return "%s%d_%d" % [ZABAR, r + 1, at + 1]
	return ""


## Several at once: "بَ تَ" -> their ids.
static func zabar_ids(written: String) -> Array[String]:
	var out: Array[String] = []
	for one in written.split(" ", false):
		var id := zabar_id(one)
		if id.is_empty():
			push_error("Murakkab: \"%s\" does not stand on page 19" % one)
		else:
			out.append(id)
	return out


static func _zabar_text(id: String) -> String:
	var part := id.trim_prefix(ZABAR).split("_")
	if part.size() != 2 or int(part[0]) < 1 or int(part[0]) > ZABAR_ROWS.size():
		return ""
	var words := str(ZABAR_ROWS[int(part[0]) - 1]).split(" ")
	return words[int(part[1]) - 1] if int(part[1]) >= 1 and int(part[1]) <= words.size() else ""


static func row(page: int, number: int) -> Array[String]:
	var out: Array[String] = []
	if PAGES.has(page) and number >= 1 and number <= (PAGES[page] as Array).size():
		for i in str(PAGES[page][number - 1]).split(" ").size():
			out.append("%s%d_%d_%d" % [PREFIX, page, number, i + 1])
	return out


static func all() -> Array[String]:
	var out: Array[String] = []
	for page: int in PAGES:
		for i in (PAGES[page] as Array).size():
			out.append_array(row(page, i + 1))
	return out


## {id, letter (the text), letters (ids, right to left), bangla (their names), kind, page, row, place}; {} when there is none.
static func entry(id: String) -> Dictionary:
	if _cache_code != Lang.code():         # (the names in it are in the language of the game)
		_cache_code = Lang.code()
		_cache = {}
	if _cache.has(id):
		return _cache[id]
	if id.begins_with(ZABAR):
		var written := _zabar_text(id)
		if written.is_empty():
			return {}
		var marked := letters_of(written)
		var said: Array[String] = []
		for one in marked:
			said.append(Lang.t(str(ListenManager.get_letter(one).get("bangla", ""))))
		_cache[id] = {"id": id, "letter": written, "letters": marked, "bangla": ", ".join(said), "kind": "zabar", "page": 19, "row": int(id.get_slice("_", 1)), "place": int(id.get_slice("_", 2))}
		return _cache[id]
	var part := id.trim_prefix(PREFIX).split("_")
	if part.size() != 3 or not PAGES.has(int(part[0])) or int(part[1]) < 1 or int(part[1]) > (PAGES[int(part[0])] as Array).size():
		return {}
	var words := str(PAGES[int(part[0])][int(part[1]) - 1]).split(" ")
	if int(part[2]) < 1 or int(part[2]) > words.size():
		return {}
	var text := words[int(part[2]) - 1]
	var ids := letters_of(text)
	var names: Array[String] = []
	for one in ids:
		names.append(Lang.t(str(ListenManager.get_letter(ListenManager.base_id(one)).get("bangla", ""))))
	_cache[id] = {"id": id, "letter": text, "letters": ids, "bangla": ", ".join(names), "kind": "murakkab", "page": int(part[0]), "row": int(part[1]), "place": int(part[2])}
	return _cache[id]


static func text(id: String) -> String:
	return str(entry(id).get("letter", ""))


static func letters(id: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(entry(id).get("letters", []))
	return out


## The letters of a written murakkab, in the order they are read.
static func letters_of(written: String) -> Array[String]:
	if _by_char.is_empty():
		for one: Dictionary in ListenManager.get_all_letters():
			_by_char[str(one["letter"])] = str(one["id"])
		_by_char["ء"] = "29_hamza"
		for id: String in SIGNS:
			_by_char[SIGNS[id]] = id
	var out: Array[String] = []
	for i in written.length():
		if _by_char.has(written[i]):
			out.append(str(_by_char[written[i]]) + ("^fatha" if i + 1 < written.length() and written[i + 1] == MARK else ""))
	return out


## Without its mark ("22_kaf^fatha" -> "22_kaf"); a letter written in another way stays as it is.
static func plain(id: String) -> String:
	return id.get_slice("^", 0)


## How a letter of a murakkab looks when it stands alone.
static func sign_of(id: String) -> String:
	return SIGNS[id] if SIGNS.has(id) else str(ListenManager.get_letter(id).get("letter", ""))


## Which shape each letter has in it ("initial" ...).
static func forms(id: String) -> Array[String]:
	var ids := letters(id)
	var out: Array[String] = []
	for i in ids.size():
		var before := i > 0 and not OPEN.has(plain(ids[i - 1])) and plain(ids[i]) != "29_hamza"
		var after := i < ids.size() - 1 and not OPEN.has(plain(ids[i])) and plain(ids[i + 1]) != "29_hamza"
		out.append("medial" if before and after else ("final" if before else ("initial" if after else "isolated")))
	return out


## Where a letter does not hold the hand of the next one on its left (after which letter, 0 = the first): the rule of the six letters.
static func gaps(id: String) -> Array[int]:
	var out: Array[int] = []
	var shapes := forms(id)
	for i in shapes.size() - 1:
		if shapes[i] in ["final", "isolated"]:
			out.append(i)
	return out


## Page and row are known, so what has been met is what stands in the levels that are done.
static func met(id: String) -> bool:
	return preload("res://scripts/learning/mastery.gd").attempts(id) > 0


## The owner's recordings of the letters' names, one after the other, as one sound. null when one of them is missing.
static func sound(id: String) -> AudioStream:
	var list := AudioStreamPlaylist.new()
	var ids := letters(id)
	list.stream_count = ids.size()
	list.loop = false
	list.shuffle = false
	list.fade_time = 0.0
	for i in ids.size():
		var one: AudioStream = ListenManager.letter_stream(ids[i])
		if one == null:
			return null
		list.set_list_stream(i, one)
	return list if not ids.is_empty() else null
