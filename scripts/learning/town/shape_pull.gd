extends "res://scripts/learning/town/shape_build.gd"
## গোপন বইয়ের তাক (2.18) - three great books stand on a shelf; the right one is pulled, a gear turns behind it, and after every second one a part of the wall of books slides away:
## behind it stands a hidden table with a map on it.

const COVERS := [preload("res://assets/premium/ui/play/T_TownCoverA.webp"), preload("res://assets/premium/ui/play/T_TownCoverB.webp"), preload("res://assets/premium/ui/play/T_TownCoverC.webp"), preload("res://assets/premium/ui/play/T_TownCoverD.webp")]
const PLANK := preload("res://assets/premium/ui/play/T_TownPlank.webp")
const DESK := preload("res://assets/premium/ui/play/T_TownDesk.webp")
const WALL := preload("res://assets/premium/ui/play/T_TownFloors.webp")
const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const NICHE := Rect2(322, 224, 480, 640)
const X := [1244.0, 1064.0, 884.0]

var _walls: Array[Control] = []
var _cogs: Array[TextureRect] = []
var _spin := 0.0


func _ready() -> void:
	game_title = "গোপন বইয়ের তাক"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_pull"
	answer_size = Vector2(158, 204)
	letter_at = Vector2(0.455, 0.555)
	letter_room = Vector2(0.62, 0.52)
	fixed_places = true
	super._ready()


func _build_board() -> void:              # (no tray: the answers stand on the shelf)
	var case_ := Control.new()
	case_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	case_.draw.connect(func() -> void:
		var wood := StyleBoxFlat.new()
		wood.set_corner_radius_all(16)
		wood.bg_color = Color("7A4B2A")
		case_.draw_style_box(wood, Rect2(306, 208, 1040, 676))
		wood.bg_color = Color("3E2A22")
		case_.draw_style_box(wood, Rect2(790, 224, 540, 644))
		wood.bg_color = Color("4A3630")
		case_.draw_style_box(wood, NICHE))
	board.add_child(case_)
	for k in 2:                              # books above and below the board, so that the shelf is a shelf
		var row := Control.new()
		row.clip_contents = true
		row.position = Vector2(800, 382 if k == 0 else 700)
		row.size = Vector2(524, 0 if k == 0 else 156)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(row)
		add_picture(WALL, Rect2(0, -20, 524, 600), row)
	var lamp := add_picture(preload("res://assets/premium/ui/play/T_TownBluelamp.webp"), Rect2(NICHE.position + Vector2(214, 196), Vector2(84, 116)))
	lamp.z_index = 0
	add_picture(DESK, Rect2(NICHE.position + Vector2(0, 160), Vector2(480, 320)))
	for k in 3:                              # three parts of the wall of books, the right one goes first
		var wall := Control.new()
		wall.clip_contents = true
		wall.position = NICHE.position + Vector2((2 - k) * 160.0, 0)
		wall.size = Vector2(160, 640)
		wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(wall)
		add_picture(WALL, Rect2(-160.0 * (2 - k), 0, 480, 640), wall)
		_walls.append(wall)
	for one: Array in [[Vector2(1244, 300), 110.0], [Vector2(1150, 330), 84.0], [Vector2(900, 300), 110.0]]:
		var cog := add_picture(COG, Rect2((one[0] as Vector2) - Vector2.ONE * float(one[1]) * 0.5, Vector2.ONE * float(one[1])))
		cog.pivot_offset = cog.size * 0.5
		cog.modulate = Color(0.75, 0.68, 0.60)
		_cogs.append(cog)
	add_picture(PLANK, Rect2(800, 654, 524, 40))
	board.move_child(lamp, board.get_child_count() - 1)
	for wall in _walls:
		wall.move_to_front()


func _thing_with(item: String, i: int) -> Tile:
	answer_art = COVERS[(i + _round) % 4]
	return super(item, i)


func _start_round(question: Dictionary) -> void:
	super(question)
	for i in _answers.size():
		_answers[i].carries = false
		_answers[i].put(Vector2(X[i], 556))
		_answers[i].hop()


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	var book := _thing_with(str(_current["correct"]), nearest(X, from.x))
	book.put(from)
	book.still = true
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.pivot_offset = Vector2(79, 204)
	board.add_child(book)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	go.tween_property(book, "scale", Vector2.ONE * 1.20, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.parallel().tween_property(book, "rotation", 0.12, 0.3)
	go.parallel().tween_property(self, "_spin", 5.0, 0.3)
	go.tween_callback(func() -> void: joy(from))
	if i % 2 == 1:                         # a part of the wall goes
		var wall := _walls[i / 2]
		go.tween_callback(AudioManager.play_impact)
		go.tween_property(wall, "size:y", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		go.tween_interval(0.5)
	go.tween_property(book, "modulate:a", 0.0, 0.3)
	go.parallel().tween_property(self, "_spin", 0.0, 0.5)
	go.tween_callback(book.queue_free)
	done_wait = 2.4 if i % 2 == 1 else 1.8


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.9)
	on.tween_callback(func() -> void: _doel.call("say", "sh_pull_done", "", 3.0))
	return 2.8


func _process(delta: float) -> void:
	super(delta)
	for k in _cogs.size():
		_cogs[k].rotation += _spin * delta * (1.0 if k % 2 == 0 else -1.3)
