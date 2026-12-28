extends "res://scripts/learning/town/book_scene.gd"
## মাঝপথের উৎসব (2.12) - half of the town is done. The child's own book opens: a picture for each of the twelve levels, as they were won. Then the sun goes
## down over the garden, the lamps are lit, and the inventor calls to the tower of the stars.

const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")


func _build() -> void:
	area = "garden"
	super()
	place.hero.position = Vector3(-2.6, 0.0, 4.4)
	place.hero.rotation.y = 0.3
	place.doel.position = Vector3(-1.2, 0.0, 5.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	await _say("t12_half", 4.0)
	await open_book(Vector2(800, 760))
	for i in 12:
		if _over:
			return
		var thing: Array = Rewards.DEFS["c_s2_l%02d" % (i + 1)]
		var at := Vector2([1250.0, 1075.0, 900.0, 700.0, 525.0, 350.0][i % 6], 350.0 + 290.0 * (i / 6))
		var picture := TextureRect.new()
		picture.texture = OwnThings.picture(self, "c_s2_l%02d" % (i + 1))      # (what the child made itself)
		if picture.texture == null:
			picture.texture = load("res://assets/premium/ui/rewards/R_%s.png" % thing[3])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.size = Vector2(150, 150)
		picture.position = at - picture.size * 0.5
		picture.pivot_offset = picture.size * 0.5
		picture.scale = Vector2.ONE * 0.2
		book.add_child(picture)
		create_tween().tween_property(picture, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var word := Kit.label(str(thing[1]), 22, Kit.GREEN)
		word.position = at + Vector2(-88, 80)
		word.size = Vector2(176, 40)
		book.add_child(word)
		_things.append([picture, str(thing[1]), at])
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		await _wait(0.55)
	_doel.call("say", "t12_pages", "", 3.6)
	_open_now = true                       # touched, a thing comes near with its name; the green arrow goes on
	var on := Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true) as Button
	on.name = "Go"
	on.position = Vector2(1330, 770)
	on.pressed.connect(func() -> void: _open_now = false)
	_root.add_child(on)
	_go_on = on
	while _open_now and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over or not is_inside_tree():
		return
	on.queue_free()
	_go_on = null
	_put_back()
	create_tween().tween_property(book, "modulate:a", 0.0, 0.5)
	create_tween().tween_method(func(f: float) -> void: stage.call("set_mood", "evening", f), 0.0, 0.12, 2.6)
	_look(stage, [Vector3(0.0, 4.6, 14.6), Vector3(-1.0, 1.7, 0.0), 38.0], [Vector3(0.4, 4.6, 14.6), Vector3(-1.6, 5.4, -8.0), 42.0], 3.0)
	await _wait(1.2)
	# The tower of the stars, far off on its rock: its windows are lit first, then the first stars.
	place.put("town_dome", Vector3(-7.4, 5.2, -30.0), 2.3, 0.25, stage.world)
	place.put("town_house_c", Vector3(-7.4, -4.6, -31.0), 1.25, 0.25, stage.world)
	place.add_glow(Vector3(-7.0, 9.4, -25.0), Vector2(16.0, 16.0), Color("FFC65A"), false, null, 0.75)
	for k in 9:
		place.add_glow(Vector3(-26.0 + 6.4 * k, 20.0 + 3.0 * sin(k * 2.3), -44.0), Vector2(1.5, 1.5), Color("FFF6D8"), false, null, 0.9)
	for at: Vector3 in [Vector3(4.0, 2.4, -2.0), Vector3(-5.0, 2.4, -3.0), Vector3(8.0, 3.4, -3.6), Vector3(0.0, 3.0, -9.0)]:
		place.add_glow(at, Vector2(2.6, 2.6), Color("FFC65A"), false, null, 0.8)
	await _tell("আবিষ্কারক চাচা", "t12_night", 5.0)
	_hush_teller()
	_end(finished)


var _things: Array = []                # [picture, name, place]
var _open_now := false
var _go_on: Button
var _near: Control


func _input(event: InputEvent) -> void:
	if not _open_now or not (event is InputEventMouseButton and event.pressed):
		return
	var at: Vector2 = book.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if _near:
		_put_back()
		return
	for one: Array in _things:
		if (one[2] as Vector2).distance_to(at) < 95.0:
			_show_near(one)
			return


## The thing large in the middle, on a cream card, its name under it.
func _show_near(one: Array) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	_near = Control.new()
	_near.size = Vector2(560, 560)
	_near.position = Vector2(800, 500) - _near.size * 0.5
	_near.pivot_offset = _near.size * 0.5
	_near.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(_near)
	var card := Panel.new()
	card.size = _near.size
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF3"), Color("F2B63C"), 10, 44, 0))
	_near.add_child(card)
	var light := ShapeGame.Rays.new()
	light.size = Vector2(620, 620)
	light.position = Vector2(280, 240)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_near.add_child(light)
	var big := TextureRect.new()
	big.texture = (one[0] as TextureRect).texture
	big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	big.size = Vector2(380, 380)
	big.position = Vector2(90, 50)
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_near.add_child(big)
	var word := Kit.label(one[1], 46, Kit.GREEN)
	word.position = Vector2(0, 446)
	word.size = Vector2(560, 80)
	_near.add_child(word)
	_near.scale = Vector2.ONE * 0.3
	create_tween().tween_property(_near, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _put_back() -> void:
	if _near:
		_near.queue_free()
		_near = null


## The test's bot asks for this.
func right_move() -> Array:
	if _go_on == null:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO]


var board: Control:
	get: return _root
