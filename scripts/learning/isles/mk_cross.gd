extends "res://scripts/learning/isles/mk_pick.gd"
## সেতুর অভিযান (3.19) - over the hanging bridge, high above the sea. The child stands still at every stop; the right murakkab (on a clean leaf) lets it go on. The bridge is firm now, and
## there is a rope at both sides: it is an adventure, but a safe one.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
var eye_own := true
var _f := 0.0


func _ready() -> void:
	game_title = "সেতুর অভিযান"
	first_line = "mk_cross"
	task_text = "শুনে ঠিকটা ছোঁও"
	clean_board = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"dial": 1, "toy": 1, "tight": 1, "mill": 0}
	super._build_scene()
	for k in 2:
		stage.call("bob", place.put("town_boat", Vector3(8.0 + 9.0 * k, -0.5, -20.0 - 5.0 * k), 0.8, 0.4 + k), 0.06, 0.8, float(k))
	_go(0.0)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(320, 168), PAPER, Vector2(0.74, 0.70))


func _go(f: float) -> void:
	_f = f
	var at_ := SailsIsle.on_bridge(place, f)
	place.hero.position = at_
	place.hero.rotation.y = PI * 0.5 - 0.35
	place.doel.position = at_ + Vector3(1.7, 1.5 + 0.2 * sin(_clock * 2.4), 0.3)
	place.doel.rotation.y = PI * 0.5
	stage.call("look", at_ + Vector3(-1.2, 3.9, 9.0), at_ + Vector3(0.7, 2.0, 0.0), 46.0)


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("deck"):
		_go(_f)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	var on := create_tween()
	on.tween_property(self, "_f", float(_round) / rounds_total, 3.8)
	await on.finished
	if not is_inside_tree():
		return
	Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
	place.add_glow(place.hero.position + Vector3(0.6, 1.4, 0.8), Vector2(1.6, 1.6), Color("FFC65A"), false, null, 0.7)
	if _round == rounds_total:
		stage.call("act", place.hero, "Celebrate", 1.8)
		await say("mk_cross_done", 2.6)
