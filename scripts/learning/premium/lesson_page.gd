extends Control
## LessonPage - the start of a mission in the maktab: its letters (or shapes,
## openings, words) on large cards, right to left as the Qaida reads, "আবার শুনি"
## and "চলো". The imam holds his hand towards the card that is heard, the child
## looks up, Doel speaks from the carpet.
##
## One conductor for all voices: a card is Doel's Bangla line, then the owner's
## Arabic recording, then a breath. Whatever is asked next silences what was
## heard before, so two voices are never heard together.

signal go

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")

## Where the cards may lie on the board (between the steps and the buttons).
const TABLE := Rect2(352, 206, 896, 520)
const SHAPE := 0.86           # a card is so much wider than tall
const WIDEST := 336.0
## Where a pair lies (see setup_pair): under its one line of words.
const PAIR_TABLE := Rect2(352, 312, 896, 392)

var cards: Array[Control] = []
var go_button: Button
var again_button: Button
var _items: Array[String] = []
var _doel: Control
var _room: Node3D
var _queue: Array[int] = []   # cards that still introduce themselves
var _at: int = -1             # the card that is heard now
var _part: String = ""        # "line", "letter" or "breath" of it
var _part_time: float = 0.0
var _line_time: float = 0.0
var _heard: bool = false      # its recording has really begun
var _wait: float = -1.0       # seconds until the letters introduce themselves (-1: they do not)
var _t: float = 0.0


## Two that were mixed up in the check, side by side on one panel: the missed one on the
## right, the one touched instead on the left, each with its name and its own speaker.
func setup_pair(pair: Array, doel: Control, room: Node3D) -> Control:
	var items: Array[String] = [str(pair[0]), str(pair[1])]
	var places := layout(2, _shape_of(items[0]), PAIR_TABLE)
	var all := places[1].merge(places[0]).grow(30.0)
	add_child(Kit.patch("panel", all.size + Vector2(30, 34), all.position - Vector2(15, 12)))
	setup(items, doel, room, places)
	var disc := Kit.pic("disc_green", Vector2(96, 96), all.get_center() - Vector2(48, 48))
	disc.z_index = 2
	add_child(disc)
	var word := Kit.label("আর", 34, Color.WHITE)
	word.size = Vector2(96, 90)
	disc.add_child(word)
	add_child(Kit.patch("pill_cream", Vector2(600, 88), Vector2(500, 193)))
	var differ := difference(items[0], items[1])
	var line := Kit.label(differ[0], 40)
	line.name = "PairLine"
	line.position = Vector2(500, 192)
	line.size = Vector2(600, 78)
	add_child(line)
	for i in 2:                            # (beside each name what makes it different)
		var says := cards[i].get("_name") as Label
		if says and not str(differ[i + 1]).is_empty():
			says.text = "%s · %s" % [says.text, differ[i + 1]]
			says.add_theme_color_override("font_color", Kit.GREEN)
	return self


const DOTS := {"none": "নুকতা নেই", "1a": "উপরে ১টা", "2a": "উপরে ২টা", "3a": "উপরে ৩টা", "1b": "নিচে ১টা", "2b": "নিচে ২টা"}


## Where two that were mixed up differ: [the line above them, what stands under the first, under the second]. Two shapes of one letter: that they have other rooms. Two letters with one body: their dots. Else only
## that they are two (nothing is said that is not so).
static func difference(a: String, b: String) -> Array[String]:
	var one := ListenManager.base_id(a)
	var two := ListenManager.base_id(b)
	var marks: Dictionary = preload("res://scripts/learning/activities/letter_detective.gd").MARKS
	if a.contains("@") and b.contains("@") and one == two:
		return ["একই হরফ, আলাদা ঘর", "", ""]      # (the room stands on the card already)
	var brothers := ListenManager.LOOK_ALIKE_GROUPS.any(func(group: Array) -> bool: return group.has(one) and group.has(two)) and marks.has(one) and marks.has(two)
	if brothers and one != two:
		return ["দেখতে এক, নুকতা আলাদা", DOTS[marks[one]], DOTS[marks[two]]]
	return ["এ দুটো আলাদা, ছুঁয়ে শোনো", "", ""]


static func _shape_of(id: String) -> float:
	return {"word": 1.14, "muqattaat": 0.98}.get(ListenManager.item_kind(id), SHAPE)


## places: where the cards lie, if not as layout() says.
func setup(items: Array[String], doel: Control, room: Node3D, places: Array[Rect2] = []) -> Control:
	name = "Lesson"
	size = KidUI.BASE_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_items = items
	_doel = doel
	_room = room
	if places.is_empty() and not items.is_empty():
		places = layout(items.size(), _shape_of(items[0]))
	for i in items.size():
		var card: Button = LessonCard.new().setup(items[i], places[i].size)
		card.position = places[i].position
		card.connect("asked", ask.bind(i))
		add_child(card)
		cards.append(card)
	again_button = _button("Again", "tab_blue", "s_sound_white", "আবার শুনি", 48, Vector2(414, 748), true)
	again_button.pressed.connect(hear_all)
	go_button = _button("Go", "tab_on", "s_arrow", "চলো", 66, Vector2(806, 748), false)
	go_button.pressed.connect(func() -> void:
		hush()
		AudioManager.play_ui_sound(AudioManager.ui_click)
		go.emit())
	return self


## Rows and sizes for any number of cards: as large as the table allows. The
## first one lies at the right end of the upper row.
static func layout(count: int, shape: float = SHAPE, table: Rect2 = TABLE) -> Array[Rect2]:
	var best := Vector2i(count, 1)
	var wide := 0.0
	for rows in range(1, 4):
		var line := ceili(float(count) / float(rows))
		var gap := _gap(line)
		var w := minf(WIDEST, minf((table.size.x - gap * float(line - 1)) / float(line), (table.size.y - gap * float(rows - 1)) / float(rows) * shape))
		if w > wide + 1.0:
			wide = w
			best = Vector2i(line, rows)
	var gap := _gap(best.x)
	var box := Vector2(floorf(wide), floorf(wide / shape))
	var top := table.position.y + (table.size.y - box.y * float(best.y) - gap * float(best.y - 1)) * 0.5
	var out: Array[Rect2] = []
	for i in count:
		var row := i / best.x
		var here := mini(best.x, count - row * best.x)
		var right := 800.0 + (box.x * float(here) + gap * float(here - 1)) * 0.5
		out.append(Rect2(Vector2(roundf(right - box.x - (box.x + gap) * float(i % best.x)), roundf(top + (box.y + gap) * float(row))), box))
	return out


static func _gap(line: int) -> float:
	return 40.0 if line <= 2 else (26.0 if line <= 4 else 18.0)


func _button(button_name: String, art: String, sign_name: String, text: String, font_size: int, at: Vector2, sign_first: bool) -> Button:
	var box := Vector2(380, 116)
	var button: Button = Kit.PressButton.new()
	button.name = button_name
	button.size = box
	button.position = at
	button.pivot_offset = box * 0.5
	var face := button.get("face") as Control
	button.add_child(face)
	face.add_child(Kit.patch(art, box + Vector2(20, 20), Vector2(-10, -7)))
	var word := Kit.label(text, font_size, Color.WHITE, Color(0, 0.08, 0.10, 0.5))
	word.position = Vector2(116 if sign_first else 44, 0)
	word.size = Vector2(244 if sign_first else 180, box.y - 14)
	face.add_child(word)
	face.add_child(Kit.pic(sign_name, Vector2(88, 88), Vector2(24 if sign_first else 240, 10)))
	add_child(button)
	return button


## The cards are laid on the table one by one.
func arrive() -> void:
	for i in cards.size():
		var card := cards[i]
		card.modulate.a = 0.0
		card.scale = Vector2(0.8, 0.8)
		var come := card.create_tween().set_parallel()
		come.tween_property(card, "modulate:a", 1.0, 0.25).set_delay(0.10 + 0.12 * float(i))
		come.tween_property(card, "scale", Vector2.ONE, 0.40).set_delay(0.10 + 0.12 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# =============================================================================
# The conductor
# =============================================================================

## The story is being told; after it the new letters introduce themselves.
func introduce(wait: float = -1.0) -> void:
	_queue.assign(range(cards.size()))
	_wait = wait if wait >= 0.0 else (4.8 if not AgePreset.short_intro() else 2.0)


## "আবার শুনি": all cards, one after the other, from the first.
func hear_all() -> void:
	hush()
	_queue.assign(range(cards.size()))
	_next()


## A card or its speaker was tapped: this one, at once. Letters that have not
## introduced themselves yet go on after it.
func ask(i: int) -> void:
	_stop_card()
	_queue.erase(i)
	_wait = -1.0
	_start(i)


## Everything is quiet, and nothing more comes.
func hush() -> void:
	_queue.clear()
	_wait = -1.0
	_stop_card()
	_doel.call("hush")


func is_speaking() -> bool:
	return _at >= 0


func active_card() -> int:
	return _at


func _next() -> void:
	if not _queue.is_empty():
		_start(_queue.pop_front())


func _start(i: int) -> void:
	_at = i
	_part = "line"
	_part_time = 0.0
	_heard = false
	ListenManager.hush_letter()
	_doel.call("say", line_of(_items[i]), "", 2.4)
	# (A line without a recording is only read: the letter follows at once.)
	_line_time = 0.12 if VoiceLines.is_playing() else 0.25
	cards[i].call("light_up")
	if _room:
		_room.call("show_card", clampf((cards[i].position.x + cards[i].size.x * 0.5 - 800.0) / 400.0, -1.0, 1.0))


func _stop_card() -> void:
	if _at < 0:
		return
	cards[_at].call("calm_down")
	_at = -1
	ListenManager.hush_letter()
	VoiceLines.stop()


## Doel's line for a card.
static func line_of(id: String) -> String:
	match ListenManager.item_kind(id):
		"harakat":
			return "mark_%s" % ListenManager.mark_of(id)
		"muqattaat":
			return "intro_mq_tap"
		"word":
			return "intro_word_tap"
	var form := ListenManager.form_of(id)
	return "letter_%s" % ListenManager.base_id(id) if form == "isolated" else "form_%s" % form


func _process(delta: float) -> void:
	_t += delta
	if _at < 0:
		go_button.scale = Vector2.ONE * (1.0 + 0.02 * sin(_t * 2.9)) if _queue.is_empty() else Vector2.ONE
		if _wait >= 0.0:
			_wait -= delta
			if _wait <= 0.0 and bool(_doel.call("is_busy")):
				_wait = 0.1   # the story is not over yet
			elif _wait <= 0.0:
				_wait = -1.0
				_next()
		return
	go_button.scale = Vector2.ONE   # nothing moves beside a letter that is heard
	_part_time += delta
	match _part:
		"line":
			if _part_time >= _line_time and not VoiceLines.is_playing():
				_part = "letter"
				_part_time = 0.0
				_heard = ListenManager.play_letter_sound(_items[_at])
		"letter":
			# (0.3 s: play_letter_sound may wait a moment for Doel's last breath.)
			if _part_time > 0.3 and not ListenManager.is_letter_playing() and (_heard or _part_time > 0.8):
				_part = "breath"
				_part_time = 0.0
				cards[_at].call("calm_down")
		"breath":
			if _part_time > 0.45:
				_at = -1
				if _queue.is_empty():
					if _room:
						_room.call("rest_card")
				else:
					_next()


func _exit_tree() -> void:
	ListenManager.hush_letter()
