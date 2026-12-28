extends "res://scripts/learning/town/shape_build.gd"
## পাঠাগারের দরজা (2.7) - the great door has eight hollows: two rows of the Qaida's page, one for each letter, from right to left alone, start,
## middle, end. The hollow that is wanted shines and carries the sign of its room; all tiles have one form, so only the letter can tell. When the last
## tile sits the door opens, and behind it the lamps of the library burn.

const DOOR := preload("res://assets/premium/ui/play/T_TownDoor.webp")
const FRAME := preload("res://assets/premium/ui/play/T_TownDoorframe.webp")
const PIECE := preload("res://assets/premium/ui/play/T_TownDoortile.webp")
const U := 68.75                        # one metre of the picture
const FOOT := Vector2(800, 668)

var _leaves: Array[Control] = []       # left, right
var _slot: Control
var _t := 0.0


func _ready() -> void:
	game_title = "পাঠাগারের দরজা"
	rounds = 8
	kinds = ["room"]
	answer_art = PIECE
	answer_size = Vector2(134, 173)
	letter_room = Vector2(0.62, 0.42)
	gap = 220.0
	tray_at = Rect2(420, 692, 760, 200)
	first_line = "sh_door"
	super._ready()
	_plan.clear()
	for letter in letters.slice(0, 2):
		for item in all_forms(letter):
			_plan.append(["room", item])


func _build_thing() -> void:
	# What is behind it: the library in the light of its lamps.
	var back := ColorRect.new()
	back.color = Color("F6C877")
	back.position = FOOT - Vector2(4.5 * U, 6.4 * U)
	back.size = Vector2(9.0 * U, 6.4 * U)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(back)
	for i in 3:
		var books := AtlasTexture.new()     # (a case of books without its sign)
		books.atlas = preload("res://assets/premium/ui/play/T_TownRack.webp")
		books.region = Rect2(0, books.atlas.get_height() * 0.255, books.atlas.get_width(), books.atlas.get_height() * 0.745)
		add_picture(books, Rect2(back.position + Vector2(6 + 204 * i, 118), Vector2(200, 322)))
	for i in 2:
		var leaf := Control.new()
		leaf.position = FOOT - Vector2(4.5 * U if i == 0 else 0.0, 6.4 * U)
		leaf.size = Vector2(4.5 * U, 6.4 * U)
		leaf.pivot_offset = Vector2(0.0 if i == 0 else 4.5 * U, 0.0)      # (it hangs at its outer side)
		leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var half := AtlasTexture.new()
		half.atlas = DOOR
		half.region = Rect2(DOOR.get_width() * 0.5 * i, 0, DOOR.get_width() * 0.5, DOOR.get_height())
		add_picture(half, Rect2(Vector2.ZERO, leaf.size), leaf)
		board.add_child(leaf)
		_leaves.append(leaf)
	add_picture(FRAME, Rect2(FOOT - Vector2(5.75 * U, 7.6 * U - 2.0), Vector2(11.5 * U, 7.6 * U)))
	_slot = Control.new()
	_slot.size = Vector2(1.6 * U, 2.04 * U)
	_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot.draw.connect(func() -> void:
		var glow := StyleBoxFlat.new()
		glow.bg_color = Color(1.0, 0.85, 0.35, 0.30 + 0.25 * sin(_t * 4.0))
		glow.border_color = Color("FFE08A")
		glow.set_border_width_all(6)
		glow.set_corner_radius_all(16)
		_slot.draw_style_box(glow, Rect2(Vector2.ZERO, _slot.size)))
	board.add_child(_slot)


## The middle of hollow i on the board.
func _hollow(i: int) -> Vector2:
	return FOOT + Vector2([3.22, 1.36, -1.36, -3.22][i % 4], -[4.34, 1.92][i / 4]) * U


func _start_round(question: Dictionary) -> void:
	super(question)
	for child in _slot.get_children():
		child.queue_free()
	var i := mini(_built, 7)
	_slot.visible = true
	_slot.position = _hollow(i) - _slot.size * 0.5
	_slot.move_to_front()
	var hands := HandsMark.new()
	hands.form = FORMS[i % 4]
	hands.size = Vector2(84, 26)
	hands.position = Vector2((_slot.size.x - 84) * 0.5, _slot.size.y * 0.5 - 26)
	_slot.add_child(hands)
	var word := Kit.label(ROOM_NAMES[FORMS[i % 4]], 26, Color("FFF3D2"), Color("4A2511"))
	word.position = Vector2(-10, _slot.size.y * 0.5 + 2)
	word.size = Vector2(_slot.size.x + 20, 36)
	_slot.add_child(word)


func _grow(i: int, from: Vector2) -> void:
	_slot.visible = false
	var to := _hollow(i)
	send(str(_current["correct"]), from, to, 1.5 * U / answer_size.x, func(tile: Tile) -> void:
		AudioManager.play_impact()
		joy(to)
		var leaf := _leaves[0 if to.x < FOOT.x else 1]     # (from now on it moves with the door)
		var at := tile.position
		tile.reparent(leaf, false)
		tile.position = at - leaf.position)


func _all_done() -> float:
	var open := create_tween()
	open.tween_interval(1.4)
	open.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_doel.call("say", "sh_door_open", "", 3.0))
	open.tween_method(func(f: float) -> void:
		for leaf in _leaves:
			leaf.scale.x = lerpf(1.0, 0.16, f)
			leaf.modulate = Color.WHITE.lerp(Color(0.72, 0.62, 0.52), f), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Light falls out, and Doel is the first one in.
	open.tween_callback(func() -> void:
		var light := Rays.new()
		light.size = Vector2(900, 900)
		light.position = FOOT - Vector2(0, 3.0 * U)
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		light.modulate.a = 0.0
		board.add_child(light)
		create_tween().tween_property(light, "modulate:a", 0.8, 0.5)
		stage.call("act", _doel3d, "WingCelebrate", 1.6)
		stage.call("act", _child3d, "Celebrate", 1.8))
	return 5.2


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _slot and _slot.visible:
		_slot.queue_redraw()
