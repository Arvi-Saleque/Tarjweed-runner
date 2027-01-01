extends Control
## LetterGarden - "অক্ষরের বাগান": the child's own garden in the yard of a village house, a plant for
## every letter. Four corners of the garden with seven letters each, in the order of the letters and
## from right to left. Every right answer in a game or a run lets its plant grow (GardenPlants):
## seed, seedling, big plant, bud, flower. Nothing ever withers.
##
## What has grown since the last visit grows before the child's eyes. Touching a plant says its
## letter; it sways, and Doel comes to sit beside it. When all 28 are in flower there is a feast.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Plants = preload("res://scripts/ui/garden_plants.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const Animals = preload("res://scripts/world/animals.gd")
const StarBurst = preload("res://scripts/ui/star_burst.gd")

const CORNERS := 4
const EACH := 7
const EYE := Vector3(0.2, 4.7, 10.2)
const LOOK := Vector3(0.2, 1.22, -0.4)
const FOV := 38.0
const BACK_BED := Vector3(1.75, 0.0, -2.2)
const FRONT_BED := Vector3(1.42, 0.0, 1.6)
## (The back one is higher; the front one shorter: its plants stand between the boards behind.)
const BEDS := {BACK_BED: 0.90, FRONT_BED: 0.70}
const SOIL := 0.34
const HERO := Vector3(-3.95, 0.0, 1.5)
const PERCH := Vector3(-2.75, 0.44, 3.0)
const TREES: Array = [
	["village", "house_mud_a", Vector3(-7.6, 0.0, -4.6), 1.15, 0.62], ["nature", "banana", Vector3(-3.9, 0.0, -6.6), 1.2, 0.3], ["nature", "bush_pink", Vector3(-4.7, 0.0, -3.0), 1.1, 0.7], ["nature", "bush_hibiscus", Vector3(-8.6, 0.0, 0.6), 1.1, 1.2],
	["nature", "mango", Vector3(9.6, 0.0, -10.4), 1.5, 0.4], ["nature", "coconut", Vector3(4.6, 0.0, -13.0), 1.25, 2.6], ["nature", "coconut_b", Vector3(-1.4, 0.0, -14.4), 1.2, 0.2], ["village", "house_tin_b", Vector3(8.0, 0.0, -18.0), 1.05, -0.3],
	["nature", "krishnachura", Vector3(1.6, 0.0, -20.0), 1.4, 2.4], ["village", "haystack", Vector3(-3.0, 0.0, -18.0), 1.1, 0.0], ["nature", "banana", Vector3(8.4, 0.0, -4.8), 1.15, 1.3], ["nature", "bush_hibiscus", Vector3(7.6, 0.0, 3.4), 0.9, 0.4],
]

var corner: int = 0
var _root: Control
var _left_edge: Control
var _right_edge: Control
var _stage: Control
var _low: bool = false
var _sleep: float = 0.0
var _letters: Array[Dictionary] = []
var _seen: Dictionary = {}
var _spots: Array[Dictionary] = []     # this corner: {"id", "index", "node", "button", "sign", "grown"}
var _hero: Node3D
var _doel: Node3D
var _fly: Tween
var _count: Label
var _hint: Label
var _next: Button
var _prev: Button
var _going: bool = false
var _press_x: float = INF
var _swiped: int = -1
var _ticket: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_low = GraphicsSettings.get_level() == "low"
	_letters = ListenManager.get_all_letters()
	# (The first visit since this garden is here: what stands, stands; nothing "grows" again.)
	_seen = Plants.seen()
	if SaveManager.get_setting(Plants.SEEN_KEY, null) == null:
		for entry in _letters:
			_seen[str(entry["id"])] = Plants.growth(str(entry["id"]))
	corner = _first_with_news()
	_build_garden()
	_root = KidUI.make_screen(self, Color(0.0, 0.1, 0.0, 0.0))
	_build()
	resized.connect(_fit)
	_plant()
	_fit()
	KidUI.open_screen(self, _root)
	Plants.mark_seen()
	_grow_news.call_deferred(0.8)


func _first_with_news() -> int:
	for i in _letters.size():
		if Plants.growth(str(_letters[i]["id"])) > int(_seen.get(str(_letters[i]["id"]), 0)):
			return i / EACH
	return 0


# =============================================================================
# The garden
# =============================================================================

func _build_garden() -> void:
	_stage = Stage3D.new()
	_stage.name = "Garden"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_stage.call("set_mood", "clear")
	_stage.env.fog_enabled = false
	_stage.sun.rotation_degrees = Vector3(-42.0, 24.0, 0.0)
	_stage.call("add_ground", Color("6DB23F"))
	for one: Array in TREES:
		_still(_stage.call("add_" + str(one[0]), one[1], one[2], one[3], one[4]))
	for k in 5:
		_still(_stage.call("add_village", "fence", Vector3(-3.6 + 2.5 * float(k), 0.0, -4.5), 1.0, 0.0))
	for r in 4:
		for k in range(-6, 7):
			if not (_low and (k + r) % 2 == 0):
				_still(_stage.call("add_nature", "rice_a" if r != 2 else "rice_b", Vector3(2.3 * float(k) + 1.0 + 0.6 * float(r % 2), 0.0, -6.8 - 1.7 * float(r)), 1.2, PI * float((k + r) % 2)))
	for one: Array in [["flower_yellow", Vector3(-3.4, 0.0, 4.7)], ["flower_pink", Vector3(5.9, 0.0, 4.2)], ["flower_red", Vector3(-6.2, 0.0, 3.6)], ["flower_purple", Vector3(2.0, 0.0, 4.9)], ["grass_a", Vector3(0.2, 0.0, 4.4)], ["grass_b", Vector3(4.2, 0.0, 4.6)]]:
		_still(_stage.call("add_nature", one[0], one[1], 1.3, 0.0))
	for at: Vector3 in [BACK_BED, FRONT_BED]:
		var bed := _stage.call("add_village", "garden_bed", at, 1.0, 0.0) as MeshInstance3D
		bed.scale = Vector3(BEDS[at], 2.0 if at == BACK_BED else 1.0, 1.06)
		_still(bed)
	_still(_stage.call("add_village", "mora", Vector3(PERCH.x, 0.0, PERCH.z), 1.0, 0.0))
	_stage.call("add_clouds", 4, 12.0, -44.0)
	_stage.call("join_still")
	_hero = _stage.call("add_hero", HERO, 0.70, ["Idle"] as Array[String], 1.5)
	_doel = _stage.call("add_doel", PERCH, 3.4, 0.35)
	if not _low:
		var life: Node3D = Animals.new()
		_stage.world.add_child(life)
		for k in 2:
			life.call("add", "butterfly", Vector3(1.0, 2.0, 0.0), "flit", {"size": 1.0, "tint": [Color("FFD25A"), Color("8FD0FF")][k], "flowers": [Vector3(-1.0, 1.9, -2.2), Vector3(4.4, 2.0, 1.6), Vector3(5.4, 1.8, -2.0), Vector3(-1.4, 1.7, 1.8)]})
		life.call("ready_up")


func _still(node: MeshInstance3D) -> void:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## Where the i-th letter of a corner stands: four behind, three in front, from the right.
static func spot(i: int) -> Vector3:
	if i < 4:
		return BACK_BED + Vector3(2.88 - 1.92 * float(i), SOIL * 2.0, -0.42)
	return FRONT_BED + Vector3(1.52 - 1.52 * float(i - 4), SOIL, -0.42)


func _plant() -> void:
	for one in _spots:
		(one["node"] as Node3D).queue_free()
		(one["sign_node"] as Node3D).queue_free()
		(one["button"] as Control).queue_free()
		(one["sign"] as Control).queue_free()
	_spots.clear()
	for i in EACH:
		var index := corner * EACH + i
		var id := str(_letters[index]["id"])
		var grown := mini(Plants.growth(id), int(_seen.get(id, 0)))
		var at := spot(i)
		var node := MeshInstance3D.new()
		node.name = "Plant_%s" % id
		node.position = at
		node.material_override = Plants.look(index)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_stage.world.add_child(node)
		_show_plant(node, i, index, grown)
		var board := _stage.call("add_village", "garden_sign", at + Vector3(0.0, -0.22, 1.16), 0.86, 0.0) as MeshInstance3D
		var letter := Label.new()
		letter.name = "Sign_%s" % id
		letter.text = str(_letters[index]["letter"])
		letter.text_direction = Control.TEXT_DIRECTION_RTL
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			letter.add_theme_font_override("font", UITheme.font_arabic)
		letter.add_theme_color_override("font_color", Color("12392B"))
		_root.add_child(letter)
		_root.move_child(letter, 1)
		var button := Button.new()
		button.name = "Bed_%s" % id
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.set_meta("no_feel", true)
		for style_name in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.pressed.connect(_on_plant.bind(i))
		_root.add_child(button)
		_root.move_child(button, 1)
		_spots.append({"id": id, "index": index, "node": node, "sign_node": board, "button": button, "sign": letter, "grown": grown})
	_show_words()


func _show_plant(node: MeshInstance3D, i: int, index: int, grown: int) -> void:
	node.mesh = PremiumMeshes.get_mesh(Plants.model(index, grown))
	node.scale = Vector3.ONE * (1.4 if grown < 2 else (1.25 if i < 4 else 1.05))


# =============================================================================
# The page
# =============================================================================

func _build() -> void:
	_left_edge = Control.new()
	_right_edge = Control.new()
	for edge: Control in [_left_edge, _right_edge]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var ribbon := Kit.ribbon("অক্ষরের বাগান", 700.0, 58)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 2)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 96.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(20, 16)
	back.pressed.connect(_close)
	_left_edge.add_child(back)
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1484, 16)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)
	_next = _arrow("Next", true, Vector2(20, 768), 1)
	_left_edge.add_child(_next)
	_prev = _arrow("Prev", false, Vector2(1476, 768), -1)
	_right_edge.add_child(_prev)
	_root.add_child(Kit.patch("pill_cream", Vector2(760, 82), Vector2(420, 816)))
	_hint = Kit.label("", 32)
	_hint.name = "Hint"
	_hint.position = Vector2(440, 816)
	_hint.size = Vector2(720, 66)
	_root.add_child(_hint)
	_count = Kit.label("", 34, Color.WHITE, Color(0.0, 0.16, 0.06, 0.85))
	_count.name = "Count"
	_count.position = Vector2(1190, 820)
	_count.size = Vector2(270, 60)
	_root.add_child(_count)


func _arrow(node_name: String, left: bool, at: Vector2, step: int) -> Button:
	var button: Button = Kit.RoundButton.new().setup("gold", 108.0, "s_leave", 0.74)
	(button.get("mark") as TextureRect).flip_h = not left
	button.name = node_name
	button.position = at
	button.pressed.connect(func() -> void: turn(step))
	return button


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left_edge.position = -spare
	_right_edge.position = Vector2(spare.x, -spare.y)
	# On a squarer screen the eye opens wider: both beds stay in sight.
	_stage.call("look", EYE, LOOK, rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)))))
	_wake(1.0)
	_lay_signs()


func _on_board(at: Vector3) -> Vector2:
	return ((_stage.call("project", at) as Vector2) - _root.position) / _root.scale.x


## The letters lie on their boards; a plant with its board is one large button.
func _lay_signs() -> void:
	for i in _spots.size():
		var at := spot(i) + Vector3(0.0, -0.22, 1.20)
		var middle := _on_board(at + Vector3(0.0, 0.533, 0.0))
		var wide := absf(_on_board(at + Vector3(0.37, 0.533, 0.0)).x - middle.x) * 2.0
		var letter := _spots[i]["sign"] as Label
		letter.add_theme_font_size_override("font_size", int(wide * 0.60))
		letter.size = Vector2(wide * 1.6, wide * 1.3)
		letter.position = middle - letter.size * 0.5 - Vector2(0, wide * 0.05)
		var button := _spots[i]["button"] as Button
		var top := _on_board(spot(i) + Vector3(0.0, 1.9, 0.0))
		button.size = Vector2(wide * 2.0, middle.y + wide * 0.5 - top.y)
		button.position = Vector2(middle.x - wide, top.y)


func _show_words() -> void:
	var open := 0
	for entry in _letters:
		open += 1 if Plants.growth(str(entry["id"])) >= Plants.BLOOM else 0
	_count.text = Lang.f("ফুটেছে %s / ২৮", KidUI.bn(open))
	say("সব ফুল ফুটেছে! কী সুন্দর বাগান!" if open == _letters.size() else Lang.f("বাগান %s / ৪ · ঠিক ধরলে গাছ বাড়ে", KidUI.bn(corner + 1)))
	for one: Array in [[_next, corner < CORNERS - 1], [_prev, corner > 0]]:
		(one[0] as Button).disabled = not one[1]
		(one[0] as Button).modulate.a = 1.0 if one[1] else 0.35


func say(text: String) -> void:
	_hint.text = text
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	_hint.add_theme_font_size_override("font_size", int(minf(32.0, 32.0 * 710.0 / maxf(wide, 1.0))))


## On Low the garden is a still picture; it moves only while something happens in it.
func _wake(seconds: float) -> void:
	_sleep = maxf(_sleep, seconds)
	_stage.call("freeze", false)


func _process(delta: float) -> void:
	if _low and _sleep > 0.0:
		_sleep -= delta
		if _sleep <= 0.0:
			_stage.call("freeze", true)


# =============================================================================
# Growing
# =============================================================================

## What has grown since the last visit, one after the other, step by step.
func _grow_news(delay: float) -> void:
	_ticket += 1
	var mine := _ticket
	var any := false
	await get_tree().create_timer(delay).timeout
	for i in _spots.size():
		var id := str(_spots[i]["id"])
		while mine == _ticket and int(_spots[i]["grown"]) < Plants.growth(id):
			any = true
			_seen[id] = int(_spots[i]["grown"]) + 1
			_grow(i)
			await get_tree().create_timer(0.85).timeout
		if mine != _ticket:
			return
	if any:
		_feast()


func _grow(i: int) -> void:
	_wake(1.6)
	var one := _spots[i]
	one["grown"] = int(one["grown"]) + 1
	var grown := int(one["grown"])
	var node := one["node"] as MeshInstance3D
	_show_plant(node, i, int(one["index"]), grown)
	var full := node.scale
	node.scale = full * Vector3(0.55, 0.35, 0.55)
	var up := create_tween()
	up.tween_property(node, "scale", full, 0.75).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_sparkle(spot(i) + Vector3(0.0, 1.1 if grown > 1 else 0.4, 0.2), 16 if grown >= Plants.BLOOM else 8)
	var letter_name := str(_letters[int(one["index"])].get("bangla", ""))
	if grown >= Plants.BLOOM:
		AudioManager.play_coin_sound()
		say(Lang.f("%s-এর গাছে %s ফুটেছে!", [letter_name, Plants.NAMES[Plants.kind_of(int(one["index"]))]]))
		_call_doel(i)
	else:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		say(Lang.f("%s-এর গাছ বড় হয়েছে", letter_name))


func _sparkle(at: Vector3, count: int) -> void:
	var stars := StarBurst.new()
	_root.add_child(stars)
	stars.burst(_on_board(at), count)


## All 28 in flower: once it is seen, and each time the garden is opened after that.
func _feast() -> void:
	if _letters.all(func(entry: Dictionary) -> bool: return Plants.growth(str(entry["id"])) >= Plants.BLOOM):
		KidUI.add_confetti(_root, 90)
		_show_words()
		AudioManager.play_sfx(AudioManager.sfx_level_complete)
		_wake(3.0)
		if _hero:
			Stage3D.act(_hero, "Celebrate", 2.6, "Idle")


# =============================================================================
# Ways
# =============================================================================

func _on_plant(i: int) -> void:
	if _swiped == Engine.get_process_frames():
		return
	var one := _spots[i]
	var id := str(one["id"])
	if not ListenManager.play_letter_sound(id, true):
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_wake(2.4)
	var look := (one["node"] as MeshInstance3D).material_override as ShaderMaterial
	var shake := create_tween()
	shake.tween_method(func(f: float) -> void: look.set_shader_parameter("push", f), 1.0, 0.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_call_doel(i)
	var letter_name := str(_letters[int(one["index"])].get("bangla", ""))
	var left := Plants.left_to_bloom(id)
	if left == 0:
		say(Lang.f("%s-এর ফুল: %s", [letter_name, Plants.NAMES[Plants.kind_of(int(one["index"]))]]))
	else:
		say(Lang.f("%s আর %s বার ঠিক ধরলে ফুল ফুটবে", [letter_name, KidUI.bn(left)]))


## Doel flies to a plant and sits on its board.
func _call_doel(i: int) -> void:
	if _doel == null:
		return
	if _fly:
		_fly.kill()
	var from := _doel.position
	var to := spot(i) + Vector3(-0.22, 0.60, 1.16)
	if from.distance_to(to) < 0.2:
		_stage.call("play_anim", _doel, ["HappyJump", "Idle"] as Array[String])
		return
	_stage.call("play_anim", _doel, ["Fly", "Idle"] as Array[String])
	_doel.rotation.y = atan2(to.x - from.x, to.z - from.z)
	_fly = create_tween()
	_fly.tween_method(func(f: float) -> void: _doel.position = from.lerp(to, f) + Vector3(0.0, sin(f * PI) * 1.1, 0.0), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	_fly.tween_callback(func() -> void:
		_doel.rotation.y = 0.35
		_stage.call("play_anim", _doel, ["Idle"] as Array[String]))


func turn(step: int) -> void:
	if _going or corner + step < 0 or corner + step >= CORNERS:
		return
	_going = true
	_ticket += 1
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_wake(2.4)
	corner += step
	# The plants sink into the soil and the next ones come up.
	var down := create_tween().set_parallel()
	for one in _spots:
		down.tween_property(one["node"], "scale", Vector3.ONE * 0.02, 0.18)
		down.tween_property(one["sign"], "modulate:a", 0.0, 0.14)
	await down.finished
	_plant()
	_lay_signs()
	for i in _spots.size():
		var node := _spots[i]["node"] as Node3D
		var full := node.scale
		node.scale = Vector3.ONE * 0.02
		var letter := _spots[i]["sign"] as Control
		letter.modulate.a = 0.0
		var up := create_tween().set_parallel()
		up.tween_property(node, "scale", full, 0.40).set_delay(0.04 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		up.tween_property(letter, "modulate:a", 1.0, 0.2).set_delay(0.04 * float(i))
	_going = false
	_grow_news(0.7)


## A finger across the garden goes on to the next corner.
func _input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		_press_x = event.position.x
	elif _press_x != INF:
		var way: float = (event.position.x - _press_x) / maxf(_root.scale.x, 0.01)
		_press_x = INF
		if absf(way) > 130.0:
			_swiped = Engine.get_process_frames()
			turn(1 if way > 0.0 else -1)
			get_viewport().set_input_as_handled()


func _close() -> void:
	_ticket += 1
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.hush_letter()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
