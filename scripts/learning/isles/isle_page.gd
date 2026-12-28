extends "res://scripts/learning/town/town_page.gd"
## IslePage - choosing a level on one of the lost islands (stage 3): the banner, numbers, lock, stars, panel and "চলো" of all maps; the place is the island itself, as
## one has left it (what was mended stays mended, the way in gold as far as one has come). The arrows lead to the islands one has reached. The blue book lies at the top right.

const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")

signal island_requested(id: String)


func _init() -> void:
	plan = IslePlan
	area = "coral"


func _ready() -> void:
	super()
	var done := 0
	for i in _missions.size():
		done = i + 1 if _stars(i) >= Journey.PASS_STARS else done
	var isle: GDScript = TownArea.ISLES[area]
	isle.call("dots", _map, isle.get_script_constant_map()["GONE"][done])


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
	if area == "invent" and Journey.is_passed("s3_l32"):      # (the living book is the child's own toy from now on)
		var toy: Button = Kit.PillButton.new().setup("জীবন্ত বই", "blue", Vector2(300, 100), 40, "", true)
		toy.name = "Living"
		toy.position = Vector2(1276, 640)
		toy.pressed.connect(open_living)
		_right.add_child(toy)
	for step: int in [-1, 1]:
		var other := _island(step)
		if other.is_empty():
			continue
		var go: Button = Kit.RoundButton.new().setup("green", 112.0, "s_arrow", 0.62)
		go.name = "Next" if step > 0 else "Before"
		(go.get("mark") as TextureRect).flip_h = step < 0
		go.position = Vector2(1466, 392) if step > 0 else Vector2(22, 392)
		go.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			island_requested.emit(other))
		(_right if step > 0 else _left).add_child(go)


## The island beside this one, when its first level can be played; "" else.
func _island(step: int) -> String:
	var k := IslePlan.AREAS.find_custom(func(one: Dictionary) -> bool: return one["id"] == area) + step
	if k < 0 or k >= IslePlan.AREAS.size():
		return ""
	var id := str(IslePlan.AREAS[k]["id"])
	var first := IslePlan.level_id(IslePlan.first(id) + 1)
	return id if step < 0 or not Curriculum.mission(first).is_empty() and Journey.is_unlocked(first) else ""


## The last level of the island is done: over to the next one, which has just opened.
func _area_done() -> void:
	var other := _island(1)
	if not other.is_empty():
		island_requested.emit(other)


## (The island is seen from high up: smaller numbers than in the streets of the town, so that the child beside them is seen.)
func _place_nodes() -> void:
	super()
	for node in _order:
		node.scale = Vector2.ONE * 0.98


func open_living() -> void:
	if has_node("LivingBook"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var living: Control = preload("res://scripts/learning/isles/isle_living.gd").new()
	living.name = "LivingBook"
	living.set("free", true)
	for how: String in ["finished", "closed"]:
		living.connect(how, func() -> void:
			if is_instance_valid(living):
				living.queue_free())
	add_child(living)


func open_book() -> void:
	if has_node("Book"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var book := IsleBook.new()
	book.name = "Book"
	add_child(book)
