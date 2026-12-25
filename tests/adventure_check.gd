extends Node
## Adventure-mode check (not part of the game; left out of every export).
## Plays a real letters level in each travel mode (car, bike, boat and the
## runner), one after the other in one go, and checks with the game's own
## code: the right vehicle and place are built, lane changes (cards and a
## screen tap), the jump (or no jump and a paddle push in a boat), a bump
## or a floating log on the path, the floating letter cards, right and
## wrong answers, the Arabic voice lowering the background, the same speed
## in every mode (no vehicle makes learning easier), and the saved garage.
## Prints one "CHECK" line per item and "adventure_check: N passed, M failed".
## Run: godot --rendering-method gl_compatibility --path . res://tests/adventure_check.tscn
## Env ADV_MODES="car:marine_drive,boat:haor" picks the modes (default: all), ADV_RIDE=pickup the ride.

const PathBumpScript = preload("res://scripts/world/path_bump.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")

const DEFAULT_MODES := "car:marine_drive,bike:tea_garden,boat:guava_canal,boat:haor,runner:,plane:"

var _passed: int = 0
var _failed: int = 0
var _player: Node3D
var _results: Array = []
var _questions: Array = []
var _bumped: int = 0
var _ducked_seen: bool = false
var _speeds: Dictionary = {}
## The letters must stay readable: points on the child's ride, and the worst
## share of a card they hid while the row was still to be read.
const READ_FROM := -35.0
const READ_TO := -5.0
const HIDDEN_LIMIT := 0.10
var _ride_points: Array = []
var _hidden: float = 0.0
var _hidden_at: String = ""
var _looks: int = 0


func _ready() -> void:
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _physics_seconds(t: float) -> void:
	var left := t
	while left > 0.0:
		await get_tree().physics_frame
		if not get_tree().paused:
			left -= 1.0 / Engine.physics_ticks_per_second


func _process(_delta: float) -> void:
	if AudioManager.is_voice_ducked():
		_ducked_seen = true
	if not _ride_points.is_empty() and Engine.get_process_frames() % 3 == 0:
		_watch_letters()


## Points spread evenly over the ride's (or the runner's) meshes.
func _collect_ride_points() -> void:
	_ride_points.clear()
	_hidden = 0.0
	_hidden_at = ""
	_looks = 0
	for node in _player.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh.mesh == null or not mesh.is_visible_in_tree() or mesh.get_aabb().size.y < 0.05:
			continue
		var faces := mesh.mesh.get_faces()
		var points := PackedVector3Array()
		for i in range(0, faces.size() - 2, 3):
			var a := mesh.to_global(faces[i])
			var area := (mesh.to_global(faces[i + 1]) - a).cross(mesh.to_global(faces[i + 2]) - a).length()
			for n in ceili(area * 60.0):
				var u := randf()
				var v := randf() * (1.0 - u)
				points.append(faces[i] + (faces[i + 1] - faces[i]) * u + (faces[i + 2] - faces[i]) * v)
		_ride_points.append([mesh, points])


## Every card in reading distance: how many of its 8 x 6 squares lie behind
## the ride, seen from the game's camera?
func _watch_letters() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or not is_instance_valid(_player) or not _player.is_inside_tree():
		return
	var seen := PackedVector2Array()
	for row in get_tree().get_nodes_in_group("listen_gate_rows"):
		var z: float = (row as Node3D).global_position.z
		if z < READ_FROM or z > READ_TO:
			continue
		if seen.is_empty():
			for part: Array in _ride_points:
				if not is_instance_valid(part[0]):
					return
				var at: Transform3D = (part[0] as MeshInstance3D).global_transform
				for point: Vector3 in part[1]:
					seen.append(camera.unproject_position(at * point))
		_looks += 1
		for card: Node3D in row.get("_cards"):
			if card == null:
				continue
			var a := camera.unproject_position(card.to_global(Vector3(-0.87, 0.67, 0.05)))
			var b := camera.unproject_position(card.to_global(Vector3(0.87, -0.67, 0.05)))
			var cells := {}
			for p in seen:
				var at := (p - a) / (b - a)
				if at.x >= 0.0 and at.x < 1.0 and at.y >= 0.0 and at.y < 1.0:
					cells[Vector2i(int(at.x * 8.0), int(at.y * 6.0))] = true
			var share := cells.size() / 48.0
			if share > _hidden:
				_hidden = share
				_hidden_at = "card x=%.0f at %.0f m, ride x=%.1f" % [card.global_position.x, -z, _player.global_position.x]


func _run() -> void:
	var list := OS.get_environment("ADV_MODES")
	if list.is_empty():
		list = DEFAULT_MODES
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	PlayDifficulty.set_id("medium")
	_check_garage_save()
	for item in list.split(","):
		var parts := item.split(":")
		VehicleCatalog.override_vehicle = OS.get_environment("ADV_RIDE")   # (one of the garage's rides)
		await _play_mode(parts[0], parts[1] if parts.size() > 1 else "")
		VehicleCatalog.override_vehicle = ""
	_check_same_speed()
	AdventureMode.set_mode(AdventureMode.RUNNER)
	print("adventure_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


## The garage choice and look are saved and read back; a locked vehicle
## cannot be picked; vehicles open with letter stars only.
func _check_garage_save() -> void:
	VehicleCatalog.select(AdventureMode.BOAT, "painted")
	VehicleCatalog.set_look(AdventureMode.BOAT, "painted", "color", 4)
	VehicleCatalog.set_look(AdventureMode.BOAT, "painted", "sticker", "moon")
	var look := VehicleCatalog.get_look(AdventureMode.BOAT, "painted")
	_check("garage saves the boat", VehicleCatalog.get_selected(AdventureMode.BOAT) == "painted"
		and int(look["color_index"]) == 4 and str(look["sticker"]) == "moon")
	var stars := VehicleCatalog.total_stars()
	var locked_ok := true
	for mode: String in [AdventureMode.CAR, AdventureMode.BIKE, AdventureMode.BOAT]:
		for info: Dictionary in VehicleCatalog.get_vehicles(mode):
			var open := VehicleCatalog.is_unlocked(mode, str(info["id"]))
			if open != (stars >= int(info["stars"])):
				locked_ok = false
	_check("vehicles open with letter stars", locked_ok, "stars=%d" % stars)
	var top: Dictionary = VehicleCatalog.get_vehicles(AdventureMode.CAR).back()
	if not VehicleCatalog.is_unlocked(AdventureMode.CAR, str(top["id"])):
		VehicleCatalog.select(AdventureMode.CAR, str(top["id"]))
		_check("a locked vehicle is not picked", VehicleCatalog.get_selected(AdventureMode.CAR) != str(top["id"]))
	AdventureMode.set_mode(AdventureMode.BOAT)
	AdventureMode.set_place(AdventureMode.BOAT, "haor")
	_check("mode and place are saved", str(SaveManager.get_setting(AdventureMode.MODE_KEY, "")) == "boat"
		and AdventureMode.get_place(AdventureMode.BOAT) == "haor")
	VehicleCatalog.select(AdventureMode.BOAT, "dingi")


func _play_mode(mode: String, place: String) -> void:
	var tag := mode if place.is_empty() else "%s/%s" % [mode, place]
	print("--- %s ---" % tag)
	AdventureMode.set_mode(mode)
	if not place.is_empty():
		AdventureMode.set_place(mode, place)
	_results.clear()
	_questions.clear()
	_bumped = 0
	_ducked_seen = false
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 2
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _seconds(1.5)
	for i in 40:
		if GameManager.is_playing():
			break
		await _seconds(0.1)
	await _seconds(0.3)
	# (The new-letters card may hold the run now: the world shows behind it.)
	var drawn := 0
	for found in get_tree().current_scene.find_children("*", "MultiMeshInstance3D", true, false):
		if (found as Node3D).is_visible_in_tree() and (found as MultiMeshInstance3D).multimesh.visible_instance_count > 0:
			drawn += 1
	_check("%s: the road and its scenery show from the start" % tag, drawn >= 5, "kinds=%d paused=%s" % [drawn, get_tree().paused])
	_skip_cards()
	await _seconds(1.0)
	_skip_cards()
	# The player of this level (not one left over from the level before).
	_player = null
	for node in get_tree().get_nodes_in_group("player"):
		if node.is_inside_tree() and get_tree().current_scene.is_ancestor_of(node) and not node.is_queued_for_deletion():
			_player = node as Node3D
	var stale := 0
	for node in get_tree().get_nodes_in_group("player"):
		if node != _player:
			stale += 1
	if stale > 0:
		print("NOTE %d player node(s) from an earlier level still in the group" % stale)
	_check("%s: run starts" % tag, _player != null and GameManager.is_playing())
	if _player == null:
		return
	var rig: Variant = _player.get("plane_rig" if mode == AdventureMode.PLANE else "vehicle_rig")
	if mode == AdventureMode.RUNNER:
		_check("%s: no vehicle" % tag, rig == null)
	else:
		_check("%s: vehicle built" % tag, rig != null and (rig as Node).get("model" if mode == AdventureMode.PLANE else "vehicle") != null)
	if not place.is_empty():
		var want := str(AdventureMode.PLACES[place]["scene"])
		_check("%s: place is %s" % [tag, want], ScenePlace.current_place() == want, "got %s" % ScenePlace.current_place())
	_collect_ride_points()
	var sign_ok := mode == AdventureMode.RUNNER or AdventureMode.sign_text() == AdventureMode.get_place_name(place)
	_check("%s: place sign" % tag, sign_ok)

	ListenManager.answer_result.connect(_on_result)
	ListenManager.question_changed.connect(_on_question)
	_player.connect("bumped", _on_bumped)

	# Lanes: from the HUD cards and from a tap on the screen.
	ListenManager.request_lane(0)
	await _physics_seconds(0.5)
	_check("%s: card lane change" % tag, absf(_player.global_position.x + 2.0) < 0.15, "x=%.2f" % _player.global_position.x)
	var size := get_viewport().get_visible_rect().size
	_tap(Vector2(size.x * 0.88, size.y * 0.45))
	await _physics_seconds(0.5)
	_check("%s: tap lane change" % tag, int(_player.get("current_lane")) == 1)

	# Jump, or none in a boat (a boat steers round things).
	# (A child presses again if the first press lands between two path
	# pieces; up to three presses.)
	var waited := 0.0
	while not GameManager.is_playing() and waited < 6.0:
		await _seconds(0.2)
		waited += 0.2
		_skip_cards()
	var top := 0.0
	for press in 3:
		_player.call("listen_jump")
		var t := 0.0
		while t < 1.0:
			await get_tree().physics_frame
			t += 1.0 / Engine.physics_ticks_per_second
			top = maxf(top, _player.global_position.y)
		if top > 0.5 or mode == AdventureMode.BOAT:
			break
	if mode == AdventureMode.PLANE:
		_check("%s: keeps its height" % tag, top > 3.5 and top < 4.3, "top=%.2f" % top)
	elif mode == AdventureMode.BOAT:
		_check("%s: no jump on water" % tag, top < 0.35, "top=%.2f" % top)
		(rig as Node).call("paddle_boost")
		_check("%s: paddle push keeps speed fair" % tag, GameManager.is_playing())
	else:
		_check("%s: jump" % tag, top > 1.0 and top < 3.2, "top=%.2f paused=%s grounded=%s playing=%s waited=%.1f" % [top, get_tree().paused, _player.get("is_grounded"), GameManager.is_playing(), waited])
	await _physics_seconds(0.8)

	# Something on the path: a gentle slow-down, the run goes on.
	_speeds[tag] = GameManager.current_speed
	if mode != AdventureMode.PLANE:   # nothing lies on the plane's way
		var kind := PathBumpScript.LOG if mode == AdventureMode.BOAT else "hay"
		var before: float = GameManager.current_speed
		await _roll_bump(kind)
		_check("%s: %s is felt" % [tag, kind], _bumped >= 1, "bumped=%d" % _bumped)
		_check("%s: %s is gentle" % [tag, kind], GameManager.is_playing() and GameManager.current_speed >= before - 1.9,
			"speed %.1f -> %.1f" % [before, GameManager.current_speed])
	await _seconds(1.0)

	# Floating letter cards: two right answers, then one wrong one.
	var answered := 0
	var wait := 0.0
	var cards_seen := false
	var first := _results.size()
	var last_q: Dictionary = {}
	while answered < 3 and wait < 60.0:
		if not cards_seen:
			for row in get_tree().get_nodes_in_group("listen_gate_rows"):
				if (row as Node).find_child("Card", true, false) != null:
					cards_seen = true
		var q: Dictionary = ListenManager.get("_current_question")
		if not q.is_empty() and q != last_q:
			last_q = q
			var lane: int = int(q.get("correct_lane", 1))
			if answered == 2:
				lane = (lane + 1) % 3
				if str((q["letters"][lane] as Dictionary).get("id", "")).is_empty():
					lane = (lane + 1) % 3
			await _seconds(0.3)
			ListenManager.request_lane(lane)
			var count_before := _results.size()
			while _results.size() <= count_before and wait < 60.0:
				await _seconds(0.1)
				wait += 0.1
			answered += 1
		else:
			await _seconds(0.1)
			wait += 0.1
	var got: Array = _results.slice(first)
	_check("%s: floating letter cards" % tag, cards_seen)
	_check("%s: three letters answered" % tag, got.size() >= 3, "results=%d" % got.size())
	if got.size() >= 3:
		_check("%s: right letters count" % tag, bool(got[0][0]) and bool(got[1][0]), str(got))
		_check("%s: wrong letter is soft" % tag, not bool(got[2][0]) and GameManager.is_playing(), str(got))
	_check("%s: voice lowers the background" % tag, _ducked_seen)
	_check("%s: the ride never hides a letter" % tag, _looks > 30 and _hidden <= HIDDEN_LIMIT,
		"at most %d%% of a card (%s), %d looks" % [roundi(_hidden * 100.0), _hidden_at, _looks])
	_ride_points.clear()

	ListenManager.answer_result.disconnect(_on_result)
	ListenManager.question_changed.disconnect(_on_question)


## Every mode runs at the same speed: a vehicle is only a new look.
func _check_same_speed() -> void:
	var values: Array = _speeds.values()
	if values.size() < 2:
		return
	var low: float = values.min()
	var high: float = values.max()
	_check("same speed in every mode", high - low < 0.6, str(_speeds))


func _on_result(correct: bool, chosen: int, right: int) -> void:
	_results.append([correct, chosen, right])


func _on_question(q: Dictionary) -> void:
	if not q.is_empty():
		_questions.append(q)


func _on_bumped() -> void:
	_bumped += 1


func _roll_bump(kind: String) -> void:
	var bump := Node3D.new()
	bump.set_script(PathBumpScript)
	bump.set("kind", kind)
	get_tree().current_scene.add_child(bump)
	bump.global_position = Vector3(_player.global_position.x, 0.0, -9.0)
	var t := 0.0
	while is_instance_valid(bump) and bump.global_position.z < 3.0 and t < 4.0:
		await get_tree().physics_frame
		var dt := 1.0 / Engine.physics_ticks_per_second
		t += dt
		bump.global_position.z += GameManager.current_speed * dt
	if is_instance_valid(bump):
		bump.queue_free()


func _tap(pos: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.position = pos
	down.pressed = true
	Input.parse_input_event(down)
	var up := InputEventScreenTouch.new()
	up.position = pos
	up.pressed = false
	Input.parse_input_event(up)


func _find_listen_hud(node: Node) -> Node:
	if node == null:
		return null
	if node.has_method("_show_level_panel"):
		return node
	for child in node.get_children():
		var found := _find_listen_hud(child)
		if found:
			return found
	return null


func _skip_cards() -> void:
	var hud := _find_listen_hud(get_tree().current_scene)
	if hud:
		for child in hud.get_children():
			if child.has_signal("finished"):
				child.emit_signal("finished")
				if is_instance_valid(child):
					child.queue_free()
	if get_tree().paused and GameManager.is_playing():
		get_tree().paused = false
