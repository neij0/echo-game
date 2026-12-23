extends Node
## Headless checks of the atmosphere looks (AtmosphereLook, Atmosphere,
## AtmosphereZone) in the real game.tscn, Ocean level 1:
## the game shows its own look by default; every look goes on and off without
## a trace (Environment, shaders, shared resources); no look can light the
## dark more than the game's own (world ambient per stage, brightness, boss
## darkness; the grade; sonar reach and timing); vignette and grain exist only
## while used; and the zones: both players entering, one in each zone, going
## back and forth on the border, separating and reuniting, a restart, both
## down, another level, no jumps, nothing left behind.
## godot --headless --path . --fixed-fps 60 res://tools/test_atmosphere.tscn
## Exits with 1 when a check fails.

const LOOK_FILES: Array[String] = ["res://worlds/ocean/atmosphere/deep_calm.tres",
	"res://worlds/ocean/atmosphere/cinematic_abyss.tres", "res://worlds/ocean/atmosphere/bioluminescent.tres"]
const ZONE_FILES: Array[String] = ["res://worlds/ocean/atmosphere/level_1_1_open_water.tres",
	"res://worlds/ocean/atmosphere/level_1_1_rock_tunnels.tres"]
const WATCHED_PARAMETERS: Array[String] = ["wave_color", "wave_rest_color", "wave_rest_by_age", "wave_rest_by_distance",
	"mist_color", "mist_glow", "mist_linger", "life_color", "life_glow", "wave_energy", "wave_fade", "wave_peak",
	"wave_rest", "world_ambient_color", "world_ambient_energy", "world_ambient_fog_begin", "world_ambient_fog_end",
	"density", "color", "base_color"]
## Largest change of the glow / tint values allowed in one frame of a blend.
const LARGEST_STEP: float = 0.03

var _failures: int = 0
var _checks: int = 0
var _game: Node3D
var _stage: StageManager
var _builder: LevelBuilder
var _darkness: Darkness
var _sonar: Sonar
var _atmosphere: Atmosphere
var _echo: Player
var _guardian: Player


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	print("")
	print("TEST ATMOSPHERE")
	Game.started_from_menu = false
	_game = GameSceneLoader.instantiate(SaveData.Mode.CALM)
	_builder = _game.get_node("LevelBuilder") as LevelBuilder
	_builder.forced_seed = 4242
	add_child(_game)
	_stage = _game.get_node("StageManager") as StageManager
	_atmosphere = Atmosphere.find(get_tree())
	_darkness = Darkness.find(get_tree())
	_sonar = Sonar.find(get_tree())
	await _seconds(1.0)
	for player: Player in _stage.players:
		player.health.make_invulnerable(6000.0)
		if player.player_number == 1:
			_echo = player
		else:
			_guardian = player
	for creature: Creature in _builder.get_creatures():
		creature.process_mode = Node.PROCESS_MODE_DISABLED
	_test_default()
	await _test_on_and_off()
	_test_never_brighter()
	await _test_screen_effects()
	await _test_zones()
	await _test_level_changes()
	print("")
	print("%d checks, %d failed" % [_checks, _failures])
	print("RESULT: ", "ATMOSPHERE OK" if _failures == 0 else "ATMOSPHERE FAIL")
	get_tree().quit(0 if _failures == 0 else 1)


# --- Looks --------------------------------------------------------------------------

func _test_default() -> void:
	print("- the game's own look is the default")
	_check(_atmosphere != null and _atmosphere.look == null and _atmosphere.zones.is_empty(), "game.tscn sets no look and no zones")
	_check(get_tree().get_nodes_in_group("darkness").size() == 1 and _game.find_children("*", "WorldEnvironment", true, false).size() == 1,
		"one WorldEnvironment")
	var environment: Environment = _darkness.environment
	_check(not environment.adjustment_enabled and environment.tonemap_exposure == 1.0 and environment.volumetric_fog_ambient_inject == 0.0,
		"no grade, exposure 1, no ambient in the fog")
	_check(environment.volumetric_fog_albedo == _darkness.fog_color and is_equal_approx(environment.glow_bloom, _darkness.glow_bloom),
		"the Environment holds Darkness' own values")


func _test_on_and_off() -> void:
	print("- every look goes on and off without a trace")
	var before: Dictionary = _snapshot()
	var world_look: WorldLook = _builder.world.look
	var shared_before: Array = [world_look.haze_density, world_look.haze_color,
		world_look.floor_material.get_shader_parameter("base_color"), world_look.rock_material.get_shader_parameter("base_color"),
		_builder.world.world_ambient_color, _builder.world.world_ambient_energy]
	for file: String in LOOK_FILES:
		var look := load(file) as AtmosphereLook
		var file_before: Array = _values(look)
		_atmosphere.look = look
		await _seconds(_atmosphere.transition_time * 0.5)
		_check(_atmosphere.is_blending() and _snapshot() != before, "%s fades in" % file.get_file())
		await _seconds(_atmosphere.transition_time)
		_check(not _atmosphere.is_blending() and is_equal_approx(_darkness.environment.glow_intensity, look.glow_intensity), "  and is shown")
		_check(_darkness.environment.tonemap_exposure == 1.0 and _darkness.camera_attributes == null, "  no change of exposure")
		_atmosphere.look = null
		await _seconds(_atmosphere.transition_time + 0.3)
		var differences: PackedStringArray = _differences(before, _snapshot())
		_check(differences.is_empty(), "  removed: every value is back %s" % ", ".join(differences))
		_check(_values(look) == file_before, "  the look's own values are untouched")
	_check([world_look.haze_density, world_look.haze_color, world_look.floor_material.get_shader_parameter("base_color"),
		world_look.rock_material.get_shader_parameter("base_color"), _builder.world.world_ambient_color,
		_builder.world.world_ambient_energy] == shared_before, "the world's shared resources are untouched")


func _test_never_brighter() -> void:
	print("- no look lights the dark more than the game's own")
	var brightness: float = Game.brightness
	var reach: float = (_echo.get_node("Pulse") as PulseAbility).get_radius()
	var lifetime: float = _sonar.get_lifetime(0.8)
	for file: String in LOOK_FILES:
		var look := load(file) as AtmosphereLook
		var fine: bool = true
		var same_share: bool = true
		for stage: StageDefinition in _builder.world.stages:
			for level: float in [Game.min_brightness, 1.0, Game.max_brightness]:
				for extra: float in [0.0, 0.6, 1.0]:
					Game.brightness = level
					_darkness.apply_stage(stage)
					_darkness.set_extra_darkness(extra)
					_atmosphere.look = null
					_atmosphere.apply_now()
					var own: float = _ambient_light()
					var own_energy: float = _darkness.get_world_energy()
					_atmosphere.look = look
					_atmosphere.apply_now()
					fine = fine and _ambient_light() <= own + 0.00001
					same_share = same_share and is_equal_approx(_darkness.get_world_energy(), own_energy * look.world_share)
		_check(fine, "%s: the world ambient is never brighter (3 stages x 3 brightness x 3 boss darkness)" % file.get_file())
		_check(same_share, "  stage, Brightness and boss darkness scale it exactly as before")
		_check(_parameter("world_ambient_fog_end") <= _darkness.world_fog_end and _parameter("world_ambient_fog_begin") <= _darkness.world_fog_begin,
			"  and it reaches no farther")
		var dark_only: bool = look.grade(0.0) == Color(0.0, 0.0, 0.0)
		var last := Color(0.0, 0.0, 0.0)
		var rising: bool = true
		for i: int in 256:
			var x: float = i / 255.0
			var graded: Color = look.grade(x)
			rising = rising and graded.r >= last.r and graded.g >= last.g and graded.b >= last.b
			last = graded
			if x <= look.contrast_pivot:
				dark_only = dark_only and maxf(graded.r, maxf(graded.g, graded.b)) <= x + 0.00001
		_check(dark_only and rising, "  the grade keeps black black, never lifts a dark tone, never folds")
		_check(absf(_lum(_parameter("wave_color")) - _lum(_sonar.wave_color)) < 0.002
			and absf(_lum(_parameter("wave_rest_color")) - _lum(_sonar.wave_color)) < 0.002, "  the pulse is as bright as before, only its hue changes")
		_check(_parameter("wave_energy") == _sonar.wave_energy and _parameter("wave_fade") == _sonar.wave_fade
			and (_echo.get_node("Pulse") as PulseAbility).get_radius() == reach and _sonar.get_lifetime(0.8) == lifetime,
			"  its strength, reach and timing are the same")
		_check(look.vignette == 0.0 and look.grain == 0.0, "  vignette and grain are off")
	Game.brightness = brightness
	_darkness.apply_stage(_builder.world.get_stage(0))
	_darkness.set_extra_darkness(0.0)
	_atmosphere.look = null
	_atmosphere.apply_now()


func _test_screen_effects() -> void:
	print("- vignette and grain exist only while used")
	_check(_atmosphere.get_child_count() == 0, "nothing extra is drawn without them")
	var look := (load(LOOK_FILES[1]) as AtmosphereLook).duplicate() as AtmosphereLook
	look.vignette = 0.3
	_atmosphere.look = look
	_atmosphere.apply_now()
	var layer := _atmosphere.get_child(0) as CanvasLayer if _atmosphere.get_child_count() > 0 else null
	_check(layer != null and layer.layer < (_game.get_node("Hud") as CanvasLayer).layer, "the vignette is under the HUD and the hurt vignette")
	_atmosphere.look = null
	_atmosphere.apply_now()
	await _frames(2)
	_check(_atmosphere.get_child_count() == 0, "and gone afterwards")


# --- Zones --------------------------------------------------------------------------

func _test_zones() -> void:
	print("- two zones in Ocean level 1")
	var before: Dictionary = _snapshot()
	var water := load(ZONE_FILES[0]) as AtmosphereZone
	var tunnels := load(ZONE_FILES[1]) as AtmosphereZone
	_atmosphere.zones.assign([water, tunnels])
	var border: float = _builder.world.room_size * _builder.world.units_per_pixel
	var x: float = border * 0.5
	await _put(Vector3(x, 0.0, border - 8.0), Vector3(x + 1.0, 0.0, border - 8.0))
	_atmosphere.snap()
	await _frames(3)
	_check(_atmosphere.get_zone() == water and not _atmosphere.is_blending(), "both in the first zone: its look, at once after a snap")

	# Both swim across: one change, smooth, over the transition time.
	var step: float = await _drift(Vector3(x, 0.0, border + 8.0), Vector3(x + 1.0, 0.0, border + 8.0), 3.2)
	_check(_atmosphere.get_zone() == tunnels, "both enter the second zone")
	_check(step <= LARGEST_STEP, "  without a jump (largest step per frame %.4f)" % step)
	await _seconds(_atmosphere.transition_time + 0.2)
	_check(not _atmosphere.is_blending() and _atmosphere.get_target() == tunnels.look, "  and its look settles")

	# One in each zone: the middle between them decides, once.
	await _drift(Vector3(x, 0.0, border - 6.0), Vector3(x + 1.0, 0.0, border + 9.0), 3.0)
	await _seconds(1.5)
	var zone_apart: AtmosphereZone = _atmosphere.get_zone()
	var changes: int = await _count_changes(3.0)
	_check(zone_apart == tunnels and changes == 0, "players in different zones (middle 1.5 past the border): one steady look")
	await _drift(Vector3(x, 0.0, border - 9.0), Vector3(x + 1.0, 0.0, border - 7.0), 3.0)
	await _seconds(_atmosphere.transition_time + 0.5)
	_check(_atmosphere.get_zone() == water and not _atmosphere.is_blending(), "reunited in the first zone: its look")

	# Back and forth on the border, inside the hysteresis: nothing changes.
	await _drift(Vector3(x, 0.0, border - 1.0), Vector3(x + 1.0, 0.0, border - 1.0), 1.5)
	await _seconds(1.0)
	var flips: int = 0
	var zone: AtmosphereZone = _atmosphere.get_zone()
	for i: int in 6:
		var side: float = 1.0 if i % 2 == 0 else -1.0
		await _drift(Vector3(x, 0.0, border + side), Vector3(x + 1.0, 0.0, border + side), 0.6)
		if _atmosphere.get_zone() != zone:
			zone = _atmosphere.get_zone()
			flips += 1
	_check(flips == 0, "hovering 1 unit round the border: %d changes" % flips)
	# Wide crossings, turning back before a change is done: still no jump.
	var largest: float = 0.0
	for i: int in 5:
		var side: float = 5.0 if i % 2 == 0 else -5.0
		largest = maxf(largest, await _drift(Vector3(x, 0.0, border + side), Vector3(x + 1.0, 0.0, border + side), 1.2))
	_check(largest <= LARGEST_STEP, "crossing again and again mid-change: no jump (largest step %.4f)" % largest)

	# Boss darkness on top of a zone's look.
	var energy: float = _darkness.get_world_energy()
	_darkness.set_extra_darkness(0.5)
	_check(is_equal_approx(_darkness.get_world_energy(), energy * 0.5), "boss darkness still works inside a zone")
	_darkness.set_extra_darkness(0.0)

	_atmosphere.zones.clear()
	await _seconds(_atmosphere.transition_time + 0.3)
	var differences: PackedStringArray = _differences(before, _snapshot())
	_check(differences.is_empty(), "zones removed: every value is back %s" % ", ".join(differences))


func _test_level_changes() -> void:
	print("- restart, defeat and the next level")
	_atmosphere.zones.assign([load(ZONE_FILES[0]), load(ZONE_FILES[1])])
	var border: float = _builder.world.room_size * _builder.world.units_per_pixel
	await _put(Vector3(border * 0.5, 0.0, border + 8.0), Vector3(border * 0.5 + 1.0, 0.0, border + 8.0))
	await _seconds(3.5)
	_check(_atmosphere.get_zone() == _atmosphere.zones[1], "in the second zone")
	_stage.restart_level()
	await _frames(3)
	_check(_atmosphere.get_zone() == _atmosphere.zones[0] and not _atmosphere.is_blending(), "restart: the start room's look at once, nothing left of the other")
	await _put(Vector3(border * 0.5, 0.0, border + 8.0), Vector3(border * 0.5 + 1.0, 0.0, border + 8.0))
	await _seconds(1.0)
	for player: Player in _stage.players:
		player.health.down(PlayerHealth.Cause.CREATURE)
	await _seconds(0.5)
	_stage._retry()
	await _frames(3)
	_check(_atmosphere.get_zone() == _atmosphere.zones[0] and not _atmosphere.is_blending(), "both down mid-change, retry: the start room's look at once")
	_stage._start_level(1)
	await _frames(3)
	_check(_atmosphere.get_zone() == null and _atmosphere.get_target() == null and not _atmosphere.is_blending(),
		"the next level has none of level 1's zones: the game's own look")
	_check(not _darkness.environment.adjustment_enabled and is_equal_approx(_darkness.environment.glow_bloom, _darkness.glow_bloom), "  with its own values")


# --- Helpers ------------------------------------------------------------------------

func _put(echo_at: Vector3, guardian_at: Vector3) -> void:
	for pair: Array in [[_echo, echo_at], [_guardian, guardian_at]]:
		(pair[0] as Player).global_position = pair[1]
		(pair[0] as Player).reset_physics_interpolation()
	SharedCamera.find(get_tree()).snap_to_players()
	await _frames(2)


## Moves both players in a straight line; returns the largest change of the
## shown values in one frame.
func _drift(echo_to: Vector3, guardian_to: Vector3, seconds: float) -> float:
	var echo_from: Vector3 = _echo.global_position
	var guardian_from: Vector3 = _guardian.global_position
	var frames: int = roundi(seconds * 60.0)
	var largest: float = 0.0
	var last: PackedFloat32Array = _shown_values()
	for i: int in frames:
		var share: float = float(i + 1) / frames
		_echo.global_position = echo_from.lerp(echo_to, share)
		_guardian.global_position = guardian_from.lerp(guardian_to, share)
		await get_tree().process_frame
		var now: PackedFloat32Array = _shown_values()
		for k: int in now.size():
			largest = maxf(largest, absf(now[k] - last[k]))
		last = now
	return largest


func _count_changes(seconds: float) -> int:
	var changes: int = 0
	var zone: AtmosphereZone = _atmosphere.get_zone()
	for i: int in roundi(seconds * 60.0):
		await get_tree().process_frame
		if _atmosphere.get_zone() != zone:
			zone = _atmosphere.get_zone()
			changes += 1
	return changes


func _shown_values() -> PackedFloat32Array:
	var environment: Environment = _darkness.environment
	var fog: Color = environment.volumetric_fog_albedo
	var ambient: Color = _parameter("world_ambient_color")
	return PackedFloat32Array([environment.glow_intensity, environment.glow_bloom, environment.adjustment_saturation, fog.r, fog.g, fog.b,
		ambient.r, ambient.g, ambient.b, _parameter("world_ambient_energy"), _parameter("wave_rest_by_age") * 0.5])


func _material() -> ShaderMaterial:
	return _builder._natural_floor_material


func _parameter(parameter: String) -> Variant:
	return _material().get_shader_parameter(parameter)


## Brightness of the world ambient on the ground right now.
func _ambient_light() -> float:
	return _lum(_parameter("world_ambient_color")) * float(_parameter("world_ambient_energy"))


static func _lum(color: Color) -> float:
	return color.srgb_to_linear().get_luminance()


func _values(look: AtmosphereLook) -> Array:
	var values: Array = []
	for field: String in AtmosphereLook.fields():
		values.append(look.get(field))
	return values


## Everything a look can change: the Environment and every shader's values.
func _snapshot() -> Dictionary:
	var values: Dictionary = {}
	for property: Dictionary in _darkness.environment.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_STORAGE:
			values["environment " + str(property["name"])] = _darkness.environment.get(property["name"])
	var materials: Dictionary[String, ShaderMaterial] = {"floor": _builder._natural_floor_material, "rock": _builder._natural_rock_material,
		"outer": _builder._natural_outer_material, "haze": _builder._haze.material as ShaderMaterial, "classic floor": _builder._floor_material}
	for material_name: String in materials:
		for parameter: String in WATCHED_PARAMETERS:
			values["%s %s" % [material_name, parameter]] = materials[material_name].get_shader_parameter(parameter)
	return values


static func _differences(a: Dictionary, b: Dictionary) -> PackedStringArray:
	var differences := PackedStringArray()
	for key: String in a:
		if a[key] != b[key]:
			differences.append("%s %s -> %s" % [key, a[key], b[key]])
	return differences


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _check(passed: bool, what: String) -> void:
	_checks += 1
	if not passed:
		_failures += 1
	print("  %s %s" % ["ok  " if passed else "FAIL", what])
