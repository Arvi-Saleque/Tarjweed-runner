extends Control
## The library of murakkab games by the eye, apart from the levels (docs/MURAKKAB-GAME-LIBRARY.md): ten games to be tried. Nothing here writes into the child's notes or stars.
## Open scenes/previews/murakkab_gallery.tscn. For tests and films: MK_LOOK=join (one of GAMES) opens one at once, MK_ROUNDS=4.

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const DIR := "res://scripts/learning/murakkab/"
## name -> [title, script, island, letters from .. to]
const GAMES := {
	"join": ["আলাদা থেকে জোড়া", "mk_see", "coral", 2, 3], "rows": ["জোড়া থেকে আলাদা", "mk_see", "bamboo", 3, 5], "which": ["রঙিন হরফ", "mk_see", "falls", 2, 4], "find": ["হরফ খুঁজি", "mk_see", "glow", 3, 5],
	"cards": ["জোড়া মেলাই", "mk_cards", "cloud", 2, 3], "wrong": ["ভুল হরফ ধরি", "mk_see", "gears", 3, 4], "shop": ["জোড়ার কারখানা", "mk_shop", "invent", 2, 4], "form": ["শুরু, মাঝে, শেষে", "mk_see", "sails", 3, 4],
	"gap": ["হারানো হরফ", "mk_see", "coral", 3, 5], "run": ["দেখে দৌড়", "run", "", 2, 3]}

var _page: Control
var _game: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var wish := OS.get_environment("MK_LOOK")
	if wish.is_empty():
		_show_page()
	else:
		play(wish)


func _show_page() -> void:
	_page = KidUI.make_screen(self, Color("DDF0E4"))
	var title := Kit.label("মুরাক্কাব: চোখে দেখে শেখা", 58, Kit.GREEN)
	title.position = Vector2(0, 40)
	title.size = Vector2(1600, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page.add_child(title)
	var i := 0
	for id: String in GAMES:
		var button: Button = Kit.PillButton.new().setup(GAMES[id][0], "green", Vector2(440, 118), 42)
		button.position = Vector2(110 + 470 * (i % 3), 180 + 160 * (i / 3))
		button.pressed.connect(func() -> void:
			_page.queue_free()
			play(id))
		_page.add_child(button)
		i += 1


## The murakkab of one game: a few that fit it, other ones each time.
static func some(id: String, many: int) -> Array:
	var bag: Array = Tools.pool(GAMES[id][3], GAMES[id][4])
	bag.shuffle()
	bag.sort_custom(func(a: String, b: String) -> bool: return Tools.names(a).size() < Tools.names(b).size())      # (short ones first)
	var out: Array = []
	for k in many:
		out.append(bag[(k * bag.size()) / many])
	return out


func play(id: String) -> void:
	var many := int(OS.get_environment("MK_ROUNDS")) if OS.has_environment("MK_ROUNDS") else 6
	if id == "run":
		_run(many)
		return
	var one: Array = GAMES[id]
	_game = load(DIR + str(one[1]) + ".gd").new()
	_game.set("items", some(id, many))
	_game.set("activity_id", "murakkab_" + id)
	_game.set("isle", one[2])
	_game.set("preview", true)
	_game.set("from_these", Tools.pool(GAMES[id][3], GAMES[id][4]))
	if id == "cards" and OS.has_environment("MK_ROUNDS"):
		_game.set("sizes", [4, 6, 8, 10, 12].slice(0, many))
	if id not in ["cards", "shop"]:
		_game.set("look", id)
	_game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for signal_: String in ["closed", "home_requested"]:
		if _game.has_signal(signal_):
			_game.connect(signal_, _back)
	_game.connect("finished", func(_result: Dictionary) -> void: _back())
	add_child(_game)


func _back() -> void:
	if is_instance_valid(_game):
		_game.queue_free()
	_show_page()


## The run of the game itself, with the question for the eye.
func _run(many: int) -> void:
	var words := Tools.for_cards(maxi(4, many), some("run", 24))
	ListenManager.mission_run = {"id": "preview", "title": "দেখে দৌড়", "kind": "bridge", "focus": words, "earlier": [], "eye": true, "eye_pool": Tools.pool(2, 3), "town": "coral",
		"config": {"lanes": 3, "correct_needed": many, "speed": 6.5, "gate_gap": 78.0, "similar_chance": 0.0}}
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 1
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.apply_menu_setup(SaveManager.get_player_name(), GameManager.current_difficulty_id, GameManager.current_player_variant)
	AdventureMode.set_mode(AdventureMode.RUNNER)
	SceneManager.change_scene("res://scenes/game.tscn")
