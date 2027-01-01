extends "res://scripts/learning/town/book_scene.gd"
## জ্ঞানের মহোৎসব (2.24) - the people of the town come and say thanks; then the child's own book: its pages turn, eight letters on each with all their faces, and the
## whole feast is glad. What is on the pages is what the child has learned, nothing else. (TownAlbum goes on in the same book, and shuts it.)

const PAGES := [["02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin"], ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf"],
	["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"]]
const COLUMN := {"isolated": 1236.0, "initial": 1000.0, "medial": 600.0, "final": 364.0}


## Those who come to say thanks, round the child: [kind, where, looks (degrees)]. The seated children of the feast are there already.
const FRIENDS := [["scribe", Vector3(-1.9, 0, 1.3), 25], ["craftsman", Vector3(-3.1, 0, 2.3), 45], ["boatman", Vector3(-0.5, 0, 0.8), 8], ["elder", Vector3(-3.6, 0, 3.7), 65], ["student_girl", Vector3(3.5, 0, 2.7), -60], ["visitor_child", Vector3(4.3, 0, 1.7), -50]]


func _build() -> void:
	area = "feast"
	super()
	for one: Array in FRIENDS:
		preload("res://scripts/learning/stage/stage_life.gd").add(place.life, [one[0], one[1], "stay", {"face": one[2], "size": 1.42, "clips": ["look", "idle"]}, true])
	place.hero.position = Vector3(0.4, 0.0, 3.4)
	place.hero.rotation.y = 0.0
	place.doel.position = Vector3(1.6, 0.0, 3.9)
	place.doel.rotation.y = PI


## The town thanks the child: all of them first, then the faces from the left to the right, then the child again. They wave and nod one after the other.
func _thanks() -> void:
	const NEAR := [Vector3(0.2, 2.9, 10.6), Vector3(0.2, 1.7, 1.6), 38.0]
	_look(stage, [Vector3(0.6, 4.6, 16.4), Vector3(0.6, 2.4, 0.0), 40.0], NEAR, 2.6)
	var after := 0.5
	for kind: String in ["craftsman", "student_girl", "boatman", "maktab_boy", "visitor_child", "elder", "maktab_girl", "maktab_girl_b"]:
		get_tree().create_timer(after, false).timeout.connect(func() -> void:
			if is_instance_valid(place) and not _over:
				place.act(kind, "maktab_joy" if kind.begins_with("maktab") else ("salam" if kind == "elder" else "wave")))
		after += randf_range(0.25, 0.55)
	Stage3D.play_anim(place.doel, ["Fly"] as Array[String])
	create_tween().tween_method(func(f: float) -> void:            # Doel goes round to everybody
		place.doel.position = Vector3(1.6 - 5.0 * sin(PI * f), 2.7 * sin(PI * f) + 0.25 * sin(PI * 5.0 * f), 3.9 - 4.2 * sin(PI * f))
		place.doel.rotation.y = PI if f < 0.5 else 0.0, 0.0, 1.0, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(1.7)
	place.act("scribe", "talk")
	const LEFT := [Vector3(-1.4, 2.7, 9.8), Vector3(-1.9, 1.6, 1.8), 34.0]
	_look(stage, NEAR, LEFT, 1.8)
	await _caption("বই চাচা", "fw_thanks", 3.4)
	const RIGHT := [Vector3(1.6, 2.7, 9.8), Vector3(2.4, 1.5, 1.6), 35.0]
	_look(stage, LEFT, RIGHT, 1.6)
	for kind: String in ["student_girl", "visitor_child"]:
		place.act(kind, "wave")
	await _caption("ছোট বন্ধুরা", "fw_kids", 2.6)
	_hush_teller()
	if _over or not is_inside_tree():
		return
	stage.call("act", place.hero, "Wave", 2.0)
	_look(stage, RIGHT, [Vector3(0.0, 4.8, 14.0), Vector3(0.0, 1.9, 0.0), 38.0], 2.2)
	await _wait(1.3)
	if _over or not is_inside_tree():
		return
	var way := create_tween()                # to the side: there will be the great book
	var turn := func(to: float) -> void: create_tween().tween_property(place.hero, "rotation:y", place.hero.rotation.y + angle_difference(place.hero.rotation.y, to), 0.25)
	turn.call(-PI * 0.42)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	way.tween_property(place.hero, "position", Vector3(-5.15, 0.0, 4.6), 1.7)
	way.tween_callback(func() -> void:
		Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
		turn.call(0.5))
	place.send_away("elder")                 # (his place is behind the book)
	place.doel.position = Vector3(5.6, 0.0, 4.4)
	place.doel.rotation.y = PI


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1420, 640))
	_doel.set("bubble_offset", Vector2(-330, -530))
	await _thanks()
	if _over or not is_inside_tree():
		return
	await _say("end_1", 3.4)
	await open_book(Vector2(800, 760))
	for page: Array in PAGES:
		if _over:
			return
		for old in book.get_children().slice(1):
			old.queue_free()
		AudioManager.play_ui_sound(AudioManager.ui_open)
		for i in page.size():
			for form: String in COLUMN:
				if form == "isolated" or ListenManager.real_forms(page[i]).has(form):
					var item: String = ListenManager.form_item(page[i], form)
					write(str(ListenManager.get_letter(item).get("letter", "")), Vector2(COLUMN[form], 292.0 + 69.0 * i), Vector2(120, 52), Color("14532D"), 60.0)
		await _wait(3.4)
	place.call("cheer", "Celebrate", 2.6)
	place.sparkle(Vector3(-3.0, 3.0, 2.0), 30)
	place.sparkle(Vector3(3.0, 3.2, 2.0), 30)
	await _say("end_2", 5.0)
	_end(finished)
