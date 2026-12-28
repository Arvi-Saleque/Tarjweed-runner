extends "res://scripts/learning/town/shape_build.gd"
## হারানো নকশা (2.6) - eight pieces of the ornament are missing on the old cover. Every right answer brings one back; the questions take turns
## (which face, whose, where), so the last game of the market holds all of it together.

const COVER := preload("res://assets/premium/ui/play/T_TownBigcover.webp")
const PATTERN := preload("res://assets/premium/ui/play/T_TownPattern.webp")
const AT := Rect2(560, 214, 800, 454)
const FIELD := Rect2(593, 257, 706, 366)     # where the ornament lies on the cover
const CUT := Vector2i(4, 2)

var _pieces: Array[TextureRect] = []


func _ready() -> void:
	game_title = "হারানো নকশা"
	rounds = 8
	show_at = Vector2(400, 440)
	show_size = 220.0
	first_line = "sh_mosaic"
	super._ready()


func _build_thing() -> void:
	add_picture(COVER, AT)
	var one := FIELD.size / Vector2(CUT)
	var holes := Control.new()
	holes.size = BASE_SIZE
	holes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holes.draw.connect(func() -> void:
		for i in CUT.x * CUT.y:
			holes.draw_rect(Rect2(FIELD.position + one * Vector2(i % CUT.x, i / CUT.x), one).grow(-5.0), Color(1.0, 0.86, 0.5, 0.35), false, 4.0))
	board.add_child(holes)
	for i in CUT.x * CUT.y:
		var part := AtlasTexture.new()
		part.atlas = PATTERN
		var cell := PATTERN.get_size() / Vector2(CUT)
		var at := Vector2(CUT.x - 1 - i % CUT.x, i / CUT.x)      # (from the right, as one reads)
		part.region = Rect2(cell * at, cell)
		var piece := add_picture(part, Rect2(FIELD.position + one * at, one))
		piece.pivot_offset = one * 0.5
		piece.visible = false
		_pieces.append(piece)


func _grow(i: int, from: Vector2) -> void:
	var piece := _pieces[i]
	var home := piece.position
	piece.visible = true
	piece.move_to_front()
	piece.position = from - piece.pivot_offset
	piece.scale = Vector2.ONE * 0.4
	var fly := create_tween()
	fly.tween_property(piece, "position", home, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	fly.parallel().tween_property(piece, "scale", Vector2.ONE, 0.7)
	fly.tween_callback(func() -> void:
		AudioManager.play_impact()
		joy(home + piece.pivot_offset))


func _all_done() -> float:
	var shine := create_tween()
	shine.tween_interval(1.2)
	for piece in _pieces:
		shine.tween_callback(func() -> void:
			var pop := create_tween()
			pop.tween_property(piece, "modulate", Color(1.5, 1.4, 1.1), 0.15)
			pop.tween_property(piece, "modulate", Color.WHITE, 0.35))
		shine.tween_interval(0.10)
	shine.tween_callback(func() -> void: _doel.call("say", "sh_mosaic_done", "", 2.8))
	shine.tween_interval(0.7)
	# The cover closes round its book, and the book shows itself from all sides.
	shine.tween_callback(func() -> void:
		var shut := create_tween().set_parallel()
		for one in board.get_children():
			if one is Control:
				shut.tween_property(one, "modulate:a", 0.0, 0.4)
		treasure(preload("res://assets/premium/ui/rewards/R_town_kitab.png"), Vector2(800, 480), 380.0))
	return 6.2
