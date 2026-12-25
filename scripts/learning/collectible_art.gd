extends RefCounted
## CollectibleArt - the pictures of what can be won: the little things of "আমার
## সংগ্রহ", the golden paint and the village pieces. They are photographs of small
## models (tools/ui/rewards.py), 384 dots wide, and each is loaded when it is first shown.

const Kit = preload("res://scripts/ui/kit/kit.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const DIR := "res://assets/premium/ui/rewards/R_%s.png"


static func has(look: String) -> bool:
	return ResourceLoader.exists(DIR % look)


static func picture(look: String) -> Texture2D:
	return load(DIR % (look if has(look) else "star")) as Texture2D


## Draws `look` centred on c, about 2*r across. letter_text: for "star".
static func draw(ci: CanvasItem, look: String, c: Vector2, r: float, _t: float = 0.0, letter_text: String = "") -> void:
	var art := picture(look)
	ci.set_meta("art_" + look.validate_node_name().replace(".", "_"), art)   # (a picture nobody holds is gone before it is drawn)
	ci.draw_texture_rect(art, Rect2(c - Vector2(r, r) * 1.08, Vector2(r, r) * 2.16), false)
	if letter_text.is_empty():
		return
	# The letter that is strong now, on its star, in the game's Arabic font and with its ink in the middle.
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard.ink_of(font, letter_text, 100)
	var big := int(clampf(100.0 * r * 0.78 / maxf(ink.size.x, ink.size.y), 8.0, r * 1.1))
	var line := TextLine.new()
	line.direction = TextServer.DIRECTION_RTL
	line.add_string(letter_text, font, big)
	line.draw(ci.get_canvas_item(), c + Vector2(0, r * 0.08) - ink.get_center() * float(big) / 100.0, Color("6B3A00"))
