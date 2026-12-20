extends Control
## MissionTracker - the story goal of a Learning World mission run, drawn in
## the run's HUD (top right): every right letter adds a piece. A bridge gets
## its bamboo planks, parcels reach the house, gems fill the box, fireflies
## light up, rings shine for the plane, balloons go up at a festival. It
## never takes a piece away.

const StoryArt = preload("res://scripts/story/story_art.gd")
const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var kind: String = "bridge"
var target: int = 6
var filled: int = 0
var _t: float = 0.0
var _pop: float = 0.0
var _title: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(330, 150)
	size = custom_minimum_size
	_title = KidUI.make_label(str(Curriculum.KIND_NAMES.get(kind, "")), 24, KidUI.COL_INK)
	_title.position = Vector2(0, 4)
	_title.size = Vector2(330, 34)
	add_child(_title)
	ListenManager.progress_changed.connect(_on_progress)


func _exit_tree() -> void:
	if ListenManager.progress_changed.is_connected(_on_progress):
		ListenManager.progress_changed.disconnect(_on_progress)


func _on_progress(count: int, needed: int) -> void:
	target = maxi(1, needed)
	if count > filled:
		_pop = 1.0
	filled = clampi(count, 0, target)


func _process(delta: float) -> void:
	_t += delta
	_pop = maxf(0.0, _pop - delta * 2.0)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_style_box(KidUI.make_style(Color(1, 0.98, 0.91, 0.93), Color("C99A5B"), 4, 26), rect)
	var area := Rect2(16, 40, size.x - 32, size.y - 52)
	var step := area.size.x / float(target)
	match kind:
		"bridge":
			draw_rect(Rect2(area.position + Vector2(0, area.size.y * 0.55), Vector2(area.size.x, area.size.y * 0.45)), StoryArt.WATER)
			for i in target:
				var x := area.position.x + step * (float(i) + 0.5)
				var y := area.position.y + area.size.y * 0.5 - sin(PI * (float(i) + 0.5) / float(target)) * 26.0
				if i < filled:
					var grow := 1.0 + (_pop * 0.4 if i == filled - 1 else 0.0)
					draw_line(Vector2(x, y - 14 * grow), Vector2(x, y + 14 * grow), Color("C9A867"), step * 0.7)
				else:
					draw_line(Vector2(x, y - 12), Vector2(x, y + 12), Color(0.6, 0.55, 0.45, 0.25), step * 0.5)
		"delivery":
			var house := area.position + Vector2(area.size.x - 30, area.size.y)
			draw_rect(Rect2(house + Vector2(-28, -46), Vector2(56, 46)), StoryArt.WALL)
			draw_colored_polygon(PackedVector2Array([house + Vector2(-36, -44), house + Vector2(36, -44), house + Vector2(0, -74)]), StoryArt.ROOF)
			var parcel_step := (area.size.x - 80.0) / float(target)
			for i in target:
				var c := area.position + Vector2(parcel_step * (float(i) + 0.5), area.size.y - 22)
				var color := Color("D9A066") if i < filled else Color(0.6, 0.55, 0.45, 0.25)
				draw_rect(Rect2(c - Vector2(14, 14), Vector2(28, 28)), color)
				if i < filled:
					draw_line(c - Vector2(0, 14), c + Vector2(0, 14), Color("8A5A35"), 3.0)
		"treasure", "festival":
			for i in target:
				var c := area.position + Vector2(step * (float(i) + 0.5), area.size.y * 0.55)
				if i < filled:
					var bob := sin(_t * 3.0 + i) * 3.0
					if kind == "treasure":
						ActivityArt.gem_shape(self, c + Vector2(0, bob), minf(18.0, step * 0.4), ActivityArt.GEM_COLORS[i % ActivityArt.GEM_COLORS.size()], _t + i)
					else:
						draw_circle(c + Vector2(0, bob - 8), minf(16.0, step * 0.38), ActivityArt.GEM_COLORS[i % ActivityArt.GEM_COLORS.size()])
						draw_line(c + Vector2(0, bob + 8), c + Vector2(0, bob + 30), Color(0.3, 0.3, 0.3, 0.6), 2.0)
				else:
					draw_circle(c, minf(12.0, step * 0.3), Color(0.6, 0.55, 0.45, 0.25))
		_:
			# fireflies and plane rings
			draw_rect(area, Color(0.14, 0.2, 0.36, 0.9) if kind == "fireflies" else Color(0.55, 0.78, 0.95, 0.6))
			for i in target:
				var c := area.position + Vector2(step * (float(i) + 0.5), area.size.y * 0.5 + sin(float(i) * 1.7) * 14.0)
				var lit := i < filled
				if kind == "fireflies":
					if lit:
						draw_circle(c, 12.0 + 3.0 * sin(_t * 4.0 + i), Color(1, 0.9, 0.35, 0.35))
						draw_circle(c, 6.0, Color(1, 0.95, 0.5))
					else:
						draw_circle(c, 4.0, Color(1, 1, 1, 0.2))
				else:
					draw_arc(c, minf(16.0, step * 0.38), 0, TAU, 20, Color("F2C94C") if lit else Color(1, 1, 1, 0.45), 5.0 if lit else 3.0)
