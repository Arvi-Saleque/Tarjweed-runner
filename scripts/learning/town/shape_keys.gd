extends "res://scripts/learning/town/shape_build.gd"
## চাবির রহস্য (2.17) - six little drawers, each with its lock. Three keys lie on the tray, a face on the handle of each. The right one goes into the lock by itself; then
## the child turns it, and the drawer comes out with an old tablet in it.

const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const FRONT := preload("res://assets/premium/ui/play/T_TownCogboard.webp")
const SHUT := preload("res://assets/premium/ui/play/T_TownDrawer.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownDrawerOpen.webp")
const KEY := preload("res://assets/premium/ui/play/T_TownKeyplate.webp")
const BOX := Vector2(290, 166)

var _drawers: Array[TextureRect] = []
var _key: Tile                         # stands in the lock and waits to be turned
var _t := 0.0


func _ready() -> void:
	game_title = "চাবির রহস্য"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_keys"
	answer_art = KEY
	answer_size = Vector2(106, 190)
	letter_at = Vector2(0.5, 0.29)
	letter_room = Vector2(0.50, 0.24)
	super._ready()


func _build_thing() -> void:
	add_picture(FRONT, Rect2(330, 214, 1000, 452))
	for i in 6:
		_drawers.append(add_picture(SHUT, Rect2(_mid(i) - BOX * 0.5, BOX)))


## The middle of drawer i, from the right to the left, the upper row first.
static func _mid(i: int) -> Vector2:
	return Vector2(830.0 + (1 - i % 3) * 302.0, 352.0 + 176.0 * (i / 3))


func _grow(i: int, from: Vector2) -> void:
	hold = true
	var item := str(_current["correct"])
	_key = _thing_with(item, 0)
	_key.put(from)
	_key.pressed.connect(_turn_key.bind(i))
	_key.still = true
	board.add_child(_key)
	var go := create_tween()
	go.tween_property(_key, "position", _mid(i) + Vector2(-53.0, -148.0), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(_key, "scale", Vector2.ONE * 0.72, 0.55)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		_key.still = false
		_retask("চাবিটা ঘোরাও")
		if i == 0:
			_doel.call("say", "sh_keys_turn", "", 2.4))


func _turn_key(i: int) -> void:
	if _key == null or _key.still:
		return
	_key.still = true
	_key.glow = 0.0
	var key := _key
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	go.tween_property(key, "scale:x", 0.18, 0.18)
	go.tween_property(key, "scale:x", 0.72, 0.18)
	go.tween_property(key, "modulate:a", 0.0, 0.25)
	go.tween_callback(func() -> void:
		key.queue_free()
		_key = null
		var drawer := _drawers[i]
		drawer.texture = OPEN
		drawer.pivot_offset = BOX * 0.5
		drawer.scale = Vector2.ONE * 0.94
		create_tween().tween_property(drawer, "scale", Vector2.ONE * 1.03, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var tablet := new_tile(str(_current["correct"]), _mid(i) + Vector2(0, -14), 104.0)
		tablet.still = true
		tablet.hop()
		joy(_mid(i))
		if i == rounds_total - 1:
			_doel.call("say", "sh_keys_done", "", 2.8))
	go.tween_interval(3.0 if i == rounds_total - 1 else 1.3)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _key and not _key.still:
		_key.glow = 0.6 + 0.4 * sin(_t * 5.0)
		_key.queue_redraw()


func right_move() -> Array:
	if _key:
		return ["tap", _key.middle(), Vector2.ZERO] if not _key.still else ["", Vector2.ZERO, Vector2.ZERO]
	return super()
