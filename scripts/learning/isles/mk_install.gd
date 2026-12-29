extends "res://scripts/learning/isles/mk_game.gd"
## আটটি স্মৃতি (3.32) - no more questions: the child sets the seven parts it has won into the seven places before the great book, each where its number is. With every one the island it came from
## rises for a moment as a small living model. The eighth, the star key, waits for the lock.

const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const EYE_ := [Vector3(0.0, 7.4, 8.4), Vector3(0.0, 1.3, -2.0), 48.0]
var _chips: Array[Tile] = []
var _next := 0
var _minis: Array = []


func _ready() -> void:
	game_title = "আটটি যন্ত্রাংশ"
	at = "great_book"
	clean_board = true
	super._ready()
	rounds_total = 1


func _build_scene() -> void:
	TownArea.next_state = {"memories_all": 1, "key": 1, "steps": 1, "alive": 0}
	super._build_scene()


func _start_round(_question: Dictionary) -> void:
	_busy = false
	task("যন্ত্রাংশটা ছোঁও")
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(250, 716, 1160, 172)).name = "Tray"
	for k in 7:
		var tile := Tile.new().setup(CHIP, Vector2(142, 142))
		tile.put(Vector2(1300.0 - 156.0 * k, 802))
		var pic := add_picture(load("res://assets/premium/ui/rewards/R_isle_part%d.png" % (k + 1)), Rect2(13, 13, 116, 116), tile)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tile.set_meta("k", k)
		tile.carries = true
		tile.pressed.connect(_set_part.bind(tile))
		tile.dropped.connect(func(_at: Vector2) -> void: _set_part(tile))
		board.add_child(tile)
		_chips.append(tile)
	_doel.call("say", "mk_install", "", 3.4)


## Where place k is on the board.
func _socket_on(k: int) -> Vector2:
	return board.get_transform().affine_inverse() * (stage.camera.unproject_position(InventIsle.SOCKETS[k] + Vector3(0.0, 0.4, 0.0)) as Vector2)


func _set_part(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_busy = true
	_doel.call("hide_help")
	var k: int = tile.get_meta("k")
	tile.still = true
	_chips.erase(tile)
	if _chips.is_empty():
		create_tween().tween_property(board.get_node("Tray"), "modulate:a", 0.0, 0.4).set_delay(0.3)
	var fly := tile.create_tween().set_parallel()
	fly.tween_property(tile, "position", _socket_on(k) - tile.size * 0.5, 0.6).set_trans(Tween.TRANS_CUBIC)
	fly.tween_property(tile, "scale", Vector2.ONE * 0.6, 0.6)
	await fly.finished
	if not is_inside_tree():
		return
	tile.queue_free()
	InventIsle.part(place, k)
	AudioManager.play_impact()
	place.sparkle(InventIsle.SOCKETS[k] + Vector3(0.0, 0.8, 0.0), 14)
	# the memory: its island, small and alive, over the shut book
	var isle := InventIsle.mini_isle(place, k, 0.02)
	var home := isle.position
	isle.reparent(place, false)
	isle.position = Vector3(0.0, 1.5, -0.6)
	isle.set_meta("lively", 3.0)
	isle.visible = true
	task(str(IslePlan.ISLANDS[k][0]))
	await create_tween().tween_property(isle, "scale", Vector3.ONE * 1.75, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await wait(1.9)
	if not is_inside_tree():
		return
	await create_tween().tween_property(isle, "scale", Vector3.ONE * 0.02, 0.35).finished
	isle.queue_free()
	(place.own["minis"] as Array)[k] = null
	home = Vector3.ZERO
	task("যন্ত্রাংশটা ছোঁও")
	if not _chips.is_empty():
		_busy = false
		return
	_round_locked = true
	joy(Vector2(800, 480))
	await say("mk_install_done", 3.2)
	_round_done()


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": 0, "hints": _hints_total, "rounds": 1, "slips": 0, "missed": [], "mixed": []})
	queue_free()


func _ask_again() -> void:
	if not _busy:
		_doel.call("say", "mk_install", "", 2.8)


func _choice_control(_item: String) -> Control:
	return _chips[0] if not _chips.is_empty() else null


func right_move() -> Array:
	if _busy or _round_locked or _chips.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _chips[0].middle(), Vector2.ZERO]
