extends Node
## The tools behind the murakkab games by eye (scripts/learning/murakkab/mk_tools.gd), over every murakkab of the book: letters in their order, forms by the rule of the six letters, what the font really joins, fair and
## different wrong answers, no name that is protected in any game.      godot --headless --path . res://tests/murakkab_tools_check.tscn

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const Gallery = preload("res://scripts/learning/murakkab/gallery.gd")
var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL ", what)


func _ready() -> void:
	seed(3)
	var all := Tools.pool(2, 99)
	print("murakkab of the book: %d, to be played with: %d" % [Murakkab.all().size(), all.size()])
	for id: String in Murakkab.CLEAN + MkWord.WHOLE:
		check(not Tools.open_for(id), "%s is protected and may not be played with" % id)
	for name_: String in Tools.KEPT_WHOLE:
		check(not all.any(func(id: String) -> bool: return Murakkab.text(id) == name_), "%s stays whole" % name_)
	check(not all.any(func(id: String) -> bool: return Murakkab.text(id).contains("الله") or Murakkab.text(id).contains("لله")), "the name of Allah is in no game")
	var font: Font = UITheme.font_arabic
	var few := 0
	for id in all:
		var ids := Murakkab.letters(id)
		var written := Murakkab.text(id)
		# order: put together again it is the writing of the book, letter by letter from the right
		check("".join(ids.map(func(one: String) -> String: return Murakkab.sign_of(one))) == written, "%s (%s): its letters in their order make it again" % [id, written])
		# joining: the rule of the six letters
		var forms := Murakkab.forms(id)
		for i in ids.size():
			var before: bool = i > 0 and not Murakkab.OPEN.has(ids[i - 1]) and ids[i] != "29_hamza"
			var after: bool = i < ids.size() - 1 and not Murakkab.OPEN.has(ids[i]) and ids[i + 1] != "29_hamza"
			var want := "medial" if before and after else ("initial" if after else ("final" if before else "isolated"))
			check(forms[i] == want, "%s (%s): letter %d is %s, not %s" % [id, written, i + 1, want, forms[i]])
		# the real font: every letter has a place of its own in the shaped line, one after the other from the right to the left
		var line := TextLine.new()
		line.direction = TextServer.DIRECTION_RTL
		line.add_string(written, font, 120)
		var spans := MkWord.spans(line, ids.size(), written)
		for i in ids.size():
			check(spans[i].y - spans[i].x > 4.0 and (i == 0 or spans[i].x < spans[i - 1].x), "%s (%s): letter %d has its place in the writing" % [id, written, i + 1])
		# wrong answers
		var beside := Tools.beside(id, 2, all)
		var keys := {",".join(Tools.names(id)): true}
		for one in beside:
			keys[",".join(Tools.names(one))] = true
			check(Tools.open_for(one), "%s beside %s may be played with" % [one, id])
		check(beside.size() == 2 and keys.size() == 3, "%s: two others, all three read in another way" % id)
		var as_long := Tools.same_length(id, all)
		if as_long.size() >= 2:
			check(beside.all(func(one: String) -> bool: return Murakkab.letters(one).size() == ids.size()), "%s: the others are as long as it" % id)
		else:
			few += 1
		check(Tools.same_start(id, all).all(func(one: String) -> bool: return Tools.names(one)[0] == Tools.names(id)[0]), "%s: same beginning" % id)
		for k in 6:
			var made := Tools.one_wrong(id)
			var differ := range(ids.size()).filter(func(i: int) -> bool: return made[0][i] != ids[i])
			check(differ == [made[1]] and not Tools.names(id).has(ListenManager.base_id(made[0][made[1]])), "%s: exactly one letter is wrong, and it stands nowhere in it" % id)
			var rows := Tools.Questions.rows(ids, false)
			var seen := {}
			for row: Array in rows:
				seen[Tools.Questions.names(row)] = true
			check(rows.size() == 3 and seen.size() == 3 and rows[0] == Array(ids), "%s: three rows, all different" % id)
			var spot := randi_range(0, ids.size() - 1)
			var three := Tools.Questions.letters_for(ids, spot, false)
			var names := {}
			for one in three:
				names[ListenManager.base_id(one)] = true
			check(three.size() == 3 and names.size() == 3 and three[0] == ids[spot], "%s: three letters, all different" % id)
	for many in [2, 3, 4, 5, 6]:
		for k in 40:
			var cards := Tools.for_cards(many, Tools.pool(2, 3))
			var sorted_ := {}
			for one in cards:
				var letters := Tools.names(one).duplicate()
				letters.sort()
				sorted_[letters] = true
			check(cards.size() == many and sorted_.size() == many, "cards: %d pairs that cannot be mixed up" % many)
	for id: String in Gallery.GAMES:
		check(Gallery.some(id, 6).size() == 6 and Gallery.some(id, 6).all(Tools.open_for), "gallery %s: six murakkab that may be played with" % id)
	print("murakkab as long as no two others: %d" % few)
	print("murakkab_tools_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))
