extends "res://scripts/learning/town/town_page.gd"
## IslePage - choosing a level on one of the lost islands (stage 3): the banner, numbers, lock, stars, panel and "চলো" of all maps; the place is the island itself, as
## one has left it (the jetty mended, the way in gold as far as one has come). The blue book lies at the top right.

const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const CoralIsle = preload("res://scripts/learning/isles/coral_isle.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")


func _init() -> void:
	plan = IslePlan
	area = "coral"


func _ready() -> void:
	super()
	var done := 0
	for i in _missions.size():
		done = i + 1 if _stars(i) >= Journey.PASS_STARS else done
	CoralIsle.dots(_map, [0.0, 0.42, 0.72, 0.99, 1.0][done])


func _build() -> void:
	super()
	var book: Button = Kit.RoundButton.new().setup("cream", 118.0, "", 0.72)
	book.name = "BlueBook"
	book.position = Vector2(1460, 14)
	var cover := Kit.pic("i_book", Vector2(84, 84), Vector2(17, 13))
	cover.texture = preload("res://assets/premium/ui/rewards/R_isle_book.png")
	book.add_child(cover)
	book.pressed.connect(open_book)
	_right.add_child(book)


## (The island is seen from high up: smaller numbers than in the streets of the town, so that the child beside them is seen.)
func _place_nodes() -> void:
	super()
	for node in _order:
		node.scale = Vector2.ONE * 0.98


func open_book() -> void:
	if has_node("Book"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var book := IsleBook.new()
	book.name = "Book"
	add_child(book)
