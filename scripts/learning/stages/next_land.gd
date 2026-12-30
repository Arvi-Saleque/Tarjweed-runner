extends "res://scripts/learning/stages/scene.gd"
## The last picture of stage 1 (level 1.22): the next morning. From the child's own village the eye goes back over the river; on the
## other side lies another land, still pale. Its name is told: nothing of its lessons is shown, and it opens when this
## level is over (Journey.world_unlocked).

const Isles = preload("res://scripts/learning/premium/world_isles.gd")
const HOME := [Vector3(-13.6, 4.4, 9.6), Vector3(-13.6, 1.8, -1.0), 40.0]
const BACK := [Vector3(-7.4, 9.8, 23.0), Vector3(-8.2, 2.6, 0.0), 42.0]
const THERE := [Vector3(-4.6, 6.0, 14.6), Vector3(-4.5, 2.7, -0.6), 40.0]

var _river: Control
var _isles: Node


func _build() -> void:
	_river = _stage()
	_isles = Isles.new()
	add_child(_isles)
	_isles.call("setup", _river)
	for i in range(1, preload("res://scripts/learning/stage_book.gd").ids().size()):
		_isles.call("set_state", i, "locked")
	_isles.call("set_state", 0, "done")
	_isles.call("select", 0, true)


func _play() -> void:
	_doel.set("show_bird", false)
	_look(_river, HOME, HOME, 0.01)
	await _wait(1.0)
	_look(_river, HOME, BACK, 4.2)
	await _wait(4.0)
	if _over:
		return
	_isles.call("select", 1)
	_look(_river, BACK, THERE, 3.4)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await _wait(3.0)
	if _over:
		return
	var card := Control.new()
	card.name = "Stage2"
	card.size = KidUI.BASE_SIZE
	card.pivot_offset = Vector2(800, 190)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(card)
	card.add_child(Kit.patch("panel", Vector2(980, 330), Vector2(310, 40)))
	for line: Array in [["স্টেজ ২", 46, 62.0, Color("8A5A10")], ["জ্ঞানের নগরী", 86, 118.0, Color("0C5A3A")], ["নতুন অভিযান তোমার অপেক্ষায়!", 42, 252.0, Color("8A5A10")]]:
		var text := Kit.label(line[0], line[1], line[3])
		text.position = Vector2(330, line[2])
		text.size = Vector2(940, line[1] * 1.5)
		card.add_child(text)
	KidUI.pop_in(card)
	AudioManager.play_coin_sound()
	await _wait(2.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 756)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
