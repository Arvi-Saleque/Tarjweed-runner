extends "res://scripts/learning/town/book_scene.gd"
## রহস্যময় বই (2.1) - the old bookseller gives the child a book. The child opens it: four faces that look a little alike. Doel
## wonders; the bookseller tells the secret. (He is nobody from history.)

const STALL := Vector3(-6.4, 0.0, 0.6)


func _build() -> void:
	super()
	place.hero.position = Vector3(-3.4, 0.0, 1.9)
	place.hero.rotation.y = -1.15
	place.doel.position = Vector3(-2.2, 0.0, 2.7)
	place.doel.rotation.y = PI


func _play() -> void:
	var wide := [Vector3(0.6, 4.4, 14.0), Vector3(-1.6, 1.8, 0.0), 38.0]
	var near := [Vector3(-2.4, 2.6, 8.6), Vector3(-5.2, 1.65, 0.0), 36.0]
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1010, 560))
	_doel.set("bubble_offset", Vector2(-190, -270))
	_look(stage, wide, near, 3.6)
	await _say("town_gift_1", 3.4)
	place.call("act", "book_elder", "wave")
	await _tell("বই চাচা", "town_gift_2", 4.6)
	_hush_teller()
	_calls = true
	_doel.call("say", "town_gift_3", "", 3.0)
	await _wait_for_touch()
	_calls = false
	if _over:
		return
	await open_book(_on_board(stage, STALL + Vector3(0.9, 1.4, 0.0)))
	var letter := str(letters[0])
	for i in 4:
		if _over:
			return
		room(letter, ShapeGame.FORMS[i], Vector2(1246.0 - [0.0, 270.0, 622.0, 892.0][i], 330.0), Vector2(230, 284))
		ListenManager.play_letter_sound(letter)
		await _wait(1.25)
	_doel.call("set_home", Vector2(800, 330))
	await _say("town_gift_4", 4.4)
	_doel.call("hush")
	await _tell("বই চাচা", "town_gift_5", 5.4)
	_hush_teller()
	place.call("cheer", "Celebrate", 1.6)
	await _say("town_gift_6", 2.4)
	_end(finished)


var _calls := false


func _draw_touch(ci: Control, t: float) -> void:
	if _calls:
		_draw_call(ci, _on_board(stage, STALL + Vector3(0.9, 1.25, 0.0)), t, 46.0)
