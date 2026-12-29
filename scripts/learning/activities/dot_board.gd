extends "res://scripts/ui/mini_games/mini_game.gd"
## নুকতা বসাও, on the big golden board of stage 1. A letter is heard; its body
## stands on the board without dots, emerald dots lie in the wooden tray. The
## child puts them above or below (into the bowl of ج) and touches ✓. No dot at
## all is an answer too: that is ح.
##
## A dot is dragged, or touched and it goes where the child touches the board
## next. Dots snap to the places the font itself gives them (Letters3D.parts),
## and what is right turns into the font's own whole letter.
##
## where: "yard" or "pond" (beside the water, stage 1.3).

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const Pond = preload("res://scripts/learning/activities/pond_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const LetterDots = preload("res://scripts/learning/activities/letter_dots.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")

const FACE_Z := 0.052          # the board's cream face before its middle
const MIDDLE := 1.62           # how high that middle stands
const SIZE := 1.18
const GEM := 0.30              # a dot of the tray, metres

var where: String = "yard"
## At the end the feather is lifted and the track of the wheel is there (level 1.2).
var finale: bool = false
var only: Array = []            # only these letters of the level
var dusk: float = 0.0           # (by the canal: 1 the sun goes down)
var night: float = 0.0
var stage: Control
var place: Node3D
var _hero: Node3D
var _board: Node3D             # everything on the board hangs here, its origin the middle of the face
var _body: MeshInstance3D
var _whole: Node3D             # the finished letter
var _k: float = 1.0            # the letter's own metres -> the board's
var _shift := Vector3.ZERO
var _gems: Array[Dictionary] = []      # {node, home, zone ("", "a", "b"), button}
var _held: int = -1            # a dot that was touched and waits for its place
var _drag: int = -1
var _drag_from := Vector2.ZERO
var _moved: bool = false
var _press: Button             # the board itself
var _ok: Button
var _still: float = 0.0
var _hand: Control
var _tray: Node3D
var _feather: Node3D


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	game_title = "নুকতা বসাও"
	# Only letters that differ by their dots.
	var keep: Array[String] = []
	for id in (only if not only.is_empty() else pool_override):
		if LetterDots.SHAPES.has(id):
			keep.append(id)
	pool_override = keep
	if mission_mode:
		rounds_total = just.size() if not just.is_empty() else (3 if keep.size() <= 2 else AgePreset.rounds_for(keep.size()))
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	var at := Vector3(0.35, 0.0, 1.0)
	var own := _place_of(where)
	if not own.is_empty():
		place = own[0]
		at = own[1]
	elif where == "pond":
		Pond.bare = Rect2(-4.6, 3.5, 9.6, 5.0)
		place = Pond.build(stage)
		Pond.bare = Rect2()
		at = Vector3(0.45, 0.10, 5.2)
		place.set("view", [Vector3(0.0, 2.45, 13.2), Vector3(0.0, 1.90, 4.0), 39.0])
	elif where == "canal":
		Pond.bare = Rect2(-4.6, 3.5, 9.6, 5.0)
		place = load("res://scripts/learning/activities/canal_stage.gd").build(stage)
		Pond.bare = Rect2()
		if dusk > 0.0:
			place.call("dusk", dusk)
		if night > 0.0:
			place.call("night", night)
			place.call("send_away", "butterfly")
		at = Vector3(0.45, 0.20, 5.2)
		place.set("view", [Vector3(0.0, 2.55, 13.2), Vector3(0.0, 2.00, 4.0), 39.0])
	elif where == "garden":
		var Garden := preload("res://scripts/learning/activities/garden_stage.gd")
		Garden.bare = Rect2(-4.6, 10.0, 9.6, 5.0)
		place = Garden.build(stage, false, true)
		Garden.bare = Rect2()
		at = Vector3(0.45, 0.0, 11.4)
		place.set("view", [Vector3(0.0, 2.45, 19.4), Vector3(0.0, 1.85, 10.2), 39.0])
	elif where == "deep":
		place = preload("res://scripts/learning/activities/deep_stage.gd").build(stage)
		at = Vector3(0.0, 0.0, 0.0)
	else:
		place = Yard.build(stage)
		place.set("view", [Vector3(0.0, 2.25, 9.1), Vector3(0.0, 1.78, 0.0), 39.0])
	stage.callv("look", place.get("view"))
	_board = Node3D.new()
	_board.position = at + Vector3(0.0, MIDDLE * SIZE, FACE_Z * SIZE)
	_board.scale = Vector3.ONE * SIZE
	place.add_child(_board)
	_body = MeshInstance3D.new()
	_body.material_override = Letters3D.look()
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_board.add_child(_body)
	_stand(at)
	if where != "deep":
		_hero = place.call("add_hero", at + Vector3(-3.35, 0.0, 1.15), 0.62, 1.42)
	_press = Button.new()
	_press.flat = true
	_press.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		_press.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	_press.gui_input.connect(_on_press)
	_root.add_child(_press)
	_ok = Kit.RoundButton.new().setup("green", 150.0, "s_check", 0.62)
	_ok.name = "Ok"
	_ok.position = Vector2(1398, 690)
	_ok.pressed.connect(_submit)
	_root.add_child(_ok)
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)


## A place of a game's own: [the place, where the board stands] ([] none).
func _place_of(_where: String) -> Array:
	return []


## What the dots are put on, and what they lie in.
func _stand(at: Vector3) -> void:
	var easel := place.call("put", "dot_board", at, SIZE, 0.0, place) as Node3D
	place.call("shade", easel, 3.0)
	_tray = place.call("put", "dot_tray", at + Vector3(0.0, 0.0, 1.75), SIZE, 0.0, place)
	_tray.rotation.x = 0.16
	_tray.position.y += 0.12
	place.call("shade", _tray, 2.2)
	_shine([easel, _tray, _body])


## At night the board can be read by its own light.
func _shine(things: Array) -> void:
	if night > 0.0:
		for one: Node3D in things:
			place.call("bright", one, 0.92)


func _build_header() -> void:
	super._build_header()
	if where == "deep":   # (nobody walks down there: Doel speaks from the corner)
		return
	(func() -> void:
		_doel3d = stage.call("add_doel", _tray.position + Vector3(2.35, -0.12, -0.55), 2.3, 2.75)
		place.call("shade", _doel3d, 0.5)
		_scene3d = stage
		_child3d = _hero
		_doel.call("set_home", Vector2(1330, 560))
		_doel.set("bubble_offset", Vector2(-60, -330))
		_doel.call("set_bubble_width", 300.0)).call_deferred()


# =============================================================================
# A round: the body on the board, the dots in the tray
# =============================================================================

func _text(id: String) -> String:
	return letter_text(id)


func _start_round(question: Dictionary) -> void:
	_clear_board()
	var id := str(question.get("correct", ""))
	var part := Letters3D.parts(_text(id))
	var box: AABB = part["box"]
	# Room for the dots of the whole family, above and below, so that the board gives nothing away.
	var full := AABB(-box.size * 0.5, box.size)
	for other in _family(id):
		var its := Letters3D.parts(_text(other))
		for dot: Array in its["dots"]:
			full = full.expand((dot[0] as Vector3) - (its["box"] as AABB).get_center() + Vector3(0.0, float(dot[1]) * 0.6, 0.0)).expand((dot[0] as Vector3) - (its["box"] as AABB).get_center() - Vector3(0.0, float(dot[1]) * 0.6, 0.0))
	_k = minf(1.75 / full.size.x, 1.36 / full.size.y)
	_shift = (-box.get_center() - full.get_center()) * _k
	_shift.z = 0.0
	_body.mesh = part["body"]
	_body.scale = Vector3(_k, _k, 0.55)
	_body.position = _shift + Vector3(0.0, 0.0, 0.028)
	_body.visible = true
	var many := 0
	for other in _family(id):
		many = maxi(many, (Letters3D.parts(_text(other))["dots"] as Array).size())
	_fill_tray(many)


func _clear_board() -> void:
	_still = 0.0
	_held = -1
	if _whole:
		_whole.queue_free()
		_whole = null
	for gem in _gems:
		(gem["node"] as Node3D).queue_free()
		(gem["button"] as Button).queue_free()
	_gems.clear()


## One dot of the tray.
func _gem() -> Node3D:
	return place.call("put", "dot_gem", Vector3.ZERO, GEM * SIZE / 0.37, 0.0, place) as Node3D


func _fill_tray(many: int) -> void:
	for i in many:
		var node := _gem()
		_shine([node])
		var home := _tray.transform * Vector3((float(i) - 0.5 * float(many - 1)) * 0.56, 0.16, 0.0)
		node.position = home
		node.rotation.x = -0.55
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.gui_input.connect(_on_gem.bind(i))
		_root.add_child(button)
		_gems.append({"node": node, "home": home, "zone": "", "button": button})
		node.scale = Vector3.ONE * 0.05
		create_tween().tween_property(node, "scale", Vector3.ONE * GEM * SIZE / 0.37, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * i)


## The letters of the game's list with the same body.
func _family(id: String) -> Array[String]:
	var out: Array[String] = []
	var body := str((LetterDots.SHAPES[id] as Array)[0])
	for other: String in LetterDots.SHAPES:
		if str((LetterDots.SHAPES[other] as Array)[0]) == body:
			out.append(other)
	return out


## Where `count` dots stand above ("a") or below ("b"), in the board's metres: taken from the
## letters of this body that have them there; the gap between two is the font's too.
func _places(zone: String, count: int) -> Array[Vector3]:
	var id := str(_current.get("correct", ""))
	var middle := (Letters3D.parts(_text(id))["box"] as AABB).get_center()
	var out: Array[Vector3] = []
	var near: Array = []
	for other in _family(id):
		var part := Letters3D.parts(_text(other))
		var dots: Array = part["dots"]
		var off := middle - (part["box"] as AABB).get_center()
		if dots.is_empty() or _zone_of(other) != zone:
			continue
		if dots.size() == count:
			for dot: Array in dots:
				out.append(((dot[0] as Vector3) + off) * _k + _shift)
			return _flat(out)
		near = [dots, off]
	# Nobody has so many there: side by side round the place where one would be.
	var c := (middle + Vector3(0.0, 0.42 if zone == "a" else -0.42, 0.0)) * _k + _shift
	if not near.is_empty():
		c = Vector3.ZERO
		for dot: Array in near[0]:
			c += ((dot[0] as Vector3) + (near[1] as Vector3)) * _k + _shift
		c /= (near[0] as Array).size()
	for i in count:
		out.append(c + Vector3((float(i) - 0.5 * float(count - 1)) * 0.26, 0.0, 0.0))
	return _flat(out)


func _flat(points: Array[Vector3]) -> Array[Vector3]:
	for i in points.size():
		points[i].z = 0.055
	return points


func _zone_of(id: String) -> String:
	var pattern := str((LetterDots.SHAPES[id] as Array)[1])
	return "" if pattern == "none" else ("a" if pattern.ends_with("a") else "b")


func _in_zone(zone: String) -> Array[int]:
	var out: Array[int] = []
	for i in _gems.size():
		if str(_gems[i]["zone"]) == zone:
			out.append(i)
	return out


## How large a dot of this letter is, against a gem of the tray.
func _gem_scale() -> float:
	for other in _family(str(_current.get("correct", ""))):
		var dots: Array = Letters3D.parts(_text(other))["dots"]
		if not dots.is_empty():
			return float(dots[0][1]) * _k * SIZE / 0.37 * 1.06
	return 0.5


## All dots glide to where they belong now.
func _settle() -> void:
	for zone: String in ["", "a", "b"]:
		var here := _in_zone(zone)
		var spots: Array[Vector3] = []
		if zone != "" and not here.is_empty():
			spots = _places(zone, here.size())
		for k in here.size():
			var gem := _gems[here[k]]
			var node: Node3D = gem["node"]
			var tween := create_tween().set_parallel(true)
			if zone == "":
				tween.tween_property(node, "position", gem["home"], 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(node, "rotation:x", -0.55, 0.2)
				tween.tween_property(node, "scale", Vector3.ONE * GEM * SIZE / 0.37, 0.2)
			else:
				tween.tween_property(node, "position", _board.transform * spots[k], 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(node, "rotation:x", 0.0, 0.2)
				tween.tween_property(node, "scale", Vector3.ONE * _gem_scale(), 0.2)


# =============================================================================
# The answer
# =============================================================================

## What stands on the board now: a letter's id, or "dots:..." for what no letter is.
func _made() -> String:
	var a := _in_zone("a").size()
	var b := _in_zone("b").size()
	for other in _family(str(_current.get("correct", ""))):
		var dots: int = (Letters3D.parts(_text(other))["dots"] as Array).size()
		var zone := _zone_of(other)
		if (zone == "" and a + b == 0) or (zone == "a" and a == dots and b == 0) or (zone == "b" and b == dots and a == 0):
			return other
	return "dots:%da%db" % [a, b]


func _submit() -> void:
	if _round_locked or _too_early():
		return
	_still = 0.0
	_held = -1
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _answer(_made()):
		_complete()
	else:
		var shake := create_tween()
		for x: float in [0.05, -0.05, 0.03, 0.0]:
			shake.tween_property(_body, "position:x", _shift.x + x, 0.07)
		stage.call("act", _hero, "Think", 1.5)
		for gem in _gems:
			gem["zone"] = ""
		_settle()


## The dots melt into the font's own whole letter; it is heard.
func _complete() -> void:
	var id := str(_current.get("correct", ""))
	var gems := _gems.duplicate()
	var done := create_tween()
	done.tween_interval(0.25)
	done.tween_callback(func() -> void:
		var full := MeshInstance3D.new()
		full.mesh = Letters3D.mesh(_text(id))
		full.material_override = Letters3D.look()
		_shine([full])
		full.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		full.scale = _body.scale
		full.position = _body.position
		_whole = Node3D.new()
		_whole.add_child(full)
		_board.add_child(_whole)
		_body.visible = false
		for gem: Dictionary in gems:
			if str(gem["zone"]) != "":
				(gem["node"] as Node3D).visible = false
		ListenManager.play_letter_sound(id)
		place.call("sparkle", _board.position + Vector3(0.0, 0.2, 0.4), 26)
		stage.call("act", _hero, "Celebrate", 1.5)
		stage.call("act", _doel3d, "WingCelebrate", 1.0)
		var beat := create_tween()
		beat.tween_property(_whole, "scale", Vector3.ONE * 1.10, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		beat.tween_property(_whole, "scale", Vector3.ONE, 0.25))
	done.tween_interval(1.9)
	done.tween_callback(_round_done)


## In the yard the level ends with the feather: under it lies the track of a wheel.
func _finish() -> void:
	if _feather or not finale:
		super._finish()
		return
	_ok.visible = false
	var eye: Array = place.get("view")
	var look := [Vector3(0.6, 1.9, 8.8), Vector3(1.2, 0.2, 4.6), 34.0]
	_feather = place.call("put", "doel_feather", Vector3(1.05, 0.07, 5.1), 1.5, 0.7, place)
	var track := MeshInstance3D.new()
	var strip := PlaneMesh.new()
	strip.size = Vector2(1.7, 7.0)
	track.mesh = strip
	track.material_override = TRACK_LOOK()
	track.position = Vector3(1.35, 0.022, 4.9)
	track.rotation.y = -0.85
	track.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	place.add_child(track)
	(track.material_override as ShaderMaterial).set_shader_parameter("shown", 0.0)
	var show := create_tween()
	show.tween_method(func(f: float) -> void:
		stage.call("look", (eye[0] as Vector3).lerp(look[0], f), (eye[1] as Vector3).lerp(look[1], f), lerpf(eye[2], look[2], f)), 0.0, 1.0, 1.2).set_trans(Tween.TRANS_SINE)
	show.tween_property(_feather, "position", Vector3(0.2, 1.0, 5.4), 0.8).set_trans(Tween.TRANS_SINE)
	show.parallel().tween_property(_feather, "rotation", Vector3(0.5, 2.0, 0.4), 0.8)
	show.parallel().tween_method(func(f: float) -> void: (track.material_override as ShaderMaterial).set_shader_parameter("shown", f), 0.0, 1.0, 1.4)
	show.tween_callback(func() -> void: _doel.call("say", "dots_track", "", 4.2))
	show.tween_interval(4.4)
	show.tween_callback(_finish)


## The print of a cart's two wheels in the soil, coming out from under the feather.
static func TRACK_LOOK() -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = """
shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform float shown = 1.0;
uniform float bars = 30.0;
uniform float strong = 1.0;
void fragment() {
	// Two ruts of a cart, a little wavy, with the marks of the rim's nails.
	float x = (UV.x - 0.5) * 1.7 + 0.07 * sin(UV.y * 9.0);
	float side = abs(abs(x) - 0.56) / 0.085;
	float edge = smoothstep(1.0, 0.45, side);
	float bar = smoothstep(0.26, 0.42, abs(fract(UV.y * bars) - 0.5));
	float far = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.88, UV.y) * smoothstep(shown + 0.02, shown - 0.10, abs(UV.y - 0.5) * 2.0);
	float dark = edge * far * (0.20 + 0.14 * bar);
	ALBEDO = vec3(0.13, 0.065, 0.03);
	ALPHA = dark * 2.2 * strong;
}
"""
	return look


# =============================================================================
# Touch
# =============================================================================

func _on_gem(event: InputEvent, i: int) -> void:
	if _round_locked or i >= _gems.size():
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		_still = 0.0
		if button.pressed:
			_drag = i
			_drag_from = _to_board(button.global_position)
			_moved = false
		elif _drag == i:
			_drag = -1
			if _moved:
				_put(i, _to_board(button.global_position))
			elif _held >= 0 and str(_gems[i]["zone"]) != "":
				var waiting := _held             # one was waiting for its place: beside this one
				_held = -1
				_put(waiting, _to_board(button.global_position))
			elif str(_gems[i]["zone"]) != "":
				_gems[i]["zone"] = ""       # touched on the board: back to the tray
				_held = -1
				_settle()
			else:
				_held = -1 if _held == i else i
				AudioManager.play_ui_sound(AudioManager.ui_click)
	elif event is InputEventMouseMotion and _drag == i:
		var p := _to_board((event as InputEventMouseMotion).global_position)
		if not _moved and p.distance_to(_drag_from) > 14.0:
			_moved = true
			_held = -1
		if _moved:
			var node: Node3D = _gems[i]["node"]
			node.position = stage.call("before", p, stage.camera.position.distance_to(_board.position) - 0.35)
			node.rotation.x = 0.0


func _on_press(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and _held >= 0 and not _round_locked:
		var i := _held
		_held = -1
		_put(i, _to_board((event as InputEventMouseButton).global_position))


## Over this height (the board's metres) a dot is "above".
func _middle_line() -> float:
	var box: AABB = Letters3D.parts(_text(str(_current.get("correct", ""))))["box"]
	return box.size.y * _k * (0.18 if box.size.y > box.size.x * 0.75 else 0.0) - 0.02


## Let go over the board: above the letter's middle or below it. Anywhere else: back.
func _put(i: int, at: Vector2) -> void:
	var c: Vector2 = stage.call("project", _board.position)
	var corner: Vector2 = stage.call("project", _board.transform * Vector3(1.32, 0.92, 0.0))
	var half := (corner - c).abs()
	if absf(at.x - c.x) < half.x + 40.0 and absf(at.y - c.y) < half.y + 60.0:
		var line: Vector2 = stage.call("project", _board.transform * Vector3(0.0, _middle_line(), 0.0))
		_gems[i]["zone"] = "a" if at.y < line.y else "b"
		AudioManager.play_ui_sound(AudioManager.ui_click)
	else:
		_gems[i]["zone"] = ""
		note_slip("drag")
	_settle()


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	var c: Vector2 = stage.call("project", _board.position)
	var corner: Vector2 = stage.call("project", _board.transform * Vector3(1.32, 0.92, 0.0))
	var half := (corner - c).abs()
	_press.position = c - half
	_press.size = half * 2.0
	_press.mouse_filter = Control.MOUSE_FILTER_STOP if _held >= 0 else Control.MOUSE_FILTER_IGNORE
	for i in _gems.size():
		var node: Node3D = _gems[i]["node"]
		var at: Vector2 = stage.call("project", node.position)
		var r := 78.0 if str(_gems[i]["zone"]) == "" else 56.0
		var button: Button = _gems[i]["button"]
		button.position = at - Vector2(r, r)
		button.size = Vector2(r, r) * 2.0
		if i == _held:
			node.position.y = (_gems[i]["home"] as Vector3).y + 0.16 + 0.05 * sin(_clock * 6.0)


func _draw_hand(ci: Control, t: float) -> void:
	if _held >= 0:   # both places offer themselves; neither is shown as right
		for zone: String in ["a", "b"]:
			var at: Vector2 = stage.call("project", _board.transform * _places(zone, 1)[0])
			ci.draw_arc(at, 46.0 + 5.0 * sin(t * 5.0), 0.0, TAU, 40, Color(1.0, 0.76, 0.2, 0.95), 7.0, true)
	if _round > 1 or _round_locked or _drag >= 0 or _held >= 0 or _still < 3.0 or _gems.is_empty() or str(_gems[0]["zone"]) != "":
		return
	# The first time: a dot can be carried to the board (to its middle: where is for the child to find).
	var from: Vector2 = stage.call("project", (_gems[0]["node"] as Node3D).position)
	var to: Vector2 = stage.call("project", _board.position)
	HandArt.draw(ci, from.lerp(to, smoothstep(0.1, 0.8, fmod(t * 0.4, 1.0))), 1.0, 1.0, 0.0)


func _choice_control(_letter_id: String) -> Control:
	return _press


## After two misses Doel shows it herself: the dots go to their places, the child touches ✓.
func _give_hint() -> void:
	super._give_hint()
	if assessment or _round_locked or _current.is_empty():
		return
	_lay(str(_current.get("correct", "")))


## The dots of this letter go to their places.
func _lay(id: String) -> void:
	var zone := _zone_of(id)
	var many: int = (Letters3D.parts(_text(id))["dots"] as Array).size()
	for i in _gems.size():
		_gems[i]["zone"] = zone if i < many else ""
	_settle()


func _avoid_controls() -> Array[Control]:
	return [_press, _ok] as Array[Control]
