extends "res://scripts/learning/stages/scene.gd"
## BookScene - what the told parts of stage 2 share: a quarter of the town, and the great open book over it with the four rooms
## of a letter (the same pictures as in the games, ShapeGame).

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const ShapeGame = preload("res://scripts/learning/town/shape_game.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")

var stage: Control
var place: Node3D
var book: Control
## The letters of the level (told by the mission).
var letters: Array = ["02_ba"]
var area: String = ""


func _build() -> void:
	if area.is_empty():
		area = preload("res://scripts/learning/town/town_plan.gd").area_now()
	stage = _stage()
	place = TownArea.new()
	place.setup(stage, area)
	stage.call("look", Vector3(0.0, 4.6, 14.6), Vector3(-1.0, 1.7, 0.0), 38.0)


## The great book on the board, small and shut away until open_book().
func _more() -> void:
	book = Control.new()
	book.size = KidUI.BASE_SIZE
	book.pivot_offset = Vector2(800, 540)
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.visible = false
	_root.add_child(book)
	var leaf := TextureRect.new()
	leaf.texture = ShapeGame.BOOK
	leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	leaf.position = Vector2(170, 190)
	leaf.size = Vector2(1260, 655)
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(leaf)


func open_book(from: Vector2 = Vector2(420, 560)) -> void:
	book.visible = true
	book.scale = Vector2.ONE * 0.05
	var to := book.position - Vector2(0, 50)   # (room below for what somebody tells)
	_doel.set("avoid_source", _written)
	book.position = from - Vector2(800, 540)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var grow := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property(book, "scale", Vector2.ONE, 0.8)
	grow.tween_property(book, "position", to, 0.8)
	await _wait(0.9)


## Doel's words never lie on a face of a letter.
func _written() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for node in book.get_children():
		if node is Control and node is not TextureRect and (node as Control).visible:
			out.append(Rect2(book.position + (node as Control).position, (node as Control).size))
	return out


## Into the story and out of it again (every tale of a scholar): the old book opens in golden light and one goes in through its
## pages; at the end one comes out and it shuts. Covers the whole picture, so the scene behind may change its view.
func through_the_book(inwards: bool) -> void:
	var veil := Control.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(veil)
	var night := ColorRect.new()
	night.color = Color("123B45")
	night.position = Vector2(-800, -450)
	night.size = Vector2(3200, 1800)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(night)
	var light := ShapeGame.Rays.new()
	light.size = Vector2(1500, 1500)
	light.position = Vector2(800, 450)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(light)
	var shut := Kit.pic("i_book", Vector2(420, 420), Vector2(590, 240))
	shut.texture = preload("res://assets/premium/ui/rewards/R_town_kitab.png")
	var leaf := Kit.pic("i_book", Vector2(1260, 655), Vector2(170, 122))
	leaf.texture = ShapeGame.BOOK
	for one: Control in [shut, leaf]:
		one.pivot_offset = one.size * 0.5
		veil.add_child(one)
	var dust := Control.new()                      # golden grains that rise from the pages
	dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(dust)
	var clock := [0.0]
	dust.draw.connect(func() -> void:
		for k in 40:
			var age := fposmod(float(clock[0]) * 0.55 + k * 0.6180, 1.0)
			var at := Vector2(800.0 + sin(k * 2.4) * (120.0 + 560.0 * age), 520.0 - 460.0 * age + 60.0 * cos(k * 1.7))
			dust.draw_circle(at, 3.0 + 5.0 * absf(sin(k * 1.3 + float(clock[0]) * 3.0)), Color(1.0, 0.86, 0.42, sin(PI * age))))
	var open := func(k: float) -> void:            # 0 shut .. 1 open, 1 .. 2 through the pages
		var o := clampf(k, 0.0, 1.0)
		shut.modulate.a = 1.0 - smoothstep(0.25, 0.5, o)
		leaf.modulate.a = smoothstep(0.25, 0.5, o)
		leaf.scale = Vector2(lerpf(0.25, 0.8, smoothstep(0.2, 1.0, o)), 0.8) * (1.0 + 2.6 * pow(maxf(0.0, k - 1.0), 2.0))
		shut.scale = Vector2(1.0 - 0.6 * o, 1.0) * (0.8 + 0.2 * o)
		light.modulate.a = smoothstep(0.1, 0.7, o)
		veil.modulate.a = 1.0 - smoothstep(1.55, 2.0, k)
	var tick := func(k: float) -> void:
		clock[0] = float(clock[0]) + get_process_delta_time()
		dust.queue_redraw()
		open.call(k)
	open.call(0.0 if inwards else 2.0)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	if inwards:
		go.tween_method(tick, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
		go.tween_method(tick, 1.0, 1.0, 0.7)
		go.tween_method(tick, 1.0, 2.0, 0.9).set_trans(Tween.TRANS_SINE)
	else:
		go.tween_method(tick, 2.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
		go.tween_method(tick, 1.0, 0.0, 0.9).set_trans(Tween.TRANS_SINE)
		go.tween_method(tick, 0.0, 0.0, 0.3)
	go.tween_callback(func() -> void:
		if inwards:
			veil.queue_free())
	await _wait(2.75 if inwards else 1.95)


## A letter as large as `room`, its ink in the middle of `at` (on the book).
func write(text: String, at: Vector2, room: Vector2, color: Color = Kit.INK, most: float = 999.0) -> Label:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard.ink_of(font, text, 100)
	var big := minf(most, maxf(24.0, floorf(100.0 * minf(room.x / maxf(1.0, ink.size.x), room.y / maxf(1.0, ink.size.y)) / 6.0) * 6.0))
	var label := Label.new()
	label.text = text
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", int(big))
	label.add_theme_color_override("font_color", color)
	label.position = at - ink.get_center() * big / 100.0
	label.pivot_offset = ink.get_center() * big / 100.0
	book.add_child(label)
	return label


## One room of the table with its face in it; it springs up.
func room(letter: String, form: String, at: Vector2, box: Vector2) -> Control:
	var node: Control = ShapeGame.Tile.new().setup(ShapeGame.ROOM, box)
	node.set("still", true)
	node.position = at - Vector2(box.x * 0.5, 0.0)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(node)
	var name_label := Kit.label(ShapeGame.ROOM_NAMES[form], int(box.x * 0.155), Kit.GREEN)
	name_label.position = Vector2(0, box.y - 2.0)
	name_label.size = Vector2(box.x, box.x * 0.21)
	node.add_child(name_label)
	var text := str(ListenManager.get_letter(ListenManager.form_item(letter, form)).get("letter", ""))
	var face := write(text, Vector2.ZERO, box * Vector2(0.62, 0.40))
	face.reparent(node, false)
	face.position += box * Vector2(0.5, 0.56) - Vector2.ZERO
	node.call("hop")
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	return node
