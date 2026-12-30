extends "res://scripts/learning/town/shape_game.gd"
## কালির রহস্য - the scribe's ink has run over his sheet. The child wipes it away with a cloth, a shape comes out, and it finds whose it is, and
## then into which room it belongs. Everything is uncovered before anything is asked: no guessing at a dot that cannot be seen.

const Table = preload("res://scripts/learning/town/shape_table.gd")
const PAPER := preload("res://assets/premium/ui/play/T_PaperBed.webp")
const RAG := preload("res://assets/premium/ui/play/T_TownRag.webp")
const POT := preload("res://assets/premium/ui/play/T_TownInkpot.webp")
const PAPER_AT := Rect2(330, 232, 1000, 652)
const INK_AT := Rect2(410, 254, 840, 400)
const CELLS := Vector2i(105, 50)
## Wet ink: a dark pool with a ragged rim that shines at one side; `wiped` is where the cloth has been.
const INK_SHADER := """
shader_type canvas_item;
uniform sampler2D wiped : filter_linear, repeat_disable;
uniform float seed = 0.0;
uniform float gone = 0.0;
// 0 just spilt .. 1 the whole pool
uniform float grown = 1.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float pool(vec2 uv) {
	uv = (uv - vec2(0.80, 0.30)) / max(grown, 0.02) + vec2(0.80, 0.30);      // (it runs out from where the pot fell)
	vec2 p = (uv - 0.5) * vec2(2.1, 1.0);
	float a = atan(p.y * 2.0, p.x);
	float rim = 0.40 + 0.055 * sin(a * 5.0 + seed) + 0.035 * sin(a * 11.0 + seed * 2.3) + 0.03 * noise(vec2(a * 6.0, seed));
	float d = rim - length(p * vec2(0.46, 1.0));
	for (int i = 0; i < 7; i++) {          // drops that sprang away
		float k = float(i) + seed;
		vec2 at = vec2(cos(k * 2.4), sin(k * 2.4) * 0.92) * (0.44 + 0.05 * hash(vec2(k, 3.0)));
		d = max(d, 0.014 + 0.026 * hash(vec2(k, 1.0)) - length((uv - 0.5 - at * vec2(1.0, 1.0)) * vec2(2.1, 1.0)));
	}
	return d;
}
void fragment() {
	float d = pool(UV);
	float smear = (noise(UV * vec2(9.0, 70.0)) - 0.5) + (noise(UV * vec2(46.0, 22.0)) - 0.5) * 0.7;      // threads of the cloth
	vec2 h = vec2(0.012, 0.024);
	float w = (texture(wiped, UV).r * 2.0 + texture(wiped, UV + h).r + texture(wiped, UV - h).r + texture(wiped, UV + vec2(h.x, -h.y)).r + texture(wiped, UV + vec2(-h.x, h.y)).r) / 6.0;
	float left = 1.0 - smoothstep(0.28, 0.72, w + smear * 0.62);
	float cover = smoothstep(0.0, 0.012, d) * left * (1.0 - gone);
	vec2 e = vec2(0.006, 0.012);
	float up = min(pool(UV - vec2(0.0, e.y)), 0.06) - min(pool(UV + vec2(0.0, e.y)), 0.06);
	float side = min(pool(UV - vec2(e.x, 0.0)), 0.06) - min(pool(UV + vec2(e.x, 0.0)), 0.06);
	vec3 ink = mix(vec3(0.045, 0.055, 0.24), vec3(0.075, 0.10, 0.36), noise(UV * vec2(9.0, 5.0) + seed));
	ink += vec3(0.62, 0.70, 0.95) * smoothstep(0.012, 0.030, -up - side * 0.5) * 0.75;
	ink += vec3(0.35, 0.42, 0.75) * smoothstep(0.63, 0.70, noise(UV * vec2(6.0, 16.0) + seed * 1.7)) * smoothstep(0.03, 0.10, d) * 0.35;
	float stain = smoothstep(0.0, 0.012, d) * 0.10 * (1.0 - gone);
	COLOR = vec4(mix(vec3(0.20, 0.22, 0.45), ink, cover), max(cover, stain));
}
"""

## What lies over the sheet, and what takes it off (the dust of 2.15 has its own).
var paper: Texture2D = PAPER
var paper_tint := Color.WHITE
var cloth: Texture2D = RAG
var cloth_size := Vector2(210, 168)
var cover_code: String = INK_SHADER
var wipe_task := "আঙুল ঘষে কালি মোছো"
var wipe_line := "sh_blot"
var most := 5
## Told by the level: when the letter is known, its room is asked for as well.
var ask_room: bool = true
var _leaf: Tile
var _tiles: Array[Tile] = []
var _ink: ColorRect
var _mask: Image
var _mask_look: ImageTexture
var _rag: TextureRect
var _pot: TextureRect
var _soaked := 0.0
var _wet := false                      # there is ink to be wiped
var _plan: Array[String] = []
var _part := "wipe"                    # wipe, who, where
var _last := Vector2.INF


func _ready() -> void:
	game_title = "কালির রহস্য"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	if not just.is_empty():
		_plan.assign(just)
	rounds_total = mini(most, _plan.size())


func _build_board() -> void:
	add_picture(paper, PAPER_AT).modulate = paper_tint
	_ink = ColorRect.new()
	_ink.position = INK_AT.position
	_ink.size = INK_AT.size
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = cover_code
	_mask = Image.create(CELLS.x, CELLS.y, false, Image.FORMAT_L8)
	_mask_look = ImageTexture.create_from_image(_mask)
	look.set_shader_parameter("wiped", _mask_look)
	_ink.material = look
	board.add_child(_ink)
	if cover_code == INK_SHADER:
		_pot = add_picture(POT, Rect2(1130, 250, 150, 174))
		_pot.pivot_offset = Vector2(75, 160)
	_rag = add_picture(cloth, Rect2(Vector2(1090, 868.0 - cloth_size.y), cloth_size))
	if _pot:                               # the cloth takes the ink: the more is wiped, the more spots it has
		_rag.draw.connect(func() -> void:
			for k in int(_soaked * 11.0):
				var at := _rag.size * 0.5 + Vector2.from_angle(k * 2.4) * (12.0 + 5.2 * k) * Vector2(1.0, 0.72)
				_rag.draw_circle(at, 15.0 + 9.0 * absf(sin(k * 1.9)), Color(0.08, 0.10, 0.38, 0.55)))


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": letters}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_leaf):
		_leaf.queue_free()
	_busy = false
	_part = "wipe"
	_retask(wipe_task)
	_leaf = Tile.new().setup(PAPER, Vector2(10, 10))
	_leaf.picture.visible = false
	_leaf.size = Vector2(430, 300)
	_leaf.pivot_offset = _leaf.size * 0.5
	_leaf.put(INK_AT.get_center())
	_leaf.still = true
	_leaf.item = str(question["correct"])
	_leaf.letter = make_letter(letter_text(_leaf.item), _leaf.size * 0.5, _leaf.size * Vector2(0.80, 0.72), Kit.INK)
	_leaf.add_child(_leaf.letter)
	board.add_child(_leaf)
	_mask.fill(Color.BLACK)
	_mask_look.update(_mask)
	(_ink.material as ShaderMaterial).set_shader_parameter("seed", float(_round) * 3.7)
	(_ink.material as ShaderMaterial).set_shader_parameter("gone", 0.0)
	_ink.visible = true
	_ink.move_to_front()
	_rag.visible = true
	_rag.position = Vector2(1090, 700)
	_rag.move_to_front()
	_wet = true
	_last = Vector2.INF
	if _pot:
		# The pot tips over and the ink runs over the sheet.
		_soaked = 0.0
		_rag.queue_redraw()
		_pot.visible = true
		_pot.rotation = 0.0
		var spill := create_tween()
		spill.tween_property(_pot, "rotation", -1.45, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		spill.tween_method(func(f: float) -> void: (_ink.material as ShaderMaterial).set_shader_parameter("grown", f), 0.02, 1.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		(_ink.material as ShaderMaterial).set_shader_parameter("grown", 0.0)


func _ask_again() -> void:
	match _part:
		"wipe": ask(wipe_line, "", 3.0)
		"who": ask("sh_whose", "", 2.4)
		"where": ask("sh_ask_where", "", 2.4)


func _input(event: InputEvent) -> void:
	if not _wet or _busy:
		return
	if event is InputEventMouseButton and not (event as InputEventMouseButton).pressed:
		_last = Vector2.INF
		return
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT or event is InputEventMouseButton:
		_wipe(board.get_global_transform().affine_inverse() * (event as InputEventMouse).position)


## The cloth goes from where it was to `at` and takes the ink along.
func _wipe(at: Vector2) -> void:
	if not INK_AT.grow(70.0).has_point(at):
		return
	_rag.position = at - _rag.size * 0.5
	var from := at if _last == Vector2.INF else _last
	_last = at
	var steps := maxi(1, int(from.distance_to(at) / 30.0))
	var per := Vector2(CELLS) / INK_AT.size
	for k in steps:
		var mid := (from.lerp(at, float(k + 1) / steps) - INK_AT.position) * per
		var r := 82.0 * per.x
		for y in range(maxi(0, int(mid.y - r)), mini(CELLS.y, int(mid.y + r) + 1)):
			for x in range(maxi(0, int(mid.x - r)), mini(CELLS.x, int(mid.x + r) + 1)):
				if Vector2(x + 0.5, y + 0.5).distance_to(mid) < r:
					_mask.set_pixel(x, y, Color.WHITE)
	_mask_look.update(_mask)
	if _pot:
		_soaked = _clean()
		_rag.queue_redraw()
	if _clean() > 0.80:
		_wet = false
		_uncovered()


## How much of the middle (where the letter lies) is wiped.
func _clean() -> float:
	var n := 0
	var all := 0
	for y in range(7, CELLS.y - 7, 2):
		for x in range(26, CELLS.x - 26, 2):
			all += 1
			n += int(_mask.get_pixel(x, y).r > 0.5)
	return float(n) / all


func _uncovered() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	create_tween().tween_method(func(f: float) -> void: (_ink.material as ShaderMaterial).set_shader_parameter("gone", f), 0.0, 1.0, 0.5)
	create_tween().tween_property(_rag, "position", Vector2(1090, 700), 0.4).set_trans(Tween.TRANS_SINE)
	_leaf.hop()
	_part = "who"
	_retask("এটা কার চেহারা?")
	var letter := ListenManager.base_id(str(_current["correct"]))
	var names: Array[String] = [letter]
	var beside: Array = letters + others
	if not just.is_empty():                # (the little adventure: those it is taken for stand beside it, not always the same four)
		beside.shuffle()
		for family: Array in Table.FAMILIES:
			if family.has(letter):
				beside = family.filter(func(one: String) -> bool: return not Mastery.met_shape(one).is_empty()).slice(0, 3) + beside
	for other: String in beside:
		var base := ListenManager.base_id(other)
		if names.size() < (4 if graded() else [2, 3, 4, 4, 4][_help]) and not names.has(base):
			names.append(base)
	_few = names.size() < 3
	names.shuffle()
	_rag.visible = false
	if _pot:
		create_tween().tween_property(_pot, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in names.size():
		var tile := new_tile(names[i], Vector2(MID + (i - (names.size() - 1) * 0.5) * 206.0, 766.0), 168.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_round_started = _clock
	_ask_again()


func _pick(tile: Tile) -> void:
	if _busy or _round_locked or _part != "who":
		return
	var item := str(_current["correct"])
	if tile.item != ListenManager.base_id(item):
		mark(item, false, tile.item, "name")
		tile.shake()
		name_it(tile.item)
		_doel.call("say", dots_line(), "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true, "", "name")
	name_it(item)
	tile.hop()
	_busy = true
	_doel.call("hide_help")
	var on := create_tween()
	on.tween_interval(1.2)
	on.tween_callback(_ask_where if ask_room and ListenManager.is_connector(item) else _well_done)


func _ask_where() -> void:
	_part = "where"
	_few = false
	_busy = false
	_round_misses = 0
	_round_started = _clock
	clear(_tiles)
	_retask("এটা কোন ঘরে বসে?")
	for i in 3:
		var form: String = FORMS[i + 1]
		var room := new_room(form, Vector2(MID + 230.0 - 230.0 * i, 652.0), Vector2(136, 160))
		(room.get_node("Name") as Label).add_theme_font_size_override("font_size", 30)
		room.item = form
		room.pressed.connect(_place.bind(room))
		_tiles.append(room)
	_ask_again()


func _place(room: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if room.item != ListenManager.form_of(item).get_slice("_", 0):
		mark(item, false, "", "place")
		room.shake()
		_doel.call("say", "sh_look_arm", "", 2.8)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true, "", "place")
	letter_on(room, item)
	room.hop()
	_well_done()


func _well_done() -> void:
	_round_locked = true
	_doel.call("hide_help")
	joy(_leaf.middle())
	var on := create_tween()
	on.tween_interval(1.6)
	on.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == (ListenManager.base_id(item) if _part == "who" else ListenManager.form_of(item).get_slice("_", 0)):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _part == "wipe":                # (to and fro, row under row, where it is not clean yet)
		if not _wet:
			return ["", Vector2.ZERO, Vector2.ZERO]
		for y: float in [90.0, 200.0, 310.0]:
			var cell := Vector2i(Vector2(420.0, y) * Vector2(CELLS) / INK_AT.size)
			if _mask.get_pixelv(cell).r < 0.5:
				return ["drag", INK_AT.position + Vector2(170, y), INK_AT.position + Vector2(690, y)]
		return ["drag", INK_AT.position + Vector2(420, 40), INK_AT.position + Vector2(420, 370)]
	var tile := _choice_control(str(_current["correct"])) as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]


## The hand rubs to and fro.
func _first_stroke() -> PackedVector2Array:
	if not _wet or _busy:
		return PackedVector2Array()
	var c := INK_AT.get_center()
	return PackedVector2Array([c + Vector2(-230, -70), c + Vector2(230, -40), c + Vector2(-230, 20), c + Vector2(230, 60)])
