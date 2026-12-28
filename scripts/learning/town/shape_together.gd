extends "res://scripts/learning/town/shape_game.gd"
## একসঙ্গে শিখি (2.23) - a great table on the board has gaps. One after the other the pupils bring a tablet, and the child as their teacher sets it where it belongs: whose row,
## and which place. When a row is full a flower opens beside it.

const BOARD := preload("res://assets/premium/ui/play/T_TownSchoolboard.webp")
const FLOWER := preload("res://assets/premium/ui/rewards/R_flower.png")
const PALS := [preload("res://assets/premium/ui/play/T_TownPalA.webp"), preload("res://assets/premium/ui/play/T_TownPalB.webp"), preload("res://assets/premium/ui/play/T_TownPalC.webp"), preload("res://assets/premium/ui/play/T_TownPalF.webp")]
const COLUMN := {"isolated": 1130.0, "initial": 950.0, "medial": 770.0, "final": 590.0}
const ROW_Y := 322.0
const ROW := 118.0

var _rows: Array = []                  # the three letters
var _cells := {}                       # item: Tile
var _asked: Array[String] = []
var _card: Tile
var _pal: Tile
var _t := 0.0


func _ready() -> void:
	game_title = "একসঙ্গে শিখি"
	super._ready()
	var some := letters.filter(func(l: String) -> bool: return ListenManager.is_connector(l) and l != "29_hamza")
	some.shuffle()
	var weak := func(l: String) -> float: return Mastery.score(ListenManager.form_item(l, "initial")) + Mastery.score(ListenManager.form_item(l, "medial")) + Mastery.score(ListenManager.form_item(l, "final"))
	some.sort_custom(func(a: String, b: String) -> bool: return weak.call(a) < weak.call(b))
	_rows = some.slice(0, 3)
	for r in 3:
		var forms := ["initial", "medial", "final"]
		forms.shuffle()
		for form: String in ["isolated", "initial", "medial", "final"]:
			var item := ListenManager.form_item(_rows[r], form)
			var gap := form in forms.slice(0, 2)
			var cell := new_tile("" if gap else item, Vector2(COLUMN[form], ROW_Y + ROW * r), 108.0)
			cell.set_meta("item", item)
			if gap:
				cell.modulate = Color(1, 1, 1, 0.55)
				_asked.append(item)
			else:
				cell.still = true
			cell.pressed.connect(_lay.bind(cell))
			_cells[item] = cell
	_asked.shuffle()
	rounds_total = _asked.size()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	add_picture(BOARD, Rect2(400, 204, 920, 452))


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_retask("ফলকটা ঠিক ঘরে বসাও")
	if is_instance_valid(_pal):
		_pal.queue_free()
	_pal = Tile.new().setup(PALS[(_round - 1) % 4], Vector2(160, 230))
	_pal.still = true
	_pal.put(Vector2(1500, 776))
	board.add_child(_pal)
	_card = new_tile(str(question["correct"]), Vector2(1330, 776), 132.0)
	_card.carries = true
	_card.dropped.connect(func(at: Vector2) -> void:
		for item: String in _cells:
			if Rect2((_cells[item] as Tile).position, (_cells[item] as Tile).size).grow(8.0).has_point(at):
				_lay(_cells[item])
				return
		_card.go_home())
	var come := create_tween().set_parallel()
	come.tween_property(_pal, "position:x", 900.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_card.home = Vector2(830, 776) - _card.size * 0.5
	come.tween_property(_card, "position", _card.home, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _ask_again() -> void:
	ask("sh_together" if _round == 1 and not _round_missed else "sh_together_more", "", 3.2)


func _lay(cell: Tile) -> void:
	if _busy or _round_locked or cell.letter != null or _card == null:
		return
	var item := str(_current["correct"])
	var there := str(cell.get_meta("item"))
	if there != item:
		var same_row := ListenManager.base_id(there) == ListenManager.base_id(item)
		mark(item, false, there, "place" if same_row else "name")
		_card.go_home()
		_card.shake()
		if not same_row:
			name_it(item)
		_doel.call("say", "sh_look_arm" if same_row else "sh_look_dots", "", 2.6)
		return
	_round_locked = true
	mark(item, true)
	name_it(item)
	_doel.call("hide_help")
	var card := _card
	_card = null
	card.still = true
	var go := create_tween()
	go.tween_property(card, "position", cell.middle() - card.size * 0.5, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		card.queue_free()
		cell.modulate = Color.WHITE
		letter_on(cell, item)
		cell.still = true
		cell.hop()
		_pal.hop()
		AudioManager.play_impact()
		joy(cell.middle())
		var r := _rows.find(ListenManager.base_id(item))
		var full: bool = ["initial", "medial", "final"].all(func(f: String) -> bool: return (_cells[ListenManager.form_item(_rows[r], f)] as Tile).letter != null)
		if full:                               # a flower opens at both ends of the row
			for x: float in [470.0, 1246.0]:
				var flower := add_picture(FLOWER, Rect2(x - 48, ROW_Y + ROW * r - 48, 96, 96))
				flower.pivot_offset = Vector2(48, 48)
				flower.scale = Vector2.ZERO
				create_tween().tween_property(flower, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	var last := _round == rounds_total
	go.tween_interval(1.3)
	if last:
		go.tween_callback(func() -> void: _doel.call("say", "sh_together_done", "", 3.0))
		go.tween_interval(3.0)
	go.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	return _cells.get(item, null)


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _card == null:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_cells[str(_current["correct"])] as Tile).middle(), Vector2.ZERO]
