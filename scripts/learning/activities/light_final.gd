extends "res://scripts/learning/activities/fair_lamps.gd"
## আলোর মহড়া (level 1.21) - the check of the whole stage, in the evening at the gate of the fair: twelve lanterns, twelve
## questions, each letter once. Heard (3) and seen (1); dots (2), with or without (1), the pull of a name (1); then the three
## letters this child finds hardest and one more by its shape. A lantern burns when its question is done, whether or not the
## first touch was right; `missed` keeps what was not. After the fourth the stalls light up, with the last one the great wheel.
## Nobody helps, nothing is timed, and whoever stops half-way goes on at the same lantern (Journey.keep_place).

const Journey = preload("res://scripts/learning/journey.gd")
const Detective = preload("res://scripts/learning/activities/letter_detective.gd")
const Page = preload("res://scripts/learning/activities/qaida_page.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const MANY := 12
const SAG := 0.75
const KEPT := "lights"                 # its place in MissionSession.results
## The part of the fair (Fair.LAMPS) that lights up with a lantern.
const PARTS := {4: 0, 5: 2, 6: 3, 8: 5, 10: 1, 12: 4}
const COLORS: Array[Color] = [Color(1.0, 0.72, 0.30), Color(1.0, 0.46, 0.36), Color(0.52, 0.90, 0.66), Color(0.55, 0.80, 1.0)]

var missed: Array = []                 # the letters whose first touch was wrong
var _plan: Array = []                  # [kind, line, the right letter, the others]
var _lanterns: Array[Dictionary] = []  # {node, glow}
var _target: Node3D


func _ready() -> void:
	assessment = true
	super._ready()
	game_title = "আলোর মহড়া"
	rounds_total = MANY
	var kept: Dictionary = MissionSession.results.get(KEPT, {})
	if (kept.get("plan", []) as Array).size() == MANY:
		_plan = kept["plan"]
		missed = (kept["missed"] as Array).duplicate()
		_round = clampi(int(kept["done"]), 0, MANY - 1)
	else:
		_plan = plan(_pool)
	for k in _round:
		_burn(k, 0.01)


## Twelve questions, no letter asked twice, in each kind the letters that this child knows least.
static func plan(pool: Array) -> Array:
	var all := pool.duplicate()
	all.shuffle()
	all.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	var hard: Array = all.slice(0, 3)
	var used: Array = hard.duplicate()
	var take := func(fits: Callable) -> String:
		for id: String in all:
			if not used.has(id) and fits.call(id):
				used.append(id)
				return id
		return ""
	var any := func(_id: String) -> bool: return true
	var ask := func(kind: String, id: String, line: String = "", fits: Callable = Callable()) -> Array:
		var out: Array = [kind, line, id]
		for other: String in Mastery.confusable(id) + _shuffled(all):
			if out.size() < 5 and all.has(other) and not out.has(other) and (not fits.is_valid() or not fits.call(other)):
				out.append(other)
		return out
	var kinds: Array = ["1a", "1b", "2a", "2b", "3a"]
	kinds.shuffle()
	var dots: Array = []                   # (these are taken first: some have but one or two letters)
	for kind: String in kinds:
		var fits := func(id: String) -> bool: return str(Detective.MARKS.get(id, "none")) == kind
		var id: String = take.call(fits) if dots.size() < 2 else ""
		if not id.is_empty():
			dots.append(ask.call("dots", id, "check_" + kind, fits))
	var pull: int = randi_range(1, 2)      # (without any pull there are only two letters: they would come every time)
	var pulls := func(id: String) -> bool: return Page._pull_of(id) == pull
	var with := randf() < 0.5
	var dotted := func(id: String) -> bool: return (str(Detective.MARKS.get(id, "none")) != "none") == with
	dots.append(ask.call("dots", take.call(dotted), "check_dots" if with else "check_bare", dotted))
	dots.append(ask.call("tan", take.call(pulls), ["check_tan_none", "check_tan_little", "check_tan_long"][pull], pulls))
	var out: Array = [ask.call("hear", take.call(any)), ask.call("look", take.call(any)), ask.call("hear", take.call(any)), ask.call("hear", take.call(any))]
	out.append_array(dots)
	out.append_array([ask.call("hear", hard[2]), ask.call("look", take.call(any)), ask.call("hear", hard[1]), ask.call("hear", hard[0])])
	return out


func _make_place() -> void:
	super._make_place()
	for side: float in [-1.0, 1.0]:         # two strings of six, left and right of what is said above
		Kite.draw_string(Kite.string(place), _rope(side, 0.0), _rope(side, 1.0), VIEW[0], SAG, 0.02)
	for k in MANY:
		var at := _rope(-1.0 if k % 2 == 0 else 1.0, 0.09 + 0.164 * (k / 2))
		var node: Node3D = place.call("put", "feast_lantern", at - Vector3(0.0, 0.76, 0.0), 0.52, 0.3 * k, place)
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lanterns.append({"node": node, "glow": place.call("add_glow", at - Vector3(0.0, 0.42, -0.25), Vector2(1.7, 1.7), Color(COLORS[k % 4], 0.42), false, null, 0.0)})


## The string of lanterns on one side: 0 its outer end, 1 its inner one.
static func _rope(side: float, f: float) -> Vector3:
	return Vector3(side * lerpf(6.9, 2.2, f), lerpf(4.75, 5.35, f) - (SAG * sin(PI * f) if f > 0.0 and f < 1.0 else 0.0), 0.6)


func _burn(k: int, seconds: float = 0.6) -> void:
	var one := _lanterns[k]
	var glass := ((one["node"] as MeshInstance3D).material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = COLORS[k % 4].lerp(Color.WHITE, 0.25)
	(one["node"] as MeshInstance3D).material_override = glass
	var look := (one["glow"] as MeshInstance3D).material_override as ShaderMaterial
	create_tween().tween_method(func(s: float) -> void: look.set_shader_parameter("strong", s), 0.0, 1.0, seconds)
	if PARTS.has(k + 1):
		place.call("light_up", PARTS[k + 1], seconds)


func _make_question(_count: int) -> Dictionary:
	var ask: Array = _plan[_round - 1]
	skill = Mastery.SKILL_AUDIO if ask[0] == "hear" else Mastery.SKILL_VISUAL
	_dot_ask = [ask[1]] if ask[0] in ["dots", "tan"] else []
	var those: Array = ask.slice(2, 5)
	those.shuffle()
	return {"correct": str(ask[2]), "choices": those}


func _kind() -> String:
	return str(_plan[_round - 1][0]) if _round > 0 and _round <= _plan.size() else "hear"


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	if _target:
		_go({"node": _target})
		_target = null
	if _kind() == "look":                  # the shape to look for hangs over the others
		_target = Letters3D.sign(stage, letter_text(str(question["correct"])), 1.0)
		_target.position = Vector3(0.0, 2.88, 1.5)
		place.add_child(_target)
		place.call("bright", _target, 0.96)
	_retask({"hear": "শুনে হরফ ছোঁও", "look": "এমনটা আর কোথায়?", "dots": "নুকতা দেখে ছোঁও", "tan": "টান বুঝে ছোঁও"}[_kind()])
	_again.call("mute", _kind() == "look")
	if _round == 5:
		_doel.call("say", "lf_shops", "", 3.0)


func _say_current() -> void:
	if _kind() == "look":
		_name_hint.visible = false
		return
	super._say_current()


func _miss_line() -> String:
	return "try_again_2" if _kind() != "hear" else super._miss_line()


## (Whoever touches before the name can have been heard has not answered yet.)
func _too_early() -> bool:
	return super._too_early() or (_kind() == "hear" and _clock - _sound_at < QUICK_TAP)


func _answer(letter_id: String) -> bool:
	var right := super._answer(letter_id)
	var asked := str(_current.get("correct", ""))
	if not right and not _round_locked and not missed.has(asked):
		missed.append(asked)
		_keep(_round - 1)
	return right


func _good(_i: int) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	_burn(_round - 1)
	place.call("sparkle", (_lanterns[_round - 1]["node"] as Node3D).position + Vector3(0.0, 0.4, 0.2), 16)
	_keep(_round)
	if _round == MANY:
		_doel.call("say", "lf_done", "", 4.0)
	get_tree().create_timer(4.8 if _round == MANY else 1.8).timeout.connect(_round_done)


## So many lanterns burn: this stays when the game is closed now.
func _keep(done: int) -> void:
	if not MissionSession.is_active() or not MissionSession.active.has("steps"):
		return
	MissionSession.results[KEPT] = {"plan": _plan, "missed": missed.duplicate(), "done": done}
	Journey.keep_place(str(MissionSession.active["id"]), MissionSession.step, MissionSession.results)


## The letters to be looked at once more. (The pull of a name is no matter of its shape.)
func to_see_again() -> Array:
	return missed.filter(func(id: String) -> bool: return _plan.all(func(ask: Array) -> bool: return ask[2] != id or ask[0] != "tan"))


func _finish() -> void:
	MissionSession.results.erase(KEPT)
	_mistakes = missed.size()              # (also those from before it was closed)
	super._finish()
