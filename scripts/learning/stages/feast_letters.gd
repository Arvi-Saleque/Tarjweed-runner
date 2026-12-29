extends "res://scripts/learning/stages/letters29.gd"
## আমার ২৯ হরফ (level 1.22) - the great golden book once more, now in the light of the feast. The letters fly to their places in the
## Qaida's order; then every one may be touched and heard, as often as the child likes. No question, no clock. Golden are those
## it knows well (Mastery: good or better); the two numbers above are kept apart: met, and known well.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const WELL := Color("B9770A")

var _free: bool = false
var _well: int = 0
var _met: int = 0


## [met, known well] of the 29. Met: played with, or its level is done.
static func progress() -> Vector2i:
	var out := Vector2i.ZERO
	var brought := {}
	for level: Dictionary in Curriculum.STAGE1:
		if Journey.is_passed(str(level["id"])):
			for id: String in level["new"]:
				brought[id] = true
	for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
		var id := str(letter["id"])
		out.x += int(brought.has(id) or not Mastery.get_record(id).is_empty())
		out.y += int(Mastery.state(id) in [Mastery.STATE_GOOD, Mastery.STATE_MASTERED])
	return out


func _make_place() -> void:
	_garden_stage = _stage()
	Fair.bare = Rect2(-7.0, -4.0, 14.0, 20.0)
	_garden = Fair.build(_garden_stage)
	Fair.bare = Rect2()
	_garden.call("evening", 0.85)
	_garden.call("hang_lamps")
	for part in Fair.LAMPS.size():
		_garden.call("light_up", part, 0.02)


func _build() -> void:
	super._build()
	for one in _letters:
		if Mastery.state(str(one.get_meta("id"))) in [Mastery.STATE_GOOD, Mastery.STATE_MASTERED]:
			((one.get_child(0)) as MeshInstance3D).material_override = Letters3D.look(WELL)
	var both := progress()
	_met = both.x
	_well = both.y


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1330, 800))
	_doel.set("bubble_offset", Vector2(-330, -130))
	_look(_garden_stage, FAR, NEAR, 4.0)
	await _wait(0.5)
	_doel.call("say", "m29_1", "", 4.4)
	await _wait(0.8)
	for i in _letters.size():
		if _over:
			return
		_fly_in(i, 0.55)
		await _wait(0.09)
	await _wait(0.8)
	if _over:
		return
	_numbers()
	_garden_stage.call("act", _hero, "Celebrate", 2.0)
	_doel.call("say_next", "all_letters", "", 5.0)
	_free = true
	_can_touch = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	await _heard(0.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(280, 104), 54, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(660, 786)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## Two numbers, never one: who has met a letter need not know it yet.
func _numbers() -> void:
	for k in 2:
		var tag := PanelContainer.new()
		var style := KidUI.make_style(Kit.CREAM, Kit.GOLD, 4, 26, 6)
		style.content_margin_left = 30
		style.content_margin_right = 30
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(Kit.label([Lang.f("পরিচয় হয়েছে: %s/২৯", KidUI.bn(_met)), Lang.f("ভালো করে চিনি: %s/২৯", KidUI.bn(_well))][k], 38, [Kit.GREEN, WELL][k]))
		tag.name = ["Met", "Well"][k]
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(tag)
		_root.move_child(tag, _doel.get_index())
		tag.reset_size()
		tag.position = Vector2(780.0 - tag.size.x if k == 0 else 820.0, 26.0)
		KidUI.pop_in(tag)


func _try_touch(at: Vector2) -> void:
	var best := -1
	var near := 62.0
	for i in _letters.size():
		var far := at.distance_to(_on_board(_garden_stage, _letters[i].position))
		if far < near:
			near = far
			best = i
	if best < 0:
		return
	ListenManager.play_letter_sound(str(_letters[best].get_meta("id")))
	_beat(_letters[best])
	_garden.call("sparkle", _letters[best].position + Vector3(0.0, 0.0, 0.2), 8)
