extends "res://scripts/learning/isles/mk_make.gd"
## জোনাকির লুকোচুরি (3.21) - behind every leaf and flower a fire fly hides with a letter. Uncovering is free: a touch, and the fly comes out and the letter is there. Then the letters
## are set, the first one to the right place; what is uncovered stays uncovered, so there is nothing to guess and little to search.

const LEAVES := preload("res://assets/premium/ui/play/T_IsleLeaves.webp")
const FLY := preload("res://assets/premium/ui/play/T_GlowFly.webp")
var _flies: Array[Node3D] = []


func _ready() -> void:
	game_title = "জোনাকির লুকোচুরি"
	first_line = "mk_hide"
	show_model = 9                         # (the whole stands beside it all the time: one looks, one does not remember)
	chips_y = 762.0
	at = "glow_house"
	super._ready()


func _build_scene() -> void:
	super._build_scene()
	for k in 3:
		_flies.append(GlowIsle.fly(place, Vector3(3.0 + 2.2 * k, 3.2, 5.4), 1.2))


func _process(delta: float) -> void:
	super._process(delta)
	for k in _flies.size():
		_flies[k].position = Vector3(3.4 + 2.4 * k + 0.5 * sin(_clock * 0.9 + k * 2.0), 3.1 + 0.35 * sin(_clock * 1.7 + k), 5.6)


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	task("পাতা সরাও, হরফ বসাও")
	for chip in _chips:
		var cover := add_picture(LEAVES, Rect2(Vector2(-22, -18), chip.size + Vector2(44, 36)), chip)
		cover.name = "Cover"
		chip.letter.modulate.a = 0.0
		chip.carries = false


func _take(chip: Tile) -> void:
	if chip.has_node("Cover") and not _busy and not _round_locked:
		_uncover(chip)
		return
	super._take(chip)


func _uncover(chip: Tile) -> void:
	var cover := chip.get_node("Cover") as Control
	cover.name = "Gone"
	chip.carries = true
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	name_it(chip.item)
	var away := cover.create_tween().set_parallel()
	away.tween_property(cover, "position", cover.position + Vector2(70, -90), 0.5)
	away.tween_property(cover, "modulate:a", 0.0, 0.5)
	away.chain().tween_callback(cover.queue_free)
	create_tween().tween_property(chip.letter, "modulate:a", 1.0, 0.3)
	var fly := add_picture(FLY, Rect2(chip.middle() - Vector2(44, 60), Vector2(88, 88)))
	var up := fly.create_tween()
	up.tween_property(fly, "position", fly.position + Vector2(randf_range(-160.0, 160.0), -420.0), 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	up.parallel().tween_property(fly, "modulate:a", 0.0, 0.4).set_delay(0.9)
	up.tween_callback(fly.queue_free)


func _all_done() -> void:
	await say("mk_hide_done", 2.6)


func right_move() -> Array:
	if not _busy and not _round_locked and _round > 0:
		for chip in _chips:
			if is_instance_valid(chip) and chip.has_node("Cover"):
				return ["tap", chip.middle(), Vector2.ZERO]
	return super.right_move()
