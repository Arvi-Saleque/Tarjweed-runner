extends Control
## Films the buttons of the grand farewell: » in the middle of the show, the farewell once more, » again. (With --write-movie; FF_WAY=skip, or FF_WAY=low for the
## whole show on Low graphics.) A ring shows where a finger touches.

const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
var _ring := Vector2.INF
var _age := 0.0
var _over: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var low := OS.get_environment("FF_WAY") == "low"
	preload("res://scripts/settings/graphics_settings.gd").set_level("low" if low else "high")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_panjabi" if low else "bd_frock", 0, "")
	SaveManager.set_setting("stage2_farewell_seen", false)
	for level: Dictionary in Curriculum.STAGE2:
		Journey.complete(level, 3)
	var show_ := Control.new()
	show_.set_script(load("res://scripts/learning/town/town_farewell.gd"))
	add_child(show_)
	_over = Control.new()
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(func() -> void:
		if _ring != Vector2.INF:
			_over.draw_arc(_ring, 26.0 + 60.0 * _age, 0.0, TAU, 40, Color(1.0, 0.85, 0.3, 1.0 - _age), 7.0, true))
	add_child(_over)
	if low:
		await get_tree().create_timer(50.0).timeout
		get_tree().quit()
		return
	for one: Array in [[7.0, "Skip"], [5.0, "Again"], [15.0, "Skip"], [5.0, "Again"], [32.0, "Skip"], [4.0, "Round"], [2.5, "Go"], [9.5, ""]]:
		await get_tree().create_timer(one[0]).timeout
		if one[1] == "" or not is_instance_valid(show_):
			break
		var button := (show_.get("_root") as Control).get_node(one[1]) as Button
		_ring = button.get_global_rect().get_center()
		_age = 0.0
		await get_tree().create_timer(0.35).timeout
		button.pressed.emit()
	get_tree().quit()


func _process(delta: float) -> void:
	_age = minf(1.0, _age + delta * 1.4)
	_over.queue_redraw()
