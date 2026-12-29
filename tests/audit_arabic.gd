extends Node
## Batch 06, the Arabic once more and independent of the game's own tables. Everything on this page was typed anew on 2026-12-30: the letters and their dots from the alphabet, the 162 murakkab by reading the owner's
## scan of the printed Qaida (pages 15 to 18) again. Then the game's data, recordings and writing are held against it. A reading by a machine is no approval: a teacher has to look too.
## AA_OUT=<folder>: murakkab_162.csv, positions_543.csv, letters_29.csv      godot --headless --path . res://tests/audit_arabic.tscn

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const MkGame = preload("res://scripts/learning/isles/mk_game.gd")
const MkQuestions = preload("res://scripts/learning/isles/mk_questions.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
## [letter, the name said in Bangla, dots above, dots below, takes the hand of the next one]
const ALPHABET := [["ا", "আলিফ", 0, 0, false], ["ب", "বা", 0, 1, true], ["ت", "তা", 2, 0, true], ["ث", "ছা", 3, 0, true], ["ج", "জীম", 0, 1, true], ["ح", "হা", 0, 0, true], ["خ", "খ", 1, 0, true], ["د", "দাল", 0, 0, false],
	["ذ", "যাল", 1, 0, false], ["ر", "র", 0, 0, false], ["ز", "যা", 1, 0, false], ["س", "সীন", 0, 0, true], ["ش", "শীন", 3, 0, true], ["ص", "ছোয়াদ", 0, 0, true], ["ض", "দোয়াদ", 1, 0, true], ["ط", "ত্ব", 0, 0, true],
	["ظ", "যোয়া", 1, 0, true], ["ع", "আইন", 0, 0, true], ["غ", "গইন", 1, 0, true], ["ف", "ফা", 1, 0, true], ["ق", "ক্বফ", 2, 0, true], ["ك", "কাফ", 0, 0, true], ["ل", "লাম", 0, 0, true], ["م", "মীম", 0, 0, true],
	["ن", "নূন", 1, 0, true], ["و", "ওয়াও", 0, 0, false], ["ه", "হা", 0, 0, true], ["ي", "ইয়া", 0, 2, true], ["ء", "হামযা", 0, 0, false]]
const SCAN := {
	15: ["با جا سا صا طا لا", "لب فب كب مب هب يب", "تج حج شج ضج ظج غج", "قد كد مد ند هد ئد", "ثر خر سر صر طر عر", "فس كس لس مس هس يس", "بص جص سص صص طص عص", "فغ كغ لغ مغ هغ يغ", "تق حق شق ضك ظك غك", "قم كم مم نه هه ئه"],
	16: ["بصل برق تين تمر ثمر", "جبل جسر حشر حطب خلق", "سكن سمك شفع شمس صلح", "صبر ضحك ضيف طلب طفل", "ظلم ظمأ علق عمل غسل", "غرق فتح فضل قلم قول", "كسب لله لعن مطر مكر", "نفس نظر هلك يوم يسر"],
	17: ["الله محمد رسول مقيم", "سميع لطيف حميد عليم", "ثقلت يتلو لعلك جعلن", "قميص معين مبرر نجوم", "نعمة محبة فجوة زينة", "عقاب ظلام صاحب محيط", "شديد عزيز قدمت سيرت", "وجوه وعدك موتى معزل"],
	18: ["احجار سلطان اشجار اموال", "قطمير فقراء صلوات سبحان", "فئتان تذكرة مهيمن فعدلك", "فتحنا تضليل عليكم يومئذ", "قائلون ينفعكم اسمعيل مستقيم", "يسئلون يفعلون تجعلون تسبقون", "ابراهيم نجعلهما للمتقين للعلمين", "فتستجيبون ليستخلفنكم"]}
## Written otherwise than in the alphabet: whose letter it is, and whether it takes the hand of the next one.
const OTHER := {"أ": [29, false], "إ": [29, false], "ؤ": [29, false], "ئ": [29, true], "ة": [3, false], "ى": [28, true]}
## Names of Allah and of His prophets: never broken, never with a letter missing or wrong, never put together by the child.
const HOLY := ["الله", "لله", "محمد", "ابراهيم", "اسمعيل"]
const NAMES_OF_ALLAH := ["سميع", "لطيف", "حميد", "عليم", "عزيز", "مهيمن"]
var _passed := 0
var _failed := 0


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _ready() -> void:
	_letters()
	_forms()
	_murakkab()
	_names()
	print("audit_arabic: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _save(file: String, rows: Array[String]) -> void:
	if OS.has_environment("AA_OUT"):
		FileAccess.open(OS.get_environment("AA_OUT").path_join(file), FileAccess.WRITE).store_string("\uFEFF" + "\n".join(rows) + "\n")


## Whose letter this sign is: 1 .. 29, and does it reach to the left?
func _whose(sign: String) -> Array:
	if OTHER.has(sign):
		return OTHER[sign]
	for i in ALPHABET.size():
		if ALPHABET[i][0] == sign:
			return [i + 1, ALPHABET[i][4]]
	return [0, false]


func _letters() -> void:
	var rows: Array[String] = ["number,id,letter,name_in_game,dots_above,dots_below,joins_the_next,recording_seconds,first_level"]
	var all: Array = ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary])
	check(all.size() == 29, "29 letters", all.size())
	var heard := {}
	for i in 29:
		var id := str(all[i]["id"])
		check(id.begins_with("%02d_" % (i + 1)), "%s stands at its number" % id)
		check(str(all[i]["letter"]) == ALPHABET[i][0], "%s is %s" % [id, ALPHABET[i][0]], all[i]["letter"])
		check(ListenManager.is_connector(id) == ALPHABET[i][4] or i == 28, "%s: does it reach to the next one?" % id)
		var stream: AudioStream = ListenManager.call("_get_letter_stream", id)
		check(stream != null and stream.get_length() > 0.25 and stream.get_length() < 4.0, "%s has a recording of a sensible length" % id, stream.get_length() if stream else 0)
		if stream:
			var bytes := FileAccess.get_md5(stream.resource_path)
			check(not heard.has(bytes) or bytes.is_empty(), "%s: no other letter has the same recording" % id, heard.get(bytes, ""))
			heard[bytes] = id
		var first := ""
		for entry: Dictionary in Curriculum.STAGE1:
			if first.is_empty() and (entry["new"] as Array).has(id):
				first = str(entry["id"])
		check(not first.is_empty(), "%s is taught in stage 1" % id)
		rows.append("%d,%s,%s,%s,%d,%d,%s,%.2f,%s" % [i + 1, id, all[i]["letter"], all[i]["bangla"], ALPHABET[i][2], ALPHABET[i][3], ALPHABET[i][4], stream.get_length() if stream else 0.0, first])
	_save("letters_29.csv", rows)
	# the dots as the games of dots know them: letters of one body and how they differ
	var shapes: Dictionary = (load("res://scripts/learning/activities/letter_dots.gd") as GDScript).get_script_constant_map()["SHAPES"]
	for id: String in shapes:
		var i := int(id.left(2)) - 1
		check(str(shapes[id]).contains(str(ALPHABET[i][2] + ALPHABET[i][3])) or ALPHABET[i][2] + ALPHABET[i][3] == 0, "%s: %d dots in the games of dots" % [id, ALPHABET[i][2] + ALPHABET[i][3]], shapes[id])


func _forms() -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	for i in 28:
		var id := str(ListenManager.get_all_letters()[i]["id"])
		var forms := ListenManager.real_forms(id)
		check(forms.size() == (3 if ALPHABET[i][4] else 1), "%s has %d joined shapes" % [id, 3 if ALPHABET[i][4] else 1], forms)
		var faces := {ALPHABET[i][0]: true}
		for form in forms:
			var text := str(ListenManager.get_letter(ListenManager.form_item(id, form)).get("letter", ""))
			check(text.contains(ALPHABET[i][0]), "%s %s is written with its own letter" % [id, form], text)
			check(not faces.has(text), "%s %s is another shape than the others" % [id, form], text)
			check(text.begins_with(ALPHABET[i][0]) == (form == "initial"), "%s %s: the arm is on the right side" % [id, form], text.to_utf8_buffer().hex_encode())
			check((form == "final") == (text.ends_with(ALPHABET[i][0])), "%s %s: ends as it should" % [id, form], text)
			faces[text] = true
		for sign in str(ALPHABET[i][0]):
			check(font.has_char(sign.unicode_at(0)), "the font has %s" % sign)


func _murakkab() -> void:
	var rows: Array[String] = ["id,page,row,place,written,read_from_scan,letters,number_of_letters,does_not_join_after,level,never_broken"]
	var spots: Array[String] = ["id,written,place,letter,shape,joins_next,questions_that_can_ask_it"]
	var all := Murakkab.all()
	var k := 0
	var places := 0
	for page: int in SCAN:
		for r in SCAN[page].size():
			var line: PackedStringArray = SCAN[page][r].split(" ")
			for c in line.size():
				var id: String = "mk_%d_%d_%d" % [page, r + 1, c + 1]
				check(k < all.size() and all.has(id), "%s is there" % id)
				k += 1
				check(Murakkab.text(id) == line[c], "%s is written as in the book: %s" % [id, line[c]], Murakkab.text(id))
				var letters := Murakkab.letters(id)
				check(letters.size() == line[c].length(), "%s has %d letters" % [id, line[c].length()], letters.size())
				var gaps: Array[int] = []
				for i in line[c].length():
					var whose := _whose(line[c][i])
					places += 1
					check(i < letters.size() and int(letters[i].left(2)) == whose[0], "%s, place %d is letter %d" % [id, i + 1, whose[0]], letters[i] if i < letters.size() else "")
					if i < line[c].length() - 1 and (not whose[1] or line[c][i + 1] == "ء"):
						gaps.append(i)
					spots.append("%s,%s,%d,%s,%s,%s,%s" % [id, line[c], i + 1, line[c][i], ["alone", "initial", "medial", "final"][_shape(line[c], i)], whose[1] and i < line[c].length() - 1, "only whole" if MkGame.CLEAN.has(id) else "place / missing / wrong"])
				check(Murakkab.gaps(id) == gaps, "%s: where no hand is taken" % id, [Murakkab.gaps(id), gaps])
				var level := ""
				for entry: Dictionary in Curriculum.STAGE3:
					if level.is_empty() and (entry["new"] as Array).has(id):
						level = str(entry["id"])
				check(not level.is_empty(), "%s is taught in a level" % id)
				rows.append("%s,%d,%d,%d,%s,%s,%s,%d,%s,%s,%s" % [id, page, r + 1, c + 1, Murakkab.text(id), line[c], " ".join(letters), letters.size(), " ".join(gaps.map(func(g: int) -> String: return str(g + 1))), level, MkGame.CLEAN.has(id)])
	check(k == 162 and all.size() == 162, "162 murakkab", [k, all.size()])
	check(places == 543, "543 letters in them", places)
	_save("murakkab_162.csv", rows)
	_save("positions_543.csv", spots)


func _shape(text: String, i: int) -> int:
	var before: bool = i > 0 and _whose(text[i - 1])[1] and text[i] != "ء"
	var after: bool = i < text.length() - 1 and _whose(text[i])[1] and text[i + 1] != "ء"
	return 2 if before and after else (3 if before else (1 if after else 0))


## The names: in no question that breaks, hides, spoils or lets build; asked thousands of times.
func _names() -> void:
	var holy: Array = Murakkab.all().filter(func(id: String) -> bool: return Murakkab.text(id) in HOLY + NAMES_OF_ALLAH)
	check(holy.size() == HOLY.size() + NAMES_OF_ALLAH.size(), "all eleven names are in the book", holy.size())
	for id: String in holy:
		check(MkGame.CLEAN.has(id), "%s (%s) is kept whole in the questions" % [id, Murakkab.text(id)])
		if Murakkab.text(id) in ["الله", "لله"] + NAMES_OF_ALLAH:
			check(MkWord.WHOLE.has(id), "%s (%s) is never drawn in pieces" % [id, Murakkab.text(id)])
	for entry: Dictionary in Curriculum.STAGE3:
		for step: String in entry.get("set", {}):
			var told: Dictionary = entry["set"][step]
			var path := str(preload("res://scripts/learning/mission_screen.gd").ACTIVITIES.get(step, ""))
			var builds := false
			var makes := false             # (MkMake leaves a name of Allah whole: its letters only shine, see `_whole`)
			var script: Script = load(path) if not path.is_empty() else null
			while script:
				builds = builds or script.resource_path.get_file() in ["mk_fault.gd", "mk_groups.gd", "mk_wagons.gd"]
				makes = makes or script.resource_path.get_file() == "mk_make.gd"
				script = script.get_base_script()
			if builds and told.get("items") is Array:
				for id: String in told["items"]:
					check(not holy.has(id), "%s %s: a name is neither taken apart nor spoiled" % [entry["id"], step], id)
			if makes and told.get("items") is Array:
				for id: String in told["items"]:
					if Murakkab.text(id) in ["الله", "لله"] + NAMES_OF_ALLAH:
						check(MkWord.WHOLE.has(id), "%s %s: a name of Allah stands there whole" % [entry["id"], step], id)
					elif holy.has(id):
						print("NOTE for a scholar: in %s %s the child sets the letters of %s in their order, on a clean leaf" % [entry["id"], step, Murakkab.text(id)])
