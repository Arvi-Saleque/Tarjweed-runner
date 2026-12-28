extends "res://scripts/learning/town/book_scene.gd"
## Faces that need a word of their own, laid out as in the book's table; each is touched once and says its name.
##   "hamza"  (2.16; Qaida page 12) hamza alone, and on its seats: over alif, over waw, over the tooth of ya
##   "ya"     (2.15; the note under page 12) ya alone and at the end, with its dots and without them

const FACES := {
	"hamza": [["ء", 1200.0, 480.0, "একা"], ["أ", 1010.0, 400.0, "শুরুতে"], ["ئـ", 1010.0, 610.0, "শুরুতে"], ["ـئـ", 680.0, 480.0, "মাঝে"], ["ـأ", 480.0, 350.0, "শেষে"], ["ـؤ", 480.0, 530.0, "শেষে"], ["ـئ", 480.0, 710.0, "শেষে"]],
	"ya": [["ي", 1130.0, 380.0, "একা"], ["ى", 1130.0, 640.0, "একা"], ["ـي", 500.0, 380.0, "শেষে"], ["ـى", 500.0, 640.0, "শেষে"]],
}
const NAMES := {"hamza": "29_hamza", "ya": "28_ya"}

var what: String = "hamza"
var _tiles: Array[Control] = []
var _seen: Array[int] = []


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 280))
	_doel.set("bubble_offset", Vector2(-260, -180))
	_doel.call("set_bubble_width", 520.0)
	place.hero.position = Vector3(-5.6, 0.0, 4.4)
	place.doel.position = Vector3(5.6, 0.0, 4.4)
	place.doel.rotation.y = PI
	await open_book(Vector2(800, 700))
	var box := 164.0 if what == "hamza" else 210.0
	for one: Array in FACES[what]:
		var tile: Control = ShapeGame.Tile.new().setup(ShapeGame.TILE, Vector2(box, box))
		tile.position = Vector2(one[1], one[2]) - Vector2(box, box) * 0.5
		tile.mouse_filter = Control.MOUSE_FILTER_STOP
		book.add_child(tile)
		var face := write(one[0], Vector2.ZERO, Vector2(box, box) * Vector2(0.58, 0.58))
		face.reparent(tile, false)
		face.position += Vector2(box, box) * 0.5
		var i := _tiles.size()
		tile.connect("pressed", _touch_face.bind(i))
		tile.call("hop")
		_tiles.append(tile)
		await _wait(0.16)
	_doel.call("say", "face_%s_1" % what, "", 5.0)
	while _seen.size() < _tiles.size() and not _over:
		await _wait(0.2)
	await _wait(1.4)
	place.call("cheer", "Celebrate", 1.4)
	await _say("face_%s_2" % what, 5.4)
	_end(finished)


func _touch_face(i: int) -> void:
	if _over:
		return
	if not _seen.has(i):
		_seen.append(i)
	(_tiles[i].get("picture") as Control).modulate = Color(1.0, 0.92, 0.62)
	_tiles[i].call("hop")
	ListenManager.play_letter_sound(NAMES[what])
	if what == "hamza":                    # the hamza itself glows for a moment, its seat does not
		var box := _tiles[i].size
		var spot: Array = preload("res://scripts/learning/town/shape_seat.gd").hamza_in(FACES[what][i][0], box * 0.5, box * 0.58)
		var halo := Control.new()
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		halo.draw.connect(func() -> void:
			halo.draw_circle(spot[0], spot[1], Color(1.0, 0.78, 0.2, 0.45), true, -1.0, true)
			halo.draw_arc(spot[0], spot[1], 0.0, TAU, 40, Color(0.93, 0.60, 0.10, 0.95), 5.0, true))
		_tiles[i].add_child(halo)
		create_tween().tween_property(halo, "modulate:a", 0.0, 0.8).set_delay(2.4).finished.connect(halo.queue_free)


func right_move() -> Array:
	for i in _tiles.size():
		if not _seen.has(i) and _tiles.size() == (FACES[what] as Array).size():
			return ["tap", _tiles[i].position + _tiles[i].size * 0.5, Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]


var board: Control:
	get:
		return book
