extends "res://scripts/learning/town/shape_boxes.gd"
## বই সাজাই (2.5) - three bookcases, each with the sign of a letter; on the table lies a book with one of the letter's faces. The child
## carries it into the right case. The cases change places every time, and beside the right letter stand its brothers.

const RACK := preload("res://assets/premium/ui/play/T_TownRack.webp")
const Table = preload("res://scripts/learning/town/shape_table.gd")


func _ready() -> void:
	game_title = "বই সাজাই"
	super._ready()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	pass


func _start_round(question: Dictionary) -> void:
	_busy = false
	clear(_boxes)
	_retask("যার তাক, সেখানে রাখো")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var names: Array[String] = [letter]
	for family: Array in Table.FAMILIES:
		if family.has(letter):
			for other: String in family:
				if other != letter and names.size() < 3 and letters.has(other):
					names.append(other)
	var more := letters.filter(func(l: String) -> bool: return not names.has(l))
	more.shuffle()
	names.append_array(more.slice(0, 3 - names.size()))
	names.shuffle()
	for i in names.size():
		var rack := Tile.new().setup(RACK, Vector2(312, 432))
		rack.put(Vector2(830.0 + (1 - i) * 350.0, 446))
		rack.item = names[i]
		rack.letter = make_letter(letter_text(names[i]), rack.size * Vector2(0.5, 0.146), rack.size * Vector2(0.34, 0.135), Kit.INK)
		rack.add_child(rack.letter)
		rack.pressed.connect(_into.bind(rack))
		board.add_child(rack)
		_boxes.append(rack)
	_tile = Tile.new().setup(Table.COVERS[_round % 4], Vector2(166, 212))
	_tile.put(Vector2(830, 776))
	_tile.item = item
	_tile.letter = make_letter(letter_text(item), _tile.size * Vector2(0.455, 0.555), _tile.size * Vector2(0.56, 0.42), Kit.INK)
	_tile.add_child(_tile.letter)
	_tile.carries = true
	_tile.scale = Vector2.ONE * 0.2
	board.add_child(_tile)
	create_tween().tween_property(_tile, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tile.pressed.connect(func() -> void: _tile.hop())
	_tile.dropped.connect(func(at: Vector2) -> void:
		for box in _boxes:
			if Rect2(box.position, box.size).grow(10.0).has_point(at):
				_into(box)
				return
		_tile.go_home())


func _ask_again() -> void:
	if _round == 1 or _round_missed:
		ask("sh_shelve", "", 3.0)
