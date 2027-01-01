extends "res://scripts/learning/town/shape_game.gd"
## MkGame - what the games of stage 3 share. A murakkab is learned in six steps: look, take apart, name, join, think, read alone.
## Names are heard from right to left in the owner's voice (its letters' recordings one after the other); it is never read as a word.
## Everything that can be carried can also be tapped. The place is the island itself (TownArea "coral"), seen from where the story is.

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const GlowIsle = preload("res://scripts/learning/isles/glow_isle.gd")
const CoralIsle = preload("res://scripts/learning/isles/coral_isle.gd")
const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const Questions = preload("res://scripts/learning/isles/mk_questions.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const CurriculumScript = preload("res://scripts/learning/curriculum.gd")
const PAPER := preload("res://assets/premium/ui/play/T_PaperBed.webp")
const PLANK := preload("res://assets/premium/ui/play/T_IslePlank.webp")
const SHED := [Vector3(-0.5, 2.7, -6.6), Vector3(-2.9, 1.5, -0.6), 52.0]
const LIKE := Questions.LIKE

## The names of Allah (also عزيز and مهيمن, which are among them) and of His prophets: they stand only on clean leaves, in the book or on a panel, never on things that are carried, trodden on or broken.
const CLEAN := Murakkab.CLEAN
## "First" to "tenth", and how many there are.
const NTH: Array[String] = ["প্রথম", "দ্বিতীয়", "তৃতীয়", "চতুর্থ", "পঞ্চম", "ষষ্ঠ", "সপ্তম", "অষ্টম", "নবম", "দশম"]
const MANY: Array[String] = ["", "একটা", "দুটো", "তিনটা", "চারটা", "পাঁচটা", "ছয়টা", "সাতটা", "আটটা", "নয়টা", "দশটা"]
## This game writes on clean leaves only.
var clean_board := false
## The handle the child turns now (crank), else null.
var crank_handle: Control
signal _cranked
## Told by the level: the murakkab of this game (else those that are new in the level).
var items: Array = []
## Told by the wall of memories (3.29): the island this game is played on, when it is not the one of the level.
var isle: String = ""
## Told by the level: where on the island this game is played, so that it stays where the story is.
var at: String = ""
const SEEN_FROM := {
	"shed": SHED,
	"cove": [Vector3(3.0, 4.9, 16.4), Vector3(5.7, 0.5, 4.8), 42.0],
	"bridge": [Vector3(13.4, 5.2, 7.4), Vector3(18.6, 0.6, -5.0), 42.0],
	# the bamboo wood
	"wood": [Vector3(-10.6, 4.4, 14.6), Vector3(-6.8, 1.9, 0.0), 44.0],
	"stream": [Vector3(3.4, 4.6, 12.4), Vector3(3.0, 1.0, 0.0), 46.0],
	"deck": [Vector3(-2.4, 8.4, 4.6), Vector3(-4.2, 5.4, -4.0), 46.0],
	"station": [Vector3(9.4, 3.9, 11.6), Vector3(9.3, 0.7, 0.4), 46.0],
	"cliff": [Vector3(15.4, 6.8, 5.4), Vector3(17.0, 1.7, -6.6), 47.0],
	# the valley of the falls
	"garden": [Vector3(-2.0, 5.2, 15.8), Vector3(-1.4, 0.9, 4.4), 44.0],
	"mill": [Vector3(-1.4, 4.6, 9.4), Vector3(-6.2, 2.1, -1.6), 47.0],
	"pool": [Vector3(3.6, 4.2, 10.8), Vector3(8.0, 1.3, -1.2), 46.0],
	"gate": [Vector3(4.0, 8.8, -0.6), Vector3(7.4, 6.0, -8.8), 48.0],
	"cave_water": [Vector3(0.0, 2.7, 7.4), Vector3(0.0, 1.7, -4.0), 50.0],
	"cave_land": [Vector3(38.4, 3.4, 5.4), Vector3(40.6, 1.7, -4.6), 48.0],
	# the town of machines
	"town_gate": [Vector3(-10.9, 3.6, 12.6), Vector3(-10.9, 2.3, 2.6), 46.0],
	"shop": [Vector3(-4.6, 3.2, 3.4), Vector3(-4.8, 1.9, -6.0), 46.0],
	"shop_table": [Vector3(-2.8, 2.9, 4.8), Vector3(-2.9, 1.95, -2.3), 44.0],
	"giant": [Vector3(9.0, 5.2, 10.6), Vector3(12.6, 2.4, -4.0), 48.0],
	"clock_desk": [Vector3(0.0, 3.6, 7.8), Vector3(0.0, 2.35, -1.0), 48.0],
	# the island of sails
	"dock": [Vector3(-8.0, 3.8, 14.6), Vector3(-8.0, 1.7, 3.6), 44.0],
	"dial": [Vector3(-9.0, 3.2, 14.0), Vector3(-8.9, 2.45, 4.6), 46.0],
	"bench": [Vector3(-4.4, 2.9, 5.6), Vector3(-4.6, 1.9, -1.4), 44.0],
	"bridge_foot": [Vector3(-5.6, 6.3, -3.9), Vector3(2.4, 4.7, -8.7), 50.0],
	"mill_panel": [Vector3(0.0, 3.0, 7.2), Vector3(0.1, 1.9, -1.0), 46.0],
	# the island of fire flies
	"glow_dock": [Vector3(-9.4, 3.8, 15.6), Vector3(-8.2, 2.3, 3.6), 46.0],
	"glow_house": [Vector3(4.4, 3.4, 13.4), Vector3(6.6, 2.2, 3.4), 46.0],
	"lake": [Vector3(0.6, 3.8, 9.4), Vector3(0.4, 1.7, -2.4), 48.0],
	"shore": [Vector3(-1.6, 3.3, 3.6), Vector3(-3.0, 2.5, -5.2), 50.0],
	"crystal": [Vector3(0.0, 3.0, 7.6), Vector3(0.0, 2.1, -4.0), 50.0],
	"lantern": [Vector3(0.0, 3.5, 8.6), Vector3(0.0, 2.6, -2.0), 48.0],
	# the island of clouds
	"cloud_dock": [Vector3(-9.4, 3.7, 14.6), Vector3(-8.4, 2.8, 2.6), 46.0],
	"cloud_yard": [Vector3(4.8, 4.0, 12.4), Vector3(5.0, 3.6, -1.0), 50.0],
	"cloud_station": [Vector3(-2.0, 11.2, 3.6), Vector3(-3.4, 10.6, -6.0), 50.0],
	"cloud_top": [Vector3(15.0, 16.4, -6.4), Vector3(15.0, 16.0, -14.0), 50.0],
	# the island of inventions
	"wall": [Vector3(-5.6, 3.1, 19.2), Vector3(-7.4, 2.75, 11.4), 44.0],
	"workshop": [Vector3(-6.9, 3.3, 5.6), Vector3(-10.0, 2.5, -1.0), 47.0],
	"reading": [Vector3(6.9, 3.4, 5.8), Vector3(10.0, 2.6, -1.0), 47.0],
	"great_book": [Vector3(0.0, 7.6, 8.8), Vector3(0.0, 2.0, -2.6), 48.0],
	"great_book_front": [Vector3(0.35, 3.6, 9.1), Vector3(0.0, 2.5, 0.0), 60.0],
	"lift": [Vector3(3.4, 8.2, 5.6), Vector3(-1.7, 6.1, -3.0), 48.0],
}
const STANDS := {"cove": [Vector3(1.6, 0.0, 5.2), 0.5, Vector3(9.4, 0.3, 5.2)], "bridge": [Vector3(13.0, 0.0, -0.2), 0.3, Vector3(15.3, 0.0, 0.2)],
	"wood": [Vector3(-12.2, 0.0, 6.6), 0.5, Vector3(-5.4, 0.0, 6.0)], "stream": [Vector3(-0.4, 0.0, 4.4), 0.4, Vector3(6.8, 0.0, 4.6)], "deck": [Vector3(-6.6, 4.72, -2.5), 0.3, Vector3(-2.4, 5.58, -2.1)], "station": [Vector3(5.9, 0.0, 4.0), 0.6, Vector3(12.6, 0.0, 3.2)], "cliff": [Vector3(12.2, 2.5, -4.1), 1.0, Vector3(21.4, 3.2, -6.0)],
	"garden": [Vector3(-6.2, 0.0, 8.6), 0.6, Vector3(4.4, 0.0, 9.0)], "mill": [Vector3(-8.4, 0.0, 4.9), 0.9, Vector3(-1.6, 0.0, 2.6)], "pool": [Vector3(3.0, 0.0, 3.2), 0.9, Vector3(11.8, 0.3, 3.4)], "gate": [Vector3(3.5, 5.0, -8.05), 0.9, Vector3(10.9, 5.0, -7.2)],
	"cave_water": [Vector3(-3.4, 0.05, 1.6), 0.7, Vector3(3.6, 0.6, 1.0)], "cave_land": [Vector3(36.9, 0.05, -2.0), 0.7, Vector3(43.0, 0.05, -1.8)],
	"town_gate": [Vector3(-14.6, 0.0, 6.4), 0.6, Vector3(-7.4, 0.0, 6.2)], "shop": [Vector3(-7.2, 0.0, -1.6), 0.5, Vector3(-1.7, 0.0, -2.2)], "shop_table": [Vector3(-5.6, 0.0, -1.3), 0.7, Vector3(-0.2, 0.0, -1.5)],
	"giant": [Vector3(6.6, 0.0, 3.2), 0.5, Vector3(14.6, 0.0, 1.0)], "clock_desk": [Vector3(-3.4, 0.0, 2.6), 0.6, Vector3(3.5, 0.0, 2.4)],
	"dock": [Vector3(-12.2, 0.32, 7.2), 0.6, Vector3(-4.6, 0.0, 6.0)], "dial": [Vector3(-12.0, 0.32, 6.8), 0.9, Vector3(-6.2, 0.0, 6.4)], "bench": [Vector3(-7.0, 0.25, -0.2), 0.8, Vector3(-2.2, 0.25, 0.4)],
	"bridge_foot": [Vector3(-3.2, 3.42, -8.8), -0.05, Vector3(-0.3, 3.42, -4.6)], "mill_panel": [Vector3(-3.0, 0.0, 1.6), 0.7, Vector3(3.0, 0.0, 1.6)],
	"glow_dock": [Vector3(-12.8, 0.32, 7.9), 0.7, Vector3(-4.6, 0.43, 6.6)], "glow_house": [Vector3(1.45, 0.43, 4.1), 0.7, Vector3(9.7, 0.43, 6.2)], "lake": [Vector3(-2.7, 0.43, 4.2), 0.5, Vector3(3.9, 0.43, 3.6)],
	"shore": [Vector3(-6.6, 0.30, -2.4), 0.8, Vector3(-0.9, 0.30, -3.0)], "crystal": [Vector3(-3.5, 0.07, 1.8), 0.8, Vector3(4.0, 0.9, 0.6)], "lantern": [Vector3(-3.9, 0.0, 1.4), 0.7, Vector3(4.3, 0.0, 1.0)],
	"cloud_dock": [Vector3(-12.7, 0.32, 7.4), 0.7, Vector3(-5.8, 0.0, 5.0)], "cloud_yard": [Vector3(-0.2, 0.0, 3.2), 0.6, Vector3(10.8, 0.0, 2.6)],
	"cloud_station": [Vector3(-6.9, 8.0, -2.7), 0.6, Vector3(0.9, 8.0, -4.0)], "cloud_top": [Vector3(11.7, 13.3, -12.2), 0.6, Vector3(18.4, 13.3, -12.8)],
	"wall": [Vector3(-10.9, 0.0, 13.2), 0.6, Vector3(-3.6, 0.0, 11.6)], "workshop": [Vector3(-11.8, 0.0, 1.5), 0.6, Vector3(-7.5, 0.0, -1.2)], "reading": [Vector3(6.0, 0.0, -0.4), 0.6, Vector3(13.2, 0.0, 0.6)],
	"great_book": [Vector3(-5.4, 0.0, 1.4), 1.9, Vector3(6.0, 0.0, 1.9)], "great_book_front": [Vector3(-3.6, 0.0, 3.7), 0.7, Vector3(-2.2, 0.0, 6.4)],
	"lift": [Vector3(-2.5, 4.72, -2.5), 0.9, Vector3(-3.9, 5.58, -1.55)]}
## Where the island is seen from (told by the game).
var eye: Array = [Vector3(-3.0, 5.2, 17.0), Vector3(-5.6, 0.8, 6.4), 40.0]
var hero_at := Vector3(-7.3, CoralIsle.DECK, 11.9)
var hero_turn := 0.35
var doel_at := Vector3(-7.95, CoralIsle.DECK, 12.2)
var fresh: Array[String] = []            # new in this level
var known: Array[String] = []            # from the levels before
var _open := false
var _met: Array[String] = []
var _touched := {}                       # letters of this round that were tried already
var _pointed := false                    # Doel showed the way to the one that is asked now


func _ready() -> void:
	Positions.open()
	area = isle if not isle.is_empty() else IslePlan.area_of(maxi(1, GameFrame.level))
	if at.begins_with("cave"):
		area = "cave"
	elif at.begins_with("clock"):
		area = "clock"
	elif at.begins_with("mill_"):
		area = "mill"
	elif at.begins_with("crystal"):
		area = "crystal"
	elif at.begins_with("lantern"):
		area = "lantern"
	if area == "glow" and at.is_empty() and not get("eye_own"):
		at = "glow_dock"
	if area == "invent" and at.is_empty() and not get("eye_own"):
		at = "wall"
	if area == "cloud" and at.is_empty() and not get("eye_own"):
		at = "cloud_dock"
	if area == "sails" and at.is_empty() and not get("eye_own"):
		at = "dock"
	if area == "gears" and at.is_empty() and not get("eye_own"):
		at = "town_gate"
	if area == "falls" and at.is_empty() and not get("eye_own"):
		at = "garden"
	if area == "bamboo" and at.is_empty() and not get("eye_own"):
		at = "wood"
	for id in pool_override:
		if Murakkab.is_item(id):
			if (MissionSession.active.get("new", []) as Array).has(id) or MissionSession.active.is_empty():
				fresh.append(id)
			else:
				known.append(id)
	if get("personal") is Array and not (get("personal") as Array).is_empty() and not get("kinds"):      # (3.31: from the list of this child)
		var told: Array = get("personal")
		items = preload("res://scripts/learning/isles/revision.gd").list(told[0], told[1], int(told[2]) == 0).slice(told[2], int(told[2]) + 4)
	if items.is_empty():
		items = fresh.duplicate()
	if at.contains("."):                   # ("region.place"; the region knows how it is seen, where one stands)
		area = at.get_slice(".", 0)
		var seen: Array = TownArea.ISLES[area].SEEN[at.get_slice(".", 1)]
		eye = seen.slice(0, 3)
		hero_at = seen[3]
		hero_turn = seen[4]
		doel_at = seen[5]
	if SEEN_FROM.has(at):
		eye = SEEN_FROM[at]
		if STANDS.has(at):
			hero_at = STANDS[at][0]
			hero_turn = STANDS[at][1]
			doel_at = STANDS[at][2]
	super._ready()
	if IslePlan.polished():
		_doel.call("show_name")


func _under_head() -> bool:
	return true


func _build_scene() -> void:
	super._build_scene()
	stage.call("look", eye[0], eye[1], eye[2])
	if eye == SHED:                        # (in the shed of Hakim Chacha: outside lies what one has mended)
		CoralIsle.indoors(place)
		hero_at = Vector3(0.45, 0.1, -1.95)
		hero_turn = PI + 0.3
		doel_at = Vector3(-5.35, 1.12, -2.3)
		for who: Dictionary in place.life.get("list"):
			if who["kind"] == "hakim":         # (he works at the side, not between the eye and the child)
				who["pos"] = Vector3(-4.3, 0.1, 1.6)
				who["home"] = who["pos"]
				who["yaw"] = PI
	place.hero.visible = place.hero.visible and not place.state.has("no_hero")
	place.hero.position = hero_at
	place.hero.rotation.y = hero_turn
	_doel3d.position = doel_at


func _build_board() -> void:
	pass


## A handle at `middle`; after every quarter turn `each` is told how far it is (0 .. 1). Goes on when it has been turned `turns` quarters.
func crank(turns: int, middle: Vector2, each: Callable) -> void:
	crank_handle = preload("res://scripts/learning/isles/crank.gd").new().setup(210.0)
	crank_handle.position = middle - Vector2(105, 105)
	board.add_child(crank_handle)
	var done := [0]
	crank_handle.connect("quarter", func() -> void:
		if done[0] >= turns:
			return
		done[0] += 1
		each.call(float(done[0]) / turns)
		if done[0] == turns:
			get_tree().create_timer(0.7).timeout.connect(func() -> void: _cranked.emit()))
	await _cranked
	crank_handle.queue_free()
	crank_handle = null


func crank_move() -> Array:
	return ["tap", crank_handle.position + crank_handle.size * 0.5, Vector2.ZERO]


## A sheet that the letters lie on.
func sheet(at: Rect2) -> TextureRect:
	return add_picture(PAPER, at)


func word(id: String, at: Vector2, room: Vector2, most: float = 420.0, parent: Control = null, hue: Color = MkWord.INK) -> Control:
	var node: Control = MkWord.new().setup(id, room, most, hue)
	node.position = at - room * 0.5
	(parent if parent else board).add_child(node)
	return node


## Every letter on the tile shines.
func shine(tile: Tile) -> void:
	var face := tile.get_node("Word") as Control
	for i in (face.get("letters") as Array).size():
		face.call("paint", i, MkWord.SHINE)


## A tile that bears a murakkab.
func word_tile(id: String, at: Vector2, box: Vector2, art: Texture2D = TILE, room := Vector2(0.66, 0.56)) -> Tile:
	var tile := Tile.new().setup(art, box)
	tile.put(at)
	tile.item = id
	var face := word(id, box * 0.5, box * room, 200.0, tile)
	face.name = "Word"
	board.add_child(tile)
	return tile


## (A round ta, a hamza on its seat ... are shown as they are written.)
func letter_text(id: String) -> String:
	return Murakkab.SIGNS[id] if Murakkab.SIGNS.has(id) else super.letter_text(id)


## Letters that may stand beside `letter` as wrong answers: alike first, never one of `but`.
func rivals(letter: String, but: Array, many: int) -> Array[String]:
	var out: Array[String] = []
	var bag: Array = (LIKE.get(letter, []) as Array).duplicate()
	bag.shuffle()
	var more := ["02_ba", "12_sin", "24_mim", "10_ra", "18_ain", "22_kaf"]
	more.shuffle()
	for one: String in bag + more:
		var same := func(other: String) -> bool: return ListenManager.base_id(other) == ListenManager.base_id(one)      # (the same name twice would be no fair question)
		if out.size() < many and ListenManager.base_id(one) != ListenManager.base_id(letter) and not but.any(same) and not out.any(same):
			out.append(one)
	if letter.contains("^"):               # (a letter with a zabar stands among letters with a zabar)
		for i in out.size():
			out[i] = ListenManager.base_id(out[i]) + "^" + ListenManager.mark_of(letter)
	return out


## Other murakkab beside `id` (MkQuestions.words): chosen so that the first name heard does not give the right one away. `easy`: the first round of a game.
func rival_words(id: String, many: int, easy: bool = false) -> Array[String]:
	return Questions.words(id, many, met_words().filter(func(one: String) -> bool: return one == id or ListenManager.sound_id(one) != ListenManager.sound_id(id)), easy)


## All murakkab met by now: those of this level and of the levels before it (without the names that stand on clean leaves only, where the thing they would stand on is none).
func met_words() -> Array[String]:
	if _met.is_empty():
		_met.assign(fresh + known)
		for entry: Dictionary in CurriculumScript.STAGE3.slice(0, maxi(0, GameFrame.level)):
			for one: String in entry["new"]:
				if not _met.has(one):
					_met.append(one)
		if not clean_board:
			_met.assign(_met.filter(func(one: String) -> bool: return not CLEAN.has(one)))
	return _met


func names_of(id: String) -> String:
	return Lang.t(str(Murakkab.entry(id).get("bangla", "")))


func wait(seconds: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(seconds).timeout


## Doel says a line; goes on when it was heard (or can be read).
func say(line: String, seconds: float = 2.6) -> void:
	if not is_inside_tree():
		return
	_doel.call("say", line, "", seconds)
	await wait(seconds)
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame


## How the child is glad: not always the same way (Doel too).
const CHEERS: Array[String] = ["Celebrate", "Clap", "Wave", "Victory"]
var _glad := randi() % 4


func cheer(seconds: float = 1.5) -> void:
	_glad += 1
	stage.call("act", _child3d, CHEERS[_glad % CHEERS.size()] if IslePlan.polished() else "Celebrate", seconds)


func joy(at_: Vector2 = Vector2(800, 480)) -> void:
	if not IslePlan.polished():
		super(at_)
		return
	AudioManager.play_coin_sound()
	cheer()
	stage.call("act", _doel3d, "HappyJump" if _glad % 2 else "WingCelebrate", 1.2)
	_joy_at(board.get_transform() * at_)


## The recording of a letter (or of a murakkab, name by name), heard to its end.
func hear(id: String) -> void:
	if not is_inside_tree():
		return
	name_it(id)
	if ListenManager.letter_stream(id) == null:
		await wait(0.95)
		return
	var until := _clock + ListenManager.doel_voice_left() + 0.8      # (all that is said before it, and itself)
	while is_inside_tree() and ListenManager.is_letter_playing() and _clock < until:
		await get_tree().process_frame
	await wait(0.05)


## One letter after the other is named and shines.
func name_all(node: Control) -> void:
	for i in (node.get("letters") as Array).size():
		if not is_instance_valid(node) or not is_inside_tree():
			return
		node.call("paint", i, MkWord.SHINE)
		_on_name(node, i)
		await hear(node.get("letters")[i])
	await wait(0.2)
	if is_instance_valid(node):
		Positions.show_all(str(node.get("item")))
		for i in (node.get("letters") as Array).size():
			node.call("paint", i, MkWord.INK)


## (Letter i of it is being named: a game may show something with it.)
func _on_name(_node: Control, _i: int) -> void:
	pass


## (Doel's words keep off the writing too.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for one in board.get_children():
		if one is MkWord and (one as Control).visible:
			out.append(board.get_transform() * Rect2((one as Control).position, (one as Control).size))
	return out


## The child answered which letter stands at `spot` of `item` (MkPositions). `ear`: it had to be heard. `help`: the answer was named or can be copied. Only a first touch without any help counts as
## found (or missed) alone; what comes after a miss is found with help. `taken`: the letter that was touched instead.
func answered(item: String, spot: int, right: bool, ear: bool = false, help: bool = false, taken: String = "") -> void:
	var key := "%d %s %d" % [_round, item, spot]
	var first := not _touched.has(key)
	_touched[key] = true
	if (right or first) and not too_quick():
		var by_itself := first and not help and not _pointed and not _few
		Positions.note(item, spot, right, by_itself, ear, taken)
		if right and by_itself:
			_seen_inside(item, spot, not ear)
	if right:
		_pointed = false


## The letter that was found, and the shape it has there when that was seen, need not be asked by themselves so soon.
func _seen_inside(item: String, spot: int, shape: bool) -> void:
	var bases: Array = Murakkab.letters(item).map(func(one: String) -> String: return ListenManager.base_id(one))
	if spot < 0 or spot >= bases.size() or CLEAN.has(item):
		return
	Mastery.found_inside(bases[spot])
	if shape:
		Mastery.found_inside(ListenManager.form_item(bases[spot], ListenManager.forms_in_word(bases)[spot]))


func _give_hint() -> void:
	super()
	_pointed = not assessment


func support_world() -> String:
	return "murakkab"


func kind_of_game() -> String:
	var kind := super()
	return "murakkab" if kind == "eye" else kind


## (The games of the memories in 3.29 are asked for the stars too.)
func graded() -> bool:
	return super() or not isle.is_empty() and just.is_empty()


## Which of these answers lie there; the right one is the first of `bag`. More help: only two. Less help: a fourth, when `more` has another fair one. For the stars always `bag` as it is.
func offered(bag: Array, more: Array = []) -> Array:
	if graded():
		return bag
	var out := bag.duplicate()
	for one: Variant in more:
		if out.size() < 4 and not out.has(one):
			out.append(one)
	if bag.size() > 3:                      # (five things that float round: one or two fewer, never down to two)
		return out.slice(0, maxi(3, bag.size() - maxi(0, 2 - _help)))
	out = out.slice(0, Support.choices(_help, _round * 2 > rounds_total, out.size()))
	_few = out.size() < mini(3, bag.size())
	return out


## One more letter that is a fair wrong answer beside these.
func one_more(letter: String, but: Array, bag: Array) -> Array:
	return Questions.alike(letter, but + bag, false).slice(0, 1) if _help >= 3 else []


## The words of the pill under the title.
func task(text: String) -> void:
	_retask(text)


func _make_question(_count: int) -> Dictionary:
	return {"correct": str(items[(_round - 1) % items.size()]) if not items.is_empty() else "", "choices": []}


func _ask_again() -> void:
	if _round >= 1 and not _busy:
		name_it(str(_current.get("correct", "")))
