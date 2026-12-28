extends "res://scripts/learning/town/shape_game.gd"
## পুরস্কারের সিন্দুক (2.24) - no question. The child opens the golden chest itself, and what it has earned comes out one after the other; all of it lies in its memory box from
## now on (Rewards). Nothing here costs money, nothing is luck.

const Rewards = preload("res://scripts/learning/rewards.gd")
const SHUT := preload("res://assets/premium/ui/play/T_TownSixchest.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownSixchestOpen.webp")
const AT := Rect2(480, 470, 700, 359)
const GIFTS := ["c_s2_l24", "c_s2_end_book", "c_s2_end_library", "c_s2_end_boat", "c_s2_end_star"]

var _chest: Tile
var _go_on: Button
var _opened := false
var _t := 0.0


func _ready() -> void:
	game_title = "পুরস্কারের সিন্দুক"
	super._ready()
	rounds_total = 1


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_chest = Tile.new().setup(SHUT, AT.size)
	_chest.position = AT.position
	_chest.home = AT.position
	_chest.pivot_offset = Vector2(AT.size.x * 0.5, AT.size.y)
	_chest.pressed.connect(_open)
	board.add_child(_chest)


func _start_round(_question: Dictionary) -> void:
	_busy = false
	_retask("সিন্দুকটা ছুঁয়ে খোলো")


func _ask_again() -> void:
	ask("sh_prize" if not _opened else "sh_prize_done", "", 3.4)


func _open() -> void:
	if _opened or _busy or _round_locked:
		return
	_opened = true
	_chest.still = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_chest.picture.texture = OPEN
	_chest.hop()
	_retask("এগুলো সব তোমার!")
	var go := create_tween()
	go.tween_interval(0.5)
	for i in GIFTS.size():
		go.tween_callback(_give.bind(i))
		go.tween_interval(1.05)
	go.tween_callback(func() -> void:
		_ask_again()
		_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
		_go_on.name = "Go"
		_go_on.position = Vector2(1220, 740)
		_go_on.pressed.connect(func() -> void:
			if not _round_locked:
				_round_locked = true
				_round_done())
		board.add_child(_go_on))


func _give(i: int) -> void:
	var one: Array = Rewards.DEFS[GIFTS[i]]
	if i > 0:                                # (the first one is the level's own and comes with its stars)
		Rewards.grant(GIFTS[i])
	var gift := new_tile("", Vector2(830, 560), 178.0)
	gift.still = true
	add_picture(load("res://assets/premium/ui/rewards/R_%s.png" % one[3]), Rect2(24, 24, 130, 130), gift)
	gift.scale = Vector2.ONE * 0.2
	var to := Vector2(830.0 + (2 - i) * 212.0, 330.0 + 26.0 * absf(i - 2))
	var word := Kit.label(str(one[1]), 25 if str(one[1]).length() < 15 else 19, Kit.GREEN)
	word.position = Vector2(-22, 172)
	word.size = Vector2(222, 40)
	var pill := Kit.patch("pill_cream", Vector2(222, 50), Vector2(-22, 170))
	gift.add_child(pill)
	gift.add_child(word)
	var up := create_tween()
	up.tween_property(gift, "position", to - gift.size * 0.5, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(gift, "scale", Vector2.ONE, 0.6)
	up.tween_callback(func() -> void: joy(to))


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _chest and not _opened:
		_chest.glow = 0.4 + 0.3 * sin(_t * 4.0)
		_chest.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if not _opened:
		return ["tap", _chest.middle(), Vector2.ZERO]
	return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO] if _go_on else ["", Vector2.ZERO, Vector2.ZERO]
