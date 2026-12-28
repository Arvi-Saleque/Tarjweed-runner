extends Node
## Writes docs/voice-lines-bn.md and .tsv from VoiceLines. Run it after every new or changed line:
##   godot --headless --path . res://tools/godot/voice_list.tscn

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")


func _ready() -> void:
	FileAccess.open("res://docs/voice-lines-bn.md", FileAccess.WRITE).store_string(VoiceLines.as_markdown())
	FileAccess.open("res://docs/voice-lines-bn.tsv", FileAccess.WRITE).store_string(VoiceLines.as_tsv())
	get_tree().quit()
