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


## A letter as large as `room`, its ink in the middle of `at` (on the book).
func write(text: String, at: Vector2, room: Vector2, color: Color = Kit.INK) -> Label:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard.ink_of(font, text, 100)
	var big := maxf(24.0, floorf(100.0 * minf(room.x / maxf(1.0, ink.size.x), room.y / maxf(1.0, ink.size.y)) / 6.0) * 6.0)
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
