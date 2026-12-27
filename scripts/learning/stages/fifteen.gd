extends "res://scripts/learning/stages/scene.gd"
## আমার প্রথম ১৫ হরফ (level 1.9) - a page of letters fills itself, right to left as the book has them; each
## is heard once as it comes. A golden badge at the end. Used again when all are learned.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")

var count: int = 15
var title: String = "আমার প্রথম ১৫ হরফ"
var line: String = "fifteen"
var columns: int = 5
var _canal_stage: Control


func _build() -> void:
	_canal_stage = _stage()
	var canal := Canal.build(_canal_stage)
	canal.dusk(0.05)
	canal.bend()
	var span := Node3D.new()
	span.position = BridgeSpan.AT
	canal.add_child(span)
	BridgeSpan.build(canal, span)


func _play() -> void:
	_doel.call("set_home", Vector2(190, 760))
	_doel.call("set_bubble_width", 350.0)
	_doel.set("bubble_offset", Vector2(-170, -390))
	_look(_canal_stage, [Vector3(-12.2, 3.4, 1.0), Vector3(-1.4, 1.4, -1.6), 42.0], [Vector3(-10.4, 3.0, 2.4), Vector3(-1.4, 1.6, -1.6), 42.0], 20.0)
	var page := Control.new()
	page.size = KidUI.BASE_SIZE
	page.position.x = 150.0   # (at the left Doel speaks)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)
	_root.move_child(page, _doel.get_index())
	var rows := ceili(count / float(columns))
	var more := 130.0 if rows > 5 else 0.0   # (all 29, five in a row as in the book: a taller page)
	page.add_child(Kit.patch("panel", Vector2(1040, 640 + more), Vector2(280, 150 - more * 0.5)))
	var ribbon := Kit.ribbon(title, 820, 66)
	ribbon.position = Vector2(390, 96 - more * 0.5)
	page.add_child(ribbon)
	var cell := Vector2(940.0 / columns, (500.0 + more) / rows)
	var left := count % columns   # (the last row stands in the middle)
	var letters: Array = ListenManager.get_all_letters().duplicate()
	if count > letters.size():
		letters.insert(letters.size() - 1, ListenManager.HAMZA)   # (as the printed Qaida has it: before ya)
	await _wait(0.8)
	for i in count:
		if _over:
			return
		var letter: Dictionary = letters[i]
		var at := Vector2(1270.0 - cell.x * (i % columns + 1), 244.0 - more * 0.5 + cell.y * (i / columns))
		if left > 0 and i >= count - left:
			at.x -= cell.x * 0.5 * (columns - left)
		var card := _tile(cell - Vector2(16, 12))
		var holder := Control.new()
		holder.size = cell - Vector2(16, 12)
		holder.position = at
		holder.pivot_offset = holder.size * 0.5
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(card)
		var glyph := Label.new()
		glyph.text = str(letter["letter"])
		glyph.add_theme_font_override("font", UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font)
		glyph.add_theme_font_size_override("font_size", int(cell.y * (0.56 if more <= 0.0 else 0.62)))
		glyph.add_theme_color_override("font_color", Kit.GREEN)
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.size = holder.size
		holder.add_child(glyph)
		page.add_child(holder)
		KidUI.pop_in(holder)
		ListenManager.play_letter_sound(str(letter["id"]))
		await _wait(0.35 if count <= 15 else 0.1)
		while not _over and is_inside_tree() and ListenManager.is_letter_playing():
			await get_tree().process_frame
		await _wait(0.12 if count <= 15 else 0.0)
	if _over:
		return
	AudioManager.play_coin_sound()
	var medal := Kit.pic("medal", Vector2(190, 226), Vector2(1210, 560))
	page.add_child(medal)
	KidUI.pop_in(medal)
	await _say(line, 4.0)
	if _over:
		return
	var beside := more > 0.0   # (the tall page leaves no room under it)
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(250, 100) if beside else Vector2(320, 110), 48 if beside else 58, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(1338, 782) if beside else Vector2(640, 772)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## A cream box with a golden rim (the drawn card cannot be so low).
func _tile(size_: Vector2) -> Panel:
	var tile := Panel.new()
	tile.size = size_
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := StyleBoxFlat.new()
	look.bg_color = Color("FFFDF3")
	look.border_color = Color("D9BE7C")
	look.set_border_width_all(4)
	look.set_corner_radius_all(16)
	tile.add_theme_stylebox_override("panel", look)
	return tile
