extends "res://scripts/learning/isles/mk_make.gd"
## মুরাক্কাব জোড়ার কারখানা - the murakkab stands there all the time; the child takes its letters out of the tray and sets them, from the right to the left. Then they take hands. The voice says a letter only when it
## lies at its place already: the eye finds it, not the ear.

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
const TEACHES := "sequence"
const BREAKS := true
var preview := false
var _still_voice := false


func _ready() -> void:
	if game_title.is_empty():
		game_title = "জোড়ার কারখানা"
	show_model = 9
	first_line = "ml_shop"
	super._ready()
	items = items.filter(Tools.open_for)
	rounds_total = items.size()


## The murakkab stands large in the middle above its places: it is what one looks at.
func _start_round(question: Dictionary) -> void:
	slots_at.y = 512.0
	super(question)
	if is_instance_valid(_model):
		_model.queue_free()
	_model = word_tile(str(question["correct"]), Vector2(MID, 322.0), Vector2(330, 152), TILE, Vector2(0.74, 0.74))
	_model.still = true


func _lines(_item: String) -> void:
	task("দেখে দেখে হরফ বসাও")
	if _round == 1:
		_doel.call("say", first_line, "", 3.4)


func _ask_again() -> void:
	if _round >= 1 and not _round_locked:
		_doel.call("say", first_line, "", 3.0)


func _take(chip: Tile) -> void:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	_still_voice = _next < ids.size() and chip.item != ids[_next]
	super(chip)
	_still_voice = false


func name_it(item: String) -> void:
	if not _still_voice:
		super(item)


func mark(item: String, right: bool, chosen: String = "", side: String = "", as_: String = "") -> void:
	if not preview:
		super(item, right, chosen, side, as_)
	elif not right:
		_round_missed = true
		_mistakes += 1
		_round_misses += 1


func answered(item: String, spot: int, right: bool, _ear: bool = false, help: bool = false, taken: String = "") -> void:
	if not preview:
		super(item, spot, right, false, help, taken)
