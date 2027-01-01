extends "res://tests/audit_questions.gd"
## Batch 07: what every step of the 78 levels costs. Counts (draw calls, objects, triangles, textures, nodes) are the same on every computer; times are of this one (never of a phone).
##   LP7_PART=0/5  LP7_LEVEL=low|medium|high  LP7_OUT=<file .csv>  LP7_FRAMES=90  LP7_ONLY=s3_l10:mk_whirl,...  LP7_SHOTS=<folder>  LP7_TIMES=1 (vsync off, frame times: run it alone)
##   LP7_RUNS=1 also the 37 runs in the 3D world (they were left out until Batch 08.7)
##   LP7_SCENES=1 also the pages that are not levels (Home, maps, corner for grown-ups)
## godot --rendering-method gl_compatibility --path . --resolution 1600x720 res://tests/level_perf.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HEAD := "place,preset,load_ms,draw_calls,objects,triangles,texture_mb,buffer_mb,static_mb,nodes,processing,lights,particles,median_ms,p95_ms,p99_ms,worst_ms,cpu_render_ms,gpu_ms"
var out: Array[String] = []
var frames := 90


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	var level := OS.get_environment("LP7_LEVEL") if OS.has_environment("LP7_LEVEL") else "low"
	GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_tree().root)
	frames = int(OS.get_environment("LP7_FRAMES")) if OS.has_environment("LP7_FRAMES") else 90
	if OS.has_environment("LP7_TIMES"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	await get_tree().process_frame
	var part := OS.get_environment("LP7_PART").split("/") if OS.has_environment("LP7_PART") else PackedStringArray(["0", "1"])
	var only := OS.get_environment("LP7_ONLY").split(",") if OS.has_environment("LP7_ONLY") else PackedStringArray()
	if OS.has_environment("LP7_SCENES"):
		await _pages(level)
	if OS.has_environment("LP7_RUNS"):
		await _all_runs(level, int(part[0]), int(part[1]))
	var j := -1
	var later: Array = []                        # (a stage of LATER, when it is switched on: its switch=1)
	for id: String in preload("res://scripts/learning/stage_book.gd").ids().slice(3):
		later.append_array(Curriculum.missions_of(id))
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3 + later:
		for step: String in entry["steps"]:
			if step in ["run", "celebrate"]:
				continue
			j += 1
			var name_ := "%s:%s" % [entry["id"], step]
			if only.is_empty() and j % int(part[1]) != int(part[0]) or not only.is_empty() and not only.has(name_):
				continue
			seed(j)
			Past.fresh()
			var t := Time.get_ticks_usec()
			await _open(entry, step)
			await RenderingServer.frame_post_draw
			var load_ms := (Time.get_ticks_usec() - t) / 1000.0
			await get_tree().create_timer(2.5).timeout
			await _measure(name_, level, load_ms)
	if is_instance_valid(screen):
		screen.free()
	FileAccess.open(OS.get_environment("LP7_OUT"), FileAccess.WRITE).store_string(HEAD + "\n" + "\n".join(out) + "\n")
	print("level_perf: %d passed, 0 failed" % out.size())
	get_tree().quit()


func _measure(name_: String, level: String, load_ms: float) -> void:
	var times: Array[float] = []
	var cpu := 0.0
	var gpu := 0.0
	var last := Time.get_ticks_usec()
	var draws := 0
	var tris := 0
	var objects := 0
	var root := get_tree().root.get_viewport_rid()
	for i in frames:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		objects = maxi(objects, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
		tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(root) + RenderingServer.get_frame_setup_time_cpu()
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(root)
	times.sort()
	var nodes := 0
	var busy := 0
	var lights := 0
	var dust := 0
	var all: Array[Node] = [get_tree().root]
	while not all.is_empty():
		var node: Node = all.pop_back()
		nodes += 1
		busy += int(node.is_processing() or node.is_physics_processing())
		lights += int(node is Light3D and (node as Light3D).is_visible_in_tree())
		dust += int((node is GPUParticles3D or node is CPUParticles3D or node is CPUParticles2D or node is GPUParticles2D) and node.get("emitting") == true)
		all.append_array(node.get_children())
	out.append("%s,%s,%.0f,%d,%d,%d,%.1f,%.1f,%.1f,%d,%d,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f" % [name_, level, load_ms, draws, objects, tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0, OS.get_static_memory_usage() / 1048576.0, nodes, busy, lights, dust,
		times[times.size() / 2], times[int(times.size() * 0.95)], times[int(times.size() * 0.99)], times[-1], cpu / frames, gpu / frames])
	if OS.has_environment("LP7_SHOTS"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("LP7_SHOTS").path_join("%s_%s.jpg" % [name_.replace(":", "_"), level]), 0.88)


## Home and what opens from it.
func _pages(level: String) -> void:
	Past.fresh()
	Past.give([22, 24, 32], 0.9, [3])
	var t := Time.get_ticks_usec()
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(home)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	await get_tree().create_timer(3.0).timeout
	await _measure("home", level, ms)
	var hub := home.find_child("HomeHub", true, false)
	for one: Array in [["map_letters", "_open_map", [false, "letters"], "JourneyMap"], ["map_joined", "_open_map", [false, "joined"], "JourneyMap"], ["map_murakkab", "_open_map", [false, "murakkab"], "JourneyMap"], ["worlds", "_open_worlds", [], "Worlds"],
			["my_village", "_open_village", [], "MyVillage"], ["garage", "_open_garage", [], "Garage"], ["corner", "_open_corner", [], "GrownUpCorner"], ["collection", "_open_collection", [], "Collection"], ["qaida", "_open_qaida", [], "MyQaida"]]:
		t = Time.get_ticks_usec()
		hub.callv(one[1], one[2])
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		ms = (Time.get_ticks_usec() - t) / 1000.0
		await get_tree().create_timer(2.5).timeout
		await _measure(one[0], level, ms)
		preload("res://scripts/learning/journey_map.gd").return_to = ""
		var page := hub.get_node_or_null(str(one[3]))
		if page:
			hub.remove_child(page)
			page.queue_free()
		await get_tree().process_frame
	home.queue_free()
	await get_tree().process_frame


## The runs: each in its own place with its own ride, eight seconds into the way.
func _all_runs(level: String, part: int, parts: int) -> void:
	get_tree().current_scene = null
	var k := -1
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		if not (entry["steps"] as Array).has("run"):
			continue
		k += 1
		if k % parts != part:
			continue
		seed(k)
		Past.fresh()
		SaveManager.set_setting("letters_tutorial_done", true)
		Journey.keep_place(str(entry["id"]), "run", {})
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		await get_tree().create_timer(1.5).timeout
		var t := Time.get_ticks_usec()
		get_tree().root.find_child("HomeHub", true, false).call("_open_mission", entry)
		for i in 60:
			await get_tree().create_timer(0.2).timeout
			var scene := get_tree().current_scene
			if scene and scene.scene_file_path.ends_with("game.tscn"):
				break
			var go := get_tree().root.find_child("Go", true, false) as BaseButton
			if go and go.is_visible_in_tree():
				go.pressed.emit()
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		await get_tree().create_timer(8.0).timeout
		await _measure("%s:run" % entry["id"], level, ms)
		get_tree().paused = false
	if get_tree().current_scene:
		get_tree().current_scene.free()
	await get_tree().process_frame
