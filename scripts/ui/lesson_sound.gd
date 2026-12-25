extends RefCounted
## LessonSound - the lessons' sound was switched off, but this place is for listening: a
## pill offers to switch it on again, with one tap. Without it a child would face letters
## that say nothing.

const Kit = preload("res://scripts/ui/kit/kit.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")


## at: the middle of the pill in `host`. again: says what was missed.
static func offer(host: Control, at: Vector2, again: Callable = Callable()) -> Button:
	if AudioManager.get_voice_volume() > 0.03:
		return null
	var box := Vector2(520, 92)
	var pill: Button = Kit.PillButton.new().setup("পাঠের আওয়াজ চালু করি", "red", box, 40, "s_sound_off")
	pill.name = "SoundOn"
	pill.position = at - box * 0.5
	pill.z_index = 40
	pill.pressed.connect(func() -> void:
		AudioManager.set_voice_volume(1.0)
		SaveManager.save_now()
		pill.queue_free()
		if again.is_valid():
			again.call())
	host.add_child(pill)
	KidUI.pop_in(pill)
	return pill
