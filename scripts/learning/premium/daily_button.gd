extends RefCounted
## DailyButton - the way to "আজকের ছোট্ট অভিযান" (Daily), on Home and on every map: a small round picture with its name under it. When something would be glad to be seen again it breathes softly and a
## little star sits on it; else it only stands there. It never says how much waits, and nobody is told off for passing it.

const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Daily = preload("res://scripts/learning/daily.gd")


## null while there is nothing to do it with yet. `world` "": of all stages.
static func make(world: String, box: float) -> Button:
	var sign := Daily.sign_for(world)
	if sign.is_empty():
		return null
	var button: Button = Kit.RoundButton.new().setup("cream", box, "i_flame", 0.80)
	button.name = "Daily"
	button.tooltip_text = Daily.TITLE
	var wide := 196.0
	button.add_child(Kit.patch("pill_cream", Vector2(wide, 58), Vector2((box - wide) * 0.5, box - 12.0)))
	var word := Kit.label("ছোট্ট অভিযান", 27)
	word.position = Vector2((box - wide) * 0.5, box - 10.0)
	word.size = Vector2(wide, 44)
	button.add_child(word)
	if sign == "due":
		button.add_child(Kit.pic("star", Vector2(40, 40), Vector2(box - 32.0, -6.0)))
		KidUI.breathe(button, 0.03, 2.0)
	return button
