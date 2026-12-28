extends "res://scripts/learning/stages/scene.gd"
## IsleReveal - the map in the blue book fills (3.28): one island after the other lights up, as one has been there, a dotted golden way runs on, and where nothing was an eighth shows.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
const BOOK := preload("res://assets/premium/ui/play/T_TownBook.webp")
## The way over the two pages, from the lower left to the upper right.
const PLACES: Array[Vector2] = [Vector2(300, 660), Vector2(420, 470), Vector2(360, 290), Vector2(620, 330), Vector2(680, 590), Vector2(920, 640), Vector2(980, 380), Vector2(1270, 330)]
const PICTURES := ["isle_link", "isle_leaf", "isle_wheel", "isle_clock", "isle_mill", "isle_lantern", "isle_compass"]
var stage: Control
var place: Node3D
var _map: Control
var _far := 0.0                          # how many islands are lit (whole and part)


func _build() -> void:
	stage = _stage()
	TownArea.next_state = {"path": 1, "lift": 1, "car": 1, "compass": 1, "hour": 1.0}
	place = TownArea.new()
	place.setup(stage, "cloud")
	stage.call("look", Vector3(15.0, 16.0, -6.6), Vector3(15.0, 15.4, -14.0), 48.0)
	place.hero.position = Vector3(12.9, 13.3, -11.2)
	place.doel.position = Vector3(17.2, 13.3, -11.2)


func _play() -> void:
	_doel.set("show_bird", false)
	await _wait(0.5)
	_map = Control.new()
	_map.size = Vector2(1600, 900)
	_map.pivot_offset = _map.size * 0.5
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map.draw.connect(_draw_map)
	_map.position.y = -52.0
	_map.scale = Vector2.ONE * 0.92
	_root.add_child(_map)
	for i in PICTURES.size():
		var own := "res://assets/premium/ui/rewards/R_%s.png" % PICTURES[i]
		if ResourceLoader.exists(own):
			var pic := TextureRect.new()
			pic.texture = load(own)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.size = Vector2(116, 116)
			pic.pivot_offset = pic.size * 0.5
			pic.position = PLACES[i] - pic.size * 0.5
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pic.scale = Vector2.ZERO
			pic.name = "Isle%d" % i
			_map.add_child(pic)
	_map.modulate.a = 0.0
	create_tween().tween_property(_map, "modulate:a", 1.0, 0.4)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	await _wait(0.9)
	_doel.call("set_home", Vector2(250, 800))
	_doel.set("bubble_offset", Vector2(-190, -150))
	_caption("দোয়েল", "c28_map", 3.4)
	for i in 7:
		if _over or not is_inside_tree():
			return
		create_tween().tween_property(self, "_far", float(i + 1), 0.6)
		var pic := _map.get_node_or_null("Isle%d" % i) as Control
		if pic:
			create_tween().tween_property(pic, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		await _wait(0.75)
	create_tween().tween_property(self, "_far", 8.0, 1.6)
	await _wait(1.8)
	AudioManager.play_coin_sound()
	await _wait(2.2)
	_end(finished)


func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_map):
		_map.queue_redraw()


func _draw_map() -> void:
	_map.draw_texture_rect(BOOK, Rect2(130, 100, 1340, 740), false)
	for i in 8:
		var on := clampf(_far - i, 0.0, 1.0)
		if i > 0:                            # the way from the one before
			var a := PLACES[i - 1]
			var b := PLACES[i]
			var many := int(a.distance_to(b) / 26.0)
			for k in range(3, many - 2):
				if float(k) / many < on:
					var p := a.lerp(b, float(k) / many) + (b - a).orthogonal().normalized() * 26.0 * sin(PI * k / many)
					_map.draw_circle(p, 7.0, Color("C98A1E"), true, -1.0, true)
					_map.draw_circle(p, 4.6, Color("FFD75E"), true, -1.0, true)
		var hue := Color(Plan.ISLANDS[i][1]) if i < 7 else Color("8A93A8")
		if i < 7:
			_map.draw_circle(PLACES[i], 66.0, Color(hue, 0.18 + 0.30 * on), true, -1.0, true)
			_map.draw_arc(PLACES[i], 66.0, 0.0, TAU, 48, Color(Color("E8A92B"), on), 6.0, true)
		elif on > 0.0:                      # (the eighth: a shape in the mist, no more)
			var glow := 0.5 + 0.12 * sin(_t * 2.4)
			_map.draw_circle(PLACES[7], 104.0 * on, Color(1.0, 0.88, 0.5, 0.30 * glow), true, -1.0, true)
			var c := PLACES[7] + Vector2(0, 30)
			_map.draw_colored_polygon(PackedVector2Array([c + Vector2(-84, 0), c + Vector2(-52, -34), c + Vector2(-30, -30), c + Vector2(-8, -72), c + Vector2(16, -52), c + Vector2(34, -60), c + Vector2(62, -22), c + Vector2(86, 0)]), Color(hue, 0.85 * on))
			for k in 4:
				_map.draw_circle(c + Vector2(-66 + 44 * k, 4), 24.0, Color(1, 1, 1, 0.75 * on), true, -1.0, true)
