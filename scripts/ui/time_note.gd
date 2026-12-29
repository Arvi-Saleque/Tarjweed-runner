extends CanvasLayer
## TimeNote - about two minutes before today's time is over Doel says so, once: a small leaf at the left under the arrow, for some seconds. It takes no touch, covers no question and stops nothing.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const SHOWN := 6.5


func _ready() -> void:
	name = "TimeNote"
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var page := Control.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	var root := KidUI.make_screen(page, Color.TRANSPARENT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for one in page.get_children():
		if one is Control:
			(one as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	KidUI.fit_root(page, root)
	var leaf := Control.new()
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaf.position = Vector2(18.0 - root.position.x / maxf(root.scale.x, 0.01), 128)
	root.add_child(leaf)
	leaf.add_child(Kit.patch("card", Vector2(452, 128), Vector2(-8, -6)))
	leaf.add_child(Kit.pic("i_clock", Vector2(70, 70), Vector2(16, 20)))
	var text := Kit.label(VoiceLines.text("time_soon"), 28)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing", -12)
	text.position = Vector2(100, 12)
	text.custom_minimum_size = Vector2(326, 92)
	text.set_deferred("size", Vector2(326, 92))
	leaf.add_child(text)
	leaf.modulate.a = 0.0
	if VoiceLines.has_audio("time_soon"):
		VoiceLines.play("time_soon")
	var come := create_tween()
	come.tween_property(leaf, "modulate:a", 1.0, 0.5)
	come.tween_interval(SHOWN)
	come.tween_property(leaf, "modulate:a", 0.0, 0.8)
	come.tween_callback(queue_free)
