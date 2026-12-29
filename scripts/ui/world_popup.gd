extends "res://scripts/ui/kit/popup.gd"
## WorldPopup - one World of গেমের যাত্রা in full: what it teaches, its lesson and pages in the Qaida,
## its missions and games, how far the child is, and what comes next. It only tells; it opens
## nothing.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")

var _id: String = ""
var _journey: Control


func show_world(journey: Control, id: String) -> Control:
	_journey = journey
	_id = id
	name = "WorldPopup"
	box = Vector2(1240, 740)
	title = str(Curriculum.world(id).get("name", ""))
	return self


func _fill() -> void:
	var info := Curriculum.world(_id)
	var status: Array = _journey.call("_status", _id)
	panel.add_child(_journey.call("world_picture", _id, Vector2(500, 300), Vector2(50, 78)))
	var tag := Kit.badge(str(status[0]), 32)
	(tag.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = status[2]
	tag.position = Vector2(66, 60)
	panel.add_child(tag)
	var rows: Array = [["কী শেখে", str(info.get("topic", ""))]]
	var lesson: Dictionary = _journey.call("_lesson_of", _id)
	if not lesson.is_empty():
		rows.append(["কায়দা", Lang.f("সবক %s, পাতা %s", [KidUI.bn(int(lesson["num"])), _journey.call("_bn_text", str(lesson["pages"]))])])
	var missions := Curriculum.missions_of(_id)
	var made := str(info.get("status", "")) == Curriculum.STATUS_PLAYABLE and not missions.is_empty()
	if made:
		rows.append(["অভিযান", Lang.f("%sটার মধ্যে %sটা শেষ", [KidUI.bn(missions.size()), KidUI.bn(Journey.done_count(_id))])])
	else:
		rows.append(["অবস্থা", "এই রাজ্য এখনো তৈরি হচ্ছে।"])
	if str(status[3]) == "closed":
		rows.append(["অবস্থা", str(status[1])])
	var y := 78.0
	for row: Array in rows:
		panel.add_child(_journey.call("line", str(row[0]), 28, Rect2(590, y, 600, 40), Color("8A5A10")))
		var text := _journey.call("line", str(row[1]), 34, Rect2(590, y + 34.0, 600, 62), Kit.INK, true, true) as Label
		text.name = "Fact"
		panel.add_child(text)
		y += 104.0
	var games: Array = _journey.call("_games_of", missions) if made else []
	if not games.is_empty():
		panel.add_child(_journey.call("line", "খেলা", 28, Rect2(50, 404, 300, 40), Color("8A5A10")))
		var text := _journey.call("line", ", ".join(games.map(func(one: Variant) -> String: return Lang.t(str(one)))), 30, Rect2(50, 440, 1140, 130), Kit.INK, true, true) as Label
		text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		text.name = "Games"
		panel.add_child(text)
	var next := Journey.next_mission_id(_id) if made else ""
	var after := Curriculum.WORLDS.find_custom(func(w: Dictionary) -> bool: return str(w["id"]) == _id) + 1
	var line := Lang.f("এর পরে: %s", str(Curriculum.WORLDS[after]["name"])) if after < Curriculum.WORLDS.size() else "এটাই কায়দার শেষ সবক।"
	if not next.is_empty() and Journey.world_unlocked(_id):
		line = Lang.f("পরের অভিযান: %s   ·   %s", [str(Curriculum.mission(next).get("title", "")), line])
	var foot := _journey.call("line", line, 32, Rect2(50, 616, 1140, 60), Color("1E7D3A"), false) as Label
	foot.name = "Next"
	panel.add_child(foot)
