extends "res://scripts/learning/town/book_scene.gd"
## রহস্যময় বই (2.1) - the old bookseller gives the child a book. The child opens it: four faces that look a little alike. Doel
## wonders; the bookseller tells the secret. (He is nobody from history.)

const KITAB := preload("res://assets/premium/ui/rewards/R_town_kitab.png")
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
	# He takes it down from the shelf and lays it before the child.
	place.call("act", "book_elder", "fold")
	var kitab := Kit.pic("i_book", Vector2(150, 150), _on_board(stage, STALL + Vector3(0.1, 2.25, -0.5)) - Vector2(75, 75))
	kitab.texture = KITAB
	kitab.pivot_offset = Vector2(75, 75)
	kitab.scale = Vector2.ONE * 0.45
	_root.add_child(kitab)
	_root.move_child(kitab, 1)
	var down := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	down.tween_property(kitab, "position", _on_board(stage, STALL + Vector3(0.9, 1.45, 0.0)) - Vector2(75, 75), 1.4)
	down.tween_property(kitab, "scale", Vector2.ONE, 1.4)
	await _wait(1.4)
	place.sparkle(STALL + Vector3(0.9, 1.5, 0.3), 16)
	stage.call("act", place.hero, "Think", 1.6)
	_calls = true
	_doel.call("say", "town_gift_3", "", 3.0)
	await _wait_for_touch()
	_calls = false
	if _over:
		return
	_doel.call("hush")
	var gone := create_tween().set_parallel()
	gone.tween_property(kitab, "scale", Vector2.ONE * 2.0, 0.4)
	gone.tween_property(kitab, "modulate:a", 0.0, 0.4)
	await open_book(_on_board(stage, STALL + Vector3(0.9, 1.4, 0.0)))
	# The letter of the book comes up from the pages in a warm light, then goes to its room.
	var letter := str(letters[0])
	var light := ShapeGame.Rays.new()
	light.size = Vector2(900, 900)
	light.position = Vector2(800, 520)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(light)
	var big := write(str(ListenManager.get_letter(letter).get("letter", "")), Vector2(800, 520), Vector2(300, 260))
	big.scale = Vector2.ONE * 0.1
	create_tween().tween_property(big, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	ListenManager.play_letter_sound(letter)
	await _wait(2.0)
	var home := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	home.tween_property(big, "position", big.position + Vector2(446, -40), 0.6)
	home.tween_property(big, "scale", Vector2.ONE * 0.4, 0.6)
	home.tween_property(light, "modulate:a", 0.0, 0.6)
	await _wait(0.6)
	big.queue_free()
	light.queue_free()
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
