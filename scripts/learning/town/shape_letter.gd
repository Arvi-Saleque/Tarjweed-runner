extends "res://scripts/learning/town/shape_build.gd"
## গোপন চিঠি (2.9) - an old letter is shut with four seals of wax. Two right answers for each: at the first it cracks, at the second it falls. Which
## face, whose, where: the questions take turns. When the last seal is gone the letter opens, and the map of the garden lies in it.

const SHEET := preload("res://assets/premium/ui/play/T_TownLetter.webp")
const WAX := preload("res://assets/premium/ui/play/T_TownWaxblank.webp")
const MAP := preload("res://assets/premium/ui/play/T_TownGardenmap.webp")
const AT := Rect2(480, 236, 700, 436)

var _seals: Array[Tile] = []
var _cracks: Array[Control] = []
var _sheet: TextureRect
var _map: TextureRect
var _t := 0.0


func _ready() -> void:
	game_title = "গোপন চিঠি"
	rounds = 8
	show_at = Vector2(830, 454)
	show_size = 176.0
	first_line = "sh_letter"
	super._ready()


func _build_thing() -> void:
	_map = add_picture(MAP, AT.grow(-14.0))
	_map.visible = false
	_map.pivot_offset = _map.size * 0.5
	_sheet = add_picture(SHEET, AT)
	_sheet.pivot_offset = _sheet.size * 0.5
	for i in 4:
		var seal := Tile.new().setup(WAX, Vector2(140, 140))
		seal.put(AT.position + Vector2(AT.size.x - 86 if i % 2 == 0 else 86.0, 84.0 if i < 2 else AT.size.y - 84))
		seal.still = true
		var star := Kit.pic("star", Vector2(56, 56), Vector2(42, 42))
		seal.add_child(star)
		var crack := Control.new()
		crack.size = seal.size
		crack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crack.visible = false
		crack.draw.connect(func() -> void:
			var line := PackedVector2Array([Vector2(24, 30), Vector2(58, 52), Vector2(50, 74), Vector2(84, 88), Vector2(80, 108), Vector2(112, 122)])
			crack.draw_polyline(line, Color("3A0806"), 9.0, true)
			crack.draw_polyline(PackedVector2Array([Vector2(58, 52), Vector2(92, 40)]), Color("3A0806"), 6.0, true))
		seal.add_child(crack)
		board.add_child(seal)
		_seals.append(seal)
		_cracks.append(crack)


func _grow(i: int, _from: Vector2) -> void:
	var seal := _seals[i / 2]
	AudioManager.play_impact()
	if i % 2 == 0:
		_cracks[i / 2].visible = true
		seal.shake()
		return
	joy(seal.middle())
	var fall := create_tween()
	fall.tween_property(seal, "position:y", seal.position.y + 240.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.parallel().tween_property(seal, "rotation", 0.9, 0.6)
	fall.parallel().tween_property(seal, "modulate:a", 0.0, 0.6)


func _all_done() -> float:
	var open := create_tween()
	open.tween_interval(1.0)
	open.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_open))
	open.tween_property(_sheet, "scale:y", 0.02, 0.45).set_trans(Tween.TRANS_SINE)
	open.tween_callback(func() -> void:
		_sheet.visible = false
		_map.visible = true
		_map.scale = Vector2(1.0, 0.02))
	open.tween_property(_map, "scale", Vector2.ONE * 1.06, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open.tween_callback(func() -> void:
		_doel.call("say", "sh_letter_map", "", 3.4)
		joy(AT.get_center()))
	return 4.6


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for i in _seals.size():
		_seals[i].glow = 0.45 + 0.35 * sin(_t * 4.0) if i == _built / 2 and not _round_locked else 0.0
		_seals[i].queue_redraw()
