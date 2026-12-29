extends Node
## Test only: the cost of each environment, measured the same way every time
## (same random seed, same camera, same frame), to compare two builds.
##   godot --rendering-method gl_compatibility --path . --resolution 1600x900 \
##     --fixed-fps 60 --disable-vsync res://tests/perf_profile.tscn
## PERF_DIR=<folder>  pictures, <tag>_perf.csv and <tag>_break.txt
## PERF_TAG=before|after, PERF_LEVEL=low,medium,high, PERF_ONLY=home,car,...
## PERF_FRAMES=<n> frames measured per scene (default 240).
## On a phone (no environment variables) the values come from
## user://perf_args.txt: one NAME=value per line. Saves are put back.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

const SCENES: Array[String] = ["home", "map", "my_village", "lesson", "teacher", "dots", "fishing", "treasure", "train", "balloon", "shop", "firefly", "boat_race", "butterfly", "nest", "fruit", "rainbow", "hideseek", "cloud", "detective", "memory", "join", "morph", "bridge", "door", "factory", "run", "bike", "car", "boat", "plane", "ghat", "sundarbans", "fair", "guava",
	"home_map", "home_mission", "home_fishing"]
## ride -> [mode, place]
const RIDES := {"run": ["runner", ""], "bike": ["bike", "tea_garden"], "car": ["car", "marine_drive"], "boat": ["boat", "haor"], "plane": ["plane", ""],
	"ghat": ["runner", ""], "sundarbans": ["runner", ""], "fair": ["runner", ""], "guava": ["boat", "guava_canal"]}
const SEED := 20261223

var _args: Dictionary = {}
var _dir: String = ""
var _tag: String = "run"
var _rows: Array[String] = []
var _break: Array[String] = []


func _arg(name: String, fallback: String = "") -> String:
	var value := OS.get_environment(name)
	return value if not value.is_empty() else str(_args.get(name, fallback))


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	if FileAccess.file_exists("user://perf_args.txt"):
		for line in FileAccess.get_file_as_string("user://perf_args.txt").split("\n"):
			if "=" in line:
				_args[line.get_slice("=", 0).strip_edges()] = line.get_slice("=", 1).strip_edges()
	_run.call_deferred()


func _run() -> void:
	_dir = _arg("PERF_DIR", "user://perf")
	DirAccess.make_dir_recursive_absolute(_dir)
	_tag = _arg("PERF_TAG", "run")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY, "my_village", "weather_choice", "letters_tutorial_done", GraphicsSettings.SETTING_KEY]:
		keep[key] = SaveManager.get_setting(key, null)
	var outfit := HeroProfile.get_outfit()
	var color := HeroProfile.get_color_index()
	var child_name := HeroProfile.get_hero_name()
	HeroProfile.save_profile("bd_salwar", 1, "আয়েশা")
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.forget()
	# A village half grown: ten missions done.
	for i in 10:
		Journey.complete(Curriculum.MISSIONS[i], 3)
	_rows.append("tag,scene,level,load_ms,longest_ms,frame_ms,cpu_ms,gpu_ms,p95_ms,max_ms,draws,objects,tris,nodes,tex_mb,buf_mb,static_mb")
	await _frames(20)
	for level in _arg("PERF_LEVEL", GraphicsSettings.get_level()).split(","):
		GraphicsSettings.set_level(level)
		GraphicsSettings.apply_rendering(get_tree().root)
		await _all_scenes()
	_write("%s/%s_perf.csv" % [_dir, _tag], _rows)
	_write("%s/%s_break.txt" % [_dir, _tag], _break)
	for key in keep:
		if keep[key] != null:
			SaveManager.set_setting(str(key), keep[key])
	HeroProfile.save_profile(outfit, color, child_name)
	AdventureMode.override_mode = ""
	AdventureMode.override_place = ""
	print("perf_profile: done")
	get_tree().quit()


func _all_scenes() -> void:
	var only := _arg("PERF_ONLY")
	for scene in SCENES:
		if not only.is_empty() and not (scene in only.split(",")):
			continue
		seed(SEED)
		if RIDES.has(scene):
			await _ride(scene)
		elif scene.begins_with("home_"):
			await _nested(scene)
		else:
			await _screen(scene)


func _screen(name: String) -> void:
	var node := Control.new()
	var paths := {"home": "res://scripts/ui/main_menu_screen.gd", "map": "res://scripts/learning/journey_map.gd", "my_village": "res://scripts/ui/my_village.gd"}
	var t0 := Time.get_ticks_usec()
	if name == "lesson":   # the start of the first mission, in the maktab
		paths["lesson"] = "res://scripts/learning/mission_screen.gd"
		MissionSession.clear()
		MissionSession.start(Curriculum.MISSIONS[0], [])
	node.set_script(load(paths[name] if paths.has(name) else str(MissionScreen.ACTIVITIES[name])))
	if name == "lesson":
		node.set("mission", Curriculum.MISSIONS[0])
	elif name == "map":
		node.set("world_id", "letters")
	elif not paths.has(name):
		var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
		for pair in [["pool_override", pool], ["mission_mode", true], ["rounds_total", 3], ["activity_id", name], ["intro_line", "act_%s" % name]]:
			node.set(pair[0], pair[1])
	get_tree().root.add_child(node)
	await RenderingServer.frame_post_draw
	var load_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	var longest := await _settle(150)
	if name == "my_village":
		for found in node.find_children("*", "", true, false):
			if found.has_method("set_time"):
				found.call("set_time", "day")
	await _measure(name, load_ms, longest)
	node.queue_free()
	MissionSession.clear()
	await _frames(5)


## The way a child really opens things: a page over the home screen.
func _nested(name: String) -> void:
	var home := Control.new()
	var t0 := Time.get_ticks_usec()
	home.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	get_tree().root.add_child(home)
	await _settle(60)
	var hub := home.get_node("HomeHub")
	t0 = Time.get_ticks_usec()
	hub.call("_open_map", false)
	if name != "home_map":
		await _settle(30)
		t0 = Time.get_ticks_usec()
		var screen: Control = hub.call("_open_mission", Curriculum.MISSIONS[8])
		if name == "home_fishing":
			await _settle(40)
			t0 = Time.get_ticks_usec()
			screen.call("_launch_activity", "practice", "fishing")
	await RenderingServer.frame_post_draw
	var load_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	var longest := await _settle(120)
	await _measure(name, load_ms, longest)
	MissionSession.clear()
	home.queue_free()
	await _frames(5)


func _ride(name: String) -> void:
	AdventureMode.override_mode = RIDES[name][0]
	AdventureMode.override_place = RIDES[name][1]
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	# Each stage of the Letters map is a place of its own (ScenePlace).
	GameManager.current_listen_stage = {"ghat": 2, "sundarbans": 4, "fair": 5}.get(name, 1)
	GameManager.current_listen_level = 2
	var t0 := Time.get_ticks_usec()
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await get_tree().scene_changed
	await RenderingServer.frame_post_draw
	var load_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	var longest := await _settle(90)
	_skip_cards()
	longest = maxf(longest, await _settle(60))
	_skip_cards()
	await _settle(120)
	await _measure(name, load_ms, longest)
	var stand_in := Node.new()
	get_tree().root.add_child(stand_in)
	var old := get_tree().current_scene
	get_tree().current_scene = stand_in
	old.queue_free()
	await _frames(5)


## The new-letters card and the stage story stop the run: put them away.
func _skip_cards() -> void:
	for found in get_tree().current_scene.find_children("*", "Control", true, false):
		if is_instance_valid(found) and found.has_signal("finished"):
			found.emit_signal("finished")
			if is_instance_valid(found):
				found.queue_free()
	get_tree().paused = false


## Plays `count` frames and returns the longest one (ms): the hitch a child
## feels when the screen opens.
func _settle(count: int) -> float:
	var longest := 0.0
	var last := Time.get_ticks_usec()
	for i in count:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		longest = maxf(longest, float(now - last) / 1000.0)
		last = now
	return longest


func _viewports(node: Node, out: Array[Viewport]) -> void:
	if node is SubViewport or node is Window:
		out.append(node as Viewport)
	for child in node.get_children():
		_viewports(child, out)


func _measure(name: String, load_ms: float, longest: float) -> void:
	var views: Array[Viewport] = []
	_viewports(get_tree().root, views)
	for v in views:
		RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), true)
	await _frames(3)
	var frames := int(_arg("PERF_FRAMES", "240"))
	var sums := {"cpu": 0.0, "gpu": 0.0, "draws": 0.0, "objects": 0.0, "tris": 0.0}
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in frames:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append(float(now - last) / 1000.0)
		last = now
		for v in views:
			if is_instance_valid(v):
				sums["cpu"] += RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())
				sums["gpu"] += RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid())
		sums["cpu"] += RenderingServer.get_frame_setup_time_cpu()
		sums["draws"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		sums["objects"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
		sums["tris"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var total := 0.0
	for x in times:
		total += x
	times.sort()
	var n := float(frames)
	var mb := 1048576.0
	var row := "%s,%s,%s,%.0f,%.0f,%.2f,%.2f,%.2f,%.2f,%.2f,%.0f,%.0f,%.0f,%d,%.1f,%.1f,%.1f" % [_tag, name, GraphicsSettings.get_level(),
		load_ms, longest, total / n, sums["cpu"] / n, sums["gpu"] / n, times[int(n * 0.95)], times[-1],
		sums["draws"] / n, sums["objects"] / n, sums["tris"] / n, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / mb,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / mb,
		Performance.get_monitor(Performance.MEMORY_STATIC) / mb]
	_rows.append(row)
	print("PERFROW ", row)
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [_dir, _tag, name])
	_breakdown(name)
	if _arg("PERF_SPLIT") == "1":
		await _split(name)


## Where the draw calls go: the same view without shadows, then without 3D.
func _split(name: String) -> void:
	var all := await _draws()
	var suns: Array[Light3D] = []
	for found in get_tree().root.find_children("*", "Light3D", true, false):
		if (found as Light3D).shadow_enabled:
			suns.append(found)
			(found as Light3D).shadow_enabled = false
	var no_shadow := await _draws()
	for cam in get_tree().root.find_children("*", "Camera3D", true, false):
		(cam as Camera3D).cull_mask = 0
	var flat := await _draws()
	var line := "SPLIT %s total=%d shadows=%d world3d=%d ui2d=%d" % [name, all, all - no_shadow, no_shadow - flat, flat]
	_break.append(line)
	print(line)
	# The 2D things drawn with the most separate commands.
	var costs: Array = []
	for found in get_tree().root.find_children("*", "CanvasItem", true, false):
		var item := found as CanvasItem
		if not item.is_visible_in_tree() or item is SubViewportContainer:
			continue
		var before := item.self_modulate
		item.self_modulate = Color(1, 1, 1, 1)
		var rid := item.get_canvas_item()
		RenderingServer.canvas_item_clear(rid)
		var now := await _draws(1)
		costs.append([flat - now, _place_of(item)])
		flat = now
		item.self_modulate = before
	costs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for c in costs.slice(0, 12):
		if int(c[0]) > 2:
			_break.append("  2D %4d  %s" % c)
			print("  2D %4d  %s" % c)


func _draws(wait: int = 3) -> int:
	for i in wait:
		await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)


## Which things on screen cost the draw calls: every visible mesh in front of
## the camera, grouped by what it is; the same mesh drawn many times one by
## one is what batching can save.
func _breakdown(name: String) -> void:
	var by_group := {}
	var by_mesh := {}
	var canvas := 0
	for node in get_tree().root.find_children("*", "", true, false):
		if node is CanvasItem and (node as CanvasItem).is_visible_in_tree():
			canvas += 1
		if not (node is GeometryInstance3D) or not (node as GeometryInstance3D).is_visible_in_tree():
			continue
		var g := node as GeometryInstance3D
		var cam := g.get_viewport().get_camera_3d()
		if cam == null or not _in_view(cam, g):
			continue
		var surfaces := 1
		var mesh: Mesh = null
		if g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh
		if mesh != null:
			surfaces = mesh.get_surface_count()
		var cast := g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var key := "%s %s" % [g.get_class(), _place_of(g)]
		var e: Array = by_group.get(key, [0, 0, 0])
		by_group[key] = [int(e[0]) + 1, int(e[1]) + surfaces, int(e[2]) + (surfaces if cast else 0)]
		if g is MeshInstance3D and mesh != null:
			var mkey := mesh.resource_path if not mesh.resource_path.is_empty() else "%s#%d" % [mesh.get_class(), mesh.get_instance_id()]
			var m: Array = by_mesh.get(mkey, [0, surfaces, str(g.name)])
			by_mesh[mkey] = [int(m[0]) + 1, surfaces, m[2]]
	_break.append("== %s (visible 2D items: %d)" % [name, canvas])
	var keys := by_group.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return by_group[a][1] + by_group[a][2] > by_group[b][1] + by_group[b][2])
	for k in keys.slice(0, 40):
		_break.append("  %4d nodes %4d surfaces %4d casting  %s" % [by_group[k][0], by_group[k][1], by_group[k][2], k])
	keys = by_mesh.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return by_mesh[a][0] * by_mesh[a][1] > by_mesh[b][0] * by_mesh[b][1])
	_break.append("  -- same mesh drawn one by one:")
	for k in keys.slice(0, 15):
		if int(by_mesh[k][0]) > 1:
			_break.append("  %4d x %d surfaces  %s (%s)" % [by_mesh[k][0], by_mesh[k][1], str(k).get_file(), by_mesh[k][2]])


func _place_of(node: Node) -> String:
	var parts: Array[String] = []
	var at := node.get_parent()
	while at != null and parts.size() < 3 and at != get_tree().root:
		parts.push_front(_plain_name(at.name))
		at = at.get_parent()
	return "/".join(parts) + " : " + _plain_name(node.name)


func _plain_name(value: String) -> String:
	var out := ""
	for c in value:
		if not c.is_valid_int():
			out += c
	return out


func _in_view(cam: Camera3D, g: GeometryInstance3D) -> bool:
	var box := g.global_transform * g.get_aabb()
	if g.visibility_range_end > 0.0 and cam.global_position.distance_to(box.get_center()) > g.visibility_range_end + g.visibility_range_end_margin:
		return false
	for plane in cam.get_frustum():
		if plane.distance_to(box.get_support(-plane.normal)) > 0.0:
			return false
	return true


func _write(path: String, lines: Array[String]) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame
