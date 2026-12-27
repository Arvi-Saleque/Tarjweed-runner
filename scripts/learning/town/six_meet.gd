extends "res://scripts/learning/town/book_scene.gd"
## ছয় বন্ধু (2.4; the note under the table of Qaida page 8): ا د ذ ر ز و change only a little. Each is touched once and shows its face alone
## and its face at the end, side by side. (That they give nobody their left hand is told in stage 3, page 16.)

const SIX: Array[String] = ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]

var _tiles: Array[Control] = []
var _shown: Array[int] = []
var _at := -1


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 300))
	_doel.set("bubble_offset", Vector2(-260, -190))
	_doel.call("set_bubble_width", 520.0)
	place.hero.position = Vector3(-5.6, 0.0, 4.4)
	place.doel.position = Vector3(5.6, 0.0, 4.4)
	place.doel.rotation.y = PI
	await open_book(Vector2(800, 700))
	for i in 6:
		var tile: Control = ShapeGame.Tile.new().setup(ShapeGame.TILE, Vector2(178, 178))
		tile.position = Vector2(1170.0 - 280.0 * (i % 3) - (60.0 if i % 3 > 0 else 0.0) - 89.0, 300.0 + 250.0 * (i / 3))
		tile.mouse_filter = Control.MOUSE_FILTER_STOP
		book.add_child(tile)
		_face(tile, SIX[i])
		tile.connect("pressed", _show.bind(i))
		tile.call("hop")
		_tiles.append(tile)
		await _wait(0.16)
	_doel.call("say", "six_1", "", 5.0)
	while _shown.size() < 6 and not _over:
		await _wait(0.2)
	await _wait(1.4)
	place.call("cheer", "Celebrate", 1.4)
	await _say("six_2", 5.0)
	_end(finished)


func _face(tile: Control, item: String) -> void:
	for old in tile.get_children():
		if old is Label:
			old.free()
	var face := write(str(ListenManager.get_letter(item).get("letter", "")), Vector2.ZERO, tile.size * Vector2(0.58, 0.54))
	face.reparent(tile, false)
	face.position += tile.size * 0.5


func _show(i: int) -> void:
	if _over:
		return
	if not _shown.has(i):
		_shown.append(i)
	var tile := _tiles[i]
	ListenManager.play_letter_sound(SIX[i])
	_face(tile, ListenManager.form_item(SIX[i], "final"))
	tile.call("hop")
	(tile.get("picture") as Control).modulate = Color(1.0, 0.92, 0.62)
	await _wait(1.5)
	if is_instance_valid(tile) and not _over:
		_face(tile, SIX[i])


func right_move() -> Array:
	for i in _tiles.size():
		if not _shown.has(i) and _tiles.size() == 6:
			return ["tap", _tiles[i].position + _tiles[i].size * 0.5, Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]


var board: Control:
	get:
		return book
