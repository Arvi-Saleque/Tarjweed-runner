extends "res://scripts/learning/isles/mk_pick.gd"
## কুয়াশার গোয়েন্দা (3.25) - along the foot of the mountain little clouds lie on what stands there. A touch blows one away (that is free); the leaf whose letters are named opens the next
## part of the way, and the mist over it goes.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const PUFF := preload("res://assets/premium/ui/play/T_CloudPuff.webp")
const PLACES := [Vector2(1160, 480), Vector2(560, 440), Vector2(860, 640), Vector2(1140, 700), Vector2(560, 710), Vector2(850, 440)]
var eye_own := true
var _x := 0.0


func _ready() -> void:
	game_title = "কুয়াশার গোয়েন্দা"
	first_line = "mk_mist"
	task_text = "মেঘ সরাও, শুনে ঠিকটা ছোঁও"
	clean_board = true
	veil = PUFF
	hero_at = Vector3(-8.0, 0.0, 3.4)
	hero_turn = 0.6
	doel_at = Vector3(-6.4, 0.0, 4.0)
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"path": 0, "lift": 0, "car": 0, "compass": 0}
	super._build_scene()
	_watch(0.0)


func _watch(f: float) -> void:
	_x = f
	stage.call("look", Vector3(-6.4 + 7.0 * f, 3.4, 13.0), Vector3(-5.0 + 7.4 * f, 2.9, 0.0), 47.0)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 176), PAPER, Vector2(0.76, 0.72))


func _cover(tile: Tile) -> void:
	var cover := add_picture(veil, Rect2(Vector2(-54, -62), tile.size + Vector2(108, 118)), tile)
	cover.name = "Cover"
	tile.picture.modulate.a = 0.0
	(tile.get_node("Word") as Control).modulate.a = 0.0


func _uncover(tile: Tile) -> void:
	super._uncover(tile)
	create_tween().tween_property(tile.picture, "modulate:a", 1.0, 0.35)


func _start_round(question: Dictionary) -> void:
	spots.assign(PLACES.slice(0, 3) if _round % 2 else PLACES.slice(3, 6))
	super._start_round(question)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var f := float(_round) / rounds_total
	var from := float(_round - 1) / rounds_total
	create_tween().tween_method(func(k: float) -> void: CloudIsle.mist(place, 1.0 - 0.6 * k), from, f, 2.2)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	place.hero.rotation.y = PI * 0.5 - 0.2
	var on := create_tween().set_parallel()
	on.tween_method(_watch, _x, f, 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	on.tween_property(place.hero, "position", Vector3(-8.0 + 7.2 * f, 0.0, 3.4 - 1.0 * f), 2.8)
	on.tween_property(place.doel, "position", Vector3(-6.4 + 7.2 * f, 0.6, 4.0 - 1.0 * f), 2.8)
	await on.finished
	if not is_inside_tree():
		return
	Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
	place.hero.rotation.y = 0.5
	if _round == rounds_total:
		await say("mk_mist_done", 2.6)
