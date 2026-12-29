extends "res://scripts/learning/isles/mk_pick.gd"
## ট্রলির অভিযান (3.15) - in the small red tram through the town: past the flowers, over the canal, round the workshop, over the canal again, to the clock tower. At every set of points it
## waits; the murakkab that is named sets them, and it goes on. No clock runs, nothing can go wrong on the way.

const GearsIsle = preload("res://scripts/learning/isles/gears_isle.gd")
var eye_own := true
var _f := GearsIsle.REST


func _ready() -> void:
	game_title = "ট্রলির অভিযান"
	first_line = "mk_tram"
	task_text = "শুনে ঠিকটা ছোঁও"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"gate": 1, "giant": 1, "tower": 0}
	super._build_scene()
	place.own["held"] = true
	place.hero.scale *= 0.74                   # (so the face is seen under the roof)
	_go(_f)


func _go(f: float) -> void:
	GearsIsle.tram(place, f)
	GearsIsle.turn(place, _clock * 0.5)
	var car: Node3D = place.own["tram"]
	place.hero.position = car.transform * Vector3(0.35, 0.62, 0.1)
	var way := car.transform.basis.x
	place.hero.rotation.y = lerp_angle(atan2(way.x, way.z), 0.0, 0.55)      # (one always looks from the front: the town lies behind the tram)
	place.doel.position = car.transform * Vector3(1.45, 1.45, 0.62 if way.x > 0.0 else -0.62)
	place.doel.rotation.y = atan2(way.x, way.z)
	stage.call("look", car.position + Vector3(0.6, 2.05, 8.4), car.position + Vector3(0.0, 2.45, 0.0), 45.0)      # (the eye is lower than the edge of the roof)


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("tram"):
		_go(_f)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var on := create_tween()
	on.tween_property(self, "_f", lerpf(GearsIsle.REST, 1.0, float(_round) / rounds_total), 5.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	if _round == rounds_total and is_inside_tree():
		stage.call("act", place.hero, "Celebrate", 1.8)
		await say("c15_here", 2.6)
