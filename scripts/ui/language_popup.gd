extends "res://scripts/ui/kit/popup.gd"
## LanguagePopup - "ভাষা · Language": two big cards, each language written in its own letters, so that it can be read by whoever is looking for it, whatever the game speaks now. A touch chooses; the page that
## opened it takes care that everything is shown anew (nothing of the child's changes).

signal chosen(code: String)

const LOOK := {"bn": ["অ", "ক খ গ", Color("1E6E5C")], "en": ["A", "B C D", Color("2F6FB0")]}


func _init() -> void:
	box = Vector2(1120, 560)
	title = "ভাষা · Language"
	name = "LanguagePopup"


func _fill() -> void:
	for i in Lang.CODES.size():
		var code: String = Lang.CODES[i]
		var card: Button = Kit.PressButton.new()
		card.name = "Lang_" + code
		card.size = Vector2(480, 380)
		card.position = Vector2(60.0 + 520.0 * i, 76)
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("row", card.size + Vector2(14, 12), Vector2(-7, -4)))
		for one: Array in [[LOOK[code][0], 150, Rect2(0, 0, 480, 200), LOOK[code][2]], [LOOK[code][1], 44, Rect2(0, 206, 480, 60), Color("8A5A10")], [Lang.NAMES[code], 64, Rect2(0, 274, 480, 90), Kit.INK]]:
			var word := Kit.label(one[0], one[1], one[3])
			word.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			word.position = one[2].position
			word.size = one[2].size
			face.add_child(word)
		if Lang.code() == code:
			var tick := Kit.pic("s_check", Vector2(74, 74), Vector2(392, 14))
			tick.modulate = Kit.GREEN
			face.add_child(tick)
		card.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			Lang.choose(code)
			chosen.emit(code)
			close())
		panel.add_child(card)
