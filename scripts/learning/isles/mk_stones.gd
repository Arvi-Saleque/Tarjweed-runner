extends "res://scripts/learning/isles/mk_pick.gd"
## পাথরের গোপন পথ (3.11) - a sign stands for every stone that lies under the water before the cave. The one that is named lets its stone come up, and the child goes on to it: stone
## by stone to the fall. The water is shallow and nobody falls.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const SIGN := preload("res://assets/premium/ui/play/T_IsleSign.webp")
var _stones: Array[Node3D] = []


func _ready() -> void:
	game_title = "পাথরের গোপন পথ"
	first_line = "mk_stones"
	task_text = "শুনে ফলকটা ছোঁও"
	if at.is_empty():
		at = "pool"
	spots.assign([Vector2(MID + 340, 790), Vector2(MID, 790), Vector2(MID - 340, 790)])
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"bed": 1, "wheel": 1, "water": 0, "stones": 0}
	super._build_scene()
	for at_: Vector3 in FallsIsle.STONES:
		var stone := place.put("vale_stone", at_ + Vector3(0.0, -1.5, 0.0), 1.0, _stones.size() * 1.3) as Node3D
		stone.visible = false
		_stones.append(stone)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(310, 170), SIGN, Vector2(0.58, 0.52))


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	name_it(id)
	var k := mini(_round, _stones.size()) - 1
	var stone := _stones[k]
	stone.visible = true
	place.ring(FallsIsle.STONES[k], 2.0, 1.6)
	var up := create_tween()
	up.tween_property(stone, "position:y", FallsIsle.STONES[k].y, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await up.finished
	if not is_inside_tree():
		return
	AudioManager.play_impact()
	var from: Vector3 = place.hero.position
	var to := FallsIsle.STONES[k] + Vector3(0.0, 0.02, 0.0)
	place.hero.rotation.y = atan2(to.x - from.x, to.z - from.z)
	var hop := create_tween()
	hop.tween_method(func(f: float) -> void: place.hero.position = from.lerp(to, f) + Vector3(0.0, 0.7 * sin(f * PI), 0.0), 0.0, 1.0, 0.6)
	await hop.finished
	await wait(0.6)
	if _round == rounds_total:
		await say("mk_stones_done", 2.6)
