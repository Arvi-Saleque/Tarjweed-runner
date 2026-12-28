extends "res://scripts/learning/stages/scene.gd"
## IsleLiving - the living book (3.32): it lies open, and out of its pages the seven islands rise, one after the other, small and alive. A touch wakes an island up; a finger that draws turns the whole
## book, and so do two arrows. Afterwards it stays the child's own toy: the map of the last island opens it whenever one likes (`free`).

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
## Opened from the map: everything stands there at once.
var free := false
var stage: Control
var place: Node3D
var _turn := 0.0
var _pad: Control
var _name: Control
var _ready_to_play := false
var _woken := 0


func _build() -> void:
	stage = _stage()
	TownArea.next_state = {"memories_all": 1, "key": 1, "steps": 1, "alive": 0, "parts": 7}
	place = TownArea.new()
	place.setup(stage, "invent")
	place.hero.position = Vector3(-3.3, 1.21, 0.4)
	place.hero.rotation.y = PI - 0.7
	place.doel.position = Vector3(3.0, 1.21, 0.6)
	place.doel.rotation.y = PI + 0.4
	InventIsle.book(place, 1.0)
	_watch(0.0)


func _watch(turn: float) -> void:
	_turn = turn
	var out := Vector3(0.0, 5.0, 8.4).rotated(Vector3.UP, turn)
	stage.call("look", InventIsle.BOOK + out, InventIsle.BOOK + Vector3(0.0, 0.9, 0.0), 46.0)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	place.add_glow(InventIsle.BOOK + Vector3(0.0, 1.0, 0.0), Vector2(9.0, 5.0), Color("FFE2A0"), false, null, 0.45)
	if not free:
		await _wait(0.6)
	for k in 7:
		if _over or not is_inside_tree():
			return
		create_tween().tween_method(func(f: float) -> void: InventIsle.mini_isle(place, k, f), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if not free:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			place.sparkle(InventIsle.BOOK + Vector3(0.0, 1.6, 0.0), 8)
			await _wait(0.75)
	if not free:
		await _say("c32_alive", 3.4)
	if _over or not is_inside_tree():
		return
	_tools()
	_say("c32_touch", 3.4)
	_ready_to_play = true
	_can_touch = true


func _tools() -> void:
	_pad = Control.new()
	_pad.size = Vector2(1600, 900)
	_pad.gui_input.connect(_on_pad)
	_root.add_child(_pad)
	for one: Array in [["Left", 40.0, true, -0.45], ["Right", 1450.0, false, 0.45]]:
		var key: Button = Kit.RoundButton.new().setup("cream", 110.0, "s_arrow", 0.6)
		key.name = one[0]
		(key.get("mark") as TextureRect).flip_h = one[2]
		key.position = Vector2(one[1], 470)
		key.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			create_tween().tween_method(_watch, _turn, _turn + float(one[3]), 0.5).set_trans(Tween.TRANS_SINE))
		_root.add_child(key)
	var on: Button = Kit.PillButton.new().setup("শেষ" if free else "সামনে চলো", "green", Vector2(330, 104), 44, "s_arrow", true)
	on.name = "Go"
	on.position = Vector2(1220, 772)
	on.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_can_touch = false
		_end(finished))
	_root.add_child(on)


var _press_at := Vector2.INF
var _gone := 0.0


func _on_pad(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (event as InputEventMouseButton).pressed:
			_press_at = (event as InputEventMouseButton).position
			_gone = 0.0
		else:
			if _press_at != Vector2.INF and _gone < 16.0:
				_wake(_nearest(_press_at))
			_press_at = Vector2.INF
	elif event is InputEventMouseMotion and _press_at != Vector2.INF:
		_gone += (event as InputEventMouseMotion).relative.length()
		_watch(_turn - (event as InputEventMouseMotion).relative.x * 0.004)


func _screen_of(k: int) -> Vector2:
	var isle := (place.own["minis"] as Array)[k] as Node3D
	return _root.get_transform().affine_inverse() * (stage.camera.unproject_position(isle.global_position + Vector3(0.0, 0.5, 0.0)) as Vector2)


## The island next to a touch, -1 when none is near.
func _nearest(at: Vector2) -> int:
	var best := -1
	var far := 150.0
	for k in 7:
		var d := _screen_of(k).distance_to(at)
		if d < far:
			far = d
			best = k
	return best


func _wake(k: int) -> void:
	if k < 0 or not _ready_to_play:
		return
	var isle := (place.own["minis"] as Array)[k] as Node3D
	isle.set_meta("lively", 5.0)
	_woken += 1
	var full := Vector3.ONE * 1.12
	isle.scale = full * 1.22
	isle.create_tween().tween_property(isle, "scale", full, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	place.sparkle(isle.global_position + Vector3(0.0, 1.0, 0.0), 12)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if is_instance_valid(_name):
		_name.queue_free()
	_name = Control.new()
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name.position = Vector2(500, 760)
	_name.add_child(Kit.patch("pill_cream", Vector2(600, 96), Vector2.ZERO))
	var word := Kit.label(str(Plan.ISLANDS[k][0]), 44, Kit.GREEN)
	word.size = Vector2(600, 80)
	word.position = Vector2(0, 5)
	_name.add_child(word)
	_root.add_child(_name)


func _try_touch(at: Vector2) -> void:
	if at.x > 1220.0 and at.y > 770.0:
		_can_touch = false
		_end(finished)
	else:
		_wake(_nearest(at))


## (For the bot of the tests: three islands, then on.)
func touch_here() -> Vector2:
	if _woken < 3:
		return _screen_of((_woken * 2) % 7)
	return Vector2(1385, 824)
