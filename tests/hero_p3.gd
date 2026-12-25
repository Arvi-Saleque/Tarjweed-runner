extends Node
## Pictures, a film and checks of "আমার হিরো" (P3 scene 02).
##   HERO_DIR=<folder> HERO_WANT=pages,use,film,cost HERO_LEVEL=low|medium|high
##   godot --path . --resolution 1920x1080 res://tests/hero_p3.tscn

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroCreator = preload("res://scripts/ui/hero_creator.gd")

const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const Festival = preload("res://scripts/family/festival.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")

var _dir: String
var _page: Control
var _hub: Control
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	_dir = OS.get_environment("HERO_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("HERO_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	for want in OS.get_environment("HERO_WANT").split(","):
		match want:
			"pages":
				await _pages()
			"use":
				await _use()
			"film":
				await _film()
			"cost":
				await _cost()
	print("hero_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _open() -> void:
	_page = HeroCreator.new()
	add_child(_page)
	await _wait(0.5)


func _press(button_name: String, after: float = 0.3) -> void:
	(_page.find_child(button_name, true, false) as Button).pressed.emit()
	await _wait(after)


func _pages() -> void:
	HeroProfile.save_profile("bd_lungi", 1, "হাসান")
	await _open()
	await _wait(1.1)
	await _shot("boy")
	await _press("Outfit_bd_panjabi", 1.4)
	await _shot("panjabi")
	await _press("Girl", 1.4)
	await _shot("girl")
	await _press("Outfit_bd_frock", 1.4)
	await _press("TurnRight")
	await _press("TurnRight")
	await _press("TurnRight", 0.8)
	await _shot("turned")
	await _press("Outfit_bd_school_girl", 1.4)
	await _press("Dye_4", 0.8)
	await _shot("locked")
	await _press("Dye_1", 0.4)
	await _press("Ok", 0.8)
	await _shot("saved")
	await _wait(1.8)


## The whole way: Home, the hanger, trying on, leaving, saving, Home again.
func _use() -> void:
	HeroProfile.save_profile("bd_panjabi", 2, "আরিফ")
	for i in 2:
		Journey.complete(Curriculum.MISSIONS[i], 3)
	var stars := VehicleCatalog.total_stars()
	var menu := Control.new()
	menu.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(menu)
	await _wait(0.6)
	_hub = menu.get_node("HomeHub")
	var village := _hub.get("_village") as Node
	var on_bank: Node3D = village.get("hero")
	await _dress()
	_check("opens from the hanger on what the child wears", _page.get("_outfit") == "bd_panjabi" and int(_page.get("_color")) == 2 and (_page.find_child("Name", true, false) as LineEdit).text == "আরিফ")
	_check("three cards, seven colours", _page.find_children("Outfit_*", "Button", true, false).size() == 3 and _page.find_children("Dye_*", "Button", true, false).size() == 7)
	# Trying on, and leaving in every way: nothing is kept.
	for way in ["Back", "Close", "key"]:
		await _press("Girl", 0.3)
		await _press("Dye_3", 0.2)
		(_page.find_child("Name", true, false) as LineEdit).text = "অন্য নাম"
		_check("%s: the hero wears what was tapped" % way, (_page.get("_room") as Control).get("outfit") == "bd_salwar")
		if way == "key":
			get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			await _wait(0.5)
		else:
			await _press(way, 0.5)
		_check("%s: leaves without keeping anything" % way, not _hub.has_node("HeroCreator") and HeroProfile.get_outfit() == "bd_panjabi" and HeroProfile.get_color_index() == 2 and HeroProfile.get_hero_name() == "আরিফ")
		await _dress()
	_check("the hero on the bank was left alone", is_instance_valid(on_bank))

	# Colours: at once, on the cloth only, and back to the outfit's own.
	var hero: Node3D = _page.get("_room").get("hero")
	var skin := _tints(hero, false)
	await _press("Dye_1", 0.2)
	_check("colour: the cloth has the new colour", _tints(hero, true).has(PlayerOutfits.get_color("bd_panjabi", 1)))
	_check("colour: skin, hair and the rest are untouched", _tints(hero, false) == skin)
	await _press("OwnColor", 0.2)
	_check("colour: back to the outfit's own", int(_page.get("_color")) == 0 and _tints(hero, true).has(PlayerOutfits.get_color("bd_panjabi", 0)))
	await _press("Dye_1", 0.1)
	await _press("Outfit_bd_lungi", 0.2)
	await _press("Outfit_bd_panjabi", 0.2)
	_check("colour: each outfit remembers its colour here", int(_page.get("_color")) == 1)

	# A festival gift not given yet: to try on, not to keep.
	await _press("Dye_6", 0.2)
	_check("gift: it can be tried on, and says when it comes", int(_page.get("_color")) == 6 and (_page.find_child("Note", true, false) as Label).text.contains("বৈশাখ"))
	_check("gift: the button is grey", _page.find_child("tab_off", true, false).visible and not _page.find_child("tab_on", true, false).visible)
	await _press("Ok", 0.3)
	_check("gift: it cannot be kept", is_instance_valid(_page) and int(_page.get("_color")) == 1 and HeroProfile.get_color_index() == 2)

	# Turning: a step of the arrow, a finger's way.
	var room := _page.get("_room") as Control
	await _press("TurnRight", 0.6)
	_check("turning: an arrow turns by an eighth", absf((room.get("_turner") as Node3D).rotation.y - PI * 0.25) < 0.02)
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(TAU / 0.011, 0)
	_page.call("_on_turn_input", drag)
	await _wait(0.9)
	_check("turning: a finger turns it all the way round", absf((room.get("_turner") as Node3D).rotation.y - PI * 2.25) < 0.05)

	# Keeping it: name in both scripts, Home's hero, picture and the run.
	(_page.find_child("Name", true, false) as LineEdit).text = "Ayesha আয়েশা"
	await _press("Outfit_bd_school", 0.3)
	await _press("Ok", 0.5)
	_check("saving: the hero is glad and Doel beats her wings", _clip(room.get("hero")) == "Victory" and _clip(room.get("doel")) == "WingCelebrate")
	await _wait(2.2)
	_check("saving: back on Home", not _hub.has_node("HeroCreator"))
	_check("saving: outfit, colour and name are kept", HeroProfile.get_outfit() == "bd_school" and HeroProfile.get_color_index() == 0 and HeroProfile.get_hero_name() == "Ayesha আয়েশা")
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://save_data.json"))
	_check("saving: in the save file, as always", saved["settings"]["hero_profile"]["outfit"] == "bd_school" and saved["settings"]["hero_profile"]["created"] == true)
	_check("saving: the run and the bank wear it too", GameManager.current_player_variant == "bd_school" and not is_instance_valid(on_bank) and village.get("hero") != null)
	_check("saving: stars and rewards are as before", VehicleCatalog.total_stars() == stars and stars > 0)
	_check("saving: the other models are let go", _models_kept() == 1)

	# A gift that was given can be kept, also the last one (it was cut to the
	# emerald before).
	Festival.give_gift("boishakh_red")
	await _dress()
	await _press("Dye_6", 0.2)
	await _press("Ok", 2.4)
	_check("gift: the Boishakh red is kept as itself", HeroProfile.get_color_index() == 6)
	menu.queue_free()
	await _wait(0.3)

	# The first time there is no way round it.
	SaveManager.clear_setting(HeroProfile.KEY)
	await _open()
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(0.4)
	_check("first time: no way out but ঠিক আছে", is_instance_valid(_page) and _page.find_child("Close", true, false) == null and _page.find_child("Back", true, false) == null)
	await _press("Ok", 2.3)
	_check("first time: the hero is made, a name is not needed", HeroProfile.is_created() and HeroProfile.get_call_name() == "বন্ধু")


func _dress() -> void:
	(_hub.find_child("Dress", true, false) as Button).pressed.emit()
	await _wait(0.6)
	_page = _hub.get_node("HeroCreator")


## The colours on the cloth of a child (or on everything else).
func _tints(hero: Node, cloth: bool) -> Array:
	var out: Array = []
	for mesh: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var own := mesh.get_active_material(i) as StandardMaterial3D
			if own and own.resource_name.begins_with("Clothes") == cloth and not (not cloth and own.resource_name.begins_with("Hijab")):
				out.append(own.albedo_color)
	return out


func _clip(who: Node) -> String:
	return str((who.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).current_animation)


func _models_kept() -> int:
	const KidCharacter = preload("res://scripts/player/kid_character.gd")
	return KidCharacter._model_scenes.keys().filter(func(path: String) -> bool: return path.contains("/kid_")).size()


func _check(what: String, ok: bool) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	print("CHECK %s %s" % ["PASS" if ok else "FAIL", what])


## Home, the hanger, a new look, and Home again with it.
func _film() -> void:
	HeroProfile.save_profile("bd_panjabi", 1, "হাসান")
	for i in 3:
		Journey.complete(Curriculum.MISSIONS[i], 3)
	var menu := Control.new()
	menu.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(menu)
	await _wait(1.6)
	_hub = menu.get_node("HomeHub")
	await _tap(_hub.find_child("Dress", true, false), 3.0)
	_page = _hub.get_node("HeroCreator")
	await _tap(_page.find_child("Outfit_bd_lungi", true, false), 1.5)
	await _tap(_page.find_child("Dye_1", true, false), 0.8)
	await _tap(_page.find_child("Dye_3", true, false), 0.8)
	await _tap(_page.find_child("OwnColor", true, false), 0.9)
	await _tap(_page.find_child("Outfit_bd_school", true, false), 1.4)
	await _tap(_page.find_child("Girl", true, false), 1.6)
	# A finger turns her round.
	for i in 60:
		var drag := InputEventMouseMotion.new()
		drag.button_mask = MOUSE_BUTTON_MASK_LEFT
		drag.relative = Vector2(TAU / 0.011 / 60.0, 0)
		_page.call("_on_turn_input", drag)
		await get_tree().process_frame
	await _wait(0.6)
	# A tap on her, then one on Doel: they answer.
	await _wait(2.2)
	for k in 2:
		_page._room.touch(_page._room.spot(0.0, 0.9))
		await _wait(2.9)
	_page._room.touch(_page._room.spot(-0.84, 0.3))
	await _wait(1.6)
	await _tap(_page.find_child("TurnRight", true, false), 0.5)
	await _tap(_page.find_child("TurnLeft", true, false), 0.6)
	await _tap(_page.find_child("Outfit_bd_frock", true, false), 1.4)
	await _tap(_page.find_child("Dye_6", true, false), 1.6)
	await _tap(_page.find_child("Outfit_bd_salwar", true, false), 1.3)
	await _tap(_page.find_child("Dye_1", true, false), 0.8)
	var edit := _page.find_child("Name", true, false) as LineEdit
	edit.grab_focus()
	edit.text = ""
	for part in ["আ", "আয়ে", "আয়েশা"]:
		edit.text = part
		edit.caret_column = part.length()
		await _wait(0.28)
	await _wait(0.5)
	await _tap(_page.find_child("Ok", true, false), 2.4)
	await _wait(3.0)
	menu.queue_free()
	await _wait(0.2)


func _tap(button: Button, after: float) -> void:
	var ring := ColorRect.new()
	var code := Shader.new()
	code.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(1.0, 1.0, 1.0, 0.6 * smoothstep(0.5, 0.44, d)); }"
	ring.material = ShaderMaterial.new()
	(ring.material as ShaderMaterial).shader = code
	ring.size = Vector2(70, 70)
	ring.position = button.get_global_rect().get_center() - ring.size * 0.5
	ring.z_index = 100
	add_child(ring)
	await _wait(0.18)
	button.button_down.emit()
	await _wait(0.14)
	button.button_up.emit()
	button.pressed.emit()
	ring.queue_free()
	await _wait(after)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	HeroProfile.save_profile("bd_panjabi", 1, "হাসান")
	var texture_before := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	await _open()
	await _wait(1.5)
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 300:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append(float(now - last) / 1000.0)
		last = now
	times.sort()
	print("COST page | draw %d | median %.2f | p95 %.2f | textures %.0f MB (before %.0f)" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), times[150], times[285],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, texture_before / 1048576.0])
	for id in ["Outfit_bd_lungi", "Outfit_bd_school", "Girl", "Outfit_bd_frock", "Outfit_bd_school_girl"]:
		var start := Time.get_ticks_usec()
		(_page.find_child(id, true, false) as Button).pressed.emit()
		await get_tree().process_frame
		print("COST %s | first time %.0f ms" % [id, (Time.get_ticks_usec() - start) / 1000.0])
		await _wait(0.4)
	print("COST after trying all | textures %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))
	_page.call("_leave")
	await _wait(1.0)
	print("COST closed | textures %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [_dir, OS.get_environment("HERO_TAG"), shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
