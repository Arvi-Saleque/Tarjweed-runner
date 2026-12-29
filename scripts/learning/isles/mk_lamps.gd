extends "res://scripts/learning/isles/mk_game.gd"
## চার আলোর রহস্য (3.13) and its sisters - a whole murakkab stands on a clean leaf all the time. Letter by letter, from the right, the child finds what is in it: each right letter shines
## in the writing and lights one of the lights of the place (four over the gate; the parts in the toolbox of 3.15; five fireflies of the later islands). Nothing is ever broken here.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const HUES: Array[Color] = [Color("E2483F"), Color("F2B32E"), Color("3FA66A"), Color("2F9FD8"), Color("8E5BD0"), Color("F07FB0"), Color("E98B3A")]
const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const LanternIsle = preload("res://scripts/learning/isles/lantern_isle.gd")
const FLY := preload("res://assets/premium/ui/play/T_GlowFly.webp")
const BUD := preload("res://assets/premium/ui/play/T_GlowBud.webp")
const LILY := preload("res://assets/premium/ui/play/T_GlowLily.webp")
const GearsIsle = preload("res://scripts/learning/isles/gears_isle.gd")
var line := "mk_lamps"
var lights := "gate"                       # which lights: "gate" (over the doors), "box" (brass wheels that rise out of the toolbox), "row" (golden buttons), "ribbon" (a ribbon unfolds for every letter), "cloth" (a roll of cloth), "lantern" (a lantern by the bridge for every whole murakkab), "flies" (golden buttons, a fire fly comes to each), "lily" (buds that open), "keys" (the buttons before the great lantern), "water" (the flume of the lift fills), "star" (a golden star of the cable car, piece by piece; then a handwheel turns it right)
var _word: Control
var _tiles: Array[Tile] = []
var _row: Control
var _next := 0
var _told := false                       # the letter that is asked was named
var _turned := 0.0                       # how far the star still stands askew


func _ready() -> void:
	if game_title.is_empty():
		game_title = "আলোর রহস্য"
	clean_board = true
	super._ready()
	items = Positions.rotate(items, fresh)      # (played again: those whose letters were not all asked yet)
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(380, 300 if lights == "gate" else 232, 900, 330))
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.draw.connect(_draw_row)
	board.add_child(_row)


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_word):
		_word.queue_free()
	_next = 0
	_turned = 0.62 if _round % 2 else -0.62
	_busy = false
	if lights == "gate":
		GearsIsle.unlight(place)
	_word = word(str(question["correct"]), Vector2(MID, 465 if lights == "gate" else 397), Vector2(700, 250), 290.0)
	_word.call("hop")
	_ask_letter()
	if _round == 1:
		_doel.call("say", line, "", 3.6)


## The next letter: which one is it?
func _ask_letter() -> void:
	clear(_tiles)
	var ids := Murakkab.letters(str(_current["correct"]))
	task(Lang.f("%s হরফ কোনটা?", NTH[_next]))
	_told = false
	var bag: Array[String] = [ids[_next]]
	bag.append_array(rivals(ids[_next], [], 2))
	bag.assign(offered(bag, one_more(ids[_next], [], bag)))
	bag.shuffle()
	for i in bag.size():
		var tile := new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * minf(250.0, 880.0 / bag.size()), 770), 184.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_row.queue_redraw()


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	answered(item, _next, tile.item == ids[_next], false, _told, tile.item)
	if tile.item != ids[_next]:
		mark(item, false, "")
		tile.shake()
		name_it(tile.item)
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	_busy = true
	_doel.call("hide_help")
	tile.hop()
	_word.call("paint", _next, MkWord.SHINE)
	_light(_next)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await hear(tile.item)
	if not is_inside_tree():
		return
	_next += 1
	_row.queue_redraw()
	if _next < ids.size():
		_busy = false
		_round_started = _clock
		_ask_letter()
		return
	_round_locked = true
	mark(item, true)
	clear(_tiles)
	joy(Vector2(MID, 420))
	for i in ids.size():
		_word.call("paint", i, MkWord.INK)
	await hear(item)
	await _all_lit()
	_round_done()


func _light(k: int) -> void:
	if lights == "gate":
		GearsIsle.light(place, k)
	elif lights == "box":
		place.sparkle(GearsIsle.BOX + Vector3(0.0, 1.2, 0.4), 12)
	elif lights == "lily":
		GlowIsle.bloom(place, (k + 5 * (_round - 1)) % 8)
	elif lights == "keys":
		LanternIsle.key(place, k)
	elif lights == "water":
		var full := float(rounds_total * Murakkab.letters(str(_current["correct"])).size())
		var have := (_round - 1) * full / rounds_total + k + 1.0
		create_tween().tween_method(func(f: float) -> void: CloudIsle.water(place, f), float(place.own["water"]), 0.92 * have / full, 0.8)


## All letters of a murakkab are found (a game may let something happen in its place).
func _all_lit() -> void:
	if lights == "gate":
		var cog := place.own["cog0"] as Node3D
		var other := place.own["cog1"] as Node3D
		cog.create_tween().tween_property(cog, "rotation:z", cog.rotation.z + 0.7, 0.7)
		other.create_tween().tween_property(other, "rotation:z", other.rotation.z - 0.7, 0.7)
		AudioManager.play_impact()
	if lights == "star":
		task("চাকা ঘুরিয়ে তারাটা সোজা করো")
		_doel.call("say", "mk_star_turn", "", 2.6)
		var from := _turned
		await crank(4, Vector2(MID, 776), func(f: float) -> void:
			create_tween().tween_method(func(a: float) -> void:
				_turned = a
				_row.queue_redraw(), _turned, from * (1.0 - f), 0.35))
		if not is_inside_tree():
			return
		place.sparkle(Vector3(-3.0, 9.6, -3.0), 14)
		AudioManager.play_impact()
	if lights == "water" and _round == rounds_total:
		create_tween().tween_method(func(f: float) -> void: CloudIsle.water(place, f), float(place.own["water"]), 1.0, 0.8)
		AudioManager.play_ui_sound(AudioManager.ui_open)
	if lights == "lantern":
		SailsIsle.lantern(place, _round - 1)
		AudioManager.play_ui_sound(AudioManager.ui_open)
	await wait(0.9)
	if _round == rounds_total and is_inside_tree():
		await say(line + "_done", 2.8)


## The row of lights under the writing: round golden buttons, lit from the right.
func _draw_row() -> void:
	if lights == "gate" or _current.is_empty():
		return
	var many := Murakkab.letters(str(_current["correct"])).size()
	if lights in ["ribbon", "cloth"]:
		_draw_cloth(many)
		return
	if lights == "star":
		var at_ := Vector2(MID, 622.0)
		_row.draw_circle(at_, 62.0, Color("5E3E22"), true, -1.0, true)
		_row.draw_circle(at_, 55.0, Color("FFF6DC"), true, -1.0, true)
		_row.draw_line(at_ - Vector2(0, 62), at_ - Vector2(0, 74), Color("E8A92B"), 9.0, true)
		for i in many:                        # (from the top on to the right side round, as one writes it)
			var a := -PI * 0.5 - TAU * i / many + (_turned if _next == many else 0.0)
			var kite := PackedVector2Array([at_, at_ + Vector2.from_angle(a - PI / many) * 23.0, at_ + Vector2.from_angle(a) * 53.0, at_ + Vector2.from_angle(a + PI / many) * 23.0])
			_row.draw_colored_polygon(kite, Color("E8A92B") if i < _next else Color(0.45, 0.32, 0.16, 0.16))
			_row.draw_colored_polygon(PackedVector2Array([kite[0], kite[1], kite[2]]), Color("FFD75E") if i < _next else Color(0, 0, 0, 0.0))
		return
	if lights == "lily":
		for i in many:
			var art := LILY if i < _next else BUD
			var wide := 150.0 if i < _next else 124.0
			_row.draw_texture_rect(art, Rect2(MID + ((many - 1) * 0.5 - i) * 160.0 - wide * 0.5, 648.0 - wide * art.get_height() / art.get_width(), wide, wide * art.get_height() / art.get_width()), false)
		return
	for i in many:
		var c := Vector2(MID + ((many - 1) * 0.5 - i) * 104.0, 616.0)
		var on := i < _next
		if on:
			_row.draw_circle(c, 50.0, Color(1.0, 0.84, 0.36, 0.35), true, -1.0, true)
		_row.draw_circle(c, 39.0, Color("9A6A1E"), true, -1.0, true)
		_row.draw_circle(c - Vector2(0, 3), 35.0, Color("FFD75E") if on else Color("C99A44"), true, -1.0, true)
		_row.draw_circle(c - Vector2(0, 3), 25.0, Color("FFF3B8") if on else Color("DDB667"), true, -1.0, true)
		for k in 8:
			_row.draw_line(c - Vector2(0, 3) + Vector2.from_angle(TAU * k / 8.0) * 9.0, c - Vector2(0, 3) + Vector2.from_angle(TAU * k / 8.0) * 19.0, Color("B57A12"), 4.0, true)
		if on and lights == "flies":
			_row.draw_texture_rect(FLY, Rect2(c + Vector2(-36.0 + 8.0 * sin(_clock * 2.1 + i), -82.0 + 6.0 * sin(_clock * 3.0 + i * 1.7)), Vector2(72, 72)), false)


## A ribbon (or a roll of cloth) for every letter: it comes loose when the letter is found.
func _draw_cloth(many: int) -> void:
	for i in many:
		var c := Vector2(MID + ((many - 1) * 0.5 - i) * 176.0, 616.0)
		var hue := HUES[i % HUES.size()]
		var on := i < _next
		if lights == "ribbon":
			_row.draw_line(c + Vector2(-66, -36), c + Vector2(-66, 44), Color("9A6A3E"), 9.0, true)
			if on:
				var top := PackedVector2Array()
				var low := PackedVector2Array()
				for k in 15:
					var y := 9.0 * sin(k * 0.62 - _clock * 5.0 + i) * k / 14.0
					top.append(c + Vector2(-62 + 9.4 * k, -32 + y))
					low.append(c + Vector2(-62 + 9.4 * k, 8 + y))
				low.reverse()
				_row.draw_colored_polygon(top + low, hue)
			else:
				_row.draw_circle(c + Vector2(-58, -14), 17.0, hue.darkened(0.25), true, -1.0, true)
				_row.draw_circle(c + Vector2(-58, -14), 8.0, hue.lightened(0.2), true, -1.0, true)
		else:
			var long := 118.0 if on else 24.0
			_row.draw_rect(Rect2(c + Vector2(-60, -20), Vector2(long, 46)), hue)
			for k in 3:
				_row.draw_rect(Rect2(c + Vector2(-60, -14 + 14 * k), Vector2(long, 5)), hue.lightened(0.28))
			_row.draw_circle(c + Vector2(-60, 3), 27.0, hue.darkened(0.18), true, -1.0, true)
			for r: float in [19.0, 11.0]:
				_row.draw_arc(c + Vector2(-60, 3), r, 0.0, TAU, 26, hue.lightened(0.25), 4.0, true)


func _process(delta: float) -> void:
	super._process(delta)
	if lights in ["ribbon", "flies"] and _row:
		_row.queue_redraw()


func _ask_again() -> void:
	if _round >= 1 and not _busy:
		_told = true
		name_it(Murakkab.letters(str(_current.get("correct", "")))[_next])


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for tile in _tiles:
		if is_instance_valid(tile) and _next < ids.size() and tile.item == ids[_next]:
			return tile
	return null


func right_move() -> Array:
	if is_instance_valid(crank_handle):
		return crank_move()
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
