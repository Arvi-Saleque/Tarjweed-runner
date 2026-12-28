extends "res://scripts/learning/stages/scene.gd"
## নগরীর অভিযান সম্পন্ন (after 2.24) - the whole town at night from above: one after the other its six quarters light up, then the words of joy, what the child has done and
## made, and two ways on: look round the town once more (a touch on a quarter, and the eye goes there), or go on. » passes it at any time.

const TownAir = preload("res://scripts/learning/town/town_air.gd")
const Map = preload("res://scripts/learning/town/town_map.gd")
const Keys = preload("res://scripts/learning/town/town_keys.gd")
const Certificate = preload("res://scripts/learning/town/town_certificate.gd")
const Wheel = preload("res://scripts/learning/town/last_wheel.gd")
const MyBook = preload("res://scripts/learning/town/shape_mybook.gd")
const ShapeGame = preload("res://scripts/learning/town/shape_game.gd")
const WORDS := "অভিনন্দন! তুমি জ্ঞানের নগরীর অভিযান সম্পন্ন করেছ!"

var stage: Control
var place: Node3D
var board: Control:                    # (what a test touches)
	get:
		return _root
var _panel: Control
var _spots: Array[Control] = []
var _view: Array = Map.EYE
var _seen := false                     # a quarter has been looked at from near
var _near := -1                        # the quarter that is looked at (-1: the whole town)


func _build() -> void:
	stage = _stage()
	place = TownAir.build(stage, true)
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.52, 0.58, 0.86)
	stage.env.ambient_light_energy = 0.9
	stage.sun.light_energy = 0.36


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1420, 700))
	await _wait(0.6)
	for i in 6:
		if _over:
			return
		_light(i)
		await _wait(0.55)
	if _over:
		return
	_celebrate()
	VoiceLines.play("town_done")           # (the words stand on the pill already)


func _at(i: int) -> Vector3:
	return Map.AT[Keys.PLACES[i][0]]


## Quarter i lights up: a warm lake of light, sparks, and its lamps.
func _light(i: int) -> void:
	var at := _at(i) + Vector3(0.0, 1.0, -1.6)
	var big: MeshInstance3D = place.add_glow(at, Vector2(12.0, 9.0), Color("FFB84A"), false, null, 0.85)
	big.scale = Vector3.ONE * 0.1
	create_tween().tween_property(big, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for k in 5:
		place.add_glow(at + Vector3(2.6 * cos(k * 1.26), 0.5, 1.9 * sin(k * 1.26)), Vector2(1.7, 1.7), Color("FFE7A0"), false, null, 1.0)
	place.sparkle(at + Vector3(0.0, 1.6, 0.0), 26)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)


func _celebrate() -> void:
	AudioManager.play_coin_sound()
	KidUI.add_confetti(_root, 70)
	var head := Control.new()
	head.position = Vector2(155, 26)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(Kit.patch("pill_cream", Vector2(1290, 124), Vector2.ZERO))
	var line := Kit.label(WORDS, 50, Kit.GREEN)
	line.position = Vector2(0, 20)
	line.size = Vector2(1290, 84)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(line)
	head.pivot_offset = Vector2(645, 62)
	head.scale = Vector2.ONE * 0.3
	_root.add_child(head)
	create_tween().tween_property(head, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_panel = Control.new()
	_panel.size = Vector2(1120, 250)
	_panel.position = Vector2(240, 470)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_panel)
	# What was really done (the same numbers as on the certificate), and the child's own book.
	var done := Certificate.progress()
	var all := [["star", "%s/%s" % [KidUI.bn(done[5]), KidUI.bn(3 * int(done[4]))], "তারা"], ["town_medal", "%s/%s" % [KidUI.bn(done[3]), KidUI.bn(done[4])], "লেভেল"],
		["letter_book", "%s/%s" % [KidUI.bn(done[0]), KidUI.bn(done[2])], "চেহারার সঙ্গে পরিচয়"], ["", "", "আমার নিজের বই"]]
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
			var number := Kit.label(all[i][1], 50, Kit.GREEN)
			number.position = Vector2(0, 118)
			number.size = Vector2(262, 68)
			card.add_child(number)
		else:
			var book := MyBook.picture(Vector2(222, 126))
			book.position = Vector2(20, 34)
			card.add_child(book)
		var words := Kit.label(all[i][2], 27, Color("6B4A1E"))
		words.position = Vector2(0, 186)
		words.size = Vector2(262, 46)
		card.add_child(words)
		card.scale = Vector2.ZERO
		_panel.add_child(card)
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3 + 0.18 * i)
	var round_: Button = Kit.PillButton.new().setup("নগরী ঘুরে দেখি", "blue", Vector2(430, 108), 42)
	round_.name = "Round"
	round_.position = Vector2(330, 756)
	round_.pressed.connect(_look_round)
	_root.add_child(round_)
	var on: Button = Kit.PillButton.new().setup("সামনে চলো", "green", Vector2(430, 108), 44, "s_arrow", true)
	on.name = "Go"
	on.position = Vector2(840, 756)
	on.pressed.connect(func() -> void: _end(finished))
	_root.add_child(on)


## The town once more: every quarter can be touched.
func _look_round() -> void:
	(_root.get_node("Round") as Control).visible = false
	(_root.get_node("Go") as Control).position = Vector2(1290, 786)      # (out of the way of the quarters)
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
		var wide := Kit.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 44.0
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
	if round_.visible and _t < 9.0:          # (the words are read first)
		return ["", Vector2.ZERO, Vector2.ZERO]
	if round_.visible:
		return ["tap", round_.position + round_.size * 0.5, Vector2.ZERO]
	if _spots.size() == 6 and not _seen:
		return ["tap", _spots[3].position + _spots[3].size * 0.5, Vector2.ZERO]
	var on := _root.get_node("Go") as Control
	return ["tap", on.position + on.size * on.scale * 0.5, Vector2.ZERO]
