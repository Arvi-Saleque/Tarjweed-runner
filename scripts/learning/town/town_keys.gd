extends "res://scripts/learning/stages/scene.gd"
## ছয় চাবি (2.21) - the town lies there in the evening light, and in each of its six quarters a key is waiting. The child goes where it likes first; there a game that it knows
## is played for three rounds with the letters of that quarter, and the key is won. Every key is kept at once ("my_six_keys"), so it may stop after any of them.

const TownAir = preload("res://scripts/learning/town/town_air.gd")
const Map = preload("res://scripts/learning/town/town_map.gd")
const Tile = preload("res://scripts/learning/town/shape_game.gd").Tile
const Rays = preload("res://scripts/learning/town/shape_game.gd").Rays
const CHIP := preload("res://assets/premium/ui/play/T_TownChip.webp")
const KEY := "my_six_keys"
const ROUNDS := 3
const KEYS := [preload("res://assets/premium/ui/play/T_TownKeyA.webp"), preload("res://assets/premium/ui/play/T_TownKeyB.webp"), preload("res://assets/premium/ui/play/T_TownKeyC.webp"),
	preload("res://assets/premium/ui/play/T_TownKeyD.webp"), preload("res://assets/premium/ui/play/T_TownKeyE.webp"), preload("res://assets/premium/ui/play/T_TownKeyF.webp")]
## [quarter, name, game, the sets of letters one of which is played]
const PLACES := [
	["port", "নদীবন্দর", "shape_sails", [["02_ba", "03_ta", "04_tha"], ["05_jim", "06_hha", "07_kha"], ["12_sin", "13_shin", "04_tha"]]],
	["market", "বইয়ের বাজার", "shape_buyers", [["02_ba", "05_jim", "12_sin", "25_nun"], ["03_ta", "07_kha", "13_shin", "28_ya"]]],
	["crafts", "কারিগরপল্লি", "shape_maze", [["14_sad", "15_dad"], ["16_taa", "17_zaa"], ["18_ain", "19_ghain"]]],
	["garden", "আবিষ্কারের বাগান", "shape_bubbles", [["20_fa", "21_qaf", "22_kaf", "23_lam"]]],
	["stars", "তারা দেখার মিনার", "shape_glide", [["24_mim", "25_nun", "27_ha", "28_ya"]]],
	["library", "বড় পাঠাগার", "shape_train", [["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]]],
]

var stage: Control
var place: Node3D
var _spots: Array[Control] = []
var _slots: Array[Control] = []
var _got: Array = []
var _game: Control
var _busy := false
var _marks: Array[Control] = []        # a star over every quarter whose key is won
## What a test touches (the board of the game that is played, or this one).
var board: Control:
	get:
		return _game.get("board") if _game and is_instance_valid(_game) else _root


func _build() -> void:
	stage = _stage()
	place = TownAir.build(stage, true)


func _more() -> void:
	var kept: Variant = SaveManager.get_setting(KEY, [])
	if kept is Array and (kept as Array).size() < 6:
		_got = (kept as Array).duplicate()
	var bar := Kit.patch("pill_cream", Vector2(760, 132), Vector2(420, 8))
	_root.add_child(bar)
	for i in 6:
		var slot := TextureRect.new()
		slot.texture = KEYS[i]
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.size = Vector2(66, 120)
		slot.position = Vector2(480 + 115 * i, 13)
		slot.pivot_offset = slot.size * 0.5
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(slot)
		_slots.append(slot)
		var spot: Control = Tile.new().setup(CHIP, Vector2(132, 132))
		var key := TextureRect.new()
		key.texture = KEYS[i]
		key.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		key.size = Vector2(50, 91)
		key.position = Vector2(41, 20)
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spot.add_child(key)
		var words := str(PLACES[i][1])
		var wide := Kit.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 48.0
		spot.add_child(Kit.patch("pill_cream", Vector2(wide, 62), Vector2(66.0 - wide * 0.5, 118)))
		var label := Kit.label(words, 30)
		label.position = Vector2(66.0 - wide * 0.5, 122)
		label.size = Vector2(wide, 46)
		spot.add_child(label)
		spot.connect("pressed", _go_to.bind(i))
		spot.visible = false
		var mark := TextureRect.new()
		mark.texture = preload("res://assets/premium/ui/rewards/R_star.png")
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.size = Vector2(104, 104)
		mark.position = Vector2(14, 14)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.visible = false
		spot.add_child(mark)
		_marks.append(mark)
		_root.add_child(spot)
		_spots.append(spot)
	_show_keys()


func _show_keys() -> void:
	for i in 6:
		var have := _got.has(PLACES[i][0])
		_slots[i].modulate = Color.WHITE if have else Color(0.25, 0.22, 0.20, 0.28)
		_marks[i].visible = have
		_spots[i].modulate = Color(0.72, 1.0, 0.76) if have else Color.WHITE


func _play() -> void:
	(_root.get_node("Skip") as Control).visible = false      # (these are games: they are played, not passed over)
	_doel.call("set_home", Vector2(1420, 640))
	await _wait(0.4)
	_doel.call("say", "sh_keys_six" if _got.is_empty() else "sh_keys_more", "", 4.6)
	while (_got.size() < 6 or _busy) and not _over:
		await _wait(0.2)
	if _over:
		return
	await _wait(1.2)
	await _say("sh_keys_all", 3.6)
	SaveManager.set_setting(KEY, [])
	_end(finished)


func _go_to(i: int) -> void:
	if _busy or _over or _game or _got.has(PLACES[i][0]):
		return
	_busy = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_doel.call("hide_help")
	create_tween().tween_property(_veil, "color:a", 1.0, 0.25)
	await _wait(0.3)
	if _over:
		return
	var one: Array = PLACES[i]
	var some: Array = (one[3] as Array).pick_random()
	var pool: Array[String] = []
	for letter: String in some:
		for form in ListenManager.real_forms(letter):
			pool.append(ListenManager.form_item(letter, form))
	_game = Control.new()
	_game.set_script(load("res://scripts/learning/town/%s.gd" % one[2]))
	_game.set("pool_override", pool)
	_game.set("only", some)
	_game.set("mission_mode", true)
	_game.set("known_only", true)
	_game.set("activity_id", one[2])
	_game.set("area", one[0])
	_game.connect("finished", func(_result: Dictionary) -> void: _won(i))
	_game.connect("closed", func() -> void: _back())
	add_child(_game)
	_game.set("rounds_total", ROUNDS)
	move_child(_veil, -1)
	stage.visible = false
	stage.process_mode = Node.PROCESS_MODE_DISABLED
	create_tween().tween_property(_veil, "color:a", 0.0, 0.3)
	_busy = false


func _back() -> void:
	_game = null
	stage.visible = true
	stage.process_mode = Node.PROCESS_MODE_INHERIT


func _won(i: int) -> void:
	_back()
	_busy = true                             # (first the key is seen, then the next place can be touched)
	var light := Rays.new()
	light.size = Vector2(1000, 1000)
	light.position = Vector2(800, 440)
	light.scale = Vector2.ZERO
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(light)
	_got.append(PLACES[i][0])
	SaveManager.set_setting(KEY, _got)
	SaveManager.save_now()
	var key := TextureRect.new()
	key.texture = KEYS[i]
	key.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	key.size = Vector2(230, 420)
	key.pivot_offset = key.size * 0.5
	key.position = Vector2(685, 230)
	key.scale = Vector2.ONE * 0.2
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(key)
	# Whose key it is, and how many there are now.
	var words := "%s: %s/৬ চাবি" % [PLACES[i][1], ["০", "১", "২", "৩", "৪", "৫", "৬"][_got.size()]]
	var wide := Kit.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x + 110.0
	var pill := Control.new()
	pill.position = Vector2(800.0 - wide * 0.5, 690)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(Kit.patch("pill_cream", Vector2(wide, 112), Vector2.ZERO))
	var line := Kit.label(words, 52, Kit.GREEN)
	line.size = Vector2(wide, 80)
	line.position = Vector2(0, 14)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pill.add_child(line)
	_root.add_child(pill)
	AudioManager.play_coin_sound()
	if _got.size() < 6:
		_doel.call("say", "sh_keys_one", "", 2.6)
	var go := create_tween()
	go.tween_property(key, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.parallel().tween_property(light, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_property(key, "rotation", 0.10, 0.22).set_trans(Tween.TRANS_SINE)
	go.tween_property(key, "rotation", -0.10, 0.36).set_trans(Tween.TRANS_SINE)
	go.tween_property(key, "rotation", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	go.tween_interval(0.9)
	go.tween_property(light, "scale", Vector2.ZERO, 0.3)
	go.tween_property(key, "position", _slots[i].position + _slots[i].size * 0.5 - key.pivot_offset, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(key, "scale", Vector2.ONE * 0.286, 0.5)
	go.tween_callback(func() -> void:
		key.queue_free()
		light.queue_free()
		_show_keys()
		_slots[i].scale = Vector2.ONE * 1.6
		create_tween().tween_property(_slots[i], "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		AudioManager.play_impact())
	go.tween_interval(0.7)
	go.tween_property(pill, "modulate:a", 0.0, 0.25)
	go.tween_callback(func() -> void:
		pill.queue_free()
		_busy = false)


func _process(delta: float) -> void:
	super(delta)
	for i in _spots.size():
		_spots[i].visible = _t > 0.15       # (before that the place has not been drawn yet, and nothing stands right)
		var at: Vector2 = stage.call("project", Map.AT[PLACES[i][0]] + Vector3(0.0, 1.6, 0.0))
		_spots[i].position = _root.get_transform().affine_inverse() * at - _spots[i].size * 0.5
		_spots[i].set("glow", 0.55 + 0.45 * sin(_t * 3.0 + i) if not _got.has(PLACES[i][0]) else 0.0)
		_spots[i].queue_redraw()


func right_move() -> Array:
	if _game and is_instance_valid(_game):
		return _game.call("right_move")
	if not _busy and _t > 0.5:
		for i in 6:
			if not _got.has(PLACES[i][0]) and _spots.size() == 6:
				return ["tap", _spots[i].position + _spots[i].size * 0.5, Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
