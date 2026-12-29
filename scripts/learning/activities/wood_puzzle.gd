extends "res://scripts/ui/mini_games/mini_game.gd"
## কাঠের ধাঁধা (level 1.19) - a wooden plate with one letter has come apart, and the child puts it together: two pieces;
## three, the dots on their own; three among two that belong to another letter; and once from memory, when the sample has
## faded. Pieces are never turned and never named: only the whole letter is heard. The finished plates are kept and
## hang in the reading room ("my_plates").

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const VIEW := [Vector3(0.0, 2.9, 8.9), Vector3(0.0, 1.78, 0.0), 45.0]
const TRAY := Vector3(0.0, 1.90, 1.5)
const BIG := 1.98                      # the plate in the tray
const SMALL := 1.38                    # a piece that waits
## Letters whose dots stand clear of the body, so that they can be a piece of their own.
const DOTTED: Array[String] = ["02_ba", "03_ta", "04_tha", "07_kha", "09_dhal", "11_zay", "13_shin", "15_dad", "19_ghain", "20_fa", "21_qaf", "28_ya"]
const PLAIN: Array[String] = ["06_hha", "08_dal", "12_sin", "14_sad", "16_taa", "18_ain", "22_kaf", "23_lam", "24_mim", "26_waw", "27_ha"]
## Only what belongs to one piece of the plate is drawn: left, right, and what holds the dots; each with a round tongue.
const CUT := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D paint : source_color, filter_linear_mipmap, repeat_enable;
uniform bool painted = false;
uniform vec4 colour : source_color = vec4(1.0);
uniform mat4 on_plate;
uniform float cut_x = 0.0;
uniform float cut_y = 0.0;
uniform float dots = 0.0;    // 1 above the line, -1 below it, 0 no such piece
uniform int piece = 0;
varying vec2 at;
void vertex() { at = (on_plate * vec4(VERTEX, 1.0)).xy; }
void fragment() {
	bool up = dots != 0.0 && (dots * (at.y - cut_y) > 0.0 || length(at - vec2(-0.30, cut_y - dots * 0.045)) < 0.075);
	bool left = at.x < cut_x || length(at - vec2(cut_x + 0.045, -dots * 0.22 - 0.10)) < 0.075;
	if ((up ? 2 : (left ? 0 : 1)) != piece) { discard; }
	vec3 base = colour.rgb;
	if (painted) { base *= COLOR.rgb * texture(paint, UV).rgb; }
	ALBEDO = FRONT_FACING ? base : base * 0.55;
	ROUGHNESS = 0.85;
	SPECULAR = 0.0;
}
"""

var stage: Control
var place: Node3D
var _hero: Node3D
var _pieces: Array[Dictionary] = []    # {node, button, own, home, right}
var _tray: Node3D
var _sample: Node3D
var _done: Array[Node3D] = []
var _letters: Array[String] = []       # one for each round
var _held: int = -1
var _grip := Vector2.ZERO
var _busy: bool = false


func _ready() -> void:
	game_title = "কাঠের ধাঁধা"
	asks = {"seen": ""}                    # (seen, not heard: no mark for knowing its name)
	rounds_total = 4
	_letters = [_weakest(PLAIN), _weakest(DOTTED), _weakest(DOTTED), _weakest(DOTTED)]
	super._ready()


func _weakest(of: Array[String]) -> String:
	var some := of.filter(func(id: String) -> bool: return not _letters.has(id) and not _taken.has(id))
	some.shuffle()
	some.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	var one := str((some.slice(0, 4) as Array).pick_random())
	_taken.append(one)
	return one


var _taken: Array[String] = []


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Room.build(stage)
	place.call("add_racks")
	place.call("add_maker", Vector3(4.5, 0.0, 0.9), -40.0, ["look", "talk", "idle"])
	place.get("life").call("ready_up")
	var table: Node3D = place.call("put", "shop_counter", Vector3(0.0, 0.0, 1.5), 0.78, 0.0, place)
	table.scale.y = 0.93
	_hero = place.call("add_hero", Vector3(-4.6, 0.0, 1.5), 0.6, 1.12)
	_doel3d = stage.call("add_doel", Vector3(4.4, 0.0, 2.9), 1.9, 2.7)
	stage.callv("look", VIEW)
	_scene3d = stage
	_child3d = _hero


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1640, 345))
		_doel.set("bubble_offset", Vector2(-150, -120))).call_deferred()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _letters[_round - 1], "choices": [_letters[_round - 1]]}


# Pieces ------------------------------------------------------------------------

## Where the plate of this letter is cut: [x, y, dots above 1, below -1, none 0].
func _cuts(id: String, plate: Node3D) -> Array:
	var glyph: Node3D = plate.find_child("Letter", true, false)
	var parts: Dictionary = Letters3D.parts(letter_text(id))
	var box: AABB = parts["box"]
	var middle := glyph.position.x + box.get_center().x * glyph.scale.x
	if _round == 1 or (parts["dots"] as Array).is_empty():
		return [middle, 0.0, 0.0]
	var low := INF
	var high := -INF
	for dot: Array in parts["dots"]:
		low = minf(low, (dot[0] as Vector3).y - float(dot[1]) * 0.5)
		high = maxf(high, (dot[0] as Vector3).y + float(dot[1]) * 0.5)
	var above := low > box.get_center().y
	return [middle, glyph.position.y + (low - 0.03 if above else high + 0.03) * glyph.scale.y, 1.0 if above else -1.0]


## The piece `which` of a plate with this letter; its origin is the middle of the whole plate.
func _piece(id: String, which: int, cuts: Array) -> Node3D:
	var node: Node3D = Letters3D.sign(stage, letter_text(id), 1.0)
	for part: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		var old := part.material_override as BaseMaterial3D
		var look := ShaderMaterial.new()
		look.shader = _shader()
		look.set_shader_parameter("on_plate", Projection(part.transform))
		look.set_shader_parameter("cut_x", cuts[0])
		look.set_shader_parameter("cut_y", cuts[1])
		look.set_shader_parameter("dots", cuts[2])
		look.set_shader_parameter("piece", which)
		if old and part.name != "Letter":
			look.set_shader_parameter("painted", old.albedo_texture != null)
			look.set_shader_parameter("paint", old.albedo_texture)
			look.set_shader_parameter("colour", old.albedo_color)
		else:
			look.set_shader_parameter("colour", Letters3D.GREEN)
		part.material_override = look
	return node


static var _cut: Shader

static func _shader() -> Shader:
	if _cut == null:
		_cut = Shader.new()
		_cut.code = CUT
	return _cut


## About the middle of a piece, in the plate's own measure.
func _middle(which: int, cuts: Array) -> Vector2:
	var edge := 0.5 * float(cuts[2])
	var y := (float(cuts[1]) - edge) * 0.5 if cuts[2] != 0.0 else 0.0
	return [Vector2(-0.27, y), Vector2(0.27, y), Vector2(0.0, (float(cuts[1]) + edge) * 0.5)][which]


func _start_round(question: Dictionary) -> void:
	for one in _pieces:
		(one["button"] as Button).queue_free()
	_pieces.clear()
	_busy = false
	var id := str(question["correct"])
	_retask("টুকরাগুলো জোড়া দাও" if _round < 4 else "মনে রেখে জোড়া দাও")
	if _round == 3:
		_doel.call("say", "wp_more", "", 3.6)
	elif _round == 4:
		_doel.call("say", "wp_mind", "", 3.8)
	_tray = Letters3D.sign(stage, letter_text(id), BIG)
	place.add_child(_tray)
	_tray.position = TRAY + Vector3(0.0, 0.0, -0.10)
	var cuts := _cuts(id, _tray)
	(_tray.find_child("Letter", true, false) as Node3D).visible = false
	for part: MeshInstance3D in _tray.find_children("*", "MeshInstance3D", true, false):
		if part.name != "Letter":
			Room.tint(part, Color(0.50, 0.42, 0.36))
	_sample = Letters3D.sign(stage, letter_text(id), 1.05)
	place.add_child(_sample)
	_sample.position = TRAY + Vector3(-2.35, 0.30, 0.0)
	var made: Array = []
	for which in (3 if cuts[2] != 0.0 else 2):
		made.append([id, which, true])
	if _round == 3:                        # two pieces of another plate, cut the same way
		var other := _weakest(DOTTED.filter(func(o: String) -> bool: return _cuts_side(o) == cuts[2]))
		made.append([other, 0, false])
		made.append([other, 1, false])
	made.shuffle()
	for i in made.size():
		var one: Array = made[i]
		var node := _piece(one[0], one[1], cuts)
		place.add_child(node)
		var off := _middle(one[1], cuts)
		var spread := 1.62 if made.size() > 3 else 2.1
		node.scale = Vector3.ONE * SMALL
		node.position = Vector3((i - (made.size() - 1) * 0.5) * spread - off.x * SMALL, 0.62 - off.y * SMALL, 3.0)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.size = Vector2(212 if made.size() > 3 else 270, 240)
		button.position = (stage.call("project", node.position + Vector3(off.x, off.y, 0.0) * SMALL) as Vector2) - button.size * 0.5
		var entry := {"id": one[0], "node": node, "button": button, "own": node.position, "home": false, "laid": false, "right": one[2]}
		button.gui_input.connect(func(event: InputEvent) -> void: _on_piece(_pieces.find(entry), event))
		_root.add_child(button)
		_pieces.append(entry)
	if _round == 4:                        # seen, then only a breath of it
		_busy = true
		await get_tree().create_timer(4.6).timeout
		if not is_inside_tree() or not is_instance_valid(_sample):
			return
		create_tween().tween_property(_sample, "scale", Vector3.ONE * 0.01, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		_busy = false


func _cuts_side(id: String) -> float:
	return -1.0 if id in ["02_ba", "28_ya"] else 1.0


func _on_piece(i: int, event: InputEvent) -> void:
	if i < 0 or _busy or _round_locked or _pieces[i]["home"]:
		return
	var node: Node3D = _pieces[i]["node"]
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (event as InputEventMouseButton).pressed:
			_held = i
			_grip = (event as InputEventMouseButton).position
		elif _held == i:
			_held = -1
			var way := (event as InputEventMouseButton).position - _grip
			if way.length() < 40.0 or way.y < -110.0:
				_set_in(i)
			else:
				create_tween().tween_property(node, "position", _pieces[i]["own"], 0.25).set_trans(Tween.TRANS_SINE)
	elif event is InputEventMouseMotion and _held == i:
		var way := (event as InputEventMouseMotion).position - _grip
		if way.length() > 26.0:
			var metre: float = ((stage.call("project", (_pieces[i]["own"] as Vector3) + Vector3.RIGHT) as Vector2) - (stage.call("project", _pieces[i]["own"]) as Vector2)).length()
			node.position = (_pieces[i]["own"] as Vector3) + Vector3(way.x, -way.y, 0.0) / metre


## Into its place; a piece of another letter only shakes its head.
func _set_in(i: int) -> void:
	var one := _pieces[i]
	var node: Node3D = one["node"]
	if not one["right"]:
		note_slip("piece")
		_round_misses += 1
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.8)
		var no := create_tween()
		no.tween_property(node, "position", one["own"], 0.2)
		for a: float in [0.16, -0.13, 0.07, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.1)
		if _round_misses >= help_after():                 # the sample again
			create_tween().tween_property(_sample, "scale", Vector3.ONE * 1.05, 0.4)
		return
	one["home"] = true
	(one["button"] as Button).visible = false
	var from := node.position
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		node.position = from.lerp(TRAY, f) + Vector3(0.0, 0.0, 0.7 * sin(PI * f))
		node.scale = Vector3.ONE * lerpf(SMALL, BIG, f), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		one["laid"] = true
		if _pieces.all(func(p: Dictionary) -> bool: return p["laid"] or not p["right"]):
			_whole())


## The letter is whole: now it has a name again; the plate goes to the others on the wall.
func _whole() -> void:
	var id := str(_current.get("correct", ""))
	if not _answer(id):
		return
	ListenManager.play_letter_sound(id)
	place.call("sparkle", TRAY + Vector3(0.0, 0.2, 0.4), 28)
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	var plate: Node3D = Letters3D.sign(stage, letter_text(id), BIG)
	place.add_child(plate)
	plate.position = TRAY
	for one in _pieces:
		var node: Node3D = one["node"]
		if one["home"]:
			node.queue_free()
		else:
			var gone := create_tween()
			gone.tween_property(node, "scale", Vector3.ONE * 0.01, 0.3)
			gone.tween_callback(node.queue_free)
	_tray.queue_free()
	_sample.queue_free()
	_done.append(plate)
	var kept: Array = _letters.slice(0, _done.size())
	if _done.size() == rounds_total:
		SaveManager.set_setting("my_plates", kept)
	var to: Vector3 = Room.PLATES[_done.size() - 1]
	var hang := create_tween()
	hang.tween_interval(1.4)
	hang.tween_method(func(f: float) -> void:
		plate.position = TRAY.lerp(to, f)
		plate.scale = Vector3.ONE * lerpf(BIG, Room.PLATE, f), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	hang.tween_interval(0.2)
	hang.tween_callback(_round_done)


func _choice_control(_letter_id: String) -> Control:
	for one in _pieces:
		if one["right"] and not one["home"]:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _pieces:
		if (one["button"] as Button).visible:
			out.append(one["button"])
	return out
