extends Control
## WorldMap - "গ্রামের পথ": the six places of the run as one living little land (VillagePath), opened from
## the home screen's map button, and by itself when a child comes back home from a level.
##
## A white dashed way winds from place to place. Every place has a round number with its name and five
## stars for its five levels (gold once a level has a star); the one the child plays now glows, and the
## child's own hero stands there with Doel. A locked place has a lock and only wiggles; an open one
## opens its card (StageSheet). The first time a new place is open, the hero runs over to it.
## The round red ✕ and the phone's Back go home.

signal closed
signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const VillagePath = preload("res://scripts/ui/village_path.gd")
const StageSheetScript = preload("res://scripts/ui/stage_sheet.gd")
const StarBurst = preload("res://scripts/ui/star_burst.gd")
## The place the hero stood at when the map was last seen.
const SEEN_KEY := "path_seen"
const DISC := 116.0

var _root: Control
var _right_edge: Control
var _land: Control
var _way: Control
var _stops: Array[Button] = []
var _toast: Label
var _toast_tween: Tween
var _current: int = 1


## The first level of `stage` without stars yet, else the last open one.
static func default_level_for(stage: int) -> int:
	var open := ListenManager.get_unlocked_level_in(stage)
	for lv in range(1, open + 1):
		if ListenManager.get_stage_level_stars(stage, lv) == 0:
			return lv
	return maxi(1, open)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_land = VillagePath.new()
	_land.name = "Land"
	add_child(_land)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_build()
	_fit()
	_refresh()
	KidUI.open_screen(self, _root)
	_greet()


func _build() -> void:
	_way = Way.new()
	_way.name = "Way"
	_way.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_way.size = KidUI.BASE_SIZE
	_root.add_child(_way)
	for i in ListenManager.get_stage_count():
		_build_stop(i + 1)
	var ribbon := Kit.ribbon("গ্রামের পথ", 700.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 4)
	_root.add_child(ribbon)
	_right_edge = Control.new()
	_right_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right_edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)
	_toast = Kit.label("", 36, Color.WHITE)
	_toast.name = "Toast"
	_toast.add_theme_stylebox_override("normal", KidUI.make_style(Color(0.05, 0.28, 0.21, 0.95), Kit.GOLD, 4, 34))
	_toast.position = Vector2(400, 806)
	_toast.size = Vector2(800, 74)
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _build_stop(stage: int) -> void:
	var button: Button = Kit.PressButton.new()
	button.name = "Stop%d" % stage
	button.size = Vector2(230, 206)
	button.pivot_offset = Vector2(115, 58)
	var face := button.get("face") as Control
	button.add_child(face)
	var glow := Kit.pic("glow", Vector2(330, 330), Vector2(115 - 165, 58 - 165))
	glow.name = "Glow"
	glow.modulate = Color(1.0, 0.88, 0.30, 0.95)
	face.add_child(glow)
	var art := Vector2(DISC, DISC) * 176.0 / 148.0
	var at := Vector2(115.0 - art.x * 0.5, DISC * 0.5 - art.y * 0.5)
	face.add_child(Kit.pic("disc_lip", art, at))
	for color: String in ["green", "gold", "stone"]:
		var disc := Kit.pic("disc_" + color, art, at)
		disc.name = "Disc_" + color
		face.add_child(disc)
	var number := Kit.label(KidUI.bn(stage), 68, Color.WHITE, Color(0, 0.16, 0.10, 0.6))
	number.name = "Number"
	number.position = Vector2(115 - 60, -4)
	number.size = Vector2(120, 112)
	face.add_child(number)
	var lock := Kit.pic("i_lock", Vector2(78, 78), Vector2(115 - 39, 16))
	lock.name = "Lock"
	face.add_child(lock)
	var place := str(ListenManager.get_stage_info(stage).get("place", ""))
	face.add_child(Kit.patch("pill_cream", Vector2(208, 92), Vector2(11, 112)))
	var title := Kit.label(place, 34)
	title.name = "Title"
	title.position = Vector2(11, 107)
	title.size = Vector2(208, 50)
	face.add_child(title)
	for lv in ListenManager.get_level_count():
		var star := Kit.pic("star", Vector2(32, 32), Vector2(115.0 - 85.0 + 34.0 * float(lv), 152))
		star.name = "Star_%d" % (lv + 1)
		face.add_child(star)
	button.pressed.connect(_on_stop_pressed.bind(stage))
	_root.add_child(button)
	_stops.append(button)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_right_edge.position = Vector2(spare.x, -spare.y)
	_lay.call_deferred()


## The numbers and the way lie where the camera has their places.
func _lay() -> void:
	var on_board := func(p: Vector2) -> Vector2: return (p - _root.position) / _root.scale.x
	for i in _stops.size():
		var at: Vector2 = on_board.call(_land.call("anchor", i + 1))
		_stops[i].position = Vector2(at.x - 115.0, clampf(at.y - 100.0, 96.0, 690.0))
	var ways: Array[PackedVector2Array] = []
	for i in _stops.size() - 1:
		var line := PackedVector2Array()
		for p: Vector2 in _land.call("way", i + 1):
			line.append(on_board.call(p))
		ways.append(line)
	_way.set("ways", ways)
	_way.set("open", _open_ways())
	_way.queue_redraw()


func _open_ways() -> int:
	return ListenManager.get_unlocked_stage() - 1


func _refresh() -> void:
	_current = clampi(ListenManager.get_reached_stage(), 1, _stops.size())
	if not ListenManager.is_stage_unlocked(_current):
		_current = ListenManager.get_unlocked_stage()
	for i in _stops.size():
		var stage := i + 1
		var face := _stops[i].get("face") as Control
		var open := ListenManager.is_stage_unlocked(stage)
		var done := ListenManager.is_stage_complete(stage)
		var here := stage == _current
		(face.get_node("Glow") as Control).visible = here
		(face.get_node("Disc_gold") as Control).visible = open and done
		(face.get_node("Disc_green") as Control).visible = open and not done
		(face.get_node("Disc_stone") as Control).visible = not open
		(face.get_node("Number") as Control).visible = open
		(face.get_node("Number") as Label).add_theme_color_override("font_color", Color("5A3A06") if done else Color.WHITE)
		(face.get_node("Number") as Label).add_theme_color_override("font_shadow_color", Color(1.0, 0.95, 0.7, 0.7) if done else Color(0, 0.16, 0.10, 0.6))
		(face.get_node("Lock") as Control).visible = not open
		(face.get_node("Title") as Label).modulate.a = 1.0 if open else 0.6
		for lv in ListenManager.get_level_count():
			(face.get_node("Star_%d" % (lv + 1)) as Control).modulate = Color.WHITE if ListenManager.get_stage_level_stars(stage, lv + 1) > 0 else Color(0.55, 0.52, 0.46, 0.35)
	var glow := (_stops[_current - 1].get("face") as Control).get_node("Glow") as Control
	glow.pivot_offset = glow.size * 0.5
	if not glow.has_meta("breathes"):
		glow.set_meta("breathes", true)
		KidUI.breathe(glow, 0.10, 1.4)
	_way.set("open", _open_ways())
	_way.queue_redraw()


## The hero is where the child plays; a place that has just opened, it runs to it.
func _greet() -> void:
	var saved: Variant = SaveManager.get_setting(SEEN_KEY, null)
	var was := int(saved) if saved is int or saved is float else _current
	SaveManager.set_setting(SEEN_KEY, _current)
	if was < 1 or was >= _current:
		_land.call("stand_at", _current)
		return
	_land.call("stand_at", was)
	var here := _stops[_current - 1]
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		_land.call("stand_at", _current, true)
		AudioManager.play_coin_sound()
		var stars := StarBurst.new()
		_root.add_child(stars)
		stars.burst(here.position + here.pivot_offset, 18)
		var pop := here.create_tween()
		pop.tween_property(here, "scale", Vector2.ONE * 1.25, 0.2)
		pop.tween_property(here, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_show_toast(Lang.f("নতুন জায়গা খুলেছে: %s!", str(ListenManager.get_stage_info(_current).get("place", "")))))


func _show_toast(text: String) -> void:
	_toast.text = text
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _on_stop_pressed(stage: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var button := _stops[stage - 1]
	if not ListenManager.is_stage_unlocked(stage):
		var wiggle := button.create_tween()
		for angle in [0.10, -0.10, 0.07, -0.05, 0.0]:
			wiggle.tween_property(button, "rotation", angle, 0.07)
		_show_toast("আগের জায়গাটা শেষ করলে এটা খুলবে")
		return
	open_stage(stage)


## Opens the level card of an open place.
func open_stage(stage: int) -> void:
	if has_node("StageSheet"):
		return
	var sheet := Control.new()
	sheet.name = "StageSheet"
	sheet.set_script(StageSheetScript)
	sheet.set("stage", stage)
	var lv := default_level_for(stage)
	if GameManager.current_listen_stage == stage \
			and ListenManager.is_level_unlocked(stage, GameManager.current_listen_level):
		lv = GameManager.current_listen_level
	sheet.set("level", lv)
	sheet.connect("closed", func() -> void:
		(_land.get("stage") as Control).call("put_away", false)
		_land.call("wake", 1.0)
		_refresh())
	sheet.connect("start_requested", func(s: int, l: int) -> void: start_requested.emit(s, l))
	add_child(sheet)
	# (What lies under the card is not drawn.)
	(_land.get("stage") as Control).call("put_away", true)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if has_node("StageSheet"):
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


## The dashed way: white as far as it is open, pale beyond.
class Way extends Control:
	var ways: Array[PackedVector2Array] = []
	var open: int = 0

	func _draw() -> void:
		# (All dashes of one colour in one go: a hundred of them drawn one by one are a hundred draw calls.)
		var paths: Array = [[], []]   # the way gone, the way to come
		for i in ways.size():
			for dash in _dashes(ways[i]):
				(paths[0] if i < open else paths[1]).append([dash[0], dash[-1]])
		_stroke(paths[0] + paths[1], Vector2(0, 4), 17.0, Color(0.32, 0.24, 0.08, 0.35), false)
		_stroke(paths[0], Vector2.ZERO, 13.0, Color("FFFBE6"), true)
		_stroke(paths[1], Vector2.ZERO, 13.0, Color("CFDDA6"), true)

	func _stroke(dashes: Array, off: Vector2, wide: float, color: Color, ends: bool) -> void:
		if dashes.is_empty():
			return
		var lines := PackedVector2Array()
		for dash: Array in dashes:
			lines.append_array([dash[0] + off, dash[1] + off])
		draw_multiline(lines, color, wide)
		if ends:
			for p in lines:
				draw_texture_rect(_round(), Rect2(p - Vector2.ONE * wide * 0.5, Vector2.ONE * wide), false, color)

	static var _dot: GradientTexture2D

	static func _round() -> Texture2D:
		if _dot == null:
			_dot = GradientTexture2D.new()
			_dot.width = 32
			_dot.height = 32
			_dot.fill = GradientTexture2D.FILL_RADIAL
			_dot.fill_from = Vector2(0.5, 0.5)
			_dot.fill_to = Vector2(1.0, 0.5)
			_dot.gradient = Gradient.new()
			_dot.gradient.offsets = PackedFloat32Array([0.0, 0.90, 1.0])
			_dot.gradient.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
		return _dot

	## The way cut into pieces of 24 with 20 between them.
	func _dashes(line: PackedVector2Array) -> Array[PackedVector2Array]:
		var out: Array[PackedVector2Array] = []
		var walked := 0.0
		var now := PackedVector2Array()
		for k in range(1, line.size()):
			var length := line[k - 1].distance_to(line[k])
			var steps := maxi(1, int(length / 6.0))
			for s in steps:
				if fmod(walked, 44.0) < 24.0:
					now.append(line[k - 1].lerp(line[k], float(s) / float(steps)))
				elif not now.is_empty():
					out.append(now)
					now = PackedVector2Array()
				walked += length / float(steps)
		if not now.is_empty():
			out.append(now)
		return out
