class_name CombatFeel
extends Node
## Plays the feel of a landed melee hit from its HitFeel values: a short hit
## stop, a camera shake, the white flash on the creature and a light rumble on
## the attacker's own gamepad. The stagger and the knockback stay with the
## attack (the sword), which asks this node for their scale.
##
## One hit = one call to hit(target, attacker, strength), strength 0-1 (the
## sword sends quick_strength / finisher_strength / kill_strength). Hit stops
## never stack: while one runs, a new one can only push its end later, never
## add to it, and it is capped at MAX_HIT_STOP whatever the values say.
##
## Each part can be switched off on its own (tools/combat_feel_test.tscn
## compares them). Sound is not played here: the sword plays its own impact
## sounds, and nothing new is added until there is a recorded one.

## Hard cap for a hit stop, whatever the resource says (seconds).
const MAX_HIT_STOP: float = 0.09

@export var feel: HitFeel

@export_group("Parts")
@export var hit_stop_enabled: bool = true
@export var shake_enabled: bool = true
@export var flash_enabled: bool = true
@export var rumble_enabled: bool = true

## Seconds of the running hit stop that are left, counted without the time
## scale (0 = no hit stop).
var _stop_left: float = 0.0
## True only while this node is the one holding the engine's time scale down.
var _stopping: bool = false


func _ready() -> void:
	# The hit stop must be able to end even while the tree is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if not _stopping:
		return
	# delta is scaled by Engine.time_scale, which the hit stop itself set:
	# dividing it out counts the frames as they come, so the stop lasts the
	# same at any frame rate (and in a test with a fixed one).
	_stop_left -= delta / maxf(Engine.time_scale, 0.0001)
	if _stop_left <= 0.0:
		_end_hit_stop()


func _exit_tree() -> void:
	# A level change (or a freed attacker) during a hit stop must not leave the
	# engine running slowly.
	_end_hit_stop()


## One landed hit: strength 0 = the lightest, 1 = the heaviest.
func hit(target: Creature, attacker: Player, strength: float) -> void:
	if feel == null:
		return
	var amount: float = clampf(strength, 0.0, 1.0)
	if target and not target.is_dying():
		target.flash_hit(feel.flash_seconds(amount) if flash_enabled else 0.0)
	if shake_enabled:
		get_tree().call_group("shared_camera", "shake_with",
			feel.shake_strength(amount), feel.shake_seconds(amount))
	if rumble_enabled:
		rumble(attacker, amount)
	if hit_stop_enabled:
		hit_stop(feel.hit_stop_seconds(amount))


## The attacker's own gamepad only (nothing happens on the keyboard).
func rumble(attacker: Player, strength: float) -> void:
	if feel == null or attacker == null or attacker.joypad_device < 0:
		return
	var values: Vector3 = feel.rumble_for(strength)
	Input.start_joy_vibration(attacker.joypad_device, values.x, values.y, values.z)


## Freezes the game for a moment. Never stacks: a second hit during a hit stop
## can only make the running one longer, never add another one after it.
func hit_stop(seconds: float) -> void:
	if feel == null:
		return
	var length: float = clampf(seconds, 0.0, MAX_HIT_STOP)
	if length <= 0.0:
		return
	if _stopping:
		_stop_left = maxf(_stop_left, length)
		return
	_stopping = true
	_stop_left = length
	Engine.time_scale = feel.hit_stop_time_scale


func is_hit_stopped() -> bool:
	return _stopping


## Multipliers the attack applies to its own values.
func stagger_scale() -> float:
	return feel.stagger_scale if feel else 1.0


func knockback_scale() -> float:
	return feel.knockback_scale if feel else 1.0


func _end_hit_stop() -> void:
	if not _stopping:
		return
	_stopping = false
	_stop_left = 0.0
	Engine.time_scale = 1.0
