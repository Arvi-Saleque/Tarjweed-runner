extends "res://scripts/ui/kit/popup.gd"
## ParentPage - what the pages of অভিভাবক কর্নার share: the small letter cards that
## can be heard, headings, cream blocks and lines of text.

const Report = preload("res://scripts/learning/learning_report.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")

const SOFT := Color("4C6A5E")
const BROWN := Color("8A5A10")
const STATUS_COLORS := {"good": Color("2FA45C"), "practice": Color("F0A81E"), "new": Color("B9B3A3")}


static func words(text: String, size: int, area: Rect2, color: Color = Kit.INK, left: bool = true, lines: bool = false) -> Label:
	var node := Kit.label(text, size, color)
	node.position = area.position
	node.size = area.size
	if left:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if lines:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.add_theme_constant_override("line_spacing", -int(size * 0.38))
		node.custom_minimum_size = area.size
		node.set_deferred("size", area.size)
	return node


## A pale block of the page with a heading on it.
static func block(area: Rect2, heading: String, picture: String = "") -> Control:
	var node := Control.new()
	node.position = area.position
	node.size = area.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(Kit.patch("row", area.size + Vector2(14, 12), Vector2(-7, -4)))
	var x := 26.0
	if not picture.is_empty():
		node.add_child(Kit.pic(picture, Vector2(58, 58), Vector2(20, 12)))
		x = 90.0
	var head := words(heading, 38, Rect2(x, 10, area.size.x - x - 16.0, 58))
	head.name = "Heading"
	node.add_child(head)
	return node


## Green tick, amber pencil or an empty ring: the state is told by its shape too.
static func mark(status: String, wide: float) -> Control:
	return StatusMark.new().setup(status, wide)


class StatusMark extends Control:
	var status: String = "new"

	func setup(of: String, wide: float) -> StatusMark:
		status = of
		size = Vector2(wide, wide)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return self

	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5
		var color: Color = STATUS_COLORS[status]
		if status == "new":
			draw_arc(c, r * 0.80, 0.0, TAU, 32, color, r * 0.28, true)
			return
		SmallShapes.circle(self, c, r, color)
		if status == "good":
			draw_polyline([c + Vector2(-0.42, 0.04) * r, c + Vector2(-0.10, 0.36) * r, c + Vector2(0.46, -0.30) * r], Color.WHITE, r * 0.26, true)
		else:
			draw_arc(c, r * 0.46, -PI * 0.35, PI * 1.25, 20, Color.WHITE, r * 0.22, true)
			draw_colored_polygon([c + Vector2(0.52, -0.62) * r, c + Vector2(0.56, -0.02) * r, c + Vector2(0.02, -0.30) * r], Color.WHITE)


## A letter (shape, word) on a small card: a tap lets it be heard. `note` stands under it.
## A page may do more with a tap: `tapped`.
class ItemCard extends Kit.PressButton:
	signal tapped(id: String)
	var id: String = ""

	func setup(item: String, box: Vector2, note: String = "", status: String = "", speaker: bool = true) -> ItemCard:
		id = item
		name = "Item_%s" % item.replace("@", "_").replace("^", "_")
		size = box
		custom_minimum_size = box
		depth = 3.0
		add_child(face)
		# (The card's corners are too large for a small one: they would show their seams.)
		face.add_child(Kit.patch("card" if minf(box.x, box.y) > 116.0 else "pill_cream", box + Vector2(20, 20), Vector2(-10, -7)))
		var grow := clampf(box.x / 150.0, 1.0, 1.6)   # (one large card on a page of its own)
		var low := 34.0 * grow if not note.is_empty() else 8.0
		var letter := KidUI.make_arabic_label(Report.text_of(item), 10, Kit.INK)
		letter.name = "Letter"
		letter.text_direction = Control.TEXT_DIRECTION_RTL
		letter.autowrap_mode = TextServer.AUTOWRAP_OFF
		var room := Vector2(box.x - 22.0, box.y - low - 12.0)
		var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
		var ink := LessonCard.ink_of(font, letter.text, 100)
		var big := int(floorf(minf(100.0 * minf(room.x / maxf(ink.size.x, 1.0), room.y * 0.78 / maxf(ink.size.y, 1.0)), room.y * 0.74) / 4.0) * 4.0)
		letter.add_theme_font_size_override("font_size", maxi(big, 16))
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		letter.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		letter.position = Vector2(11, 8) + room * 0.5 - (ink.position + ink.size * 0.5) * float(maxi(big, 16)) / 100.0
		face.add_child(letter)
		if not note.is_empty():
			# (A long name grows smaller; one nobody could read is left out: a tap tells it.)
			var small := int(22.0 * grow)
			var wide := Kit.font().get_string_size(Lang.t(note), HORIZONTAL_ALIGNMENT_LEFT, -1, small).x
			small = mini(small, int(float(small) * (box.x - 18.0) / wide))
			if small >= 15:
				var under := Kit.label(note, small, SOFT)
				under.name = "Note"
				under.clip_text = true   # (else it first grows as wide as its words were, and stands off the middle)
				under.position = Vector2(4, box.y - 45.0 * grow)
				under.size = Vector2(box.x - 8.0, 32.0 * grow)
				face.add_child(under)
		if not status.is_empty():
			var sign: Control = StatusMark.new().setup(status, 26.0)
			sign.position = Vector2(8, 8)
			face.add_child(sign)
		if speaker:
			face.add_child(Kit.pic("s_sound_on", Vector2(34, 34) * grow, Vector2(box.x - 42.0 * grow, 5)))
		pressed.connect(func() -> void:
			if speaker:
				ListenManager.play_letter_sound(id, true)
			tapped.emit(id))
		return self


const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")


## Items beside each other from the right, as the Qaida reads.
static func line_of_cards(items: Array, area: Rect2, box: Vector2, gap: float, make: Callable) -> Array[Control]:
	var out: Array[Control] = []
	for i in items.size():
		var card: Control = make.call(items[i])
		card.position = Vector2(area.end.x - box.x - (box.x + gap) * float(i), area.position.y)
		out.append(card)
	return out


func _exit_tree() -> void:
	ListenManager.hush_letter()
