extends "res://scripts/learning/town/book_scene.gd"
## মাঝপথের উৎসব (2.12) - half of the town is done. The child's own book opens: a picture for each of the twelve levels, as they were won. Then the sun goes
## down over the garden, the lamps are lit, and the inventor calls to the tower of the stars.

const Rewards = preload("res://scripts/learning/rewards.gd")


func _build() -> void:
	area = "garden"
	super()
	place.hero.position = Vector3(-2.6, 0.0, 4.4)
	place.hero.rotation.y = 0.3
	place.doel.position = Vector3(-1.2, 0.0, 5.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	await _say("t12_half", 4.0)
	await open_book(Vector2(800, 760))
	for i in 12:
		if _over:
			return
		var thing: Array = Rewards.DEFS["c_s2_l%02d" % (i + 1)]
		var at := Vector2([1250.0, 1075.0, 900.0, 700.0, 525.0, 350.0][i % 6], 350.0 + 290.0 * (i / 6))
		var picture := TextureRect.new()
		picture.texture = load("res://assets/premium/ui/rewards/R_%s.png" % thing[3])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.size = Vector2(150, 150)
		picture.position = at - picture.size * 0.5
		picture.pivot_offset = picture.size * 0.5
		picture.scale = Vector2.ONE * 0.2
		book.add_child(picture)
		create_tween().tween_property(picture, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var word := Kit.label(str(thing[1]), 22, Kit.GREEN)
		word.position = at + Vector2(-88, 80)
		word.size = Vector2(176, 40)
		book.add_child(word)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		await _wait(0.55)
	await _say("t12_pages", 3.6)
	create_tween().tween_property(book, "modulate:a", 0.0, 0.5)
	create_tween().tween_method(func(f: float) -> void: stage.call("set_mood", "evening", f), 0.0, 0.12, 2.6)
	_look(stage, [Vector3(0.0, 4.6, 14.6), Vector3(-1.0, 1.7, 0.0), 38.0], [Vector3(1.0, 5.2, 13.6), Vector3(1.4, 4.0, -8.0), 40.0], 3.0)
	await _wait(1.2)
	for at: Vector3 in [Vector3(4.0, 2.4, -2.0), Vector3(-5.0, 2.4, -3.0), Vector3(8.0, 3.4, -3.6), Vector3(0.0, 3.0, -9.0)]:
		place.add_glow(at, Vector2(2.6, 2.6), Color("FFC65A"), false, null, 0.8)
	await _tell("আবিষ্কারক চাচা", "t12_night", 5.0)
	_hush_teller()
	_end(finished)
