extends "res://scripts/learning/isles/mk_make.gd"
## গিয়ারের কারখানা (3.2) - the letters are gears now: set in the right order they take hold of each other, the machine turns a little faster and one bolt of the old
## box springs back. The letters stay upright, only the teeth turn. At the last one the box opens.

const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const FACE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const FRONT := preload("res://assets/premium/ui/play/T_TownCogboard.webp")
const BOLT := preload("res://assets/premium/ui/play/T_TownBolt.webp")
const BOX := preload("res://assets/premium/ui/play/T_TownTestboxShut.webp")
const BOX_OPEN := preload("res://assets/premium/ui/play/T_TownTestbox.webp")
var _old: Array[TextureRect] = []
var _box: TextureRect
var _bolts: Array[TextureRect] = []
var _speed := 0.0
var _angle := 0.0


func _ready() -> void:
	game_title = "গিয়ারের কারখানা"
	first_line = "mk_gears"
	show_model = 0
	made_hue = Color("FFF1C9")
	eye = SHED
	chip_art = COG
	chip_size = 184.0
	slots_at = Vector2(700.0, 430.0)
	slot_gap = 216.0
	super._ready()
	items = items.duplicate()
	items.shuffle()
	items = items.slice(0, 4)
	rounds_total = items.size()


func _build_board() -> void:
	add_picture(FRONT, Rect2(330, 226, 1000, 410))
	for one: Array in [[430.0, 300.0, 120.0], [430.0, 560.0, 120.0], [968.0, 300.0, 120.0], [968.0, 560.0, 120.0]]:
		var cog := add_picture(COG, Rect2(one[0] - one[2] * 0.5, one[1] - one[2] * 0.5, one[2], one[2]))
		cog.pivot_offset = cog.size * 0.5
		cog.modulate = Color(0.86, 0.76, 0.62)
		_old.append(cog)
	_box = add_picture(BOX, Rect2(1040, 300, 260, 260))
	for i in 4:
		_bolts.append(add_picture(BOLT, Rect2(1046.0 + 64.0 * i, 566, 60, 60)))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(330, 660, 1000, 214))


func new_tile(item: String, at: Vector2, box: float = 172.0, art: Texture2D = TILE) -> Tile:
	var tile := Tile.new().setup(art, Vector2(box, box))
	tile.put(at)
	tile.picture.pivot_offset = tile.size * 0.5
	add_picture(FACE, Rect2(tile.size * 0.17, tile.size * 0.66), tile)
	letter_on(tile, item)
	board.add_child(tile)
	return tile


func _process(delta: float) -> void:
	super(delta)
	_angle += _speed * delta
	for i in _old.size():
		_old[i].rotation = _angle * (1.0 if i % 2 else -1.0)
	for slot in _slots:                    # (two that hold each other turn against each other; their faces do not)
		if is_instance_valid(slot) and slot.has_meta("chip") and is_instance_valid(slot.get_meta("chip")):
			(slot.get_meta("chip") as Tile).picture.rotation = _angle * (1.0 if _slots.find(slot) % 2 else -1.0)


func _done(_item: String) -> void:
	var bolt := _bolts[_round - 1]
	AudioManager.play_impact()
	var off := bolt.create_tween()
	off.tween_property(bolt, "position:y", bolt.position.y + 60.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	off.parallel().tween_property(bolt, "modulate:a", 0.0, 0.35)
	create_tween().tween_property(self, "_speed", 0.9 * _round, 0.8)


func _all_done() -> void:
	_box.texture = BOX_OPEN
	_box.pivot_offset = _box.size * 0.5
	_box.scale = Vector2.ONE * 1.25
	_box.create_tween().tween_property(_box, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	joy(Vector2(1170, 430))
	await say("mk_box_open", 2.8)
