extends Control
## DoelNestScreen - "দোয়েলের বাসা", opened from the nest on the stage map.
##
## A big branch with the doel's nest. Each level finished for the first time
## brings one thing (scripts/story/doel_nest.gd); it waits in the tray at the
## bottom, and the child taps anywhere on the nest to put it there. The doel
## hops and sings. Tapping the doel makes it sing too. Nothing to win or lose.

signal closed

const DoelNest = preload("res://scripts/story/doel_nest.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const VIEW_POS := Vector2(80, 112)
const VIEW_SIZE := Vector2(1440, 740)

var _root: Control
var _view: NestView
var _info: Label
var _count: Label


class NestView extends Control:
	const Nest = preload("res://scripts/story/doel_nest.gd")
	const Art = preload("res://scripts/story/story_art.gd")
	signal tapped(pos: Vector2)
	const NEST_CENTER := Vector2(620, 330)
	const DOEL_POS := Vector2(1100, 262)
	const TRAY_CENTER := Vector2(720, 612)
	var t: float = 0.0
	var sing_until: float = -1.0
	var hop_t: float = -10.0
	var drop_index: int = -1
	var drop_t: float = -10.0
	var placed: Array = []
	var next_kind: String = ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var button := event as InputEventMouseButton
			if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
				tapped.emit(button.position)
				accept_event()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		# Soft sky with a little sun and clouds.
		draw_rect(rect, Color("DFF3F8"))
		draw_rect(Rect2(0, 0, size.x, size.y * 0.45), Color("BFE6F5"))
		Art.sun(self, Vector2(1290, 90), 42.0)
		Art.cloud(self, Vector2(260 + 18.0 * sin(t * 0.2), 90), 0.9)
		Art.cloud(self, Vector2(820 - 14.0 * sin(t * 0.17), 70), 0.7)
		# Leaves in the background.
		for k in 6:
			var p := Vector2(120.0 + 240.0 * float(k), 520.0 + 30.0 * float(k % 2))
			draw_circle(p, 90.0, Color("A7D58A"))
		# The branch the nest sits on.
		draw_line(Vector2(-10, 420), Vector2(size.x + 10, 372), Color("7A5232"), 30.0)
		draw_line(Vector2(940, 392), Vector2(1180, 270), Color("7A5232"), 16.0)
		for k in 7:
			var leaf_at := Vector2(150.0 + 200.0 * float(k), 412.0 - 7.0 * float(k))
			Art.ellipse(self, leaf_at + Vector2(0, -22), 34.0, 14.0, Color("5FA548"))
		# Nest: back half, the things, then the woven front.
		Nest.draw_nest(self, NEST_CENTER, 1.0, false)
		for i in placed.size():
			var item: Array = placed[i]
			var pos := NEST_CENTER + Vector2(float(item[1]), float(item[2]))
			if i == drop_index:
				var f := clampf((t - drop_t) / 0.35, 0.0, 1.0)
				pos.y -= (1.0 - f * f) * 160.0
			Nest.draw_item(self, str(item[0]), pos, 1.0, float(item[3]))
		Nest.draw_nest(self, NEST_CENTER, 1.0, true)
		# The doel on its branch: hops when something lands, sings on a tap.
		var hop := 0.0
		var since_hop := t - hop_t
		if since_hop < 0.8:
			hop = absf(sin(since_hop * TAU * 1.25)) * 26.0 * (1.0 - since_hop / 0.8)
		var singing := t < sing_until
		Art.doel(self, DOEL_POS - Vector2(0, hop), 1.25, "happy" if singing or since_hop < 0.8 else "", t)
		if singing:
			for k in 3:
				var phase := fmod(t * 0.9 + float(k) / 3.0, 1.0)
				var note_at := DOEL_POS + Vector2(70.0 + 30.0 * float(k), -70.0 - phase * 120.0)
				var col := Color(0.16, 0.36, 0.2, 1.0 - phase)
				draw_circle(note_at, 8.0, col)
				draw_line(note_at + Vector2(7, 0), note_at + Vector2(7, -26), col, 3.0)
		# Tray with the next thing, bobbing.
		draw_rect(Rect2(TRAY_CENTER - Vector2(600, 70), Vector2(1200, 140)), Color(1, 0.98, 0.9, 0.85))
		if not next_kind.is_empty():
			var bob := 6.0 * sin(t * 3.0)
			draw_circle(TRAY_CENTER + Vector2(-470, 0), 58.0, Color("FFF1BF"))
			draw_arc(TRAY_CENTER + Vector2(-470, 0), 58.0, 0.0, TAU, 32, Color("E3A41E"), 5.0)
			Nest.draw_item(self, next_kind, TRAY_CENTER + Vector2(-470, bob), 1.1, -0.4)
			# A small arrow from the tray up toward the nest.
			var arrow_base := TRAY_CENTER + Vector2(-380, -40)
			var arrow_tip := arrow_base + Vector2(60, -60 - bob)
			draw_line(arrow_base, arrow_tip, Color("E3A41E"), 6.0)
			draw_colored_polygon(PackedVector2Array([
				arrow_tip + Vector2(-14, 2), arrow_tip + Vector2(10, -12), arrow_tip + Vector2(4, 16),
			]), Color("E3A41E"))


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.06, 0.12, 0.05, 0.75))
	_build()
	_refresh()
	resized.connect(func(): KidUI.fit_root(self, _root))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(60, 30)
	panel.size = Vector2(1480, 840)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := KidUI.make_label("দোয়েলের বাসা", 44, KidUI.COL_DARK_GREEN)
	title.position = Vector2(500, 42)
	title.size = Vector2(600, 60)
	_root.add_child(title)

	var back := KidUI.make_button("ফিরে যাও", 26, Vector2(190, 64))
	back.position = Vector2(96, 42)
	back.pressed.connect(_close)
	_root.add_child(back)

	_count = KidUI.make_label("", 24, KidUI.COL_SOFT)
	_count.position = Vector2(1150, 48)
	_count.size = Vector2(360, 50)
	_root.add_child(_count)

	_view = NestView.new()
	_view.position = VIEW_POS
	_view.size = VIEW_SIZE
	_view.clip_contents = true
	_view.tapped.connect(_on_view_tapped)
	_root.add_child(_view)

	_info = KidUI.make_label("", 30, KidUI.COL_DARK_GREEN)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.position = VIEW_POS + NestView.TRAY_CENTER + Vector2(-340, -60)
	_info.size = Vector2(960, 120)
	_root.add_child(_info)


func _refresh() -> void:
	var placed := DoelNest.get_placed()
	var pending := DoelNest.get_pending_count()
	_view.placed = placed
	_view.next_kind = DoelNest.get_next_kind() if pending > 0 else ""
	_count.text = "বাসায় আছে %sটা জিনিস" % KidUI.bn(placed.size())
	if pending > 0:
		var text := "নতুন: %s! বাসার যেখানে খুশি ছুঁয়ে বসাও" % DoelNest.item_name(DoelNest.get_next_kind())
		if pending > 1:
			text += "\n(আরও %sটা অপেক্ষা করছে)" % KidUI.bn(pending - 1)
		_info.text = text
	elif DoelNest.get_earned_count() >= ListenManager.get_stage_count() * ListenManager.get_level_count():
		_info.text = "বাসা পুরো তৈরি! দোয়েল খুব খুশি। দোয়েলকে ছুঁয়ে গান শোনো"
	else:
		_info.text = "নতুন লেভেল শেষ করলে দোয়েল বাসার জন্য আরেকটা জিনিস পাবে।\nদোয়েলকে ছুঁয়ে গান শোনো"


func _on_view_tapped(pos: Vector2) -> void:
	if pos.distance_to(NestView.DOEL_POS) < 80.0:
		_sing()
		return
	var rel := pos - NestView.NEST_CENTER
	var inside := pow(rel.x / 300.0, 2.0) + pow(rel.y / 170.0, 2.0) <= 1.0
	if not inside or DoelNest.get_pending_count() <= 0:
		return
	# Keep things on the rim and in the bowl, so they never float in the air.
	var spot := Vector2(clampf(rel.x, -210.0, 210.0), clampf(rel.y, -60.0, 24.0))
	var rot := randf_range(-0.7, 0.7)
	if DoelNest.place_next(spot, rot):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_view.drop_index = DoelNest.get_placed().size() - 1
		_view.drop_t = _view.t
		_view.hop_t = _view.t + 0.3
		_refresh()
		_sing.call_deferred()


func _sing() -> void:
	_view.sing_until = _view.t + 2.4
	AudioManager.play_sfx(AudioManager.sfx_level_complete)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
