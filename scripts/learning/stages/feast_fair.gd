extends "res://scripts/learning/stages/scene.gd"
## হরফের মহোৎসব (level 1.22) begins: the fair by night, people wait at a closed gate. The child holds the letter of the imam (1.21);
## a finger on it, and it flies to the gate, which opens. Doel comes flying, the eye goes in. There stand three stalls with what
## this stage was about: the ants' house, the bridge, the reading room. A touch shows a picture of that day, large, with what
## it taught. Nothing is played again and nothing is asked.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Room = preload("res://scripts/learning/stage/reading_room.gd")
const PICTURES := "res://assets/premium/ui/play/T_Memories.webp"
const PICTURE := Vector2(800, 450)
const FAR := [Vector3(-1.4, 3.3, 14.2), Vector3(0.0, 2.3, 3.0), 46.0]
const GATE := [Vector3(0.0, 2.5, 10.6), Vector3(0.0, 2.05, 3.0), 44.0]
const INSIDE := [Vector3(0.0, 2.75, 3.3), Vector3(0.0, 1.30, -3.0), 48.0]
const AT := Vector3(0.0, 0.0, 4.6)        # the gate
const STALLS: Array[Vector3] = [Vector3(-3.15, 0.0, -2.6), Vector3(0.0, 0.0, -3.0), Vector3(3.15, 0.0, -2.6)]
## [name, what it taught, who speaks ("" Doel), the line]
const MEMORIES := [["পিঁপড়ার জগৎ", "ছোট প্রাণীর প্রতিও দয়া", "", "fair_3"], ["বাঁশের সাঁকো", "অন্যকে সাহায্য করা", "মিস্ত্রি", "cart_thanks"], ["গ্রামের পাঠাগার", "শেখার আনন্দ", "মিস্ত্রি", "lm_done"]]

var _my: Control
var _fair: Node3D
var _hero: Node3D
var _bird: Node3D
var _card: Node3D
var _leaves: Array[Node3D] = []
var _seen: Array[bool] = [false, false, false]
var _open: bool = false                # the stalls may be touched
var _which: int = -1
var _names: Array[Control] = []


func _build() -> void:
	_my = _stage()
	Fair.bare = Rect2(-6.0, -5.0, 12.0, 16.0)
	_fair = Fair.build(_my)
	Fair.bare = Rect2()
	_fair.call("evening", 0.85)
	_fair.call("hang_lamps")
	for part in Fair.LAMPS.size():
		_fair.call("light_up", part, 0.02)
	_fair.call("put", "gate", AT, 1.30, 0.0, _fair)
	for side: float in [-1.0, 1.0]:        # its two leaves, hung at the posts
		var hinge := Node3D.new()
		hinge.position = AT + Vector3(2.05 * side, 0.0, 0.1)
		_fair.add_child(hinge)
		var leaf := _fair.call("put", "fence", Vector3(-1.02 * side, 0.0, 0.0), 1.0, 0.0, hinge) as Node3D
		leaf.scale = Vector3(0.80, 1.45, 1.0)
		_leaves.append(hinge)
		_fair.call("put", "lantern_post", AT + Vector3(3.6 * side, 0.0, 0.4), 1.25, 0.0 if side < 0.0 else PI, _fair)
		_fair.call("add_glow", AT + Vector3(2.85 * side, 2.45, 0.6), Vector2(2.6, 2.6), Color(1.0, 0.74, 0.34, 0.75))
	_stalls()
	var life: Node = _fair.get("life")
	for one: Array in [["mother", Vector3(-3.5, 0.0, 6.0), 100, ["look", "talk"]], ["visitor_child", Vector3(-2.7, 0.0, 6.4), 60, ["wave", "look"]], ["student_boy", Vector3(2.8, 0.0, 6.2), -70, ["wave", "look"]], ["elder", Vector3(3.7, 0.0, 5.8), -100, ["look", "idle"]]]:
		life.call("add", one[0], one[1], "stay", {"face": one[2], "size": 1.10, "clips": one[3]})
	life.call("ready_up")
	_hero = _fair.call("add_hero", Vector3(-1.55, 0.0, 6.9), 2.65, 1.20)
	_bird = _my.call("add_doel", Vector3(2.6, 4.6, -4.0), 1.9, 2.6)
	_card = _fair.call("put", "invite_card", Vector3(-0.35, 0.95, 7.6), 0.62, 0.0, _fair)
	_card.rotation = Vector3(-0.15, -0.10, 0.0)
	_fair.call("bright", _card, 0.96)


## Three stalls of the fair, on the counter of each a small thing to remember by.
func _stalls() -> void:
	for i in 3:
		var turn: float = [0.30, 0.0, -0.30][i]
		var stand := Node3D.new()
		stand.position = STALLS[i]
		stand.rotation.y = turn
		_fair.add_child(stand)
		_fair.call("put", "low_table", Vector3.ZERO, 1.5, 0.0, stand)
		_fair.call("add_glow", STALLS[i] + Vector3(0.0, 1.0, -0.5), Vector2(3.4, 3.0), Color(1.0, 0.76, 0.40, 0.55))
		var top := Node3D.new()
		top.name = "Top"
		top.position.y = 1.21
		stand.add_child(top)
		match i:
			0:
				_fair.call("put", "pop_mound", Vector3(-0.1, 0.0, 0.0), 2.1, 0.2, top)
				_fair.call("put", "sugar_sack", Vector3(0.62, 0.0, 0.1), 0.45, 0.3, top)
			1:
				_fair.call("put", "bridge_bamboo", Vector3(0.0, 0.40, 0.0), 0.31, 0.12, top)
			2:
				if Room.is_built():
					var house := Room.house(_my, top)
					house.scale = Vector3.ONE * 0.185
				else:
					_fair.call("put", "library", Vector3.ZERO, 0.22, 0.0, top)
		_fair.call("bright", stand, 0.92)


func _more() -> void:
	for i in 3:
		var tag := PanelContainer.new()
		var style := KidUI.make_style(Kit.CREAM, Kit.GOLD, 4, 26, 6)
		style.content_margin_left = 26
		style.content_margin_right = 26
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(Kit.label(MEMORIES[i][0], 38))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.visible = false
		_root.add_child(tag)
		_names.append(tag)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1180, 420))
	_doel.set("bubble_offset", Vector2(-60, -250))
	_look(_my, FAR, GATE, 3.6)
	await _wait(3.0)
	await _wait_for_touch()
	if _over:
		return
	# The letter opens the gate.
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var from := _card.transform
	var to := Transform3D(Basis().scaled(Vector3.ONE * 0.9), AT + Vector3(0.0, 2.55, 0.75))
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		_card.transform = from.interpolate_with(to, f)
		_card.position.y += 0.5 * sin(PI * f), 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	await fly.finished
	if _over:
		return
	AudioManager.play_coin_sound()
	_fair.call("sparkle", AT + Vector3(0.0, 3.0, 1.0), 30)
	for k in 2:
		create_tween().tween_property(_leaves[k], "rotation:y", [1.75, -1.75][k], 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_my.call("act", _hero, "Celebrate", 2.4)
	var land := Vector3(0.95, 0.0, 7.0)
	var start := _bird.position
	_my.call("act", _bird, "WingCelebrate", 2.2)
	var come := create_tween()
	come.tween_method(func(f: float) -> void: _bird.position = start.lerp(land, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE)
	await _wait(1.4)
	await _say("fair_1", 3.4)
	if _over:
		return
	_look(_my, GATE, INSIDE, 3.8)
	create_tween().tween_property(_card, "scale", Vector3.ONE * 0.01, 0.8)
	await _wait(3.9)
	if _over:
		return
	for i in 3:
		_names[i].visible = true
		KidUI.pop_in(_names[i])
	_open = true
	while not _over and _seen.has(false):
		_which = -1
		await _wait_for_touch()
		if _over:
			return
		if _which >= 0:
			await _remember(_which)
	if _over:
		return
	_open = false
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 756)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## The picture of that day in a golden frame, what it taught under it.
func _remember(i: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	for tag in _names:
		tag.visible = false
	var page := Control.new()
	page.name = "Memory"
	page.size = KidUI.BASE_SIZE
	page.pivot_offset = Vector2(800, 380)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)
	_root.move_child(page, _doel.get_index())
	page.add_child(Kit.patch("panel", Vector2(980, 640), Vector2(310, 34)))
	var frame := Control.new()
	frame.position = Vector2(400, 84)
	frame.size = PICTURE
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(frame)
	var part := AtlasTexture.new()
	part.atlas = load(PICTURES)
	part.region = Rect2(Vector2(0.0, PICTURE.y * i), PICTURE)
	var picture := TextureRect.new()
	picture.texture = part
	picture.size = PICTURE
	picture.pivot_offset = PICTURE * Vector2([0.35, 0.6, 0.5][i], 0.5)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(picture)
	page.add_child(Kit.rim(Rect2(frame.position, PICTURE), 24.0, Color("E0A62B"), 7.0))
	var taught := Kit.label(MEMORIES[i][1], 52, Color("0C5A3A"))
	taught.position = Vector2(340, 546)
	taught.size = Vector2(920, 92)
	page.add_child(taught)
	KidUI.pop_in(page)
	picture.create_tween().tween_property(picture, "scale", Vector2.ONE * 1.10, 7.0)
	if str(MEMORIES[i][2]).is_empty():
		_doel.set("bubble_offset", Vector2(-590, 270))
		await _say(MEMORIES[i][3], 4.4)
		_doel.set("bubble_offset", Vector2(-60, -250))
	else:
		await _tell(MEMORIES[i][2], MEMORIES[i][3], 4.6)
		_hush_teller()
	if _over:
		return
	await _wait(0.5)
	page.queue_free()
	_seen[i] = true
	_fair.call("sparkle", STALLS[i] + Vector3(0.0, 1.5, 0.3), 16)
	AudioManager.play_coin_sound()
	_names[i].add_child(Control.new())     # (its tag wears a tick from now on)
	var tick := Kit.pic("s_check", Vector2(54, 54), Vector2.ZERO)
	tick.modulate = Color("E89A10")
	tick.top_level = false
	_names[i].get_child(-1).add_child(tick)
	tick.position = Vector2(_names[i].size.x - 44.0, -44.0)
	for tag in _names:
		tag.visible = true


func _spot(i: int) -> Vector2:
	return _on_board(_my, STALLS[i] + Vector3(0.0, 1.5, 0.0))


func _process(delta: float) -> void:
	super._process(delta)
	if _open and is_instance_valid(_my):
		for i in 3:
			_names[i].position = _on_board(_my, STALLS[i] + Vector3(0.0, 0.0, 0.7)) - Vector2(_names[i].size.x * 0.5, -14.0)


func _try_touch(at: Vector2) -> void:
	if not _open:
		if at.distance_to(_on_board(_my, _card.position + Vector3(0.0, 0.3, 0.0))) < 230.0:
			_touched.emit(at)
		return
	for i in 3:
		if at.distance_to(_spot(i)) < 210.0:
			_which = i
			_touched.emit(at)
			return


func _draw_touch(ci: Control, t: float) -> void:
	if not _can_touch:
		return
	if not _open:
		_draw_call(ci, _on_board(_my, _card.position + Vector3(0.0, 0.3, 0.0)), t)
		return
	var next := _seen.find(false)          # (any may be touched; the hand shows the next one)
	if next >= 0:
		_draw_call(ci, _spot(next), t)


## (for the bot)
func _fly_at() -> Vector2:
	return _spot(maxi(0, _seen.find(false))) if _open else _on_board(_my, _card.position + Vector3(0.0, 0.3, 0.0))
