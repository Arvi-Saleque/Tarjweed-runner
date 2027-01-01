extends "res://scripts/learning/town/shape_game.gd"
## ছয় চাবির সিন্দুক (2.21) - no question: the child puts every key into the lock of its colour; the chest opens, and out of it rises the great star for the stage of the feast.

const SHUT := preload("res://assets/premium/ui/play/T_TownSixchest.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownSixchestOpen.webp")
const STAR := preload("res://assets/premium/ui/play/T_TownBigstar.webp")
const KEYS := [preload("res://assets/premium/ui/play/T_TownKeyA.webp"), preload("res://assets/premium/ui/play/T_TownKeyB.webp"), preload("res://assets/premium/ui/play/T_TownKeyC.webp"),
	preload("res://assets/premium/ui/play/T_TownKeyD.webp"), preload("res://assets/premium/ui/play/T_TownKeyE.webp"), preload("res://assets/premium/ui/play/T_TownKeyF.webp")]
const AT := Rect2(380, 240, 900, 462)

var _chest: TextureRect
var _keys: Array[Tile] = []
var _in := 0
var _star: Tile
var _t := 0.0


func _ready() -> void:
	game_title = "ছয় চাবির সিন্দুক"
	super._ready()
	rounds_total = 1


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_chest = add_picture(SHUT, AT)
	_chest.pivot_offset = Vector2(450, 462)


## The keyhole of lock i (the picture: 9.3 units wide, the locks 1.3 apart).
static func lock(i: int) -> Vector2:
	return AT.position + Vector2(450.0 + (-3.25 + 1.30 * i) * 94.0, 231.0 + (2.35 - 1.5) * 94.0)


func _start_round(_question: Dictionary) -> void:
	_busy = false
	_retask("চাবির রং দেখে তালা খোলো")
	var order := range(6)
	order.shuffle()
	for i in 6:
		var key := Tile.new().setup(KEYS[order[i]], Vector2(97, 177))
		key.set_meta("lock", order[i])
		key.put(Vector2(1230 - 160 * i, 800))
		key.carries = true
		key.reach = Vector2(36, 10)           # (84 wide is little for a small finger; the keys lie 160 apart)
		key.pressed.connect(_use.bind(key))
		key.dropped.connect(func(_at: Vector2) -> void: _use(key))
		board.add_child(key)
		key.hop()
		_keys.append(key)


func _ask_again() -> void:
	ask("sh_chest", "", 3.4)


func _use(key: Tile) -> void:
	if key.still or _star:
		return
	key.still = true
	var i: int = key.get_meta("lock")
	var go := create_tween()
	go.tween_property(key, "position", lock(i) - Vector2(42, 100), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(key, "scale", Vector2.ONE * 0.62, 0.4)
	go.tween_property(key, "scale:x", 0.12, 0.12)
	go.tween_property(key, "scale:x", 0.62, 0.12)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		joy(lock(i))
		_in += 1
		if _in == 6:
			_open())


func _open() -> void:
	var go := create_tween()
	go.tween_interval(0.5)
	go.tween_property(_chest, "scale", Vector2(1.04, 0.92), 0.15)
	go.tween_callback(func() -> void:
		_chest.texture = OPEN
		for key in _keys:
			key.visible = false
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_star = Tile.new().setup(STAR, Vector2(330, 330))
		_star.put(AT.get_center() + Vector2(0, -20))
		_star.scale = Vector2.ONE * 0.15
		_star.pressed.connect(_take)
		board.add_child(_star)
		_star.still = true
		_doel.call("say", "sh_chest_star", "", 3.6)
		_retask("তারাটা ছুঁয়ে মঞ্চে পাঠাও"))
	go.tween_property(_chest, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_interval(0.1)
	go.tween_callback(func() -> void:
		create_tween().tween_property(_star, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		joy(AT.get_center()))
	go.tween_interval(0.9)
	go.tween_callback(func() -> void: _star.still = false)


func _take() -> void:
	if _star.still or _round_locked:
		return
	_star.still = true
	_round_locked = true
	AudioManager.play_coin_sound()
	var go := create_tween()
	go.tween_property(_star, "rotation", TAU, 1.0).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_property(_star, "position:y", -420.0, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	go.tween_interval(0.4)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _star and not _star.still:
		_star.glow = 0.5 + 0.4 * sin(_t * 4.0)
		_star.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _star:
		return ["tap", _star.middle(), Vector2.ZERO] if not _star.still else ["", Vector2.ZERO, Vector2.ZERO]
	for key in _keys:
		if not key.still:
			return ["tap", key.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
