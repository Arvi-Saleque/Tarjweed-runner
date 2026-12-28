extends "res://scripts/learning/town/book_scene.gd"
## স্মৃতির অ্যালবাম (2.24) - what the child did in the town, two pictures on every opening of its own book; its own seal, its own sky and its own book are among them as it made
## them. About half a minute, and » passes it.

const Seal = preload("res://scripts/learning/town/shape_seal.gd")
const OwnSky = preload("res://scripts/learning/town/shape_sky.gd")
const MyBook = preload("res://scripts/learning/town/shape_mybook.gd")
const PAGES := [["town_boat", "নৌকায় নগরীতে এলাম"], ["town_kitab", "রহস্যময় বই পেলাম"], ["dot_box", "তিন ভাইয়ের বাক্স খুললাম"], ["sail", "হারানো পাল খুঁজে আনলাম"], ["town_qalam", "কালি মুছে লেখা বাঁচালাম"], ["town_door", "বড় দরজাটা জোড়া দিলাম"],
	["pot", "নিজের হাতে পাত্র গড়লাম"], ["*seal", "নিজের সিলমোহর বানালাম"], ["town_wheel", "বাগানে পানি ফিরিয়ে আনলাম"], ["town_fountain", "ফোয়ারায় রংধনু উঠল"], ["*sky", "নিজের আকাশ সাজালাম"], ["town_rover", "চাঁদের মডেলে গাড়ি চালালাম"],
	["town_bluelamp", "গোপন ঘরে আলো জ্বালালাম"], ["train", "ছয় বন্ধুকে খুঁজে পেলাম"], ["*book", "নিজের বই বানালাম"], ["town_teach", "বন্ধুদের শেখালাম"]]


func _build() -> void:
	area = "feast"
	super()
	place.hero.position = Vector3(-5.4, 0.0, 4.6)
	place.doel.position = Vector3(5.8, 0.0, 4.4)
	place.doel.rotation.y = PI


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -200))
	_doel.call("set_bubble_width", 460.0)
	await _say("t24_album", 3.4)
	await open_book(Vector2(800, 760))
	for i in range(0, PAGES.size(), 2):
		if _over:
			return
		var leaf := Control.new()
		leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		book.add_child(leaf)
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_memory(leaf, PAGES[i], 1084.0)
		await _wait(1.3)
		if _over:
			return
		_memory(leaf, PAGES[i + 1], 516.0)
		await _wait(2.0)
		create_tween().tween_property(leaf, "modulate:a", 0.0, 0.3)
		await _wait(0.32)
		leaf.queue_free()
	place.call("cheer", "Celebrate", 2.0)
	_end(finished)


func _memory(leaf: Control, one: Array, x: float) -> void:
	var shown: Control
	match one[0]:
		"*sky":
			shown = OwnSky.picture(Vector2(440, 183))
		"*book":
			shown = MyBook.picture(Vector2(420, 238))
		"*seal":
			var kept: Variant = SaveManager.get_setting(Seal.KEY, {})
			var item := str((kept as Dictionary).get("item", "18_ain@initial")) if kept is Dictionary else "18_ain@initial"
			shown = _picture(Seal.PRINTS[clampi(int((kept as Dictionary).get("wax", 0)) if kept is Dictionary else 0, 0, 2)], 250.0)
			var face := write(str(ListenManager.get_letter(item).get("letter", "")), Vector2.ZERO, Vector2(112, 98))
			face.reparent(shown, false)
			face.position += Vector2(125, 125)
		_:
			shown = _picture(load("res://assets/premium/ui/rewards/R_%s.png" % one[0]), 290.0)
	shown.position = Vector2(x, 420) - shown.size * 0.5
	shown.pivot_offset = shown.size * 0.5
	shown.scale = Vector2.ONE * 0.3
	leaf.add_child(shown)
	create_tween().tween_property(shown, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var word := Kit.label(str(one[1]), 38, Kit.GREEN)
	word.position = Vector2(x - 260, 618)
	word.size = Vector2(520, 60)
	leaf.add_child(word)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)


func _picture(art: Texture2D, wide: float) -> TextureRect:
	var node := TextureRect.new()
	node.texture = art
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.size = Vector2(wide, wide)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node
