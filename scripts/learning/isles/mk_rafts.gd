extends "res://scripts/learning/isles/mk_pick.gd"
## ভাসমান বাঁশের ভেলা (3.7) - rafts of bamboo float on the stream, a murakkab on each. The one that is named floats to its place, and raft by raft there is a way to the
## other bank, where the lost wheel lies among the stones. The rafts are never in a hurry and nobody falls in.

const RAFT := preload("res://assets/premium/ui/play/T_IsleRaft.webp")
var _way: Array[Tile] = []


func _ready() -> void:
	game_title = "ভাসমান বাঁশের ভেলা"
	first_line = "mk_rafts"
	task_text = "শুনে ভেলাটা ছোঁও"
	if at.is_empty():
		at = "stream"
	spots.assign([Vector2(MID + 350, 740), Vector2(MID, 760), Vector2(MID - 350, 740)])
	super._ready()


func _thing(id: String, where: Vector2) -> Tile:
	var tile := word_tile(id, where, Vector2(320, 217), RAFT, Vector2(0.56, 0.42))
	(tile.get_node("Word") as Control).position.y -= 14.0
	return tile


func _process(delta: float) -> void:
	super._process(delta)
	for i in _things.size():                 # (they rock on the water)
		if is_instance_valid(_things[i]):
			_things[i].picture.position.y = 7.0 * sin(_clock * 1.6 + i * 2.0)
			(_things[i].get_node("Word") as Control).position.y = _things[i].size.y * 0.29 - 14.0 + 7.0 * sin(_clock * 1.6 + i * 2.0)


func _taken(id: String, tile: Tile) -> void:
	for i in 2:
		(tile.get_node("Word") as Control).call("paint", i, MkWord.SHINE)
	_things.erase(tile)
	_way.append(tile)
	tile.still = true
	tile.picture.position.y = 0.0
	var small := 0.62
	var place_ := Vector2(MID - 300.0 + 640.0 * (_way.size() - 1) / maxf(1.0, rounds_total - 1), 510.0 - 26.0 * (_way.size() % 2))
	AudioManager.play_ui_sound(AudioManager.ui_release)
	var float_ := tile.create_tween().set_parallel()
	float_.tween_property(tile, "position", place_ - tile.size * 0.5, 1.2).set_trans(Tween.TRANS_SINE)
	float_.tween_property(tile, "scale", Vector2.ONE * small, 1.2)
	await hear(id)
	await wait(0.9)
	if _round == rounds_total:
		for one in _way:
			if is_instance_valid(one):
				one.scale = Vector2.ONE * small
		joy(Vector2(MID, 500))
		await say("mk_rafts_done", 2.4)
