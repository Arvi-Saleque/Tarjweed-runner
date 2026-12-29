extends RefCounted
## Kit - the P3 look every screen shares: cream panels with gold rims, plump
## emerald buttons that go down under a finger, round picture buttons and the
## Baloo letters. The pictures are one texture (tools/ui/kit.py draws it), so
## a whole screen of buttons is a few draw calls and nothing is redrawn while
## it moves: buttons only change place and size.
##
##   Kit.pic(name, size)            one piece as a picture
##   Kit.patch(name, size)          a panel, card or pill that grows
##   Kit.label(text, size, colour)  Baloo Da 2
##   RoundButton, PlayButton, PillButton, PlaceBadge
##   CardButton, Tile, DyeButton, Switch, Loudness, Segments: what the pages are made of
##   Portrait                       a small 3D picture: the hero, a ride

const R = preload("res://scripts/ui/kit/kit_rects.gd")
const SHEET := preload("res://assets/premium/ui/kit/T_UIKit.png")
const BALOO := preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const GREEN := Color("00965E")
const GOLD := Color("FFBE32")
const CREAM := Color("FFF6DF")
const INK := Color("103D30")
const PURPLE := Color("933DC7")
const BLUE := Color("168FD5")
const CORAL := Color("F45345")

## How far a face goes down, and how long down and up again take.
const PRESS_DOWN := 0.06
const PRESS_UP := 0.34

static var _pieces: Dictionary = {}
static var _bold: FontVariation


static func piece(name: String) -> AtlasTexture:
	if not _pieces.has(name):
		var t := AtlasTexture.new()
		t.atlas = SHEET
		t.region = R.RECTS[name]
		_pieces[name] = t
	return _pieces[name]


static func font() -> Font:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = BALOO
		_bold.variation_embolden = 0.55
		_bold.fallbacks = [UITheme.font_bangla] if UITheme.font_bangla else []
	return _bold


static func pic(name: String, size: Vector2, at: Vector2 = Vector2.ZERO) -> TextureRect:
	var node := TextureRect.new()
	node.texture = piece(name)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = size
	return node


## A piece whose edges keep their size: the panel, a card, a pill.
static func patch(name: String, size: Vector2, at: Vector2 = Vector2.ZERO) -> NinePatchRect:
	var node := NinePatchRect.new()
	node.texture = SHEET
	node.region_rect = R.RECTS[name]
	var edge: Array = R.PATCH[name]
	node.patch_margin_left = edge[0]
	node.patch_margin_top = edge[1]
	node.patch_margin_right = edge[2]
	node.patch_margin_bottom = edge[3]
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.scale = Vector2.ONE / R.SCALE
	node.position = at
	node.size = size * R.SCALE
	return node


static func label(text: String, size: int, color: Color = INK, shade: Color = Color.TRANSPARENT) -> Label:
	var node := Label.new()
	node.text = text
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font", font())
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	if shade.a > 0.0:
		node.add_theme_color_override("font_shadow_color", shade)
		node.add_theme_constant_override("shadow_offset_x", 0)
		node.add_theme_constant_override("shadow_offset_y", maxi(2, size / 16))
		node.add_theme_constant_override("shadow_outline_size", maxi(2, size / 14))
	return Lang.fit(node)


## The emerald ribbon with a title, `width` with its tails.
static func ribbon(text: String, width: float, size: int = 52) -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = Vector2(width, 138)
	node.add_child(patch("ribbon", node.size))
	var title := label(text, size, Color.WHITE, Color(0, 0.16, 0.10, 0.55))
	title.name = "Title"
	title.position = Vector2(80, 8)
	title.size = Vector2(width - 160, 92)
	node.add_child(title)
	return node


## "নতুন!": a small red flag that breathes, for the corner of a card.
static func badge(text: String = "নতুন!", font_size: int = 30) -> Control:
	var node := PanelContainer.new()
	node.name = "NewTag"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := KidUI.make_style(Color("E8413A"), Color("FFF6DF"), 4, 26, 18)
	look.content_margin_top = -4
	look.content_margin_bottom = 2
	look.shadow_color = Color(0.2, 0.05, 0.0, 0.35)
	look.shadow_size = 5
	look.shadow_offset = Vector2(0, 3)
	node.add_theme_stylebox_override("panel", look)
	node.add_child(label(text, font_size, Color.WHITE))
	node.custom_minimum_size = Vector2(font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 44.0, font_size * 1.7)
	node.size = node.custom_minimum_size
	KidUI.breathe(node, 0.07, 1.1)
	return node


## A rounded rim over a square picture of `box`: it reaches far enough out to cover the picture's
## corners, and `inner` over its edge.
static func rim(box: Rect2, radius: float, color: Color, inner: float = 5.0) -> Panel:
	var out := ceilf(radius * 0.32)
	var node := Panel.new()
	node.name = "Rim"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = box.position - Vector2.ONE * out
	node.size = box.size + Vector2.ONE * out * 2.0
	var line := StyleBoxFlat.new()
	line.draw_center = false
	line.border_color = color
	line.set_border_width_all(int(out + inner))
	line.set_corner_radius_all(int(radius))
	line.anti_aliasing = true
	node.add_theme_stylebox_override("panel", line)
	return node


## A line of a page: a cream strip with a picture and a name on the left.
static func row(box: Vector2, picture: String, text: String, font_size: int = 44) -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = box
	node.add_child(patch("row", box + Vector2(14, 12), Vector2(-7, -4)))
	node.add_child(pic(picture, Vector2(box.y - 16.0, box.y - 16.0), Vector2(22, 7)))
	var name_label := label(text, font_size)
	name_label.name = "Title"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.position = Vector2(box.y + 28.0, 0)
	name_label.size = Vector2(box.x - box.y - 40.0, box.y - 8.0)
	node.add_child(name_label)
	return node


## A page's scroll bar: a slim green one in a pale groove.
static func slim_bar(scroll: ScrollContainer) -> void:
	var bar := scroll.get_v_scroll_bar()
	for part: Array in [["scroll", Color(0.55, 0.45, 0.25, 0.22)], ["grabber", GREEN], ["grabber_highlight", GREEN], ["grabber_pressed", Color("007A4C")]]:
		var look := StyleBoxFlat.new()
		look.bg_color = part[1]
		look.set_corner_radius_all(6)
		look.content_margin_left = 6
		look.content_margin_right = 6
		bar.add_theme_stylebox_override(part[0], look)


## The same slow up and down for everything that floats.
static func float_y(t: float, phase: float) -> float:
	return 5.0 * sin(t * 1.7 + phase)


# =============================================================================
# Buttons
# =============================================================================

## What all kit buttons share: `face` goes down into the button under a
## finger and springs back.
class PressButton extends Button:
	var face: Control
	var depth: float = 6.0
	var _move: Tween

	func _init() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		set_meta("no_feel", true)
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		face = Control.new()
		face.name = "Face"
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button_down.connect(_go.bind(true))
		button_up.connect(_go.bind(false))

	func _ready() -> void:
		face.size = size

	func _go(down: bool) -> void:
		if _move and _move.is_valid():
			_move.kill()
		_move = create_tween().set_ease(Tween.EASE_OUT)
		_move.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_move.set_trans(Tween.TRANS_QUAD if down else Tween.TRANS_BACK)
		var time := PRESS_DOWN if down else PRESS_UP
		_move.tween_property(face, "position:y", depth if down else 0.0, time)


## A round button of `diameter` with a picture in it.
class RoundButton extends PressButton:
	var mark: TextureRect

	func setup(color: String, diameter: float, sign_name: String = "", fill: float = 0.70) -> RoundButton:
		size = Vector2(diameter, diameter)
		custom_minimum_size = size
		depth = 7.0 * diameter / 148.0
		# The disc is 148 of its 176 wide picture.
		var art := size * 176.0 / 148.0
		var at := (size - art) * 0.5
		add_child(Kit.pic("disc_lip", art, at))
		add_child(face)
		face.add_child(Kit.pic("ring" if color == "ring" else "disc_" + color, art, at))
		if not sign_name.is_empty():
			mark = Kit.pic(sign_name, size * fill, size * (1.0 - fill) * 0.5)
			mark.name = "Icon"
			face.add_child(mark)
		return self

	func show_sign(sign_name: String) -> void:
		mark.texture = Kit.piece(sign_name)


## The one big ▶ খেলি, with today's letters on a cream pill under it.
class PlayButton extends PressButton:
	const ART := Vector2(446, 226)
	var letters: Label

	func setup(text: String) -> PlayButton:
		size = Vector2(416, 188)
		custom_minimum_size = size
		pivot_offset = size * 0.5
		depth = 11.0
		var at := Vector2(-15, -8)
		add_child(Kit.pic("play_lip", ART, at))
		add_child(face)
		face.add_child(Kit.pic("play", ART, at))
		face.add_child(Kit.pic("s_play", Vector2(150, 150), Vector2(38, 12)))
		var word := Kit.label(text, 92, Color.WHITE, Color(0, 0.20, 0.12, 0.6))
		word.position = Vector2(170, 8)
		word.size = Vector2(200, 166)
		face.add_child(word)
		return self


## A wide button with a word: green to go on, red to leave.
## A small white sign (`sign_name`) may stand before the word, or after it.
class PillButton extends PressButton:
	var word: Label

	func setup(text: String, color: String, box: Vector2, font_size: int = 44, sign_name: String = "", after: bool = false) -> PillButton:
		size = box
		custom_minimum_size = box
		depth = 5.0
		add_child(face)
		face.add_child(Kit.patch("pill_" + color, box + Vector2(16, 22), Vector2(-8, -6)))
		word = Kit.label(text, font_size, Color.WHITE, Color(0, 0, 0, 0.35))
		word.size = box - Vector2(0, 6)
		face.add_child(word)
		if not sign_name.is_empty():
			var wide := font_size * 1.55
			var text_wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var left := (box.x - wide - text_wide - 6.0) * 0.5
			word.size.x = text_wide + 4.0
			word.position.x = left if after else left + wide + 4.0
			face.add_child(Kit.pic(sign_name, Vector2(wide, wide), Vector2(left + text_wide + 6.0 if after else left, (box.y - 6.0 - wide) * 0.5)))
		return self


## A card that can be the chosen one: mint, a thicker gold rim, a green tick.
class CardButton extends PressButton:
	var back: NinePatchRect
	var tick: Control

	func setup(box: Vector2, on: bool = false) -> CardButton:
		size = box
		custom_minimum_size = box
		depth = 5.0
		add_child(face)
		tick = Kit.RoundButton.new().setup("green", 62.0, "s_check", 0.74)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.position = Vector2(box.x - 66.0, 8.0)
		face.add_child(tick)
		set_on(on)
		return self

	func set_on(on: bool) -> void:
		if back:
			back.free()
		back = Kit.patch("card_on" if on else "card", size + Vector2(24, 24), Vector2(-12, -8))
		face.add_child(back)
		face.move_child(back, 0)
		if on and not tick.visible and is_inside_tree():
			KidUI.pop_in(tick)
		tick.visible = on


## A colour to pick. The chosen one has a tick, a gift not given yet a lock.
class DyeButton extends PressButton:
	var mark: TextureRect

	func setup(color: Color, diameter: float) -> DyeButton:
		size = Vector2(diameter, diameter)
		custom_minimum_size = size
		depth = 3.0
		add_child(face)
		var art := size * 96.0 / 86.0
		var disc := Kit.pic("dye", art, (size - art) * 0.5)
		disc.modulate = color
		face.add_child(disc)
		face.add_child(Kit.pic("dye_rim", art, (size - art) * 0.5))
		mark = Kit.pic("s_check", size * 0.76, size * 0.12)
		# A white tick is lost on a white coat.
		mark.modulate = INK if color.get_luminance() > 0.62 else Color.WHITE
		face.add_child(mark)
		return self

	func show_state(chosen: bool, locked: bool) -> void:
		mark.texture = Kit.piece("s_lock" if locked and not chosen else "s_check")
		mark.visible = chosen or locked


## A wide card with a picture and a name, and a small line under it (what is
## chosen now).
class Tile extends PressButton:
	var note: Label
	var title: Label

	func setup(box: Vector2, picture: String, text: String, font_size: int = 40) -> Tile:
		size = box
		custom_minimum_size = box
		depth = 5.0
		add_child(face)
		face.add_child(Kit.patch("card", box + Vector2(24, 24), Vector2(-12, -8)))
		var tall := box.y - 32.0
		var pic := Kit.pic(picture, Vector2(tall, tall), Vector2(20, 12))
		pic.name = "Picture"
		face.add_child(pic)
		title = Kit.label(text, font_size)
		title.name = "Title"
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.add_theme_constant_override("line_spacing", -int(font_size * 0.75))
		title.position = Vector2(tall + 26.0, 0)
		title.size = Vector2(box.x - tall - 42.0, box.y - 6.0)
		face.add_child(title)
		note = Kit.label("", 28, Color("8A5A10"))
		note.position = Vector2(tall + 26.0, box.y - 62.0)
		note.size = Vector2(box.x - tall - 42.0, 44)
		face.add_child(note)
		return self

	func set_note(text: String) -> void:
		note.text = text
		title.size.y = size.y - (6.0 if text.is_empty() else 46.0)


## On / off, with a knob that slides over.
class Switch extends PressButton:
	signal changed(on: bool)
	var on: bool = false
	var knob: TextureRect
	var _tracks: Array[TextureRect] = []

	func setup(is_on: bool) -> Switch:
		on = is_on
		size = Vector2(150, 88)
		custom_minimum_size = size
		depth = 0.0
		add_child(face)
		for name in ["switch_off", "switch_on"]:
			var track := Kit.pic(name, Vector2(150, 87))
			_tracks.append(track)
			face.add_child(track)
		knob = Kit.pic("knob", Vector2(88, 90))
		face.add_child(knob)
		_place(1.0 if on else 0.0)
		pressed.connect(func() -> void: set_on(not on, true))
		return self

	func set_on(is_on: bool, tell: bool = false) -> void:
		on = is_on
		var slide := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		slide.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		slide.tween_method(_place, 0.0 if on else 1.0, 1.0 if on else 0.0, 0.22)
		if tell:
			changed.emit(on)

	func _place(f: float) -> void:
		knob.position = Vector2(lerpf(-2.0, 64.0, f), 0)
		_tracks[1].modulate.a = clampf(f, 0.0, 1.0)


## A bar to drag, `from` to 1. `released` comes once, when the finger is up.
class Loudness extends Control:
	signal changed(value: float)
	signal released
	var value: float = 1.0
	var from: float = 0.0
	var _fill: NinePatchRect
	var _knob: TextureRect
	var _held: bool = false

	func setup(width: float, start: float, least: float) -> Loudness:
		size = Vector2(width, 88)
		custom_minimum_size = size
		from = least
		add_child(Kit.patch("groove", Vector2(width, 40), Vector2(0, 24)))
		_fill = Kit.patch("fill", Vector2(60, 28), Vector2(6, 30))
		add_child(_fill)
		_knob = Kit.pic("knob", Vector2(80, 82))
		add_child(_knob)
		_show(start)
		return self

	func _show(v: float) -> void:
		value = clampf(v, from, 1.0)
		var x := (value - from) / (1.0 - from) * (size.x - 64.0)
		_knob.position = Vector2(x - 8.0, 4)
		_fill.size.x = maxf(36.0, x + 26.0) * Kit.R.SCALE

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_held = event.pressed
			if not _held:
				released.emit()
		if _held and event is InputEventMouse:
			accept_event()
			_show(from + (event.position.x - 32.0) / (size.x - 64.0) * (1.0 - from))
			changed.emit(value)


## One of a few words, the chosen one on a green key that slides under it.
class Segments extends Control:
	signal picked(id: String)
	var ids: Array = []
	var _key: Control
	var _labels: Dictionary = {}

	func setup(width: float, choices: Array, names: Array, chosen: String, tall: float = 84.0, font_size: int = 36) -> Segments:
		ids = choices.map(func(id: Variant) -> String: return str(id))
		size = Vector2(width, tall)
		custom_minimum_size = size
		add_child(Kit.patch("well", size + Vector2(12, 8), Vector2(-6, -4)))
		var step := (width - 12.0) / float(ids.size())
		_key = Control.new()
		_key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_key.add_child(Kit.patch("key", Vector2(step + 14.0, tall + 16.0), Vector2(-7, 0)))
		add_child(_key)
		for i in ids.size():
			var hit := Button.new()
			hit.flat = true
			hit.focus_mode = Control.FOCUS_NONE
			for style_name in ["normal", "hover", "pressed", "focus"]:
				hit.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
			hit.set_meta("no_feel", true)
			hit.name = "Pick_%s" % str(ids[i])
			hit.position = Vector2(6.0 + step * float(i), 0)
			hit.size = Vector2(step, tall)
			var word := Kit.label(str(names[i]), font_size)
			word.size = hit.size - Vector2(0, 6)
			hit.add_child(word)
			_labels[str(ids[i])] = word
			hit.pressed.connect(func() -> void:
				choose(str(ids[i]))
				picked.emit(str(ids[i])))
			add_child(hit)
		choose(chosen, false)
		return self

	func choose(id: String, slide: bool = true) -> void:
		var step := (size.x - 12.0) / float(ids.size())
		var x := 6.0 + step * float(maxi(ids.find(id), 0))
		if slide and is_inside_tree():
			var move := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			move.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			move.tween_property(_key, "position:x", x, 0.24)
		else:
			_key.position.x = x
		for key: String in _labels:
			(_labels[key] as Label).add_theme_color_override("font_color", Color.WHITE if key == id else INK)


## A round picture with its name, floating over a place of the village; the
## little tail under the name points at it.
class PlaceBadge extends PressButton:
	const DISC := 130.0
	const TALL := 198.0
	var phase: float = 0.0
	var t: float = 0.0

	func setup(color: String, picture: String, text: String) -> PlaceBadge:
		size = Vector2(160, 172)
		custom_minimum_size = size
		depth = 7.0
		var art := Vector2(DISC, DISC) * 176.0 / 148.0
		var at := Vector2((size.x - art.x) * 0.5, (DISC - art.y) * 0.5)
		add_child(Kit.pic("disc_lip", art, at))
		add_child(face)
		face.add_child(Kit.pic("disc_" + color, art, at))
		face.add_child(Kit.pic(picture, Vector2(106, 106), Vector2((size.x - 106.0) * 0.5, 5)))
		face.add_child(Kit.pic("tail", Vector2(54, 45), Vector2((size.x - 54.0) * 0.5, TALL - 40.0)))
		face.add_child(Kit.patch("pill_cream", Vector2(size.x + 12, 74), Vector2(-6, 97)))
		var word := Kit.label(text, 38)
		word.position = Vector2(0, 98)
		word.size = Vector2(size.x, 60)
		face.add_child(word)
		return self

	## Puts the tail's tip on `p`, wherever the camera has it.
	func point_at(p: Vector2) -> void:
		position = p - Vector2(size.x * 0.5, TALL + Kit.float_y(t, phase))

	func _process(delta: float) -> void:
		t += delta


# =============================================================================
# Small 3D pictures
# =============================================================================

## The hero or a ride as a picture. It is drawn once and then costs nothing;
## with `live` it moves (one figure, for a popup over the still village).
class Portrait extends Control:
	const ROUND := "shader_type canvas_item;\nvoid fragment() { COLOR = texture(TEXTURE, UV); COLOR.a *= 1.0 - smoothstep(0.485, 0.5, distance(UV, vec2(0.5))); }"
	var stage: Control
	var live: bool = false
	var _wait: int = 5

	func setup(box: Vector2, sky: bool, moving: bool = false) -> Portrait:
		live = moving
		size = box
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage = Stage3D.new()
		stage.set("stretch_shrink", 1)
		# A still picture is taken finer than it is shown: it costs that once.
		var fine := 1.0 if moving else 1.7
		stage.size = box * fine
		stage.scale = Vector2.ONE / fine
		add_child(stage)
		if sky:
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = ROUND
			stage.material = m
		else:
			stage.viewport.transparent_bg = true
			stage.env.background_mode = Environment.BG_CLEAR_COLOR
			stage.env.glow_enabled = false
			# (Its soft edges are already mixed with nothing: no pale rim.)
			var mix := CanvasItemMaterial.new()
			mix.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
			stage.material = mix
		stage.env.fog_enabled = false
		stage.call("set_mood", "clear")
		# Close to the eye: a soft warm light from the front, and light shadows,
		# as on a cloudy morning, not the village's noon sun.
		stage.env.ambient_light_color = Color(0.80, 0.77, 0.74) if not sky else Color(0.78, 0.79, 0.82)
		# (The plainer cloth of Low takes the light less well.)
		var plain := GraphicsSettings.get_level() == "low" and not sky
		stage.env.ambient_light_energy = 1.5 if plain else 0.92
		stage.sun.light_color = Color("FFF1DE")
		stage.sun.light_energy *= 0.80 if sky else (0.85 if plain else 0.50)
		stage.sun.shadow_opacity = 0.45
		stage.sun.rotation_degrees = Vector3(-30.0, -22.0, 0.0)
		return self

	func hero(anims: Array[String], yaw: float = 0.0, wear: String = "") -> Node3D:
		return stage.call("add_hero", Vector3.ZERO, yaw, anims, 1.0, wear) as Node3D

	## The ride the child has chosen; on foot, the running hero.
	## look: another one than the chosen one ({"id", "color" ...}).
	func ride(mode: String, look: Dictionary = {}) -> void:
		if mode == AdventureMode.RUNNER:
			var runner := hero(["Run", "Jog_Fwd", "Sprint"], 0.9)
			if runner:
				for player: AnimationPlayer in runner.find_children("*", "AnimationPlayer", true, false):
					player.seek(0.12, true)
			stage.call("look", Vector3(0.0, 1.17, 5.0), Vector3(0.0, 0.89, 0.0), 25.5)
			return
		var node: Node3D
		if mode == AdventureMode.PLANE:
			node = PlaneRig.build_model(str(look.get("plane", PlaneRig.get_plane())), str(look.get("paint", PlaneRig.get_paint())))
		else:
			var id := VehicleCatalog.get_selected(mode)
			var info := look if not look.is_empty() else VehicleCatalog.get_info(mode, id).duplicate()
			if look.is_empty():
				info.merge(VehicleCatalog.get_look(mode, id), true)
			info["mode"] = mode
			node = VehicleBuilder.build(info)
		node.rotation.y = 0.75 + PI
		stage.world.add_child(node)
		var box := AABB()
		for part: Node in node.find_children("*", "VisualInstance3D", true, false):
			var part_box: AABB = node.global_transform.affine_inverse() * (part as VisualInstance3D).global_transform * (part as VisualInstance3D).get_aabb()
			box = part_box if box.size == Vector3.ZERO else box.merge(part_box)
		var mid := node.basis * box.get_center()
		var far := box.size.length() * 1.42
		stage.call("look", mid + Vector3(0.0, 0.30, 1.0).normalized() * far, mid, 30.0)

	func _process(_delta: float) -> void:
		if live:
			return
		_wait -= 1
		if _wait <= 0:
			stage.call("freeze", true)
			set_process(false)


const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
