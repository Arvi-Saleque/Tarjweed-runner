extends CanvasLayer
## TesterBar - only for whoever looks through the game (all levels open, "--open": the owner's own link). No child ever sees it.
## "পরেরটা" leaves whatever is on now (a story, a game, a run, the check) and goes to the next part of the level; "◀" to the one before; the number in between opens a list of all parts, any of them with one tap.
## It stands in the level (MissionScreen) and in its run (ListenHud).

const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const NAMES := {"intro": "পরিচয়", "practice": "খেলা", "special": "চ্যালেঞ্জ", "run": "দৌড়", "check": "নিজে নিজে", "celebrate": "তারা"}

## What the games of stage 3 are called (their own titles; they stand on no pill).
const TITLES := {"mk_alone": "আমি নিজেই পড়ি", "mk_ascend": "মেঘের দিকে যাত্রা", "mk_baskets": "ফলের ঝুড়ি", "mk_bridge": "ছোট্ট ক্রেন অপারেটর", "mk_cable": "দড়ির চাকা মেরামত", "mk_canal": "পানির পথ", "mk_check": "নিজে নিজে", "mk_climb": "প্যাঁচানো সিঁড়ি", "mk_clock": "নিজের হাতে ঘড়ি বানাই", "mk_crane": "কাঠ উদ্ধার", "mk_crate": "বাক্সটা ওপরে তুলি", "mk_cross": "সেতুর অভিযান", "mk_crystals": "হারানো আলোর পথ", "mk_deep": "পানির নিচে গোয়েন্দা", "mk_dial": "কম্পাসের চাকা", "mk_differ": "কোন হরফটি বদলেছে?", "mk_discs": "বাঁশের ধাঁধা", "mk_echo": "প্রতিধ্বনির রহস্য", "mk_exam_1": "নিজে নিজে", "mk_exam_2": "নিজে নিজে", "mk_exam_3": "নিজে নিজে", "mk_exam_4": "হাত ধরো বন্ধু", "mk_exam_5": "আমি নিজেই পড়ি", "mk_fault": "ভুল খুঁজে বের করো", "mk_fit": "গিয়ার মেলাও", "mk_gate": "মহাজলকপাট", "mk_gears": "গিয়ারের কারখানা", "mk_groups": "বইয়ের সংকেত", "mk_hands": "কার হাত কে ধরবে?", "mk_hide": "জোনাকির লুকোচুরি", "mk_hoist": "পাল তুলি", "mk_install": "আটটি যন্ত্রাংশ", "mk_key_frame": "তারার চাবি", "mk_key_gems": "তারার চাবি", "mk_key_plan": "তারার চাবি", "mk_key_shaft": "তারার চাবি", "mk_lake": "ছোট্ট মাঝি", "mk_lamps": "আলোর রহস্য", "mk_leaves": "হরফের গোয়েন্দা", "mk_lens": "হরফের গোয়েন্দা", "mk_lift": "বাঁশের লিফট মেরামত", "mk_lock": "গিয়ারের তালা", "mk_make": "হাত ধরো বন্ধু", "mk_maze": "পানির গোলকধাঁধা", "mk_meet": "হরফের বন্ধুত্ব", "mk_memories": "সাতটি স্মৃতি", "mk_mirrors": "আয়নার রহস্য", "mk_mist": "কুয়াশার গোয়েন্দা", "mk_open": "ভেতরে কে আছে?", "mk_open_b": "ভেতরে কে আছে?", "mk_path": "আলোর পথ", "mk_petals": "পাঁচ পাপড়ির ধাঁধা", "mk_plan": "অসম্পূর্ণ নকশা", "mk_planks": "ছোট্ট নির্মাতা", "mk_pull": "চার রঙের দড়ি", "mk_quiz": "নিজে নিজে", "mk_rafts": "ভাসমান বাঁশের ভেলা", "mk_ribbon": "চারটি রঙিন ফিতা", "mk_ride": "ঝুলন্ত কেবিনে যাত্রা", "mk_rings": "চারটি সোনালি চাকা", "mk_ropes": "দড়ির গোলকধাঁধা", "mk_sailing": "আমার নৌকা", "mk_scoops": "চাকার হারানো অংশ", "mk_sew": "ছোট্ট কারিগর", "mk_sky": "মেঘের গাড়িতে অভিযান", "mk_spokes": "তিনটি হারানো অংশ", "mk_stones": "পাথরের গোপন পথ", "mk_store": "কাঠের গুদাম", "mk_teach": "আমি শিখিয়ে দিই", "mk_tight": "দড়ি টানটান করি", "mk_tram": "ট্রলির অভিযান", "mk_tunnel": "গুহার ভেতরে নৌকায়", "mk_wagons": "হরফের ছোট্ট ট্রেন", "mk_way": "কোন পথে যাব?", "mk_whirl": "ঘুরতে থাকা হরফ", "mk_winch": "একসঙ্গে কাজ করি", "mk_wind": "বাতাস কোন দিকে?"}

## Where the level goes on after its run was left by this bar ("": where it always does).
static var wanted: String = ""

var steps: Array = []
var go: Callable                 # (step) -> void
var _root: Control
var _number: Button
var _list: Control


static func allowed() -> bool:
	return Curriculum.stage3_open()


static func put(host: Node, some_steps: Array, to: Callable) -> CanvasLayer:
	if not allowed() or some_steps.is_empty():
		return null
	var bar := new()
	bar.name = "TesterBar"
	bar.steps = some_steps
	bar.go = to
	host.add_child(bar)
	return bar


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var before: Button = Kit.PillButton.new().setup("◀", "blue", Vector2(92, 80), 40)
	before.name = "Before"
	before.pressed.connect(_step.bind(-1))
	_root.add_child(before)
	_number = Kit.PillButton.new().setup("", "blue", Vector2(150, 80), 38)
	_number.name = "Number"
	_number.pressed.connect(_open_list)
	_root.add_child(_number)
	var next: Button = Kit.PillButton.new().setup("পরেরটা", "blue", Vector2(250, 80), 40, "s_arrow", true)
	next.name = "Next"
	next.pressed.connect(_step.bind(1))
	_root.add_child(next)
	_fit()
	get_viewport().size_changed.connect(_fit)


func _fit() -> void:
	var box := get_viewport().get_visible_rect().size
	var k := minf(box.x / KidUI.BASE_SIZE.x, box.y / KidUI.BASE_SIZE.y)
	_root.scale = Vector2.ONE * k
	_root.position = (box - KidUI.BASE_SIZE * k) * 0.5
	var spare: Vector2 = KidUI.room(_root)
	var from := 134.0 if get_parent().has_method("jump") else 262.0       # (in a run the stars and coins stand in the corner)
	(_root.get_node("Before") as Control).position = Vector2(from - spare.x, 26.0 - spare.y)
	_number.position = Vector2(from + 98.0 - spare.x, 26.0 - spare.y)
	(_root.get_node("Next") as Control).position = Vector2(1216.0 + spare.x, 26.0 - spare.y)


func at() -> int:
	return maxi(0, steps.find(MissionSession.step))


func _process(_delta: float) -> void:
	(_number.get("word") as Label).text = "%s/%s" % [KidUI.bn(at() + 1), KidUI.bn(steps.size())]
	_root.visible = not SceneManager.is_transitioning() and MissionSession.is_active()


func _step(by: int) -> void:
	var i := at() + by
	if i >= 0:
		_to(str(steps[i]) if i < steps.size() else "")


func _to(step: String) -> void:
	if _list:
		_list.queue_free()
		_list = null
	if not SceneManager.is_transitioning():
		go.call(step)


func _open_list() -> void:
	if _list:
		_list.queue_free()
		_list = null
		return
	_list = Control.new()
	_list.name = "List"
	_list.size = KidUI.BASE_SIZE
	_root.add_child(_list)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.10, 0.08, 0.86)
	dim.size = KidUI.BASE_SIZE * 3.0
	dim.position = -KidUI.BASE_SIZE
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			_open_list())
	_list.add_child(dim)
	var rows := ceili(steps.size() / 3.0)
	var high := minf(112.0, 740.0 / rows)
	for i in steps.size():
		var one: Button = Kit.PillButton.new().setup("%s. %s" % [KidUI.bn(i + 1), name_of(str(steps[i]))], "green" if i == at() else "blue", Vector2(490, high - 14.0), int(minf(32.0, high * 0.34)))
		one.position = Vector2(38.0 + 512.0 * (i % 3), 130.0 + high * int(i / 3.0))
		one.pressed.connect(_to.bind(str(steps[i])))
		_list.add_child(one)
	_root.move_child(_list, 0)       # (the bar itself stays in reach)


static func name_of(step: String) -> String:
	if NAMES.has(step):
		return NAMES[step]
	if not load("res://scripts/learning/mission_screen.gd").scene_of(step).is_empty():
		return "গল্প"
	return str(TITLES.get(step, GameFrame.TASKS.get(step, "খেলা")))
