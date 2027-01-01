extends "res://scripts/learning/stages/scene.gd"
## TownDone - the last page of stage 2: the whole town at night from above, its quarters lit, the words of joy, what the child has really done and made, and the ways on:
## the farewell once more, a look round the town (a touch on a quarter, and the eye goes there), or on. TownFarewell plays before it.

const TownAir = preload("res://scripts/learning/town/town_air.gd")
const Map = preload("res://scripts/learning/town/town_map.gd")
const Keys = preload("res://scripts/learning/town/town_keys.gd")
const Certificate = preload("res://scripts/learning/town/town_certificate.gd")
const Wheel = preload("res://scripts/learning/town/last_wheel.gd")
const MyBook = preload("res://scripts/learning/town/shape_mybook.gd")
const ShapeGame = preload("res://scripts/learning/town/shape_game.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Plan = preload("res://scripts/learning/town/town_plan.gd")

var stage: Control
var place: Node3D
var board: Control:                    # (what a test touches)
	get:
		return _root
var _panel: Control
var _spots: Array[Control] = []
var _view: Array = Map.EYE
var _page_at := 0.0
const NIGHT_GRASS := Color(0.62, 0.70, 0.86)
var _unlit: Array[Node3D] = []        # lamps that wait for their quarter
var _is_lit: Dictionary = {}           # the quarters that shine
var _seen := false                     # a quarter has been looked at from near
var _near := -1                        # the quarter that is looked at (-1: the whole town)


func _night_town() -> void:
	place = TownAir.build(stage, true)
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.36, 0.44, 0.76)      # moonlight: blue, and dark enough that a lit quarter is seen to be lit
	stage.env.ambient_light_energy = 0.72
	stage.sun.light_color = Color("9FB8FF")
	stage.sun.light_energy = 0.30
	_unlit.clear()
	for node in place.get_children() + stage.world.get_children():      # the lamps of the quarters wait until their quarter lights up; the grass is blue-grey
		if node is MeshInstance3D and node.has_meta("strong"):
			node.visible = false
			_unlit.append(node)
		elif node is MeshInstance3D and str(node.get_meta("kind", "")) == "town_map_land":
			TownAir.tint(node, NIGHT_GRASS)
	stage._sky_material.ground_horizon_color = Color("22305A")      # (night to the edge of the world, not dark grass)
	stage._sky_material.ground_bottom_color = Color("101B3C")
	_is_lit.clear()


## Whether quarter i is really done (all its levels passed): only then it shines.
func _lit(i: int) -> bool:
	var area: String = Keys.PLACES[i][0]
	var first := Plan.first(area)
	for k in (Plan.area(area)["levels"] as Array).size():
		if not preload("res://scripts/learning/journey.gd").is_passed(Plan.level_id(first + k + 1)):
			return false
	return true


func _at(i: int) -> Vector3:
	return Map.AT[Keys.PLACES[i][0]]


## Quarter i lights up: a warm lake of light on its sign of the town, its lamps, and a golden ring that runs outwards. at_once: it stands there, without the show.
func _light(i: int, at_once: bool = false) -> void:
	_is_lit[i] = true
	var at := _at(i) + Vector3(0.0, 1.0, -1.6)
	var big: MeshInstance3D = place.add_glow(at, Vector2(11.0, 8.4), Color("FFB84A"), false, null, 0.85)
	var lamps: Array = []
	for k in 7:
		lamps.append(at + Vector3(2.7 * cos(k * 0.9), 0.4 + 0.3 * (k % 2), 1.9 * sin(k * 0.9)))
	place.add_glows(lamps, 1.7)
	for lamp_ in _unlit:                     # its own lamps, and a window in each of its houses
		if is_instance_valid(lamp_) and _nearest(lamp_.position) == i:
			lamp_.visible = true
	var windows: Array = []
	for one: Array in Map.THINGS:
		if str(one[1]) in HOUSES and _nearest(Vector3(one[2], 0.0, one[3])) == i:
			for side: float in [-0.5, 0.5]:
				windows.append(Vector3(float(one[2]) + side * 1.5 * float(one[4]), 1.7 * float(one[4]) + 0.5, float(one[3]) + 1.7 * float(one[4])))
	if not windows.is_empty():
		place.add_glows(windows, 1.9)
	if at_once:
		return
	big.scale = Vector3.ONE * 0.1
	create_tween().tween_property(big, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var wave: MeshInstance3D = place.add_glow(_at(i) + Vector3(0.0, 0.35, -0.6), Vector2(3.0, 3.0), Color("FFD98A"), true, null, 0.8)
	var out := create_tween().set_parallel()
	out.tween_property(wave, "scale", Vector3.ONE * 3.6, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	out.tween_method(func(f: float) -> void: (wave.material_override as ShaderMaterial).set_shader_parameter("strong", f), 0.8, 0.0, 1.1)
	out.chain().tween_callback(wave.queue_free)
	place.sparkle(at + Vector3(0.0, 1.6, 0.0), 14)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)


const HOUSES := ["town_house_a", "town_house_b", "town_house_c", "town_stall", "town_ink_stall", "town_binder_stall", "town_wood_stall", "town_arcade", "town_pavilion"]


## The quarter that lies nearest.
func _nearest(at: Vector3) -> int:
	var best := 0
	for i in 6:
		if _at(i).distance_squared_to(at) < _at(best).distance_squared_to(at):
			best = i
	return best


## A little light runs along the road to the next quarter, and the lamps of the road stay on behind it.
func _road_light(i: int, at_once: bool = false) -> void:
	var from: int = Map.STOP[Keys.PLACES[i][0]]
	var to: int = Map.STOP[Keys.PLACES[i + 1][0]]
	var way: Array = []
	for k in range(from, to):
		for f in 3:
			var p := Map.ROAD[k].lerp(Map.ROAD[k + 1], f / 3.0)
			way.append(Vector3(p.x, 0.45, p.y))
	if way.is_empty():
		return
	var lamps: MultiMeshInstance3D = place.add_glows(way, 0.9)
	if at_once:
		return
	lamps.multimesh.visible_instance_count = 0
	var runner: MeshInstance3D = place.add_glow(way[0], Vector2(1.9, 1.9), Color("FFE7A0"), false, null, 1.0)
	var run := create_tween()
	run.tween_method(func(f: float) -> void:
		var at := f * (way.size() - 1)
		runner.position = (way[int(at)] as Vector3).lerp(way[mini(int(at) + 1, way.size() - 1)], fposmod(at, 1.0))
		lamps.multimesh.visible_instance_count = int(at) + 1, 0.0, 1.0, 0.6)
	run.tween_callback(runner.queue_free)


## All that can shine shines: the dome over the town, and the night is a little brighter.
func _crown() -> void:
	for i in 6:
		if not _is_lit.has(i):
			return
	place.add_glow(Vector3(-0.5, 7.4, -14.6), Vector2(13.0, 11.0), Color("FFCF70"), false, null, 0.8)
	create_tween().tween_property(stage.env, "ambient_light_energy", 0.79, 1.2)


func _celebrate() -> void:
	_page_at = _t
	AudioManager.play_coin_sound()
	KidUI.add_confetti(_root, 40)
	var head := Control.new()
	head.name = "Head"
	head.position = Vector2(200, 22)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(Kit.patch("pill_cream", Vector2(1200, 176), Vector2.ZERO))
	for one: Array in [["মাশাআল্লাহ!", 62, 4.0, Color("B7791F")], [VoiceLines.text("town_done").trim_prefix(Lang.t("মাশাআল্লাহ!") + " "), 46, 80.0, Kit.GREEN]]:
		var line := Kit.label(one[0], one[1], one[3])
		line.position = Vector2(0, one[2])
		line.size = Vector2(1200, 84)
		head.add_child(line)
	head.pivot_offset = Vector2(600, 88)
	head.scale = Vector2.ONE * 0.3
	_root.add_child(head)
	create_tween().tween_property(head, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	VoiceLines.play_next("town_done")           # (the words stand on the pill already)
	_panel = Control.new()
	_panel.size = Vector2(1120, 250)
	_panel.position = Vector2(240, 446)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_panel)
	# What was really done (the same numbers as on the certificate), and the child's own book.
	var done := Certificate.progress()
	var all := [["star", done[5], 3 * int(done[4]), "তারা"], ["town_medal", done[3], done[4], "লেভেল"], ["letter_book", done[0], done[2], "চেহারার সঙ্গে পরিচয়"], ["", 0, 0, "আমার নিজের বই"]]
	for i in 4:
		var card := Panel.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), Color("F2C14E"), 5, 28))
		card.size = Vector2(262, 246)
		card.position = Vector2(286 * i, 0)
		card.pivot_offset = card.size * 0.5
		if i < 3:
			var icon := TextureRect.new()
			icon.texture = load("res://assets/premium/ui/rewards/R_%s.png" % all[i][0])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.size = Vector2(104, 104)
			icon.position = Vector2(79, 14)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(icon)
			var number := Kit.label("", 50, Kit.GREEN)
			number.name = "Number"
			var count := func(f: float) -> void:
				if is_instance_valid(number):    # (the page may be gone)
					number.text = "%s/%s" % [KidUI.bn(roundi(f)), KidUI.bn(all[i][2])]
			count.call(0.0)
			create_tween().tween_method(count, 0.0, float(all[i][1]), 0.9).set_delay(0.7 + 0.35 * i)      # (counted up to what is saved)
			number.position = Vector2(0, 118)
			number.size = Vector2(262, 68)
			card.add_child(number)
		else:
			var light := ShapeGame.Rays.new()      # (a soft light behind the child's own book)
			light.size = Vector2(420, 420)
			light.position = Vector2(131, 96)
			light.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(light)
			card.clip_contents = true
			var book := MyBook.picture(Vector2(222, 126))
			book.position = Vector2(20, 34)
			card.add_child(book)
		var words := Kit.label(all[i][3], 27, Color("6B4A1E"))
		words.position = Vector2(0, 186)
		words.size = Vector2(262, 46)
		card.add_child(words)
		card.scale = Vector2.ZERO
		_panel.add_child(card)
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.4 + 0.35 * i)
	# What sits firmly only grows over days (Mastery): said as an invitation, never as something missing.
	if done[1] < done[2]:
		var better := Control.new()
		better.name = "Better"
		better.position = Vector2(520, 700)
		better.mouse_filter = Control.MOUSE_FILTER_IGNORE
		better.add_child(Kit.patch("pill_cream", Vector2(560, 60), Vector2.ZERO))
		var words := Kit.label(VoiceLines.text("fw_better"), 31, Color("6B4A1E"))
		words.position = Vector2(0, 5)
		words.size = Vector2(560, 46)
		better.add_child(words)
		_root.add_child(better)
	for one: Array in [["Again", "বিদায়ের মুহূর্ত আবার দেখি", "cream", 120.0, 540.0, 34, _again], ["Round", "নগরী ঘুরে দেখি", "blue", 684.0, 390.0, 40, _look_round], ["Go", "সামনে চলো" if not get("replay") else "শেষ", "green", 1098.0, 380.0, 44, _go_on]]:
		var button: Button = Kit.PillButton.new().setup(one[1], one[2], Vector2(one[4], 104), one[5], "s_arrow" if one[0] == "Go" else "", true)
		button.name = one[0]
		button.position = Vector2(one[3], 772)
		if one[2] == "cream":
			button.word.add_theme_color_override("font_color", Kit.GREEN)
			button.word.add_theme_constant_override("outline_size", 0)
			button.word.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		button.pressed.connect(one[6])
		_root.add_child(button)


func _again() -> void:
	pass


func _go_on() -> void:
	_end(finished)


## The page goes, the town stays.
func _clear_page() -> void:
	for id: String in ["Head", "Better", "Again", "Round", "Go"]:
		var node := _root.get_node_or_null(id)
		if node:
			node.name = id + "_gone"
			node.queue_free()
	if _panel and is_instance_valid(_panel):
		_panel.queue_free()
	_panel = null
	for spot in _spots:
		spot.queue_free()
	_spots.clear()
	_near = -1


## The town once more: every quarter can be touched.
func _look_round() -> void:
	for id: String in ["Round", "Again", "Better"]:
		var node := _root.get_node_or_null(id) as Control
		if node:
			node.visible = false
	(_root.get_node("Go") as Control).position = Vector2(1310, 800)      # (out of the way of the quarters)
	(_root.get_node("Go") as Control).scale = Vector2.ONE * 0.68
	_panel.visible = false
	AudioManager.play_ui_sound(AudioManager.ui_open)
	for i in 6:
		var spot: Control = ShapeGame.Tile.new().setup(ShapeGame.CHIP, Vector2(120, 120))
		var icon := TextureRect.new()
		icon.texture = load("res://assets/premium/ui/rewards/R_%s.png" % Wheel.FIELDS[i][0])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.size = Vector2(76, 76)
		icon.position = Vector2(22, 20)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spot.add_child(icon)
		var words := str(Keys.PLACES[i][1])
		var wide := Kit.font().get_string_size(Lang.t(words), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 44.0
		spot.add_child(Kit.patch("pill_cream", Vector2(wide, 58), Vector2(60.0 - wide * 0.5, 108)))
		var label := Kit.label(words, 28)
		label.position = Vector2(60.0 - wide * 0.5, 112)
		label.size = Vector2(wide, 42)
		spot.add_child(label)
		spot.connect("pressed", _visit.bind(i))
		_root.add_child(spot)
		_spots.append(spot)


## The eye goes down to a quarter; the next touch on it brings the whole town back.
func _visit(i: int) -> void:
	_near = -1 if _near == i else i
	_seen = true
	var to: Array = Map.EYE if _near < 0 else [_at(i) + Vector3(0.6, 7.0, 10.5), _at(i) + Vector3(0.0, 0.8, -1.6), 40.0]
	_look(stage, _view, to, 1.3)
	_view = to
	if _near >= 0:
		place.sparkle(_at(i) + Vector3(0.0, 2.4, -1.4), 24)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)


func _process(delta: float) -> void:
	super(delta)
	for i in _spots.size():
		var at: Vector2 = _root.get_transform().affine_inverse() * (stage.call("project", _at(i) + Vector3(0.0, 1.6, 0.0)) as Vector2)
		_spots[i].position = at - _spots[i].size * 0.5
		_spots[i].visible = _near < 0 or _near == i
		_spots[i].set("glow", 0.5 + 0.4 * sin(_t * 3.0 + i) if _near < 0 else 0.0)
		_spots[i].queue_redraw()


## (For the tests: once round the town, one quarter from near, then on.)
func right_move() -> Array:
	var round_ := _root.get_node_or_null("Round") as Control
	if round_ == null:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if round_.visible and _t - _page_at < 3.4:      # (the words are read first)
		return ["", Vector2.ZERO, Vector2.ZERO]
	if round_.visible:
		return ["tap", round_.position + round_.size * 0.5, Vector2.ZERO]
	if _spots.size() == 6 and not _seen:
		return ["tap", _spots[3].position + _spots[3].size * 0.5, Vector2.ZERO]
	var on := _root.get_node("Go") as Control
	return ["tap", on.position + on.size * on.scale * 0.5, Vector2.ZERO]
