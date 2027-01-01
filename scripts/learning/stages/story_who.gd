extends "res://scripts/learning/stages/story_book.gd"
## StoryWho - who Sulaiman (alaihis salam) was (level 1.1): Surah an-Naml, ayat 15-16. The imam opens the
## great book; the eye goes in, over a wide quiet land in the morning: hills, palms, a spring, birds on
## their way. Nobody is in it, and no palace: a child would take it for his. Then one question; its two
## answers are said aloud, one after the other, for a child that cannot read.

const LAND := {"far": [Vector3(0.0, 5.2, 17.0), Vector3(0.0, 3.4, -10.0), 42.0], "palms": [Vector3(-3.2, 3.0, 11.0), Vector3(-1.0, 2.6, -8.0), 40.0],
	"water": [Vector3(2.0, 2.4, 9.0), Vector3(3.4, 1.6, -6.0), 40.0], "sky": [Vector3(1.0, 2.6, 11.0), Vector3(0.6, 5.4, -10.0), 44.0]}
## [line, seconds, from, to]: the first is told in the maktab, the others over the land.
var tale: Array = [["who_1", 5.4], ["who_2", 6.0, "far", "palms"], ["who_3", 7.0, "palms", "sky"]]
var views: Dictionary = LAND
var begins: String = "who_go"          # what Doel says first
var flocks: int = 1
const WHO := [["ask11_1", [-1, "দাউদ (আ.)", true, "who_dawud"], [-1, "নূহ (আ.)", false, "who_nuh"]]]


func _build() -> void:
	if questions == QUESTIONS:
		questions = WHO
	_valley_stage = _stage()
	_land(_valley_stage)
	_first_place()


## Where the story is begun: the maktab, with the great book.
func _first_place() -> void:
	_maktab = _stage()
	MaktabStage.build(_maktab, true)
	_maktab.call("join_still")
	_room = MaktabStage.of(_maktab)
	_room.call("settle")
	_room.call("seat_doel")
	_lay_the_book()


func _land(stage: Control) -> void:
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("D9BE86"))
	for one: Array in [["blue_hill", -30.0, -88.0, 1.0], ["blue_hill", 6.0, -96.0, 1.25], ["blue_hill", 44.0, -84.0, 0.9], ["blue_hill", 25.0, -92.0, 0.7]]:
		var hill := stage.call("add_nature", one[0], Vector3(one[1], -1.0, one[2]), one[3], -PI * 0.5) as MeshInstance3D
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for one: Array in [["coconut", -6.0, -3.6, 1.15], ["coconut_b", -4.3, -5.4, 1.3], ["taal", 6.6, -7.6, 1.15], ["coconut", 8.2, -5.2, 1.0], ["coconut_b", 1.0, -13.0, 1.2], ["bush", -7.4, -2.4, 0.9], ["bush", 5.4, -3.6, 0.8],
			["rock_a", 0.9, -2.6, 0.8], ["rock_b", 5.9, -1.8, 0.8], ["rock_c", -3.4, -1.4, 0.7], ["grass_a", 1.5, -1.6, 1.0], ["grass_b", 5.0, -2.2, 1.0], ["grass_a", -4.6, -1.0, 0.9], ["reed", 1.1, -4.6, 0.8]]:
		stage.call("add_nature", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1] * 1.7)
	stage.call("add_water", Vector3(3.3, 0.03, -3.6), Vector2(3.6, 2.4), true)
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	var birds := Animals.new()
	stage.world.add_child(birds)
	var way: Array[Vector3] = [Vector3(-16, 6.2, -14), Vector3(-6, 5.4, -10), Vector3(4, 5.8, -9), Vector3(15, 6.8, -13), Vector3(24, 7.6, -24), Vector3(0, 8.6, -34), Vector3(-26, 7.4, -26)]
	for k in 7 * flocks:   # a flock on its way: one ahead, the others in two lines behind
		var side := (1 if k % 2 == 0 else -1) * ceili((k % 7) / 2.0)
		var herd := k / 7
		birds.call("add", ["egret", "seagull", "sparrow"][herd], way[0], "soar", {"size": [1.5, 1.3, 2.4][herd], "path": way, "pace": 2.6 + 0.3 * herd, "along": 14.0 - 7.0 * herd, "aside": Vector3(1.15 * side, 0.12 * absi(side) - 1.1 * herd, -1.0 * absi(side))})
	birds.call("ready_up")


func _process(delta: float) -> void:
	super._process(delta)
	if _reads >= 0 and _reads < _cards.size():
		var card: Button = _cards[_reads]["button"]
		card.scale = Vector2.ONE * (1.0 + 0.05 * absf(sin(_t * 5.0)))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(300, 560))
	_doel.set("bubble_offset", Vector2(-60, -300))
	_look(_valley_stage, views["far"], views["far"], 0.01)
	await _lead_in()
	if _over:
		return
	for part: Array in tale.slice(1):
		_look(_valley_stage, views[part[2]], views[part[3]], float(part[1]) + 0.5)
		_told(str(part[0]))
		await _tell(str(part[4]) if part.size() > 4 else "ইমাম", part[0], part[1])
		if _over:
			return
	await _wait(0.6)
	_hush_teller()
	_look(_valley_stage, views["sky"], views["water"], 1.4)
	await _wait(0.8)
	_doel.call("set_home", Vector2(170, 700))   # (her words stand beside the cards)
	_doel.set("bubble_offset", Vector2(-140, -120))
	_doel.call("set_bubble_width", 330.0)
	if not questions.is_empty() and questions[0].size() > 3:   # (three cards fill the width: her words go under them)
		_doel.call("set_home", Vector2(560, 930))
		_doel.call("set_bubble_width", 620.0)
	for i in questions.size():
		if not _over:
			await _ask(i)
	await _till_quiet()                      # (the last praise is heard)
	if not _over:
		_end(finished)


## From where the story is begun into the land it is about.
func _lead_in() -> void:
	_look(_maktab, [Vector3(1.8, 2.6, 9.0), Vector3(1.6, 1.5, 2.4), 42.0], NEAR, 3.0)
	await _wait(0.8)
	await _say(begins, 3.4)
	_room.call("show_card", 0.0)
	await _tell("ইমাম", tale[0][0], tale[0][1])
	_hush_teller()
	_look(_maktab, NEAR, OVER, 1.6)
	await _wait(1.0)
	_room.call("rest_card")
	_doel.call("say", "story14_open", "", 3.4)
	await _wait_for_touch()
	if _over:
		return
	_doel.call("hush")
	_look(_maktab, OVER, INTO, 1.7)
	await _wait(1.1)
	await _change(_maktab, _valley_stage, Color("f6ecd0"))


## A line is being told: what happens in the land with it.
func _told(_line: String) -> void:
	pass


var _reads: int = -1                   # the answer that is being said


## The question, then both answers aloud; whoever knows it already may touch at once.
func _ask(number: int) -> void:
	_read_out(number)
	await super._ask(number)
	_reads = -1


func _read_out(number: int) -> void:
	await _wait(0.4)
	await _heard(1.0)
	for i in _cards.size():
		if _over or not _asking or _misses > 0:
			_reads = -1
			return
		_reads = i
		VoiceLines.play(str(_cards[i]["say"]))
		await _heard(1.3)
		if i < _cards.size():
			(_cards[i]["button"] as Button).scale = Vector2.ONE
	_reads = -1
