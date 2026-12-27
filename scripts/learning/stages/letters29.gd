extends "res://scripts/learning/stages/scene.gd"
## The milestone at the end of level 1.15: every letter of the book has been met. Late in the afternoon a great golden
## book stands open under the trees; alif and ba come first, as on the first day, then all the others fly to their
## places, from the right to the left as the Qaida has them, each by itself. A medal 29/29: met, not yet mastered (that
## comes with the last levels). Then two fireflies draw a short and a long line of light: some names take longer.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const BOOK := Vector3(0.0, 3.05, 9.0)
const FAR := [Vector3(0.0, 3.0, 21.4), Vector3(0.0, 2.75, 9.0), 40.0]
const NEAR := [Vector3(0.0, 3.2, 18.4), Vector3(0.0, 3.0, 9.0), 40.0]
const IN_ROW := 5
const SIZE := 0.49
const LEAN := 0.10                     # how the pages lean to each other (tools/blender/village/sweets.py: gold_book)

var _garden_stage: Control
var _garden: Node3D
var _hero: Node3D
var _letters: Array[Node3D] = []
var _flies: Array[Node3D] = []
var _trail: Control
var _lines: Array = []                 # [from, to, how far] of the light


class Trail extends Control:
	var scene: Object
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		scene.call("_draw_trail", self)


func _build() -> void:
	_garden_stage = _stage()
	Garden.bare = Rect2(-6.4, 7.0, 12.8, 9.0)
	_garden = Garden.build(_garden_stage, false, true)
	Garden.bare = Rect2()
	_garden.call("golden")
	var book := _garden.call("put", "gold_book", BOOK, 0.98, 0.0, _garden) as Node3D
	book.rotation.x = -0.10
	Garden.bright(book, 0.97)
	_hero = _garden.call("add_hero", Vector3(-4.55, 0.0, 11.2), 0.8, 1.30)
	_garden_stage.call("add_doel", Vector3(3.9, 0.0, 12.4), 2.1, 2.75)
	var all: Array = ListenManager.get_all_letters().duplicate()
	all.insert(all.size() - 1, ListenManager.HAMZA)   # (as the printed Qaida has it: before ya)
	for i in all.size():
		var on := Node3D.new()
		var glyph := Letters3D.letter(str((all[i] as Dictionary)["letter"]), Vector2.ONE)   # (all in one size, as in a book)
		glyph.scale = Vector3(SIZE, SIZE, 0.45)
		glyph.position = -glyph.mesh.get_aabb().get_center() * glyph.scale
		on.add_child(glyph)
		on.transform = _seat_of(i)
		on.set_meta("id", str((all[i] as Dictionary)["id"]))
		on.visible = false
		_garden.add_child(on)
		_letters.append(on)


## Fifteen on the right page, fourteen on the left; five in a row, from the right.
func _seat_of(i: int) -> Transform3D:
	var right := i < 15
	var k := i if right else i - 15
	var row := k / IN_ROW
	var rest := 14 - row * IN_ROW if not right else IN_ROW
	var x := 3.02 - 0.63 * (k % IN_ROW) - (0.315 if not right and rest < IN_ROW else 0.0)   # from the inner edge to the outer
	var page := Transform3D(Basis(Vector3.UP, -LEAN if right else LEAN), Vector3.ZERO)
	var at := Vector3(x if right else x - 3.46, 1.22 - 1.24 * row, 0.12)
	var tilt := Transform3D(Basis(Vector3.RIGHT, -0.10), BOOK)
	return tilt * page * Transform3D(Basis(), at)


func _more() -> void:
	_trail = Trail.new()
	_trail.set("scene", self)
	_trail.size = KidUI.BASE_SIZE
	_trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_trail)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1330, 800))
	_doel.set("bubble_offset", Vector2(-330, -130))
	_look(_garden_stage, FAR, NEAR, 5.0)
	await _wait(0.6)
	_doel.call("say", "m29_1", "", 4.6)
	await _wait(1.6)
	for i in 2:
		_fly_in(i, 0.9)
		await _wait(1.0)
	await _heard(1.0)
	for i in 2:
		if _over:
			return
		ListenManager.play_letter_sound(str(_letters[i].get_meta("id")))
		_beat(_letters[i])
		await _wait(1.1)
	for i in range(2, _letters.size()):
		if _over:
			return
		_fly_in(i, 0.6)
		if i % 5 == 4:
			AudioManager.play_coin_sound()
		await _wait(0.16)
	await _wait(0.9)
	if _over:
		return
	_garden_stage.call("act", _hero, "Celebrate", 2.4)
	for k in 6:
		_garden.call("sparkle", BOOK + Vector3(-3.0 + 1.2 * k, 2.2, 0.6), 14)
	_medal()
	await _say("m29_2", 6.0)
	if _over:
		return
	await _light()
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(300, 110), 58, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(650, 770)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _fly_in(i: int, seconds: float) -> void:
	var one := _letters[i]
	var to := one.transform
	var from := Transform3D(Basis().scaled(Vector3.ONE * 0.3), Vector3(6.5 if i % 2 == 0 else -6.5, 5.6 + 0.6 * sin(i * 1.7), 12.5))
	one.transform = from
	one.visible = true
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		one.transform = from.interpolate_with(to, f)
		one.position.y += 0.7 * sin(PI * f), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fly.tween_callback(func() -> void: _garden.call("sparkle", to.origin + Vector3(0.0, 0.0, 0.15), 5))


func _beat(one: Node3D) -> void:
	var rest := one.scale
	var beat := create_tween()
	beat.tween_property(one, "scale", rest * 1.35, 0.18)
	beat.tween_property(one, "scale", rest, 0.3)


## 29/29: all of them met.
func _medal() -> void:
	var card := Control.new()
	card.size = Vector2(330, 392)
	card.position = Vector2(635, 214)
	card.pivot_offset = card.size * 0.5
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.name = "Medal29"
	card.add_child(Kit.pic("disc_gold", Vector2(330, 330), Vector2.ZERO))
	var number := Kit.label("২৯/২৯", 84, Color("6B3F0A"), Color(1, 0.95, 0.7, 0.7))
	number.position = Vector2(0, 98)
	number.size = Vector2(330, 120)
	card.add_child(number)
	var ribbon := Kit.ribbon("সব হরফের সঙ্গে পরিচয়", 620, 46)
	ribbon.position = Vector2(-145, 292)
	card.add_child(ribbon)
	_root.add_child(card)
	_root.move_child(card, _doel.get_index())
	AudioManager.play_coin_sound()
	KidUI.pop_in(card)
	var away := create_tween()
	away.tween_interval(6.4)
	away.tween_property(card, "scale", Vector2.ONE * 0.62, 0.6).set_trans(Tween.TRANS_SINE)
	away.parallel().tween_property(card, "position", Vector2(110, 520), 0.6).set_trans(Tween.TRANS_SINE)


## Beside the book one firefly draws a short line, another a long one.
func _light() -> void:
	_doel.call("say", "m29_3", "", 6.0)
	await _wait(0.8)
	_lines = [[Vector2(1000, 150), Vector2(840, 150), 0.0], [Vector2(1000, 214), Vector2(420, 214), 0.0]]   # (from the right, as one reads)
	for k in 2:
		var line: Array = _lines[k]
		var long := (line[0] as Vector2).distance_to(line[1])
		var draw := create_tween()
		draw.tween_method(func(f: float) -> void: line[2] = f, 0.0, 1.0, long / 230.0)
		await draw.finished
		if _over:
			return
		await _wait(0.3)
	await _heard(0.6)


func _draw_trail(ci: Control) -> void:
	for line: Array in _lines:
		if float(line[2]) <= 0.0:
			continue
		var from: Vector2 = line[0]
		var at := from.lerp(line[1], line[2])
		for k in 3:
			ci.draw_line(from, at, Color(1.0, 0.86, 0.36, [0.16, 0.38, 1.0][k]), [30.0, 16.0, 6.0][k], true)
		var glow := 0.75 + 0.25 * sin(_t * 9.0)
		for k in 3:
			ci.draw_circle(at, [34.0, 20.0, 9.0][k] * glow, Color(1.0, 0.94, 0.55, [0.20, 0.45, 1.0][k]), true, -1.0, true)
