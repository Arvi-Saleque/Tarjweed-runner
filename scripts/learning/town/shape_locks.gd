extends "res://scripts/learning/town/shape_game.gd"
## চার রূপের তালা (2.2) - a great old chest with four locks, one for every room of a letter, from right to left as in the book. The four faces
## lie before it, and among them a brother who only looks like it. Every right face opens its lock; when all are open the lid springs
## up, and in the last chest lies the golden key.

const CHEST := preload("res://assets/premium/ui/play/T_TownChest.webp")
const LOCK := preload("res://assets/premium/ui/play/T_TownLock.webp")
const LOCK_OPEN := preload("res://assets/premium/ui/play/T_TownLockOpen.webp")
const KEY := preload("res://assets/premium/ui/rewards/R_key.png")
const CHEST_AT := Rect2(300, 214, 1000, 542)
const LOCK_SIZE := Vector2(150, 212)

## The same game in other clothes (shape_sew.gd): how a place and a piece look, where the letter stands on them, what is said.
var place_shut: Texture2D = LOCK
var place_open: Texture2D = LOCK_OPEN
var letter_at := Vector2(0.5, 0.665)
var letter_room := Vector2(0.60, 0.34)
var first_line := "sh_locks"
var task := "ঠিক চেহারা দিয়ে তালা খোলো"

var _locks: Dictionary = {}            # form -> Tile
var _tiles: Array[Tile] = []
var _picked: Tile
var _left := 4
var _prize: TextureRect


func _ready() -> void:
	if game_title.is_empty():
		game_title = "চার রূপের তালা"
	super._ready()
	letters.assign(letters.filter(func(l: String) -> bool: return ListenManager.is_connector(l)))
	rounds_total = letters.size()


func _build_board() -> void:
	add_picture(CHEST, CHEST_AT)
	for form in FORMS:
		var lock := Tile.new().setup(LOCK, LOCK_SIZE)
		lock.put(Vector2(1115.0 - 210.0 * FORMS.find(form), 528))
		lock.pressed.connect(_on_lock.bind(form))
		var word := Kit.label(ROOM_NAMES[form], 34, Color("FFF3D2"), Color("4A2511"))
		word.position = Vector2(-20, LOCK_SIZE.y - 2.0)
		word.size = Vector2(LOCK_SIZE.x + 40.0, 46)
		lock.add_child(word)
		board.add_child(lock)
		_locks[form] = lock


## (A lock holds its letter on the plate, under its bow.)
func _on_plate(lock: Tile, item: String, color: Color = Kit.INK) -> void:
	if lock.letter:
		lock.letter.queue_free()
		lock.letter = null
	lock.item = item
	if item.is_empty():
		return
	lock.letter = make_letter(letter_text(item), lock.size * letter_at, lock.size * letter_room, color)
	lock.add_child(lock.letter)


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_picked = null
	_busy = false
	_left = 4
	if is_instance_valid(_prize):
		_prize.queue_free()
	var letter := str(question["correct"])
	_retask(task)
	for form: String in _locks:
		var lock: Tile = _locks[form]
		_dress(lock, false)
		lock.visible = true
		_on_plate(lock, "")
	var items := all_forms(letter)
	# One brother in the same room as one of them: only the dots tell.
	var twin := ""
	for other in letters + others.map(func(id: String) -> String: return ListenManager.base_id(id)):
		if other != letter and ListenManager.is_connector(other):
			twin = other
			break
	if not twin.is_empty():
		items.append(ListenManager.form_item(twin, ["initial", "medial", "final"].pick_random()))
	items.shuffle()
	for i in items.size():
		var tile := _piece(items[i], Vector2(800.0 + (i - (items.size() - 1) * 0.5) * 172.0, 822))
		tile.carries = true
		tile.pressed.connect(_on_tile.bind(tile))
		tile.dropped.connect(_on_drop.bind(tile))
		_tiles.append(tile)


func _dress(lock: Tile, open: bool) -> void:
	lock.picture.texture = place_open if open else place_shut


func _piece(item: String, at: Vector2) -> Tile:
	return new_tile(item, at, 148.0)


func _ask_again() -> void:
	ask(first_line if _round == 1 and not _round_missed else "sh_place", str(_current.get("correct", "")), 3.4)


func _on_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	name_it(tile.item)
	_picked = tile
	tile.hop()


func _on_lock(form: String) -> void:
	if _picked and is_instance_valid(_picked) and not _busy and not _round_locked:
		_try(_picked, form)


func _on_drop(at: Vector2, tile: Tile) -> void:
	for form: String in _locks:
		var lock: Tile = _locks[form]
		if Rect2(lock.position, lock.size).grow(26.0).has_point(at):
			_try(tile, form)
			return
	tile.go_home()


func _try(tile: Tile, form: String) -> void:
	if _busy or _round_locked:
		return
	_picked = null
	var lock: Tile = _locks[form]
	if not lock.item.is_empty():
		tile.go_home()
		return
	var want := ListenManager.form_item(str(_current["correct"]), form)
	if tile.item != want:
		mark(want, false, tile.item)
		tile.go_home()
		lock.shake()
		if ListenManager.base_id(tile.item) != ListenManager.base_id(want):
			name_it(tile.item)
			_doel.call("say", "sh_look_dots", "", 2.6)
		else:
			_doel.call("say", "sh_look_arm", "", 2.8)
		if _round_misses >= 2:
			_give_hint()
		return
	mark(want, true)
	_tiles.erase(tile)
	_left -= 1
	tile.still = true
	var go := create_tween()
	go.tween_property(tile, "position", lock.position + lock.size * letter_at - tile.size * 0.5, 0.22)
	go.tween_callback(func() -> void:
		tile.queue_free()
		_dress(lock, true)
		_on_plate(lock, want, Color("14532D"))
		lock.hop()
		AudioManager.play_impact()
		name_it(want))
	if _left == 0:
		_round_locked = true
		_doel.call("hide_help")
		go.tween_interval(1.0)
		go.tween_callback(_open)


## The locks fall, light comes out of the chest; in the last one lies the key.
func _open() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	for form: String in _locks:
		var lock: Tile = _locks[form]
		var fall := create_tween()
		fall.tween_property(lock, "position:y", lock.home.y + 160.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.parallel().tween_property(lock, "modulate:a", 0.0, 0.45)
		fall.tween_callback(func() -> void:
			lock.visible = false
			lock.position = lock.home
			lock.modulate.a = 1.0)
	for tile in _tiles:
		create_tween().tween_property(tile, "modulate:a", 0.0, 0.3)
	_prize = add_picture(KEY if _round == rounds_total else preload("res://assets/premium/ui/rewards/R_star.png"), Rect2(680, 330, 240, 240))
	_prize.pivot_offset = Vector2(120, 120)
	_prize.scale = Vector2.ONE * 0.1
	var up := create_tween()
	up.tween_interval(0.35)
	up.tween_property(_prize, "scale", Vector2.ONE * 1.25, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_callback(func() -> void:
		joy(Vector2(800, 430))
		if _round == rounds_total:
			_doel.call("say", "sh_locks_key", "", 3.0))
	up.tween_interval(2.6 if _round == rounds_total else 1.4)
	up.tween_callback(_round_done)


func _choice_control(_letter: String) -> Control:
	for tile in _tiles:
		if ListenManager.base_id(tile.item) == str(_current.get("correct", "")):
			return tile
	return null


func right_move() -> Array:
	var tile := _choice_control("") as Tile
	if tile == null or _busy or _round_locked:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var lock: Tile = _locks[ListenManager.form_of(tile.item)]
	return ["drag", tile.middle(), lock.position + lock.size * letter_at]
