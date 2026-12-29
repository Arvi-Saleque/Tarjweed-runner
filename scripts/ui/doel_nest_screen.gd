extends Control
## DoelNestScreen - "দোয়েলের বাসা": Doel's nest on the bough of the old mango tree, over the pond of
## the village. Each level finished for the first time brings one thing (scripts/story/doel_nest.gd);
## they wait on the tray, and the child puts them in: a touch on the nest puts the next one just
## there, a touch on the tray lets it fly in by itself. The nest grows with them, from a few twigs to
## a full bowl with leaves. Doel hops and sings; touched, she sings too. She is never hungry, and
## nothing is ever lost.

signal closed

const DoelNest = preload("res://scripts/story/doel_nest.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const StarBurst = preload("res://scripts/ui/star_burst.gd")

const NEST := Vector3(0.15, 5.0, 6.0)
const EYE := Vector3(0.0, 7.0, 10.9)
const LOOK := Vector3(0.0, 5.06, 5.4)
const FOV := 40.0
## Doel stands on the rim, as high as the nest is by now (at first on the bough beside it).
const RIM: Array[Vector3] = [Vector3(1.42, 0.18, 0.05), Vector3(1.02, 0.36, 0.08), Vector3(1.02, 0.60, 0.08), Vector3(1.02, 0.64, 0.08)]
const DOEL_SIZE := 2.7
## A place in the nest is saved as it always was, on a nest 250 to each side (DoelNest).
const SAVED := 250.0
const REACH := Vector2(210.0, 60.0)
const TRAY := Rect2(330, 716, 940, 150)
const SLOTS := 5

var _root: Control
var _left_edge: Control
var _right_edge: Control
var _stage: Control
var _low: bool = false
var _sleep: float = 0.0
var _nest: MeshInstance3D
var _things: Array[Node3D] = []
var _doel: Node3D
var _hop: Tween
var _perch: Vector3 = NEST + RIM[0]
var _hint: Label
var _slots: Control
var _flying: bool = false
var _size_now: int = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_low = GraphicsSettings.get_level() == "low"
	_build_tree()
	_root = KidUI.make_screen(self, Color(0.0, 0.1, 0.0, 0.0))
	_build()
	resized.connect(_fit)
	_fit()
	_fill_nest()
	_refresh()
	KidUI.open_screen(self, _root)


# =============================================================================
# The tree
# =============================================================================

func _build_tree() -> void:
	_stage = Stage3D.new()
	_stage.name = "Tree"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	PresetStage.build(_stage, "riverbank")
	_stage.sun.rotation_degrees = Vector3(-40.0, 26.0, 0.0)
	_stage.env.ambient_light_energy = 0.95
	for one: Array in [["great_bough", NEST, 1.0, 0.0], ["mango_spray", Vector3(-2.55, 6.55, 7.4), 0.66, 0.3], ["mango_spray", Vector3(-1.75, 7.15, 6.8), 0.55, 2.1], ["mango_spray", Vector3(2.55, 7.0, 7.0), 0.55, 1.2], ["mango_spray", Vector3(3.4, 7.0, 6.2), 0.60, 4.0]]:
		(_stage.call("add_village", one[0], one[1], one[2], one[3]) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nest = _stage.call("add_village", "great_nest_0", NEST, 1.0, 0.0)
	_nest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_doel = _stage.call("add_doel", NEST + RIM[0], DOEL_SIZE, -0.75)


## How far the nest is: a few twigs, half a bowl, a bowl, a bowl with leaves.
static func size_for(placed: int) -> int:
	var all := float(ListenManager.get_stage_count() * ListenManager.get_level_count())
	return 0 if placed == 0 else (1 if float(placed) < all * 0.30 else (2 if float(placed) < all * 0.65 else 3))


func _fill_nest() -> void:
	for node in _things:
		node.queue_free()
	_things.clear()
	var placed := DoelNest.get_placed()
	for i in placed.size():
		_things.append(_thing(str(placed[i][0]), Vector2(float(placed[i][1]), float(placed[i][2])), float(placed[i][3]), i))
	_grow_nest(false)


func _grow_nest(show: bool) -> void:
	var now := size_for(DoelNest.get_placed().size())
	if now == _size_now:
		return
	_size_now = now
	_perch = NEST + RIM[now]
	_doel.position = _perch
	_nest.mesh = PremiumMeshes.get_mesh("great_nest_%d" % now)
	if show:
		var give := create_tween()
		give.tween_property(_nest, "scale", Vector3(1.10, 0.82, 1.10), 0.10)
		give.tween_property(_nest, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_sparkle(NEST + Vector3(0.0, 0.5, 0.6), 18)


## Where a saved place is in the nest: low in the middle, higher towards the rim, and what came
## later lies on what was there.
func _in_nest(at: Vector2, i: int) -> Vector3:
	var x := at.x / SAVED * 0.80
	var z := (at.y + 18.0) / 42.0 * 0.46
	var rim: float = [0.06, 0.34, 0.60, 0.62][size_for(maxi(i + 1, DoelNest.get_placed().size()))]
	return NEST + Vector3(x, rim * 0.62 + rim * 0.42 * smoothstep(0.30, 0.92, Vector2(x, z * 1.2).length()) + 0.010 * float(mini(i, 14)), z)


func _thing(kind: String, at: Vector2, turn: float, i: int) -> Node3D:
	var node := _stage.call("add_village", DoelNest.MODELS.get(kind, "straw"), _in_nest(at, i), 0.60, turn + 0.9 * float(i % 3)) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.rotation.z = 0.18 * signf(-at.x)
	return node


# =============================================================================
# The page
# =============================================================================

func _build() -> void:
	_left_edge = Control.new()
	_right_edge = Control.new()
	for edge: Control in [_left_edge, _right_edge]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	# The nest and Doel are touched where they are in the picture.
	var field := Control.new()
	field.name = "Field"
	field.position = Vector2(-800, 120)
	field.size = Vector2(3200, 560)
	field.gui_input.connect(_on_field)
	_root.add_child(field)
	var ribbon := Kit.ribbon("দোয়েলের বাসা", 700.0, 58)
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
	var song: Button = Kit.RoundButton.new().setup("gold", 96.0, "s_sound_on", 0.72)
	song.name = "Sing"
	song.position = Vector2(1484, 134)
	song.pressed.connect(_sing)
	_right_edge.add_child(song)
	_root.add_child(Kit.patch("panel", TRAY.size + Vector2(44, 44), TRAY.position - Vector2(22, 14)))
	_slots = Control.new()
	_slots.name = "Tray"
	_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slots.position = TRAY.position
	_root.add_child(_slots)
	_root.add_child(Kit.patch("pill_cream", Vector2(900, 76), Vector2(350, 622)))
	_hint = Kit.label("", 32)
	_hint.name = "Hint"
	_hint.position = Vector2(370, 621)
	_hint.size = Vector2(860, 62)
	_root.add_child(_hint)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_left_edge.position = -spare
	_right_edge.position = Vector2(spare.x, -spare.y)
	_stage.call("look", EYE, LOOK, rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)))))
	_wake(1.0)


func _on_board(at: Vector3) -> Vector2:
	return ((_stage.call("project", at) as Vector2) - _root.position) / _root.scale.x


func _refresh() -> void:
	for child in _slots.get_children():
		_slots.remove_child(child)   # (its name is free again)
		child.queue_free()
	var pending := DoelNest.get_pending_count()
	var placed := DoelNest.get_placed().size()
	var done := placed >= ListenManager.get_stage_count() * ListenManager.get_level_count()
	var wide := (TRAY.size.x - 24.0 * 2.0 - 16.0 * float(SLOTS - 1)) / float(SLOTS)
	for i in SLOTS:
		var here := Rect2(24.0 + (wide + 16.0) * float(i), 8, wide, 134)
		if pending == 0 and done:   # (nothing waits any more: what came last)
			var last := Kit.patch("card", here.size + Vector2(24, 24), here.position - Vector2(12, 8))
			_slots.add_child(last)
			_slots.add_child(_picture(DoelNest.KINDS[(placed - SLOTS + i) % DoelNest.KINDS.size()], here.position + Vector2((wide - 150.0) * 0.5, -10)))
			continue
		if i >= pending:
			var shut := Control.new()
			shut.name = "Locked_%d" % i
			shut.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shut.position = here.position
			shut.add_child(Kit.patch("well", here.size + Vector2(12, 8), Vector2(-6, -4)))
			shut.add_child(Kit.pic("i_lock", Vector2(84, 84), Vector2((wide - 84.0) * 0.5, 22)))
			shut.modulate = Color(1, 1, 1, 0.75)
			_slots.add_child(shut)
			continue
		var kind := DoelNest.KINDS[(placed + i) % DoelNest.KINDS.size()]
		var card: Button = Kit.PressButton.new()
		card.name = "Thing_%d" % i
		card.size = here.size
		card.pivot_offset = here.size * 0.5
		card.position = here.position
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("card_on" if i == 0 else "card", here.size + Vector2(24, 24), Vector2(-12, -8)))
		face.add_child(_picture(kind, Vector2((wide - 150.0) * 0.5, -10)))
		card.pressed.connect(_on_tray)
		_slots.add_child(card)
		if i == 0:
			KidUI.breathe(card, 0.04, 1.3)
	if pending > 0:
		var more := Lang.f(" (আরো %sটা আছে)", KidUI.bn(pending - 1)) if pending > 1 else ""
		say(Lang.f("নতুন %s! বাসার যেখানে খুশি ছুঁয়ে বসাও%s", [DoelNest.item_name(DoelNest.get_next_kind()), more]))
	elif done:
		say("বাসা পুরো তৈরি! দোয়েল খুব খুশি")
	elif placed == 0:
		say("লেভেল শেষ করলে বাসার জন্য খড়, পাতা, পালক আসবে")
	else:
		say(Lang.f("বাসায় %sটা জিনিস · নতুন লেভেল শেষ করলে আরো আসবে", KidUI.bn(placed)))


func _picture(kind: String, at: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = DoelNest.icon(kind)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = at
	picture.size = Vector2(150, 150)
	return picture


func say(text: String) -> void:
	_hint.text = text
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	_hint.add_theme_font_size_override("font_size", int(minf(32.0, 32.0 * 850.0 / maxf(wide, 1.0))))


## On Low the tree is a still picture; it moves only while something happens in it.
func _wake(seconds: float) -> void:
	_sleep = maxf(_sleep, seconds)
	_stage.call("freeze", false)


func _process(delta: float) -> void:
	if _low and _sleep > 0.0:
		_sleep -= delta
		if _sleep <= 0.0:
			_stage.call("freeze", true)


# =============================================================================
# Putting things in
# =============================================================================

func _on_field(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var at: Vector2 = event.position + Vector2(-800, 120)
	var bird := _on_board(_perch + Vector3(0.0, 0.42, 0.0))
	if at.distance_to(bird) < 120.0:
		_sing()
		return
	var middle := _on_board(NEST + Vector3(0.0, 0.45, 0.0))
	var one := (_on_board(NEST + Vector3(1.0, 0.45, 0.0)).x - middle.x) / SAVED
	var rel := (at - middle) / one
	if pow(rel.x / 300.0, 2.0) + pow(rel.y / 190.0, 2.0) <= 1.0:
		_put(rel)


func _on_tray() -> void:
	_put(Vector2(randf_range(-150.0, 150.0), randf_range(-46.0, 14.0)))


## The next waiting thing flies from the tray to `at` (a place of the nest, as it is saved).
func _put(at: Vector2) -> void:
	if _flying or DoelNest.get_pending_count() <= 0:
		return
	# Kept on the rim and in the bowl, so nothing ever floats in the air.
	var place := Vector2(clampf(at.x, -REACH.x, REACH.x), clampf(at.y, -REACH.y, 24.0))
	var kind := DoelNest.get_next_kind()
	var turn := randf_range(-0.7, 0.7)
	if not DoelNest.place_next(place, turn):
		return
	_flying = true
	_wake(3.4)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_refresh()
	var index := _things.size()
	var node := _thing(kind, place, turn, index)
	_things.append(node)
	var to := node.position
	var from := NEST + Vector3(-1.5, -1.5, 2.6)
	var way := create_tween()
	way.tween_method(func(f: float) -> void:
		node.position = from.lerp(to, f) + Vector3(0.0, sin(f * PI) * 1.5, 0.0)
		node.scale = Vector3.ONE * lerpf(0.80, 0.60, f), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	way.tween_callback(func() -> void:
		_flying = false
		AudioManager.play_coin_sound()
		_sparkle(to, 10)
		_grow_nest(true)
		_sing())


func _sparkle(at: Vector3, count: int) -> void:
	var stars := StarBurst.new()
	_root.add_child(stars)
	stars.burst(_on_board(at), count)


## Doel hops, spreads her wings and sings.
func _sing() -> void:
	_wake(3.0)
	AudioManager.play_sfx(AudioManager.sfx_level_complete)
	_stage.call("play_anim", _doel, ["WingCelebrate", "HappyJump"] as Array[String])
	if _hop:
		_hop.kill()
	_doel.position = _perch
	_hop = create_tween()
	_hop.tween_property(_doel, "position:y", _perch.y + 0.30, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hop.tween_property(_doel, "position:y", _perch.y, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_hop.tween_interval(1.0)
	_hop.tween_callback(func() -> void: _stage.call("play_anim", _doel, ["Talk"] as Array[String]))
	_hop.tween_interval(1.2)
	_hop.tween_callback(func() -> void: _stage.call("play_anim", _doel, ["Idle"] as Array[String]))


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
