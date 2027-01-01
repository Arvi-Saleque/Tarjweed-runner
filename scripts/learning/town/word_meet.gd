extends "res://scripts/learning/town/town_quiz.gd"
## আরবি শব্দ - things of the school and their Arabic names: first a thing is shown and named, then the child finds it among three when it hears
## the word. Only for the ear and the eye: the Arabic writing of whole words belongs to stage 3. A word takes part when its
## recording is there (assets/Audio/words); so a new recording only has to be put into the folder.

## id -> its Bangla name (its model is "word_" + id, tools/blender/village/town_words.py).
const WORDS := {"kitab": "বই", "qalam": "কলম", "daftar": "খাতা", "haqiba": "ব্যাগ", "kursi": "চেয়ার", "tawila": "টেবিল", "bab": "দরজা", "sabbura": "বোর্ড"}

## The words of this level (new ones first).
var words: Array = ["kitab", "qalam"]


static func has_word(id: String) -> bool:
	return ResourceLoader.exists("res://assets/Audio/words/%s.ogg" % id)


func _play() -> void:
	var ready_: Array = words.filter(has_word)
	if not has_word(words[0]):         # (the new word of this level has no recording yet: questions about the true stories instead)
		await super()
		return
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 300))
	_doel.set("bubble_offset", Vector2(-205, -150))
	_doel.call("set_bubble_width", 520.0)
	await _wait(0.4)
	await _say("word_start", 3.0)
	for id: String in ready_:
		if _over:
			return
		_put_out([id])
		_doel.call("say", "word_is_" + id, "", 2.4)
		await _heard(2.0)
		_say_word(id)
		await _wait(2.2)
		_say_word(id)
		await _wait(1.8)
	for id: String in ready_:
		if _over:
			return
		var three: Array = [id]
		var rest: Array = WORDS.keys().filter(func(w: String) -> bool: return w != id)
		rest.shuffle()
		_put_out(three + rest.slice(0, 2))
		_right = id
		_misses = 0
		_doel.call("say", "word_find", "", 2.4)
		await _heard(1.8)
		_say_word(id)
		_can_touch = true
		_touch.mouse_filter = Control.MOUSE_FILTER_STOP
		await _found
		_can_touch = false
		_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _over:
			return
		_say_word(id)
		place.cheer("Celebrate", 1.6)
		await _wait(2.0)
	_end(finished)


var _player: AudioStreamPlayer

func _say_word(id: String) -> void:
	if _player == null:
		_player = AudioStreamPlayer.new()
		_player.bus = AudioManager.BUS_VOICE     # (as loud as the other Arabic voices, and the music makes room)
		add_child(_player)
		ListenManager.speech.also(_player)
	_player.stream = load("res://assets/Audio/words/%s.ogg" % id)
	ListenManager.speech.line(self, "word_" + id, _player.play)


func _put_out(names: Array) -> void:
	for one in _things:
		one.queue_free()
	_things.clear()
	_names = names.duplicate()
	_names.shuffle()
	if _names.size() == 1:
		_names = ["", _names[0], ""]
	for i in 3:
		var node := Node3D.new()
		stage.world.add_child(node)
		node.position = Vector3(SEATS[i], 1.02, 0.8)
		if _names[i] != "":
			place.put("word_" + str(_names[i]), Vector3.ZERO, 1.25, 0.0, node)
			place.sparkle(node.position + Vector3(0.0, 0.6, 0.4), 10)
		_things.append(node)
