extends "res://scripts/learning/isles/mk_pick.gd"
## পানির নিচে গোয়েন্দা (3.3) - through a glass in the bottom of a boat one sees sand, coral and fish, and boards that bubbles hide. A touch lets the bubbles go up and
## shows what stands on a board; the board one hears is the one to touch. Bubbles are free: only a board that is seen can be right or wrong.

const GLASS := preload("res://assets/premium/ui/play/T_IsleGlass.webp")
const BUBBLE := preload("res://assets/premium/ui/play/T_TownBubble.webp")
const PLACES := [Vector2(590, 400), Vector2(1060, 430), Vector2(830, 640), Vector2(560, 660), Vector2(1120, 670), Vector2(830, 380)]
var _fish: Array = []                  # [picture, middle, how far, speed, phase]


## A small bright fish, seen from the side.
class Fish extends Control:
	var hue := Color("FF8A3C")
	func _draw() -> void:
		draw_colored_polygon(PackedVector2Array([Vector2(-24, 0), Vector2(-44, -14), Vector2(-40, 0), Vector2(-44, 14)]), hue.darkened(0.12))
		var body := PackedVector2Array()
		for i in 21:
			body.append(Vector2(cos(TAU * i / 20.0) * 28.0, sin(TAU * i / 20.0) * 15.0))
		draw_colored_polygon(body, hue)
		draw_line(Vector2(6, -13), Vector2(6, 13), Color.WHITE, 6.0, true)
		draw_line(Vector2(-12, -12), Vector2(-12, 12), Color.WHITE, 5.0, true)
		draw_circle(Vector2(18, -3), 4.4, Color.WHITE, true, -1.0, true)
		draw_circle(Vector2(19, -3), 2.6, Color("22242C"), true, -1.0, true)


func _ready() -> void:
	game_title = "পানির নিচে গোয়েন্দা"
	first_line = "mk_deep"
	task_text = "শুনে কাঠটা খোঁজো"
	eye = [Vector3(1.6, 4.6, 14.6), Vector3(6.4, 0.2, 3.4), 40.0]
	hero_at = Vector3(2.7, 0.0, 5.0)
	hero_turn = 0.4
	doel_at = Vector3(9.8, 0.4, 5.4)
	super._ready()
	items = items + [items[0], items[1 % items.size()]]      # (two of them come a second time, at other places)
	rounds_total = items.size()


func _build_board() -> void:
	add_picture(GLASS, Rect2(330, 226, 1000, 612))
	for k in 4:
		var one := Fish.new()
		one.hue = [Color("FF8A3C"), Color("FFD23E"), Color("4E8DF0"), Color("FF7FA6")][k]
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(one)
		_fish.append([one, Vector2(830, 330.0 + 120.0 * k), 330.0 + 30.0 * k, 0.28 + 0.06 * k, k * 1.7])


func _start_round(question: Dictionary) -> void:
	var places := PLACES.slice(0, 3) if _round % 2 else [PLACES[3], PLACES[4], PLACES[5]]
	spots.assign(places)
	super._start_round(question)
	for one in _things:
		var cover := Control.new()
		cover.name = "Cover"
		cover.size = one.size
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		one.add_child(cover)
		for k in 9:
			var b := TextureRect.new()
			b.texture = BUBBLE
			b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			b.size = Vector2.ONE * [120.0, 96.0, 130.0][k % 3]
			b.position = Vector2(one.size.x * (0.14 + 0.18 * (k % 5)), one.size.y * (0.28 if k < 5 else 0.72)) - b.size * 0.5
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cover.add_child(b)
		(one.get_node("Word") as Control).modulate.a = 0.0
	for one: Array in _fish:
		board.move_child(one[0], -1)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	if tile.has_node("Cover"):             # (first the bubbles go up)
		var cover := tile.get_node("Cover") as Control
		cover.name = "Gone"
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		var up := cover.create_tween().set_parallel()
		up.tween_property(cover, "position:y", -150.0, 0.6)
		up.tween_property(cover, "modulate:a", 0.0, 0.6)
		up.chain().tween_callback(cover.queue_free)
		create_tween().tween_property(tile.get_node("Word"), "modulate:a", 1.0, 0.35)
		return
	super._pick(tile)


func _taken(id: String, tile: Tile) -> void:
	for i in 2:
		(tile.get_node("Word") as Control).call("paint", i, MkWord.SHINE)
	await hear(id)
	var up := create_tween()
	up.tween_property(tile, "position:y", tile.position.y - 60.0, 0.5)
	up.parallel().tween_property(tile, "modulate:a", 0.0, 0.5)
	await wait(0.7)


func _process(delta: float) -> void:
	super(delta)
	for one: Array in _fish:
		var a: float = _clock * float(one[3]) + float(one[4])
		var fish := one[0] as Control
		fish.position = (one[1] as Vector2) + Vector2(cos(a) * float(one[2]), sin(a * 2.0) * 34.0)
		fish.scale.x = -1.0 if sin(a) > 0.0 else 1.0
