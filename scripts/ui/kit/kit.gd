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
##   Portrait                       a small 3D picture: the hero, a ride

const R = preload("res://scripts/ui/kit/kit_rects.gd")
const SHEET := preload("res://assets/premium/ui/kit/T_UIKit.png")
const BALOO := preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")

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
	return node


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
class PillButton extends PressButton:
	func setup(text: String, color: String, box: Vector2, font_size: int = 44) -> PillButton:
		size = box
		custom_minimum_size = box
		depth = 5.0
		add_child(face)
		face.add_child(Kit.patch("pill_" + color, box + Vector2(16, 22), Vector2(-8, -6)))
		var word := Kit.label(text, font_size, Color.WHITE, Color(0, 0, 0, 0.35))
		word.size = box - Vector2(0, 6)
		face.add_child(word)
		return self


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
		stage.size = box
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
		# No haze and no far sky between: softer light than in the village.
		stage.env.ambient_light_energy = 0.9 if sky else 0.74
		stage.sun.light_energy *= 0.9 if sky else 0.72
		stage.sun.rotation_degrees = Vector3(-38.0, -34.0, 0.0)
		return self

	func hero(anims: Array[String], yaw: float = 0.0) -> Node3D:
		return stage.call("add_hero", Vector3.ZERO, yaw, anims, 1.0) as Node3D

	## The ride the child has chosen; on foot, the running hero.
	func ride(mode: String) -> void:
		if mode == AdventureMode.RUNNER:
			var runner := hero(["Run", "Jog_Fwd", "Sprint"], 0.9)
			if runner:
				for player: AnimationPlayer in runner.find_children("*", "AnimationPlayer", true, false):
					player.seek(0.12, true)
			stage.call("look", Vector3(0.0, 1.15, 5.0), Vector3(0.0, 0.86, 0.0), 23.0)
			return
		var node: Node3D
		if mode == AdventureMode.PLANE:
			node = PlaneRig.build_model(PlaneRig.get_plane(), PlaneRig.get_paint())
		else:
			var id := VehicleCatalog.get_selected(mode)
			var info := VehicleCatalog.get_info(mode, id).duplicate()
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
		var far := box.size.length() * 1.62
		stage.call("look", mid + Vector3(0.0, 0.30, 1.0).normalized() * far, mid, 30.0)

	func _process(_delta: float) -> void:
		if live:
			return
		_wait -= 1
		if _wait <= 0:
			stage.call("freeze", true)
			set_process(false)


const Kit = preload("res://scripts/ui/kit/kit.gd")
