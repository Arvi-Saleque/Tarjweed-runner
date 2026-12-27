extends "res://scripts/learning/town/book_scene.gd"
## আমার আবিষ্কারের বই - at the end of a level the letters one has learned go into the child's own book, all four faces of each. What is
## in it is kept ("my_shapes") and will be opened again from the child's shelf.

const COLUMN := {"isolated": 1236.0, "initial": 1000.0, "medial": 600.0, "final": 364.0}


func _build() -> void:
	super()
	stage.call("look", Vector3(0.0, 4.6, 13.0), Vector3(0.0, 1.9, 0.0), 38.0)
	place.hero.position = Vector3(-5.15, 0.0, 4.6)
	place.doel.position = Vector3(5.6, 0.0, 3.6)
	place.doel.rotation.y = PI


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1420, 640))
	_doel.set("bubble_offset", Vector2(-330, -530))
	await _wait(0.4)
	await open_book(Vector2(800, 760))
	_doel.call("say", "town_page_1", "", 3.6)
	await _heard(2.6)
	var rows := letters.size()
	var tall := minf(196.0, 520.0 / rows)
	for i in rows:
		var letter := str(letters[i])
		var y := 505.0 + (i - (rows - 1) * 0.5) * tall
		for form: String in ShapeGame.FORMS:
			if _over:
				return
			if form != "isolated" and not ListenManager.real_forms(letter).has(form):
				continue
			var face := write(str(ListenManager.get_letter(ListenManager.form_item(letter, form)).get("letter", "")), Vector2(COLUMN[form], y), Vector2(170, tall * 0.62), Color("14532D"))
			face.scale = Vector2.ONE * 2.2
			face.modulate.a = 0.0
			var land := create_tween().set_parallel()
			land.tween_property(face, "modulate:a", 1.0, 0.18)
			land.tween_property(face, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			AudioManager.play_impact()
			await _wait(0.42)
		ListenManager.play_letter_sound(letter)
		await _wait(1.2)
	var kept: Array = SaveManager.get_setting("my_shapes", [])
	for letter in letters:
		if not kept.has(letter):
			kept.append(letter)
	SaveManager.set_setting("my_shapes", kept)
	place.call("cheer", "Celebrate", 1.8)
	await _say("town_page_2", 4.2)
	_end(finished)
