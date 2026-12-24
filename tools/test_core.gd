extends Node3D
## Headless checks of the 3D core (Phase A): the creature's senses, chase
## speeds, lunge, alerting, search and navigation; the sword's reveal rules and
## the Exposed kill; close sense, distress pulse, revive decay, partner mending,
## sonar occlusion and the goal arrow. Each check builds a small arena of its
## own (floor, rock walls, a navigation mesh baked from the plan).
## godot --headless --path . --fixed-fps 60 res://tools/test_core.tscn
## Exits with 1 when a check fails.

const ECHO_SCENE: PackedScene = preload("res://scenes/echo.tscn")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/guardian.tscn")
const CREATURE_SCENE: PackedScene = preload("res://scenes/creature.tscn")
const UNKILLABLE_SCENE: PackedScene = preload("res://scenes/creature_unkillable.tscn")

## The arena: a 24 x 16 floor with a wall across its middle (a gap at one end)
## and a pillar.
const FLOOR_SIZE: Vector2 = Vector2(24.0, 16.0)
const WALL: Array[Vector2] = [Vector2(11.5, 0.0), Vector2(12.5, 0.0), Vector2(12.5, 12.0), Vector2(11.5, 12.0)]
const PILLAR: Array[Vector2] = [Vector2(5.0, 11.0), Vector2(7.0, 11.0), Vector2(7.0, 13.0), Vector2(5.0, 13.0)]
const ROCK_HEIGHT: float = 1.0

var _failures: int = 0
var _checks: int = 0
var _arena: Node3D


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	print("")
	print("TEST CORE (3D)")
	await _test_chase_speeds()
	await _test_spot_and_alert()
	await _test_lunge_hits_once()
	await _test_downed_ignored()
	await _test_search_after_losing_sight()
	await _test_unkillable_gives_up()
	await _test_navigation_round_the_wall()
	await _test_sword_reveal_rules()
	await _test_hit_feel()
	await _test_kill_burst()
	await _test_pulse_impact()
	await _test_guardian_hurt_flash()
	await _test_close_sense()
	await _test_distress_pulse()
	await _test_sonar_blocked_by_rock()
	await _test_echo_light_blocked_by_rock()
	await _test_revive_decay()
	await _test_mending()
	await _test_goal_arrow()
	print("")
	print("%d checks, %d failed" % [_checks, _failures])
	print("RESULT: ", "CORE OK" if _failures == 0 else "CORE FAIL")
	get_tree().quit(0 if _failures == 0 else 1)


# --- Checks -----------------------------------------------------------------------

func _test_chase_speeds() -> void:
	print("- chase speeds")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 3.0))
	var creature: Creature = _add_creature(Vector3(6.0, 0.0, 3.0))
	await _frames(2)
	creature.hunt(echo)
	var awareness: DepthAwareness = _arena.get_node("DepthAwareness")
	awareness.value = 0.0
	_check_near(creature.get_chase_speed() / echo.max_speed, 0.82, 0.001, "Calm, no awareness: 0.82 of the player's speed")
	awareness.value = awareness.max_value
	_check_near(creature.get_chase_speed() / echo.max_speed, 0.88, 0.001, "Calm, full awareness: 0.88")
	creature.set_challenge_mode(true)
	_check_near(creature.get_chase_speed() / echo.max_speed, 1.0, 0.001, "Challenge, full awareness: 1.0 (never clearly faster)")
	awareness.value = 0.0
	_check_near(creature.get_chase_speed() / echo.max_speed, 0.95, 0.001, "Challenge, no awareness: 0.95")
	# The leash: with the slower Guardian standing, the pair flees at his speed.
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 5.0))
	await _frames(2)
	_check_near(creature.get_chase_speed() / guardian.max_speed, 0.95, 0.001,
		"chasing the Echo with the Guardian standing: measured against his (slower) speed")
	guardian.health.down(PlayerHealth.Cause.CREATURE)
	_check_near(creature.get_chase_speed() / echo.max_speed, 0.95, 0.001, "the Guardian downed: the Echo's own speed again")


func _test_spot_and_alert() -> void:
	print("- spotting and alerting")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 3.0))
	var spotter: Creature = _add_creature(Vector3(6.5, 0.0, 3.0))
	var listener: Creature = _add_creature(Vector3(9.0, 0.0, 8.0))
	# Far away and behind the wall: hears the alert, cannot see the player.
	var too_far: Creature = _add_creature(Vector3(20.0, 0.0, 14.5))
	await _seconds(0.5)
	_check(spotter.state == Creature.State.CHASE, "a creature 3.5 units away with a clear view chases (spot distance 4.4)")
	_check(listener.state == Creature.State.INVESTIGATE, "a creature within the alert radius investigates")
	_check(too_far.state == Creature.State.WANDER, "a creature beyond the alert radius keeps wandering")
	_check(echo.health.value == echo.health.get_max_value() or spotter.lunges_started > 0, "nothing else hurt the player")


func _test_lunge_hits_once() -> void:
	print("- lunge")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 3.0))
	var creature: Creature = _add_creature(Vector3(5.0, 0.0, 3.0))
	await _frames(2)
	creature.hunt(echo)
	var lunged: bool = false
	for i: int in 90:
		await get_tree().physics_frame
		lunged = lunged or creature.lunge_phase != Creature.Lunge.NONE
	_check(lunged, "a chasing creature within lunge range lunges")
	_check_near(echo.health.value, echo.health.get_max_value() - echo.health.calm_hit_damage, 0.01,
		"the lunge costs one segment (Calm), the invulnerability stops a second hit")


func _test_downed_ignored() -> void:
	print("- a downed player is ignored")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 3.0))
	var creature: Creature = _add_creature(Vector3(5.0, 0.0, 3.0))
	await _frames(2)
	creature.hunt(echo)
	echo.health.down(PlayerHealth.Cause.CREATURE)
	await _seconds(0.3)
	_check(creature.state != Creature.State.CHASE, "the chase ends when the player goes down")
	await _seconds(1.5)
	_check(creature.state != Creature.State.CHASE, "it does not spot the downed player again")


func _test_search_after_losing_sight() -> void:
	print("- search after losing sight")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(10.0, 0.0, 6.0))
	var creature: Creature = _add_creature(Vector3(7.0, 0.0, 6.0))
	await _frames(2)
	creature.hunt(echo)
	# Behind the wall, far round its end.
	echo.global_position = Vector3(16.0, 0.0, 2.0)
	echo.reset_physics_interpolation()
	await _seconds(1.0)
	_check(creature.state == Creature.State.SEARCH, "losing sight (the wall in between) starts a SEARCH")


func _test_unkillable_gives_up() -> void:
	print("- an unkillable creature gives up a pursuit, rests, then hunts again")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(8.0, 0.0, 7.0))
	var scene_copy := UNKILLABLE_SCENE.instantiate() as Creature
	_check(scene_copy.calm_pursuit_limit > 0.0 and scene_copy.challenge_pursuit_limit >= scene_copy.calm_pursuit_limit,
		"the unkillable scene has a pursuit limit in both modes (Calm %.0f s, Challenge %.0f s)" % [
			scene_copy.calm_pursuit_limit, scene_copy.challenge_pursuit_limit])
	scene_copy.free()
	var creature := UNKILLABLE_SCENE.instantiate() as Creature
	creature.position = Vector3(4.5, 0.0, 7.0)
	creature.calm_pursuit_limit = 3.0
	creature.give_up_rest_time = 2.0
	# It must keep the Echo in sight without hurting her (no lunge, no touch).
	creature.lunge_enabled = false
	_arena.add_child(creature)
	(creature.get_node("Hitbox") as Area3D).monitoring = false
	var normal: Creature = _add_creature(Vector3(4.5, 0.0, 4.0))
	normal.lunge_enabled = false
	(normal.get_node("Hitbox") as Area3D).monitoring = false
	var gave_up: Array[bool] = [false]
	creature.gave_up.connect(func() -> void: gave_up[0] = true)
	await _frames(2)
	creature.hunt(echo)
	normal.hunt(echo)
	await _seconds(2.5)
	_check(creature.state == Creature.State.CHASE, "still chasing before its limit (%s)" % creature.get_state_name())
	await _seconds(1.0)
	_check(gave_up[0] and creature.state == Creature.State.WANDER and creature.is_resting(),
		"gave up at its limit with the Echo in plain sight: wandering, resting (%s)" % creature.get_state_name())
	_check(normal.state == Creature.State.CHASE, "a normal creature (no limit) keeps chasing")
	creature.hear_pulse(echo.global_position, echo)
	creature.hear_noise(echo.global_position, 100.0)
	await _seconds(0.3)
	_check(creature.state == Creature.State.WANDER, "while resting it ignores a pulse and the sword's noise next to it")
	var echo_distance: float = Creature._flat_distance(creature.global_position, echo.global_position)
	await _seconds(1.5)
	_check(Creature._flat_distance(creature.global_position, echo.global_position) > echo_distance,
		"while resting it swims away from the Echo")
	# Rest over and the Echo close and in sight: a new pursuit.
	echo.global_position = creature.global_position + Vector3(2.0, 0.0, 0.0)
	echo.reset_physics_interpolation()
	await _seconds(0.8)
	_check(creature.state == Creature.State.CHASE and not creature.is_resting(), "after the rest it hunts again (%s)" % creature.get_state_name())


func _test_navigation_round_the_wall() -> void:
	print("- navigation round the wall")
	await _build_arena()
	var creature: Creature = _add_creature(Vector3(6.0, 0.0, 4.0))
	# Full awareness: it swims at max_speed (3.8) instead of min_speed (0.9).
	var awareness: DepthAwareness = _arena.get_node("DepthAwareness")
	awareness.decay_per_second = 0.0
	awareness.value = awareness.max_value
	await _frames(3)
	var goal := Vector3(18.0, 0.0, 4.0)
	creature.hear_noise(goal, 100.0)
	var reached: bool = false
	for i: int in 60 * 12:
		await get_tree().physics_frame
		if Creature._flat_distance(creature.global_position, goal) < 1.5 or creature.state == Creature.State.WANDER:
			reached = Creature._flat_distance(creature.global_position, goal) < 3.5
			break
	_check(creature.path_requests > 0 and creature.get_path_size() != 1, "it asked the navigation mesh for a path")
	_check(reached, "it went round the wall's end (through the gap) to a point straight behind the wall (ended at %s, %s)" % [
		creature.global_position.snappedf(0.1), creature.get_state_name()])
	var watch: CreatureStuckWatch = creature.get_node("StuckWatch")
	_check(watch.nudges_done == 0, "it never needed the stuck nudge (nudges: %d)" % watch.nudges_done)


func _test_sword_reveal_rules() -> void:
	print("- the sword: only revealed creatures, the Exposed kill")
	await _build_arena()
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 6.0))
	var creature: Creature = _add_creature(Vector3(5.4, 0.0, 6.0))
	creature.set_physics_process(false)
	guardian.facing = Vector3.RIGHT
	# The close sense would reveal it at 1.8: keep it just outside.
	(guardian.get_node("CloseSense") as CloseSense).calm_radius = 0.5
	await _frames(2)
	var sword: SwordAbility = guardian.get_node("Sword")
	# The rules are what is checked here, not the feel: the hit stop would
	# freeze the game between the presses (this test counts physics frames).
	sword.get_combat_feel().hit_stop_enabled = false
	var sword_ranges: float = sword.quick_range
	guardian.global_position = creature.global_position - Vector3(sword_ranges * 0.8 + creature.body_radius, 0.0, 0.0)
	guardian.reset_physics_interpolation()
	await _frames(2)
	await _press("p2_action")
	await _seconds(0.3)
	_check(creature.health == creature.max_health, "an unrevealed creature takes no damage")
	creature.on_sonar_hit(guardian.global_position)
	await _seconds(0.5)
	for hit: int in 3:
		await _press("p2_action")
		await _seconds(0.3)
	_check(not is_instance_valid(creature) or creature.is_dying(), "quick, quick, finisher on an Exposed creature kills it")


func _test_hit_feel() -> void:
	print("- the feel of a landed hit")
	await _build_arena()
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 6.0))
	var creature: Creature = _add_creature(Vector3(4.6, 0.0, 6.0))
	creature.set_physics_process(false)
	guardian.facing = Vector3.RIGHT
	await _frames(2)
	var sword: SwordAbility = guardian.get_node("Sword")
	var feel: CombatFeel = sword.get_combat_feel()
	_check(feel.feel != null, "the sword has its HitFeel (vfx/guardian_hit_feel.tres)")
	_check(sword.get_slash_vfx().style != null, "and its SlashStyle (vfx/guardian_slash.tres)")
	# A hit stop is short, never stacks and always ends by itself.
	feel.hit_stop(1.0)
	_check(feel.is_hit_stopped() and Engine.time_scale < 1.0, "a hit stops the game for a moment")
	feel.hit_stop(1.0)
	var frames_stopped: int = 0
	while feel.is_hit_stopped() and frames_stopped < 120:
		frames_stopped += 1
		await get_tree().process_frame
	_check(not feel.is_hit_stopped() and is_equal_approx(Engine.time_scale, 1.0),
		"it ends on its own and gives the engine its speed back")
	# However long the values ask for: never more than MAX_HIT_STOP, and a
	# second hit during one does not add another.
	var longest: int = ceili(CombatFeel.MAX_HIT_STOP * float(Engine.physics_ticks_per_second)) + 2
	_check(frames_stopped <= longest, "two hits at once stop the game once, at most %.0f ms (%d frames, longest %d)" % [
		CombatFeel.MAX_HIT_STOP * 1000.0, frames_stopped, longest])
	# The rest of the feel, on a real swing (the hit stop off: this counts frames).
	feel.hit_stop_enabled = false
	guardian.global_position = creature.global_position - Vector3(sword.quick_range * 0.8 + creature.body_radius, 0.0, 0.0)
	guardian.reset_physics_interpolation()
	creature.on_sonar_hit(guardian.global_position)
	await _frames(2)
	await _press("p2_action")
	await _frames(2)
	_check(creature.get_flash_ratio() > 0.0, "a landed hit flashes the creature white")
	_check(creature.is_staggered(), "staggers it")
	_check(creature.velocity.length() > 0.1, "and knocks it back (%.1f units a second)" % creature.velocity.length())


func _test_kill_burst() -> void:
	print("- the burst of an Exposed kill")
	await _build_arena()
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 6.0))
	await _frames(2)
	var burst: KillBurst = (guardian.get_node("Sword") as SwordAbility).get_kill_burst()
	_check(burst != null and burst.style != null, "the sword has its KillBurstStyle (vfx/guardian_kill_burst.tres)")
	var nodes: int = burst.get_child_count()
	for i: int in 20:
		burst.burst(Vector3(3.0 + i * 0.1, 0.0, 6.0))
	_check(burst.get_active_count() <= burst.slots and burst.get_child_count() == nodes,
		"twenty kills at once: %d bursts shown (slots %d), nothing piles up" % [burst.get_active_count(), burst.slots])
	await _seconds(burst.style.ring_time + 0.1)
	_check(burst.get_active_count() == 0, "all of them are over by themselves")


func _test_pulse_impact() -> void:
	print("- the impact of a pulse")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 6.0))
	await _frames(2)
	var sonar: Sonar = Sonar.find(get_tree())
	sonar.add_pulse(echo.global_position, 13.0, 0.8, echo)
	var impacts: Array[PulseImpact] = _impacts(sonar)
	_check(impacts.size() == 1, "a pulse has one impact")
	var impact: PulseImpact = impacts[0]
	var light: OmniLight3D = impact.find_children("*", "OmniLight3D", false, false)[0]
	_check(light.light_cull_mask == echo.get_pulse_light_mask(), "its light leaves out the body that sent it")
	var ahead: float = 0.0
	var frames: int = 0
	while is_instance_valid(impact) and not impact.is_queued_for_deletion() and frames < 200:
		frames += 1
		ahead = maxf(ahead, impact.get_shell_radius() - float(frames + 1) / 60.0 * 13.0 / 0.8)
		await get_tree().process_frame
	_check(ahead <= 0.01, "the wave never runs ahead of the real front (%.3f)" % ahead)
	_check(frames < 60, "it is gone after %.2f s" % (frames / 60.0))
	for i: int in 3:
		sonar.add_pulse(echo.global_position, 13.0, 0.8)
	sonar.clear_pulses()
	await _frames(2)
	_check(_impacts(sonar).is_empty(), "a restart (clear_pulses) removes the impacts too")


func _impacts(sonar: Sonar) -> Array[PulseImpact]:
	var found: Array[PulseImpact] = []
	for child: Node in sonar.get_children():
		if child is PulseImpact and not child.is_queued_for_deletion():
			found.append(child)
	return found


func _test_guardian_hurt_flash() -> void:
	print("- the Guardian's hurt flash")
	await _build_arena()
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 6.0))
	await _frames(2)
	var material := (guardian.get_node("Body") as MeshInstance3D).get_active_material(0) as ShaderMaterial
	guardian.health.take_hit(guardian.global_position + Vector3.RIGHT)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(float(material.get_shader_parameter("flash_amount")) > 0.5, "a hit flashes his body")
	await _seconds(0.4)
	_check(float(material.get_shader_parameter("flash_amount")) == 0.0, "and it is gone again (exactly 0)")


func _test_close_sense() -> void:
	print("- the Guardian's close sense")
	await _build_arena()
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.0, 0.0, 6.0))
	var creature: Creature = _add_creature(Vector3(4.6, 0.0, 6.0))
	creature.set_physics_process(false)
	await _frames(2)
	creature._update_reveal(0.016)
	_check(creature.sense_ratio >= 1.0, "a creature within 1.8 units of him is fully sensed")
	_check(creature.is_revealed(), "a fully sensed creature can be hit")
	_check(not creature.is_exposed(), "but it is not Exposed (only a pulse does that)")


func _test_distress_pulse() -> void:
	print("- the downed Echo's distress pulse")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 6.0))
	var creature: Creature = _add_creature(Vector3(6.0, 0.0, 6.0))
	creature.set_physics_process(false)
	await _frames(2)
	echo.health.down(PlayerHealth.Cause.CREATURE)
	var oxygen: float = echo.pressure.value
	var distress: DistressPulse = echo.get_node("DistressPulse")
	await _press("p1_action")
	await _seconds(0.6)
	_check(distress.cooldown_left > 0.0, "the action button sends it while downed")
	_check(creature.is_exposed(), "a creature 3 units away (radius 4) is Exposed by it")
	_check(is_equal_approx(echo.pressure.value, oxygen), "it costs no oxygen")


func _test_sonar_blocked_by_rock() -> void:
	print("- the sonar is blocked by rock")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(10.0, 0.0, 6.0))
	var behind: Creature = _add_creature(Vector3(14.5, 0.0, 6.0))
	var open: Creature = _add_creature(Vector3(7.0, 0.0, 6.0))
	for creature: Creature in [behind, open]:
		creature.set_physics_process(false)
	await _frames(2)
	await get_tree().physics_frame
	(echo.get_node("Pulse") as PulseAbility).emit_pulse()
	await _seconds(0.8)
	_check(open.is_exposed(), "a creature in the open is Exposed by the pulse")
	_check(not behind.is_exposed(), "a creature behind the wall is not")


## QA Q09: her near light (full reveal, hittable) casts shadows like the
## silhouette zone round it: rock between her and a creature hides it.
func _test_echo_light_blocked_by_rock() -> void:
	print("- the Echo's near light is blocked by rock")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(11.0, 0.0, 6.0))
	var behind: Creature = _add_creature(Vector3(13.0, 0.0, 6.8))
	var open: Creature = _add_creature(Vector3(9.4, 0.0, 6.8))
	for creature: Creature in [behind, open]:
		creature.set_physics_process(false)
	await _frames(2)
	var reach: float = echo.light_reveal_radius + behind.body_radius
	_check(Creature._flat_distance(echo.global_position, behind.global_position) < reach,
		"the creature behind the wall is within her near light's reach")
	_check(open.is_in_echo_light() and open.is_revealed(), "a creature in the open within her near light is revealed")
	_check(not behind.is_in_echo_light(), "a creature behind the wall is not lit by her")
	behind._update_reveal(0.016)
	_check(not behind.is_revealed() and not behind.is_lit_by_echo(), "so it is not revealed (cannot be hit) and its body stays hidden")


func _test_revive_decay() -> void:
	print("- revive: interrupted progress pauses, then decays")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 6.0))
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(3.8, 0.0, 6.0))
	await _frames(2)
	# Down the way a creature does it: no health left.
	guardian.health.set_segments(0.0)
	guardian.health.down(PlayerHealth.Cause.CREATURE)
	var reviver: ReviveHelper = echo.get_node("Revive")
	_send("p1_action", true)
	await _seconds(1.0)
	_send("p1_action", false)
	await _frames(2)
	var held: float = reviver.progress
	_check(held > 0.7, "holding the button builds progress (%.2f s)" % held)
	await _seconds(0.5)
	_check_near(reviver.progress, held, 0.02, "letting go pauses the progress")
	await _seconds(1.5)
	_check(reviver.progress < held - 0.1, "then it decays")
	# Read at the moment of the revive: mending heals him right after.
	var at_revive: Array[float] = [-1.0]
	guardian.health.revived.connect(func() -> void: at_revive[0] = guardian.health.value)
	_send("p1_action", true)
	await _seconds(2.5)
	_send("p1_action", false)
	_check(not guardian.health.is_downed, "holding long enough revives")
	_check_near(at_revive[0], guardian.health.revive_segments, 0.01, "with one segment")
	var overlay: PlayerOverlay = guardian.get_node("Overlay")
	_check(not overlay.is_showing_revive(), "the revive ring is gone once he is up")


func _test_mending() -> void:
	print("- partner mending")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 6.0))
	var guardian: Player = _add_player(GUARDIAN_SCENE, Vector3(5.0, 0.0, 6.0))
	var mending: PartnerMending = _arena.get_node("PartnerMending")
	await _frames(2)
	echo.health.set_segments(2.0)
	guardian.health.set_segments(3.0)
	await _seconds(3.0)
	_check(mending.is_mending, "close together and hurt: they mend")
	_check(echo.health.value > 2.4 and guardian.health.value > 3.4, "both gain health (one segment per 6 s, Calm)")
	guardian.global_position = Vector3(10.0, 0.0, 6.0)
	guardian.reset_physics_interpolation()
	await _seconds(0.3)
	_check(not mending.is_mending, "too far apart: no mending")
	guardian.global_position = Vector3(5.0, 0.0, 6.0)
	var creature: Creature = _add_creature(Vector3(20.0, 0.0, 14.0))
	creature.set_physics_process(false)
	await _frames(2)
	creature.hunt(echo)
	await _seconds(0.2)
	_check(not mending.is_mending, "no mending while a creature chases one of them")


func _test_goal_arrow() -> void:
	print("- the goal arrow")
	await _build_arena()
	var echo: Player = _add_player(ECHO_SCENE, Vector3(3.0, 0.0, 3.0))
	var shard := Node3D.new()
	shard.position = Vector3(8.0, 0.0, 3.0)
	_arena.add_child(shard)
	shard.add_to_group("echo_shards")
	var exit := Node3D.new()
	exit.position = Vector3(3.0, 0.0, 14.0)
	_arena.add_child(exit)
	exit.add_to_group("level_exit")
	await _frames(2)
	var goal: GoalEcho = echo.get_node("GoalEcho")
	_check(not goal.is_showing(), "hidden before a pulse")
	await get_tree().physics_frame
	(echo.get_node("Pulse") as PulseAbility).emit_pulse()
	await _seconds(0.6)
	_check(goal.is_showing(), "shows shortly after a pulse")
	_check(goal.get_target() == shard, "points to the shard while one is left")
	shard.remove_from_group("echo_shards")
	_check(goal.get_target() == exit, "then to the exit")


# --- Arena ------------------------------------------------------------------------

func _build_arena() -> void:
	if _arena:
		_arena.queue_free()
		await get_tree().process_frame
	Engine.time_scale = 1.0
	_arena = Node3D.new()
	_arena.name = "Arena"
	add_child(_arena)
	var awareness := DepthAwareness.new()
	awareness.name = "DepthAwareness"
	_arena.add_child(awareness)
	var sonar := Sonar.new()
	sonar.name = "Sonar"
	_arena.add_child(sonar)
	var mending := PartnerMending.new()
	mending.name = "PartnerMending"
	_arena.add_child(mending)
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(FLOOR_SIZE.x, 0.2, FLOOR_SIZE.y)
	floor_shape.shape = box
	floor_shape.position = Vector3(FLOOR_SIZE.x * 0.5, -0.1, FLOOR_SIZE.y * 0.5)
	floor_body.add_child(floor_shape)
	floor_body.collision_layer = 0
	_arena.add_child(floor_body)
	var rocks: Array[Dictionary] = []
	var material := StandardMaterial3D.new()
	for outline: PackedVector2Array in _rock_outlines():
		_arena.add_child(RockMesher.rock_body(outline, ROCK_HEIGHT, 40.0, material))
		rocks.append({"outline": outline, "height": ROCK_HEIGHT})
	var floors: Array[PackedVector2Array] = [PackedVector2Array([Vector2.ZERO, Vector2(FLOOR_SIZE.x, 0.0), FLOOR_SIZE, Vector2(0.0, FLOOR_SIZE.y)])]
	var region := NavigationRegion3D.new()
	region.navigation_mesh = NavigationBaker.bake(floors, rocks, 0.5, 0.125, 0.125)
	NavigationBaker.apply_to_map(get_world_3d().navigation_map, 0.125, 0.125)
	_arena.add_child(region)
	# Navigation maps update on the next physics frames.
	await _frames(3)


## The wall, the pillar and the arena's four sides.
func _rock_outlines() -> Array[PackedVector2Array]:
	var w: float = FLOOR_SIZE.x
	var h: float = FLOOR_SIZE.y
	return [
		PackedVector2Array(WALL), PackedVector2Array(PILLAR),
		PackedVector2Array([Vector2(-1.0, -1.0), Vector2(w + 1.0, -1.0), Vector2(w + 1.0, 0.0), Vector2(-1.0, 0.0)]),
		PackedVector2Array([Vector2(-1.0, h), Vector2(w + 1.0, h), Vector2(w + 1.0, h + 1.0), Vector2(-1.0, h + 1.0)]),
		PackedVector2Array([Vector2(-1.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, h), Vector2(-1.0, h)]),
		PackedVector2Array([Vector2(w, 0.0), Vector2(w + 1.0, 0.0), Vector2(w + 1.0, h), Vector2(w, h)]),
	]


func _add_player(scene: PackedScene, at: Vector3) -> Player:
	var player := scene.instantiate() as Player
	player.position = at
	_arena.add_child(player)
	player.pressure.drain_scale = 0.0
	return player


func _add_creature(at: Vector3) -> Creature:
	var creature := CREATURE_SCENE.instantiate() as Creature
	creature.position = at
	_arena.add_child(creature)
	return creature


# --- Helpers ----------------------------------------------------------------------

func _check(ok: bool, label: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("  %s %s" % ["ok  " if ok else "FAIL", label])


func _check_near(value: float, expected: float, tolerance: float, label: String) -> void:
	_check(absf(value - expected) <= tolerance, "%s (got %.3f)" % [label, value])


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _seconds(seconds: float) -> void:
	await _frames(ceili(seconds * Engine.physics_ticks_per_second))


## A real input event (handled at the start of the next frame, like a key).
func _press(action: String) -> void:
	_send(action, true)
	await _frames(2)
	_send(action, false)
	await _frames(1)


func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)
