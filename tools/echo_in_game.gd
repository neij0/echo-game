extends Node
## Pictures of the Echo in the REAL game (needs a window): game.tscn, Ocean
## stage 1 level 1, a fixed spawn seed, the real game camera, darkness, HUD
## and lights. Run with --fixed-fps 60 so every frame is 1/60 s:
## godot --path . --fixed-fps 60 res://tools/echo_in_game.tscn -- <folder> [section ...]
## Sections (default: all): before_after, movement, abilities, cooperation,
## environment, diagnostics, lifetime.
## The creatures are frozen and hidden (the AI would make every run differ)
## except where a section brings one back; both players are invulnerable
## except for the hurt pictures. Moves are real input (the p1_ / p2_ actions),
## so the Echo moves, turns and animates exactly as in play.
## With the final model, before_after shows a stand-in capsule (CapsuleBody
## with the capsule's old settings) and the model in the SAME paused frame.
## With the old capsule body (the baseline) every section still runs.
## Sequences are crops round the Echo (enlarged x2, nearest pixels) put into
## one sheet per sequence, frames left to right, top to bottom; the frame
## numbers are in motion_log.txt, with the model's numbers per sequence:
## swim blend range, Stop played, turn steps, pops (a bone whose acceleration
## relative to her root spikes against the frames 2-4 away, the rule of
## test_characters), the lowest point of her feet above the floor.

const SEED: int = 4242
## Bones watched for pops and floor clearance (missing ones are skipped).
const WATCHED: Array[String] = ["Head", "LeftHand", "RightHand", "LeftFoot", "RightFoot", "Hips"]
const FEET: Array[String] = ["LeftFoot", "RightFoot", "LeftToes", "RightToes"]
const POP_RATIO: float = 3.0
const POP_FLOOR: float = 0.0006
const CAPSULE_COLOR: Color = Color(0.3, 0.9, 1.0)
const CAPSULE_RIM: float = 2.2

var _folder: String = ""
var _sections: PackedStringArray = []
var _game: Node3D
var _stage: StageManager
var _builder: LevelBuilder
var _camera: SharedCamera
var _echo: Player
var _guardian: Player
var _capsule: CapsuleBody
var _frozen: Array[Creature] = []
var _log: PackedStringArray = []
## Material name + index -> [glow_energy, rim_energy] when nothing plays.
var _rest_params: Array[Array] = []
var _fast_srgb: int = -1
var _spawn: Vector3


func _ready() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	_folder = arguments[0] if arguments.size() > 0 else "user://echo_in_game"
	for i: int in range(1, arguments.size()):
		_sections.append(arguments[i])
	_run.call_deferred()


func _wants(section: String) -> bool:
	return _sections.is_empty() or _sections.has(section)


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	await _open_game()
	_note("Echo body: %s; model scale %s; seed %d; Engine physics %d/s" % [
		_body_kind(), str(_model().model_scale) if _model() else "-", SEED, Engine.physics_ticks_per_second])
	_rest_params = _material_params()
	if _wants("before_after"):
		await _section_before_after()
	if _wants("movement"):
		await _section_movement()
	if _wants("abilities"):
		await _section_abilities()
	if _wants("cooperation"):
		await _section_cooperation()
	if _wants("environment"):
		await _section_environment()
	if _wants("diagnostics"):
		await _section_diagnostics()
	if _wants("lifetime"):
		await _section_lifetime()
	var file := FileAccess.open(_folder.path_join("motion_log.txt"), FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_log) + "\n")
	print("ECHO IN GAME: done")
	get_tree().quit()


# --- Sections -----------------------------------------------------------------

func _section_before_after() -> void:
	var folder: String = _sub("01_before_after")
	await _reset_scene()
	_place(_guardian, _spawn + _screen_right() * 1.4)
	await _wait(1.2)
	await _pair(folder, "a_start_beside_guardian")
	# A pulse: the flash and front round her.
	await _pulse()
	await _wait(0.25)
	await _pair(folder, "b_pulse")
	await _wait(2.5)
	# Swimming sideways (paused mid-swim).
	var spot: Vector3 = _open_spot(_screen_right(), 7.0)
	_place(_echo, spot)
	_place(_guardian, spot - _screen_right() * 2.0 + _screen_down() * 1.5)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.7)
	await _pair(folder, "c_swimming")
	_release()
	await _wait(1.5)
	# Alone in the dark (the Guardian away).
	_place(_guardian, spot + _screen_down() * 9.0)
	await _wait(1.5)
	await _pair(folder, "d_dark_alone")


func _section_movement() -> void:
	var folder: String = _sub("02_movement")
	await _reset_scene()
	var directions: Dictionary[String, Vector3] = {
		"toward_camera": _screen_down(), "away": -_screen_down(),
		"side_right": _screen_right(), "side_left": -_screen_right(),
	}
	# Idle.
	await _go_open(_screen_right(), 4.0)
	await _wait(1.0)
	await _sequence(folder, "01_idle", 96, 8, 300)
	# Straight swims.
	var number: int = 2
	for label: String in directions:
		var direction: Vector3 = directions[label]
		await _go_open(direction, 9.0)
		await _wait(0.8)
		_hold(direction)
		await _sequence(folder, "%02d_swim_%s" % [number, label], 72, 6, 300)
		_release()
		await _wait(0.6)
		number += 1
	# The Stop: swim, let go.
	await _go_open(_screen_right(), 9.0)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(1.0)
	_release()
	await _sequence(folder, "06_stop", 60, 4, 300)
	# 90 degree turn, then an immediate reversal.
	await _go_open(_screen_right(), 6.0, -_screen_down(), 5.0)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.8)
	_hold(-_screen_down())
	await _sequence(folder, "07_turn_90", 48, 4, 300)
	_release()
	await _wait(1.0)
	await _go_open(_screen_right(), 6.0, -_screen_right(), 6.0)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.8)
	_hold(-_screen_right())
	await _sequence(folder, "08_reverse_180", 48, 4, 300)
	_release()
	await _wait(1.0)
	# Slow analog push.
	await _go_open(_screen_right(), 6.0)
	await _wait(0.8)
	_hold(_screen_right(), 0.5)
	await _sequence(folder, "09_slow_analog", 72, 6, 300)
	_release()
	await _wait(1.0)
	# Eight directions: one picture each after 0.9 s.
	var eight: Array[Image] = []
	for step: int in 8:
		var direction: Vector3 = _screen_right().rotated(Vector3.UP, -TAU * step / 8.0)
		await _go_open(direction, 7.0)
		await _wait(0.6)
		_hold(direction)
		await _record_frames("10_eight_directions_%d" % step, 54)
		eight.append(_enlarged(_crop_echo(await _grab(), 300)))
		_release()
		await _wait(0.5)
	_save_sheet(eight, 4, folder.path_join("10_eight_directions.jpg"))
	_note("  10_eight_directions: screen right, then every 45 degrees clockwise on screen (right, down-right, down, ...)")
	# Repeated start / stop.
	await _go_open(_screen_right(), 8.0)
	await _wait(0.8)
	_begin_track("11_start_stop_repeat")
	var frames: Array[Image] = []
	for cycle: int in 4:
		_hold(_screen_right() if cycle % 2 == 0 else -_screen_right())
		for i: int in 24:
			await _frame_tracked()
			if i % 8 == 0:
				frames.append(_enlarged(_crop_echo(await _grab(), 300)))
		_release()
		for i: int in 24:
			await _frame_tracked()
			if i % 8 == 0:
				frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_save_sheet(frames, 6, folder.path_join("11_start_stop_repeat.jpg"))
	# Into a wall and along a corner.
	var wall: Array = _wall_ahead()
	if not wall.is_empty():
		_place(_echo, wall[0])
		await _wait(0.8)
		_hold(wall[1])
		await _sequence(folder, "12_into_wall", 120, 8, 300)
		_hold((wall[1] as Vector3).rotated(Vector3.UP, PI * 0.25))
		await _sequence(folder, "13_along_wall_corner", 72, 6, 300)
		_release()
		await _wait(1.0)
	# Pulse while swimming.
	await _go_open(_screen_right(), 9.0)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.3)
	await _pulse()
	await _sequence(folder, "14_pulse_while_swimming", 60, 5, 300)
	_release()
	await _wait(1.5)


func _section_abilities() -> void:
	var folder: String = _sub("03_abilities")
	await _reset_scene()
	_place(_guardian, _spawn + _screen_right() * 1.6)
	await _wait(1.5)
	# Sonar: before, during, after (full frames, halved).
	var shots: Array[Image] = []
	shots.append(_halved(await _grab()))
	await _save_full(await _grab(), folder.path_join("sonar_0_before.jpg"))
	await _pulse()
	var times: Array[float] = [0.05, 0.3, 0.7, 1.2, 2.5]
	var elapsed: float = 0.0
	for t: float in times:
		await _wait(t - elapsed)
		elapsed = t
		var frame: Image = await _grab()
		shots.append(_halved(frame))
		if t == 0.3 or t == 1.2:
			await _save_full(frame, folder.path_join("sonar_%s.jpg" % ("1_during" if t == 0.3 else "2_after")))
	_save_sheet(shots, 3, folder.path_join("sonar_sequence.jpg"))
	_note("  sonar_sequence: before, then 0.05 / 0.3 / 0.7 / 1.2 / 2.5 s after the pulse (full frames, halved)")
	await _wait(2.0)
	# Pulse flare, close.
	await _wait_pulse_ready()
	_begin_track("pulse_flare")
	var flare: Array[Image] = []
	for i: int in 48:
		if i == 4:
			_echo_pulse_now()
		await _frame_tracked()
		if i % 3 == 0:
			flare.append(_enlarged(_crop_echo(await _grab(), 260)))
	_end_track()
	_save_sheet(flare, 8, folder.path_join("pulse_flare_sequence.jpg"))
	_note("  pulse_flare_sequence: every 3rd frame, the pulse on frame 4")
	await _wait(1.5)
	# Hurt: a creature's hit from her side (the red screen edge, knockback).
	await _hurt_from(_screen_right())
	await _wait(0.06)
	await _save_full(await _grab(), folder.path_join("hurt_flash_full.jpg"))
	await _wait(2.0)
	_note("  materials after hurt: %s" % _params_report())
	# Pulse followed at once by damage.
	await _wait_pulse_ready()
	_begin_track("pulse_then_damage")
	var both: Array[Image] = []
	for i: int in 60:
		if i == 2:
			_echo_pulse_now()
		if i == 5:
			_hit_now(_screen_right())
		await _frame_tracked()
		if i % 4 == 0:
			both.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_save_sheet(both, 5, folder.path_join("pulse_then_damage.jpg"))
	await _wait(2.5)
	_note("  materials 2.5 s after pulse + damage: %s" % _params_report())
	# Damage while swimming.
	await _go_open(_screen_right(), 9.0)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.6)
	_begin_track("damage_while_swimming")
	var swim_hit: Array[Image] = []
	for i: int in 60:
		if i == 3:
			_hit_now(-_screen_down())
		await _frame_tracked()
		if i % 4 == 0:
			swim_hit.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_release()
	_save_sheet(swim_hit, 5, folder.path_join("damage_while_swimming.jpg"))
	await _wait(2.5)
	_note("  materials 2.5 s after damage while swimming: %s" % _params_report())
	_echo.health.refill()
	_protect()


func _section_cooperation() -> void:
	var folder: String = _sub("04_cooperation")
	await _reset_scene()
	_place(_guardian, _spawn + _screen_right() * 1.3)
	await _wait(1.5)
	await _save_full(await _grab(), folder.path_join("a_echo_beside_guardian.jpg"))
	_place(_guardian, _open_spot(_screen_down(), 2.0, Vector3.ZERO, 0.0, 9.0))
	await _wait(2.0)
	await _save_full(await _grab(), folder.path_join("b_players_separated.jpg"))
	# Downed while swimming.
	await _go_open(_screen_right(), 9.0)
	_place(_guardian, _echo.global_position - _screen_right() * 2.5)
	await _wait(0.8)
	_hold(_screen_right())
	await _wait(0.7)
	_begin_track("downed_while_swimming")
	var going: Array[Image] = []
	for i: int in 60:
		if i == 2:
			_echo.health.down(PlayerHealth.Cause.CREATURE)
		await _frame_tracked()
		if i % 4 == 0:
			going.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_release()
	_save_sheet(going, 5, folder.path_join("c_downed_while_swimming.jpg"))
	await _wait(0.6)
	await _save_full(await _grab(), folder.path_join("d_downed.jpg"))
	_save_jpg(_enlarged(_crop_echo(await _grab(), 300)), folder.path_join("d_downed_close.jpg"))
	_note("  downed: model height %.3f, shifted back %.3f, clearance of the feet %.3f, body middle %.3f from her position" % [
		_model().get_node("Model").position.y if _model() else 0.0, _model().get_downed_shift() if _model() else 0.0,
		_lowest_foot(), _body_middle_offset()])
	# Distress pulse while downed.
	var distress := _echo.get_node("DistressPulse") as DistressPulse
	distress.emit_pulse()
	await _wait(0.35)
	await _save_full(await _grab(), folder.path_join("e_distress_pulse.jpg"))
	await _wait(1.5)
	# The Guardian revives her (holds his action button beside her).
	_place(_guardian, _echo.global_position + _screen_right() * 0.8)
	_guardian.facing = (-_screen_right()).normalized()
	await _wait(0.3)
	var revive_time: float = (_guardian.get_node("Revive") as ReviveHelper).get_revive_time()
	Input.action_press("p2_action")
	_begin_track("revive")
	var reviving: Array[Image] = []
	var frames: int = roundi((revive_time + 1.0) * 60.0)
	var every: int = maxi(frames / 15, 1)
	var halfway: int = (frames / 2 / every) * every
	for i: int in frames:
		await _frame_tracked()
		if i % every == 0:
			var frame: Image = await _grab()
			reviving.append(_enlarged(_crop_echo(frame, 340)))
			if i == halfway:
				_save_jpg(frame, folder.path_join("f_guardian_reviving.jpg"))
	_end_track()
	Input.action_release("p2_action")
	_save_sheet(reviving, 5, folder.path_join("f_revive_sequence.jpg"))
	_note("  revived: %s" % str(not _echo.health.is_downed))
	# After the revival: move at once, then a pulse.
	_begin_track("after_revival_move_and_pulse")
	var after: Array[Image] = []
	_hold(_screen_down())
	for i: int in 72:
		if i == 20:
			_echo_pulse_now()
		await _frame_tracked()
		if i % 6 == 0:
			after.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_release()
	_save_sheet(after, 6, folder.path_join("g_after_revival_move_and_pulse.jpg"))
	await _wait(1.0)
	await _save_full(await _grab(), folder.path_join("g_after_revival.jpg"))
	await _wait(2.5)
	_note("  materials 2.5 s after the revival + pulse: %s" % _params_report())


func _section_environment() -> void:
	var folder: String = _sub("05_environment")
	await _reset_scene()
	# Near rock.
	var near: Vector3 = _near_rock(2.2)
	_place(_echo, near)
	_place(_guardian, near + _screen_right() * 1.5)
	await _wait(1.5)
	await _save_full(await _grab(), folder.path_join("a_near_wall.jpg"))
	_save_jpg(_enlarged(_crop_echo(await _grab(), 360)), folder.path_join("a_near_wall_close.jpg"))
	# Behind rock: a spot where the cut-away opens round her.
	var cutaway: ViewCutaway = ViewCutaway.find(get_tree())
	var behind: Vector3 = await _behind_rock(cutaway)
	if behind != Vector3.INF:
		_place(_guardian, behind + _screen_down() * 3.5)
		await _wait(1.0)
		_note("  behind rock: cut-away openness %.2f" % cutaway.get_openness(_echo))
		await _save_full(await _grab(), folder.path_join("b_behind_rock_cutaway.jpg"))
		_save_jpg(_enlarged(_crop_echo(await _grab(), 360)), folder.path_join("b_behind_rock_cutaway_close.jpg"))
	else:
		_note("  behind rock: no spot found where the cut-away opens")
	# A dark room far from the start, alone.
	var far: Vector3 = _far_room()
	_place(_echo, far)
	_place(_guardian, far + _screen_down() * 8.0)
	await _wait(2.0)
	await _save_full(await _grab(), folder.path_join("c_dark_area.jpg"))
	# Near a creature (held still, in her light).
	await _reset_scene()
	var creature: Creature = _show_creature(_screen_right(), 1.9)
	await _wait(1.2)
	await _save_full(await _grab(), folder.path_join("d_near_enemy.jpg"))
	_save_jpg(_enlarged(_crop_echo(await _grab(), 360)), folder.path_join("d_near_enemy_close.jpg"))
	# Combat: she pulses (Exposed), the Guardian swings at it.
	if creature:
		_place(_guardian, creature.global_position - _screen_right() * 1.1 + _screen_down() * 0.4)
		_guardian.facing = (creature.global_position - _guardian.global_position).normalized()
		await _wait(0.4)
		_echo_pulse_now()
		var fight: Array[Image] = []
		for i: int in 60:
			if i % 14 == 2:
				Input.action_press("p2_action")
			if i % 14 == 6:
				Input.action_release("p2_action")
			await get_tree().process_frame
			if i % 6 == 0:
				fight.append(_enlarged(_crop_echo(await _grab(), 380)))
			if i == 20:
				await _save_full(await _grab(), folder.path_join("e_combat.jpg"))
		Input.action_release("p2_action")
		_save_sheet(fight, 5, folder.path_join("e_combat_sequence.jpg"))


func _section_diagnostics() -> void:
	var folder: String = _sub("06_diagnostics")
	await _reset_scene()
	_place(_guardian, _spawn + _screen_right() * 2.5)
	await _wait(1.5)
	# The crystal at game distance (x4) and in the real camera brought close.
	var frame: Image = await _grab()
	_save_jpg(_enlarged(_crop_echo(frame, 160), 4), folder.path_join("crystal_game_distance_x4.jpg"))
	var min_before: float = _camera.min_size
	var max_before: float = _camera.max_size
	_camera.min_size = 3.2
	_camera.max_size = 3.2
	_camera.size = 3.2
	await _wait(0.8)
	await _save_full(await _grab(), folder.path_join("crystal_close_dark.jpg"))
	await _wait_pulse_ready()
	_echo_pulse_now()
	await _wait(0.12)
	await _save_full(await _grab(), folder.path_join("crystal_close_pulse_flash_0.12s.jpg"))
	await _wait(0.33)
	await _save_full(await _grab(), folder.path_join("crystal_close_pulse_flare_0.45s.jpg"))
	await _wait(1.6)
	_hold(_screen_right(), 0.6)
	await _wait(0.6)
	await _save_full(await _grab(), folder.path_join("crystal_close_moving.jpg"))
	_release()
	await _wait(1.5)
	_camera.min_size = min_before
	_camera.max_size = max_before
	await _wait(0.5)


## Restarts, deaths and revivals: nothing piles up.
func _section_lifetime() -> void:
	await _reset_scene()
	var before: Dictionary = _counts()
	for i: int in 3:
		_stage.restart_level()
		await _wait(0.6)
		_freeze_creatures()
		_protect()
		_echo.health.down(PlayerHealth.Cause.CREATURE)
		await _wait(0.3)
		_echo.health.revive()
		await _wait(0.3)
	var after: Dictionary = _counts()
	_note("LIFETIME before 3 restarts + 3 down / revive: %s" % str(before))
	_note("LIFETIME after: %s" % str(after))
	_note("LIFETIME model follows the player after the restarts: %.4f units apart" % (
		Vector2(_model().global_position.x, _model().global_position.z).distance_to(
			Vector2(_echo.global_position.x, _echo.global_position.z)) if _model() else 0.0))
	_note("LIFETIME materials at rest after it all: %s" % _params_report())


# --- The game -----------------------------------------------------------------

func _open_game() -> void:
	Game.started_from_menu = false
	_game = GameSceneLoader.instantiate(SaveData.Mode.CALM)
	_builder = _game.get_node("LevelBuilder") as LevelBuilder
	_builder.forced_seed = SEED
	add_child(_game)
	_stage = _game.get_node("StageManager") as StageManager
	_camera = SharedCamera.find(get_tree())
	await _wait(0.3)
	for player: Player in _stage.players:
		if player.player_number == 1:
			_echo = player
		else:
			_guardian = player
	await _wait(1.2)
	_spawn = _builder.get_spawn_position(1)
	_freeze_creatures()
	_protect()


## Back to the start of the level, both players at the spawn, calm.
func _reset_scene() -> void:
	_release()
	Input.action_release("p2_action")
	_echo.health.revive()
	_echo.health.refill()
	_guardian.health.refill()
	_place(_echo, _spawn)
	_place(_guardian, _builder.get_spawn_position(2))
	_echo.facing = _screen_down()
	_echo.pressure.value = _echo.pressure.max_value
	_guardian.pressure.value = _guardian.pressure.max_value
	_protect()
	await _wait(1.0)


func _freeze_creatures() -> void:
	_frozen.clear()
	for node: Node in get_tree().get_nodes_in_group("creatures"):
		var creature := node as Creature
		creature.forget_players()
		creature.velocity = Vector3.ZERO
		for group: String in LevelTest.FROZEN_GROUPS:
			creature.remove_from_group(group)
		creature.visible = false
		creature.process_mode = Node.PROCESS_MODE_DISABLED
		_frozen.append(creature)


## One frozen creature brought back, still (no AI), beside her.
func _show_creature(direction: Vector3, distance: float) -> Creature:
	for creature: Creature in _frozen:
		if not is_instance_valid(creature) or creature is Sentinel:
			continue
		for group: String in LevelTest.FROZEN_GROUPS:
			creature.add_to_group(group)
		creature.visible = true
		creature.process_mode = Node.PROCESS_MODE_INHERIT
		creature.set_physics_process(false)
		creature.global_position = _echo.global_position + direction.normalized() * distance
		creature.reset_physics_interpolation()
		return creature
	return null


func _protect() -> void:
	for player: Player in _stage.players:
		player.health.make_invulnerable(600.0)


func _hurt_from(direction: Vector3) -> void:
	await get_tree().physics_frame
	_hit_now(direction)


## A creature's hit from that side (her invulnerability lifted first).
func _hit_now(direction: Vector3) -> void:
	_echo.health._invulnerable_left = 0.0
	_echo.health.take_hit(_echo.global_position + direction.normalized() * 0.8)
	_echo.health.make_invulnerable(600.0)


func _pulse() -> void:
	await _wait_pulse_ready()
	await get_tree().physics_frame
	_echo_pulse_now()


func _echo_pulse_now() -> void:
	var pulse := _echo.get_node("Pulse") as PulseAbility
	pulse.cooldown_left = 0.0
	pulse.emit_pulse()


func _wait_pulse_ready() -> void:
	var pulse := _echo.get_node("Pulse") as PulseAbility
	if pulse.cooldown_left > 0.0:
		await _wait(pulse.cooldown_left + 0.05)


func _place(node: Node3D, at: Vector3) -> void:
	node.global_position = Vector3(at.x, 0.0, at.z)
	node.reset_physics_interpolation()
	if node is CharacterBody3D:
		(node as CharacterBody3D).velocity = Vector3.ZERO


# --- Input --------------------------------------------------------------------

## Holds the Echo's move keys that point closest to a floor direction
## (strength < 1 = a light analog push).
func _hold(direction: Vector3, strength: float = 1.0) -> void:
	_release()
	var best := Vector2.ZERO
	var best_dot: float = -2.0
	for step: int in 8:
		var keys := Vector2.RIGHT.rotated(TAU * step / 8.0)
		var world: Vector3 = _camera.keys_to_world(keys).normalized()
		var dot: float = world.dot(direction.normalized())
		if dot > best_dot:
			best_dot = dot
			best = keys
	if best.x > 0.01:
		Input.action_press("p1_move_right", best.x * strength)
	elif best.x < -0.01:
		Input.action_press("p1_move_left", -best.x * strength)
	if best.y > 0.01:
		Input.action_press("p1_move_down", best.y * strength)
	elif best.y < -0.01:
		Input.action_press("p1_move_up", -best.y * strength)


func _release() -> void:
	for action: String in ["p1_move_right", "p1_move_left", "p1_move_up", "p1_move_down"]:
		Input.action_release(action)


# --- Directions and spots -----------------------------------------------------

## Floor direction that goes right on screen.
func _screen_right() -> Vector3:
	var right: Vector3 = _camera.global_basis.x
	return Vector3(right.x, 0.0, right.z).normalized()


## Floor direction that goes down on screen (towards the camera).
func _screen_down() -> Vector3:
	var back: Vector3 = _camera.global_basis.z
	return Vector3(back.x, 0.0, back.z).normalized()


## Places the Echo at an open spot (see _open_spot), the Guardian beside it.
func _go_open(direction: Vector3, length: float, second: Vector3 = Vector3.ZERO, second_length: float = 0.0) -> void:
	var spot: Vector3 = _open_spot(direction, length, second, second_length)
	_place(_echo, spot)
	_place(_guardian, spot - direction * 2.0 + direction.cross(Vector3.UP) * 2.0)
	_echo.facing = _screen_down()
	await _wait(0.1)


## The reachable spot nearest the spawn from which a body can swim `length`
## along direction (and, if given, `second_length` along second from there)
## without meeting rock. min_from_spawn: at least that far from the spawn.
func _open_spot(direction: Vector3, length: float, second: Vector3 = Vector3.ZERO, second_length: float = 0.0,
		min_from_spawn: float = 0.0) -> Vector3:
	var layout: LevelBuilder.Layout = _builder.get_layout()
	var best: Vector3 = _spawn
	var best_distance: float = INF
	for x: int in range(-30, 31):
		for z: int in range(-30, 31):
			var spot: Vector3 = _spawn + Vector3(x, 0.0, z) * 0.75
			var distance: float = spot.distance_to(_spawn)
			if distance >= best_distance or distance < min_from_spawn:
				continue
			var plan: Vector2 = _builder.to_plan(spot)
			if not layout.validator.is_reachable(plan) or layout.validator.is_near_blocked(plan, 40.0):
				continue
			if not _clear(spot, direction, length):
				continue
			if second_length > 0.0 and not _clear(spot + direction.normalized() * length * 0.6, second, second_length):
				continue
			best = spot
			best_distance = distance
	return best


## True when no rock is met along a path a body wide.
func _clear(from: Vector3, direction: Vector3, length: float) -> bool:
	var space: PhysicsDirectSpaceState3D = _echo.get_world_3d().direct_space_state
	var side: Vector3 = direction.normalized().cross(Vector3.UP) * 0.45
	for offset: Vector3 in [Vector3.ZERO, side, -side]:
		var start: Vector3 = from + offset + Vector3(0.0, 0.5, 0.0)
		var query := PhysicsRayQueryParameters3D.create(start, start + direction.normalized() * length, 1)
		if not space.intersect_ray(query).is_empty():
			return false
	return true


## [spot, direction] about 2.5 units from rock straight ahead (empty if none).
func _wall_ahead() -> Array:
	var space: PhysicsDirectSpaceState3D = _echo.get_world_3d().direct_space_state
	for step: int in 16:
		var direction: Vector3 = _screen_right().rotated(Vector3.UP, TAU * step / 16.0)
		var start: Vector3 = _spawn + Vector3(0.0, 0.5, 0.0)
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(start, start + direction * 8.0, 1))
		if hit.is_empty():
			continue
		var point: Vector3 = hit["position"]
		var spot: Vector3 = Vector3(point.x, 0.0, point.z) - direction * 2.5
		if Vector3(spot.x, 0.0, spot.z).distance_to(Vector3(_spawn.x, 0.0, _spawn.z)) > 0.5 and _clear(spot, direction, 1.6):
			return [spot, direction]
	return []


## Open floor about `distance` units in front of the nearest rock, on the
## camera's side of it (the rock behind her on screen).
func _near_rock(distance: float) -> Vector3:
	var space: PhysicsDirectSpaceState3D = _echo.get_world_3d().direct_space_state
	var start: Vector3 = _spawn + Vector3(0.0, 0.5, 0.0)
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(start, start - _screen_down() * 15.0, 1))
	if hit.is_empty():
		return _spawn
	var point: Vector3 = hit["position"]
	return Vector3(point.x, 0.0, point.z) + _screen_down() * distance


## A spot where rock covers her from the camera and the cut-away opens.
func _behind_rock(cutaway: ViewCutaway) -> Vector3:
	if cutaway == null:
		return Vector3.INF
	var layout: LevelBuilder.Layout = _builder.get_layout()
	var space: PhysicsDirectSpaceState3D = _echo.get_world_3d().direct_space_state
	var tried: int = 0
	for radius: int in range(2, 40):
		for step: int in 24:
			var angle: float = TAU * step / 24.0
			var spot: Vector3 = _spawn + Vector3(cos(angle), 0.0, sin(angle)) * radius * 0.75
			var plan: Vector2 = _builder.to_plan(spot)
			if not layout.validator.is_reachable(plan) or layout.validator.is_near_blocked(plan, 20.0):
				continue
			var from: Vector3 = spot + Vector3(0.0, 0.5, 0.0)
			var toward: Vector3 = _camera.global_basis.z
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + toward * 8.0, 1)).is_empty():
				continue
			_place(_echo, spot)
			for i: int in 12:
				await get_tree().physics_frame
			tried += 1
			if cutaway.get_openness(_echo) > 0.5:
				return spot
			if tried > 30:
				return Vector3.INF
	return Vector3.INF


## The centre of open floor in the room farthest from the start.
func _far_room() -> Vector3:
	var layout: LevelBuilder.Layout = _builder.get_layout()
	var best: Vector3 = _spawn
	var best_distance: float = 0.0
	for x: int in range(-60, 61, 2):
		for z: int in range(-60, 61, 2):
			var spot: Vector3 = _spawn + Vector3(x, 0.0, z) * 0.75
			var plan: Vector2 = _builder.to_plan(spot)
			if not layout.validator.is_reachable(plan) or layout.validator.is_near_blocked(plan, 60.0):
				continue
			var distance: float = spot.distance_to(_spawn)
			if distance > best_distance:
				best = spot
				best_distance = distance
	return best


# --- The model ----------------------------------------------------------------

func _model() -> CharacterModel:
	return _echo.get_node_or_null("Body") as CharacterModel


func _body_kind() -> String:
	var body: Node = _echo.get_node_or_null("Body")
	if body is CharacterModel:
		return "CharacterModel (%s)" % (body as CharacterModel).model.resource_path
	return body.get_class() if body else "none"


## The stand-in capsule (the old body's look) instead of the model, or back.
func _set_capsule(on: bool) -> void:
	var model: CharacterModel = _model()
	if model == null:
		return
	if on and _capsule == null:
		_capsule = CapsuleBody.new()
		_capsule.name = "BeforeCapsule"
		_capsule.player = _echo
		_capsule.color = CAPSULE_COLOR
		_capsule.rim_energy = CAPSULE_RIM
		_echo.add_child(_capsule)
	if _capsule:
		_capsule.visible = on
	model.visible = not on


## The model's material values that effects change: [glow, rim] per surface.
func _material_params() -> Array[Array]:
	var params: Array[Array] = []
	var model: CharacterModel = _model()
	if model == null:
		return params
	for material: ShaderMaterial in model.get_materials():
		params.append([material.get_shader_parameter("glow_energy"), material.get_shader_parameter("rim_energy")])
	return params


func _params_report() -> String:
	var now: Array[Array] = _material_params()
	if now.is_empty():
		return "no model"
	var changed: int = 0
	for i: int in now.size():
		for j: int in 2:
			var a: Variant = now[i][j]
			var b: Variant = _rest_params[i][j]
			if (a == null) != (b == null) or (a != null and absf(float(a) - float(b)) > 0.0001):
				changed += 1
	return "%d surfaces, %s" % [now.size(), "all back to their rest values" if changed == 0 else "%d values NOT back" % changed]


func _counts() -> Dictionary:
	var counts: Dictionary = {}
	var models: int = 0
	var capsules: int = 0
	for node: Node in _echo.find_children("*", "", true, false):
		if node is CharacterModel:
			models += 1
		elif node is CapsuleBody and node != _capsule:
			capsules += 1
	counts["character_models"] = models
	counts["capsules_in_echo"] = capsules
	counts["animation_trees"] = _echo.find_children("*", "AnimationTree", true, false).size()
	counts["animation_players"] = _echo.find_children("*", "AnimationPlayer", true, false).size()
	counts["lights_in_echo"] = _echo.find_children("*", "Light3D", true, false).size()
	counts["materials"] = _model().get_materials().size() if _model() else 0
	counts["players"] = get_tree().get_nodes_in_group("players").size()
	counts["nodes"] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	counts["pulse_connections"] = _echo.pulse_emitted.get_connections().size()
	return counts


## Horizontal distance from the middle of her drawn body (head to feet) to
## her position.
func _body_middle_offset() -> float:
	var model: CharacterModel = _model()
	if model == null or model.get_skeleton() == null:
		return 0.0
	var skeleton: Skeleton3D = model.get_skeleton()
	var points: Array[Vector3] = []
	for bone_name: String in ["Head", "LeftFoot", "RightFoot"]:
		points.append(skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(bone_name)).origin)
	var middle: Vector3 = (points[0] + (points[1] + points[2]) * 0.5) * 0.5
	return Vector2(middle.x, middle.z).distance_to(Vector2(_echo.global_position.x, _echo.global_position.z))


func _lowest_foot() -> float:
	var model: CharacterModel = _model()
	if model == null or model.get_skeleton() == null:
		return 0.0
	var skeleton: Skeleton3D = model.get_skeleton()
	var lowest: float = INF
	for bone_name: String in FEET:
		var bone: int = skeleton.find_bone(bone_name)
		if bone >= 0:
			lowest = minf(lowest, (skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin).y)
	return lowest


# --- Tracking (motion numbers) ------------------------------------------------

var _track_name: String = ""
var _track: Array[PackedVector3Array] = []
var _track_bones: PackedInt32Array = []
var _track_blend: PackedFloat32Array = []
var _track_stop: Array[bool] = []
var _track_yaw: PackedFloat32Array = []
var _track_facing_error: PackedFloat32Array = []
var _track_low: float = INF


func _begin_track(track_name: String) -> void:
	_track_name = track_name
	_track.clear()
	_track_bones.clear()
	_track_blend.clear()
	_track_stop.clear()
	_track_yaw.clear()
	_track_facing_error.clear()
	_track_low = INF
	var model: CharacterModel = _model()
	if model and model.get_skeleton():
		for bone_name: String in WATCHED:
			var bone: int = model.get_skeleton().find_bone(bone_name)
			if bone >= 0:
				_track_bones.append(bone)
				_track.append(PackedVector3Array())


## One frame, with the model's numbers recorded.
func _frame_tracked() -> void:
	await get_tree().process_frame
	var model: CharacterModel = _model()
	if model == null or model.get_skeleton() == null or not model.visible:
		return
	var skeleton: Skeleton3D = model.get_skeleton()
	for b: int in _track_bones.size():
		var world: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(_track_bones[b]).origin
		# Relative to her root: the swim through the level is taken out, her
		# turn, bank, hover and animation stay.
		_track[b].append(world - model.global_position)
	_track_blend.append(model.get_swim_blend())
	_track_stop.append(model.is_stopping())
	_track_yaw.append(model.get_yaw())
	var facing_yaw: float = atan2(_echo.facing.x, _echo.facing.z)
	_track_facing_error.append(absf(wrapf(model.get_yaw() - facing_yaw, -PI, PI)))
	_track_low = minf(_track_low, _lowest_foot())


func _record_frames(track_name: String, frames: int) -> void:
	_begin_track(track_name)
	for i: int in frames:
		await _frame_tracked()
	_end_track()


func _end_track() -> void:
	if _track_blend.is_empty():
		_note("  %s: (no model)" % _track_name)
		return
	var pops: PackedStringArray = []
	for b: int in _track.size():
		var points: PackedVector3Array = _track[b]
		var accel: PackedFloat32Array = []
		accel.resize(points.size())
		for i: int in range(1, points.size() - 1):
			accel[i] = (points[i + 1] - 2.0 * points[i] + points[i - 1]).length()
		for i: int in range(5, points.size() - 5):
			var around: float = 0.0
			for offset: int in [-4, -3, -2, 2, 3, 4]:
				around = maxf(around, accel[i + offset])
			if accel[i] > around * POP_RATIO + POP_FLOOR:
				pops.append("%s f%d %.2f mm/f2 vs %.2f" % [WATCHED[b] if b < WATCHED.size() else str(b), i, accel[i] * 1000.0, around * 1000.0])
	var low_blend: float = INF
	var high_blend: float = -INF
	var stopped: int = 0
	for i: int in _track_blend.size():
		low_blend = minf(low_blend, _track_blend[i])
		high_blend = maxf(high_blend, _track_blend[i])
		if _track_stop[i]:
			stopped += 1
	var largest_step: float = 0.0
	var side_changes: int = 0
	var side: float = 0.0
	for i: int in range(1, _track_yaw.size()):
		var step: float = wrapf(_track_yaw[i] - _track_yaw[i - 1], -PI, PI)
		largest_step = maxf(largest_step, absf(step))
		if absf(step) > 0.002:
			if side != 0.0 and signf(step) != side:
				side_changes += 1
			side = signf(step)
	var last_error: float = _track_facing_error[_track_facing_error.size() - 1] if not _track_facing_error.is_empty() else 0.0
	_note("  %s: %d frames, blend %.2f-%.2f, Stop on %d frames, largest turn step %.1f deg/frame, turn side changes %d, facing error at the end %.1f deg, lowest foot %.3f above the floor, pops %d%s" % [
		_track_name, _track_blend.size(), low_blend, high_blend, stopped, rad_to_deg(largest_step), side_changes,
		rad_to_deg(last_error), _track_low, pops.size(), (": " + "; ".join(pops)) if not pops.is_empty() else ""])


# --- Pictures -----------------------------------------------------------------

func _sub(folder_name: String) -> String:
	var path: String = _folder.path_join(folder_name)
	DirAccess.make_dir_recursive_absolute(path)
	_note(folder_name)
	return path


func _note(line: String) -> void:
	_log.append(line)
	print(line)


func _wait(seconds: float) -> void:
	if seconds <= 0.0:
		return
	await get_tree().create_timer(seconds, true).timeout


## A tracked sequence: `frames` frames, every `every`-th cropped round her.
func _sequence(folder: String, sequence_name: String, frames: int, every: int, crop: int) -> void:
	_begin_track(sequence_name)
	var images: Array[Image] = []
	for i: int in frames:
		await _frame_tracked()
		if i % every == 0:
			images.append(_enlarged(_crop_echo(await _grab(), crop)))
	_end_track()
	_save_sheet(images, 6, folder.path_join(sequence_name + ".jpg"))


## The A / B pair in one paused frame: capsule left, model right.
func _pair(folder: String, pair_name: String) -> void:
	get_tree().paused = true
	await get_tree().process_frame
	if _model() == null:
		await _save_full(await _grab(), folder.path_join(pair_name + "_capsule.jpg"))
		get_tree().paused = false
		return
	_set_capsule(true)
	await get_tree().process_frame
	var capsule: Image = await _grab()
	_set_capsule(false)
	await get_tree().process_frame
	var model: Image = await _grab()
	get_tree().paused = false
	var size := Vector2i(900, 700)
	var left: Image = _crop_echo(capsule, size.x, size.y)
	var right: Image = _crop_echo(model, size.x, size.y)
	var both: Image = Image.create(size.x * 2 + 8, size.y, false, Image.FORMAT_RGB8)
	both.fill(Color(0.5, 0.5, 0.5))
	both.blit_rect(left, Rect2i(Vector2i.ZERO, size), Vector2i.ZERO)
	both.blit_rect(right, Rect2i(Vector2i.ZERO, size), Vector2i(size.x + 8, 0))
	_save_jpg(both, folder.path_join(pair_name + "_capsule_vs_model.jpg"))
	var close: Image = Image.create(620 * 2 + 8, 620, false, Image.FORMAT_RGB8)
	close.fill(Color(0.5, 0.5, 0.5))
	close.blit_rect(_enlarged(_crop_echo(capsule, 310)), Rect2i(0, 0, 620, 620), Vector2i.ZERO)
	close.blit_rect(_enlarged(_crop_echo(model, 310)), Rect2i(0, 0, 620, 620), Vector2i(628, 0))
	_save_jpg(close, folder.path_join(pair_name + "_close_x2.jpg"))
	await _save_full(model, folder.path_join(pair_name + "_model_full.jpg"))
	_save_jpg(capsule, folder.path_join(pair_name + "_capsule_full.jpg"))


## The frame just drawn, in sRGB, RGB8.
func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return _to_srgb(get_viewport().get_texture().get_image())


func _to_srgb(image: Image) -> Image:
	if image.get_format() == Image.FORMAT_RGBA8 or image.get_format() == Image.FORMAT_RGB8:
		image.convert(Image.FORMAT_RGB8)
		return image
	if _fast_srgb < 0:
		# Image.linear_to_srgb on float data, if this Godot supports it: checked
		# once on a known grey against the per-pixel conversion.
		var probe: Image = Image.create(2, 2, false, Image.FORMAT_RGBAF)
		probe.fill(Color(0.2, 0.2, 0.2))
		probe.linear_to_srgb()
		_fast_srgb = 1 if absf(probe.get_pixel(0, 0).r - Color(0.2, 0.2, 0.2).linear_to_srgb().r) < 0.005 else 0
		print("sRGB conversion: ", "Image.linear_to_srgb" if _fast_srgb == 1 else "per pixel")
	if _fast_srgb == 1:
		image.convert(Image.FORMAT_RGBAF)
		image.linear_to_srgb()
		image.convert(Image.FORMAT_RGB8)
		return image
	for y: int in image.get_height():
		for x: int in image.get_width():
			image.set_pixel(x, y, image.get_pixel(x, y).linear_to_srgb())
	image.convert(Image.FORMAT_RGB8)
	return image


## A crop of width x height (height 0 = square) centred on the Echo.
func _crop_echo(image: Image, width: int, height: int = 0) -> Image:
	if height <= 0:
		height = width
	var center: Vector2 = get_viewport().get_camera_3d().unproject_position(_echo.global_position + Vector3(0.0, 0.8, 0.0))
	var x: int = clampi(int(center.x) - width / 2, 0, image.get_width() - width)
	var y: int = clampi(int(center.y) - height / 2, 0, image.get_height() - height)
	return image.get_region(Rect2i(x, y, width, height))


func _enlarged(image: Image, factor: int = 2) -> Image:
	var copy: Image = image.duplicate() as Image
	copy.resize(image.get_width() * factor, image.get_height() * factor, Image.INTERPOLATE_NEAREST)
	return copy


func _halved(image: Image) -> Image:
	var copy: Image = image.duplicate() as Image
	copy.resize(image.get_width() / 2, image.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	return copy


func _save_sheet(images: Array[Image], columns: int, path: String) -> void:
	if images.is_empty():
		return
	var cell := Vector2i(images[0].get_width(), images[0].get_height())
	var rows: int = ceili(float(images.size()) / columns)
	var cols: int = mini(columns, images.size())
	var sheet: Image = Image.create(cols * (cell.x + 4) - 4, rows * (cell.y + 4) - 4, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.35, 0.35, 0.35))
	for i: int in images.size():
		sheet.blit_rect(images[i], Rect2i(Vector2i.ZERO, cell), Vector2i((i % columns) * (cell.x + 4), (i / columns) * (cell.y + 4)))
	_save_jpg(sheet, path)


func _save_full(image: Image, path: String) -> void:
	_save_jpg(image, path)
	await get_tree().process_frame


func _save_jpg(image: Image, path: String) -> void:
	image.save_jpg(path, 0.9)
	print("saved ", path)
