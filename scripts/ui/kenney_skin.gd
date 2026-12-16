extends RefCounted
## KenneySkin - button and panel skins cut from the Kenney UI Pack (CC0,
## assets/premium/ui/kenney_ui, see CREDITS.md). The pack's grey and yellow
## pieces are tinted in code, so one set of PNGs gives the dark Extreme look
## and its orange "chosen" state without more files.
##
## Each piece has a raised bottom edge (the "depth"); the margins keep that
## edge and the rounded corners whole at any button size.

const DIR := "res://assets/premium/ui/kenney_ui/"

## [left, top, right, bottom] margins of each piece, in pixels of the PNG.
const MARGINS := {
	"grey_rect_flat": [34, 30, 34, 40],
	"grey_rect_gloss": [34, 30, 34, 40],
	"yellow_rect_gloss": [34, 30, 34, 40],
	"grey_square_flat": [34, 30, 34, 40],
	"grey_round_flat": [60, 56, 60, 64],
}

static var _textures: Dictionary = {}


## A StyleBoxTexture of one piece, tinted. The corners are drawn at the
## PNG's own size, so a button should be at least 72 px tall.
static func box(piece: String, tint: Color = Color.WHITE) -> StyleBox:
	var tex := _texture(piece)
	if tex == null:
		var flat := StyleBoxFlat.new()
		flat.bg_color = tint
		flat.set_corner_radius_all(18)
		return flat
	var style := StyleBoxTexture.new()
	style.texture = tex
	var m: Array = MARGINS.get(piece, [32, 32, 32, 32])
	style.texture_margin_left = m[0]
	style.texture_margin_top = m[1]
	style.texture_margin_right = m[2]
	style.texture_margin_bottom = m[3]
	style.modulate_color = tint
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 14
	return style


## The four states of a button in one go: normal, hover, pressed, disabled.
static func skin_button(button: Button, piece: String, tint: Color) -> void:
	button.add_theme_stylebox_override("normal", box(piece, tint))
	button.add_theme_stylebox_override("hover", box(piece, tint.lightened(0.12)))
	button.add_theme_stylebox_override("pressed", box(piece, tint.darkened(0.15)))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("disabled", box(piece, Color(tint.r, tint.g, tint.b, tint.a * 0.4)))


static func _texture(piece: String) -> Texture2D:
	if _textures.has(piece):
		return _textures[piece]
	var path := DIR + piece + ".png"
	var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_textures[piece] = tex
	return tex
