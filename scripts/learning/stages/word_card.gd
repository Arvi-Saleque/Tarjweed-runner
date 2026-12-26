extends Control
## A word of the place, only to see and hear (never asked): the Arabic large, its
## meaning in Bangla below. It leaves by itself. The word is heard when the owner's
## recording is there (assets/Audio/words/<id>.ogg; docs/stages/STAGE-01-recordings.md).

const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const DIR := "res://assets/Audio/words/"
## id: [Arabic, Bangla]
const WORDS := {
	"waraqa": ["وَرَقَة", "পাতা"], "zahra": ["زَهْرَة", "ফুল"], "qarib": ["قَارِب", "নৌকা"], "nahr": ["نَهْر", "নদী"], "shams": ["شَمْس", "সূর্য"],
	"samak": ["سَمَك", "মাছ"], "ma": ["مَاء", "পানি"], "namla": ["نَمْلَة", "পিঁপড়া"], "bayt": ["بَيْت", "ঘর"],
	"sama": ["سَمَاء", "আকাশ"], "sahab": ["سَحَاب", "মেঘ"],
	"shajara": ["شَجَرَة", "গাছ"], "tariq": ["طَرِيق", "রাস্তা"], "jisr": ["جِسْر", "সেতু"], "habl": ["حَبْل", "দড়ি"], "khashab": ["خَشَب", "কাঠ"], "kitab": ["كِتَاب", "বই"],
	"qamar": ["قَمَر", "চাঁদ"], "najm": ["نَجْم", "তারা"], "nur": ["نُور", "আলো"], "layl": ["لَيْل", "রাত"],
}
const SIZE := Vector2(380, 250)


## Over `at` (a place of the 1600x900 board), one card at a time.
static func show_on(root: Control, id: String, at: Vector2) -> Control:
	var old := root.get_node_or_null("WordCard")
	if old:
		old.name = "OldCard"
		old.queue_free()
	var card: Control = new()
	card.name = "WordCard"
	card.size = SIZE
	card.pivot_offset = SIZE * Vector2(0.5, 1.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = Vector2(clampf(at.x - SIZE.x * 0.5, 30.0, 1570.0 - SIZE.x), clampf(at.y - SIZE.y - 40.0, 210.0, 860.0 - SIZE.y))
	card.add_child(Kit.patch("panel", SIZE + Vector2(30, 34), Vector2(-15, -12)))
	var word := Label.new()
	word.text = str(WORDS[id][0])
	word.add_theme_font_override("font", UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font)
	word.add_theme_font_size_override("font_size", 92)
	word.add_theme_color_override("font_color", Kit.GREEN)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.position = Vector2(10, 4)
	word.size = Vector2(SIZE.x - 20, 160)
	card.add_child(word)
	var bangla := Kit.label(str(WORDS[id][1]), 44)
	bangla.position = Vector2(10, 164)
	bangla.size = Vector2(SIZE.x - 20, 70)
	card.add_child(bangla)
	root.add_child(card)
	KidUI.pop_in(card)
	var path := DIR + id + ".ogg"
	if ResourceLoader.exists(path):
		AudioManager.play_sfx(load(path))
	else:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	var leave := card.create_tween()
	leave.tween_interval(3.0)
	leave.tween_property(card, "modulate:a", 0.0, 0.4)
	leave.tween_callback(card.queue_free)
	return card
