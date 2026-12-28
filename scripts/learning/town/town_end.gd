extends "res://scripts/learning/town/book_scene.gd"
## জ্ঞানের মহোৎসব (2.24) - the child's own book is full: its pages turn, eight letters on each with all their faces, and the whole feast
## is glad. What is on the pages is what the child has learned, nothing else.

const PAGES := [["02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin"], ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf"],
	["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"]]
const COLUMN := {"isolated": 1236.0, "initial": 1000.0, "medial": 600.0, "final": 364.0}


func _build() -> void:
	area = "feast"
	super()
	place.hero.position = Vector3(-5.15, 0.0, 4.6)
	place.doel.position = Vector3(5.6, 0.0, 4.4)
	place.doel.rotation.y = PI


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1420, 640))
	_doel.set("bubble_offset", Vector2(-330, -530))
	_look(stage, [Vector3(2.4, 5.2, 16.0), Vector3(1.0, 2.2, 0.0), 40.0], [Vector3(0.0, 4.8, 14.0), Vector3(0.0, 1.9, 0.0), 38.0], 4.0)
	await _say("end_1", 4.6)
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
	await _say("end_3", 5.0)
	if _over or not is_inside_tree():
		return
	# The last leaf is full: the book is shut, in the cover the child gave it, and with its own seal.
	for old in book.get_children():
		create_tween().tween_property(old, "modulate:a", 0.0, 0.4)
	var own: Control = preload("res://scripts/learning/town/shape_mybook.gd").picture(Vector2(760, 431))
	var rays := ShapeGame.Rays.new()
	rays.size = Vector2(1500, 1500)
	rays.position = Vector2(800, 465)
	rays.scale = Vector2.ZERO
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rays)
	create_tween().tween_property(rays, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	own.position = Vector2(420, 250)
	own.pivot_offset = Vector2(380, 215)
	own.scale = Vector2(0.1, 1.0)
	_root.add_child(own)
	AudioManager.play_impact()
	create_tween().tween_property(own, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(1.0)
	if _over or not is_inside_tree():
		return
	const Seal := preload("res://scripts/learning/town/shape_seal.gd")
	var kept: Variant = SaveManager.get_setting(Seal.KEY, {})
	var item := str((kept as Dictionary).get("item", "18_ain@initial")) if kept is Dictionary else "18_ain@initial"
	var wax := TextureRect.new()
	wax.texture = Seal.PRINTS[clampi(int((kept as Dictionary).get("wax", 0)) if kept is Dictionary else 0, 0, 2)]
	wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wax.size = Vector2(200, 200)
	wax.position = Vector2(690, 356)
	wax.pivot_offset = Vector2(100, 100)
	wax.scale = Vector2.ONE * 1.8
	_root.add_child(wax)
	var face := write(str(ListenManager.get_letter(item).get("letter", "")), Vector2.ZERO, Vector2(92, 80))
	face.reparent(wax, false)
	face.position += Vector2(100, 100)
	face.modulate.a = 1.0
	create_tween().tween_property(wax, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_coin_sound()
	# It sways in the light, large, so that everybody sees it.
	wax.reparent(own)
	place.call("cheer", "Celebrate", 2.6)
	var sway := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sway.tween_property(own, "scale", Vector2.ONE * 1.12, 0.6)
	for a: float in [0.035, -0.035, 0.0]:
		sway.tween_property(own, "rotation", a, 0.8)
	await _say("t24_seal", 4.0)
	_end(finished)
