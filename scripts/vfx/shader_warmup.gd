extends Node
## ShaderWarmup — Draws, once, everything that otherwise appears for the first
## time in the middle of a run: the coin burst and the village's wind, water,
## ground and wing-beat shaders (NatureFX).
##
## The phone uses the Compatibility (OpenGL) renderer, which compiles a shader
## the first time something is drawn with it. Doing that mid-run is the short
## freeze at the first blast or the first river. Here a tiny off-screen
## SubViewport, sharing the game's World3D (same sun, shadows, fog), renders
## those objects far below the level for a few frames while the scene fades
## in from black, so the compile happens before play. Nothing is visible to
## the player and the main camera never sees it.
##
## Added by WorldGenerator; frees itself when done.

const CoinVFXScript = preload("res://scripts/vfx/coin_vfx.gd")
const NatureFXScript = preload("res://scripts/world/nature_fx.gd")

const WARMUP_ORIGIN: Vector3 = Vector3(0.0, -1000.0, 0.0)
const RENDER_FRAMES: int = 8
const LIFETIME: float = 1.2  # coin burst and blast nodes finish their timers
const SPACING: float = 1.6

var generator: Node = null

var _viewport: SubViewport = null
var _content: Node3D = null
var _slot: int = 0


func _ready() -> void:
	# Wait one frame so the player and its camera are ready.
	call_deferred("_run")


func _run() -> void:
	_viewport = SubViewport.new()
	_viewport.name = "WarmupViewport"
	_viewport.size = Vector2i(96, 96)
	_viewport.own_world_3d = false  # share the game's World3D
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.audio_listener_enable_3d = false
	add_child(_viewport)

	_content = Node3D.new()
	_content.name = "WarmupContent"
	_viewport.add_child(_content)
	_content.global_position = WARMUP_ORIGIN

	_add_items()

	var camera := Camera3D.new()
	camera.name = "WarmupCamera"
	_viewport.add_child(camera)
	var width: float = maxf(float(_slot) * SPACING, 4.0)
	var center := WARMUP_ORIGIN + Vector3(width * 0.5 - SPACING * 0.5, 0.6, 0.0)
	camera.global_position = center + Vector3(0.0, 2.5, width * 0.9 + 3.0)
	camera.look_at(center, Vector3.UP)
	camera.current = true

	if GameManager.is_cyberprank_theme():
		# Cyber roads have point lights, so effects there are also drawn in
		# the extra point-light pass; compile that variant too.
		var light := OmniLight3D.new()
		light.omni_range = width + 6.0
		light.light_energy = 0.5
		light.position = Vector3(width * 0.5, 2.0, 1.0)
		_content.add_child(light)

	for i in RENDER_FRAMES:
		await get_tree().process_frame
	if is_instance_valid(_viewport):
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	await get_tree().create_timer(LIFETIME).timeout
	queue_free()


func _place(node: Node3D, scale_value: float = 1.0) -> void:
	if node == null:
		return
	node.position = Vector3(float(_slot) * SPACING, 0.0, 0.0)
	node.scale *= scale_value
	_content.add_child(node)
	_slot += 1


func _add_items() -> void:
	# Coin pickup burst.
	var coin_burst := Node3D.new()
	coin_burst.set_script(CoinVFXScript)
	_place(coin_burst)
	coin_burst.call("_emit")

	# Village shaders: wind props, rice, pond water, painted ground, birds
	# and butterflies (only those the graphics level uses).
	for node in NatureFXScript.build_warmup_nodes():
		_place(node)
