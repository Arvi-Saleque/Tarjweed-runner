extends "res://scripts/learning/town/shape_game.gd"
## একই পরিবার (2.22) - three trays of one colour, over each a letter, all brothers; on the table their faces in a heap. The child lays every face into the tray of its letter
## (carried, or the face is touched and then the tray). Neither the trays nor the tablets have colours of their own: only looking helps.

const TRAY := preload("res://assets/premium/ui/play/T_TownTray.webp")
const SETS := [["02_ba", "03_ta", "04_tha"], ["05_jim", "06_hha", "07_kha"], ["14_sad", "16_taa", "18_ain"], ["15_dad", "17_zaa", "19_ghain"], ["20_fa", "21_qaf", "24_mim"], ["12_sin", "13_shin", "14_sad"], ["25_nun", "28_ya", "02_ba"], ["22_kaf", "23_lam", "27_ha"]]
const X := [1210.0, 830.0, 450.0]

var _trays: Array[Tile] = []
var _heads: Array[Tile] = []
var _faces: Array[Tile] = []
var _names: Array = []
var _picked: Tile
var _left := 0
var _plan: Array = []


func _ready() -> void:
	game_title = "একই পরিবার"
	super._ready()
	var weak := func(set_: Array) -> float:
		var all := 0.0
		for letter: String in set_:
			for form in ListenManager.real_forms(letter):
				all += Mastery.score(ListenManager.form_item(letter, form))
		return all
	_plan = SETS.filter(func(set_: Array) -> bool: return set_.all(func(l: String) -> bool: return letters.has(l)))
	_plan.shuffle()
	_plan.sort_custom(func(a: Array, b: Array) -> bool: return weak.call(a) < weak.call(b))
	rounds_total = mini(3, _plan.size())


func _under_head() -> bool:
	return true


func _build_board() -> void:
	for i in 3:
		var tray := Tile.new().setup(TRAY, Vector2(356, 190))
		tray.put(Vector2(X[i], 462))
		tray.pressed.connect(_into.bind(i))
		board.add_child(tray)
		_trays.append(tray)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1][0], "choices": []}


func _start_round(_question: Dictionary) -> void:
	clear(_heads)
	clear(_faces)
	_busy = false
	_picked = null
	_names = (_plan[_round - 1] as Array).duplicate()
	_names.shuffle()
	_retask("যার চেহারা, তার থালায় রাখো")
	var items: Array[String] = []
	for i in 3:
		var head := new_tile(_names[i], Vector2(X[i], 302), 128.0)
		head.pressed.connect(func() -> void: name_it(head.item))
		_heads.append(head)
		var forms := ListenManager.real_forms(_names[i])
		forms.shuffle()
		forms.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(ListenManager.form_item(_names[i], a)) < Mastery.score(ListenManager.form_item(_names[i], b)))
		for form in forms.slice(0, 2):
			items.append(ListenManager.form_item(_names[i], form))
	items.shuffle()
	_left = items.size()
	for i in items.size():
		var face := new_tile(items[i], Vector2(1240.0 - 164.0 * i, 742.0), 148.0)
		face.carries = true
		face.pressed.connect(_pick.bind(face))
		face.dropped.connect(func(at: Vector2) -> void:
			for k in 3:
				if Rect2(_trays[k].position, _trays[k].size).grow(30.0).has_point(at):
					_lay(face, k)
					return
			face.go_home())
		face.hop()
		_faces.append(face)


func _ask_again() -> void:
	ask("sh_family", "", 3.6)


func _pick(face: Tile) -> void:
	if _busy or _round_locked or face.still:
		return
	if _picked and is_instance_valid(_picked):
		_picked.glow = 0.0
		_picked.queue_redraw()
	_picked = face
	face.glow = 1.0
	face.queue_redraw()
	face.hop()


func _into(k: int) -> void:
	for face in _faces:                    # (a tray that is touched comes forward: what lies in it stays on top)
		face.move_to_front()
	if _picked and is_instance_valid(_picked) and not _picked.still:
		_lay(_picked, k)


func _lay(face: Tile, k: int) -> void:
	if _busy or _round_locked or face.still:
		return
	var letter := ListenManager.base_id(face.item)
	if letter != _names[k]:
		mark(face.item, false, _names[k], "name")
		face.go_home()
		face.shake()
		name_it(face.item)
		_doel.call("say", "sh_look_dots", "", 2.4)
		return
	_round_missed = false
	mark(face.item, true, "", "name")
	face.still = true
	face.glow = 0.0
	face.queue_redraw()
	_picked = null
	name_it(face.item)
	AudioManager.play_impact()
	var there := _faces.filter(func(one: Tile) -> bool: return one.still and one != face and one.get_meta("tray", -1) == k).size()
	face.set_meta("tray", k)
	var to := Vector2(X[k] + (76.0 if there == 0 else -76.0), 462.0)
	var go := create_tween()
	go.tween_property(face, "position", to - face.size * 0.5, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.parallel().tween_property(face, "scale", Vector2.ONE * 0.92, 0.3)
	if there == 1:                           # both faces of this letter are here: tray, letter and faces rejoice together
		go.tween_callback(func() -> void:
			joy(_trays[k].middle())
			_heads[k].picture.modulate = Color(1.0, 0.94, 0.62)
			var turn := create_tween()
			for tile: Tile in [_heads[k]] + _faces.filter(func(one: Tile) -> bool: return one.get_meta("tray", -1) == k):
				var small := tile.scale
				turn.tween_property(tile, "scale", small * 1.2, 0.12).set_trans(Tween.TRANS_SINE)
				turn.tween_property(tile, "scale", small, 0.14).set_trans(Tween.TRANS_SINE)
			_trays[k].shake())
	_left -= 1
	if _left > 0:
		return
	_round_locked = true
	_doel.call("hide_help")
	var on := create_tween()
	on.tween_interval(0.5)
	on.tween_callback(func() -> void: joy(Vector2(830, 440)))
	on.tween_interval(1.5)
	on.tween_callback(_round_done)


func _choice_control(_item: String) -> Control:
	for face in _faces:
		if is_instance_valid(face) and not face.still:
			return face
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _picked and is_instance_valid(_picked) and not _picked.still:
		return ["tap", _trays[_names.find(ListenManager.base_id(_picked.item))].middle(), Vector2.ZERO]
	var face := _choice_control("") as Tile
	return ["tap", face.middle(), Vector2.ZERO] if face else ["", Vector2.ZERO, Vector2.ZERO]
