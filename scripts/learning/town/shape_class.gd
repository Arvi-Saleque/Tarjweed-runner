extends "res://scripts/learning/town/shape_build.gd"
## আমার প্রথম ক্লাস (2.23) - the child is the teacher today. Four little pupils sit before the board; one lifts its hand and asks for a face of a letter. The child sets the
## right tablet on the board, it grows large there, and the pupils are glad.

const BOARD := preload("res://assets/premium/ui/play/T_TownSchoolboard.webp")
const AT := Rect2(410, 212, 840, 413)
const PUPILS := [["maktab_girl", Vector3(-3.45, 0.0, 7.7)], ["maktab_boy", Vector3(-3.15, 0.0, 5.7)], ["maktab_girl_b", Vector3(3.15, 0.0, 5.7)], ["student_boy", Vector3(3.45, 0.0, 7.7)]]

var _big: Tile
var _hands: Control
var _who := 0
var _t := 0.0
var _lift := 0.0                       # who asks keeps its hand up


func _ready() -> void:
	game_title = "আমার প্রথম ক্লাস"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_class"
	tray_at = Rect2(470, 634, 720, 160)
	answer_size = Vector2(132, 132)
	gap = 218.0
	done_wait = 2.0
	super._ready()


func _build_board() -> void:
	for one: Array in PUPILS:                # (they sit with their backs to us, and look at the board)
		preload("res://scripts/learning/stage/stage_life.gd").add(place.life, [one[0], one[1], "stay", {"face": 180 + 22 * signf(one[1].x), "size": 1.25, "clips": ["maktab_listen" if str(one[0]).begins_with("maktab") else "look", "look", "idle"]}, false])
	add_picture(BOARD, AT)
	_hands = Control.new()
	_hands.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hands.draw.connect(func() -> void:       # who asks has a mark over the head
		if _round_locked or _round == 0:
			return
		var at: Vector2 = board.get_transform().affine_inverse() * (stage.call("project", (PUPILS[_who][1] as Vector3) + Vector3(0.0, 1.75, 0.0)) as Vector2) + Vector2(0, 8.0 * sin(_t * 5.0))
		_hands.draw_circle(at, 30.0, Color("FFD75A"), true, -1.0, true)
		_hands.draw_string(Kit.font(), at + Vector2(-13, 16), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color("5A3A08")))
	board.add_child(_hands)
	super._build_board()


func _build_thing() -> void:
	pass


func _start_round(question: Dictionary) -> void:
	super(question)
	_who = (_round - 1) % 4
	if is_instance_valid(_big):
		_big.queue_free()
	_hands.move_to_front()
	_lift = 0.0


func _grow(i: int, from: Vector2) -> void:
	_big = send(str(_current["correct"]), from, AT.get_center() + Vector2(0, 8), 1.9, func(tile: Tile) -> void:
		joy(tile.middle())
		for one: Array in PUPILS:
			place.act(one[0], "maktab_joy" if str(one[0]).begins_with("maktab") else "wave")
			place.sparkle((one[1] as Vector3) + Vector3(0.0, 1.4, 0.0), 6))
	if i == rounds_total - 1:
		_doel.call("say_next", "sh_class_done", "", 3.0)


func _all_done() -> float:
	return 2.0


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	_lift -= delta
	if _lift <= 0.0 and _round > 0 and not _round_locked:
		_lift = 3.2
		place.act(PUPILS[_who][0], "wave")
	if _hands:
		_hands.queue_redraw()
