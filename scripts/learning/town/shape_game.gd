extends "res://scripts/ui/mini_games/mini_game.gd"
## ShapeGame - what the games of stage 2 share: a letter lives in four rooms, as in the book's own table (Qaida pages 8 to 13):
## alone, at the start, in the middle, at the end (from right to left). All shapes of a letter have one name, so a question
## never asks for a shape by its sound alone: it says the room too, or the child sees what is meant.
##
## Items are ListenManager's: "02_ba" and "02_ba@initial" ...; what was found out is kept for every shape by itself (Mastery).

const Skills = preload("res://scripts/learning/skills.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const TownArea = preload("res://scripts/learning/town/town_area.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const BOOK := preload("res://assets/premium/ui/play/T_TownBook.webp")
const ROOM := preload("res://assets/premium/ui/play/T_TownRoom.webp")
const TILE := preload("res://assets/premium/ui/play/T_TownTile.webp")
const CHIP := preload("res://assets/premium/ui/play/T_TownChip.webp")
const FORMS: Array[String] = ["isolated", "initial", "medial", "final"]
const ROOM_NAMES := {"isolated": "একা", "initial": "শুরুতে", "medial": "মাঝে", "final": "শেষে"}
## Doel's question for a room; the letter's name follows in the owner's voice.
const ROOM_ASKS := {"isolated": "sh_ask_alone", "initial": "sh_ask_start", "medial": "sh_ask_middle", "final": "sh_ask_end"}
const BOOK_AT := Rect2(235, 246, 1190, 650)
const MID := 830.0                      # the middle of the book
const ROOM_SIZE := Vector2(222, 274)
## The middles of the four rooms, right to left, and their upper edge.
const ROOM_X := {"isolated": 1252.0, "initial": 1000.0, "medial": 660.0, "final": 408.0}
const ROOM_Y := 298.0

## The quarter of the town behind the game.
var _last_wrong: Array = ["", ""]        # [asked, taken] of the last miss
var area: String = ""
var stage: Control
var place: Node3D
var hides: Array = []                  # things of the place that the game itself shows large
var letters: Array[String] = []        # the letters of this level (plain ids)
var others: Array[String] = []         # known letters that may stand among them
## Told by the level: play with these letters only (plain ids).
var only: Array = []
var board: Control
var _busy := false
## What was taken for what at the first try, as [asked, taken]: the four parts of the last check hand it on (MissionScreen).
var wrong_pairs: Array = []
var _hand_on: Control                  # the hand of the first time shows this


## One thing with a letter on it. It is pressed, or carried.
class Tile extends Control:
	signal pressed
	signal dropped(at: Vector2)        # its middle, on the board
	var item: String = ""
	var home: Vector2
	var picture: TextureRect
	var letter: Label
	var carries: bool = false
	var still: bool = false
	var glow: float = 0.0
	var reach := Vector2.ZERO          # room around it that takes the finger too (for narrow things)
	var _grip := Vector2.INF
	var _far := 0.0

	func setup(art: Texture2D, box: Vector2) -> Tile:
		size = box
		pivot_offset = box * 0.5
		picture = TextureRect.new()
		picture.texture = art
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_SCALE
		picture.size = box
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(picture)
		return self

	func middle() -> Vector2:
		return position + size * 0.5

	func put(at: Vector2) -> Tile:
		position = at - size * 0.5
		home = position
		return self

	func go_home(seconds: float = 0.28) -> void:
		create_tween().tween_property(self, "position", home, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func shake() -> void:
		var tween := create_tween()
		for a: float in [0.09, -0.08, 0.05, 0.0]:
			tween.tween_property(self, "rotation", a, 0.08)

	func hop() -> void:
		scale = Vector2.ONE * 1.18
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	## What has faded away takes no touch: once touched it would come to the front, unseen, and lie over what is played next.
	func _has_point(point: Vector2) -> bool:
		return modulate.a > 0.1 and Rect2(-reach, size + reach * 2.0).has_point(point)

	func _gui_input(event: InputEvent) -> void:
		if still:
			return
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if (event as InputEventMouseButton).pressed:
				_grip = (event as InputEventMouseButton).position
				_far = 0.0
				move_to_front()
				AudioManager.play_ui_sound(AudioManager.ui_click)
			elif _grip != Vector2.INF:
				_grip = Vector2.INF
				if _far < 18.0:
					if carries:
						position = home
					pressed.emit()
				elif carries:
					dropped.emit(middle())
		elif event is InputEventMouseMotion and _grip != Vector2.INF:
			var way := (event as InputEventMouseMotion).position - _grip
			_far = maxf(_far, way.length())
			if carries and _far >= 18.0:
				position += way

	func _draw() -> void:
		if glow > 0.0:
			draw_circle(size * 0.5, size.x * 0.62, Color(1.0, 0.86, 0.30, 0.35 * glow))


func _ready() -> void:
	skill = "visual"
	for id in pool_override:
		var base := ListenManager.base_id(id)
		if id.contains("@") and not letters.has(base):
			letters.append(base)
	if not only.is_empty():
		letters.assign(only)
	for id in pool_override:
		if not letters.has(ListenManager.base_id(id)):
			others.append(id)
	asks = {"seen": ""}                # (this class keeps the marks itself, one for each shape)
	super._ready()


# The place ---------------------------------------------------------------------

## Told by the level: how the region is in this game ({"hour": 2, "bow": 0.0}).
var state: Dictionary = {}


func _build_scene() -> void:
	if area.is_empty():
		area = preload("res://scripts/learning/town/town_plan.gd").area_now()
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = TownArea.new()
	place.hide_things = hides
	place.state = state
	place.setup(stage, area)
	stage.call("look", Vector3(0.0, 5.2, 15.4), Vector3(0.0, 1.0, 0.0), 40.0)
	place.hero.position = Vector3(-5.62, 0.0, 5.2)
	place.hero.rotation.y = 0.45
	_doel3d = place.doel
	_doel3d.position = Vector3(5.75, 0.0, 5.6)
	_doel3d.rotation.y = PI
	_scene3d = stage
	_child3d = place.hero
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	if _under_head() and not frame_steps.is_empty():
		board.scale = Vector2.ONE * 0.872      # (y 212 .. 900 becomes 300 .. 900, the middle stays the middle)
		board.position = Vector2(102.4, 115.2)
	_build_board()


## In a level the row of steps pushes the task down to y 300. A game that uses its board from y 212 on says true here, and is
## made a little smaller, so that nothing of it lies under the task. (Not for games whose things follow points of the 3D place.)
func _under_head() -> bool:
	return false


## The things of the game on the board (the open book by itself).
func _build_board() -> void:
	add_picture(BOOK, BOOK_AT)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1505, 640))
		_doel.set("bubble_offset", Vector2(-290, -508))
		_doel.call("set_bubble_width", 360.0)).call_deferred()


## The hand of the first time goes to every tile that can be touched, and to a writing, in turn: never to the right one alone.
func _first_places() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for one: Control in board.find_children("*", "Control", true, false):
		if not one.is_visible_in_tree() or one.modulate.a < 0.5 or one.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		var touched := "pressed" if one.has_signal("pressed") else "touched"
		if one.has_signal(touched) and not one.get_signal_connection_list(touched).is_empty() and one.get("still") != true:
			out.append(_on_board(one))
	return out


## Doel's words never lie on a letter.
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for one in board.get_children():
		if one is Tile and (one as Tile).visible:
			out.append(board.get_transform() * Rect2((one as Tile).position, (one as Tile).size + Vector2(0, 50.0 if one.has_node("Name") else 0.0)))   # (nor on the name under a room)
	return out


func add_picture(art: Texture2D, at: Rect2, parent: Control = null) -> TextureRect:
	var node := TextureRect.new()
	node.texture = art
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.position = at.position
	node.size = at.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else board).add_child(node)
	return node


## A letter in a tile, a room or a chip. `alone` keeps a plain letter from touching anything.
func letter_on(tile: Tile, item: String, color: Color = Kit.INK) -> void:
	tile.item = item
	if tile.letter:
		tile.letter.queue_free()
		tile.letter = null
	if item.is_empty():
		return
	var room := tile.size * (Vector2(0.66, 0.56) if tile.picture.texture != ROOM else Vector2(0.62, 0.40))
	tile.letter = make_letter(letter_text(item), tile.size * (Vector2(0.5, 0.5) if tile.picture.texture != ROOM else Vector2(0.5, 0.56)), room, color)
	tile.add_child(tile.letter)


func new_tile(item: String, at: Vector2, box: float = 172.0, art: Texture2D = TILE) -> Tile:
	var tile := Tile.new().setup(art, Vector2(box, box))
	tile.put(at)
	letter_on(tile, item)
	board.add_child(tile)
	return tile


## Which hands a room holds, for a child that cannot read its name: a ball with its arms, on the upper rim of the room.
## Warm light that turns slowly behind something found.
class Rays extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		for i in 14:
			var a := TAU * i / 14.0 + _t * 0.35
			var far := size.x * (0.46 + 0.05 * sin(_t * 2.0 + i * 2.1))
			draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - 0.11) * far, Vector2.from_angle(a + 0.11) * far]),
				PackedColorArray([Color(1.0, 0.90, 0.50, 0.80), Color(1.0, 0.82, 0.35, 0.0), Color(1.0, 0.82, 0.35, 0.0)]))
		for i in 4:
			draw_circle(Vector2.ZERO, size.x * (0.09 + 0.05 * i), Color(1.0, 0.95, 0.72, 0.16))


## Something precious comes up out of what was locked: light, it rises, turns round twice like a coin and stays.
func treasure(art: Texture2D, at: Vector2, box: float = 240.0) -> TextureRect:
	var light := Rays.new()
	light.size = Vector2.ONE * box * 3.0
	light.position = at
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	light.scale = Vector2.ONE * 0.1
	board.add_child(light)
	var it := add_picture(art, Rect2(at - Vector2.ONE * box * 0.5 + Vector2(0, 130), Vector2.ONE * box))
	it.pivot_offset = Vector2.ONE * box * 0.5
	it.scale = Vector2.ONE * 0.1
	it.tree_exiting.connect(light.queue_free)
	var grow := create_tween().set_parallel()
	grow.tween_property(light, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	grow.tween_property(it, "position:y", at.y - box * 0.5, 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	grow.tween_method(func(k: float) -> void: it.scale = Vector2(cos(k * TAU * 2.0), 1.0) * lerpf(0.1, 1.2, minf(1.0, k * 1.6)), 0.0, 1.0, 1.6)
	return it


class HandsMark extends Control:
	var form: String = "isolated"
	func _draw() -> void:
		var c := size * 0.5
		for side: float in [1.0, -1.0]:
			if form == "medial" or form == ("final" if side > 0.0 else "initial"):
				var to := c + Vector2(side * size.x * 0.40, 0.0)
				draw_line(c, to, Color("7A4A08"), 9.0, true)
				draw_line(c, to, Color("FFE39A"), 5.0, true)
				SmallShapes.circle(self, to, 7.0, Color("7A4A08"))
				SmallShapes.circle(self, to, 4.8, Color("FFE39A"))
		SmallShapes.circle(self, c, 11.0, Color("7A4A08"))
		SmallShapes.circle(self, c, 8.4, Color("FFFDF0"))


## A room of the table with its name under it.
func new_room(form: String, at: Vector2, box: Vector2 = ROOM_SIZE, named: bool = true) -> Tile:
	var room := Tile.new().setup(ROOM, box)
	room.position = at - Vector2(box.x * 0.5, 0.0)
	room.home = room.position
	room.set_meta("form", form)
	board.add_child(room)
	if FORMS.has(form):
		var hands := HandsMark.new()
		hands.form = form
		hands.size = Vector2(minf(110.0, box.x * 0.6), 26)
		hands.position = Vector2((box.x - hands.size.x) * 0.5, box.y * 0.078 - 13.0)
		hands.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(hands)
	if named:
		var word := Kit.label(ROOM_NAMES[form], 38, Kit.GREEN)
		word.position = Vector2(0, box.y - 2.0)
		word.size = Vector2(box.x, 50)
		word.name = "Name"
		room.add_child(word)
	return room


## The golden rope that ties start, middle and end together (behind the rooms).
func rope(y: float, from: float = ROOM_X["final"], to: float = ROOM_X["initial"]) -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.draw.connect(func() -> void:
		var points := PackedVector2Array()
		for i in 41:
			points.append(Vector2(lerpf(from, to, i / 40.0), y + 7.0 * sin(i * 0.9)))
		node.draw_polyline(points, Color("9A6516"), 20.0, true)
		node.draw_polyline(points, Color("F2B63C"), 13.0, true)
		node.draw_polyline(points, Color("FFE39A"), 4.0, true))
	board.add_child(node)
	return node


# Marks and joy -------------------------------------------------------------------

## The child's answer about one shape. `chosen`: what was taken instead. `side`: what was asked, "name" (whose is it?) or
## "place" (where does it sit?); the book asks both, so both are kept apart (Mastery.note_side).
## `as_`: what this answer shows, when it is not what the game asks as a rule (Skills).
func mark(item: String, right: bool, chosen: String = "", side: String = "", as_: String = "") -> void:
	var shows := as_ if not as_.is_empty() else (Skills.PLACE if side == "place" else skill_now())
	_last_wrong = [item, chosen]
	if not side.is_empty() and (not right or not _round_missed) and not _round_hinted:
		Mastery.note_side(item, side, right)
	if right:
		if not _round_missed and Skills.proves(shows):
			_count(ListenManager.base_id(item), true)
		Mastery.record(item, shows if not _round_missed else Mastery.SKILL_PRACTICE, true, _round_hinted, "", not _round_missed, activity_id, too_quick(), _few)
		if side == "name" and not _round_missed and not _round_hinted and not _few and not too_quick():
			Mastery.found_inside(ListenManager.base_id(item))
		return
	Mastery.record(item, shows if not _round_missed else Mastery.SKILL_PRACTICE, false, _round_hinted, chosen, not _round_missed, activity_id, too_quick(), _few)
	if not _round_missed:
		wrong_pairs.append([item, chosen if not chosen.is_empty() else item])
		_round_missed = true
		_mistakes += 1
		_count(ListenManager.base_id(item), false)
	_round_misses += 1
	stage.call("act", _child3d, "Think", 1.6)


## Touched before one can have looked or listened: that says nothing, neither good nor bad (as in stage 1).
func too_quick() -> bool:
	return not _round_missed and _clock - _round_started < QUICK_TAP


func support_world() -> String:
	return "joined"


## (The question may be another in every round: did the ear have to work?)
func kind_of_game() -> String:
	var kind := super()
	return kind if not kind in ["ear", "eye"] else ("ear" if Skills.by_ear(skill_now()) else "eye")


func _skill_asked() -> String:
	return skill_now() if _round > 0 else Skills.of_script(get_script())


## What the question that is open now asks of the child.
func skill_now() -> String:
	return Skills.of_script(get_script())


## After a letter was taken for another: where do the two differ? Letters with one body differ by their dots; else the dots say nothing, and one looks at the body.
func dots_line() -> String:
	var asked := ListenManager.base_id(str(_last_wrong[0]))
	var taken := ListenManager.base_id(str(_last_wrong[1]))
	var same_body := taken.is_empty() or ListenManager.LOOK_ALIKE_GROUPS.any(func(group: Array) -> bool: return group.has(asked) and group.has(taken) and not group[0] in ["22_kaf", "24_mim"])
	return "sh_look_dots" if same_body else "sh_look_body"


## The answers of a game of tiles: the right one (it says itself where it lies) and what lies in one row with it, of the same size. Rooms with their names stay in their order.
func _answers_now() -> Array[Control]:
	var out: Array[Control] = []
	var move := right_move()
	if move.is_empty() or str(move[0]) == "":
		return out
	var right: Tile
	for one in board.find_children("*", "Control", true, false):
		if one is Tile and _is_answer(one) and Rect2((one as Tile).position, (one as Tile).size).grow(4.0).has_point(move[1]) and (one as Tile).get_parent() == board:
			right = one
	if right == null:
		return out
	for one in board.get_children():
		if one is Tile and _is_answer(one) and (one as Tile).size.distance_to(right.size) < 3.0 and absf(_home_of(one).y - _home_of(right).y) < 16.0:
			out.append(one)
	return out


func _home_of(tile: Tile) -> Vector2:
	return tile.home if tile.home != Vector2.ZERO else tile.position


func _is_answer(tile: Tile) -> bool:
	return tile.visible and tile.modulate.a > 0.5 and not tile.still and tile.picture != null and tile.picture.visible and tile.picture.texture != ROOM and not tile.has_node("Name") \
			and (not tile.pressed.get_connections().is_empty() or not tile.dropped.get_connections().is_empty())


func joy(at: Vector2 = Vector2(800, 480)) -> void:
	AudioManager.play_coin_sound()
	stage.call("act", _child3d, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	_joy_at(board.get_transform() * at)


func name_it(item: String) -> void:
	ListenManager.play_letter_sound(item)


func all_forms(letter: String) -> Array[String]:
	var out: Array[String] = [letter]
	for form in ListenManager.real_forms(letter):
		out.append(ListenManager.form_item(letter, form))
	return out


func ask(line: String, letter: String = "", seconds: float = 2.6) -> void:
	_doel.call("say", line, "", seconds)
	if not letter.is_empty():
		name_it(letter)


## (Each game asks by itself; the pill at the top says it again.)
func _say_current() -> void:
	_name_hint.visible = false
	_letter_said = true
	_ask_again()


func _ask_again() -> void:
	pass


func _make_question(_count: int) -> Dictionary:
	return {"correct": letters[(_round - 1) % letters.size()], "choices": letters}


func clear(of: Array) -> void:
	for one: Variant in of:
		if is_instance_valid(one):
			(one as Node).queue_free()
	of.clear()


## Test: every game says what the next right move is: [what, from, to] ("" nothing to do now).
func right_move() -> Array:
	return ["", Vector2.ZERO, Vector2.ZERO]


func _mix_answers() -> int:
	return _mix_controls(_answers_now())


## Where the game itself says in every frame where a tile hangs, only the letters go from one to the other.
func _mix_faces(those: Array) -> int:
	if those.size() < 2 or those.any(func(one: Tile) -> bool: return not is_instance_valid(one) or one.letter == null or one.still):
		return 0
	var what: Array = those.map(func(one: Tile) -> Array: return [one.item, one.letter, one.letter.position, one.letter.scale])
	var new_ := mix_order(those.size())
	for i in those.size():
		var to: Tile = those[new_[i]]
		var letter: Control = what[i][1]
		letter.reparent(to, true)
		to.item = what[i][0]
		to.letter = letter
		var go := create_tween().set_parallel()
		go.tween_property(letter, "position", what[i][2], MIX_TIME).set_trans(Tween.TRANS_SINE)
		go.tween_property(letter, "scale", what[i][3], MIX_TIME)      # (a sail far away is small: on the other one the letter is as large as that one)
		go.tween_property(letter, "rotation", 0.0, MIX_TIME)
	return those.size()
