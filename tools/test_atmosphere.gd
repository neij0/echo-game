extends Node
## Headless checks of the atmosphere (AtmosphereLook, Atmosphere, the world's
## WorldAtmosphere and the levels' LevelAtmosphere) in the real game.tscn:
## every look goes on and off without a trace (Environment, shaders, shared
## resources); no look can light the dark more than the baseline (world ambient
## per stage, brightness, boss darkness; the grade; sonar reach and timing);
## vignette and grain exist only while used; the Ocean's rooms and the rules
## behind them (level, room, world, baseline, switched off); moving between A,
## B and C at normal speed, fast, stopping on a border, turning back, with the
## players apart: no jump, no flipping; a secret room changes nothing before a
## player is inside; restart, defeat, next level, a new scene and another world
## leave nothing behind.
## godot --headless --path . --fixed-fps 60 res://tools/test_atmosphere.tscn
## Exits with 1 when a check fails.

const LOOK_FILES: Array[String] = ["res://worlds/ocean/atmosphere/deep_calm.tres",
	"res://worlds/ocean/atmosphere/cinematic_abyss.tres", "res://worlds/ocean/atmosphere/bioluminescent.tres"]
const WATCHED_PARAMETERS: Array[String] = ["wave_color", "wave_rest_color", "wave_rest_by_age", "wave_rest_by_distance",
	"mist_color", "mist_glow", "mist_linger", "life_color", "life_glow", "grain_share", "wave_energy", "wave_fade", "wave_peak",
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
	await _open_game()
	_test_world_data()
	await _test_rules()
	await _test_on_and_off()
	_test_never_brighter()
	await _test_screen_effects()
	await _test_transitions()
	await _test_secret()
	await _test_level_changes()
	await _test_scene_and_world_changes()
	print("")
	print("%d checks, %d failed" % [_checks, _failures])
	print("RESULT: ", "ATMOSPHERE OK" if _failures == 0 else "ATMOSPHERE FAIL")
	get_tree().quit(0 if _failures == 0 else 1)


## The real game on Ocean level 1 (or another world), creatures asleep, nobody
## can be hurt.
func _open_game(world: WorldConfig = null) -> void:
	_game = GameSceneLoader.instantiate(SaveData.Mode.CALM)
	_builder = _game.get_node("LevelBuilder") as LevelBuilder
	_builder.forced_seed = 4242
	if world:
		(_game.get_node("StageManager") as StageManager).world = world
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


# --- Looks --------------------------------------------------------------------------

func _test_on_and_off() -> void:
	print("- every look goes on and off without a trace")
	_atmosphere.show_only(null)
	_atmosphere.apply_now()
	var environment: Environment = _darkness.environment
	_check(get_tree().get_nodes_in_group("darkness").size() == 1 and _game.find_children("*", "WorldEnvironment", true, false).size() == 1,
		"one WorldEnvironment")
	_check(not environment.adjustment_enabled and environment.tonemap_exposure == 1.0 and environment.volumetric_fog_ambient_inject == 0.0
		and environment.volumetric_fog_albedo == _darkness.fog_color and is_equal_approx(environment.glow_bloom, _darkness.glow_bloom),
		"the baseline: Darkness' own values, no grade, exposure 1, no ambient in the fog")
	var before: Dictionary = _snapshot()
	var world_look: WorldLook = _builder.world.look
	var shared_before: Array = [world_look.haze_density, world_look.haze_color,
		world_look.floor_material.get_shader_parameter("base_color"), world_look.rock_material.get_shader_parameter("base_color"),
		_builder.world.world_ambient_color, _builder.world.world_ambient_energy]
	for file: String in LOOK_FILES:
		var look := load(file) as AtmosphereLook
		var file_before: Array = _values(look)
		_atmosphere.show_only(look)
		await _seconds(_atmosphere.transition_time * 0.5)
		_check(_atmosphere.is_blending() and _snapshot() != before, "%s fades in" % file.get_file())
		await _seconds(_atmosphere.transition_time)
		_check(not _atmosphere.is_blending() and is_equal_approx(_darkness.environment.glow_intensity, look.glow_intensity), "  and is shown")
		_check(_darkness.environment.tonemap_exposure == 1.0 and _darkness.camera_attributes == null, "  no change of exposure")
		_check(is_equal_approx(_atmosphere.get_sensed_gain(), look.sensed_gain), "  the close sense gets its gain (%.3f)" % look.sensed_gain)
		_atmosphere.show_only(null)
		await _seconds(_atmosphere.transition_time + 0.3)
		var differences: PackedStringArray = _differences(before, _snapshot())
		_check(_atmosphere.get_sensed_gain() == 1.0, "  removed: no gain for the close sense")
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
					_atmosphere.show_only(null)
					_atmosphere.apply_now()
					var own: float = _ambient_light()
					var own_energy: float = _darkness.get_world_energy()
					_atmosphere.show_only(look)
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
		var curve: PackedColorArray = look.grade_curve(Darkness.GRADE_STEPS)
		var same: bool = curve.size() == Darkness.GRADE_STEPS and curve[0] == Color.BLACK
		for i: int in range(1, curve.size()):
			same = same and curve[i].is_equal_approx(look.grade((i + 0.5) / curve.size()).srgb_to_linear())
		_check(same, "  the curve the screen uses is that grade")
		_check(absf(_lum(_parameter("wave_color")) - _lum(_sonar.wave_color)) < 0.002
			and absf(_lum(_parameter("wave_rest_color")) - _lum(_sonar.wave_color)) < 0.002, "  the pulse is as bright as before, only its hue changes")
		_check(_parameter("wave_energy") == _sonar.wave_energy and _parameter("wave_fade") == _sonar.wave_fade
			and (_echo.get_node("Pulse") as PulseAbility).get_radius() == reach and _sonar.get_lifetime(0.8) == lifetime,
			"  its strength, reach and timing are the same")
		_check(look.vignette == 0.0 and look.grain == 0.0, "  vignette and grain are off")
	Game.brightness = brightness
	_darkness.apply_stage(_builder.world.get_stage(0))
	_darkness.set_extra_darkness(0.0)
	_atmosphere.show_only(null)
	_atmosphere.apply_now()


func _test_screen_effects() -> void:
	print("- vignette and grain exist only while used")
	_check(_atmosphere.get_child_count() == 0, "nothing extra is drawn without them")
	var look := (load(LOOK_FILES[1]) as AtmosphereLook).duplicate() as AtmosphereLook
	look.vignette = 0.3
	_atmosphere.show_only(look)
	_atmosphere.apply_now()
	var layer := _atmosphere.get_child(0) as CanvasLayer if _atmosphere.get_child_count() > 0 else null
	_check(layer != null and layer.layer < (_game.get_node("Hud") as CanvasLayer).layer, "the vignette is under the HUD and the hurt vignette")
	_atmosphere.show_only(null)
	_atmosphere.apply_now()
	await _frames(2)
	_check(_atmosphere.get_child_count() == 0, "and gone afterwards")


# --- The world's data ---------------------------------------------------------------

func _test_world_data() -> void:
	print("- the Ocean's rooms")
	var ocean: WorldConfig = _builder.world
	var rules: WorldAtmosphere = ocean.atmosphere
	_check(rules != null and rules.enabled and _atmosphere.follow_world and _atmosphere.look == null, "game.tscn follows the world's atmosphere")
	_check(rules.looks.has(&"baseline") and rules.looks[&"baseline"] == null, "the look from before is still there as the mood 'baseline'")
	var patterns: Dictionary[String, bool] = {}
	for stage: int in ocean.get_stage_count():
		var special: int = 0
		for level: int in ocean.get_level_count(stage):
			var definition: LevelDefinition = ocean.get_level(stage, level)
			var row := PackedStringArray()
			var fine: bool = true
			for placement: RoomPlacement in definition.rooms:
				var mood: StringName = rules.mood_of(definition, placement)
				row.append("%s%s" % [placement.cell, mood])
				fine = fine and rules.look_of(definition, mood) != null
				if mood == &"special":
					special += 1
					fine = fine and placement.cell != definition.exit_cell and placement.cell != definition.lockdown_cell
				if placement.cell == definition.lockdown_cell or (definition.is_boss_level() and placement.cell == definition.exit_cell):
					fine = fine and mood == &"danger"
			patterns[" ".join(row)] = true
			_check(fine, "level %d-%d: every room has a look, lockdown and boss arena are 'danger', 'special' is never the exit" % [stage + 1, level + 1])
		_check(special >= 1 and special <= 2, "  stage %d has %d special room(s)" % [stage + 1, special])
	_check(patterns.size() == 9, "no two levels have the same pattern of moods")
	var first: LevelDefinition = ocean.get_level(0, 0)
	_check(rules.mood_of(first, first.get_placement(first.start_cell)) == &"calm", "the game starts calm")
	_check(_atmosphere.zones.size() == first.rooms.size() and _atmosphere.get_target() == rules.looks[&"calm"] and not _atmosphere.is_blending(),
		"level 1 is shown in its start room's look, at once")


func _test_rules() -> void:
	print("- game / world / level / local rules")
	var ocean: WorldConfig = _builder.world
	var rules := ocean.atmosphere.duplicate() as WorldAtmosphere
	var level := ocean.get_level(0, 0).duplicate() as LevelDefinition
	var arena: RoomPlacement = level.get_placement(Vector2i(1, 1))
	level.atmosphere = null
	_check(rules.mood_of(level, arena) == &"danger", "without anything from the level: the world's mood for this kind of room")
	level.atmosphere = LevelAtmosphere.new()
	level.atmosphere.base_mood = &"calm"
	_check(rules.mood_of(level, arena) == &"calm", "a level can give all its rooms one mood")
	level.atmosphere.cell_moods[Vector2i(1, 1)] = &"baseline"
	_check(rules.mood_of(level, arena) == &"baseline", "and single rooms another")
	var heavier := (load(LOOK_FILES[1]) as AtmosphereLook).duplicate() as AtmosphereLook
	level.atmosphere.looks[&"calm"] = heavier
	_check(rules.look_of(level, &"calm") == heavier and rules.look_of(ocean.get_level(0, 1), &"calm") == rules.looks[&"calm"],
		"a level can have its own version of a look, the others keep the world's")
	var local := AtmosphereZone.new()
	local.area = Rect2(0.25, 0.25, 0.2, 0.2)
	level.atmosphere.zones.append(local)
	level.atmosphere.secret_cells.append(Vector2i(0, 1))
	var zones: Array[AtmosphereZone] = rules.build_zones(level)
	_check(zones[0] == local and zones.size() == level.rooms.size() + 1, "local zones come before the rooms")
	_check(zones.filter(func(zone: AtmosphereZone) -> bool: return zone.secret).size() == 1, "a level can mark a room as secret")
	rules.enabled = false
	_check(rules.build_zones(level).is_empty(), "switched off: no zones, the world's baseline everywhere")
	await _frames(1)


# --- Moving between the looks -------------------------------------------------------

## Level 1: (1, 0) calm, (1, 1) danger below it, (2, 0) special right of it.
func _test_transitions() -> void:
	print("- between A, B and C")
	_atmosphere.follow_world = true
	_atmosphere.apply_now()
	var a := Vector3(1.5, 0.0, 0.8) * _room()
	var b := Vector3(1.5, 0.0, 1.2) * _room()
	var ways: Array[Array] = [["A -> B", a, b, &"danger"], ["B -> A", b, a, &"calm"],
		["A -> C", Vector3(1.8, 0.0, 0.5) * _room(), Vector3(2.25, 0.0, 0.5) * _room(), &"special"],
		["C -> A", Vector3(2.25, 0.0, 0.5) * _room(), Vector3(1.8, 0.0, 0.5) * _room(), &"calm"],
		["B -> C", b, Vector3(2.25, 0.0, 0.5) * _room(), &"special"],
		["C -> B", Vector3(2.25, 0.0, 0.5) * _room(), b, &"danger"]]
	for way: Array in ways:
		await _put(way[1], (way[1] as Vector3) + Vector3.RIGHT)
		# Inside for a moment: a secret room is known from here on.
		await _seconds(_atmosphere.transition_time + 0.3)
		for speed: float in [4.6, 14.0]:
			var seconds: float = (way[1] as Vector3).distance_to(way[2]) / speed
			var step: float = await _drift(way[2], (way[2] as Vector3) + Vector3.RIGHT, seconds)
			step = maxf(step, await _watch(_atmosphere.transition_time + 0.5))
			_check(step <= LARGEST_STEP and _atmosphere.get_zone().mood == way[3] and not _atmosphere.is_blending(),
				"%s at %.1f units/s: arrives, no jump (largest step per frame %.4f)" % [way[0], speed, step])
			if speed < 10.0:
				await _drift(way[1], (way[1] as Vector3) + Vector3.RIGHT, 1.0)
				await _seconds(_atmosphere.transition_time + 0.5)

	# On the border: stopping, hovering, crossing again and again.
	var border := Vector3(1.5, 0.0, 1.0) * _room()
	var down := Vector3(0.0, 0.0, 1.0)
	await _put(border - down * 8.0, border - down * 8.0 + Vector3.RIGHT)
	await _seconds(_atmosphere.transition_time + 0.3)
	await _drift(border, border + Vector3.RIGHT, 1.5)
	_check(await _count_changes(3.0) == 0, "standing on the border: one steady look")
	var flips: int = 0
	for i: int in 6:
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var zone: AtmosphereZone = _atmosphere.get_zone()
		await _drift(border + down * side, border + down * side + Vector3.RIGHT, 0.6)
		flips += 1 if _atmosphere.get_zone() != zone else 0
	_check(flips == 0, "hovering 1 unit round the border: %d changes" % flips)
	var largest: float = 0.0
	for i: int in 8:
		var side: float = 5.0 if i % 2 == 0 else -5.0
		largest = maxf(largest, await _drift(border + down * side, border + down * side + Vector3.RIGHT, 0.7))
	_check(largest <= LARGEST_STEP, "crossing fast again and again, turning back mid-change: no jump (largest step %.4f)" % largest)
	await _drift(border + down * 1.6, border + down * 1.6 + Vector3.RIGHT, 0.5)
	await _drift(border, border + Vector3.RIGHT, 0.5)
	_check(await _count_changes(3.0) == 0, "stopping just inside the hysteresis: no flipping")

	# Where four rooms meet, and a middle over a corner: never "no look".
	var corner := Vector3(1.0, 0.0, 1.0) * _room()
	var none: bool = false
	for i: int in 24:
		var at: Vector3 = corner + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8.0) * 2.5
		await _drift(at, at + Vector3.RIGHT * 0.2, 0.15)
		none = none or _atmosphere.get_zone() == null
	_check(not none, "circling the corner of four rooms: always one of their looks")

	# The players apart, in two rooms: the middle decides, once.
	await _put(border - down * 7.0, border - down * 7.0 + Vector3.RIGHT)
	await _seconds(_atmosphere.transition_time + 0.3)
	largest = await _drift(border - down * 6.0, border + down * 11.0, 2.5)
	await _seconds(1.5)
	var apart: AtmosphereZone = _atmosphere.get_zone()
	_check(apart.mood == &"danger" and await _count_changes(3.0) == 0 and largest <= LARGEST_STEP, "apart in two rooms: one steady look, the middle's")
	await _drift(border - down * 9.0, border - down * 7.0, 2.0)
	await _seconds(_atmosphere.transition_time + 0.5)
	_check(_atmosphere.get_zone().mood == &"calm" and not _atmosphere.is_blending(), "together again in the first room: its look")

	var energy: float = _darkness.get_world_energy()
	_darkness.set_extra_darkness(0.5)
	_check(is_equal_approx(_darkness.get_world_energy(), energy * 0.5), "boss darkness still works inside a room's look")
	_darkness.set_extra_darkness(0.0)


## The special room (2, 0) opens to the west, to (1, 0).
func _test_secret() -> void:
	print("- a secret room is not given away")
	_stage.restart_level()
	await _frames(3)
	var door := Vector3(2.0, 0.0, 0.5) * _room()
	await _put(door + Vector3.LEFT * 9.0, door + Vector3.LEFT * 10.0)
	await _seconds(_atmosphere.transition_time + 0.3)
	var before: Dictionary = _snapshot()
	var target: AtmosphereLook = _atmosphere.get_target()
	var same: bool = true
	for reach: float in [-4.0, 0.0, 2.0, 3.5]:
		await _drift(door + Vector3.RIGHT * reach, door + Vector3.RIGHT * (reach - 0.5), 1.0)
		await _seconds(0.7)
		var now: PackedStringArray = _differences(before, _snapshot())
		same = same and now.is_empty() and _atmosphere.get_target() == target
	_check(same, "up to its door and into the doorway (the camera 3.2 units inside): not one value changes")
	_echo.global_position = door + Vector3.LEFT * 6.0
	await _drift(door + Vector3.LEFT * 6.0, door + Vector3.RIGHT * 3.5, 0.6)
	await get_tree().physics_frame
	(_echo.get_node("Pulse") as PulseAbility).emit_pulse()
	await _seconds(1.5)
	_check(_atmosphere.get_target() == target, "a pulse at its door does not change the look either")
	await _drift(door + Vector3.RIGHT * 6.0, door + Vector3.RIGHT * 5.0, 1.0)
	await _seconds(_atmosphere.transition_time + 0.4)
	_check(_atmosphere.get_zone().mood == &"special" and not _atmosphere.is_blending(), "inside: its look")
	_stage.restart_level()
	await _frames(3)
	_check(_atmosphere._found.is_empty(), "a restart forgets that it was found")


func _test_level_changes() -> void:
	print("- restart, defeat and the next level")
	var calm: AtmosphereLook = _builder.world.atmosphere.looks[&"calm"]
	var danger: AtmosphereLook = _builder.world.atmosphere.looks[&"danger"]
	var inside := Vector3(1.5, 0.0, 1.25) * _room()
	await _put(inside, inside + Vector3.RIGHT)
	await _seconds(3.0)
	_check(_atmosphere.get_target() == danger, "in a room of danger")
	_stage.restart_level()
	await _frames(3)
	_check(_atmosphere.get_target() == calm and not _atmosphere.is_blending(), "restart: the start room's look at once, nothing left of the other")
	await _put(inside, inside + Vector3.RIGHT)
	await _seconds(1.0)
	for player: Player in _stage.players:
		player.health.down(PlayerHealth.Cause.CREATURE)
	await _seconds(0.5)
	_stage._retry()
	await _frames(3)
	_check(_atmosphere.get_target() == calm and not _atmosphere.is_blending(), "both down mid-change, retry: the start room's look at once")
	_stage._start_level(1)
	await _frames(3)
	_check(_atmosphere.zones.size() == _builder.world.get_level(0, 1).rooms.size() and _atmosphere.get_zone().area.position == Vector2(1.0, 1.0)
		and not _atmosphere.is_blending(), "the next level: its own rooms, its start room's look at once")


func _test_scene_and_world_changes() -> void:
	print("- a new scene and another world")
	var ocean: WorldConfig = _builder.world
	var files_before: Array = []
	for file: String in LOOK_FILES:
		files_before.append(_values(load(file) as AtmosphereLook))
	await _close_game()
	# Another world, with its own baseline and no atmosphere of its own.
	var other := ocean.duplicate() as WorldConfig
	other.world_id = "test_world"
	other.atmosphere = null
	other.world_ambient_color = Color(0.5, 0.3, 0.12)
	other.world_ambient_energy = 0.3
	other.stages = ocean.stages
	await _open_game(other)
	_check(_atmosphere.zones.is_empty() and _atmosphere.get_target() == null and not _atmosphere.is_blending(),
		"a world without an atmosphere: no zones, no look, even with levels that name moods")
	var environment: Environment = _darkness.environment
	_check(_parameter("world_ambient_color") == other.world_ambient_color and is_equal_approx(_parameter("world_ambient_energy"), 0.3 * _brightness_and_stage())
		and not environment.adjustment_enabled and environment.volumetric_fog_albedo == _darkness.fog_color
		and is_equal_approx(environment.glow_bloom, _darkness.glow_bloom) and _parameter("mist_glow") == 0.0 and _parameter("life_glow") == 0.0
		and _parameter("grain_share") == 1.0 and _parameter("wave_color") == _sonar.wave_color, "  its own baseline, nothing of the Ocean's looks")
	await _put(Vector3(1.5, 0.0, 1.25) * _room(), Vector3(1.6, 0.0, 1.25) * _room())
	await _seconds(1.0)
	_check(_atmosphere.get_target() == null, "  in every room")
	# The other way round in the same scene: the Ocean applied and built.
	_stage.world = ocean
	_builder.world = ocean
	get_tree().call_group("world_listeners", "apply_world", ocean)
	_stage._start_level(0)
	await _frames(3)
	_check(_atmosphere.get_target() == ocean.atmosphere.looks[&"calm"] and not _atmosphere.is_blending(), "the Ocean again: its start room's look at once")
	_stage.world = other
	_builder.world = other
	get_tree().call_group("world_listeners", "apply_world", other)
	_stage._start_level(0)
	await _frames(3)
	_check(_atmosphere.get_target() == null and _parameter("world_ambient_color") == other.world_ambient_color and _parameter("mist_glow") == 0.0
		and not _darkness.environment.adjustment_enabled, "and the other world after it: its baseline")
	await _close_game()
	await _open_game()
	_check(_atmosphere.get_target() == ocean.atmosphere.looks[&"calm"] and _atmosphere.follow_world and not _atmosphere.is_blending(),
		"the game scene opened again: the Ocean's start room")
	var files_after: Array = []
	for file: String in LOOK_FILES:
		files_after.append(_values(load(file) as AtmosphereLook))
	_check(files_before == files_after, "the look files were never written to")


# --- Helpers ------------------------------------------------------------------------

## World units of one room.
func _room() -> float:
	return _builder.world.room_size * _builder.world.units_per_pixel


func _brightness_and_stage() -> float:
	return Game.brightness * _builder.world.get_stage(0).world_ambient_scale


func _close_game() -> void:
	_game.queue_free()
	await _frames(3)


## The largest change of the shown values in one frame while nobody moves.
func _watch(seconds: float) -> float:
	return await _drift(_echo.global_position, _guardian.global_position, seconds)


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
		ambient.r, ambient.g, ambient.b, _parameter("world_ambient_energy"), _parameter("wave_rest_by_age") * 0.5,
		float(_parameter("mist_glow")) * 0.1, float(_parameter("life_glow")) * 0.05, float(_parameter("grain_share")) * 0.2])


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
