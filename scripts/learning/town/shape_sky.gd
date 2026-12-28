extends "res://scripts/learning/town/shape_build.gd"
## নিজের আকাশ (2.14) - an empty night in a golden frame. Every right answer brings something for it: stars, a cloud, the moon, a firefly, mountains; the last fills it with
## little stars. The child puts them where it likes, at any time, and keeps the picture ("my_sky").

const KEY := "my_sky"
const FRAME := preload("res://assets/premium/ui/play/T_TownSkyframe.webp")
const IN := Rect2(364, 246, 932, 388)
## [name, picture, size, where it comes first (in the frame)]
const THINGS := [
	["star", "res://assets/premium/ui/rewards/R_star.png", Vector2(84, 84), Vector2(230, 90)], ["star_big", "res://assets/premium/ui/rewards/R_star.png", Vector2(132, 132), Vector2(560, 110)],
	["cloud", "res://assets/premium/ui/rewards/R_cloud.png", Vector2(170, 170), Vector2(390, 150)], ["moon", "res://assets/premium/ui/play/T_TownMoon.webp", Vector2(128, 128), Vector2(790, 90)],
	["firefly", "res://assets/premium/ui/rewards/R_firefly.png", Vector2(104, 104), Vector2(140, 300)], ["streak", "res://assets/premium/ui/play/T_TownStreak.webp", Vector2(180, 84), Vector2(90, 70)],
	["hills", "res://assets/premium/ui/play/T_TownHills.webp", Vector2(470, 169), Vector2(560, 304)],
]

var _sky: Control
var _have: Dictionary = {}              # name: Tile
var _kept: Dictionary = {}
var _starry := 0.0
var _go_on: Button
var _t := 0.0


func _ready() -> void:
	game_title = "নিজের আকাশ"
	kinds = ["room", "who"]
	first_line = "sh_sky"
	show_at = Vector2(236, 590)
	show_size = 150.0
	var kept: Variant = SaveManager.get_setting(KEY, {})
	_kept = kept if kept is Dictionary else {}
	super._ready()


func _build_thing() -> void:
	_sky = Control.new()
	_sky.position = IN.position
	_sky.size = IN.size
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(func() -> void: paint(_sky, IN.size, _starry, _t))
	board.add_child(_sky)
	add_picture(FRAME, Rect2(330, 214, 1000, 452))


## The night itself, before anything is put into it; `f` of the little stars are there.
static func paint(on: Control, size_: Vector2, f: float, t: float) -> void:
	on.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size_.x, 0), size_, Vector2(0, size_.y)]), PackedColorArray([Color("0B1340"), Color("0B1340"), Color("4C5BA8"), Color("4C5BA8")]))
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for k in 110:
		var at := Vector2(dice.randf(), dice.randf() * 0.86) * size_
		on.draw_circle(at, dice.randf_range(1.2, 3.4), Color(1, 1, 0.9, f * (0.6 + 0.35 * sin(t * 1.5 + k))), true, -1.0, true)
	if t > 0.0:                          # alive: a falling star now and then, fireflies over the land
		var g := fmod(t, 6.0) / 0.9
		if g < 1.0 and f > 0.5:
			var at := Vector2(0.15 + 0.5 * fmod(floorf(t / 6.0) * 0.37, 1.0), 0.10) * size_ + Vector2(0.26, 0.16) * size_ * g
			for k in 9:
				on.draw_circle(at - Vector2(0.011, 0.0068) * size_ * k, (4.6 - 0.45 * k) * size_.x / 932.0, Color(1.0, 0.96, 0.78, (1.0 - k / 9.0) * (1.0 - g)), true, -1.0, true)
		for k in 7:
			var at := Vector2(fmod(k * 0.157 + 0.03 * sin(t * 0.7 + k), 1.0), 0.80 + 0.07 * sin(t * 0.9 + k * 2.0)) * size_
			var glow := f * (0.45 + 0.45 * sin(t * 2.2 + k * 1.7))
			on.draw_circle(at, 11.0 * size_.x / 932.0, Color(0.85, 1.0, 0.45, 0.20 * glow), true, -1.0, true)
			on.draw_circle(at, 4.0 * size_.x / 932.0, Color(0.92, 1.0, 0.55, glow), true, -1.0, true)
	var land := PackedVector2Array([Vector2(0, size_.y)])
	for k in 33:
		land.append(Vector2(size_.x * k / 32.0, size_.y - 26.0 - 12.0 * sin(k * 0.5) - 5.0 * sin(k * 1.7)))
	land.append(size_)
	on.draw_colored_polygon(land, Color("1C3B46"))


## What the child has kept, as a still picture (the album of the last level shows it too).
static func picture(size_: Vector2, lives: bool = false) -> Control:
	var node := Control.new()
	node.size = size_
	node.clip_contents = true
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kept: Variant = SaveManager.get_setting(KEY, {})
	node.draw.connect(func() -> void: paint(node, size_, 1.0, Time.get_ticks_msec() / 1000.0 if lives else 0.0))
	if lives:
		var beat := Timer.new()
		beat.wait_time = 0.033
		beat.autostart = true
		beat.timeout.connect(node.queue_redraw)
		node.add_child(beat)
	var k := size_.x / IN.size.x
	for one: Array in THINGS:
		if kept is Dictionary and (kept as Dictionary).has(one[0]):
			var show_ := TextureRect.new()
			show_.texture = load(one[1])
			show_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			show_.size = one[2] * k
			show_.position = _place(kept[one[0]]) * k - show_.size * 0.5
			show_.mouse_filter = Control.MOUSE_FILTER_IGNORE
			node.add_child(show_)
			if lives and one[0] in ["cloud", "firefly"]:      # (the cloud wanders, the firefly dances)
				var home := show_.position
				var way := (Vector2(size_.x * 0.12, 0.0) if one[0] == "cloud" else Vector2(size_.x * 0.03, -size_.y * 0.07))
				var drift := show_.create_tween().set_loops()
				drift.tween_property(show_, "position", home + way, 9.0 if one[0] == "cloud" else 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				drift.tween_property(show_, "position", home - way, 18.0 if one[0] == "cloud" else 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				drift.tween_property(show_, "position", home, 9.0 if one[0] == "cloud" else 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return node


static func _place(kept: Variant) -> Vector2:
	return Vector2(float(kept[0]), float(kept[1])) if kept is Array and (kept as Array).size() == 2 else IN.size * 0.5


func _grow(i: int, from: Vector2) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if i < THINGS.size():
		var one: Array = THINGS[i]
		var thing := Tile.new().setup(load(one[1]), one[2])
		thing.put(from)
		thing.carries = true
		thing.set_meta("name", one[0])
		board.add_child(thing)
		_have[one[0]] = thing
		var to: Vector2 = IN.position + (_place(_kept[one[0]]) if _kept.has(one[0]) else one[3] as Vector2)
		thing.home = to - thing.size * 0.5
		thing.go_home(0.7)
		thing.dropped.connect(func(at: Vector2) -> void: _set_down(thing, at))
		thing.pressed.connect(func() -> void: thing.hop())
		var glad := create_tween()
		glad.tween_interval(0.7)
		glad.tween_callback(func() -> void: joy(to))
	else:
		create_tween().tween_property(self, "_starry", 1.0, 1.4)
		joy(IN.get_center())
	if i == rounds_total - 1:
		hold = true
		var on := create_tween()
		on.tween_interval(1.6)
		on.tween_callback(_let_play)


func _word_rects() -> Array[Rect2]:
	return super() + ([board.get_transform() * IN.grow(30.0)] as Array[Rect2])


func _set_down(thing: Tile, at: Vector2) -> void:
	thing.put(at.clamp(IN.position + Vector2(30, 30), IN.end - Vector2(30, 30)))
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_keep()


func _keep() -> void:
	for name_: String in _have:
		var at: Vector2 = (_have[name_] as Tile).home + (_have[name_] as Tile).size * 0.5 - IN.position
		_kept[name_] = [at.x, at.y]
	SaveManager.set_setting(KEY, _kept)


func _let_play() -> void:
	_retask("নিজের মতো করে সাজাও")
	_doel.call("say", "sh_sky_done", "", 4.0)
	create_tween().tween_property(_tray, "modulate:a", 0.0, 0.4)
	_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
	_go_on.name = "Go"
	_go_on.position = Vector2(715, 740)
	_go_on.pressed.connect(func() -> void:
		if _go_on.visible:
			_go_on.visible = false
			_keep()
			_round_done())
	board.add_child(_go_on)
	var look := Kit.PillButton.new().setup("বড় করে দেখি", "blue", Vector2(330, 100), 40) as Button
	look.name = "Look"
	look.position = Vector2(364, 740)
	look.pressed.connect(_show_large)
	board.add_child(look)
	# The night grows: more room for small fingers now that no answers lie below.
	var grow := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	board.pivot_offset = Vector2(830, 440)
	grow.tween_property(board, "scale", board.scale * 1.12, 0.8)


## The whole picture as large as the screen, alive; a touch goes back.
func _show_large() -> void:
	_keep()
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var veil := Control.new()
	veil.name = "Large"
	veil.size = BASE_SIZE
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(veil)
	var back := ColorRect.new()
	back.color = Color("0B1340")
	back.position = Vector2(-800, -450)
	back.size = Vector2(3200, 1800)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(back)
	var pic := picture(Vector2(1600, 666), true)
	pic.position = Vector2(0, 234)
	veil.add_child(pic)
	veil.modulate.a = 0.0
	create_tween().tween_property(veil, "modulate:a", 1.0, 0.5)
	veil.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			veil.queue_free())


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _sky:
		_sky.queue_redraw()


func right_move() -> Array:
	if _go_on:
		return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO] if _go_on.visible else ["", Vector2.ZERO, Vector2.ZERO]
	return super()
