extends "res://scripts/learning/town/book_scene.gd"
## স্মৃতির অ্যালবাম (2.24) - what the child did in the town, two pictures on every opening of its own book; its own seal, its own sky and its own book are among them as it made
## them. About half a minute, and » passes it.

const Seal = preload("res://scripts/learning/town/shape_seal.gd")
const OwnSky = preload("res://scripts/learning/town/shape_sky.gd")
const MyBook = preload("res://scripts/learning/town/shape_mybook.gd")
## [keepsake, words, the place where it was (a little scene of it, T_Memory...)]
const PAGES := [["town_boat", "নৌকায় নগরীতে এলাম", "port"], ["town_kitab", "রহস্যময় বই পেলাম", "market"], ["dot_box", "তিন ভাইয়ের বাক্স খুললাম", "market"], ["sail", "হারানো পাল খুঁজে আনলাম", "port"], ["town_qalam", "কালি মুছে লেখা বাঁচালাম", "market"], ["town_door", "বড় দরজাটা জোড়া দিলাম", "crafts"],
	["pot", "নিজের হাতে পাত্র গড়লাম", "pottery"], ["*seal", "নিজের সিলমোহর বানালাম", "sealery"], ["town_wheel", "বাগানে পানি ফিরিয়ে আনলাম", "garden"], ["town_fountain", "ফোয়ারায় রংধনু উঠল", "garden"], ["*sky", "নিজের আকাশ সাজালাম", ""], ["town_rover", "চাঁদের মডেলে গাড়ি চালালাম", "stars"],
	["town_bluelamp", "গোপন ঘরে আলো জ্বালালাম", "hidden"], ["train", "ছয় বন্ধুকে খুঁজে পেলাম", "library"], ["*book", "নিজের বই বানালাম", "bindery"], ["town_teach", "বন্ধুদের শেখালাম", "feast"]]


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
	_can_touch = true                        # (a touch turns the leaf at once)
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	_touched.connect(func(_at: Vector2) -> void: _turned = true)
	for i in range(0, PAGES.size(), 2):
		if _over:
			return
		var leaf := _leaf()
		_memory(leaf, PAGES[i], 1084.0)
		if not _turned:
			await _look_at_it(1.3)
		if _over:
			return
		_memory(leaf, PAGES[i + 1], 516.0)
		_turned = false
		await _look_at_it(2.2)
		_turned = false
		_turn_away(leaf)
		await _wait(0.32)
	_can_touch = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _over or not is_inside_tree():
		return
	await _last_page()
	if _over or not is_inside_tree():
		return
	await _shut_it()
	_end(finished)


var _turned := false


## Waits, or until the child touches the book.
func _look_at_it(seconds: float) -> void:
	var till := _t + seconds
	while _t < till and not _turned and not _over and is_inside_tree():
		await get_tree().process_frame


func _leaf() -> Control:
	var leaf := Control.new()
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaf.pivot_offset = Vector2(800, 460)
	book.add_child(leaf)
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/rpg_audio/cloth%d.ogg" % [1, 3].pick_random()), 0.1)
	return leaf


## The leaf turns over to the right (as in a book that is read from the right).
func _turn_away(leaf: Control) -> void:
	var go := create_tween().set_parallel()
	go.tween_property(leaf, "scale:x", 0.1, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.tween_property(leaf, "modulate:a", 0.0, 0.3)
	go.chain().tween_callback(leaf.queue_free)


## The last page: whose book it is.
func _last_page() -> void:
	var leaf := _leaf()
	for one: Array in [["আমার", 62, 262.0, 1084.0, Color("B7791F")], ["জ্ঞানের নগরী", 74, 352.0, 1084.0, Kit.GREEN], ["কত কিছু শিখলাম,", 48, 300.0, 516.0, Kit.GREEN], ["কত বন্ধু পেলাম!", 48, 372.0, 516.0, Kit.GREEN]]:
		var line := Kit.label(one[0], one[1], one[4])
		line.position = Vector2(float(one[3]) - 270.0, one[2])
		line.size = Vector2(540, 96)
		leaf.add_child(line)
	for i in 6:                              # the signs of the six quarters
		var sign_ := _picture(load("res://assets/premium/ui/rewards/R_%s.png" % preload("res://scripts/learning/town/last_wheel.gd").FIELDS[i][0]), 104.0)
		sign_.position = Vector2(860.0 + 160.0 * (i % 3), 480.0 + 112.0 * (i / 3)) if i < 3 else Vector2(300.0 + 160.0 * (i % 3), 480.0)
		sign_.pivot_offset = Vector2(52, 52)
		sign_.scale = Vector2.ZERO
		leaf.add_child(sign_)
		create_tween().tween_property(sign_, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2 + 0.12 * i)
	VoiceLines.play_next("fw_book")
	await _heard(3.8)


## The book shuts in the cover the child gave it, its own seal comes on and glows for a moment; then the child takes it along.
func _shut_it() -> void:
	AudioManager.play_impact()
	var gone := create_tween()
	gone.tween_property(book, "scale", Vector2(0.05, 0.92), 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	gone.tween_callback(book.hide)
	await _wait(0.36)
	if _over or not is_inside_tree():
		return
	var rays := ShapeGame.Rays.new()
	rays.size = Vector2(1500, 1500)
	rays.position = Vector2(800, 465)
	rays.scale = Vector2.ZERO
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rays)
	_root.move_child(rays, _doel.get_index())
	var own := MyBook.picture(Vector2(760, 431))
	own.position = Vector2(420, 250)
	own.pivot_offset = Vector2(380, 215)
	own.scale = Vector2(0.05, 1.0)
	_root.add_child(own)
	_root.move_child(own, _doel.get_index())
	create_tween().tween_property(own, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(0.7)
	if _over or not is_inside_tree():
		return
	var wax := _seal(200.0)
	wax.position = Vector2(280, 115)
	wax.pivot_offset = Vector2(100, 100)
	wax.scale = Vector2.ONE * 1.8
	own.add_child(wax)
	var press := create_tween()
	press.tween_property(wax, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	press.tween_property(wax, "modulate", Color(1.5, 1.38, 1.05), 0.5)      # (it glows, and is itself again)
	press.parallel().tween_property(rays, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	press.tween_property(wax, "modulate", Color.WHITE, 0.8)
	AudioManager.play_coin_sound()
	place.call("cheer", "Celebrate", 2.6)
	await _say("t24_seal", 3.4)
	if _over or not is_inside_tree():
		return
	var take := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	take.tween_property(rays, "scale", Vector2.ZERO, 0.4)
	take.tween_property(own, "position", _on_board(stage, place.hero.position + Vector3(0.3, 1.0, 0.4)) - own.pivot_offset, 0.7)
	take.tween_property(own, "scale", Vector2.ONE * 0.16, 0.7)
	await _wait(1.0)


## The child's own seal (2.9), so large.
func _seal(wide: float) -> TextureRect:
	var kept: Variant = SaveManager.get_setting(Seal.KEY, {})
	var item := str((kept as Dictionary).get("item", "18_ain@initial")) if kept is Dictionary else "18_ain@initial"
	var wax := _picture(Seal.PRINTS[clampi(int((kept as Dictionary).get("wax", 0)) if kept is Dictionary else 0, 0, 2)], wide)
	var face := write(str(ListenManager.get_letter(item).get("letter", "")), Vector2.ZERO, Vector2(wide * 0.45, wide * 0.39))
	face.reparent(wax, false)
	face.position += Vector2(wide, wide) * 0.5
	return wax


func _memory(leaf: Control, one: Array, x: float) -> void:
	var shown: Control
	match one[0]:
		"*sky":
			shown = OwnSky.picture(Vector2(440, 183))
		"*book":
			shown = MyBook.picture(Vector2(420, 238))
		"*seal":
			shown = _seal(250.0)
		_:
			shown = _picture(load("res://assets/premium/ui/rewards/R_%s.png" % one[0]), 290.0)
	var where := str(one[2])
	if not where.is_empty():                 # a photograph of the place, a little crooked, and the keepsake stuck on its corner
		var photo := Panel.new()
		photo.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFFFF"), Color("E4D3A8"), 3, 10))
		photo.size = Vector2(486, 288)
		photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var scene_ := _picture(load("res://assets/premium/ui/play/T_Memory%s.webp" % where.capitalize()), 100.0)
		scene_.position = Vector2(13, 13)
		scene_.size = Vector2(460, 258)
		photo.add_child(scene_)
		photo.position = Vector2(x, 400) - photo.size * 0.5
		photo.pivot_offset = photo.size * 0.5
		photo.rotation = 0.025 if x < 800.0 else -0.02
		photo.scale = Vector2.ONE * 0.3
		leaf.add_child(photo)
		create_tween().tween_property(photo, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	shown.position = Vector2(x, 420) - shown.size * 0.5
	if not where.is_empty():
		shown.position = Vector2(x + 165.0, 520) - shown.size * 0.5
	shown.pivot_offset = shown.size * 0.5
	shown.scale = Vector2.ONE * 0.3
	leaf.add_child(shown)
	create_tween().tween_property(shown, "scale", Vector2.ONE * (1.0 if where.is_empty() else 0.56), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
