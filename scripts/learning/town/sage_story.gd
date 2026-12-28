extends "res://scripts/learning/town/book_scene.gd"
## মনীষীর কথা - true pieces about al-Khwarizmi, told by the old bookseller in the great library. He himself is never shown: we have not
## seen him, and little is known of his life. Shown are books, numbers, the sky, water ways. Every sentence rests on the source
## named in docs/stages/STAGE-02.md; nothing is made up around it.

## part -> [[line, what is seen on the book], ...]
const PARTS := {
	"who": [["sage_who_1", ""], ["sage_who_2", "numbers"], ["sage_who_3", ""], ["sage_who_4", "book"]],
	"count": [["sage_count_1", ""], ["sage_count_2", "numbers"], ["sage_count_3", "book"]],
	"jabr": [["sage_jabr_1", "book"], ["sage_jabr_2", ""], ["sage_jabr_3", ""]],
	"land": [["sage_land_1", ""], ["sage_land_2", "field"], ["sage_land_3", ""]],
	"sky": [["sage_sky_1", ""], ["sage_sky_2", "star"], ["sage_sky_3", ""]],
	"map": [["sage_map_1", "book"], ["sage_map_2", ""], ["sage_map_3", ""]],
	"place": [["sage_place_1", "place"], ["sage_place_2", "place"], ["sage_place_3", ""]],
	"name": [["sage_name_1", ""], ["sage_name_2", "numbers"], ["sage_name_3", ""]],
	"use": [["sage_use_1", "book"], ["sage_use_2", ""]],
	"baghdad": [["sage_bag_1", ""], ["sage_bag_2", "book"], ["sage_bag_3", ""]],
}
const TELLER := Vector3(3.2, 0.0, 0.8)

var part: String = "who"


func _build() -> void:
	area = "library" if part != "sky" else "stars"
	super()
	place.hero.position = Vector3(-2.6, 0.0, 2.6)
	place.hero.rotation.y = 0.9
	place.doel.position = Vector3(-1.2, 0.0, 3.4)
	place.doel.rotation.y = 0.0


func _play() -> void:
	_doel.set("show_bird", false)
	var views := [[Vector3(0.0, 5.4, 15.0), Vector3(0.0, 3.0, -2.0), 40.0], [Vector3(1.6, 3.4, 10.4), Vector3(3.6, 1.8, -1.0), 36.0], [Vector3(-1.2, 3.8, 11.4), Vector3(0.6, 2.6, -4.0), 38.0]]
	stage.call("look", views[0][0], views[0][1], views[0][2])
	await through_the_book(true)
	var i := 0
	for one: Array in PARTS[part]:
		if _over:
			return
		_look(stage, views[i % 3], views[(i + 1) % 3], 6.0)
		_show(one[1])
		await _tell("বই চাচা", one[0], 6.2)
		i += 1
	_hush_teller()
	place.call("cheer", "Celebrate", 1.4)
	await _wait(0.6)
	if _over:
		return
	await through_the_book(false)
	_end(finished)


## What the great book shows while he tells.
func _show(what: String) -> void:
	if what.is_empty():
		if book.visible:
			var shut := create_tween()
			shut.tween_property(book, "modulate:a", 0.0, 0.3)
			shut.tween_callback(func() -> void: book.visible = false)
		return
	for one in book.get_children().slice(1):
		one.queue_free()
	book.modulate.a = 1.0
	book.scale = Vector2.ONE * 0.72
	book.position = Vector2(0, -110)
	book.visible = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	match what:
		"numbers":
			for k in 6:
				_word(["১", "২", "৩", "৪", "৫", "৬"][k], 150, Vector2([430, 640, 960, 1170, 530, 1070][k], [400, 400, 400, 400, 600, 600][k]), Kit.GREEN)
		"star":
			for at: Vector2 in [Vector2(430, 340), Vector2(560, 520), Vector2(1000, 330), Vector2(1130, 520)]:
				book.add_child(Kit.pic("star", Vector2(150, 150), at))
		"place":
			_word("১", 170, Vector2(1150, 480), Kit.GREEN)
			_word("১০", 170, Vector2(500, 480), Kit.GREEN)
		"field":                       # a field, a rope laid along it, and the parts it is shared in
			var land := Control.new()
			land.mouse_filter = Control.MOUSE_FILTER_IGNORE
			book.add_child(land)
			var f := [0.0]
			land.draw.connect(func() -> void:
				var at := Rect2(400, 300, 800, 420)
				land.draw_rect(at, Color("8FC255"))
				for i in 4:
					for k in 5:
						for j in 5:
							var p := at.position + Vector2(200.0 * i + 24.0 + 38.0 * j, 50.0 + 80.0 * k)
							land.draw_line(p, p + Vector2(0, -16), Color("4E8A2F"), 5.0)
				var shown := float(f[0])
				for i in range(1, 4):
					if shown > 0.5 + 0.1 * i:
						land.draw_line(at.position + Vector2(200.0 * i, 0), at.position + Vector2(200.0 * i, 420), Color("6B4423"), 9.0)
				var far := minf(1.0, shown * 2.0)
				land.draw_line(at.position + Vector2(0, 452), at.position + Vector2(800.0 * far, 452), Color("C98A3C"), 12.0, true)
				for i in 9:
					if far >= i / 8.0:
						land.draw_circle(at.position + Vector2(100.0 * i, 452), 11.0, Color("8A4A10"), true, -1.0, true)
				for i in 4:
					if shown > 0.62 + 0.1 * i:
						land.draw_circle(at.position + Vector2(100.0 + 200.0 * i, 200), 58.0, Color("FFFBEA"), true, -1.0, true))
			var run := create_tween()
			run.tween_method(func(k: float) -> void:
				f[0] = k
				land.queue_redraw(), 0.0, 1.0, 4.0)
			for i in 4:
				var word := Kit.label(["১", "২", "৩", "৪"][i], 74, Kit.GREEN)
				word.position = Vector2(400.0 + 200.0 * i, 436)
				word.size = Vector2(200, 110)
				word.modulate.a = 0.0
				book.add_child(word)
				create_tween().tween_property(word, "modulate:a", 1.0, 0.3).set_delay(2.6 + 0.4 * i)
		"book":
			var pic := Kit.pic("star", Vector2(220, 220), Vector2(490, 400))
			book.add_child(pic)
			_word("বই", 150, Vector2(1080, 500), Kit.GREEN)


func _word(text: String, big: int, at: Vector2, color: Color) -> void:
	var label := Kit.label(text, big, color)
	label.position = at - Vector2(200, 130)
	label.size = Vector2(400, 240)
	book.add_child(label)
