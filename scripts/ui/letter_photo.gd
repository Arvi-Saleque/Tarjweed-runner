extends Button
## LetterPhoto - one letter's photograph in ছবির অ্যালবাম, held by four golden corners, with the
## letter under it. Hidden at first (a cream card with a ?), a pencil drawing after the letter's
## first right answer, in colour after the second (LetterPictures); `reveal` lets the colours
## come, from the middle outwards.

const Kit = preload("res://scripts/ui/kit/kit.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const HIDDEN := 0
const SKETCH := 1
const COLOUR := 2
const RIM := 9.0
## A pencil drawing made of the photograph itself; `colour` 0..1: how far its colours have come.
const PENCIL := """
shader_type canvas_item;
uniform float colour = 0.0;
float g(sampler2D t, vec2 uv) { return dot(texture(t, uv).rgb, vec3(0.30, 0.59, 0.11)); }
void fragment() {
	vec2 p = TEXTURE_PIXEL_SIZE * 1.5;
	float c = g(TEXTURE, UV);
	float x = g(TEXTURE, UV + vec2(p.x, 0.0)) - g(TEXTURE, UV - vec2(p.x, 0.0));
	float y = g(TEXTURE, UV + vec2(0.0, p.y)) - g(TEXTURE, UV - vec2(0.0, p.y));
	float line = 1.0 - clamp((length(vec2(x, y)) - 0.03) * 3.6, 0.0, 0.88);
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	float hatch = 0.90 + 0.10 * step(0.5, fract((px.x + px.y) * 0.16));
	float tone = mix(1.0, smoothstep(0.02, 0.62, c), 0.42) * mix(hatch, 1.0, smoothstep(0.25, 0.55, c));
	vec3 sketch = vec3(0.985, 0.955, 0.875) * line * tone;
	float r = distance(UV, vec2(0.5)) * 1.42;
	float come = smoothstep(r - 0.10, r + 0.02, colour * 1.15 - 0.10);
	vec3 ring = vec3(1.0, 0.86, 0.42) * smoothstep(0.10, 0.0, abs(colour * 1.15 - 0.12 - r)) * step(0.001, colour) * step(colour, 0.999);
	COLOR = vec4(mix(sketch, texture(TEXTURE, UV).rgb, come) + ring * 0.7, 1.0);
}
"""

static var _pencil: Shader

var letter_id: String = ""
var state: int = HIDDEN
var picture: TextureRect
var _box: Vector2


static func state_of(id: String) -> int:
	return mini(LetterPictures.get_right_count(id), LetterPictures.UNLOCK_RIGHT)


## box: the photograph's own size; the letter stands under it.
func setup(id: String, box: Vector2, as_state: int = -1) -> Button:
	letter_id = id
	name = "Photo_%s" % id
	_box = box
	state = state_of(id) if as_state < 0 else as_state
	size = Vector2(box.x, box.y * 1.5)
	pivot_offset = Vector2(box.x * 0.5, box.y * 0.5)
	flat = true
	focus_mode = Control.FOCUS_NONE
	set_meta("no_feel", true)
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	var card := Panel.new()
	card.name = "Card"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size = box
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("FFFBF0") if state != HIDDEN else Color("F3E3BE")
	paper.shadow_color = Color(0.25, 0.14, 0.04, 0.42)
	paper.shadow_size = 7
	paper.shadow_offset = Vector2(2, 5)
	card.add_theme_stylebox_override("panel", paper)
	add_child(card)
	if state == HIDDEN:
		var ask := Kit.label("?", int(box.y * 0.62), Color("9A6A34"))
		ask.name = "Ask"
		ask.size = box - Vector2(0, box.y * 0.06)
		add_child(ask)
	else:
		picture = TextureRect.new()
		picture.name = "Picture"
		picture.texture = LetterPictures.texture(id)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.position = Vector2.ONE * RIM
		picture.size = box - Vector2.ONE * RIM * 2.0
		add_child(picture)
		if state == SKETCH:
			_draw_in_pencil(0.0)
	var corners := Corners.new()
	corners.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corners.size = box
	corners.plain = state != HIDDEN
	add_child(corners)
	var letter := Label.new()
	letter.name = "Letter"
	letter.text = str(ListenManager.get_letter(id).get("letter", ""))
	letter.text_direction = Control.TEXT_DIRECTION_RTL
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		letter.add_theme_font_override("font", UITheme.font_arabic)
	letter.add_theme_font_size_override("font_size", int(box.y * 0.40))
	letter.add_theme_color_override("font_color", Color("12392B"))
	letter.position = Vector2(0, box.y * 0.96)
	letter.size = Vector2(box.x, box.y * 0.56)
	add_child(letter)
	return self


func _draw_in_pencil(colour: float) -> void:
	if _pencil == null:
		_pencil = Shader.new()
		_pencil.code = PENCIL
	var look := ShaderMaterial.new()
	look.shader = _pencil
	look.set_shader_parameter("colour", colour)
	picture.material = look


## The colours come. Afterwards it is a plain picture again.
func reveal(seconds: float = 1.3) -> Tween:
	_draw_in_pencil(0.0)
	var come := create_tween()
	come.tween_method(func(f: float) -> void: (picture.material as ShaderMaterial).set_shader_parameter("colour", f), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	come.tween_callback(func() -> void: picture.material = null)
	return come


func bounce(big: float = 1.07) -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * big, 0.12)
	tween.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Still hidden: it only shakes its head.
func shake() -> void:
	var tween := create_tween()
	for a in [0.035, -0.035, 0.02, 0.0]:
		tween.tween_property(self, "rotation", a, 0.07)


## The golden corners; on a hidden card also a fine double line.
class Corners extends Control:
	var plain: bool = true

	func _draw() -> void:
		var k := size.y * 0.17
		if not plain:
			for d: float in [size.y * 0.10, size.y * 0.13]:
				draw_rect(Rect2(Vector2.ONE * d, size - Vector2.ONE * d * 2.0), Color(0.68, 0.50, 0.24, 0.55), false, 1.6, true)
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			var at := c * size + (c * 2.0 - Vector2.ONE) * 4.0
			var x := Vector2(1.0 - 2.0 * c.x, 0.0)
			var y := Vector2(0.0, 1.0 - 2.0 * c.y)
			draw_colored_polygon(PackedVector2Array([at, at + x * k, at + y * k]), Color("C98A22"))
			draw_colored_polygon(PackedVector2Array([at + (x + y) * 2.5, at + x * (k - 5.0) + y * 2.5, at + y * (k - 5.0) + x * 2.5]), Color("F3C75A"))
			draw_line(at + x * k * 0.62 + y * k * 0.10, at + y * k * 0.62 + x * k * 0.10, Color("FFE9A8"), 2.0, true)
